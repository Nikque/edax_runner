/// Functions to handle the content of learning list.
///
/// The content is handled as bytes, not as text. So,
/// * the comments in any encoding (UTF-8, Shift_JIS, ...) are kept as they are.
/// * the line terminators (LF, CRLF, CR) are kept as they are.
/// * a lot of strings aren't created even if learning list has a lot of lines.
library;

import 'dart:convert';
import 'dart:typed_data';

/// A line which contains this is a comment.
const String commentHead = '//';

const int _lf = 0x0A;
const int _cr = 0x0D;

/// A text to learn, which is found in the content of learning list.
class LearningEntry {
  const LearningEntry(this.text, this.start, this.end);

  /// The line without the white spaces of both ends.
  final String text;

  /// The offset of the line.
  final int start;

  /// The offset of the next line.
  final int end;
}

/// The result of [takeEntry] and [takeEntries].
class TakenEntry {
  const TakenEntry(this.log, this.rest);

  /// The bytes to append to learned log.
  final Uint8List log;

  /// The new content of learning list.
  final Uint8List rest;
}

/// Check if [bytes] is UTF-16, which isn't supported.
bool isUtf16(final Uint8List bytes) =>
    bytes.length >= 2 &&
    ((bytes[0] == 0xFF && bytes[1] == 0xFE) ||
        (bytes[0] == 0xFE && bytes[1] == 0xFF));

int _bomLength(final Uint8List bytes) =>
    bytes.length >= 3 &&
        bytes[0] == 0xEF &&
        bytes[1] == 0xBB &&
        bytes[2] == 0xBF
    ? 3
    : 0;

/// Find the first text to learn in [bytes], which is the content of learning list.
///
/// Comment lines and blank lines are passed over. <br>
/// If [text] is specified, find the first one which equals to [text].
LearningEntry? findEntry(final Uint8List bytes, {final String? text}) =>
    _findEntryFrom(bytes, _bomLength(bytes), text: text);

LearningEntry? _findEntryFrom(
  final Uint8List bytes,
  final int from, {
  final String? text,
}) {
  var start = from;
  while (start < bytes.length) {
    final end = _nextLine(bytes, start);
    final line = _trim(bytes, start, end);
    if (line.isNotEmpty &&
        !line.contains(commentHead) &&
        (text == null || line == text)) {
      return LearningEntry(line, start, end);
    }
    start = end;
  }
  return null;
}

/// The offset of the line after the one at [start]: after its LF, CR LF or CR, or the end of [bytes].
///
/// NOTE: a list saved with CR only (as old Mac editors do) was read as one line,
/// which was moved to learned log as a text of unknown format.
int _nextLine(final Uint8List bytes, final int start) {
  for (var i = start; i < bytes.length; i++) {
    final byte = bytes[i];
    if (byte == _lf) return i + 1;
    if (byte == _cr) {
      return i + 1 < bytes.length && bytes[i + 1] == _lf ? i + 2 : i + 1;
    }
  }
  return bytes.length;
}

/// The line terminator of the line of [bytes] from [start] to [end] (empty if it has none).
String _terminator(final Uint8List bytes, final int start, final int end) {
  if (end > start && bytes[end - 1] == _lf) {
    return end - start >= 2 && bytes[end - 2] == _cr ? '\r\n' : '\n';
  }
  return end > start && bytes[end - 1] == _cr ? '\r' : '';
}

/// The line of [bytes] from [start] to [end], without the white spaces of both ends.
///
/// NOTE: `String.trim` also removes 0x85 and 0xA0,
/// which can be the last byte of a character. (e.g. of Shift_JIS)
String _trim(final Uint8List bytes, final int start, final int end) {
  var from = start;
  var to = end;
  while (from < to && _isSpace(bytes[from])) {
    from++;
  }
  while (from < to && _isSpace(bytes[to - 1])) {
    to--;
  }
  return latin1.decode(Uint8List.sublistView(bytes, from, to));
}

