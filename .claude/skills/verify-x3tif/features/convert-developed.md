# 見たままの変換と Photo Pro との比較

X3F を、黒レベル減算・WB・色マトリクス・露出・トーンカーブ・ガンマ・(機種により)シェーディング補正と仕上げ・ノイズ除去を通した「見たまま」の 16bit TIFF にする。色空間は sRGB か Adobe RGB で、ICC プロファイルを埋め込む。Photo Pro が書き出した TIFF と画素単位で比べて、画質が崩れていないことを数値で示す。

## Sub-features

- `dev-write` 見たままで書き出せる(既定: 露出 auto・sRGB)。
- `dev-colorspace` 色空間 `srgb` / `adobe` で ICC が変わる。
- `dev-exposure` 露出を EV で固定できる(`developed 0.5`)。
- `dev-grain` 粒状感 0〜1(Quattro・DP Merrill)。
- `dev-vs-photopro` `tiffcmp` で Photo Pro との差を測る。

## How to get to it (user POV)

- アプリで「見たまま」(既定)を選び、WB・色空間・露出・赤・青・トーン・粒状感を調整して「保存」。
- 検証用 CLI: `x3tif <in.x3f> <out.tif> developed [ev|auto [srgb|adobe [grain]]]`。

## Driving it with x3tif CLI

Preconditions:

- `scripts/doctor.sh` が全部 OK。`RUN` を決めてある。
- Photo Pro の参照 TIFF が、同じ撮影のサンプルにある(`~/Desktop/sample/<機種>/_XXXX_<quattro|merrill|sd>.tif`)。

- **書き出す(Adobe RGB)。** `scripts/run-convert.sh $RUN dp0-dev "dp0 quattro/_P0Q0301" developed auto adobe`。`exit=0`。`$RUN/dp0-dev.tiffinfo.txt` に 16bit・3 サンプル・AdobeDeflate、`x3f:OutputMode="developed"`(XMP)、`x3f:ColorSpace="AdobeRGB"`、`x3f:WhiteBalance` があり、`tiffinfo` に `ICC Profile: <present>, 488 bytes` が出る。
- **Photo Pro と比べる。** `src-tauri/target/debug/examples/tiffcmp "$HOME/Desktop/sample/dp0 quattro/_P0Q0301_quattro.tif" src-tauri/target/verify/$RUN/dp0-dev.tif | tee src-tauri/target/verify/$RUN/dp0-dev.tiffcmp.txt`。`exit=0`。
- **合格の目安(`_P0Q0301`、Adobe RGB、2025-12-19 の実測)。** 全体 RMSE 3.63/255、色ずれ R−G +0.06 / B−G −0.85、低周波 2.38 / 高周波 2.75。README の表(`_P0Q0301` は 3.91)と同じ桁。色や仕上げを変えたあとは、**変更前の同じ枚数・同じ機種の値と並べて**、悪化していないことを言う。
- **機種を変えて繰り返す。** DP1 Merrill は `"dp1 merrill/_P1M1980"`(参照 `_P1M1980_merrill.tif`)、sd Quattro は `"sd quattro/_SDI0784"`(参照 `_SDI0784_sd.tif`)。README の「機種ごとの結果」表の RMSE と並べる(Merrill 4〜7、sd Quattro 5〜9 の範囲)。1 機種・1 枚だけで色の結論を出さない。
- **露出の固定。** `scripts/run-convert.sh $RUN dp0-ev "dp0 quattro/_P0Q0301" developed 0.5`。XMP の `x3f:ExposureEV="0.50,0.50,0.50"`(3 値)。
- **粒状感。** `scripts/run-convert.sh $RUN sd-grain "sd quattro/_SDI0784" developed auto adobe 0.5`。`tiffcmp` の RMSE は 0 のときより大きくなる(README: sd Quattro は 0 で 6.09、0.5 で 6.70、1 で 7.74)。
- **Proof.** `$RUN/*.log`、`*.tiffinfo.txt`、`*.tiffcmp.txt` に、機種・ファイル・色空間・RMSE・色ずれが入っている。

## Gotchas

- `tiffcmp` の第 1 引数が Photo Pro、第 2 引数が x3tif。逆にすると差の符号が反転する。
- 色空間が違うと、`tiffcmp` は x3tif 側を参照の色空間へ変換してから比べる(出力にその旨が出る)。Photo Pro の参照は Adobe RGB。揃えるなら `adobe` で書き出す。
- 自動露出の差が絶対値に混ざる。判断は R−G・B−G のずれと RMSE で行い、チャンネル平均の絶対値は使わない。
- debug ビルドでも結果の画素は release と同じ。速度だけが違う。速度の測定には使わない。
- 縦位置の写真は Orientation タグで示す。`tiffcmp` が両方を正立させて比べる。
- 校正値が無いファイルは生データしか変換できない(現像はエラー)。
