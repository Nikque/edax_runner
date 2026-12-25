import 'dart:convert';
import 'dart:typed_data';

import 'package:edax_runner/learning_list.dart';
import 'package:test/test.dart';

Uint8List _bytes(final String text) => Uint8List.fromList(utf8.encode(text));

String _text(final Uint8List bytes) => utf8.decode(bytes);

/// Learning list and learned log in memory, with the clock of a file system that keeps the time of a
/// change in seconds: [edit] at a step (see [onStep]) is an edit saved by the user at that time.
class _Files implements LearningListFiles {
  _Files(final String list) : list = _bytes(list);

  Uint8List list;
  Uint8List? saving;
  final log = BytesBuilder();

  /// The time of the last change of learning list, in seconds. (with the size, what edax_runner
  /// up to 5.3.0+nikque.14 compared to tell whether the list was saved since it was read)
  var time = 0;
  final steps = <String>[];

  /// Called at each step (read, save, log, replace), with its name.
  void Function(String step)? onStep;

  /// The user saves learning list with [content] (in the same second as the last change if [sameTime]).
  void edit(final String content, {final bool sameTime = false}) {
    list = _bytes(content);
    if (!sameTime) time++;
  }

  int count(final String step) => steps.where((final s) => s == step).length;

  void _step(final String name) {
    steps.add(name);
    onStep?.call(name);
  }

  @override
  Uint8List read() {
    _step('read');
    return list;
  }

  @override
  void save(final Uint8List rest) {
    _step('save');
    saving = rest;
  }

  @override
  void appendLog(final Uint8List log) {
    _step('log');
    this.log.add(log);
  }

  @override
  void wait() => _step('wait');

  @override
  void replace() {
    _step('replace');
    list = saving!;
    saving = null;
    time++;
  }
}