bool _isSpace(final int byte) => byte == 0x20 || (byte >= 0x09 && byte <= 0x0D);

/// Find the first texts to learn in [bytes], as long as [accept] returns true, up to [max] texts.
///
/// Comment lines and blank lines are passed over.
List<LearningEntry> findEntries(
  final Uint8List bytes, {
  required final int max,
  required final bool Function(String text) accept,
}) {
  final entries = <LearningEntry>[];
  var start = _bomLength(bytes);
  while (entries.length < max) {
    final entry = _findEntryFrom(bytes, start);
    if (entry == null || !accept(entry.text)) break;
    entries.add(entry);
    start = entry.end;
  }
  return entries;
}

/// Take [text] out of [bytes], which is the content of learning list.
///
/// If [text] is still the first text to learn, the lines above it are also taken out
/// (unless [withLinesAbove] is false). <br>
/// If [skipReason] is specified, [text] is logged as a comment with the reason.
TakenEntry takeEntry(
  final Uint8List bytes,
  final String text, {
  final String? skipReason,
  final bool withLinesAbove = true,
}) {
  final first = withLinesAbove ? findEntry(bytes) : null;
  final isFirst = first != null && first.text == text;
  // NOTE: learning list can be edited while learning.
  final entry = isFirst ? first : findEntry(bytes, text: text);
  if (entry == null) {
    return TakenEntry(latin1.encode('${_logText(text, skipReason)}\n'), bytes);
  }

  final start = isFirst ? _bomLength(bytes) : entry.start;
  final log = BytesBuilder(copy: false);
  _logEntry(log, bytes, start, entry, skipReason);
  return TakenEntry(log.takeBytes(), _cut(bytes, start, entry.end));
}

/// Add to [log] what is logged when [entry] is taken out of [bytes] with the lines from [start].
void _logEntry(
  final BytesBuilder log,
  final Uint8List bytes,
  final int start,
  final LearningEntry entry,
  final String? skipReason,
) {
  log.add(Uint8List.sublistView(bytes, start, entry.start));
  final terminator = _terminator(bytes, entry.start, entry.end);
  if (skipReason == null) {
    log.add(Uint8List.sublistView(bytes, entry.start, entry.end));
    if (terminator.isEmpty) log.addByte(_lf);
  } else {
    log.add(
      latin1.encode(
        '${_logText(entry.text, skipReason)}${terminator.isEmpty ? '\n' : terminator}',
      ),
    );
  }
}

/// [bytes] without the bytes from [start] to [end].
Uint8List _cut(final Uint8List bytes, final int start, final int end) =>
    (BytesBuilder(copy: false)
          ..add(Uint8List.sublistView(bytes, 0, start))
          ..add(Uint8List.sublistView(bytes, end)))
        .takeBytes();

/// Take [texts] out of [bytes] one after the other, as [takeEntry] does.
///
/// [skipReasons] has the reason for each text which hasn't been learned (null if learned).
TakenEntry takeEntries(
  final Uint8List bytes,
  final List<String> texts,
  final List<String?> skipReasons, {
  final bool withLinesAbove = true,
}) {
  final log = BytesBuilder(copy: false);
  final bom = _bomLength(bytes);
  // NOTE: the texts are usually the first ones of the list, in order: then only the offset of what is
  // left is moved, and the list is copied once. (it was copied once for each text)
  var from = bom;
  var taken = 0;
  while (withLinesAbove && taken < texts.length) {
    // NOTE: bytes like a BOM at the head of what is left are read as a BOM by [takeEntry].
    if (bom == 0 && _bomLength(Uint8List.sublistView(bytes, from)) != 0) break;
    final first = _findEntryFrom(bytes, from);
    if (first == null || first.text != texts[taken]) break;
    _logEntry(log, bytes, from, first, skipReasons[taken]);
    from = first.end;
    taken++;
  }
  var rest = from == bom ? bytes : _cut(bytes, bom, from);
  for (var i = taken; i < texts.length; i++) {
    final taken = takeEntry(
      rest,
      texts[i],
      skipReason: skipReasons[i],
      withLinesAbove: withLinesAbove,
    );
    log.add(taken.log);
    rest = taken.rest;
  }
  return TakenEntry(log.takeBytes(), rest);
}

