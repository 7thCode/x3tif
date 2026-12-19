# x3tif 検証マップ

x3tif のユーザーから見える挙動を検証するための、保守される手順書。駆動する前に索引を読み、該当する機能ファイルを手順として使う。

## 基本の前提

- `scripts/doctor.sh` が全部 OK になってから始める(CLI が最新、サンプルが 3 機種そろっている、`Cargo.lock` が無傷)。
- 実行ごとに `RUN=$(date +%Y%m%d-%H%M%S)` を決め、証跡は `src-tauri/target/verify/$RUN/` に置く。
- サンプルは `~/Desktop/sample/<機種>/`。元ディレクトリへは書かない。`scripts/run-convert.sh` が作業コピーを使う。
- 変換コマンドは書かれた引数のまま使う。`developed auto adobe` の順序を入れ替えない。
- 画質は `tiffcmp` の数値で判断し、複数枚・機種別に見る。

## 駆動の約束

- CLI の終了コードを必ず記録する(`exit=` が `*.log` に入る)。
- 重い処理は 20 秒前後。固定 sleep ではなく、コマンドの終了を待つ。
- 実行したコマンドと、見えた結果を対にして報告する。実行していない経路を「別の経路で確認済み」と言い換えない。

## 証明と未実行の報告

- 出力 TIFF は `tiffinfo` のタグ(幅・高さ・16bit・Deflate・機種)と XMP の `x3f:OutputMode` を残す。
- 画質は `tiffcmp` の「全体 RMSE」「色ずれ R−G / B−G」「RMSE の内訳(低周波/高周波)」を残す。
- 届かなかった経路は、試したコマンドと満たせなかった前提を書く。

## 機能

- [生データの変換](./convert-raw.md) — 無損失の 16bit TIFF、倍率の記録、既存ファイルを上書きしない。
- [見たままの変換と Photo Pro との比較](./convert-developed.md) — 現像出力、色空間、露出、粒状感、`tiffcmp` による画質の合否。
- [プレビュー](./preview.md) — 縮小 PNG、自動露出、WB の表示。
- [壊れた入力と対象外の入力の拒否](./reject-bad-input.md) — X3F でないファイル、途切れたファイル、出力が残らないこと。
- [アプリ本体のバックエンド](./backend-commands.md) — 保存先の命名、`.part` を残さない、プレビューのキャッシュ、設定ファイル。
- [GUI: ドロップ → 調整 → 保存](./gui-drop-save.md) — 画面からの一連の操作(computer-use、未実行)。
