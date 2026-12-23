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

/// One `path:line: code` entry per physical alignment or inset in [source],
/// naming the line the offending call starts on.
///
/// Matches the whole source, not line by line, so a call that breaks its
/// arguments over several lines is still seen.
List<String> _physicalLayout(String path, String source) {
  final lines = source.split('\n');
  final starts = {
    for (final pattern in _physical)
      for (final match in pattern.allMatches(source))
        '\n'.allMatches(source.substring(0, match.start)).length,
  }.toList()..sort();
  return [
    for (final line in starts) '$path:${line + 1}: ${lines[line].trim()}',
  ];
}

/// Demo code lays out by start and end, so stories mirror in RTL.
void main() {
  test('demo layout uses directional alignment and insets', () {
    final offenders = [
      for (final file in Directory('lib').listSync(recursive: true))
        if (file is File && _isHandWritten(file.uri))
          ..._physicalLayout(file.path, file.readAsStringSync()),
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

  test('a physical inset is reported wherever its call breaks lines', () {
    expect(
      _physicalLayout('a.dart', '''
final a = EdgeInsets.only(right: 8, top: 10);
final b = EdgeInsets.only(
  top: 10,
  right: 8,
);
final c = EdgeInsetsDirectional.only(
  top: 10,
  end: 8,
);
'''),
      [
        'a.dart:1: final a = EdgeInsets.only(right: 8, top: 10);',
        'a.dart:2: final b = EdgeInsets.only(',
      ],
    );
  });
}
