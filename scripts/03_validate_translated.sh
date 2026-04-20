#!/usr/bin/env bash
# Validates each translated view: tries to create it as a view in BQ,
# then SELECT * LIMIT 5 from it. Captures errors into validation/ for the report.
#
# Expected flow:
#   1. After running the Translator UI, save each output to:
#        translated/01_dim_stockmovetime.sql
#        translated/02_dim_country.sql
#        ...
#   2. If manual fixes were needed, save the corrected version to:
#        fixes/01_dim_stockmovetime.sql
#        ...
#      (fixes/ takes precedence over translated/ when present)
#   3. Run this script. It prints PASS/FAIL per view and writes validation/*.log.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=../config.sh
source "${SCRIPT_DIR}/../config.sh"

mkdir -p "${VALIDATION_DIR}"

VIEWS=(
  "01_dim_stockmovetime"
  "02_dim_country"
  "03_dim_address"
  "04_dim_aussendienst_ass"
  "05_dim_vat"
  "06_dim_businesstype"
)

PASS=0
FAIL=0

for v in "${VIEWS[@]}"; do
  # Prefer fixes/ over translated/
  if [[ -f "${POC_ROOT}/fixes/${v}.sql" ]]; then
    SRC="${POC_ROOT}/fixes/${v}.sql"
    ORIGIN="fixes"
  elif [[ -f "${TRANSLATED_DIR}/${v}.sql" ]]; then
    SRC="${TRANSLATED_DIR}/${v}.sql"
    ORIGIN="translated"
  else
    echo "[SKIP] ${v} — no translated or fixed SQL found"
    continue
  fi

  LOG="${VALIDATION_DIR}/${v}.log"
  echo "[RUN ] ${v}  (from ${ORIGIN})" | tee "${LOG}"

  # Step 1: try to create/replace the view
  if bq query --project_id="${GCP_PROJECT}" --nouse_legacy_sql \
      --location="${BQ_LOCATION}" < "${SRC}" >> "${LOG}" 2>&1; then
    CREATE_OK=1
  else
    CREATE_OK=0
  fi

  # Step 2: if create succeeded, try SELECT
  if [[ $CREATE_OK -eq 1 ]]; then
    VIEW_NAME=$(grep -oiE 'CREATE (OR REPLACE )?VIEW [^ ]+' "${SRC}" | head -1 \
                | awk '{print $NF}' | tr -d '`[]')
    if [[ -n "${VIEW_NAME}" ]]; then
      if bq query --project_id="${GCP_PROJECT}" --nouse_legacy_sql --format=csv --quiet \
          "SELECT COUNT(*) FROM \`${VIEW_NAME}\` LIMIT 5" >> "${LOG}" 2>&1; then
        echo "[PASS] ${v}" | tee -a "${LOG}"
        PASS=$((PASS+1))
        continue
      fi
    fi
  fi

  echo "[FAIL] ${v} — see ${LOG}" | tee -a "${LOG}"
  FAIL=$((FAIL+1))
done

echo ""
echo "=============================================="
echo "  Summary: ${PASS} pass, ${FAIL} fail"
echo "  Logs:    ${VALIDATION_DIR}/"
echo "=============================================="
