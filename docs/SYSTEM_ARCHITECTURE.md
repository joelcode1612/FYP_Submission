# System architecture

One FastAPI process serves the compiled Jaspr bundle and `/api/v1/*` on port 8090 (`backend/src/sitewise/main.py`, `frontend.py`). The Flutter mobile app uses the same REST API.

Backend layers: API routers -> services -> repositories -> PostgreSQL. Domain and ML modules in `backend/src/sitewise/ml/` load two runtime artifacts: `Expanded64_v2.joblib` (64-feature location suitability) and `recommender_v3.joblib` (calibration snapshot for a deterministic rule engine). SHAP explanations use the frozen background JSON and `backend/ml_reference/glsm_shared/SHAP_Background_PU_64.csv`.

The research workflow covers business context, objective selection, question generation, adaptive routing, EGD-CS readiness, questionnaire publication, response persistence, EE-01 measurement and report generation. Security uses restricted roles, grants and row-level security policies recreated by the baseline.
