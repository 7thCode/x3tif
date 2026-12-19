# 生データの変換

X3F のセンサー値を、現像せずに 16bit・3 チャンネルの Deflate 圧縮 TIFF に書き出す。値はビット深度分だけ左シフトして 16bit 全域に広げるだけで無損失、倍率は XMP の `x3f:RawScale` に残る。

## Sub-features

- `raw-write` 生データモードで TIFF が書き出される。
- `raw-scale` 倍率が XMP に記録され、現像処理(黒レベル・WB・ガンマ)が混ざらない。
- `raw-no-overwrite` 既存の `.tif` は上書きされない(アプリ経由。`backend-commands.md`)。

## How to get to it (user POV)

- アプリのウィンドウで「生データ」を選び「保存」または「すべて保存」(`gui-drop-save.md`)。
- 検証用 CLI: `x3tif <in.x3f> <out.tif> raw`。

## Driving it with x3tif CLI

Preconditions:

- `scripts/doctor.sh` が全部 OK。`RUN` を決めてある。

- **書き出す。** `scripts/run-convert.sh $RUN dp0-raw "dp0 quattro/_P0Q0301" raw`。`exit=0`、`src-tauri/target/verify/$RUN/dp0-raw.tif` ができる(dp0 Quattro で約 59MB、20 秒前後)。
- **タグを見る。** `$RUN/dp0-raw.tiffinfo.txt` に `Bits/Sample: 16`、`Samples/Pixel: 3`、`Compression Scheme: AdobeDeflate`、`Model: dp0 Quattro`、`Software: x3tif <バージョン>`、幅 5424 × 高さ 3616 がある。
- **倍率を見る。** `tiffinfo src-tauri/target/verify/$RUN/dp0-raw.tif | grep -E 'OutputMode|RawScale'`。`x3f:OutputMode="raw"` と `x3f:RawScale="4"`(14bit 機は ×4)がある。ここで必ず実行すること: cleanup の前に取る(cleanup は TIFF を消す)。
- **現像が混ざっていない。** 同じ X3F の `developed` 出力と比べて、`tiffinfo` に `ICC Profile` の行が無い(現像出力には `ICC Profile: <present>, 488 bytes` が出る。2025-12-19 に両方を確認)ことを確かめる。
- **Proof.** `$RUN/dp0-raw.log`(コマンド行・`exit=0`)、`$RUN/dp0-raw.tiffinfo.txt`、上の `grep` の出力を `$RUN/dp0-raw.xmp.txt` に保存する。

## Gotchas

- 出力は有効画像領域(遮光帯を除く)に切り出す。元のセンサー全体の寸法とは違う。
- Quattro は下 2 層が 1/2 解像度で、出力は上層に合わせた双一次補間。「無損失」はセンサー値に対する話。
- 画素値が元と完全一致することの確認は、参照実装(x3f_tools)との比較で行われていて、この手順では確かめない。ここで言えるのは、タグ・倍率・ICC 無し・Deflate まで。
- CLI は出力ファイルを先に作る。失敗すると 0 バイトの `.tif` が残る(`reject-bad-input.md`)。
