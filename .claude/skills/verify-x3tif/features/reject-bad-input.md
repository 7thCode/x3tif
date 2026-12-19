# 壊れた入力と対象外の入力の拒否

X3F でないファイル、途切れた X3F、対象外の旧機種(SD9〜SD15、SD1)は、変換せずにエラーを返す。アプリは失敗した変換のあとに `.tif` も `.part` も残さない。

## Sub-features

- `bad-not-x3f` 拡張子が `.x3f` でないファイルを断る。
- `bad-garbage` 拡張子だけ `.x3f` の中身違いを断る。
- `bad-truncated` 途切れた X3F を断る(panic や巨大確保をしない)。
- `bad-unsupported` 対象外機種を断る(緩めない)。

## How to get to it (user POV)

- アプリに壊れたファイルをドロップして保存すると、一覧の行に赤いエラーが出る(`gui-drop-save.md`)。X3F 以外は「X3F 以外のファイルは無視しました」。
- 検証用 CLI: `x3tif <in.x3f> <out.tif> raw` に壊れたファイルを渡す。

## Driving it with x3tif CLI

Preconditions:

- `scripts/doctor.sh` が全部 OK。`RUN` を決めてある。作業は `src-tauri/target/verify/$RUN/work/` の中だけで行う。

- **中身違い。** `mkdir -p src-tauri/target/verify/$RUN/work && echo notx3f > src-tauri/target/verify/$RUN/work/bad.x3f && src-tauri/target/debug/examples/x3tif src-tauri/target/verify/$RUN/work/bad.x3f src-tauri/target/verify/$RUN/work/bad.tif raw; echo "exit=$?"`。標準エラーに日本語のエラー(`X3F ファイルではありません`)、`exit=1`。パニックのバックトレースが出ない。
- **途切れた X3F。** サンプルの先頭 1MB だけを作業コピーにする: `head -c 1048576 "$HOME/Desktop/sample/dp0 quattro/_P0Q0301.X3F" > src-tauri/target/verify/$RUN/work/trunc.x3f`、同様に `x3tif` へ。`exit=1`、標準エラーは `error: ファイルが途中で切れています`(2025-12-19 実測)。`panicked` も `memory allocation` も出ない。
- **使い方エラー。** 引数なしで実行すると `usage:` と `exit=2`。
- **Proof.** コマンド行・標準エラー・`exit=` を `$RUN/bad-*.log` に `tee` して残す。

## Gotchas

- **CLI は出力ファイルを先に作る**ので、失敗しても 0 バイトの `bad.tif` が残る。これは CLI(`core/examples/x3tif.rs`)の挙動で、アプリの変換(`convert_file`)は失敗時に出力も `.part` も消す。アプリ側の「残らない」ことは `backend-commands.md` で確かめる。CLI の残り物を、アプリの不具合として報告しない。
- 対象外機種の実サンプルが手元に無い。`bad-unsupported` はこの手順では駆動できない。`cargo test -p x3tif-core` の合成データのテストが守っている。「実機で確かめた」と書かない。
- 作業は `work/` の中で行う。サンプルのディレクトリに壊れたファイルを置かない。
