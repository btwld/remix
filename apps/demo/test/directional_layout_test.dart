import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Demo code lays out by start and end, so stories mirror in RTL.
///
/// `lib/ui` is generated from the registry and checked there.
void main() {
  final physical = [
    RegExp(r'\.(center|top|bottom)(Left|Right)\b'),
    RegExp(r'\.only\([^)]*\b(left|right)\s*:'),
    RegExp(r'EdgeInsets\.fromLTRB\b'),
  ];

  test('demo layout uses directional alignment and insets', () {
    final offenders = [
      for (final file in Directory('lib').listSync(recursive: true))
        if (file is File &&
            file.path.endsWith('.dart') &&
            !file.path.startsWith('lib/ui/') &&
            !file.path.endsWith('.g.dart'))
          for (final (index, line) in file.readAsLinesSync().indexed)
            if (physical.any((pattern) => pattern.hasMatch(line)))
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
}
