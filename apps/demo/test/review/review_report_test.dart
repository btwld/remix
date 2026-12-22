/// Runs `tool/review_report.dart` over small hand-written runs. The matrix
/// test proves each check records a defect; these prove the report grades,
/// tabulates and compares what was recorded.
library;

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../tool/review_report.dart';

const _button = 'components/remixbutton/button-component';
const _dialog = 'components/remixdialog/dialog-component';
const _alertDialog = 'components/remixdialog/alert-dialog';
const _actionButton = 'components/fortalactionbutton/action-button-component';
const _dropzone = 'components/fortalfiledropzone/file-dropzone-component';

void main() {
  late Directory root;
  setUp(() => root = Directory.systemTemp.createTempSync('review_report'));
  tearDown(() => root.deleteSync(recursive: true));
  ReviewRun run(String name) => ReviewRun(Directory('${root.path}/$name'));

  test('a throwing control is critical in findings.json and matrix.md', () {
    final now = run('now')
      ..observe(_button, 'light-1x-ltr', 'render', 'pass')
      ..observe(
        _button,
        'light-1x-ltr',
        'interaction',
        'fail',
        detail: ['Exception: pressed'],
      );

    expect(now.report().code, 0);

    expect(
      now.findings(),
      contains(
        allOf(
          containsPair('family', 'button'),
          containsPair('check', 'interaction'),
          containsPair('severity', 'critical'),
        ),
      ),
    );
    expect(now.matrixCell('button', 'interaction'), 'critical');
    expect(now.matrixCell('button', 'render'), 'ok');
  });

  test('a story whose state outlives it shows in the matrix', () {
    final now = run('now')
      ..observe(_button, 'light-1x-ltr', 'isolation', 'fail', detail: 'changed')
      ..observe(_button, 'light-1x-rtl', 'isolation', 'pass');

    now.report();

    expect(now.findings().single, containsPair('configs', ['light-1x-ltr']));
    expect(now.matrixCell('button', 'isolation'), 'medium');
  });

  for (final order in [
    ['light-1x-rtl', 'light-1x-ltr'],
    ['light-1x-ltr', 'light-1x-rtl'],
  ]) {
    test('one error in two stories grades critical, seen $order', () {
      final now = run('now');
      for (final (config, route) in [
        (order.first, _dialog),
        (order.last, _alertDialog),
      ]) {
        now.observe(
          route,
          config,
          'render',
          'fail',
          detail: ['A RenderFlex overflowed'],
        );
      }

      now.report();

      expect(
        now.findings().single,
        allOf(
          containsPair('check', 'render'),
          containsPair('severity', 'critical'),
          containsPair('configs', ['light-1x-ltr', 'light-1x-rtl']),
        ),
      );
    });
  }

  group('open state', () {
    Map<String, Object> faint(String text) => {
      'text': text,
      'ratio': 4.12,
      'required': 4.5,
      'ink': '#8d8d8d',
      'background': '#ffffff',
    };
    const summary = 'text contrast 4.12 below 4.5: #8d8d8d on #ffffff';

    test('keeps the text only the open state shows', () {
      final now = run('now')
        ..observe(
          _dropzone,
          'light-1x-ltr',
          'contrast',
          'fail',
          detail: [faint('Drop files here')],
        )
        ..shot(_dropzone, 'light-1x-ltr', state: 'open')
        ..observe(
          _dropzone,
          'light-1x-ltr',
          'contrast',
          'fail',
          state: 'open',
          detail: [
            faint('Drop files here'),
            faint('248 KB'),
            faint('Uploading 34%'),
          ],
        );

      now.report();

      expect(
        now.findings(),
        unorderedEquals([
          allOf(
            containsPair('summary', summary),
            containsPair('examples', ['"Drop files here"']),
          ),
          allOf(
            containsPair('summary', 'when open, $summary'),
            containsPair('examples', ['"248 KB"', '"Uploading 34%"']),
            containsPair('evidence', [
              'shots/components_fortalfiledropzone_file_dropzone_component/light-1x-ltr-open.png',
            ]),
          ),
        ]),
      );
    });

    test('keeps a failure another configuration shows only at rest', () {
      final now = run('now')
        ..observe(
          _dropzone,
          'light-1x-ltr',
          'contrast',
          'fail',
          detail: [faint('Drop files here')],
        )
        ..observe(_dropzone, 'dark-2x-rtl', 'contrast', 'pass', detail: [])
        ..shot(_dropzone, 'dark-2x-rtl', state: 'open')
        ..observe(
          _dropzone,
          'dark-2x-rtl',
          'contrast',
          'fail',
          state: 'open',
          detail: [faint('Drop files here')],
        );

      now.report();

      expect(
        now.findings(),
        contains(
          allOf(
            containsPair('summary', 'when open, $summary'),
            containsPair('configs', ['dark-2x-rtl']),
            containsPair('evidence', [
              'shots/components_fortalfiledropzone_file_dropzone_component/dark-2x-rtl-open.png',
            ]),
          ),
        ),
      );
    });
  });

  group('filtered run', () {
    test('marks skipped families untested, not missing a story', () {
      final now = run('now')
        ..scope(only: 'remixdialog/dialog-component', skipped: [_actionButton])
        ..observe(_dialog, 'light-1x-ltr', 'render', 'pass');

      final result = now.report();

      final storyless = [
        for (final finding in now.findings(stories: true))
          if (finding['check'] == 'story') finding['family'],
      ];
      expect(storyless, isNot(contains('action_button')));
      // No route in the fixture maps to it, skipped or not.
      expect(storyless, contains('avatar'));
      expect(now.matrixCell('action_button', 'render'), 'untested');
      expect(now.matrixCell('avatar', 'render'), 'n/a');
      expect(now.matrixCell('dialog', 'render'), 'ok');
      expect(result.out, contains('untested: 1'));
    });

    test('is compared only on the families both runs covered', () {
      void failing(ReviewRun run, String route) => run.observe(
        route,
        'light-1x-ltr',
        'render',
        'fail',
        detail: ['A RenderFlex overflowed'],
      );
      final before = run('before');
      failing(before, _actionButton);
      failing(before, _dialog);
      before
        ..shot(_actionButton, 'light-1x-ltr')
        ..shot(_dialog, 'light-1x-ltr')
        ..report();
      final now = run('now')
        ..scope(only: 'remixdialog/dialog-component', skipped: [_actionButton])
        ..observe(_dialog, 'light-1x-ltr', 'render', 'pass')
        ..shot(_dialog, 'light-1x-ltr');

      final result = now.report(against: before);

      final diff = now.diff(before);
      expect(diff['resolved'], [containsPair('family', 'dialog')]);
      expect(diff['gone_routes'], isEmpty);
      expect(diff['not_compared'], ['action_button']);
      expect(result.out, contains('not compared: action_button'));
    });
  });

  group('--against', () {
    const openShot =
        'shots/components_remixdialog_dialog_component/light-1x-ltr-open.png';

    test('a dropped open screenshot changes its route and stales the visual '
        'row citing it', () {
      final before = run('before')
        ..shot(_dialog, 'light-1x-ltr')
        ..shot(_dialog, 'light-1x-ltr', state: 'open')
        ..visual('dialog', 'medium', 'open: panel is off center', openShot)
        ..report();
      final now = run('now')..shot(_dialog, 'light-1x-ltr');

      final result = now.report(against: before);

      final diff = now.diff(before);
      expect(diff['changed_routes'], [
        'components_remixdialog_dialog_component',
      ]);
      expect(diff['stale_visual'], [
        containsPair('summary', 'open: panel is off center'),
      ]);
      expect(result.out, contains('visual rows to look at again: 1'));
    });

    test('a screenshot only the new run records changes its route', () {
      final before = run('before')
        ..shot(_dialog, 'light-1x-ltr')
        ..report();
      final now = run('now')
        ..shot(_dialog, 'light-1x-ltr')
        ..shot(_dialog, 'light-1x-ltr', state: 'open');

      now.report(against: before);

      expect(now.diff(before)['changed_routes'], [
        'components_remixdialog_dialog_component',
      ]);
    });

    test('a PNG left by an earlier run in a reused directory does not hide a '
        'removed route', () {
      final before = run('before')
        ..shot(_dialog, 'light-1x-ltr')
        ..shot(_button, 'light-1x-ltr')
        ..visual(
          'button',
          'low',
          'label sits low',
          'shots/components_remixbutton_button_component/light-1x-ltr.png',
        )
        ..report();
      final now = run('now')
        ..shot(_dialog, 'light-1x-ltr')
        ..leftover(_button, 'light-1x-ltr');

      now.report(against: before);

      final diff = now.diff(before);
      expect(diff['gone_routes'], ['components_remixbutton_button_component']);
      expect(diff['changed_routes'], isEmpty);
      expect(diff['stale_visual'], [containsPair('family', 'button')]);
    });

    test('refuses to compare a run with itself', () {
      final only = run('only')
        ..observe(
          _button,
          'light-1x-ltr',
          'render',
          'fail',
          detail: ['A RenderFlex overflowed'],
        )
        ..report();
      final earlier = File('${only.dir.path}/findings.json').readAsStringSync();
      only.clearObservations();
      only.observe(_button, 'light-1x-ltr', 'render', 'pass');
      final alias = Link('${root.path}/alias')..createSync(only.dir.path);

      final result = runReportOn([only.dir.path, '--against', alias.path]);

      expect(result.code, 64);
      expect(result.err, contains('is the run being reported'));
      expect(
        File('${only.dir.path}/findings.json').readAsStringSync(),
        earlier,
      );
    });
  });
}