String _logText(final String text, final String? skipReason) =>
    skipReason == null
    ? text
    : '$commentHead [edax_runner] skipped ($skipReason): $text';

bool _sameBytes(final Uint8List a, final Uint8List b) {
  if (a.length != b.length) return false;
  var from = 0;
  // NOTE: 8 bytes at a time: the whole list is compared each time a text is taken out of it.
  if (a.offsetInBytes % 8 == 0 && b.offsetInBytes % 8 == 0) {
    final words = a.length ~/ 8;
    final a8 = a.buffer.asUint64List(a.offsetInBytes, words);
    final b8 = b.buffer.asUint64List(b.offsetInBytes, words);
    for (var i = 0; i < words; i++) {
      if (a8[i] != b8[i]) return false;
    }
    from = words * 8;
  }
  for (var i = from; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

/// The files which [removeTexts] reads and writes.
abstract interface class LearningListFiles {
  /// Read learning list.
  Uint8List read();

  /// Save [rest], the new content of learning list, to another file first.
  void save(final Uint8List rest);

  /// Append [log] to learned log.
  void appendLog(final Uint8List log);

  /// Replace learning list with the file written by [save].
  void replace();

  /// Wait a little before learning list is read again (the user may still be editing it).
  void wait();
}

/// [removeTexts] reads learning list again at once up to this number of times, then waits before each time.
const int _attemptsWithoutWait = 5;

/// [removeTexts] gives up after this number of attempts (about a minute with a wait of a second).
const int _maxAttempts = 60;

/// Move [texts] from learning list to learned log, as [takeEntries] does,
/// and return the new content of learning list.
///
/// [skipReasons] has the reason for each text which hasn't been learned (null if learned).
/// Throw [StateError] if learning list keeps changing: it is left as the user saved it
/// (the texts are logged, and are learned again at the next run).
Uint8List removeTexts(
  final LearningListFiles files,
  final List<String> texts,
  final List<String?> skipReasons,
) {
  var bytes = files.read();
  var taken = takeEntries(bytes, texts, skipReasons);
  final logged = taken.log;
  // NOTE: learned log first, so that nothing comes between the last check of learning list and its
  // replacement below. (an edit saved while the log was appended was lost) If edax_runner is killed
  // before the list is replaced, the texts are learned again at the next run, and logged twice.
  files.appendLog(logged);
  for (var attempt = 1; ; attempt++) {
    // NOTE: don't overwrite learning list directly,
    // so that it isn't broken even if edax_runner is killed while saving.
    files.save(taken.rest);
    // NOTE: learning list may have been saved by the user since it was read:
    // then it is read again, so that the edit isn't lost.
    // Its content is compared: an edit can leave the same size and time of the last change
    // (a file system which keeps the time in seconds, or in 2 seconds as FAT32).
    final now = files.read();
    if (_sameBytes(now, bytes)) {
      files.replace();
      return taken.rest;
    }
    if (attempt >= _maxAttempts) {
      throw StateError(
        'learning list kept changing while edax_runner rewrote it: it is left as it is.'
        ' (the learned texts are in learned log, and are learned again at the next run)',
      );
    }
    // NOTE: up to 5.3.0+nikque.14 the list was replaced after the 5th attempt, and the edit was lost.
    if (attempt >= _attemptsWithoutWait) files.wait();
    bytes = now;
    // NOTE: the texts are taken out of the new content. Learned log has them already: if the new content
    // would log other lines (the user edited the lines above the texts, or moved the texts), the lines
    // above the texts are left in the list, so that nothing is lost.
    final again = takeEntries(bytes, texts, skipReasons);
    taken = _sameBytes(again.log, logged)
        ? again
        : takeEntries(bytes, texts, skipReasons, withLinesAbove: false);
  }
}
