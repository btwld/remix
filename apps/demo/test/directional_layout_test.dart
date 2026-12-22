import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

final _physical = [
  RegExp(r'\.(center|top|bottom)(Left|Right)\b'),
  RegExp(r'\.only\([^)]*\b(left|right)\s*:'),
  RegExp(r'EdgeInsets\.fromLTRB\b'),
];

/// `lib/ui` is generated from the registry and checked there.
///
/// Takes the URI because its path uses `/` on every platform, where
/// `File.path` uses `\` on Windows.
bool _isHandWritten(Uri file) =>
    file.path.endsWith('.dart') &&
    !file.path.startsWith('lib/ui/') &&
    !file.path.endsWith('.g.dart');

/// Demo code lays out by start and end, so stories mirror in RTL.
void main() {
  test('demo layout uses directional alignment and insets', () {
    final offenders = [
      for (final file in Directory('lib').listSync(recursive: true))
        if (file is File && _isHandWritten(file.uri))
          for (final (index, line) in file.readAsLinesSync().indexed)
            if (_physical.any((pattern) => pattern.hasMatch(line)))
              '${file.path}:${index + 1}: ${line.trim()}',
    ];
    expect(
      offenders,
      isEmpty,
      reason:
          'Use AlignmentDirectional and EdgeInsetsDirectional so the layout '
          'mirrors in RTL.',
    );
  });

  test('generated code is skipped under POSIX and Windows separators', () {
    for (final windows in [false, true]) {
      Uri at(String path) => Uri.file(
        windows ? path.replaceAll('/', r'\') : path,
        windows: windows,
      );
      expect(_isHandWritten(at('lib/ui/components/disclosure.dart')), isFalse);
      expect(_isHandWritten(at('lib/main.directories.g.dart')), isFalse);
      expect(_isHandWritten(at('lib/components/disclosure.dart')), isTrue);
    }
  });
}
