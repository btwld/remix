/// Runs the review matrix's own machinery over small stories, so a gap in
/// the harness fails here rather than passing a real route.
library;

import 'dart:convert';
import 'dart:io';

import 'package:demo/main.directories.g.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:widgetbook/widgetbook.dart';

import '../../tool/review_report.dart';
import '../support/review_fonts.dart';
import 'review_matrix_test.dart';

const _default = ReviewConfig(
  dark: false,
  textScale: 1,
  direction: TextDirection.ltr,
);

/// Outlives the widget tree, as the accordion catalog's controllers do.
final _expanded = ValueNotifier(false);
var _presses = 0;

TextDirection? _dialogDirection;
double? _dialogTextScale;

/// Stories that probe the harness itself rather than plant a defect.
final _probes = WidgetbookComponent(
  name: 'probe',
  useCases: [
    WidgetbookUseCase(
      name: 'ellipsis',
      builder: (_) => const Center(
        child: SizedBox(
          width: 200,
          child: Text(
            'First line\nSecond line',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ),
    ),
    WidgetbookUseCase(
      name: 'hidden mark',
      builder: (_) => const Center(
        child: ColoredBox(
          color: Color(0xFFFFFFFF),
          child: Text('\uE5CA', style: TextStyle(color: Color(0xFFFFFFFF))),
        ),
      ),
    ),
    WidgetbookUseCase(
      name: 'dialog',
      builder: (context) => Center(
        child: TextButton(
          onPressed: () => showDialog<void>(
            context: context,
            builder: (context) {
              _dialogDirection = Directionality.of(context);
              _dialogTextScale = MediaQuery.textScalerOf(context).scale(1);

              return const Center(child: Text('Dialog'));
            },
          ),
          child: const Text('Open'),
        ),
      ),
    ),
    WidgetbookUseCase(
      name: 'toggle',
      builder: (_) => Center(
        child: ValueListenableBuilder(
          valueListenable: _expanded,
          builder: (_, expanded, _) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextButton(
                onPressed: () => _expanded.value = !expanded,
                child: const Text('Section'),
              ),
              if (expanded)
                const SizedBox(
                  width: 300,
                  height: 100,
                  child: ColoredBox(
                    color: Color(0xFF3366FF),
                    child: Text('Panel body'),
                  ),
                ),
            ],
          ),
        ),
      ),
    ),
    WidgetbookUseCase(
      name: 'counter',
      builder: (_) => Center(
        child: StatefulBuilder(
          builder: (_, setState) => TextButton(
            onPressed: () => setState(() => _presses++),
            child: Text('Pressed $_presses'),
          ),
        ),
      ),
    ),
  ],
);

