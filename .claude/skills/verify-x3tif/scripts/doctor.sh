#!/usr/bin/env bash
# 読み取り専用。「この checkout で検証を始めてよいか」を答える。何も作らず、何も消さない。
# 使い方: .claude/skills/verify-x3tif/scripts/doctor.sh
set -u
ROOT="$(git -C "$(dirname "$0")" rev-parse --show-toplevel)" || { echo "NG: git リポジトリの外"; exit 1; }
cd "$ROOT"
BIN=src-tauri/target/debug/examples
SAMPLE="$HOME/Desktop/sample"
ng=0
ok()  { echo "OK : $*"; }
bad() { echo "NG : $*"; ng=1; }

echo "repo   : $ROOT  branch=$(git branch --show-current)  rev=$(git rev-parse --short HEAD)"
[ -z "$(git status --short -- core src-tauri/src src)" ] && ok "core/src-tauri/src/src に未コミットの変更なし" || echo "WARN: ソースに未コミットの変更あり(検証対象はこの作業ツリー)"
command -v cargo >/dev/null && ok "cargo $(cargo --version | cut -d' ' -f2)" || bad "cargo が無い"
command -v tiffinfo >/dev/null && ok "tiffinfo あり" || bad "tiffinfo が無い(brew install libtiff)"
command -v magick >/dev/null && ok "magick あり" || echo "WARN: magick が無い(画像の目視確認を省略)"
for b in x3tif tiffcmp; do
  if [ -x "$BIN/$b" ]; then
    # 古いバイナリで検証しないよう、core のソースより新しいことを確かめる
    if [ -n "$(find core/src core/examples -name '*.rs' -newer "$BIN/$b" 2>/dev/null | head -1)" ]; then
      bad "$BIN/$b がソースより古い → scripts/build.sh"
    else ok "$BIN/$b は最新"; fi
  else bad "$BIN/$b が無い → scripts/build.sh"; fi
done
for d in "dp0 quattro" "dp1 merrill" "sd quattro"; do
  n=$(find "$SAMPLE/$d" -maxdepth 1 -iname '*.x3f' 2>/dev/null | wc -l | tr -d ' ')
  [ "$n" -gt 0 ] && ok "サンプル $d: X3F $n 枚" || bad "サンプル $d が無い($SAMPLE/$d)"
done
git diff --quiet -- Cargo.lock && ok "Cargo.lock は未変更" || bad "Cargo.lock に差分(意図しない更新なら git checkout Cargo.lock)"
exit $ng
