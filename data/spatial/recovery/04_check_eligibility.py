"""Read-only check of ACTUAL recommendation eligibility after the restore.

Calls the real resolver and the real facet service — no re-implementation, no
model change, no database write. Run it with the backend virtualenv:

    backend\\.venv\\Scripts\\python.exe data\\spatial\\recovery\\04_check_eligibility.py

Exit code 0 = every catalogue property the resolver can score is scored and all
four regions appear in the facet dropdown. Exit code 1 = something still blocks.
"""
from __future__ import annotations

import os
import sys
from collections import Counter

REPO = os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))))
sys.path.insert(0, os.path.join(REPO, "backend", "src"))

from sqlalchemy import text  # noqa: E402
from sqlmodel import Session  # noqa: E402

from sitewise.db.analytics_session import analytics_engine  # noqa: E402
from sitewise.ml.model_loader import ModelLoader  # noqa: E402
from sitewise.ml.pu_expanded import active_expanded_model_name, expanded_scores_many  # noqa: E402
from sitewise.services.recommendation_search_service import (  # noqa: E402
    RecommendationSearchService,
    SearchCriteria,
)

EXPECTED_STATES = {"Selangor", "W.P. Kuala Lumpur", "Pulau Pinang", "Johor"}


def main() -> int:
    failures: list[str] = []

    try:
        loaded = ModelLoader().load_cached(active_expanded_model_name())
        imputable = frozenset(getattr(loaded.model, "imputable_features", None) or ())
    except Exception:  # noqa: BLE001 - the probe must still report something
        imputable = frozenset()

    with Session(analytics_engine) as session:
        rows = session.execute(
            text("SELECT id, state FROM fyp.catalogue_properties")
        ).all()
        state_of = {pid: state for pid, state in rows}
        ids = list(state_of)

        scores = expanded_scores_many(session, ids)

        available: Counter[str] = Counter()
        unavailable: Counter[str] = Counter()
        missing: Counter[str] = Counter()
        reasons: Counter[str] = Counter()

        for pid in ids:
            state = state_of[pid]
            result = scores.get(pid) or {}
            if result.get("available"):
                available[state] += 1
                continue
            unavailable[state] += 1
            coverage = result.get("feature_coverage") or {}
            for name in coverage.get("missing_features") or []:
                if name not in imputable:
                    missing[name] += 1
            reasons[str(result.get("reason"))[:160]] += 1

        print(f"catalogue properties: {len(ids)}")
        print(f"scored (eligible):    {sum(available.values())}")
        print(f"excluded:             {sum(unavailable.values())}")
        print()
        print(f"{'state':<20}{'total':>7}{'eligible':>10}{'excluded':>10}")
        for state in sorted(set(state_of.values())):
            total = sum(1 for s in state_of.values() if s == state)
            print(f"{state:<20}{total:>7}{available[state]:>10}{unavailable[state]:>10}")

        if missing:
            print()
            print("most frequent missing inputs that BLOCK scoring")
            print("(imputable residential/walkway measurements are excluded from this list):")
            for name, count in missing.most_common(8):
                print(f"  {name:<42}{count:>5} properties")

        if reasons:
            print()
            print("exclusion reasons:")
            for reason, count in reasons.most_common(3):
                print(f"  [{count}] {reason}")

        facets = RecommendationSearchService(session).facets(SearchCriteria())
        offered = {row["value"]: row["total"] for row in facets["states"]}
        print()
        print(f"facet dropdown: {offered}")
        print(f"facet universe: {facets['universe_total']}")

        if sum(available.values()) == 0:
            failures.append("no property is eligible: the resolver still cannot score the catalogue")
        if not EXPECTED_STATES.issubset(offered):
            absent = ", ".join(sorted(EXPECTED_STATES - set(offered)))
            failures.append(f"facet dropdown is missing: {absent}")
        if facets["universe_total"] != sum(available.values()):
            failures.append(
                "facet universe disagrees with the resolver "
                f"({facets['universe_total']} vs {sum(available.values())})"
            )

    print()
    if failures:
        for message in failures:
            print(f"FAIL: {message}")
        return 1
    print("PASS: every scoreable property is eligible and all four regions are offered.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
