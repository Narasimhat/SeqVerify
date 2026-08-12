#!/usr/bin/env bash
# Download public SeqVerify paper WGS from PRJNA1019637
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OUT="${ROOT}/sra"
mkdir -p "$OUT"

if ! command -v prefetch >/dev/null 2>&1; then
  echo "prefetch not found. Install sra-tools (bioconda) and ensure it is on PATH." >&2
  exit 1
fi

# Parental Mycoplasma+/dup(12p), then edited lines
RUNS=(
  SRR26182329
  SRR26182328
  SRR26182327
  SRR26182326
)

# Optional: pass run accessions as args to download a subset
if [[ $# -gt 0 ]]; then
  RUNS=("$@")
fi

for acc in "${RUNS[@]}"; do
  echo "[$(date -Is)] prefetch ${acc}"
  prefetch "${acc}" --max-size 50G -O "${OUT}"
done

echo "[$(date -Is)] done. Files under ${OUT}"
ls -lh "${OUT}"
