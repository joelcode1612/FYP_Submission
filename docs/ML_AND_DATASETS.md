# Models and datasets

## Runtime artifacts (included)

- `backend/src/sitewise/ml/Expanded64_v2.joblib` — location suitability model, 64 ordered features, checksum-pinned loader.
- `backend/src/sitewise/ml/recommender_v3.joblib` — calibration snapshot, not a trained predictor.
- `backend/src/sitewise/ml/frozen_pu_shap_background.json` — frozen SHAP background.
- `backend/ml_reference/glsm_shared/SHAP_Background_PU_64.csv` — runtime SHAP background referenced by `property_insights_service.py`.
- `backend/data/final_datasets/SiteWise_Location_Suitability_Dataset.csv` (1,796 rows).
- `backend/data/final_datasets/SiteWise_Business_Type_Dataset.csv` (880 rows).

## Research-only artifacts

The four-category PU models and training scripts are research material and are not loaded by the runtime service. Four per-category artifact hashes disagree with their manifest; the discrepancy is documented in the development evidence and is not silently corrected here.

## Known gaps

- The original 955-row PPRE calibration CSV was not recovered. The artifact's embedded fingerprint is the available provenance.
- Dataset redistribution rights are not independently verified; see `LICENSE_OR_USAGE_NOTICE.md`.
- Genuine new context-aware Explanation LLM execution is not claimed here. Current report interpretation uses deterministic offline templates and preserved historical technical outputs.
