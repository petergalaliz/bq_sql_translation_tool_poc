#!/usr/bin/env bash
# Removes the dataset and all tables. Use when the PoC is complete.
#
# Usage:
#   bash scripts/99_teardown.sh           # prompts for confirmation
#   bash scripts/99_teardown.sh --force   # skip prompt
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=../config.sh
source "${SCRIPT_DIR}/../config.sh"

if [[ "${1:-}" != "--force" ]]; then
  read -rp "Delete ${GCP_PROJECT}:${BQ_DATASET} and ALL tables? [y/N] " ans
  [[ "${ans}" == "y" || "${ans}" == "Y" ]] || { echo "Cancelled."; exit 0; }
fi

bq rm -r -f --project_id="${GCP_PROJECT}" "${BQ_DATASET}"
echo "Dataset ${BQ_DATASET} deleted."
