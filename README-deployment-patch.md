# SiteWise deployment patch v4

Target: reduced demonstration, PostgreSQL 18 on 127.0.0.1:5432, database
`Final_Location_Analysis`. Based on published main 141c11032705ae5c80c2270b70b6f9adc6e76aaf.
The full package is still blocked; this patch does not change its SQL or manifest.

## Integrate the source before installing

Use the Python patcher outside the repository (Python 3.11+). It previews changes
by default and refuses conflicting files/unknown script anchors. Use `--apply`
only after checking the preview. It does not run SQL, git, or application code.
When the layouts are recognized, it changes the existing install and verification scripts in place, preserving
newer acquisition logic, and adds an explicit `-ReducedDatabase` mode. It appends
reduced-mode guidance to the existing documentation without replacing full-mode
instructions. It does not overwrite an existing different migration file.

Required owner/agent file: `backend/baseline/13_qg_recovery_acknowledgements.sql`,
with the matching `backend/src/sitewise/services/qg_recovery_acknowledgement.py`
and frontend changes. These are missing from inspected main. Obtain the exact
agent-authored versions; do not generate a substitute from the report.

## Fresh installation only

If the patch reports PARTIAL PATCH (exit 2), the independent SQL files and install-database.ps1 can be integrated, but reduced-mode integration and the main README changes are deferred. Do not assume -ReducedDatabase is supported. Provide the actual current install-sitewise.ps1 and verify-installation.ps1 for manual review. If full integration succeeds, run the commands in the reduced demonstration section of README.md. Database
creation is refused if the required files are missing or the target already
exists. It uses an administrative login, prompts securely for a password and
restores the previous password environment variable. Roles are cluster-wide;
use a dedicated PostgreSQL instance, not the owner's existing research server.
Stop on a failed SQL step; a partial database is retained, not dropped.

The M2V3 export is byte-identical to the supplied original (SHA-256
60d227e8334fcbddc7b6f8c819867f6f438c54cea12d5f10dd98b0c9831c940f).
The three QG prompt version columns are widened without dropping dependencies.
The final SQL check asserts the expected instrument, items, extension and
reduced property counts, recovery grants/RLS flag, and QG column types.
These counts apply only immediately after the specific reduced import.

## Existing database

Do not run the fresh installer against it. Review each migration and its
already-applied state, take a recoverable backup, and test on an isolated copy.
No live migration has been executed by this patch.

## Remaining deployment acceptance

Set actual DATABASE_URL and related settings to the allowed local target;
verify restricted role switching with the actual application login, not merely
the install administrator. No application passwords, API keys, or provider
credentials are bundled. Use the existing authorized account provisioning
procedure and verify Supabase identity/profile/MFA alignment before login.
Configure the real LLM provider separately. Confirm Jaspr build output, mobile
configuration, actual assessment Stages 1–5, respondent submission and reports.
Do not execute paid calls without approval. No live PostgreSQL/PowerShell or
browser E2E run was performed here. Full-package completeness, application
role memberships, all RLS policies and assessment/report data dependencies are
not established by these checks.
