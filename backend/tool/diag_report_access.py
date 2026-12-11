"""Read-only reproduction of the Stage 5 report access failure (CP-RF01).

Bypasses only the JWT layer, so the real routes, services, SQL and RLS
behaviour all run. Every request below is a GET; nothing is written.

Run from ``backend/``:
    PYTHONPATH=src .venv/Scripts/python.exe tool/diag_report_access.py <owner_user_id>

The owner id is the account to impersonate for the read; it is deliberately not
baked into this file.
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
        "Pass the owner user id: tool/diag_report_access.py <uuid> "
        "(or set DIAG_OWNER_ID)."
    )
OWNER = uuid.UUID(_raw_owner)


def _profile() -> User:
    with Session(engine) as s:
        user = s.get(User, OWNER)
    if user is None:
        raise SystemExit(f"No users row for {OWNER}")
    return user


def _override() -> AuthenticatedUser:
    return AuthenticatedUser(
        token=VerifiedToken(
            subject=str(OWNER),
            email=_profile().email,
            email_verified=True,
            session_id="diagnostic",
            claims={"aal": "aal1"},
        ),
        profile=_profile(),
    )


def show(label: str, response) -> dict | None:
    body: object
    try:
        body = response.json()
    except ValueError:
        body = response.text[:400]
    text = json.dumps(body, default=str)
    print(f"\n{label}")
    print(f"  HTTP {response.status_code}")
    print(f"  body {text[:900]}")
    return body if isinstance(body, dict) else None


def main() -> int:
    app.dependency_overrides[get_current_user] = _override
    client = TestClient(app, raise_server_exceptions=False)

    history = show("GET /api/v1/assessments/me", client.get("/api/v1/assessments/me"))
    rows = (history or {}).get("data") or []
    print(f"\n  records={len(rows)}")
    for row in rows:
        print(
            "   assessment_id=", row.get("assessment_id"),
            " property_id=", row.get("property_id"),
            " status=", row.get("status"),
            " page_accessible=", (row.get("report_access") or {}).get("page_accessible"),
            " m2_confirmation=", row.get("m2_confirmation"),
        )
        print("   respondent_count=", row.get("respondent_count"),
              " response_count=", row.get("response_count"))

    if not rows:
        print("\nNo assessment records: the selector renders its empty state.")
        return 0

    row = rows[0]
    market = row["assessment_id"]
    m2 = (row.get("m2_confirmation") or {}).get("m2_assessment_id")
    print(f"\nmarketplace={market}\nm2={m2}")

    for label, aid in (("marketplace id", market), ("M2 id", m2)):
        if not aid:
            print(f"\neligibility with {label}: not available")
            continue
        show(
            f"GET /api/v1/cq/assessments/{aid}/collection/report-eligibility"
            f"   [{label}]",
            client.get(f"/api/v1/cq/assessments/{aid}/collection/report-eligibility"),
        )

    show(
        f"GET /api/v1/cq/assessments/{market}/collection   [marketplace id]",
        client.get(f"/api/v1/cq/assessments/{market}/collection"),
    )
    if m2:
        show(
            f"GET /api/v1/cq/assessments/{m2}/collection   [M2 id]",
            client.get(f"/api/v1/cq/assessments/{m2}/collection"),
        )

    show(
        f"GET /api/v1/assessments/{market}/report-composition",
        client.get(f"/api/v1/assessments/{market}/report-composition"),
    )
    show(
        f"GET /api/v1/assessments/{market}/report",
        client.get(f"/api/v1/assessments/{market}/report"),
    )
    show(
        f"GET /api/v1/assessments/{market}",
        client.get(f"/api/v1/assessments/{market}"),
    )
    return 0


if __name__ == "__main__":
    sys.exit(main())
