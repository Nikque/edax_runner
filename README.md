# edax_runner

[日本語](README.ja.md) · [Releases](https://github.com/Nikque/edax_runner/releases) · [Changelog](CHANGELOG.md)

![Dart CI](https://github.com/Nikque/edax_runner/workflows/Dart%20CI/badge.svg)

<p align="center">
<img src="https://github.com/Nikque/edax_runner/blob/nikque-fixes/resources/logo.png?raw=true" alt="edax-runner" />
</p>

A tiny tool that makes [edax-reversi](https://github.com/Nikque/edax-reversi-AVX) learn **automatically**.

- You write what to learn in a text file with a simple format.
  - You can check in the log what has been learned.
- It runs on Mac, Windows and Linux.

This is a fork of [sensuikan1973/edax_runner](https://github.com/sensuikan1973/edax_runner), and it learns with [Edax 4.5.5 (nikque)](https://github.com/Nikque/edax-reversi-AVX). For the differences from the original edax_runner, see [What this fork changes](#what-this-fork-changes).

![demo](https://github.com/Nikque/edax_runner/blob/nikque-fixes/resources/demo.gif)

## Usage

1. Download the file for your OS from the [latest Release](https://github.com/Nikque/edax_runner/releases/latest).
2. Write what you want edax to learn in `learning_list.txt`.
3. Edit `config.ini` to your liking.
4. (Optional) Put your own `book.dat` at `data/book.dat`.
5. Run edax_runner.
6. Check what has been learned in `learned_log.txt`.

<details><summary>Mac</summary>

```sh
./edax_runner
```

</details>

<details><summary>Windows</summary>

```sh
start ./edax_runner.exe
```

</details>

<details><summary>Linux</summary>

```sh
./edax_runner
```

</details>

### How to write learning_list.txt ?

There are **only 5 rules**. An example is [here](https://github.com/Nikque/edax_runner/blob/nikque-fixes/resources/learning_list.txt).

| purpose                        | format                                 | example                |
| :----------------------------- | :------------------------------------- | :--------------------- |
| learn one game of edax vs edax | `{book-randomness},{move}`             | `2,F5F6F7F8`           |
| `book deviate` command         | `[relativeError absoluteError] {move}` | `[1 1] F5F6F7F8`       |
| comment                        | `// {your comment}`                    | `// I like Brightwell` |
| `book fix` command             | `fix`                                  | `fix`                  |
| stop edax_runner               | `exit`                                 | `exit`                 |

- Notes
  - The default value of `book-randomness` is `0`. `F5F6F7` is the same as `0,F5F6F7`.
  - For `book deviate`, see the [edax document](https://sensuikan1973.github.io/edax-reversi/book_8c.html#ae9ee489a468274fd83808c53da0418c9) and the [Choirokoitia document](https://choi.lavox.net/edax/start).
  - Blank lines are ignored.
  - A line that can't be learned (unknown format, illegal move) is skipped. It's recorded in `learned_log.txt` as a comment like `// [edax_runner] skipped (illegal move): F5F5`.
  - You can edit `learning_list.txt` while edax_runner is running.
    - edax_runner reads `learning_list.txt` again each time it has finished learning a line. For games learned at the same time, it reads it again after each group.
    - For example, if you add `exit` at the top, edax_runner stops after the current line (or group).
  - `learning_list.txt` may be saved while edax_runner rewrites it to remove the learned line. Then edax_runner reads it again and removes the line from what was saved.
    - If it keeps being saved for about a minute, edax_runner stops without rewriting `learning_list.txt`.
    - The learned line is recorded in `learned_log.txt`, and is learned again at the next run.
  - The comments can be written in any encoding except UTF-16.

## What this fork changes

Compared with the original edax_runner 5.3.0:

| | Original edax_runner 5.3.0 | This fork |
| :-- | :-- | :-- |
| [Edax](#1-edax-455-nikque-instead-of-edax-44) | Edax 4.4 | Edax 4.5.5 (nikque): faster searches, less memory |
| [libedax](#2-a-library-for-each-level-of-cpu) | one library per OS | the fastest one which your CPU can run (any x86-64, AVX2, AVX-512); all the functions of the original libedax, usable by other programs too |
| [Settings](#3-settings-in-configini) | `edax.ini` | `config.ini` of Edax 4.5.5 (nikque) (`edax.ini` is still read) |
| [Learning](#4-several-games-are-learned-at-the-same-time) | a game after the other | several games at the same time: about 3 times faster with 32 logical CPUs |
| [`learning_list.txt`](#5-fixes-of-learning_listtxt-and-of-saving) | 8 bugs (below) | fixed |
| [Saving](#5-fixes-of-learning_listtxt-and-of-saving) | files are overwritten | files are replaced after saving to another file |

The way to use it and the format of `learning_list.txt` are the same.

### 1. Edax 4.5.5 (nikque) instead of Edax 4.4

- edax is [Edax 4.5.5 (nikque)](https://github.com/Nikque/edax-reversi-AVX).
- Its `libedax` has the same functions as [the original one](https://github.com/sensuikan1973/edax-reversi). So [libedax4dart](https://pub.dev/packages/libedax4dart) is used as it is.
- It searches faster and uses less memory.
- At the same level, the scores can differ from those of Edax 4.4.
- The book file is compatible: Edax 4.4 can also read a book saved by this version.

### 2. A library for each level of CPU

`resources/dll/` and the Release ZIPs hold the libedax of [Edax 4.5.5 (nikque)](https://github.com/Nikque/edax-reversi-AVX).

- All the 93 functions of the original libedax are available, with the same names, arguments and data layout.
- It also has functions of its own, such as `edax_book_deviate2`, `edax_book_deviate3`, `edax_book_store_games`, `edax_book_store_tasks` and `libedax_cpu_level`.
- Since Edax 4.5.5 nikque.26 (5.3.0+nikque.14), `edax_book_deviate_export` is also available. It writes the lines that `book deviate`, `deviate2` or `deviate3` follows to a text file, without expanding the book.
- Since nikque.27 (5.3.0+nikque.15), `edax_book_file_status` is also available. It tells whether the book file could be read and opened at startup. edax_runner uses it too.
- The added functions are listed in [chapter 12 of the Edax manual](https://github.com/Nikque/edax-reversi-AVX/blob/edax-4.5.5-fixes/manual/en/12-integration.md). edax_runner itself only uses a few of them.

libedax is built for several levels of CPU. On Windows and Linux, edax_runner uses the fastest one that your CPU can run. On Mac, `libedax.universal.dylib` is for both Apple silicon and Intel.

| CPU                  | Windows              | Linux           |
| :------------------- | :------------------- | :-------------- |
| any x86-64           | `libedax-x64.dll`    | `libedax.so`    |
| x86-64-v3 (AVX2)     | `libedax-x64-v3.dll` | `libedax-v3.so` |
| x86-64-v4 (AVX-512)  | `libedax-x64-v4.dll` | `libedax-v4.so` |

edax_runner prints the one it uses, like `[edax_runner] use "libedax-x64-v4.dll".`

**Using these libraries in another program**

- They are not tied to edax_runner.
- Any program written for libedax can use them: put the library and `data/eval.dat` in the same folder as the program. This includes programs using [libedax4dart](https://pub.dev/packages/libedax4dart), and programs calling the functions of `libedax.h` from C, Python, C# and so on.
- See [section 12.2 "The library (libedax)" of the Edax 4.5.5 (nikque) manual](https://github.com/Nikque/edax-reversi-AVX/blob/edax-4.5.5-fixes/manual/en/12-integration.md) for the header (`src/libedax.h`), a short example (`tests/libedax_example.c`), the differences from the original libedax, and the libraries for Android.
- The libraries are also in the ZIPs of the Edax 4.5.5 (nikque) [Releases](https://github.com/Nikque/edax-reversi-AVX/releases).

### 3. Settings in config.ini

- The settings are in `config.ini`. It is the same file as the `config.ini` of Edax 4.5.5 (nikque). The comments in the file explain each setting.
- The default settings are:
  - The level is 18.
  - All the logical CPUs are used (`n-tasks = auto`).
  - The depth of the book is that of your `book.dat` (`book-depth = auto`).
- `edax.ini` is still read if it exists, but `config.ini` takes priority.

### 4. Several games are learned at the same time

As many games as `book-store-tasks` of `config.ini` are learned at the same time. The default is `auto`: as many games as `n-tasks`.

Learning goes as follows.

1. edax_runner takes the next lines of edax vs edax from `learning_list.txt`, up to that number.
2. libedax plays these games at the same time.
3. libedax searches the positions of all these games at the same time, and stores them in the book.
4. The book is linked, negamaxed and saved once for the group.

- With `book-store-tasks = 1`, games are learned one at a time, as in the original edax_runner.
- One edax_runner uses all the CPUs. There is no longer any need to run several edax_runner and merge their books later. Measured with 128 games at level 18 on a PC with 32 logical CPUs:

  | | time |
  | :-- | :-- |
  | `book-store-tasks = auto` (default) | 35 to 36 seconds |
  | `book-store-tasks = 1` | 113 seconds (134 seconds with `n-tasks = 8`) |
  | 8 edax_runner at the same time, `n-tasks = 4`, then merging their books | 42 + 2 seconds |
  | 16 edax_runner at the same time, `n-tasks = 2`, then merging their books | 35 + 3 seconds |

- The book is not exactly the same as the one learned with `book-store-tasks = 1`.
  - How much it differs is in [section 7.2 of the Edax 4.5.5 (nikque) manual](https://github.com/Nikque/edax-reversi-AVX/blob/edax-4.5.5-fixes/manual/en/07-book-learning.md) ("Learning several games in parallel: book-store-tasks").
  - The details of the measurements are in [the Edax test records (nikque.7)](https://github.com/Nikque/edax-reversi-AVX/blob/edax-4.5.5-fixes/docs/validation/nikque.en.md#v455-nikque7).
- The games of a group are played with the book as it was before the group.
- The moves of each game aren't printed.
- `book deviate`, `fix` and a single line of edax vs edax are learned one by one.
  - Even for a single game, its positions are searched at the same time.
  - 30 single games at level 18 took 18 seconds, against 35 seconds with `book-store-tasks = 1`. These were measured by entering the same commands in edax.
- If you still run several edax_runner at the same time, set `n-tasks` so that the total number of threads doesn't exceed the number of CPUs.

### 5. Fixes of learning_list.txt and of saving

| | Original edax_runner 5.3.0 | This fork |
| :-- | :-- | :-- |
| a blank line | edax_runner stopped | ignored |
| a line which can't be learned (unknown format, illegal move) | removed as if it had been learned (edax ignores an illegal move and the following ones, so a game was learned from an unintended position) | skipped with a warning, and recorded in `learned_log.txt` as a comment |
| a comment which isn't UTF-8 (e.g. Shift_JIS) | edax_runner crashed | accepted (any encoding except UTF-16) |
| line terminators (CRLF) | replaced by LF | kept |
| `learning_list.txt` edited while learning | another line was removed instead of the learned one | the learned line is removed |
| `fix` | the book wasn't saved right after it | saved |
| `exit` | wasn't removed from `learning_list.txt`, so edax_runner couldn't be restarted without editing it | removed |
| edax_runner killed while saving | `book.dat` and `learning_list.txt` could be broken | they are replaced after saving to another file |

Other changes:

- `[0 0]F5F6`, `[ 0 0 ] F5F6` and `2, F5F6` are accepted.
- The directory of the executable is used if `learning_list.txt` isn't in the current directory.
- `learning_list.txt` is handled faster and with less memory.
  - `learning_list.txt` is handled as bytes.
  - It's read twice for each line learned: to take the line out, and to check that it hasn't changed before it is rewritten.
- If `book.dat` can't be saved, saving is retried every second, up to 30 times. For example, another program may have `book.dat` open.
  - If it still can't be saved, edax_runner stops without changing `learning_list.txt`.
  - Since 5.3.0+nikque.3. Before, the lines were removed as learned even if the book wasn't saved.
- If `book.dat` could not be read at startup (damaged, truncated), it is kept as `data/book.dat.damaged` before the learned book replaces it.
  - If it cannot be kept, edax_runner stops without changing `learning_list.txt`.
  - Since 5.3.0+nikque.10, with the libedax of Edax 4.5.5 nikque.16 or later.
- If `book.dat` could not be opened at startup (another program had it open without sharing, and so on), libedax waits about 2 seconds and tries again.
  - If it still cannot be opened, edax_runner stops without learning. It changes neither `book.dat` nor `learning_list.txt`. Run it again later.
  - Since 5.3.0+nikque.15, with the libedax of Edax 4.5.5 nikque.27 or later, which has the function `edax_book_file_status`.
  - An older libedax took such a file for a damaged one. edax_runner then learned into an empty book, and moved the original `book.dat` to `.damaged`.
- A second edax_runner started in the same folder stops without doing anything. Since 5.3.0+nikque.10.
  - While it runs, edax_runner locks `edax_runner.lock` in the folder.
- `book.dat`, `learning_list.txt` and `learned_log.txt` aren't broken even if edax_runner is killed.
  - The line being learned is learned from the beginning at the next run. For games learned at the same time, the whole group is learned again from the beginning.
  - If edax_runner is killed right after saving the book, before rewriting `learning_list.txt`, the line (or group) is learned once more. So it can be recorded twice in `learned_log.txt`.

### Versions

| edax_runner | Edax | |
| :-- | :-- | :-- |
| [5.3.0+nikque.25](https://github.com/Nikque/edax_runner/releases/tag/v5.3.0-nikque.25) | [4.5.5 nikque.39](https://github.com/Nikque/edax-reversi-AVX/releases/tag/v4.5.5-nikque.39) | libedax with fixes for books that could be lost when a save failed |
| [5.3.0+nikque.24](https://github.com/Nikque/edax_runner/releases/tag/v5.3.0-nikque.24) | [4.5.5 nikque.38](https://github.com/Nikque/edax-reversi-AVX/releases/tag/v4.5.5-nikque.38) | libedax with faster book commands and less memory for books. Faster removal of learned lines from a long `learning_list.txt`. |
| [5.3.0+nikque.23](https://github.com/Nikque/edax_runner/releases/tag/v5.3.0-nikque.23) | [4.5.5 nikque.36](https://github.com/Nikque/edax-reversi-AVX/releases/tag/v4.5.5-nikque.36) | libedax with the fix of the slowdown of exact searches with no selectivity (reported by Toshihiko Okuhara). |
| [5.3.0+nikque.22](https://github.com/Nikque/edax_runner/releases/tag/v5.3.0-nikque.22) | [4.5.5 nikque.35](https://github.com/Nikque/edax-reversi-AVX/releases/tag/v4.5.5-nikque.35) | libedax with the changes of Toshihiko Okuhara: no AVX2 gather instructions, less memory in the AVX-512 build. |
| [5.3.0+nikque.21](https://github.com/Nikque/edax_runner/releases/tag/v5.3.0-nikque.21) | [4.5.5 nikque.34](https://github.com/Nikque/edax-reversi-AVX/releases/tag/v4.5.5-nikque.34) | PGO builds of libedax with fixes for book repair, saving and cancellation in threaded search. |
| [5.3.0+nikque.20](https://github.com/Nikque/edax_runner/releases/tag/v5.3.0-nikque.20) | [4.5.5 nikque.33](https://github.com/Nikque/edax-reversi-AVX/releases/tag/v4.5.5-nikque.33) | libedax update with a new move ordering; `config.ini` the same as nikque.33 |
| [5.3.0+nikque.19](https://github.com/Nikque/edax_runner/releases/tag/v5.3.0-nikque.19) | [4.5.5 nikque.32](https://github.com/Nikque/edax-reversi-AVX/releases/tag/v4.5.5-nikque.32) | libedax update with a faster exact endgame search |
| [5.3.0+nikque.18](https://github.com/Nikque/edax_runner/releases/tag/v5.3.0-nikque.18) | [4.5.5 nikque.31](https://github.com/Nikque/edax-reversi-AVX/releases/tag/v4.5.5-nikque.31) | libedax update for Windows, Linux, and macOS |
| [5.3.0+nikque.17](https://github.com/Nikque/edax_runner/releases/tag/v5.3.0-nikque.17) | [4.5.5 nikque.30](https://github.com/Nikque/edax-reversi-AVX/releases/tag/v4.5.5-nikque.30) | libedax update with an exact-endgame fix |
| [5.3.0+nikque.16](https://github.com/Nikque/edax_runner/releases/tag/v5.3.0-nikque.16) | [4.5.5 nikque.29](https://github.com/Nikque/edax-reversi-AVX/releases/tag/v4.5.5-nikque.29) | libedax update (the fix of the exact search; book commands going on from a saved book) |
| [5.3.0+nikque.15](https://github.com/Nikque/edax_runner/releases/tag/v5.3.0-nikque.15) | [4.5.5 nikque.27](https://github.com/Nikque/edax-reversi-AVX/releases/tag/v4.5.5-nikque.27) | fixes (a book that can't be opened at startup, learning list) and libedax update (`edax_book_file_status`) |
| [5.3.0+nikque.14](https://github.com/Nikque/edax_runner/releases/tag/v5.3.0-nikque.14) | [4.5.5 nikque.26](https://github.com/Nikque/edax-reversi-AVX/releases/tag/v4.5.5-nikque.26) | libedax update (the new function `edax_book_deviate_export`) |
| [5.3.0+nikque.13](https://github.com/Nikque/edax_runner/releases/tag/v5.3.0-nikque.13) | [4.5.5 nikque.25](https://github.com/Nikque/edax-reversi-AVX/releases/tag/v4.5.5-nikque.25) | libedax update |
| [5.3.0+nikque.12](https://github.com/Nikque/edax_runner/releases/tag/v5.3.0-nikque.12) | [4.5.5 nikque.23](https://github.com/Nikque/edax-reversi-AVX/releases/tag/v4.5.5-nikque.23) | libedax update only (what edax_runner uses is unchanged) |
| [5.3.0+nikque.11](https://github.com/Nikque/edax_runner/releases/tag/v5.3.0-nikque.11) | [4.5.5 nikque.22](https://github.com/Nikque/edax-reversi-AVX/releases/tag/v4.5.5-nikque.22) | libedax update only (what edax_runner uses is unchanged) |
| [5.3.0+nikque.10](https://github.com/Nikque/edax_runner/releases/tag/v5.3.0-nikque.10) | [4.5.5 nikque.18](https://github.com/Nikque/edax-reversi-AVX/releases/tag/v4.5.5-nikque.18) | fix: a book file that could not be read was replaced; a second edax_runner in the same folder stops |
| [5.3.0+nikque.9](https://github.com/Nikque/edax_runner/releases/tag/v5.3.0-nikque.9) | [4.5.5 nikque.15](https://github.com/Nikque/edax-reversi-AVX/releases/tag/v4.5.5-nikque.15) | fix: an edit of the learning list could be lost; memory while learning (Edax fixes) |
| [5.3.0+nikque.8](https://github.com/Nikque/edax_runner/releases/tag/v5.3.0-nikque.8) | [4.5.5 nikque.14](https://github.com/Nikque/edax-reversi-AVX/releases/tag/v4.5.5-nikque.14) | libedax update only (what edax_runner uses is unchanged) |
| [5.3.0+nikque.7](https://github.com/Nikque/edax_runner/releases/tag/v5.3.0-nikque.7) | [4.5.5 nikque.13](https://github.com/Nikque/edax-reversi-AVX/releases/tag/v4.5.5-nikque.13) | a line of more than 80 plies is learned (fixes found by an audit of Edax) |
| [5.3.0+nikque.6](https://github.com/Nikque/edax_runner/releases/tag/v5.3.0-nikque.6) | [4.5.5 nikque.12](https://github.com/Nikque/edax-reversi-AVX/releases/tag/v4.5.5-nikque.12) | libedax update only (what edax_runner uses is unchanged) |
| [5.3.0+nikque.5](https://github.com/Nikque/edax_runner/releases/tag/v5.3.0-nikque.5) | [4.5.5 nikque.11](https://github.com/Nikque/edax-reversi-AVX/releases/tag/v4.5.5-nikque.11) | libedax update only (what edax_runner uses is unchanged) |
| [5.3.0+nikque.4](https://github.com/Nikque/edax_runner/releases/tag/v5.3.0-nikque.4) | [4.5.5 nikque.10](https://github.com/Nikque/edax-reversi-AVX/releases/tag/v4.5.5-nikque.10) | faster `fix` on a large book, faster expansion of `[relativeError absoluteError]` (rounds with many positions; the book differs a little) |
| [5.3.0+nikque.3](https://github.com/Nikque/edax_runner/releases/tag/v5.3.0-nikque.3) | [4.5.5 nikque.9](https://github.com/Nikque/edax-reversi-AVX/releases/tag/v4.5.5-nikque.9) | bug fixes found by a final audit (a book that wasn't saved is noticed, the search with several threads, long lines, a book file that can't be read) |
| [5.3.0+nikque.2](https://github.com/Nikque/edax_runner/releases/tag/v5.3.0-nikque.2) | [4.5.5 nikque.8](https://github.com/Nikque/edax-reversi-AVX/releases/tag/v4.5.5-nikque.8) | faster when few positions are searched or at a high level (a single game at level 24: 26 seconds before, 6 to 11 seconds now) |
| [5.3.0+nikque.1](https://github.com/Nikque/edax_runner/releases/tag/v5.3.0-nikque.1) | [4.5.5 nikque.7](https://github.com/Nikque/edax-reversi-AVX/releases/tag/v4.5.5-nikque.7) | the first version of this fork |

### Where the changes are (for developers)

| file | change |
| :-- | :-- |
| `bin/edax_runner.dart` | choice of the library, `config.ini`, learning several games at the same time, the fixes above |
| `lib/learning_list.dart` (new) | reading and rewriting `learning_list.txt` as bytes |
| `test/learning_list_test.dart` (new) | tests of the above |
| `resources/dll/` | libedax of Edax 4.5.5 (nikque): 3 for Windows, 3 for Linux, 1 for Mac |
| `resources/config.ini` (new), `resources/edax.ini` (removed) | settings |
| `scripts/build_edax_runner.sh`, `.github/workflows/` | the libraries of each OS are bundled; the release is created by hand (`Create Release`) |

## References

- [edax-reversi](https://github.com/abulmo/edax-reversi)
  - [code/releases archive](https://code.google.com/archive/p/edax-reversi/downloads)
  - [website archive](https://archive.is/KshiN)
  - [document](https://sensuikan1973.github.io/edax-reversi/)
- [libedax4dart](https://pub.dev/packages/libedax4dart)
- [Edax_AutoLearning_Tool](https://github.com/sensuikan1973/Edax_AutoLearning_Tool): original tool. See **[issues/1](https://github.com/sensuikan1973/Edax_AutoLearning_Tool/issues/1)**.
- [Choirokoitia | Edax](https://choi.lavox.net/edax/start): great edax documents (Japanese)
