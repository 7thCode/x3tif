# アプリ本体のバックエンド

アプリが画面の操作から呼ぶ 4 つのコマンド(`preview`、`convert`、`get_settings`、`save_settings`)の挙動。保存先は入力と同じフォルダ、既存の `.tif` は上書きせず `-1`, `-2` を付ける、失敗しても `.part` や空の `.tif` を残さない、プレビューは同じファイルなら復号をやり直さない、設定は壊れていても既定値に戻る。

## Sub-features

- `be-convert-real` 実サンプルを変換でき、進捗が 0 から 1 へ単調に増え、先頭が TIFF のバイト列(`II*\0`)になる。
- `be-no-overwrite` 同じ入力をもう一度変換すると `-1` が付く。
- `be-no-leftover` 失敗した変換のあとに `.tif` / `.part` が無い。
- `be-preview-cache` 同じファイルの 2 回目のプレビューは、スライダーだけの再現像で、復号済みデータを使い回す。
- `be-settings` 設定の保存と読み込み、壊れた設定ファイルの扱い。

## How to get to it (user POV)

- 画面で「保存」「すべて保存」(`convert`)、スライダー操作(`preview`)、「既定値として保存」(`save_settings`)、起動時(`get_settings`)。
- 検証: `cargo test -p x3tif`(`src-tauri/src/lib.rs` の `tests`)。

## Driving it with cargo test

Preconditions:

- `scripts/doctor.sh` が全部 OK。`RUN` を決めてある。

- **実サンプルのテスト。** `X3TIF_SAMPLE="$HOME/Desktop/sample/dp0 quattro/_P0Q0301.X3F" cargo test -p x3tif real_sample -- --nocapture 2>&1 | tee src-tauri/target/verify/$RUN/backend-real.log`。`previews_a_real_sample_and_reuses_the_decoded_file ... ok` と `converts_a_real_sample_when_provided ... ok`、`test result: ok. 2 passed`(約 45 秒)。
- **失敗時に何も残らない / 上書きしない / 設定の扱い。** `cargo test -p x3tif 2>&1 | tee src-tauri/target/verify/$RUN/backend-all.log`。`invalid_input_leaves_no_files_behind`、`output_path_never_overwrites`、`settings_round_trip_and_default_to_the_calibration`、`damaged_or_hostile_settings_never_reach_the_developer` が `ok`。
- **Proof.** 2 つのログ。テスト名が `ok` で並んでいること、`failed` が 0 であること。

## Gotchas

- `X3TIF_SAMPLE` が無いと、実サンプルのテストは何もせずに `ok` で終わる(早期 return)。`2 passed` のログに、実行時間が数十秒かかっていることが出ているか確かめる。0.00s なら実サンプルを通っていない。
- このテストは `cargo test` であり、画面からの操作ではない。画面の経路は `gui-drop-save.md`。
- テストは一時ディレクトリにコピーして実行する。サンプルのディレクトリには何も作られない。
- `Cargo.lock` が変わっていないことを、テストのあとに `git diff --quiet -- Cargo.lock` で確かめる。
