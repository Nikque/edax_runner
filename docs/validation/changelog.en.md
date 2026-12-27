# Tests and measurements (changelog)

[日本語](changelog.ja.md)

The tests and measurements done for the versions of this fork, moved unchanged from [CHANGELOG.md](../../CHANGELOG.md). What changed in each version is in [CHANGELOG.md](../../CHANGELOG.md).

## 5.3.0+nikque.25

- The engine source is [Edax v4.5.5-nikque.39](https://github.com/Nikque/edax-reversi-AVX/tree/7ce7724fd30db6de4c9866bf2d68335d066eb89f) (commit `7ce7724fd30db6de4c9866bf2d68335d066eb89f`). `bin/config.ini` (the source of `config.ini`), the header of the public API and the evaluation file are the same as in the previous version.
- The three Windows DLLs are PGO builds (`/LTCG:PGO`). Their SHA-256 are:
  - `libedax-x64-v4.dll`: `31329c71cb118fee2183c2a56b92264c19e43985d0339e0962e5cea66291bc3c`
  - `libedax-x64-v3.dll`: `20a933ebd2b955b60f414aa2ba83f2ca3f2186d85c9e5b225b492d6b07ce203b`
  - `libedax-x64.dll`: `d3465109506c27d154340d5d4a39b3bfcfba47e6f86ac5e9d8c738d04f6d9e6b`
- The three Linux libraries are PGO builds of the same commit ([CI](https://github.com/Nikque/edax_runner/actions/runs/52060273802)). They need glibc 2.34 or later, as before. All 260 checks of the libedax API passed.
  - `libedax.so`: `9fb34e985e3f14d53b74490f0f0211932b026c880d328f35bf8ad23b46c3321e`
  - `libedax-v3.so`: `1e3870d6a7de2d0c9c19fd9f7b7f69bb55cec8426e5c7f41d9f4a4c8633372f6`
  - `libedax-v4.so`: `8d25a079a57065c44c205c965f7e02622c7ac52030df8a89dafde4f7a6846a20`
- The macOS library is a PGO build from the [CI](https://github.com/Nikque/edax-reversi-AVX/actions/runs/52059987199) of the C version nikque.39. It supports both Apple silicon and Intel.
  - `libedax.universal.dylib`: `e624cc6413deb6668b240234f9713aa497210ec6547bde29dc7eaa68b6954a6d`
- Dart formatting, static analysis and all 40 tests passed on Windows.
- With a locally built executable, each of the three DLLs learned a list with 8 games, a `[1 1]` deviate, `fix` and an illegal move. With one thread and `book-reproducible on`, the books were the same as with the DLLs of 5.3.0+nikque.24 (nikque.38) but for the time of the save (all three).

---

## 5.3.0+nikque.24

- The engine source is [Edax v4.5.5-nikque.38](https://github.com/Nikque/edax-reversi-AVX/tree/154e7c614a6f07376f0a3a9c0ad01238c695724b) (commit `154e7c614a6f07376f0a3a9c0ad01238c695724b`). `bin/config.ini` (the source of `config.ini`), the public API header and the evaluation file are the same as in the previous release.
- The three Windows DLLs are PGO builds (`/LTCG:PGO`). Their SHA-256 are:
  - `libedax-x64-v4.dll`: `8edaeacafa4b9b322cb8a977c94f5ffed851bb2929de0f3f1b09d8b6341b5c91`
  - `libedax-x64-v3.dll`: `0e3ba0db4133cdeb97a46381a1e74cc5dd5626a606a91c1e0614ad73b50157c7`
  - `libedax-x64.dll`: `e1955c78a544c78d52fec409a0bc87d9caa7ab05e7a9b1463bb0996581578b32`
- The three Linux libraries are PGO builds of the same commit ([CI](https://github.com/Nikque/edax_runner/actions/runs/51910042540)). They need glibc 2.34 or later, as before. All 260 checks of the libedax API passed.
  - `libedax.so`: `34e624adba5db085175789a82a1a50c12ee63b44986667ce55cadd0bf8054f94`
  - `libedax-v3.so`: `0cd2323fbee7657fb0e239ad8dd6c6c8efb14b04f1f65a0dd935038934ba7eb2`
  - `libedax-v4.so`: `d6600832e0687b207ecac686faf6770905fe38168077427b0b08d01c4813d2cf`
- The macOS library is a PGO build from the [CI](https://github.com/Nikque/edax-reversi-AVX/actions/runs/51909724269) of the C version nikque.38. It supports both Apple silicon and Intel.
  - `libedax.universal.dylib`: `5adc40865a87a0226dc1d07fc350e7a96feedd64198022877879a684a4f83d18`
- Dart formatting, static analysis and all 40 tests passed on Windows.
- With a locally built executable, each of the three DLLs was chosen and learned a list with 8 games, a `[1 1]` deviate, `fix`, an illegal move and `exit`. Learning 3 games at the same time, continuing after Ctrl+C and after a kill, broken lists and a folder with Japanese characters and spaces were also checked.
- The books learned from the same list with one thread and `book-reproducible on` were the same in every position as with the DLL of 5.3.0+nikque.23 (nikque.36): 214 positions from an empty book, 270,798 positions from a book of 11.9 MB. A second run gave the same books.
- The books were also the same in every position as with the released DLLs of nikque.36 and nikque.37 (both books).
- The handling of the list before and after the change was compared with 300,000 random lists (900,000 comparisons), with no difference.
- The breakdown of the time was measured on Windows with one CPU and the bundled DLL of nikque.38. edax_runner itself took about 0.4 to 0.6% of the total with a list of 8 lines, and about 1.5% with a list of 100,000 lines.
- The time to remove lines was measured with the executables before and after the change, on lines with an illegal move (nothing is learned, the lines are only removed): the DLL of nikque.38, one CPU, the median CPU time of 5 alternating runs each. With a list of 100 lines the difference was within the noise of the measurement, and so was the difference in the time to learn 8 lines.
- With the DLLs of nikque.36 and nikque.38, a list including a deviate and `fix` was learned with one thread and `book-reproducible on`. Before and after the change, `learning_list.txt` and `learned_log.txt` were the same, and the books differed only in the time of the save.

---

## 5.3.0+nikque.23

- The engine source is [Edax v4.5.5-nikque.36](https://github.com/Nikque/edax-reversi-AVX/tree/05e04ed80a6e10d35f44bd15ea2911b5ff58c941). Its public API header and the `bin/config.ini` that the bundled `config.ini` comes from are the same as in the previous version. So are the evaluation weights.
- The three Windows DLLs match the PGO DLLs in the [official release ZIP](https://github.com/Nikque/edax-reversi-AVX/releases/tag/v4.5.5-nikque.36) byte for byte.
- With the bundled libraries in place, Dart formatting, static analysis and tests, and the sample runs on Linux, Windows and macOS passed in CI. [Dart CI](https://github.com/Nikque/edax_runner/actions/runs/46737812245)
- Each Linux shared library was instrumented and trained on 19 endgame positions, then linked using the collected profile. All three passed 260 API checks each. The highest glibc symbol version required by these libraries is 2.34. [Linux build and tests](https://github.com/Nikque/edax_runner/actions/runs/46728965155)
- The Linux training used the same script as 5.3.0+nikque.22 (before self-play was added). The training run stopped twice on runners without AVX-512 and ran on the third attempt.
- The Apple silicon and Intel shared libraries were profiled and built on native macOS runners. Each passed 260 API checks. [Build and tests of the bundled slices](https://github.com/Nikque/edax_runner/actions/runs/46720951026)
- Learning with the local executable was not run this time.

---

## 5.3.0+nikque.22

- The engine source is [Edax v4.5.5-nikque.35](https://github.com/Nikque/edax-reversi-AVX/tree/2370494c98aa04470c5b7e5170a01ff6fa3b0f2f). Its public API header and the `bin/config.ini` that the bundled `config.ini` comes from are the same as in the previous version. So are the evaluation weights.
- The three Windows DLLs match the PGO DLLs in the [official release ZIP](https://github.com/Nikque/edax-reversi-AVX/releases/tag/v4.5.5-nikque.35) byte for byte. Dart formatting, static analysis and all 38 tests passed. The local executable learned a synthetic book at level 1, chose the v4 library, and gave the same book as 5.3.0+nikque.21.
- Each Linux shared library was instrumented and trained on 19 endgame positions, then linked using the collected profile. All three passed 260 API checks each and exported the same symbols as their ordinary builds. The highest glibc symbol version required by these libraries is 2.34. [Linux build and tests](https://github.com/Nikque/edax_runner/actions/runs/46179458972)
- The Linux training used the same script as 5.3.0+nikque.21 (before self-play was added). The script with self-play did not finish within the CI time limit, as with nikque.34.
- The Apple silicon and Intel shared libraries were profiled and built on native macOS runners. Each passed 260 API checks. [Build and tests of the bundled slices](https://github.com/Nikque/edax_runner/actions/runs/46175160750)

---

## 5.3.0+nikque.21

- The engine source is [Edax v4.5.5-nikque.34](https://github.com/Nikque/edax-reversi-AVX/tree/4d16210cc91bb99fddaa372dceef8e2ca8990bfc). Its public API header matches the previous version. The evaluation weights and the active entries in the bundled `config.ini` were also checked.
- The three Windows DLLs match the replacements in the [official PGO release ZIP](https://github.com/Nikque/edax-reversi-AVX/releases/tag/v4.5.5-nikque.34) byte for byte. All 38 Dart tests passed. With each of the baseline, v3 and v4 DLLs, the runner learned two synthetic games, saved the book and read it back after a restart.
- Each Linux shared library was instrumented and trained on self-play and 19 endgame positions, then linked using the collected profile. All three passed 260 API checks each and exported the same symbols as their ordinary builds. The highest glibc symbol version required by these libraries is 2.34. [Linux build and tests](https://github.com/Nikque/edax_runner/actions/runs/45747705280)
- The Apple silicon and Intel shared libraries were profiled and built on native macOS runners. Each passed 260 API checks. Both slices extracted from the universal library match the tested binaries byte for byte. [Build and tests of the bundled slices](https://github.com/Nikque/edax_runner/actions/runs/45748617123)

---

## 5.3.0+nikque.20

- All three Windows libraries, all three Linux libraries, and the macOS library match the published nikque.33 ZIP. The evaluation data is unchanged.
- The bundled `config.ini` matches `bin/config.ini` of the nikque.33 ZIP except for its first lines. The Windows nikque.33 engine read it without warnings; a wrong value of `pc-mob` in it gave a warning, so the file is read.
- Dart formatting, static analysis, and all 38 tests passed on Windows. The local executable built successfully.
- Synthetic-book learning (level 1) passed with the new Windows executable. It selected the AVX-512 library and updated the book and learning log. The book was the same as with 5.3.0+nikque.19.

---

## 5.3.0+nikque.19

- All three Windows libraries, all three Linux libraries, and the macOS library match the published nikque.32 ZIP. The evaluation data is unchanged.
- Dart formatting, static analysis, and all 38 tests passed on Windows. The local executable built successfully.
- Synthetic-book learning (level 1) passed with the new Windows executable. It selected the AVX-512 library and updated the book and learning log. The book was the same as with 5.3.0+nikque.17.

---

## 5.3.0+nikque.18

- All three Windows libraries, all three Linux libraries, and the macOS library match the published nikque.31 ZIP.
- Dart formatting, static analysis, and all 38 tests passed on Windows. The local executable built successfully.
- Synthetic-book learning passed with the new Windows executable and with the previous runner executable paired with the new libraries on WSL. The WSL test copy was launched with Ubuntu 24.04 glibc. Both selected the AVX-512 library and updated the book and learning log.

---

## 5.3.0+nikque.17

- All three Windows libraries, three Linux libraries, and the macOS library match the nikque.30 release ZIP. Evaluation data and configuration are unchanged.
- Dart formatting, static analysis and 38 tests passed on Windows. The local executable built successfully.
- A synthetic-book test selected the AVX-512 DLL, completed learning, and updated the book and learning log.

---

## 5.3.0+nikque.16

- The seven libraries match the published nikque.29 ZIP (taken again from the release and checked against its digest and SHA256SUMS); before the change, each was that of the nikque.27 ZIP. No build folder names were found. Sizes: the Windows DLLs +512 bytes each, the Linux libraries 0 to +4,096 bytes, the macOS library +48 bytes. `bin/config.ini` is the same in nikque.27 and nikque.29, and `resources/data/eval.dat` is the `bin/data/eval.dat` of nikque.29.
- On Windows (logical CPUs 28 to 31), Dart format and analysis passed and 38 tests passed. `edax_runner.exe` was built from this source with `dart compile exe`, as in the CI.
- Against the published 5.3.0+nikque.15 (its executable, libraries and configuration), with the new executable, the Windows libraries of nikque.29 and the same `config.ini`: the 10 runs (5 lists, 1 thread and 2 threads) all exited 0 with the same learning lists and logs, and the same books except one 2-thread run (`games`, `book-store-tasks auto`); its book changes from run to run with either version (run again, the old book of the first run was the same as the new book of the second).
- Small test data, at most two logical CPUs for each run. Linux and macOS execution, speed and memory were not tested.

## 5.3.0+nikque.15

- The seven libraries match the published nikque.27 ZIP (taken again from the release and checked against its digest and SHA256SUMS). No build folder names were found. Sizes: the Windows DLLs +1,536 to +3,584 bytes, the Linux libraries 0 to +8,192 bytes, the macOS library +480 bytes. `bin/config.ini` of Edax is the same as in nikque.26, and `resources/data/eval.dat` is the same as `bin/data/eval.dat` of nikque.27.
- On Windows (logical CPUs 16 to 19), Dart format and analysis passed and 38 tests passed. `edax_runner.exe` was built from this source with `dart compile exe`, as in the CI.
- Against the published 5.3.0+nikque.14 (its executable, libraries and configuration), with the new executable, the Windows libraries of nikque.27 and the same `config.ini`: all 10 old/new comparisons exited 0, and had identical learning lists and logs and the same numbers of errors, warnings and book saves in the output; eight books matched. The other two (the lists `base` and BOM/CRLF, each with a line of `book-randomness` 4, one thread) differ by the random choice: with `book-seed` fixed to 1 to 6, the canonical books of old and new matched for all six seeds of both lists (12 pairs).
- A truncated book (a test book cut at 40,000 bytes) was kept as `data/book.dat.damaged` (the same bytes) and the learned book saved; a concurrent second startup was rejected (exit 1) while the first learned 24 lines; startup after normal and forced termination succeeded.
- A test book held without sharing for the first 5 seconds of the startup: edax_runner stopped with an error (exit 1) without learning; `book.dat` and `learning_list.txt` were unchanged, with no `.damaged`. Held for 1 second (libedax waited and opened it again) or not held: it learned as usual, and the canonical books were the same. The same with `libedax-x64.dll` only and with the three Windows DLLs (`-v4` chosen). For reference, the published 5.3.0+nikque.14 executable with the libedax of nikque.27 and the book held 5 seconds kept the book and the list, but learned, could not save the book and ended with exit 255 after 31 seconds, leaving `data/book.dat.saving`.
- A list with CR-only line ends (two lines, `exit`, one line): the two lines were learned and edax_runner stopped at `exit`, leaving the last line in the list; 5.3.0+nikque.14 skipped the whole list as one line of unknown format.
- Small test data, levels 1 to 8, and at most two logical CPUs for each run. Linux and macOS execution, speed and memory were not tested. An edit of `learning_list.txt` saved while it is rewritten was tested by the Dart tests only; the first line taken after the book is loaded and the book not saved after a group with no game learned were not tried end to end.

## 5.3.0+nikque.14

- The seven libraries match the published nikque.26 ZIP (taken again after the release and checked against its SHA256SUMS). No build folder names were found. Sizes: the Windows DLLs +17,920 to +19,456 bytes, the Linux libraries +8,192 to +12,288 bytes, the macOS library +33,024 bytes (the code of the export).
- On Windows (logical CPUs 16 to 19), Dart format and analysis passed and 27 tests passed. With the published 5.3.0+nikque.13 executable and configuration, all 10 old/new comparisons exited 0 and had identical learning lists and logs; nine books matched. The tenth (the BOM/CRLF list with a line of `book-randomness` 4, one thread) differs by the random choice: with `book-seed` fixed to 1 to 6, the canonical books of old and new matched for all six seeds, and for the list `base` too (12 pairs).
- A truncated book was kept as `data/book.dat.damaged` (the same bytes) and the learned book saved; a concurrent second startup was rejected (exit 1) while the first learned 24 lines; startup after normal and forced termination succeeded. Small test data and at most two logical CPUs.
- Linux and macOS execution, speed and memory were not tested. `edax_book_deviate_export` itself was tested in the API checks of Edax (218 checks of the libraries), not through edax_runner.

## 5.3.0+nikque.13

- The seven libraries match the published nikque.25 ZIP. No build source paths were found. Windows DLL and macOS library sizes are unchanged; the Linux libraries grew by 4,096 bytes each.
- On Windows, Dart format and analysis passed and 27 tests passed. With the published 5.3.0+nikque.12 executable and configuration, all 10 old/new comparisons exited 0 and had identical learning lists and logs. Seven books matched. For two single-thread lists with random choices, all six fixed seeds produced identical canonical books. For a two-thread game list, scheduling can affect the learned book; in three runs per version with seed 1, the six canonical books matched.
- A truncated book was preserved, concurrent second startup was rejected, and startup after normal and forced termination succeeded. The comparison used small test data and at most two CPUs.
- Linux and macOS execution, speed and memory were not tested.
## 5.3.0+nikque.12

- The search and the books are the same as with nikque.22 (the checks of Edax: the results, node counts and lines of fforum-20-39, 204 API checks of the libraries).
- The libraries: the 3 Windows DLLs are 512 bytes larger, the 3 Linux ones 8,192 bytes, the macOS one has the same size (not the same bytes).

Checks (Windows, one or two logical CPUs):

- The same five lists as for 5.3.0+nikque.11, at level 6, with 1 thread / one game at a time and 2 threads / `book-store-tasks = auto`, against 5.3.0+nikque.11 as published, with the same executable and `config.ini` and the DLLs of this version: every exit code 0, the same books, `learning_list.txt` and `learned_log.txt` in 8 of 10 pairs; `learning_list.txt` and `learned_log.txt` are the same in all 10.
  - With 1 thread, the list `base` (with a line of `book-randomness` 4): with `book-seed` set to 1 to 6, the books of both are the same for the 6 seeds.
  - With 2 threads, the list of 30 games: 5.3.0+nikque.11 as published gave 3 books in 3 runs by itself, and the books still varied with `book-seed` fixed (the order of the 2 games learned at once); both gave some of the same books. With 1 thread, the books of this list are the same.
- A truncated `data/book.dat` and one line to learn: it is kept as `data/book.dat.damaged` (the same bytes) and the learned book is saved. A second edax_runner stops in 0.2 seconds (exit 1) and the first one learns 24 lines. After the first one ended, and after it was killed, the next one starts and learns.
- The 7 bundled libraries are those of Edax 4.5.5 nikque.23 byte for byte and hold no build folder.
- `dart format`, `dart analyze --fatal-infos --fatal-warnings`, `dart test` (27 tests).
- The speed and the memory were not measured. Not tried on Linux and macOS.

## 5.3.0+nikque.11

- The search and the books are the same as with nikque.18 (the checks of Edax: the results, node counts and lines of fforum-20-39, 204 API checks of the libraries).
- The libraries: the 3 Windows DLLs are 1,024 to 1,536 bytes larger, the 3 Linux ones 98,336 to 110,656 bytes, the macOS one 165,120 bytes (the code of the analysis commands).

Checks (Windows, one or two logical CPUs):

- The same five lists as for 5.3.0+nikque.10, at level 6, with 1 thread / one game at a time and 2 threads / `book-store-tasks = auto`, against 5.3.0+nikque.10 as published, with the same executable and `config.ini` and the DLLs of this version: every exit code 0, the same books, `learning_list.txt` and `learned_log.txt` in 9 of 10 pairs. In the 10th (a list with a line of `book-randomness` 4), with `book-seed` set to 1 to 6, the books are the same for the 6 seeds (and for another list with the same line).
- A truncated `data/book.dat` and one line to learn: it is kept as `data/book.dat.damaged` (the same bytes) and the learned book is saved. A second edax_runner stops in 0.2 seconds (exit 1) and the first one learns 24 lines. After the first one ended, and after it was killed, the next one starts and learns.
- The 7 bundled libraries are those of Edax 4.5.5 nikque.22 byte for byte and hold no build folder.
- `dart format`, `dart analyze --fatal-infos --fatal-warnings`, `dart test` (27 tests).
- The speed and the memory were not measured. Not tried on Linux and macOS.

## 5.3.0+nikque.10

Checks (Windows, one or two logical CPUs):

- A truncated `data/book.dat` (100,000 bytes) and one line to learn: 5.3.0+nikque.9 replaced it (exit 0, no `.damaged`); this version keeps it as `data/book.dat.damaged` (the same bytes) and saves the learned book.
- A second edax_runner started while the first learns 24 lines in the same folder: with the change, it stops in 0.2 seconds (exit 1) and the first one learns the 24 lines; without it, both learned (35 lines in `learned_log.txt`). After the first one ended, and after it was killed, the next one starts and learns.
- The same five lists as for 5.3.0+nikque.9, at level 6, with 1 thread / one game at a time and 2 threads / `book-store-tasks = auto`, against 5.3.0+nikque.9 as published: every exit code 0, the same books, `learning_list.txt` and `learned_log.txt` in 9 of 10 pairs. In the 10th (a list with a line of `book-randomness` 4), three runs of each version gave the same three books (the random choice of the line).
- Speed (Windows, 32 logical CPUs, 128 games learned at level 18 into a book of 270,000 positions, alternating with 5.3.0+nikque.9): `book-store-tasks = auto` (the default) 32.6 to 32.7 seconds (ratio 0.995, 4 rounds). `book-store-tasks = 1` about 117 to 119 seconds: the ratio is 1.009 over 4 rounds (all 4 slower), but one run differs from the next by about ±3 % with the same version, and without the first run of each round the ratio is 1.001; with one thread (4 games, CPU cycles, 6 rounds) it is 1.000. Whether it became slower is not settled yet. The same peak memory (728 and 293 MiB).
- `dart format`, `dart analyze --fatal-infos --fatal-warnings`, `dart test` (27 tests).

## 5.3.0+nikque.9

- **Post-release checks (2026-10-15)**: the same 5.3.0+nikque.9 executable with nikque.14/15 DLLs, five identical lists, with 1 thread / one game at a time and 4 threads / auto (10 pairs). Every exit code was 0; remaining lists and learned logs matched byte for byte in every pair. Canonical books matched in all six pairs using 30 games, error limits or an empty list. Two of four pairs using the bundled list or its BOM/CRLF form matched; two differed. Repeating the BOM/CRLF list three times with the same new DLL also changed the book (292/292/290 positions). Exact book equality was not established for lists with random-play lines; the cause of those differences was not fully isolated from version changes.
- In test-only copies of the learned-line removal function, an edit was injected after reading the list and writing the saving file: the old code lost the added line; the new code reread the list, kept it and wrote one learned-log entry. No test hook was added to distributed source or binaries.
