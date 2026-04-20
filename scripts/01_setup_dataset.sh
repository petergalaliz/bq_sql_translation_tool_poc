#!/usr/bin/env bash
# Creates the BQ dataset and all dummy source tables.
# Idempotent: uses CREATE OR REPLACE, so re-running drops & rebuilds.
#
# Usage:
#   bash scripts/01_setup_dataset.sh
#   GCP_PROJECT=foo BQ_DATASET=bar bash scripts/01_setup_dataset.sh
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=../config.sh
source "${SCRIPT_DIR}/../config.sh"

echo "=============================================="
echo "  D-07 PoC — dataset setup"
echo "=============================================="
echo "  Project:  ${GCP_PROJECT}"
echo "  Dataset:  ${BQ_DATASET}"
echo "  Location: ${BQ_LOCATION}"
echo "=============================================="

# Check gcloud / bq are available
command -v bq >/dev/null 2>&1 || {
  echo "ERROR: bq CLI not found. Install Google Cloud SDK." >&2
  exit 1
}

# Check authentication
if ! gcloud auth list --filter="status:ACTIVE" --format="value(account)" | grep -q .; then
  echo "ERROR: no active gcloud authentication. Run 'gcloud auth login'." >&2
  exit 1
fi

# Ensure project is set
gcloud config set project "${GCP_PROJECT}"

# Create dataset if it doesn't exist
if bq --location="${BQ_LOCATION}" ls --project_id="${GCP_PROJECT}" "${BQ_DATASET}" >/dev/null 2>&1; then
  echo "Dataset ${BQ_DATASET} already exists — tables will be replaced."
else
  echo "Creating dataset ${BQ_DATASET}..."
  bq --location="${BQ_LOCATION}" mk --dataset \
    --description="D-07 SQL Translator PoC — dummy BPA schema" \
    "${GCP_PROJECT}:${BQ_DATASET}"
fi

# Run the DDL file
echo "Creating tables from ${DDL_DIR}/all_tables.sql..."
bq query --project_id="${GCP_PROJECT}" --nouse_legacy_sql \
  --location="${BQ_LOCATION}" \
  < "${DDL_DIR}/all_tables.sql"

echo ""
echo "Tables in ${BQ_DATASET}:"
bq ls --project_id="${GCP_PROJECT}" "${BQ_DATASET}" | head -40

echo ""
echo "Setup complete. Next: bash scripts/02_generate_and_load_data.sh"