typedef ReportResult = ({int code, String out, String err});

ReportResult runReportOn(List<String> args) {
  final out = StringBuffer();
  final err = StringBuffer();
  final code = runReport(args, out, err);

  return (code: code, out: '$out', err: '$err');
}

/// A run directory as the matrix test leaves it, written one record at a time.
final class ReviewRun {
  ReviewRun(this.dir) {
    dir.createSync(recursive: true);
  }

  final Directory dir;

  File get _log => File('${dir.path}/observations-1.jsonl');

  void observe(
    String route,
    String config,
    String check,
    String status, {
    Object? detail,
    String state = 'rest',
    String? artifact,
  }) {
    final [theme, text, direction] = config.split('-');
    _log.writeAsStringSync(
      '${jsonEncode({
        'route': route,
        'config': {'theme': theme, 'text': int.parse(text[0]), 'dir': direction},
        'state': state,
        'check': check,
        'status': status,
        'detail': ?detail,
        'artifact': ?artifact,
      })}\n',
      mode: FileMode.append,
    );
  }

  void clearObservations() => _log.deleteSync();

  String _shotPath(String route, String config, String state) =>
      'shots/${route.replaceAll(RegExp('[^a-z0-9]+'), '_')}/'
      '$config${state == 'rest' ? '' : '-$state'}.png';

  /// A screenshot file with no record of it, as a reused directory holds.
  void leftover(String route, String config, {String state = 'rest'}) {
    File('${dir.path}/${_shotPath(route, config, state)}')
      ..createSync(recursive: true)
      // Compared by bytes only, so the content stands in for pixels.
      ..writeAsStringSync('$route $config $state');
  }

  void shot(String route, String config, {String state = 'rest'}) {
    leftover(route, config, state: state);
    observe(
      route,
      config,
      'screenshot',
      'info',
      state: state,
      artifact: _shotPath(route, config, state),
    );
  }

  void visual(String family, String severity, String summary, String evidence) {
    File('${dir.path}/visual-1.jsonl').writeAsStringSync(
      '${jsonEncode({'family': family, 'severity': severity, 'summary': summary, 'evidence': evidence})}\n',
      mode: FileMode.append,
    );
  }

  void scope({required String only, required List<String> skipped}) {
    File(
      '${dir.path}/scope.json',
    ).writeAsStringSync(jsonEncode({'only': only, 'skipped': skipped}));
  }

  ReportResult report({ReviewRun? against}) => runReportOn([
    dir.path,
    if (against != null) ...['--against', against.dir.path],
  ]);

  /// Findings the fixture's routes produced, without the `story` rows every
  /// family outside the fixture gets.
  List<Map<String, Object?>> findings({bool stories = false}) => [
    for (final finding
        in (jsonDecode(File('${dir.path}/findings.json').readAsStringSync())
                as List)
            .cast<Map<String, Object?>>())
      if (stories || finding['check'] != 'story') finding,
  ];

  Map<String, Object?> diff(ReviewRun before) =>
      jsonDecode(
            File(
              '${dir.path}/diff-vs-${before.dir.path.split('/').last}.json',
            ).readAsStringSync(),
          )
          as Map<String, Object?>;

  String matrixCell(String family, String column) {
    List<String> cells(String line) => [
      for (final cell in line.split('|')) cell.trim(),
    ];
    final lines = File('${dir.path}/matrix.md').readAsLinesSync();
    final header = cells(lines.firstWhere((l) => l.startsWith('| family ')));
    final row = cells(lines.firstWhere((l) => l.startsWith('| $family ')));
    final index = header.indexOf(column);
    if (index == -1) fail('matrix.md has no $column column: $header');

    return row[index];
  }
}
