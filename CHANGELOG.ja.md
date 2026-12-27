# 変更履歴（この fork の版）

[English](CHANGELOG.md)

この fork（[Nikque/edax_runner](https://github.com/Nikque/edax_runner)）の版だけを日本語で載せています。元の edax_runner の履歴（5.3.0 以前）は [CHANGELOG.md](CHANGELOG.md) にあります。テストと実測の記録は [docs/validation/changelog.ja.md](docs/validation/changelog.ja.md) にあります。

## 5.3.0+nikque.25

同梱の libedax を [Edax 4.5.5 nikque.39](https://github.com/Nikque/edax-reversi-AVX/releases/tag/v4.5.5-nikque.39) に更新しました。タグは `v5.3.0-nikque.25` です。edax_runner の処理は 5.3.0+nikque.24 と同じです。

**変更**

- 同梱の libedax は、book の保存が失敗したときの不具合を直した版です。大きな book を複数のスレッドで保存するとき、メモリが足りないと保存できませんでした（nikque.38 で入った不具合です）。1 つのスレッドで書き出します。（Edax の修正一覧：[nikque.39](https://github.com/Nikque/edax-reversi-AVX/blob/v4.5.5-nikque.39/RELEASE-NOTES.ja.md#v455-nikque39)）
- 勝敗数の表のメモリが足りないとき、その場で終了し、未保存の book を失うことがありました。

**互換性**

- 既存の `learning_list.txt`、`config.ini`、`eval.dat`、book を引き続き使えます。
- 探索の結果と、学習でできる book は、前の版と同じです。

**未確認**：Linux・macOS の実機での実行。

## 5.3.0+nikque.24

同梱の libedax を更新し、長い `learning_list.txt` を使うときの edax_runner の処理を速くしました。タグは `v5.3.0-nikque.24`、libedax：[Edax 4.5.5 nikque.38](https://github.com/Nikque/edax-reversi-AVX/releases/tag/v4.5.5-nikque.38)。

**変更**

- 同梱の libedax は、大きな book の読み込み、negamax、`book fix` などが速くなりました。book のメモリも減りました（1 局面 48 バイト → 32 バイト）。（Edax の修正一覧：[nikque.38](https://github.com/Nikque/edax-reversi-AVX/blob/v4.5.5-nikque.38/RELEASE-NOTES.ja.md#v455-nikque38)）
- 学習が済んだ行を `learning_list.txt` から消す処理を速くしました。10 万行（約 6.8 MB）の一覧で 640 行を 32 行ずつ消すと、edax_runner の CPU 時間は約 1.5 秒から約 0.61 秒になります。200 行を 1 行ずつ消すと、約 3.8 秒から約 3.0 秒になります。
- 短い一覧では、差はほとんどありません。学習の時間のほとんどは libedax の中の探索と book の処理です。

**互換性**

- `learning_list.txt` と `learned_log.txt` の中身は、前の版と同じ結果になります。
- 既存の `learning_list.txt`、`config.ini`、`eval.dat`、book を引き続き使えます。
- libedax の高速化では、学習でできる book は変わりません（スレッドの数と設定が同じで、`book-reproducible = on` のとき）。
- libedax の探索の不具合の修正で、評価値がまれに変わることがあります。

**未確認**：速さとメモリ、Linux・macOS の実機での実行。

[検証記録](docs/validation/changelog.ja.md#530nikque24)

---

## 5.3.0+nikque.23

同梱の libedax を [Edax 4.5.5 nikque.36](https://github.com/Nikque/edax-reversi-AVX/releases/tag/v4.5.5-nikque.36) に更新しました。タグは `v5.3.0-nikque.23` です。

**変更**

- libedax の選択なしの完全読みは、手を読む順番を nikque.33 の前と同じにします（奥原俊彦さんに知らせていただいた遅れの修正）。fforum-40-59 の完全読みの時間は約 0.94 倍です。（Edax の修正一覧：[nikque.36](https://github.com/Nikque/edax-reversi-AVX/blob/v4.5.5-nikque.36/RELEASE-NOTES.ja.md#v455-nikque36)）
- Windows と Linux の標準版・v3・v4、macOS の Apple silicon 版と Intel 版は、前の版と同じく、各対象のプロファイルを使ってビルドしたライブラリです。

**互換性**

- 既存の `learning_list.txt`、`config.ini`、`eval.dat`、book を引き続き使えます。
- 中盤の探索の結果は前の版と同じです。選択なしの完全読みではノード数が変わりますが、評価値と最善手は変わりません。

**未確認**：速さとメモリ、Linux・macOS の実機での実行、公開の Windows の実行ファイルでの学習。

[検証記録](docs/validation/changelog.ja.md#530nikque23)

---

## 5.3.0+nikque.22

同梱の libedax を [Edax 4.5.5 nikque.35](https://github.com/Nikque/edax-reversi-AVX/releases/tag/v4.5.5-nikque.35) に更新しました。タグは `v5.3.0-nikque.22` です。

**変更**

- libedax の評価関数は AVX2 の gather 命令を使いません（奥原俊彦さんの変更）。AVX2 用の v3 のライブラリで、Edax の中盤の探索の CPU 時間は約 0.90 倍です。（Edax の修正一覧：[nikque.35](https://github.com/Nikque/edax-reversi-AVX/blob/v4.5.5-nikque.35/RELEASE-NOTES.ja.md#v455-nikque35)）
- AVX-512 用の v4 のライブラリは、元の重みの表を解放するので、メモリが約 26 MB 減ります。
- Windows と Linux の標準版・v3・v4、macOS の Apple silicon 版と Intel 版は、前の版と同じく、各対象のプロファイルを使ってビルドしたライブラリです。

**互換性**

- 既存の `learning_list.txt`、`config.ini`、`eval.dat`、book を引き続き使えます。
- 評価の重みは 0〜59 手目のそれぞれでその手の値を使うので、空きの少ない局面の評価値が変わります。低い level の学習では、できる book の内容が変わることがあります。

**未確認**：速さとメモリ、Linux・macOS の実機での実行。

[検証記録](docs/validation/changelog.ja.md#530nikque22)

---

## 5.3.0+nikque.21

同梱の libedax を [Edax 4.5.5 nikque.34](https://github.com/Nikque/edax-reversi-AVX/releases/tag/v4.5.5-nikque.34) に更新しました。タグは `v5.3.0-nikque.21` です。

**変更**

- Windows と Linux の標準版・v3・v4、macOS の Apple silicon 版と Intel 版で、各対象のプロファイルを使ってビルドしたライブラリを同梱します。macOS の2種類は1本のユニバーサルライブラリに収録しました。

**不具合の修正**

- `fix` で定石の一意化に必要な領域を確保できなかった場合も、対称な局面を確認し、到達先が存在しないリンクの削除を続けます。
- libedax は並列探索の開始直前に届いた停止要求を保持します。定石手は合法な手を選べた場合だけ採用します。（Edax の修正一覧：[nikque.34](https://github.com/Nikque/edax-reversi-AVX/blob/d539716eb3f5aa44afe7eca20606e0e03b3b3c0c/RELEASE-NOTES.ja.md#v455-nikque34)）

**互換性**

- 既存の `learning_list.txt`、`config.ini`、`eval.dat`、book を引き続き使えます。修正対象の局面では、修復・学習後の book の内容が変わることがあります。

**未確認**。前版との速度とメモリ使用量の比較、大規模な運用中の book での学習。

[検証記録](docs/validation/changelog.ja.md#530nikque21)

---

## 5.3.0+nikque.20

同梱の libedax を [Edax 4.5.5 nikque.33](https://github.com/Nikque/edax-reversi-AVX/releases/tag/v4.5.5-nikque.33) に更新しました。タグは `v5.3.0-nikque.20` です。

**変更**

- Windows・Linux・macOS 用の libedax 7 本を更新しました。手を読む順番と持ち時間の配り方が変わった版です。（Edax の修正一覧：[nikque.33](https://github.com/Nikque/edax-reversi-AVX/blob/v4.5.5-nikque.33/RELEASE-NOTES.ja.md#v455-nikque33)）
- 同梱の `config.ini` を nikque.33 の `bin/config.ini` と同じにしました。`lazy`・`pc-slope`・`pc-dev`・`pc-mob` の 4 つの設定と説明が加わりました。既定は `lazy = 0`、ほか 3 つは `off` で、前の版と同じ読みです。

**互換性**

- 前の版の `eval.dat`、`config.ini`、`learning_list.txt`、book を引き続き使えます。前の版の `config.ini` には 4 つの設定がありませんが、既定の値で動きます。
- 手を読む順番が変わるので、ノード数は変わります。学習した book の値も、まれに変わります。

**未確認**。速さとメモリ、Linux と macOS の実機での学習。

[検証記録](docs/validation/changelog.ja.md#530nikque20)

---

## 5.3.0+nikque.19

同梱の libedax を [Edax 4.5.5 nikque.32](https://github.com/Nikque/edax-reversi-AVX/releases/tag/v4.5.5-nikque.32) に更新しました。タグは `v5.3.0-nikque.19` です。

**変更**

- Windows・Linux・macOS 用の libedax 7 本を更新しました。終盤の完全読みが速くなった版です。（Edax の修正一覧：[nikque.32](https://github.com/Nikque/edax-reversi-AVX/blob/v4.5.5-nikque.32/RELEASE-NOTES.ja.md#v455-nikque32)）

**互換性**

- 前の版の `eval.dat`、`config.ini`、`learning_list.txt`、book を引き続き使えます。

**未確認**。速さとメモリ、Linux と macOS の実機での学習。

[検証記録](docs/validation/changelog.ja.md#530nikque19)

---

## 5.3.0+nikque.18

同梱の libedax を [Edax 4.5.5 nikque.31](https://github.com/Nikque/edax-reversi-AVX/releases/tag/v4.5.5-nikque.31) に更新しました。タグは `v5.3.0-nikque.18` です。

**変更**

- Windows・Linux・macOS 用の libedax 7 本を更新しました。（Edax の修正一覧：[nikque.31](https://github.com/Nikque/edax-reversi-AVX/blob/v4.5.5-nikque.31/RELEASE-NOTES.ja.md#v455-nikque31)）

**互換性**

- 前の版の `eval.dat`、`config.ini`、`learning_list.txt`、book を引き続き使えます。

**未確認**。速さとメモリ、macOS 実機での学習。

[検証記録](docs/validation/changelog.ja.md#530nikque18)

---

## 5.3.0+nikque.17

同梱の libedax を、終盤の完全読みを修正した Edax 4.5.5 nikque.30 に更新しました。タグは `v5.3.0-nikque.17`。libedax は [Edax 4.5.5 nikque.30](https://github.com/Nikque/edax-reversi-AVX/releases/tag/v4.5.5-nikque.30) です。

**変更**

- libedax の７ファイルを更新しました。（Edax の修正一覧：[nikque.30](https://github.com/Nikque/edax-reversi-AVX/blob/v4.5.5-nikque.30/RELEASE-NOTES.ja.md#v455-nikque30)）

**互換性**

- `learning_list.txt`、`config.ini`、`eval.dat`、book のファイル形式は従来と同じです。完全読みの不具合が影響する局面では、学習で記録される値が変わる場合があります。

**未確認**。速さとメモリ、Linux・macOS の実機での実行。

[検証記録](docs/validation/changelog.ja.md#530nikque17)

---

## 5.3.0+nikque.16

同梱の libedax を Edax 4.5.5 nikque.29 に更新しました。nikque.28 の libedax で完全読みの不具合が直り、nikque.29 の libedax で book のコマンドを途中から続けられるようになりました。edax_runner そのものは変えていません。タグは `v5.3.0-nikque.16`、libedax：[Edax 4.5.5 nikque.29](https://github.com/Nikque/edax-reversi-AVX/releases/tag/v4.5.5-nikque.29)。

**変更**

- libedax を Edax 4.5.5 nikque.29 のものにしました（Edax の修正一覧：[nikque.29](https://github.com/Nikque/edax-reversi-AVX/blob/edax-4.5.5-fixes/RELEASE-NOTES.ja.md#v455-nikque29)）。
- nikque.28 までの直しで、空き 17 マス以上の level 60 の完全読みが、まれに評価値を誤ることがなくなりました。
- nikque.29 で、`book correct`・`book leaf recalculate`（`edax_book_correct`・`edax_book_leaf_recalculate*`）が、途中で保存された book から続けられるようになりました。棋譜のファイルからの `book learn` と同じです。
- nikque.29 で、`book deepen`（`edax_book_deepen`）が働くようになりました。
- edax_runner は `book store` で学習し、これらのコマンドは使いません。

**互換性**

- edax_runner が使う libedax の関数とその動き、`eval.dat`、`config.ini` の設定は nikque.27（5.3.0+nikque.15）と同じです。
- libedax が `book correct`・`book leaf recalculate` の終わる前に保存した book には、途中の印があります。このような book は、nikque.28 以前の libedax（edax_runner 5.3.0+nikque.15 以前）では、壊れた book として読まれます。
- edax_runner はこのような book を作りません。

**未確認**：速さとメモリ、Linux・macOS の実機での実行。

[検証記録](docs/validation/changelog.ja.md#530nikque16)

---
## 5.3.0+nikque.15

edax_runner の不具合（起動のときに開けなかった `book.dat`、`learning_list.txt`）を直し、同梱の libedax を Edax 4.5.5 nikque.27 に更新しました。タグは `v5.3.0-nikque.15`、libedax：[Edax 4.5.5 nikque.27](https://github.com/Nikque/edax-reversi-AVX/releases/tag/v4.5.5-nikque.27)。この edax_runner と nikque.27 以降の libedax は組にして使います（**互換性**を見てください）。

**変更**

- libedax を Edax 4.5.5 nikque.27 のものにしました（Edax の修正一覧：[nikque.27](https://github.com/Nikque/edax-reversi-AVX/blob/edax-4.5.5-fixes/RELEASE-NOTES.ja.md#v455-nikque27)）。
  - 起動のときに book のファイルを開けない（ほかのプログラムが共有なしで開いている）と、libedax は 2 秒ほど待って開き直します。
  - それでも開けなければ、どの保存もそのファイルを置き換えません。新しい関数 `edax_book_file_status` がそれを知らせます。
- 起動のときに `book.dat` を開けなかった（ウイルス対策・バックアップなどのプログラムが共有なしで開いていた）ときは、edax_runner は学習せずに止まります（終了コード 1）。`book.dat` も `learning_list.txt` も変えません。
  - これまでは空の book に学習し、その book で `book.dat` を置き換えて、元の `book.dat` を `data/book.dat.damaged` に移していました。
- 最初に学習する行（組）も、次からの行と同じく、book を読み込んだ後の `learning_list.txt` から取ります。
  - これまでは、book を読み込む前に読んだリストから取っていました。大きな book では読み込みに数分かかるので、その間に消した行や足した `exit` が間に合いませんでした。
- 行の終わりが CR だけの `learning_list.txt` を 1 行ずつ読みます。これまでは全体を書式の違う 1 行として読み、リスト全体を `learned_log.txt` に移していました。
- 同時に学習する棋譜が 1 局も学習できなかった（打てない手がある）ときは、book を保存し直しません。
- 学習した行を `learning_list.txt` から消すときに、その間に保存された編集を、大きさと時刻だけでなく中身で見分けます。何度保存されても、保存された中身から行を消します。
  - 1 分ほど保存が続くときは、リストを書き換えずに止まります。その行は `learned_log.txt` に記録してあり、次の起動でもう一度学習します。
  - これまでは 5 回目の後にリストを置き換え、編集が失われていました。
- `learned_log.txt` は、リストを最後に確かめる前に書くようにしました。
- libedax（nikque）の関数を呼ぶ所を整理し、テストを足しました（38 件）。

**互換性**

- Edax 4.5.5 nikque.27 以降の libedax（同梱のもの）と使います。それより前の libedax では、起動のときに開けない `book.dat` は、5.3.0+nikque.14 と同じく壊れた book として扱われます。
- nikque.27 以降の libedax を edax_runner 5.3.0+nikque.14 以前と組み合わせないでください。起動のときに `book.dat` を開けないと、次のようになります。
  - book は守られます。
  - 古い edax_runner は学習を始め、book を保存できません。30 秒ほど保存をやり直した後、エラーで終わり（終了コード 255）、`data/book.dat.saving` が残ります。
- 起動のときに開けない book のファイルのほかは、edax_runner が使う libedax の関数とその動き、`eval.dat`、`config.ini` の設定は nikque.26（5.3.0+nikque.14）と同じです。
- `learning_list.txt` は、1 行学習するごとに 2 回読みます（行を取り出すときと、書き換える前に確かめるとき）。

**未確認**：速さとメモリ、Linux・macOS の実機での実行。

[検証記録](docs/validation/changelog.ja.md#530nikque15)

---
## 5.3.0+nikque.14

同梱の libedax を Edax 4.5.5 nikque.26 に更新しました。新しい関数 `edax_book_deviate_export` を使えるようにするための版です。タグは `v5.3.0-nikque.14`、libedax：[Edax 4.5.5 nikque.26](https://github.com/Nikque/edax-reversi-AVX/releases/tag/v4.5.5-nikque.26)。

**変更**

- libedax を Edax 4.5.5 nikque.26 のものにしました（Edax の修正一覧：[nikque.26](https://github.com/Nikque/edax-reversi-AVX/blob/edax-4.5.5-fixes/RELEASE-NOTES.ja.md#v455-nikque26)）。
- nikque.26 は、Edax のテキストのコマンド `book deviate`・`book deviate2`・`book deviate3` に `export <file> [leaf|ends|all]` を足し、libedax に関数 `edax_book_deviate_export(base, x, y, file, which)` を足しました。今の局面からこれらのコマンドがたどる進行を、book を広げずにテキストファイルに書き出します。edax_runner はこれらを使いません。
- CI：macOS のジョブを `macos-15` で動かすようにしました（`macos-latest` では機械が割り当てられませんでした）。macOS の ZIP の名前は同じです。

**互換性**

- edax_runner が使う libedax の関数とその動き、`eval.dat`、`config.ini` の設定は nikque.25（5.3.0+nikque.13）と同じです。runner のソースは変えていません。

**未確認**：速さとメモリ、Linux・macOS の実機での実行。

[検証記録](docs/validation/changelog.ja.md#530nikque14)

---
## 5.3.0+nikque.13

同梱の libedax を Edax 4.5.5 nikque.25 に更新しました。タグは `v5.3.0-nikque.13`、libedax：[Edax 4.5.5 nikque.25](https://github.com/Nikque/edax-reversi-AVX/releases/tag/v4.5.5-nikque.25)。

**変更**

- libedax を Edax 4.5.5 nikque.25 のものにしました（Edax の修正一覧：[nikque.24](https://github.com/Nikque/edax-reversi-AVX/blob/edax-4.5.5-fixes/RELEASE-NOTES.ja.md#v455-nikque24)・[nikque.25](https://github.com/Nikque/edax-reversi-AVX/blob/edax-4.5.5-fixes/RELEASE-NOTES.ja.md#v455-nikque25)）。
- nikque.23 から 25 の間で変わったエンジンのソースは、book 解析の実装です。

**互換性**

- libedax の API と runner のソースは変更していません。

**未確認**：速さとメモリ、Linux・macOS での実行。

[検証記録](docs/validation/changelog.ja.md#530nikque13)

---
## 5.3.0+nikque.12

同梱の libedax を Edax 4.5.5 nikque.23 に更新した版です。edax_runner の動作と学習の結果は変わりません。タグは `v5.3.0-nikque.12`、libedax：[Edax 4.5.5 nikque.23](https://github.com/Nikque/edax-reversi-AVX/releases/tag/v4.5.5-nikque.23)。

**変更**

- libedax を Edax 4.5.5 nikque.23 のものにしました（Edax の修正一覧：[nikque.23](https://github.com/Nikque/edax-reversi-AVX/blob/edax-4.5.5-fixes/RELEASE-NOTES.ja.md#v455-nikque23)）。
- nikque.23 で変わったのは、次の 2 つです。edax_runner はこれらを使いません。
  - Edax のテキストのコマンド `book moveinfo`：精度の段階を、前後の局面の答えから引き継ぎます。
  - book のコマンドを `book` なしで入力したときの警告の案内。
- 文書：この変更履歴を書き直し、テストと実測の記録を `docs/validation/` へ移しました。
- `config.ini` の初めの説明の行は、Edax のマニュアルの 4 章を指します（設定は同じです）。

**互換性**

- edax_runner が使う libedax の関数とその働き、`eval.dat` は nikque.22（5.3.0+nikque.11）と同じです。`config.ini` の設定も同じです（違うのは初めの説明の行だけです）。
- 探索と book の結果は nikque.22 と同じです。

**未確認**：速さとメモリ、Linux・macOS の実機での動作。

[検証記録](docs/validation/changelog.ja.md#530nikque12)

---

## 5.3.0+nikque.11

同梱の libedax を Edax 4.5.5 nikque.22 に更新した版です。edax_runner の動作と学習の結果は変わりません。タグは `v5.3.0-nikque.11`、libedax：[Edax 4.5.5 nikque.22](https://github.com/Nikque/edax-reversi-AVX/releases/tag/v4.5.5-nikque.22)。

**変更**

- libedax を Edax 4.5.5 nikque.22 のものにしました。nikque.19〜22 の変更を含みます（Edax の修正一覧：[nikque.19](https://github.com/Nikque/edax-reversi-AVX/blob/edax-4.5.5-fixes/RELEASE-NOTES.ja.md#v455-nikque19)・[nikque.20](https://github.com/Nikque/edax-reversi-AVX/blob/edax-4.5.5-fixes/RELEASE-NOTES.ja.md#v455-nikque20)・[nikque.21](https://github.com/Nikque/edax-reversi-AVX/blob/edax-4.5.5-fixes/RELEASE-NOTES.ja.md#v455-nikque21)・[nikque.22](https://github.com/Nikque/edax-reversi-AVX/blob/edax-4.5.5-fixes/RELEASE-NOTES.ja.md#v455-nikque22)）。
- nikque.19〜22 で増えたのは Edax のテキストのコマンド（book の解析のコマンド、`book findline`、`book reduce`・`book reducecount` と設定 `book-reduce-*`）です。edax_runner はこれらを使いません。

**互換性**

- edax_runner が使う libedax の関数とその働き、`config.ini`・`eval.dat` は nikque.18（5.3.0+nikque.10）と同じです。
- 探索と book の結果は nikque.18 と同じです。
- 新しい設定は `config.ini` に書かなくても既定の値で動きます。`config.ini` を書き換える必要はありません。

**未確認**：速さとメモリ、Linux・macOS の実機での動作。

[検証記録](docs/validation/changelog.ja.md#530nikque11)

---

## 5.3.0+nikque.10

起動のときに読めなかった `data/book.dat` を消さずに残すようにし、同じフォルダーで edax_runner を 2 つ同時に動かせないようにしました。タグは `v5.3.0-nikque.10`、libedax：[Edax 4.5.5 nikque.18](https://github.com/Nikque/edax-reversi-AVX/releases/tag/v4.5.5-nikque.18)。

**変更**

- 同じフォルダーで 2 つ目の edax_runner を起動すると、何もせずに止まります（終了コード 1）。これまでは、2 つが同じ行を同じ book に学習し、互いに保存した book を置き換えていました。
- edax_runner は、動いている間、フォルダーの `edax_runner.lock` というファイルをつかみます。edax_runner が終わると（強制終了でも）、OS が放します。ファイルはフォルダーに残ります。
- libedax と `config.ini` を Edax 4.5.5 nikque.18 のものにしました。nikque.16・17 の変更を含みます（Edax の修正一覧：[nikque.16](https://github.com/Nikque/edax-reversi-AVX/blob/edax-4.5.5-fixes/RELEASE-NOTES.ja.md#v455-nikque16)・[nikque.17](https://github.com/Nikque/edax-reversi-AVX/blob/edax-4.5.5-fixes/RELEASE-NOTES.ja.md#v455-nikque17)・[nikque.18](https://github.com/Nikque/edax-reversi-AVX/blob/edax-4.5.5-fixes/RELEASE-NOTES.ja.md#v455-nikque18)）。edax_runner に関係するのは次のとおりです。
  - nikque.16：2 回目のクロスチェックで見つかった不具合の修正（壊れた棋譜のファイルや盤面を受け付けない、など）と、関数 `edax_book_keep_unread_file`。
  - nikque.17：設定 `book-seed`・`book-reproducible`（`config.ini` にあります）。
  - nikque.18：ライブラリに、ビルドしたときのフォルダーが入りません（エラーの文言はファイル名だけ）。
- 以前の Release の Windows の ZIP も、同梱のライブラリから、ビルドしたときのフォルダーを同じように消しました（ほかは変えていません）。

**不具合の修正**

- 起動のときに読めなかった `data/book.dat`（壊れている・途中で切れている）が、何もない状態から学習した book で置き換えられていました。
  - 5.3.0+nikque.3 から起きていました。book を `data/book.dat.saving` に保存してから、`data/book.dat` へ名前を変えるためです。
  - → 名前を変える前に、`data/book.dat.damaged` として残します。libedax の関数 `edax_book_keep_unread_file`（Edax 4.5.5 nikque.16 から）を使います。
  - 残せないときは `book.dat` を置き換えず、`learning_list.txt` を変えずに止まります。

**互換性**

- `book-seed`・`book-reproducible` の既定の動作は、これまでと同じです。
- 同じフォルダーで edax_runner を 2 つ同時に動かすことはできなくなりました。

**未確認**：`book-store-tasks = 1` で 5.3.0+nikque.9 より遅くなったかどうか（測定の揺れの中で、まだ言い切れません）。

[検証記録](docs/validation/changelog.ja.md#530nikque10)

---

## 5.3.0+nikque.9

学習中に保存した学習リストの編集が消えることがある不具合を直し、libedax を更新しました。タグは `v5.3.0-nikque.9`、libedax：[Edax 4.5.5 nikque.15](https://github.com/Nikque/edax-reversi-AVX/releases/tag/v4.5.5-nikque.15)（[修正一覧](https://github.com/Nikque/edax-reversi-AVX/blob/edax-4.5.5-fixes/RELEASE-NOTES.ja.md#v455-nikque15)）。

**変更**

- 大きな book に学習で局面を足し続けたときに、使われなくなったメモリ（読み込んだ book のプールの元の場所）を、学習の合間に解放します（libedax）。
- Linux・macOS でも、使わないプールの部分を解放します（libedax）。

**不具合の修正**

- 学習リストから学習済みの行を抜いている間に、利用者が保存した学習リストの編集が消えることがありました（元の edax_runner から）。→ 置き換える直前に、学習リストの大きさと更新時刻が読んだときと同じかを確かめ、違えば読み直してやり直します（5 回まで）。
- 壊れた book のファイルを読み込み、使うと異常終了することがありました（libedax）。→ 読み込みません。

**互換性**

- 正しい book での学習・`fix`・`[relativeError absoluteError]` でできる book は同じです。

**未確認**：乱数付きの行を含むリストで、できる book が nikque.14 の libedax のときと完全に同じかどうか（公開後の確認で差の原因を切り分けていません）。

[検証記録](docs/validation/changelog.ja.md#530nikque9)

---

## 5.3.0+nikque.8

Edax 本体とライブラリの版をそろえるための更新です。edax_runner そのもの（Dart のコード）は変わりません。タグは `v5.3.0-nikque.8`、libedax：[Edax 4.5.5 nikque.14](https://github.com/Nikque/edax-reversi-AVX/releases/tag/v4.5.5-nikque.14)（[修正一覧](https://github.com/Nikque/edax-reversi-AVX/blob/edax-4.5.5-fixes/RELEASE-NOTES.ja.md#v455-nikque14)）。

**変更**

- libedax と `config.ini` を Edax 4.5.5 nikque.14 のものにしました。Edax で変わったのは、book の新しいコマンド `book fill2`・`book leaf expand`、`book fill` の範囲の指定、`book leaf-recalculate` から `book leaf recalculate` への名前の変更です。
- `config.ini`：`book-leaf-recalculate-rounds` の説明の文を、新しいコマンドの名前 `book leaf recalculate` にしました（設定は同じです）。

**互換性**

- edax_runner が使う機能（棋譜の学習、`fix`、`[relativeError absoluteError]`）の処理は変わっていません。

---

## 5.3.0+nikque.7

80 手（着手＋パス）を超える行が学習されなかった不具合を直しました。タグは `v5.3.0-nikque.7`、libedax：[Edax 4.5.5 nikque.13](https://github.com/Nikque/edax-reversi-AVX/releases/tag/v4.5.5-nikque.13)（[修正一覧](https://github.com/Nikque/edax-reversi-AVX/blob/edax-4.5.5-fixes/RELEASE-NOTES.ja.md#v455-nikque13)）。

**変更**

- libedax と `config.ini` を Edax 4.5.5 nikque.13 のものにしました。nikque.10〜12 の変更を点検して見つかった不具合の修正です。
- `config.ini` に、Edax の新しい設定 `book-leaf-recalculate-rounds` の説明と行が増えました（edax_runner は使いません）。

**不具合の修正**

- 80 手（着手＋パス）を超える行を、「illegal move」として飛ばしていました。
  - パスが 21 回以上ある対局でだけ起きます。通常の初期局面からでも、着手 60＋パス 22＝82 手の対局があります。ふつうの学習リストでは当たりません。
  - 棋譜を同時に学習する場合（`book-store-tasks` が `auto` か 2 以上）：libedax の中の対局の記録が 80 手ぶんのままでした。→ Edax 4.5.5 nikque.13 で直りました。
  - 1 局ずつ学習する場合（`book-store-tasks = 1`、`[relativeError absoluteError]` 付きの行）：edax_runner は打った手順を libedax から読み戻して行と比べますが、読み戻せるのは 80 手までです。
  - → 読み戻した手順が行の先頭と一致し、盤上の石の数が「4＋行の手の数」なら、全部の手が打てたと判断します。80 手以下の行の判定は変わりません。
- 合法手のない局面（パスの局面）の探索で、まれに異常終了していました。→ 直しました（libedax。探索の結果は変わりません）。

**互換性**

- できる book は 5.3.0+nikque.6 と同じです。例外は、`hash-table-size` を 19 以下の数にしている場合の `[relativeError absoluteError]` です（[Edax の修正一覧 nikque.13](https://github.com/Nikque/edax-reversi-AVX/blob/edax-4.5.5-fixes/RELEASE-NOTES.ja.md#v455-nikque13) を参照）。

---

## 5.3.0+nikque.6

Edax 本体とライブラリの版をそろえるための更新です。edax_runner 自身（Dart のコード）は変えていません。タグは `v5.3.0-nikque.6`、libedax：[Edax 4.5.5 nikque.12](https://github.com/Nikque/edax-reversi-AVX/releases/tag/v4.5.5-nikque.12)（[修正一覧](https://github.com/Nikque/edax-reversi-AVX/blob/edax-4.5.5-fixes/RELEASE-NOTES.ja.md#v455-nikque12)）。

**変更**

- libedax を Edax 4.5.5 nikque.12 のものにしました。Edax で変わったのは、新しいコマンド `book leaf-recalculate`（Leaf の評価値の計算し直し）、book を切り詰めるコマンド（`book subtree`・`book prune`）の速さ、`book` の後ろの語の大文字・小文字です。

**互換性**

- edax_runner が使う機能（棋譜の学習、`fix`、`[relativeError absoluteError]`）の処理は変わっていません。
- `config.ini` は同じです。

---

## 5.3.0+nikque.5

Edax 本体とライブラリの版をそろえるための更新です。edax_runner 自身（Dart のコード）は変えていません。タグは `v5.3.0-nikque.5`、libedax：[Edax 4.5.5 nikque.11](https://github.com/Nikque/edax-reversi-AVX/releases/tag/v4.5.5-nikque.11)（[修正一覧](https://github.com/Nikque/edax-reversi-AVX/blob/edax-4.5.5-fixes/RELEASE-NOTES.ja.md#v455-nikque11)）。

**変更**

- libedax を Edax 4.5.5 nikque.11 のものにしました。Edax で変わったのは、book を切り詰めるコマンド（`book subtree`・`book prune`）と `book correct`・`book enhance` です。

**互換性**

- edax_runner が使う機能（棋譜の学習、`fix`、`[relativeError absoluteError]`）の処理は変わっていません。
- `config.ini` は同じです。

---

## 5.3.0+nikque.4

大きな book での `fix` と、`[relativeError absoluteError]` の展開が速くなりました。edax_runner 自身（Dart のコード）は変えていません。タグは `v5.3.0-nikque.4`、libedax：[Edax 4.5.5 nikque.10](https://github.com/Nikque/edax-reversi-AVX/releases/tag/v4.5.5-nikque.10)（[修正一覧](https://github.com/Nikque/edax-reversi-AVX/blob/edax-4.5.5-fixes/RELEASE-NOTES.ja.md#v455-nikque10)）。

**変更**

- libedax と `config.ini` を Edax 4.5.5 nikque.10 のものにしました。
- `fix`（`book fix`）：大きな book で、Link の張り直しが速くなりました（6億6162万局面の book・32 スレッドで 153.7 秒 → 136.3 秒。Edax 本体での計測）。
- `[relativeError absoluteError]`（`book deviate`）：level 18 以下で、1 周の展開の対象が多いときは、1 スレッドの探索を `n-tasks` 個同時に動かします。これまでは 2 スレッドの探索を半分の数でした。
  - 対象が多いとは、`n-tasks` の 32 倍以上のときです。32 スレッドなら 1,024 件以上です。
  - 649万局面の book・32 スレッドで、60 秒に展開できる件数が約 1.25 倍になりました（Edax 本体での計測）。
  - 対象の少ない周は変わりません。

**不具合の修正**

- libedax の不具合を直しました。edax_runner の学習には影響しません。
  - 80 手（着手＋パス）を超える対局で、記録の外に書き込んでいました。
  - 文字列の設定を設定し直すたびに、前の文字列が解放されませんでした。
  - `edax_bench` の途中の `edax_stop` で、ベンチマークが終わりませんでした。

**互換性**

- `fix` でできる book は同じです。
- `[relativeError absoluteError]` でできる book は、これまでの `book-expand-tasks = auto` と少し違います（[Edax の修正一覧 nikque.10](https://github.com/Nikque/edax-reversi-AVX/blob/edax-4.5.5-fixes/RELEASE-NOTES.ja.md#v455-nikque10) を参照）。以前の決め方にするには、`config.ini` に `book-expand-tasks = 16`（`n-tasks` の半分）と書きます。

---

## 5.3.0+nikque.3

book の保存に失敗したときや、メモリが足りないときに、学習していない行を学習リストから消さないようにしました。Edax 4.5.5 nikque.8 の総点検で見つかった不具合も直しています。タグは `v5.3.0-nikque.3`、libedax：[Edax 4.5.5 nikque.9](https://github.com/Nikque/edax-reversi-AVX/releases/tag/v4.5.5-nikque.9)（[修正一覧](https://github.com/Nikque/edax-reversi-AVX/blob/edax-4.5.5-fixes/RELEASE-NOTES.ja.md#v455-nikque9)）。

**変更**

- libedax と `config.ini` を Edax 4.5.5 nikque.9 のものにしました。
- 多数の棋譜をまとめて学習するのが少し速くなりました。早く終わった対局のスレッドを、まだ対局している探索に足します（level 18 の棋譜 128 本・32 スレッドで 33.6 秒 → 30.3 秒。Edax 本体での計測。メモリは同じ）。
- 同時に行う探索のメモリが確保できないとき、終了せずに、同時に行う探索を減らして続けます。
- 学習のたびに edax が book を `data/book.dat.store` に保存するのをやめました（Edax 4.5.5 nikque.9 の新しい設定 `book-store-auto-save` を、edax_runner が off にします）。直後に edax_runner が `book.dat` を保存するので、book 全体が 2 回書かれていました。
- 開発・配布まわり：
  - `scripts/build_edax_runner.sh` は、途中のコマンドが失敗したら止まります（ライブラリのコピーに失敗しても、最後まで進んで成功として終わっていました）。
  - `Create Release` は、その版のタグがすでにあるときは止まります（同じ版でもう一度動かすと、公開ずみの Release のファイルが置き換わっていました）。
  - プルリクエストに自動でラベルを付けるワークフロー（`labeling_pr.yaml`、`.github/labeler.yml`）を消しました（この fork では使いません）。
  - テストを追加しました：学習中に `learning_list.txt` を書き換えた場合（同じ行が複数ある、行が挿入された・移動された・消された）。

**不具合の修正**

- `book.dat` を保存できなかったとき（ほかのプログラムが `book.dat` を開いている、など）に、それに気づかず、学習した行を `learning_list.txt` から消していました。そのまま終わると、その学習は `book.dat` に残りませんでした。
  - → book を別のファイル（`data/book.dat.saving`）に保存させ、保存できたことを確かめてから `book.dat` と置き換えます。
  - 確かめるのには、libedax に足した、成否を返す関数 `edax_book_save_checked` と、ファイルの確認を使います。
  - 保存できないときは 1 秒おきに 30 回までやり直し、それでも保存できなければ、`learning_list.txt` を変えずに止まります。
- 同時に学習した棋譜の局面を book に追加できなかったとき（メモリ不足）も、学習済みとして行を消していました。
  - → `learning_list.txt` を変えずに止まります。Edax 4.5.5 nikque.9 の libedax が失敗を知らせます。
  - 1 局ずつの学習、`[relativeError absoluteError]`、`fix` で局面を追加できなかったときも同じです（libedax に足した関数 `edax_book_failed`）。
- 複数スレッドの探索で、手が探索されないままになるノードができることがありました（結果を誤ることはまれ。元の Edax 4.5.5 からある不具合）。
- `learning_list.txt` の行が、手の間の空白のために 255 バイトを超えると、短い手順として学習されることがありました。
- 起動時に読めなかった book ファイル（壊れている、ほかのプログラムが開いている）が、学習の後で上書きされていました。→ `book.dat.damaged` として残します。
- 複数の棋譜を同時に学習するとき（`book-store-tasks` が 2 以上）、`book-randomness` が 128 以上の行（例：`200,F5F6`）が、学習されずに `skipped (illegal move)` と記録されていました。→ ほかの棋譜と一緒に学習します。
- `[relativeError absoluteError]` の数字が 2147483647 より大きいと、別の数字として edax に渡っていました（例：4294967296 は 0）。→ `too large number` として飛ばします。
- 飛ばした行の最後のバイトが 0x85・0xA0 のとき（Shift_JIS の「あ」など）、`learned_log.txt` に記録するときにそのバイトが落ちていました。

**互換性**

- 1 スレッドの探索は変わりません。
- まとめて学習するとき、組の終わりのほうの対局の手は、実行ごとに変わることがあります。
- `data/book.dat.store` は作られなくなります。
- `book-randomness` が 128 以上の行：Edax 4.5.5 nikque.9 の libedax には上限がありません。それより前の libedax では、1 局ずつ学習します（`book-store-tasks = 1` のときと同じ）。

**注意**：起動時に読めなかった `data/book.dat` は、この版から 5.3.0+nikque.9 まで、学習した book で置き換えられていました（`data/book.dat.saving` から名前を変えるため）。5.3.0+nikque.10 で直しました。

---

## 5.3.0+nikque.2

既定の `book-store-tasks = auto` が、`1` より遅くなる場合があった問題を直しました。タグは `v5.3.0-nikque.2`、libedax：[Edax 4.5.5 nikque.8](https://github.com/Nikque/edax-reversi-AVX/releases/tag/v4.5.5-nikque.8)（[修正一覧](https://github.com/Nikque/edax-reversi-AVX/blob/edax-4.5.5-fixes/RELEASE-NOTES.ja.md#v455-nikque8)）。

**変更**

- libedax と `config.ini` を Edax 4.5.5 nikque.8 のものにしました。
- level 18 の棋譜 128 本（論理 CPU 32）：37〜39 秒 → 35〜36 秒。

**不具合の修正**

- `book-store-tasks = auto`（既定）のとき、探索する局面が少ない場合や level が高い場合に、`1` より遅くなっていました。1 局の学習が、level 24 で 13 秒のところ 26 秒、level 21 で 4.2 秒のところ 6.4 秒でした。
  - → 同時に行う探索の間で、スレッドを分け合うようにしました。level 24 で 6〜11 秒、level 21 で 2.0 秒になりました。
  - level 18 で 1 局ずつ 30 局の学習は、29 秒から 18 秒になりました（`1` では 35 秒）。
  - 値は edax のコマンドで測ったものです。

**互換性**：この版の記録には書いていません。Edax 側の互換性は [Edax の修正一覧 nikque.8](https://github.com/Nikque/edax-reversi-AVX/blob/edax-4.5.5-fixes/RELEASE-NOTES.ja.md#v455-nikque8) にあります。

---

## 5.3.0+nikque.1

この fork の最初の版です（元は [sensuikan1973/edax_runner](https://github.com/sensuikan1973/edax_runner) の 5.3.0）。edax を Edax 4.5.5 (nikque) に替え、複数の棋譜を同時に学習できるようにし、学習リストの扱いの不具合を直しました。タグは `v5.3.0-nikque.1`、libedax：[Edax 4.5.5 (nikque)](https://github.com/Nikque/edax-reversi-AVX)。

**変更**

- edax を、Edax 4.4 から Edax 4.5.5 (nikque) に替えました。
- libedax を CPU の世代ごと（x86-64 共通、AVX2、AVX-512）にビルドし、edax_runner が、CPU が動かせる中で最も速いものを使うようにしました（Windows、Linux）。
- 設定を、`edax.ini` から Edax 4.5.5 (nikque) の `config.ini` に替えました。
- `config.ini` の `book-store-tasks` で、複数の棋譜を同時に学習するようにしました（既定の `auto` は `n-tasks` と同じ数。`1` は従来どおり 1 局ずつ）。
  - `learning_list.txt` の次の「Edax 対 Edax」の行を `book-store-tasks` の数まで同時に対局し、その局面を同時に探索して book に入れます（libedax の `edax_book_store_games` を `dart:ffi` で呼びます）。
  - `learning_list.txt` と `learned_log.txt` は、その組につき 1 回更新します。
- `[0 0]F5F6`、`[ 0 0 ] F5F6`、`2, F5F6` のような書き方を受け付けるようにしました。
- `learning_list.txt` が作業フォルダーにないときは、実行ファイルのあるフォルダーを使うようにしました。
- `learning_list.txt` の処理を速くし、メモリも少なくしました（バイト列のまま扱い、1 行学習するごとに 1 回だけ読みます）。

**不具合の修正**

- `learning_list.txt` に空行があると edax_runner が止まっていました。→ 無視します。
- 学習できない行（書式が違う、打てない手がある）が、学習済みとして消されていました。edax は打てない手とその後の手を無視するので、意図しない局面から学習していました。→ 警告を出して飛ばし、`learned_log.txt` にコメントとして記録します。
- `learning_list.txt` に UTF-8 でないコメント（Shift_JIS など）があると、edax_runner が異常終了していました。
- `learning_list.txt` の改行コード（CRLF）が LF に書き換えられていました。
- 学習中に `learning_list.txt` を書き換えると、学習した行ではない別の行が消されていました。
- `fix` の直後に book が保存されていませんでした。
- `exit` が `learning_list.txt` から消えないので、書き換えないと edax_runner を再開できませんでした。
- 保存中に edax_runner を強制終了すると、`book.dat` や `learning_list.txt` が壊れることがありました。→ 別のファイルに保存してから置き換えます（`book.dat` は edax が行います）。

**互換性**

- libedax の関数は元のものと同じです。
- `edax.ini` も読みますが、`config.ini` が優先です。
- 既定の `book-store-tasks = auto` では、複数の棋譜を同時に学習します。従来どおり 1 局ずつにするには `1` にします。
