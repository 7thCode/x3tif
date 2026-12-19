# プレビュー

X3F を縮小して表示用の PNG にする。露出は自動(カメラが記録した JPEG プレビューに合わせる)か EV 指定で、使った露出と WB が分かる。

## Sub-features

- `pv-png` 縮小 PNG が出る(既定は長辺 1000px)。
- `pv-exposure` 露出が自動なら、使った EV が出力される。EV を渡すとそれが使われる。
- `pv-wb` 使った WB の名前が出る。

## How to get to it (user POV)

- アプリにファイルをドロップ、または右の一覧から選ぶと中央に表示される。下の行に「サイズ・露出・WB」が出る。
- 検証用 CLI: `x3tif <in.x3f> <out.png> preview [ev [max_side]]`。

## Driving it with x3tif CLI

Preconditions:

- `scripts/doctor.sh` が全部 OK。`RUN` を決めてある。

- **既定のプレビュー。** `scripts/run-convert.sh $RUN dp0-pv "dp0 quattro/_P0Q0301" preview`。`exit=0`。ログに `1000x667 ev +0.00 wb ColorTemp 5000K` のような 1 行が出る(幅・高さ・露出・WB)。`file src-tauri/target/verify/$RUN/dp0-pv.png` が `PNG image data, 1000 x 667, 8-bit/color RGB`。
- **目で見る。** `Read` で `dp0-pv.png` を開く。被写体が写っていて、真っ黒・縞・極端な色かぶりが無い。
- **サイズ指定。** `scripts/run-convert.sh $RUN dp0-pv300 "dp0 quattro/_P0Q0301" preview 0 300`。長辺が 300px(`1000` のところが `300`)。
- **EV 指定。** `... preview 1.0`。ログの `ev` が `+1.00`。`dp0-pv.png` より明るい(`magick` の `-format '%[fx:mean]' info:` で平均が大きくなる)。
- **Proof.** `$RUN/dp0-pv*.log` と PNG(PNG は cleanup 後も残る)。

## Gotchas

- 引数の `ev` が数値でないと自動に戻る(エラーにならない)。`preview 0 300` の `0` は 0 EV の指定。
- CLI のプレビューは設定ファイルを読まず、既定のチューニングで描く。アプリの画面は、画面の設定で描く。
- 粒状感はプレビューに反映されない(保存する TIFF にだけ効く)。プレビューでノイズや粒状感を判断しない。
- 機種によっては固定露出(Photo Pro に合わせた値)で、`ev` が自動でも 0 以外にならないことがある(dp0 Quattro は 0、sd Quattro は +1.0)。
