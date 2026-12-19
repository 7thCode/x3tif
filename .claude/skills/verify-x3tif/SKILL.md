---
name: verify-x3tif
description: x3tif(Sigma Foveon X3F → 16bit TIFF の Tauri デスクトップアプリ)の動作を実サンプルで証明する。X3F の変換・プレビュー・Photo Pro との画素比較・壊れた入力の拒否・アプリ本体のバックエンドを、検証用 CLI(x3tif / tiffcmp)と cargo test で駆動する。変換・現像・色や画質・保存まわりを変えたあと「動くか」「色は崩れていないか」を示したいときに使う。GUI(ドロップ → 調整 → 保存)の手順も features/gui-drop-save.md にある。
---

# x3tif の検証

主に触る面は **X3F を変換する core**(`x3tif_core`)と、それを呼ぶ **Tauri バックエンド**(`src-tauri/src/lib.rs`)。
core には検証用 CLI が 2 つある(`x3tif` = 変換/プレビュー、`tiffcmp` = 2 つの TIFF の画素比較)ので、**まずそれで駆動する**。
GUI(`src/index.html`、WebView)は macOS では CDP で繋げず、ドロップが必要なので別枠(`features/gui-drop-save.md`)。

機能ごとの手順と合格条件は `features/README.md` が索引。**証明は索引にある機能のうち該当するものを全部**やる(1 つの入口だけで済ませない)。

## 前提(実サンプル)

- サンプルは `~/Desktop/sample/<dp0 quattro|dp1 merrill|sd quattro>/`。X3F と Photo Pro の TIFF(`*_quattro.tif` / `*_merrill.tif` / `*_sd.tif`)の組。**リポジトリには無い**(CLAUDE.md の規約)。
- X3F は 50〜60MB、出力 TIFF は 60〜90MB。**元のサンプルディレクトリに書き込まない**。`scripts/run-convert.sh` は作業コピーを使う。
- 色・画質の判断は Photo Pro との比較(`tiffcmp`)でする。複数枚・機種別に見る(CLAUDE.md「色・画質の作業ルール」)。1 枚の数値で結論しない。

## Launch(ビルド)

常駐プロセスは無い。CLI を 1 回ビルドして、変換ごとに起動する。

```bash
.claude/skills/verify-x3tif/scripts/build.sh      # debug ビルド。数秒。release は LTO で遅いので使わない
```

`Cargo.lock` が変わったら失敗扱い(依存を変えていないのに差分が出たら `git checkout Cargo.lock`)。

## Doctor(最初と、何かおかしいとき)

```bash
.claude/skills/verify-x3tif/scripts/doctor.sh     # 読み取り専用。NG があれば exit 1
```

CLI がソースより古くないか、サンプルが 3 機種そろっているか、`tiffinfo` があるか、`Cargo.lock` が無傷かを見る。

## Drive

```bash
RUN=$(date +%Y%m%d-%H%M%S)                         # 実行ごとに 1 つ。証跡の置き場の名前
S=.claude/skills/verify-x3tif/scripts
$S/run-convert.sh $RUN dp0-raw "dp0 quattro/_P0Q0301" raw
$S/run-convert.sh $RUN dp0-dev "dp0 quattro/_P0Q0301" developed auto adobe   # [ev|auto [srgb|adobe [grain 0〜1]]]
$S/run-convert.sh $RUN dp0-pv  "dp0 quattro/_P0Q0301" preview                # [ev [max_side]] → PNG
src-tauri/target/debug/examples/tiffcmp "$HOME/Desktop/sample/dp0 quattro/_P0Q0301_quattro.tif" \
  src-tauri/target/verify/$RUN/dp0-dev.tif | tee src-tauri/target/verify/$RUN/dp0-dev.tiffcmp.txt
```

- `run-convert.sh <run-id> <label> <機種ディレクトリ/ファイル名(拡張子なし)> <x3tif の引数>` が、ログ・終了コード・`tiffinfo` を証跡に残す。
- 変換 1 枚で 20 秒前後(dp0 Quattro、debug ビルド)。待つ。進捗は出ない。
- アプリ本体のバックエンド(保存先の命名、上書きしない、プレビューのキャッシュ、設定ファイル)は `X3TIF_SAMPLE=<X3F> cargo test -p x3tif real_sample`(約 45 秒)。`features/backend-commands.md`。
- 機能ごとの具体的なコマンドと合格条件は `features/*.md`。

## Evidence

- 置き場: `src-tauri/target/verify/<run-id>/`(`target/` は git 管理外。**cleanup でも消えない**)。
- 残すもの: `*.log`(コマンド行・`time`・終了コード)、`*.tiffinfo.txt`(TIFF のタグ)、`*.tiffcmp.txt`(Photo Pro との差)、`*.png`(プレビュー)。
- 証明の基準:
  - **実際の経路を通す**。内部関数の直呼びや生成した合成データで代用しない(単体テストは別の仕事)。
  - コマンドと、結果の状態の両方を残す(コマンド行 + 終了コード + 出力ファイルのタグ/画素)。
  - 副作用も見る: 出力 `.tif` の有無・名前、`.part` が残っていないこと、元ファイルが変わっていないこと。
  - 画質は数値で言う(`tiffcmp` の RMSE と R−G / B−G のずれ)。「見た目が良さそう」は証明にしない。
  - PNG は `Read` で開いて、画像が破綻していない(真っ黒・縞・色かぶりが無い)ことも目で見る。

## Cleanup

```bash
.claude/skills/verify-x3tif/scripts/cleanup.sh $RUN   # 作業コピーの X3F・大きな TIFF・.part を消し、証跡は残す
```

- 起動するプロセスは CLI だけで、終了すれば残らない。`tauri dev` を使った場合は、**自分が起動した PID だけ**を止める(プロセス名で kill しない)。
- `~/Desktop/sample` は消さない・書かない。うっかりそこへ `.tif` を出したら、自分が作ったファイルだけ(`ls -lt` で時刻を確認)を消す。
- `~/Library/Application Support/com.7thcode.x3tif/settings.json`(GUI の「既定値として保存」)は、GUI 検証前の中身を控えて、終わったら戻す。

## この環境で分かっている制約

- 対象外機種(SD9〜SD15、SD1)の実サンプルは手元に無い。拒否の挙動は `cargo test`(合成データ)で守られている。実機で確かめたと書かない。
- DP2 / DP3 Merrill、dp1〜dp3 Quattro、sd Quattro H は Photo Pro の参照が無い。`tiffcmp` の合否は 3 機種(dp0 Quattro / DP1 Merrill / sd Quattro)の範囲で言う。
- GUI は WebView のため自動化の足場が無い。`features/gui-drop-save.md` は computer-use 前提で、未実行の手順として書いてある。
