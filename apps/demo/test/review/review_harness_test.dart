/// Runs the review matrix's own machinery over small stories, so a gap in
/// the harness fails here rather than passing a real route.
library;

import 'dart:io';

import 'package:demo/main.directories.g.dart';
import 'package:flutter_test/flutter_test.dart';

import 'review_matrix_test.dart';

void main() {
  group('a run filtered to one story', () {
    final scope = reviewScope([
      ...directories,
      plantedStories,
    ], only: 'remixdialog/dialog-component');

    test('names every route it skips', () {
      expect(scope.routes, contains('components/remixdialog/dialog-component'));
      expect(
        scope.skipped,
        contains('components/fortalactionbutton/action-button-component'),
      );
      expect(
        scope.skipped,
        isNot(contains('components/remixdialog/dialog-component')),
      );
    });

    test('still reviews the planted stories', () {
      expect(scope.routes, contains('planted/render'));
      expect(scope.skipped, isNot(contains(startsWith('planted/'))));
    });
  });

  group('review.sh', () {
    late Directory root;
    late Map<String, String> environment;
    setUp(() {
      root = Directory.systemTemp.createTempSync('review_sh');
      // Stand-ins that record how the script called each tool.
      for (final tool in ['flutter', 'dart']) {
        File('${root.path}/bin/$tool')
          ..createSync(recursive: true)
          ..writeAsStringSync(
            '#!/bin/sh\necho "\$@" >> "${root.path}/$tool.args"\n',
          );
        Process.runSync('chmod', ['+x', '${root.path}/bin/$tool']);
      }
      environment = {
        'PATH': '${root.path}/bin:${Platform.environment['PATH']}',
      };
    });
    tearDown(() => root.deleteSync(recursive: true));
    String calls(String tool) {
      final file = File('${root.path}/$tool.args');
      return file.existsSync() ? file.readAsStringSync() : '';
    }

    test('passes FORTAL_REVIEW_ONLY to the matrix as a Dart define', () {
      final result = Process.runSync(
        'bash',
        ['tool/review.sh', '${root.path}/out'],
        environment: {...environment, 'FORTAL_REVIEW_ONLY': 'remixdialog/'},
      );

      expect(result.exitCode, 0, reason: '${result.stderr}');
      expect(
        calls('flutter'),
        contains('--dart-define=FORTAL_REVIEW_ONLY=remixdialog/'),
      );
    });

    test('refuses the baseline as its output before clearing anything', () {
      final earlier = File('${root.path}/out/observations-1.jsonl')
        ..createSync(recursive: true);
      Link('${root.path}/alias').createSync('${root.path}/out');

      final result = Process.runSync('bash', [
        'tool/review.sh',
        '${root.path}/alias',
        '--against',
        '${root.path}/out',
      ], environment: environment);

      expect(result.exitCode, 64);
      expect(result.stderr, contains('is the baseline'));
      expect(earlier.existsSync(), isTrue);
      expect(calls('flutter'), isEmpty);
    });
  }, skip: Platform.isWindows ? 'review.sh is a bash script' : null);
}
