#!/usr/bin/env bash
# 検証用 CLI(x3tif / tiffcmp)を debug プロファイルでビルドする。
# release は opt-level=z + LTO で遅いので使わない。debug でも core は opt-level=3(Cargo.toml)。
# 出力先は .cargo/config.toml の target-dir により src-tauri/target/。
set -eu
cd "$(git -C "$(dirname "$0")" rev-parse --show-toplevel)"
cargo build -q -p x3tif-core --example x3tif --example tiffcmp
git diff --quiet -- Cargo.lock || { echo "NG: Cargo.lock が変わった。git checkout Cargo.lock で戻すこと"; exit 1; }
ls -la src-tauri/target/debug/examples/x3tif src-tauri/target/debug/examples/tiffcmp
