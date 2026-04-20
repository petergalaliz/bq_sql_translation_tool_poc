# PoC configuration
#
# Override any of these from the command line:
#   GCP_PROJECT=foo bash scripts/01_setup_dataset.sh
#   SCALE=medium bash scripts/02_generate_and_load_data.sh

# GCP target
export GCP_PROJECT="${GCP_PROJECT:-peter-gal-sandbox}"
export BQ_DATASET="${BQ_DATASET:-d07_poc}"
export BQ_LOCATION="${BQ_LOCATION:-EU}"

# Data scale: minimal | medium | realistic
export SCALE="${SCALE:-minimal}"

# Paths (relative to project root)
export POC_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")" && pwd)"
export DDL_DIR="${POC_ROOT}/dummy_ddl"
export DATA_DIR="${POC_ROOT}/dummy_data"
export TRANSLATED_DIR="${POC_ROOT}/translated"
export VALIDATION_DIR="${POC_ROOT}/validation"

# The 6 source tables map to BQ tables in the d07_poc dataset.
# The schema prefix "BPA." from T-SQL becomes "${BQ_DATASET}." in BQ.
# Views `BPA.VBI_*` are modeled as tables in BQ (the distinction doesn't matter
# for the Translator test — the Translator doesn't know source vs view).
