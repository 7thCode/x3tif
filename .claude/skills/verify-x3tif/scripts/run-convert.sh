#!/usr/bin/env bash
# サンプルの X3F を作業コピーにして x3tif CLI で変換し、証跡を残す。元のサンプルには書き込まない。
# 使い方: run-convert.sh <run-id> <label> <サンプル相対パス(拡張子なし)> <x3tif の引数 ...>
# 例    : run-convert.sh 20251219-1 dp0-raw "dp0 quattro/_P0Q0301" raw
#         run-convert.sh 20251219-1 dp0-dev "dp0 quattro/_P0Q0301" developed auto adobe
#         run-convert.sh 20251219-1 dp0-pv  "dp0 quattro/_P0Q0301" preview      # PNG を出す
# 証跡: src-tauri/target/verify/<run-id>/<label>.{tif|png,log,tiffinfo.txt}。終了コードをそのまま返す。
set -u
[ $# -ge 4 ] || { sed -n '2,8p' "$0"; exit 2; }
RUN="$1" LABEL="$2" REL="$3"; shift 3
cd "$(git -C "$(dirname "$0")" rev-parse --show-toplevel)"
OUT="src-tauri/target/verify/$RUN"; mkdir -p "$OUT/work"
SRC=$(find "$HOME/Desktop/sample/$(dirname "$REL")" -maxdepth 1 -iname "$(basename "$REL").x3f" | head -1)
[ -n "$SRC" ] || { echo "NG: サンプルが無い: $REL"; exit 2; }
IN="$OUT/work/$(basename "$REL").x3f"; [ -f "$IN" ] || cp "$SRC" "$IN"
EXT=tif; [ "${1:-}" = preview ] && EXT=png
FILE="$OUT/$LABEL.$EXT"
echo "+ x3tif $(basename "$IN") $FILE $*" | tee "$OUT/$LABEL.log"
/usr/bin/time -p src-tauri/target/debug/examples/x3tif "$IN" "$FILE" "$@" >>"$OUT/$LABEL.log" 2>&1
code=$?
echo "exit=$code" | tee -a "$OUT/$LABEL.log"
[ "$EXT" = tif ] && [ -s "$FILE" ] && tiffinfo "$FILE" 2>&1 | grep -v -E '^\s*<|^\s*$' > "$OUT/$LABEL.tiffinfo.txt"
tail -n 6 "$OUT/$LABEL.log"
exit $code
