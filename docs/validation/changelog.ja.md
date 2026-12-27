# 検証記録（変更履歴）

[English](changelog.en.md)

この fork の各版で行ったテストと実測の記録です。[CHANGELOG.ja.md](../../CHANGELOG.ja.md) から、そのまま移しました。各版で何が変わったかは [CHANGELOG.ja.md](../../CHANGELOG.ja.md) にあります。

## 5.3.0+nikque.25

- エンジンのソースは [Edax v4.5.5-nikque.39](https://github.com/Nikque/edax-reversi-AVX/tree/7ce7724fd30db6de4c9866bf2d68335d066eb89f) です（commit `7ce7724fd30db6de4c9866bf2d68335d066eb89f`）。`config.ini` の元の `bin/config.ini`、公開 API のヘッダー、評価ファイルは前版と同じです。
- Windows の 3 本は、PGO でビルドした DLL（`/LTCG:PGO`）です。SHA-256 は次のとおりです。
  - `libedax-x64-v4.dll`：`31329c71cb118fee2183c2a56b92264c19e43985d0339e0962e5cea66291bc3c`
  - `libedax-x64-v3.dll`：`20a933ebd2b955b60f414aa2ba83f2ca3f2186d85c9e5b225b492d6b07ce203b`
  - `libedax-x64.dll`：`d3465109506c27d154340d5d4a39b3bfcfba47e6f86ac5e9d8c738d04f6d9e6b`
- Linux のライブラリ 3 本は、同じ commit から PGO でビルドしました（[CI](https://github.com/Nikque/edax_runner/actions/runs/52060273802)）。必要な glibc は 2.34 以降で、前の版と同じです。libedax の API のテスト 260 件はすべて通りました。
  - `libedax.so`：`9fb34e985e3f14d53b74490f0f0211932b026c880d328f35bf8ad23b46c3321e`
  - `libedax-v3.so`：`1e3870d6a7de2d0c9c19fd9f7b7f69bb55cec8426e5c7f41d9f4a4c8633372f6`
  - `libedax-v4.so`：`8d25a079a57065c44c205c965f7e02622c7ac52030df8a89dafde4f7a6846a20`
- macOS のライブラリは、C 版 nikque.39 の [CI](https://github.com/Nikque/edax-reversi-AVX/actions/runs/52059987199) で PGO でビルドしたものです。Apple シリコンと Intel の両方に対応しています。
  - `libedax.universal.dylib`：`e624cc6413deb6668b240234f9713aa497210ec6547bde29dc7eaa68b6954a6d`
- Dart の整形、静的解析、テスト 40 項目が Windows で通りました。
- ローカルでビルドした実行ファイルで、3 本の DLL がそれぞれ、8 局・`[1 1]` の deviate・`fix`・打てない手を含む一覧を学習しました。1 スレッド・`book-reproducible on` で、できた book は 5.3.0+nikque.24 の DLL（nikque.38）と、保存の時刻のほかは同じでした（3 本とも）。

---

## 5.3.0+nikque.24

- エンジンのソースは [Edax v4.5.5-nikque.38](https://github.com/Nikque/edax-reversi-AVX/tree/154e7c614a6f07376f0a3a9c0ad01238c695724b) です（commit `154e7c614a6f07376f0a3a9c0ad01238c695724b`）。`config.ini` の元の `bin/config.ini`、公開 API のヘッダー、評価ファイルは前版と同じです。
- Windows の 3 本は、PGO でビルドした DLL（`/LTCG:PGO`）です。SHA-256 は次のとおりです。
  - `libedax-x64-v4.dll`：`8edaeacafa4b9b322cb8a977c94f5ffed851bb2929de0f3f1b09d8b6341b5c91`
  - `libedax-x64-v3.dll`：`0e3ba0db4133cdeb97a46381a1e74cc5dd5626a606a91c1e0614ad73b50157c7`
  - `libedax-x64.dll`：`e1955c78a544c78d52fec409a0bc87d9caa7ab05e7a9b1463bb0996581578b32`
- Linux のライブラリ 3 本は、同じ commit から PGO でビルドしました（[CI](https://github.com/Nikque/edax_runner/actions/runs/51910042540)）。必要な glibc は 2.34 以降で、前の版と同じです。libedax の API のテスト 260 件はすべて通りました。
  - `libedax.so`：`34e624adba5db085175789a82a1a50c12ee63b44986667ce55cadd0bf8054f94`
  - `libedax-v3.so`：`0cd2323fbee7657fb0e239ad8dd6c6c8efb14b04f1f65a0dd935038934ba7eb2`
  - `libedax-v4.so`：`d6600832e0687b207ecac686faf6770905fe38168077427b0b08d01c4813d2cf`
- macOS のライブラリは、C 版 nikque.38 の [CI](https://github.com/Nikque/edax-reversi-AVX/actions/runs/51909724269) で PGO でビルドしたものです。Apple シリコンと Intel の両方に対応しています。
  - `libedax.universal.dylib`：`5adc40865a87a0226dc1d07fc350e7a96feedd64198022877879a684a4f83d18`
- Dart の整形、静的解析、テスト 40 項目が Windows で通りました。
- ローカルでビルドした実行ファイルで、3 本の DLL がそれぞれ選ばれて学習できました。8 行の学習、`[1 1]` の deviate、`fix`、打てない手、`exit` を含む一覧を使いました。3 本の同時学習、Ctrl+C と強制終了の後の続き、壊れた一覧、日本語と空白を含むフォルダーも確かめました。
- 同じ一覧を 1 スレッド・`book-reproducible on` で学習した book は、5.3.0+nikque.23 の DLL（nikque.36）と全局面で同じでした（空の book から 214 局面、11.9 MB の book から 270,798 局面）。2 回流しても同じでした。
- 配布版の nikque.36・nikque.37 の DLL とも、できた book は全局面で同じでした（どちらの book でも）。
- 直す前と後の一覧の処理を、乱数で作った一覧 30 万個（90 万回の比較）で突き合わせ、差はありませんでした。
- 時間の内訳は Windows の 1 CPU、同梱する nikque.38 の DLL で測りました。runner 自身の分は、8 行の一覧で全体の約 0.4〜0.6%、10 万行の一覧で約 1.5% でした。
- 行を消す時間は、公開前の実行ファイルに不正な手の行を読ませて測りました（学習はせず、行を消すだけになります）。nikque.38 の DLL、1 CPU、前後を交互に 5 回ずつの CPU 時間の中央値です。100 行の一覧では、差は測定の揺れの中でした。8 行の学習の時間も、前後の差は揺れの中でした。
- nikque.36 と nikque.38 の DLL で、deviate や `fix` を含む一覧を 1 スレッド・`book-reproducible on` で学習しました。直す前と後で `learning_list.txt` と `learned_log.txt` は同じで、book の違いは保存した時刻だけでした。

---

## 5.3.0+nikque.23

- エンジンのソースは [Edax v4.5.5-nikque.36](https://github.com/Nikque/edax-reversi-AVX/tree/05e04ed80a6e10d35f44bd15ea2911b5ff58c941) です。公開 API のヘッダーと、runner が配る `config.ini` の元の `bin/config.ini` は前版と同じです。評価ファイルも同じです。
- Windows の3本は [公式配布 ZIP](https://github.com/Nikque/edax-reversi-AVX/releases/tag/v4.5.5-nikque.36) の PGO 版の DLL とバイト単位で一致します。
- 同梱のライブラリを入れた状態で、Dart の整形、静的解析、テストと、Linux・Windows・macOS での見本の実行が CI で通りました。[Dart の CI](https://github.com/Nikque/edax_runner/actions/runs/46737812245)
- Linux では各共有ライブラリを計測対象にして終盤19局面を解き、収集したプロファイルで最終リンクしました。3本とも API テスト260件に合格しました。ライブラリが要求する glibc シンボルの最高バージョンは 2.34 です。[Linux のビルドとテスト](https://github.com/Nikque/edax_runner/actions/runs/46728965155)
- Linux の学習は、5.3.0+nikque.22 と同じ台本（自己対局を足す前の物）で行いました。学習の CI は、AVX-512 の無い CPU の runner に当たった2回を止め、3回目で行いました。
- macOS の Apple silicon と Intel では、それぞれのネイティブランナー上で共有ライブラリを計測して最終ビルドしました。各版の API テスト260件が成功しました。[同梱スライスのビルドとテスト](https://github.com/Nikque/edax_runner/actions/runs/46720951026)
- ローカルの実行ファイルでの学習は、今回は行っていません。

---

## 5.3.0+nikque.22

- エンジンのソースは [Edax v4.5.5-nikque.35](https://github.com/Nikque/edax-reversi-AVX/tree/2370494c98aa04470c5b7e5170a01ff6fa3b0f2f) です。公開 API のヘッダーと、runner が配る `config.ini` の元の `bin/config.ini` は前版と同じです。評価ファイルも同じです。
- Windows の3本は [公式配布 ZIP](https://github.com/Nikque/edax-reversi-AVX/releases/tag/v4.5.5-nikque.35) の PGO 版の DLL とバイト単位で一致します。Dart の整形、静的解析、テスト38件が通りました。ローカルの実行ファイルで合成 book を level 1 で学習し、v4 のライブラリが選ばれ、book は 5.3.0+nikque.21 のときと同じでした。
- Linux では各共有ライブラリを計測対象にして終盤19局面を解き、収集したプロファイルで最終リンクしました。3本とも API テスト260件に合格し、通常ビルドとエクスポートするシンボルが一致しました。ライブラリが要求する glibc シンボルの最高バージョンは 2.34 です。[Linux のビルドとテスト](https://github.com/Nikque/edax_runner/actions/runs/46179458972)
- Linux の学習は、5.3.0+nikque.21 と同じ台本（自己対局を足す前の物）で行いました。自己対局を足した台本は、nikque.34 のときと同じく、CI の時間内に終わりませんでした。
- macOS の Apple silicon と Intel では、それぞれのネイティブランナー上で共有ライブラリを計測して最終ビルドしました。各版の API テスト260件が成功しました。[同梱スライスのビルドとテスト](https://github.com/Nikque/edax_runner/actions/runs/46175160750)

---

## 5.3.0+nikque.21

- エンジンのソースは [Edax v4.5.5-nikque.34](https://github.com/Nikque/edax-reversi-AVX/tree/4d16210cc91bb99fddaa372dceef8e2ca8990bfc) です。前版と公開 API ヘッダーが一致します。評価ファイルと、runner が配る `config.ini` の有効な設定行も照合しました。
- Windows の3本は PGO 版に差し替えた [公式配布 ZIP](https://github.com/Nikque/edax-reversi-AVX/releases/tag/v4.5.5-nikque.34) の DLL とバイト単位で一致します。Dart のテスト38件が成功しました。標準、v3、v4 の各 DLL を runner から読み込み、合成棋譜2局の学習、book の保存、再起動後の読み込みを確認しました。
- Linux では各共有ライブラリを計測対象にして自己対局と終盤19局面を実行し、収集したプロファイルで最終リンクしました。3本とも API テスト260件に合格し、通常ビルドとエクスポートするシンボルが一致しました。ライブラリが要求する glibc シンボルの最高バージョンは 2.34 です。[Linux のビルドとテスト](https://github.com/Nikque/edax_runner/actions/runs/45747705280)
- macOS の Apple silicon と Intel では、それぞれのネイティブランナー上で共有ライブラリを計測して最終ビルドしました。各版の API テスト260件が成功しました。結合したユニバーサルライブラリから取り出した2スライスは、テストした実体とバイト単位で一致します。[同梱スライスのビルドとテスト](https://github.com/Nikque/edax_runner/actions/runs/45748617123)

---

## 5.3.0+nikque.20

- Windows の3本、Linux の3本、macOS の1本が、公開された nikque.33 の ZIP に含まれる libedax と一致しました。評価ファイルは変わっていません。
- 同梱の `config.ini` は、冒頭の行を除いて nikque.33 の ZIP の `bin/config.ini` と同じです。Windows の nikque.33 のエンジンが警告なしで読みました。`pc-mob` に誤った値を書くと警告が出たので、ファイルは読まれています。
- Windows で Dart の整形、静的解析、38 テストが通りました。ローカルの実行ファイルをビルドしました。
- Windows の新しいビルドで、合成 book の学習（level 1）を確認しました。AVX-512 用のライブラリが選ばれ、book と学習記録が更新されました。book は 5.3.0+nikque.19 のときと同じでした。

---

## 5.3.0+nikque.19

- Windows の3本、Linux の3本、macOS の1本が、公開された nikque.32 の ZIP に含まれる libedax と一致しました。評価ファイルは変わっていません。
- Windows で Dart の整形、静的解析、38 テストが通りました。ローカルの実行ファイルをビルドしました。
- Windows の新しいビルドで、合成 book の学習（level 1）を確認しました。AVX-512 用のライブラリが選ばれ、book と学習記録が更新されました。book は 5.3.0+nikque.17 のときと同じでした。

---

## 5.3.0+nikque.18

- Windows の3本、Linux の3本、macOS の1本が、公開された nikque.31 の ZIP に含まれる libedax と一致しました。
- Windows で Dart の整形、静的解析、38 テストが通りました。ローカルの実行ファイルをビルドしました。
- Windows の新ビルドと、WSL 上で前の版のランナー実行ファイルに新しいライブラリを組み合わせた構成で、合成 book の学習を確認しました。WSL では検証用のコピーを Ubuntu 24.04 の glibc で起動しました。両方で AVX-512 用のライブラリが選ばれ、book と学習記録が更新されました。

---

## 5.3.0+nikque.17

- Windows 3、Linux 3、macOS 1 の libedax は、公開した nikque.30 の ZIP と一致しました。評価ファイルと設定への変更はありません。
- Windows で Dart の整形、静的解析、38 テストが通りました。ローカルの実行ファイルをビルドしました。
- 合成 book で、AVX-512 の DLL を選んで学習し、book と学習記録が更新されることを確認しました。

---

## 5.3.0+nikque.16

- ライブラリ７個は、Release から取り直して digest と SHA256SUMS と照らした nikque.29 の ZIP と一致しました（入れ替える前は、どれも nikque.27 の ZIP のもの）。ビルドしたときのフォルダー名は見つかりませんでした。大きさは Windows の DLL が各 +512 バイト、Linux のライブラリが 0〜+4,096 バイト、macOS のライブラリが +48 バイト。`bin/config.ini` は nikque.27 と nikque.29 で同じ、`resources/data/eval.dat` は nikque.29 の `bin/data/eval.dat` と同じです。
- Windows（論理 CPU 28〜31）で Dart の整形・静的解析と38テストが通りました。`edax_runner.exe` は、CI と同じく `dart compile exe` でこのソースから作りました。
- 公開済み 5.3.0+nikque.15（その実行ファイル・ライブラリ・設定）と、新しい実行ファイル・nikque.29 の Windows のライブラリ・同じ `config.ini` を比べました：10組（５つのリスト、１スレッドと２スレッド）はすべて終了 0 で、学習リストと記録が同じ、book も１組（２スレッド・`book-store-tasks auto` の `games`）のほか同じでした。その組の book は、どちらの版でも実行ごとに変わります（流し直すと、１回目の旧の book と２回目の新の book が同じでした）。
- 小さい試験データ、１回あたり最大２論理 CPU。Linux・macOS での実行、速さとメモリは未確認です。

## 5.3.0+nikque.15

- ライブラリ７個は、Release から取り直して digest と SHA256SUMS と照らした nikque.27 の ZIP と一致し、ビルドしたときのフォルダー名は見つかりませんでした。大きさは Windows の DLL が +1,536〜+3,584 バイト、Linux が 0〜+8,192 バイト、macOS が +480 バイトです。Edax の `bin/config.ini` は nikque.26 と同じ、`resources/data/eval.dat` は nikque.27 の `bin/data/eval.dat` と同じです。
- Windows（論理 CPU 16〜19）で Dart の整形・静的解析と38テストが通りました。`edax_runner.exe` は、CI と同じく `dart compile exe` でこのソースから作りました。
- 公開済み 5.3.0+nikque.14（その実行ファイル・ライブラリ・設定）と、新しい実行ファイル・nikque.27 の Windows のライブラリ・同じ `config.ini` の旧新の10組は、終了コードがすべて 0 で、学習リスト・ログが一致し、出力の誤り・警告・book の保存の数も同じでした。book は８組で一致しました。残る２組（`book-randomness` 4 の行を含むリスト `base` と BOM/CRLF のリスト、１スレッド）は乱数の選択による差で、`book-seed` を 1〜6 に固めると、２つのリストとも６通りすべてで旧新の正規化した book が一致しました（計12組）。
- 途中で切れた book（試験用の book を 40,000 バイトで切ったもの）は `data/book.dat.damaged`（同じバイト列）として残し、学習した book を保存しました。二重起動は２つ目を拒み（終了 1）、１つ目が24行を学習しました。正常終了の後も強制終了の後も、次の起動は学習しました。
- 起動の始めの 5 秒だけ試験用の book を共有なしで開いておくと、edax_runner は学習せずに誤りで止まり（終了 1）、`book.dat` と `learning_list.txt` は変わらず、`.damaged` もできませんでした。1 秒だけ（libedax が待って開き直した）と、開いておかないときは、ふつうに学習し、正規化した book は同じでした。`libedax-x64.dll` だけのときも、Windows の DLL ３つのとき（`-v4` を選んだ）も同じです。参考として、公開済み 5.3.0+nikque.14 の実行ファイルと nikque.27 の libedax で 5 秒開いておくと、book とリストは守られましたが、学習して book を保存できず、31 秒後に終了 255 で終わり、`data/book.dat.saving` が残りました。
- 行の終わりが CR だけのリスト（２行、`exit`、１行）：２行を学習して `exit` で止まり、最後の行はリストに残りました。5.3.0+nikque.14 はリスト全体を書式の違う１行として飛ばしました。
- 小さい試験データ、level 1〜8、１回あたり最大２論理 CPU を使いました。Linux・macOS での実行、速さとメモリは未確認です。書き換えの間に保存された `learning_list.txt` の編集は Dart の試験だけで確かめました。book を読み込んだ後のリストから最初の行を取ること、１局も学習しなかった組の後に保存しないことは、実行しては試していません。

## 5.3.0+nikque.14

- ライブラリ７個は、公開後に取り直して SHA256SUMS と照合した nikque.26 の ZIP と一致し、ビルドしたときのフォルダー名は見つかりませんでした。大きさは Windows の DLL が +17,920〜+19,456 バイト、Linux が +8,192〜+12,288 バイト、macOS が +33,024 バイトです（書き出しのコードの分）。
- Windows（論理 CPU 16〜19）で Dart の整形・静的解析と27テストが通りました。公開済み 5.3.0+nikque.13 の実行ファイルと設定を使った旧新の10組は、終了コードがすべて 0 で学習リスト・ログが一致し、book は９組で一致しました。残る１組（`book-randomness` 4 の行を含む BOM/CRLF のリスト、１スレッド）は乱数の選択による差で、`book-seed` を 1〜6 に固めると６通りとも旧新の正規化した book が一致しました。リスト `base` も同じく６通り一致しました（計12組）。
- 途中で切れた book は `data/book.dat.damaged`（同じバイト列）として残し、学習した book を保存しました。二重起動は２つ目を拒み（終了 1）、１つ目が24行を学習しました。正常終了の後も強制終了の後も、次の起動は学習しました。小さい試験データと最大２論理 CPU を使いました。
- Linux・macOS での実行、速さとメモリは未確認です。`edax_book_deviate_export` そのものは Edax の API 試験（ライブラリの218項目）で確かめたもので、edax_runner からは試していません。

## 5.3.0+nikque.13

- ライブラリ７個は公開された nikque.25 ZIP と一致し、ビルド時のソースパスは検出されませんでした。大きさは Windows の DLL と macOS が同じ、Linux は各 4,096 バイト増です。
- Windows で Dart の整形・静的解析と27テストが通りました。公開済み 5.3.0+nikque.12 の実行ファイルと設定を使った旧新の10組は、終了コードがすべて 0 で学習リスト・ログが一致し、book は７組で一致しました。乱数を使う１スレッドの２リストは、６種類の固定した種すべてで正規化した book が一致しました。２スレッドの棋譜は並行処理の順で変わり得ます。種１の３回ずつでは６個が一致しました。
- 壊れた book の退避、二重起動の拒否、正常終了および強制終了後の再起動を確認しました。小さい試験データと最大２論理 CPU を使用しました。
- Linux・macOS での実行、速度とメモリは未確認です。
## 5.3.0+nikque.12

- 探索と book の結果は nikque.22 と同じです（Edax の確認：fforum-20-39 の結果・ノード数・読み筋、ライブラリの API 試験 204 項目）。
- ライブラリの大きさ：Windows の DLL 3 つは +512 バイト、Linux の 3 つは +8,192 バイト、macOS は同じ大きさ（中身は違います）。

確認（Windows、1〜2論理CPU）：

- 5.3.0+nikque.11 と同じ 5 種類のリストを、level 6、1スレッド・1局ずつと 2スレッド・`book-store-tasks = auto` で、公開の 5.3.0+nikque.11 と、同じ実行ファイル・`config.ini` にこの版の DLL を入れたものとで比較：終了コードはすべて 0、10 組中 8 組で book・`learning_list.txt`・`learned_log.txt` が同じ。`learning_list.txt`・`learned_log.txt` は 10 組とも同じ。
  - 1スレッドの `base`（`book-randomness` 4 の行を含むリスト）は、`book-seed` を 1〜6 に固めると、6 通りとも新旧の book が同じでした。
  - 2スレッドの棋譜 30 件のリストは、公開の 5.3.0+nikque.11 だけでも 3 回の実行で 3 通りの book になり、`book-seed` を固めても揺れました（同時に学習する 2 局の順による）。新旧で同じ book も出ました。同じリストの 1スレッドでは新旧の book が同じでした。
- 途中で切れた `data/book.dat` と学習する 1 行：`data/book.dat.damaged`（同じバイト列）として残し、学習した book を保存しました。2 つ目の edax_runner は 0.2 秒で止まり（終了 1）、1 つ目が 24 行を学習。1 つ目が終わった後も、強制終了の後も、次の起動は学習しました。
- 同梱のライブラリ 7 つは Edax 4.5.5 nikque.23 の配布物と同じバイト列で、ビルドしたときのフォルダーは入っていません。
- `dart format`、`dart analyze --fatal-infos --fatal-warnings`、`dart test`（27件）。
- 速さとメモリは測っていません。Linux・macOS の実機では試していません。

## 5.3.0+nikque.11

- 探索と book の結果は nikque.18 と同じです（Edax の確認：fforum-20-39 の結果・ノード数・読み筋、ライブラリの API 試験 204 項目）。
- ライブラリの大きさ：Windows の DLL 3 つは +1,024〜+1,536 バイト、Linux の 3 つは +98,336〜+110,656 バイト、macOS は +165,120 バイト（解析の命令のコードの分）。

確認（Windows、1〜2論理CPU）：

- 5.3.0+nikque.10 と同じ 5 種類のリストを、level 6、1スレッド・1局ずつと 2スレッド・`book-store-tasks = auto` で、公開の 5.3.0+nikque.10 と、同じ実行ファイル・`config.ini` にこの版の DLL を入れたものとで比較：終了コードはすべて 0、10 組中 9 組で book・`learning_list.txt`・`learned_log.txt` が同じ。残る 1 組（`book-randomness` 4 の行を含むリスト）は、`book-seed` を 1〜6 に固めると、6 通りとも book が同じでした（同じ行を含むもう 1 つのリストも 6 通りとも同じ）。
- 途中で切れた `data/book.dat` と学習する 1 行：`data/book.dat.damaged`（同じバイト列）として残し、学習した book を保存しました。2 つ目の edax_runner は 0.2 秒で止まり（終了 1）、1 つ目が 24 行を学習。1 つ目が終わった後も、強制終了の後も、次の起動は学習しました。
- 同梱のライブラリ 7 つは Edax 4.5.5 nikque.22 の配布物と同じバイト列で、ビルドしたときのフォルダーは入っていません。
- `dart format`、`dart analyze --fatal-infos --fatal-warnings`、`dart test`（27件）。
- 速さとメモリは測っていません。Linux・macOS の実機では試していません。

## 5.3.0+nikque.10

確認（Windows、1〜2論理CPU）：

- 途中で切れた `data/book.dat`（100,000バイト）と、学習する 1 行：5.3.0+nikque.9 は置き換えました（終了 0、`.damaged` なし）。この版は `data/book.dat.damaged`（同じバイト列）として残し、学習した book を保存しました。
- 1 つ目が同じフォルダーで 24 行を学習している間に 2 つ目を起動：この版では 2 つ目が 0.2 秒で止まり（終了 1）、1 つ目が 24 行を学習。直す前は両方が学習しました（`learned_log.txt` が 35 行）。1 つ目が終わった後も、強制終了の後も、次の起動は学習しました。
- 5.3.0+nikque.9 と同じ 5 種類のリストを、level 6、1スレッド・1局ずつと 2スレッド・`book-store-tasks = auto` で、公開の 5.3.0+nikque.9 と比較：終了コードはすべて 0、10 組中 9 組で book・`learning_list.txt`・`learned_log.txt` が同じ。残る 1 組（`book-randomness` 4 の行を含むリスト）は、どちらの版も 3 回の実行で同じ 3 通りの book になりました（その行の乱数による選択）。
- 速さ（Windows、論理CPU 32、27万局面の book に棋譜128本を level 18 で学習、5.3.0+nikque.9 と交互）：`book-store-tasks = auto`（既定）は32.6〜32.7秒（比0.995、4回）。`book-store-tasks = 1` は約117〜119秒で、比は4回の平均で1.009（4回とも遅い）ですが、同じ版でも1回ごとに±3%ほど揺れ、各回の最初の1回を除くと1.001です。1スレッド（棋譜4本、CPUサイクル、6回）では1.000。遅くなったかどうかは、まだ言い切れません。最大メモリは同じです（728・293 MiB）。
- `dart format`、`dart analyze --fatal-infos --fatal-warnings`、`dart test`（27件）。

## 5.3.0+nikque.9

- **公開後の確認（2026-10-15）**：同じ5.3.0+nikque.9の実行ファイルに nikque.14／15のDLLを入れ、5種類の同じリストを1スレッド・1局ずつ／4スレッド・autoで比較（計10組）。終了コードはすべて0、残る学習リストと学習済み記録は全組バイト一致。棋譜30件・誤差指定・空リストは6組とも正規化したbookが一致。同梱リスト・BOM/CRLF版は4組中2組のbookが一致し、2組は異なりました。同じ新版DLLのBOM/CRLFリストを3回繰り返してもbookが異なり（292／292／290局面）、乱数付きの行を含む比較では完全一致を確認していません。差の原因を版間の変更から完全に切り分けたものではありません。
- 学習済み行を抜く関数の試験用コピーで、リストを読んで保存用ファイルを書いた直後に別の行を追加：旧コードでは追加行が消え、新コードでは読み直して追加行が残り、学習済み記録も1回分だけでした。配布用のソース・実行ファイルに試験用の印は入れていません。