extension on List<Map<String, Object?>> {
  /// The one record of [check] in [state].
  Map<String, Object?> the(String check, {String state = 'rest'}) =>
      singleWhere((r) => r['check'] == check && r['state'] == state);
}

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

  group('reviewRoute', () {
    late Directory out;
    setUpAll(loadReviewFonts);
    setUp(() => out = Directory.systemTemp.createTempSync('review_harness'));
    tearDown(() => out.deleteSync(recursive: true));

    /// Reviews [route] and returns what the harness recorded for it.
    Future<List<Map<String, Object?>>> review(
      WidgetTester tester,
      String route, {
      ReviewConfig config = _default,
      List<WidgetbookNode>? stories,
    }) async {
      final log = File('${out.path}/observations-1.jsonl');
      final earlier = log.existsSync() ? log.readAsLinesSync().length : 0;
      await reviewRoute(
        tester,
        route,
        config,
        log: log,
        directories: stories ?? [plantedStories],
      );

      return [
        for (final line in log.readAsLinesSync().skip(earlier))
          jsonDecode(line) as Map<String, Object?>,
      ];
    }

    String artifact(String path) =>
        File('${out.path}/$path').readAsStringSync();

    testWidgets('every planted defect is caught by its check', (tester) async {
      for (final route in reviewScope([plantedStories], only: '').routes) {
        await review(tester, route);
      }

      final report = StringBuffer();
      final code = runReport([out.path], report, report);

      expect('$report', isNot(contains('NOT VERIFIED')));
      expect('$report', contains('VERIFIED'));
      expect(code, 0);
    });

    testWidgets('a dropped line with no ellipsis is cut text', (tester) async {
      final records = await review(tester, 'planted/text-lines');

      expect(
        records.the('text'),
        allOf(
          containsPair('status', 'fail'),
          containsPair('detail', [
            {'kind': 'cut', 'text': 'First line\nSecond line'},
          ]),
        ),
      );
    });

    testWidgets('a line shortened with an ellipsis is informational', (
      tester,
    ) async {
      final records = await review(
        tester,
        'probe/ellipsis',
        stories: [_probes],
      );

      expect(
        records.the('text'),
        allOf(
          containsPair('status', 'info'),
          containsPair('detail', [
            {'kind': 'ellipsis', 'text': 'First line\nSecond line'},
          ]),
        ),
      );
    });

    testWidgets('text in the color of its background fails contrast', (
      tester,
    ) async {
      final records = await review(tester, 'planted/contrast-same');

      expect(
        records.the('contrast'),
        allOf(
          containsPair('status', 'fail'),
          containsPair('detail', [
            allOf(containsPair('text', 'Blank'), containsPair('ratio', 1.0)),
          ]),
        ),
      );
    });

    testWidgets('an icon in the color of its background is a hidden mark', (
      tester,
    ) async {
      final records = await review(
        tester,
        'probe/hidden-mark',
        stories: [_probes],
      );

      expect(records.the('contrast'), containsPair('status', 'pass'));
    });

    testWidgets('a routed dialog is captured as the open state', (
      tester,
    ) async {
      final records = await review(tester, 'planted/contrast-dialog');

      expect(records.the('open'), containsPair('detail', 'Enter'));
      expect(
        records.the('contrast', state: 'open'),
        allOf(
          containsPair('status', 'fail'),
          containsPair('detail', [containsPair('text', 'Faint')]),
        ),
      );
      expect(
        File(
          '${out.path}/shots/planted_contrast_dialog/light-1x-ltr-open.png',
        ).existsSync(),
        isTrue,
      );
    });

    testWidgets('a routed dialog gets the configured text size and direction', (
      tester,
    ) async {
      await review(
        tester,
        'probe/dialog',
        config: const ReviewConfig(
          dark: true,
          textScale: 2,
          direction: TextDirection.rtl,
        ),
        stories: [_probes],
      );

      expect(_dialogDirection, TextDirection.rtl);
      expect(_dialogTextScale, 2);
    });

    testWidgets('state a story keeps outside its widgets does not reach the '
        'next configuration', (tester) async {
      addTearDown(() => _expanded.value = false);
      for (final direction in TextDirection.values.reversed) {
        final config = ReviewConfig(
          dark: false,
          textScale: 1,
          direction: direction,
        );
        final records = await review(
          tester,
          'probe/toggle',
          config: config,
          stories: [_probes],
        );

        final dump = 'semantics/probe_toggle/${config.id}';
        expect(records.where((r) => r['check'] == 'harness'), isEmpty);
        expect(artifact('$dump.txt'), isNot(contains('Panel body')));
        expect(records.the('open'), containsPair('detail', 'Enter'));
        expect(artifact('$dump-open.txt'), contains('Panel body'));
      }
    });

    testWidgets('state that cannot be put back fails the harness', (
      tester,
    ) async {
      addTearDown(() => _presses = 0);
      final records = await review(tester, 'probe/counter', stories: [_probes]);

      expect(
        records.the('harness'),
        allOf(
          containsPair('status', 'fail'),
          containsPair('detail', contains('outlives the story')),
        ),
      );
    });

    testWidgets('a screenshot that cannot be written fails the harness', (
      tester,
    ) async {
      Directory(
        '${out.path}/shots/planted_targetsize/light-1x-ltr.png',
      ).createSync(recursive: true);

      final records = await review(tester, 'planted/targetsize');

      expect(
        records.the('harness'),
        allOf(
          containsPair('status', 'fail'),
          containsPair('detail', contains('screenshot')),
        ),
      );
      expect(records.where((r) => r['check'] == 'screenshot'), isEmpty);
      expect(records.where((r) => r['check'] == 'interaction'), isEmpty);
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
