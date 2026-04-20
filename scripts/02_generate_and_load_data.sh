#!/usr/bin/env bash
# Generates dummy seed data at the requested scale and loads it into BQ.
#
# Usage:
#   bash scripts/02_generate_and_load_data.sh                 # minimal (default)
#   bash scripts/02_generate_and_load_data.sh minimal
#   bash scripts/02_generate_and_load_data.sh medium
#   bash scripts/02_generate_and_load_data.sh realistic
#   SCALE=medium bash scripts/02_generate_and_load_data.sh
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=../config.sh
source "${SCRIPT_DIR}/../config.sh"

# Allow first positional arg to override SCALE
if [[ $# -ge 1 ]]; then
  SCALE="$1"
fi

echo "=============================================="
echo "  D-07 PoC — load dummy data (scale: ${SCALE})"
echo "=============================================="

SEED_FILE="${DATA_DIR}/seed_${SCALE}.sql"

echo "Generating ${SEED_FILE}..."
python3 "${DATA_DIR}/generate.py" --scale "${SCALE}" --out "${SEED_FILE}"

echo "Truncating existing data (keeping schema)..."
TABLES=$(bq ls --project_id="${GCP_PROJECT}" --format=prettyjson "${BQ_DATASET}" \
  | python3 -c "import sys, json; [print(t['tableReference']['tableId']) for t in json.load(sys.stdin) if t.get('type') == 'TABLE']")

for t in $TABLES; do
  bq query --project_id="${GCP_PROJECT}" --nouse_legacy_sql \
    "TRUNCATE TABLE \`${GCP_PROJECT}.${BQ_DATASET}.${t}\`" >/dev/null
done

echo "Loading seed data..."
bq query --project_id="${GCP_PROJECT}" --nouse_legacy_sql \
  --location="${BQ_LOCATION}" \
  < "${SEED_FILE}"

echo ""
echo "Row counts:"
for t in $TABLES; do
  n=$(bq query --project_id="${GCP_PROJECT}" --nouse_legacy_sql --format=csv --quiet \
    "SELECT COUNT(*) FROM \`${GCP_PROJECT}.${BQ_DATASET}.${t}\`" | tail -n1)
  printf "  %-50s %s\n" "${t}" "${n}"
done

echo ""
echo "Load complete. Next: open docs/runbook.md and run the Translator."
