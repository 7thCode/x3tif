#!/usr/bin/env bash
# 検証が作った大きな一時物(X3F の作業コピー、数十〜百 MB の TIFF、.part)だけを消す。
# 証跡(*.log *.txt *.png)は残す。~/Desktop/sample には触れない。プロセスは殺さない(CLI は終了済みのはず)。
# 使い方: cleanup.sh <run-id>
set -eu
[ $# -eq 1 ] || { sed -n '2,5p' "$0"; exit 2; }
cd "$(git -C "$(dirname "$0")" rev-parse --show-toplevel)"
OUT="src-tauri/target/verify/$1"
[ -d "$OUT" ] || { echo "run が無い: $OUT"; exit 2; }
rm -rf "$OUT/work"
find "$OUT" -maxdepth 1 \( -name '*.tif' -o -name '*.part' \) -delete
echo "残した証跡:"; ls -la "$OUT"
