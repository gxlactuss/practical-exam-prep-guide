#!/usr/bin/env bash
# Build the lab guide PDFs with tectonic. Output goes to Notes/build/.
# Usage: Scripts/build.sh [DS|DBMS]   (no argument builds both)
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OUT="$ROOT/Notes/build"
mkdir -p "$OUT"
for s in ${1:-DS DBMS}; do
  echo "==> Building $s"
  (cd "$ROOT/Notes/$s" && tectonic --keep-logs -o "$OUT" "$s-Lab.tex")
done