void main() {
  group('findEntry', () {
    test('passes over comment lines and blank lines', () {
      final bytes = _bytes('// comment\n\n  \nf5f6 // comment\n f5d6 \nfix\n');
      final entry = findEntry(bytes)!;
      expect(entry.text, 'f5d6');
      expect(_text(bytes.sublist(entry.start, entry.end)), ' f5d6 \n');
    });

    test('returns null if there is nothing to learn', () {
      expect(findEntry(_bytes('')), isNull);
      expect(findEntry(_bytes('// comment\n\n')), isNull);
    });

    test('ignores BOM', () {
      final bytes = Uint8List.fromList([
        0xEF,
        0xBB,
        0xBF,
        ...utf8.encode('f5'),
      ]);
      final entry = findEntry(bytes)!;
      expect(entry.text, 'f5');
      expect(entry.start, 3);
      expect(entry.end, 5);
    });

    test('handles CRLF and the last line without line terminator', () {
      final bytes = _bytes('// comment\r\nf5d6\r\nfix');
      expect(findEntry(bytes)!.text, 'f5d6');
      expect(findEntry(bytes, text: 'fix')!.end, bytes.length);
    });

    test('handles the lines terminated by CR only', () {
      final bytes = _bytes('// comment\rf5d6\r\rfix');
      final entry = findEntry(bytes)!;
      expect(entry.text, 'f5d6');
      expect(_text(bytes.sublist(entry.start, entry.end)), 'f5d6\r');
      expect(findEntry(bytes, text: 'fix')!.end, bytes.length);
    });

    test('accepts the comments which are not UTF-8', () {
      // "// 学習" in Shift_JIS
      final bytes = Uint8List.fromList([
        ...[0x2F, 0x2F, 0x20, 0x8A, 0x77, 0x8F, 0x4B, 0x0A],
        ...utf8.encode('f5d6\n'),
      ]);
      expect(findEntry(bytes)!.text, 'f5d6');
    });
  });

  group('takeEntry', () {
    test('takes the first text with the lines above it', () {
      final taken = takeEntry(_bytes('// a\n\nf5d6\n// b\nf5f6\n'), 'f5d6');
      expect(_text(taken.log), '// a\n\nf5d6\n');
      expect(_text(taken.rest), '// b\nf5f6\n');
    });

    test('keeps the bytes as they are', () {
      final sjisComment = [
        0x2F,
        0x2F,
        0x20,
        0x8A,
        0x77,
        0x8F,
        0x4B,
        0x0D,
        0x0A,
      ];
      final bytes = Uint8List.fromList([
        ...sjisComment,
        ...utf8.encode('f5d6\r\n'),
        ...sjisComment,
        ...utf8.encode('fix\r\n'),
      ]);
      final taken = takeEntry(bytes, 'f5d6');
      expect(taken.log, [...sjisComment, ...utf8.encode('f5d6\r\n')]);
      expect(taken.rest, [...sjisComment, ...utf8.encode('fix\r\n')]);
    });

    test('keeps BOM in learning list', () {
      final bom = [0xEF, 0xBB, 0xBF];
      final bytes = Uint8List.fromList([...bom, ...utf8.encode('f5d6\nfix\n')]);
      final taken = takeEntry(bytes, 'f5d6');
      expect(_text(taken.log), 'f5d6\n');
      expect(taken.rest, [...bom, ...utf8.encode('fix\n')]);
    });

    test('keeps the line terminators CR', () {
      final taken = takeEntry(_bytes('// a\rf5d6\rfix\r'), 'f5d6');
      expect(_text(taken.log), '// a\rf5d6\r');
      expect(_text(taken.rest), 'fix\r');
      final skipped = takeEntry(
        _bytes('f5f5\rexit\r'),
        'f5f5',
        skipReason: 'illegal move',
      );
      expect(
        _text(skipped.log),
        '// [edax_runner] skipped (illegal move): f5f5\r',
      );
      expect(_text(skipped.rest), 'exit\r');
    });

    test('terminates the log with a line terminator', () {
      final taken = takeEntry(_bytes('// a\nf5d6'), 'f5d6');
      expect(_text(taken.log), '// a\nf5d6\n');
      expect(taken.rest, isEmpty);
    });

    test('takes only the first one of the same texts', () {
      final taken = takeEntry(_bytes('f5d6\nf5d6\n'), 'f5d6');
      expect(_text(taken.log), 'f5d6\n');
      expect(_text(taken.rest), 'f5d6\n');
    });

    test(
      'takes only the text if lines are inserted above it while learning',
      () {
        final taken = takeEntry(
          _bytes('// new\nf5f6\n// a\nf5d6\nfix\n'),
          'f5d6',
        );
        expect(_text(taken.log), 'f5d6\n');
        expect(_text(taken.rest), '// new\nf5f6\n// a\nfix\n');
      },
    );

    test('leaves learning list if the text is removed while learning', () {
      final bytes = _bytes('// a\nf5f6\n');
      final taken = takeEntry(bytes, 'f5d6');
      expect(_text(taken.log), 'f5d6\n');
      expect(taken.rest, bytes);
    });

    test('logs the skipped text which is removed while learning', () {
      final bytes = _bytes('// a\r\nf5f6\r\n');
      final taken = takeEntry(bytes, 'f5d6', skipReason: 'illegal move');
      expect(
        _text(taken.log),
        '// [edax_runner] skipped (illegal move): f5d6\n',
      );
      expect(taken.rest, bytes);
    });

    test('logs the skipped text as a comment', () {
      final taken = takeEntry(
        _bytes('// a\r\nf5f5\r\nfix\r\n'),
        'f5f5',
        skipReason: 'illegal move',
      );
      expect(
        _text(taken.log),
        '// a\r\n// [edax_runner] skipped (illegal move): f5f5\r\n',
      );
      expect(_text(taken.rest), 'fix\r\n');
      expect(findEntry(taken.log), isNull);
    });
  });

  group('findEntries', () {
    bool isGame(final String text) => RegExp(r'^[a-h1-8]+$').hasMatch(text);

    test('finds the first texts while they are accepted', () {
      final bytes = _bytes('// a\nf5d6\n\nf5f6\n// b\nf5f4\nfix\nf5d6c3\n');
      final entries = findEntries(bytes, max: 8, accept: isGame);
      expect(entries.map((final entry) => entry.text), [
        'f5d6',
        'f5f6',
        'f5f4',
      ]);
      expect(_text(bytes.sublist(entries[1].start, entries[1].end)), 'f5f6\n');
    });

    test('finds the texts of the lines terminated by CR only', () {
      final entries = findEntries(
        _bytes('f5d6\rf5f6\r\rfix\r'),
        max: 8,
        accept: isGame,
      );
      expect(entries.map((final entry) => entry.text), ['f5d6', 'f5f6']);
    });

    test('finds up to max texts', () {
      final entries = findEntries(
        _bytes('f5d6\nf5f6\nf5f4\n'),
        max: 2,
        accept: isGame,
      );
      expect(entries.map((final entry) => entry.text), ['f5d6', 'f5f6']);
    });

    test('finds nothing if the first text is not accepted', () {
      expect(
        findEntries(_bytes('fix\nf5d6\n'), max: 8, accept: isGame),
        isEmpty,
      );
      expect(findEntries(_bytes('// a\n'), max: 8, accept: isGame), isEmpty);
    });
  });

  group('takeEntries', () {
    test('takes the texts with the lines above them', () {
      final taken = takeEntries(
        _bytes('// a\nf5d6\n\n// b\nf5f5\nf5f6\nfix\n'),
        ['f5d6', 'f5f5', 'f5f6'],
        [null, 'illegal move', null],
      );
      expect(
        _text(taken.log),
        '// a\nf5d6\n\n// b\n// [edax_runner] skipped (illegal move): f5f5\nf5f6\n',
      );
      expect(_text(taken.rest), 'fix\n');
    });

    test('is the same as takeEntry for a text', () {
      final bytes = _bytes('// a\r\nf5d6\r\nfix\r\n');
      final taken = takeEntries(bytes, ['f5d6'], [null]);
      expect(taken.log, takeEntry(bytes, 'f5d6').log);
      expect(taken.rest, takeEntry(bytes, 'f5d6').rest);
    });

    test('takes the same texts one by one', () {
      final taken = takeEntries(
        _bytes('f5d6\nf5d6\nf5d6\n'),
        ['f5d6', 'f5d6'],
        [null, null],
      );
      expect(_text(taken.log), 'f5d6\nf5d6\n');
      expect(_text(taken.rest), 'f5d6\n');
    });
  });

  group('takeEntries, learning list edited while learning', () {
    const texts = ['f5d6', '2,f5f6', 'f5d6'];
    const learned = <String?>[null, null, null];

    test('takes the same texts as many times as they have been learned', () {
      final taken = takeEntries(
        _bytes('f5d6\n2,f5f6\nf5d6\nf5d6\n2,f5f6\n'),
        texts,
        learned,
      );
      expect(_text(taken.log), 'f5d6\n2,f5f6\nf5d6\n');
      expect(_text(taken.rest), 'f5d6\n2,f5f6\n');
    });

    test('takes only the texts if a line is inserted above them', () {
      final taken = takeEntries(
        _bytes('exit\n// a\nf5d6\n// b\n2,f5f6\nf5d6\nfix\n'),
        texts,
        learned,
      );
      expect(_text(taken.log), 'f5d6\n2,f5f6\nf5d6\n');
      expect(_text(taken.rest), 'exit\n// a\n// b\nfix\n');
    });

    test('takes the texts around the lines inserted between them', () {
      final taken = takeEntries(
        _bytes(
          '// a\nf5d6\nfix\n[1 2] f5f4\n\n// b\n2,f5f6\nexit\nf5d6\nf5f4\n',
        ),
        texts,
        learned,
      );
      expect(_text(taken.log), '// a\nf5d6\n2,f5f6\nf5d6\n');
      expect(_text(taken.rest), 'fix\n[1 2] f5f4\n\n// b\nexit\nf5f4\n');
    });

    test('takes the texts which are moved', () {
      final taken = takeEntries(
        _bytes('2,f5f6\r\nf5f4\r\nf5d6\r\n// a\r\nf5d6'),
        texts,
        [null, 'illegal move', null],
      );
      expect(
        _text(taken.log),
        'f5d6\r\n// [edax_runner] skipped (illegal move): 2,f5f6\r\nf5d6\n',
      );
      expect(_text(taken.rest), 'f5f4\r\n// a\r\n');
    });

    test('logs the texts which are removed', () {
      final bytes = _bytes('// a\nf5f4\n');
      final taken = takeEntries(bytes, texts, [null, 'illegal move', null]);
      expect(
        _text(taken.log),
        'f5d6\n// [edax_runner] skipped (illegal move): 2,f5f6\nf5d6\n',
      );
      expect(taken.rest, bytes);
    });

    test('does not take a text in a comment or a part of another text', () {
      final taken = takeEntries(
        _bytes('// f5d6\nf5d6c3\n 2,f5f6 // x\n\tf5d6 \n'),
        texts,
        learned,
      );
      expect(_text(taken.log), '\tf5d6 \n2,f5f6\nf5d6\n');
      expect(_text(taken.rest), '// f5d6\nf5d6c3\n 2,f5f6 // x\n');
    });
  });

  test('keeps the bytes 0x85 and 0xA0 at the ends of a text', () {
    // "あ" in Shift_JIS, and a line which ends with it
    final bytes = Uint8List.fromList([
      0x82,
      0xA0,
      0x0A,
      0x66,
      0x35,
      0x82,
      0xA0,
    ]);
    final entry = findEntry(bytes)!;
    expect(entry.text.codeUnits, [0x82, 0xA0]);
    final taken = takeEntry(bytes, entry.text, skipReason: 'unknown format');
    expect(taken.log.sublist(taken.log.length - 3), [0x82, 0xA0, 0x0A]);
    expect(taken.rest, [0x66, 0x35, 0x82, 0xA0]);
  });

  group('removeTexts', () {
    test('logs the texts once, then replaces learning list', () {
      final files = _Files('// a\nf5d6\nfix\n');
      final rest = removeTexts(files, ['f5d6'], [null]);
      expect(_text(rest), 'fix\n');
      expect(_text(files.list), 'fix\n');
      expect(_text(files.log.takeBytes()), '// a\nf5d6\n');
      expect(files.count('log'), 1);
      expect(files.count('replace'), 1);
      expect(files.saving, isNull);
    });

    test('reads learning list again if it was saved meanwhile', () {
      final files = _Files('// a\nf5d6\nfix\n');
      var edited = false;
      files.onStep = (final step) {
        if (step == 'save' && !edited) {
          edited = true;
          files.edit('// a\nf5d6\nfix\nf5f6\n');
        }
      };
      removeTexts(files, ['f5d6'], [null]);
      expect(_text(files.list), 'fix\nf5f6\n');
      expect(_text(files.log.takeBytes()), '// a\nf5d6\n');
      expect(files.count('log'), 1);
    });

    test('notices an edit of the same size saved in the same second', () {
      final files = _Files('// a\nf5d6\nfix\n');
      var edited = false;
      files.onStep = (final step) {
        if (step == 'save' && !edited) {
          edited = true;
          files.edit('// a\nf5d6\nbye\n', sameTime: true);
        }
      };
      removeTexts(files, ['f5d6'], [null]);
      expect(_text(files.list), 'bye\n');
      expect(files.count('log'), 1);
    });

    test('keeps an edit saved while learned log is appended', () {
      final files = _Files('// a\nf5d6\nfix\n');
      var edited = false;
      files.onStep = (final step) {
        if (step == 'log' && !edited) {
          edited = true;
          files.edit('// a\nf5d6\nfix\nf5f6\n');
        }
      };
      removeTexts(files, ['f5d6'], [null]);
      expect(_text(files.list), 'fix\nf5f6\n');
      expect(_text(files.log.takeBytes()), '// a\nf5d6\n');
      expect(files.count('log'), 1);
    });

    test('keeps the edits saved again and again (more than 5 times)', () {
      final files = _Files('f5d6\nfix\n');
      var n = 0;
      files.onStep = (final step) {
        if (step == 'save' && n < 7) {
          n++;
          files.edit('${_text(files.list)}e$n\n');
        }
      };
      removeTexts(files, ['f5d6'], [null]);
      expect(_text(files.list), 'fix\ne1\ne2\ne3\ne4\ne5\ne6\ne7\n');
      expect(_text(files.log.takeBytes()), 'f5d6\n');
      expect(files.count('wait'), greaterThan(0));
    });

    test(
      'leaves the lines above the texts, logged once, when it reads learning list again',
      () {
        final files = _Files('// a\nf5d6\nfix\n');
        var edited = false;
        files.onStep = (final step) {
          if (step == 'save' && !edited) {
            edited = true;
            files.edit('exit\n// a\nf5d6\nfix\n');
          }
        };
        removeTexts(files, ['f5d6'], [null]);
        expect(_text(files.list), 'exit\n// a\nfix\n');
        expect(_text(files.log.takeBytes()), '// a\nf5d6\n');
      },
    );

    test('leaves learning list as it is if it keeps changing', () {
      final files = _Files('f5d6\nfix\n');
      var n = 0;
      files.onStep = (final step) {
        if (step == 'save') files.edit('f5d6\nfix\ne${++n}\n');
      };
      expect(
        () => removeTexts(files, ['f5d6'], [null]),
        throwsA(isA<StateError>()),
      );
      expect(_text(files.list), 'f5d6\nfix\ne$n\n');
      expect(files.count('replace'), 0);
      expect(_text(files.log.takeBytes()), 'f5d6\n');
    });
  });

  test('isUtf16', () {
    expect(isUtf16(Uint8List.fromList([0xFF, 0xFE, 0x66, 0x00])), isTrue);
    expect(isUtf16(Uint8List.fromList([0xFE, 0xFF, 0x00, 0x66])), isTrue);
    expect(isUtf16(_bytes('f5d6')), isFalse);
    expect(isUtf16(_bytes('')), isFalse);
  });

  group('the shortcuts for a long list', () {
    test(
      'takeEntries takes the same bytes as takeEntry one after the other',
      () {
        const lists = [
          '// a\nf5\n\nf5d6\nfix\n[1 2] f5\nbad',
          '\u00EF\u00BB\u00BFf5\r\nf5d6\r\nf5\r\n// b\r\nfix\r\n',
          'f5\n\u00EF\u00BB\u00BFf5d6\nfix\n',
          'f5\rfix\rf5d6\r',
          'f5\n\u00EF\u00BB\u00BF// b\nfix\n',
        ];
        const texts = [
          ['f5', 'f5d6', 'fix'],
          ['f5', 'f5d6', 'f5', 'fix'],
          ['f5d6', 'f5', 'x'],
          ['f5', 'fix'],
          <String>[],
        ];
        for (final list in lists) {
          final bytes = Uint8List.fromList(latin1.encode(list));
          for (final names in texts) {
            final reasons = [
              for (var i = 0; i < names.length; i++) i.isOdd ? 'why' : null,
            ];
            final log = BytesBuilder();
            var rest = bytes;
            for (var i = 0; i < names.length; i++) {
              final one = takeEntry(rest, names[i], skipReason: reasons[i]);
              log.add(one.log);
              rest = one.rest;
            }
            final all = takeEntries(bytes, names, reasons);
            expect(all.log, log.takeBytes(), reason: '$list $names');
            expect(all.rest, rest, reason: '$list $names');
          }
        }
      },
    );

    test('removeTexts notices an edit of any one byte of the list', () {
      const list = 'f5\n// 0123456789abcdef\nf5d6\n';
      for (var i = 'f5\n'.length; i < list.length; i++) {
        final files = _Files(list);
        final edited = '${list.substring(0, i)}#${list.substring(i + 1)}';
        files.onStep = (final step) {
          if (step == 'save' && files.count('save') == 1) {
            files.edit(edited, sameTime: true);
          }
        };
        final rest = removeTexts(files, ['f5'], [null]);
        expect(_text(rest), edited.substring('f5\n'.length), reason: '$i');
      }
    });
  });
}
