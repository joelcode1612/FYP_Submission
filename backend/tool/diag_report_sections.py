"""Read-only dump of one assessment's report composition (CP-RF03/RF04).

Prints only the decision-relevant fields: per-section state and reason, the
admission block, and the inventory provenance. No request writes anything.

Run from ``backend/``:
    PYTHONPATH=src .venv/Scripts/python.exe tool/diag_report_sections.py \
        <owner_user_id> [marketplace_assessment_id]
"""

from __future__ import annotations

import json
import os
import sys
import uuid

from dotenv import load_dotenv

load_dotenv()

from fastapi.testclient import TestClient  # noqa: E402
from sqlmodel import Session  # noqa: E402

from sitewise.core.security import VerifiedToken  # noqa: E402
from sitewise.db.models.user import User  # noqa: E402
from sitewise.db.session import engine  # noqa: E402
from sitewise.dependencies import AuthenticatedUser, get_current_user  # noqa: E402
from sitewise.main import app  # noqa: E402

_raw_owner = sys.argv[1] if len(sys.argv) > 1 else os.environ.get("DIAG_OWNER_ID", "")
if not _raw_owner:
    raise SystemExit(
        "Pass the owner user id: tool/diag_report_sections.py <uuid> [assessment_id] "
        "(or set DIAG_OWNER_ID)."
    )
OWNER = uuid.UUID(_raw_owner)
TARGET = sys.argv[2] if len(sys.argv) > 2 else ""


def main() -> int:
    with Session(engine) as s:
        user = s.get(User, OWNER)

    app.dependency_overrides[get_current_user] = lambda: AuthenticatedUser(
        token=VerifiedToken(
            subject=str(OWNER), email=user.email, email_verified=True,
            session_id="diagnostic", claims={"aal": "aal1"},
        ),
        profile=user,
    )
    client = TestClient(app, raise_server_exceptions=False)

    target = TARGET
    if not target:
        history = client.get("/api/v1/assessments/me")
        rows = (history.json() or {}).get("data") or []
        if not rows:
            print("No assessment records for this owner.")
            return 1
        target = rows[0]["assessment_id"]
        print(f"target (most recent record) = {target}")

    r = client.get(f"/api/v1/assessments/{target}/report-composition")
    print("HTTP", r.status_code)
    if r.status_code != 200:
        print(json.dumps(r.json(), indent=2)[:1500])
        return 1
    body = r.json()

    print("\n== sections ==")
    for section in body.get("sections") or []:
        print(
            f"  {str(section.get('id')):<28}"
            f" state={str(section.get('state')):<14}"
            f" reason={section.get('reason_code')}"
        )
        if section.get("detail"):
            print(f"      detail: {str(section['detail'])[:160]}")

    print("\n== admission ==")
    print(json.dumps(body.get("admission"), indent=2)[:1200])

    print("\n== measurement ==")
    m = body.get("measurement") or {}
    print(json.dumps({k: m.get(k) for k in
                      ("available", "status", "reason_code", "identity")},
                     indent=2)[:900])

    print("\n== provenance ==")
    print(json.dumps(body.get("inventory_provenance") or body.get("provenance"),
                     indent=2)[:1200])

    print("\n== top-level keys ==")
    print(sorted(body.keys()))
    return 0


if __name__ == "__main__":
    sys.exit(main())
