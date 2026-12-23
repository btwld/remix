// Turns the review matrix observations into `matrix.md` and `issues.md`.
//
// Usage, from apps/demo:
//   dart run tool/review_report.dart <run dir> [--against <earlier run dir>]
//
// `--against` also writes `diff-vs-<earlier>.json` and prints which findings
// the change resolved or added and which visual rows need a second look.
//
// The run directory holds the `observations-*.jsonl` files written by
// test/review/review_matrix_test.dart. Every severity decision lives in
// [_grade], so the policy reads in one place.
import 'dart:convert';
import 'dart:io';

enum Severity { critical, high, medium, low, info }

const _catalogPath = '../../registry_source/specs/fortal_catalog.json';

/// The default config: what a user sees with no setting changed.
const _defaultConfig = 'light-1x-ltr';

/// Planted stories, and the check each must fail in which state. See
/// `plantedStories` in the matrix test.
const _plantedExpectations = {
  'planted/render': ('render', 'rest'),
  'planted/text': ('text', 'rest'),
  'planted/text-clipped': ('text', 'rest'),
  'planted/text-lines': ('text', 'rest'),
  'planted/targetsize': ('targetSize', 'rest'),
  'planted/labels': ('labels', 'rest'),
  'planted/contrast': ('contrast', 'rest'),
  'planted/contrast-ignored': ('contrast', 'rest'),
  'planted/contrast-same': ('contrast', 'rest'),
  'planted/contrast-dialog': ('contrast', 'open'),
  'planted/interaction': ('interaction', 'open'),
  'planted/focusvisible': ('focusVisible', 'rest'),
  'planted/keyboard': ('keyboard', 'rest'),
};

/// A focus indicator whose strongest pixel moves less than this, out of 255,
/// is hard to see against its background.
const _faintFocusDelta = 40;

/// A hover change below this, out of 255, is barely perceptible.
const _faintHoverDelta = 10;

/// Report columns, in order. `names` folds into `labels`.
const _columns = [
  'render',
  'text',
  'contrast',
  'labels',
  'targetSize',
  'keyboard',
  'focusVisible',
  'hover',
  'interaction',
  'isolation',
  'visual',
];

final class Observation {
  Observation(Map<String, Object?> json)
    : route = json['route']! as String,
      config = _configId(json['config']! as Map<String, Object?>),
      state = json['state'] as String? ?? 'rest',
      check = json['check']! as String,
      status = json['status']! as String,
      detail = json['detail'],
      artifact = json['artifact'] as String?;

  final String route;
  final String config;

  /// `rest` for the story as it loads, `open` after its first control is
  /// activated.
  final String state;
  final String check;
  final String status;
  final Object? detail;
  final String? artifact;

  static String _configId(Map<String, Object?> config) =>
      '${config['theme']}-${(config['text']! as num).round()}x-${config['dir']}';
}

final class Finding {
  Finding({
    required this.family,
    required this.check,
    required this.severity,
    required this.summary,
  });

  final String family;
  final String check;

  /// The worst severity among the problems grouped here.
  Severity severity;
  final String summary;
  final routes = <String>{};
  final configs = <String>{};
  final evidence = <String>{};

  /// Sample texts behind a grouped finding, such as every label drawn in one
  /// low-contrast color pair.
  final examples = <String>{};

  String get key => '$family|$check|$summary';
}

/// One graded problem from one observation, before grouping.
final class _Problem {
  _Problem({
    required this.observation,
    required this.family,
    required this.severity,
    required this.summary,
    required this.example,
  });

  final Observation observation;
  final String family;
  final Severity severity;
  final String summary;
  final String? example;

  String get check =>
      observation.check == 'names' ? 'labels' : observation.check;

  /// What makes two problems the same occurrence, whatever state showed it.
  String get occurrence =>
      '${observation.route}|${observation.config}|$check|$summary|$example';
}

/// One run directory: what the matrix test recorded there, and which routes
/// its filter left out.
final class _Run {
  _Run(this.dir)
    : observations = [
        for (final file in dir.listSync().whereType<File>())
          if (file.path.split('/').last.startsWith('observations-'))
            for (final line in file.readAsLinesSync())
              if (line.isNotEmpty)
                Observation(jsonDecode(line) as Map<String, Object?>),
      ],
      skipped = switch (File('${dir.path}/scope.json')) {
        final scope when scope.existsSync() => {
          ...((jsonDecode(scope.readAsStringSync())
                      as Map<String, Object?>)['skipped']!
                  as List)
              .cast<String>(),
        },
        _ => const {},
      };

  final Directory dir;
  final List<Observation> observations;

  /// Routes `FORTAL_REVIEW_ONLY` filtered out. Empty for a full run.
  final Set<String> skipped;

  /// Families with a route this run did not render.
  Set<String> skippedFamilies(List<String> families) => {
    for (final route in skipped) ?_familyOf(route, families),
  };
}

/// The directory a route's screenshots are written to.
String _slug(String route) => route.replaceAll(RegExp('[^a-z0-9]+'), '_');

void main(List<String> args) => exitCode = runReport(args, stdout, stderr);

/// Writes the report for `args` and returns the process exit code.
int runReport(List<String> args, StringSink stdout, StringSink stderr) {
  final positional = [...args];
  final against = positional.indexOf('--against');
  final before = against == -1 ? null : Directory(positional[against + 1]);
  if (against != -1) positional.removeRange(against, against + 2);
  final dir = Directory(positional.single);
  // Writing this run's findings.json would replace the one to compare with.
  if (before != null &&
      before.resolveSymbolicLinksSync() == dir.resolveSymbolicLinksSync()) {
    stderr.writeln(
      '${before.path} is the run being reported; pass an earlier run to '
      '--against',
    );
    return 64;
  }
  final run = _Run(dir);
  final observations = run.observations;
  final harness = observations.where((o) => o.check == 'harness').toList();
  if (harness.isNotEmpty) {
    for (final o in harness) {
      stderr.writeln('harness: ${o.route} ${o.config}: ${o.detail}');
    }
    return 1;
  }

  final plantedOk = _verifyPlanted(observations, stdout);
  final catalog =
      jsonDecode(File(_catalogPath).readAsStringSync()) as Map<String, Object?>;
  final families = [
    for (final family in catalog['families']! as List<Object?>)
      (family! as Map<String, Object?>)['id']! as String,
  ];
  final chromeLabels = _catalogAxisLabels(catalog);
  final shots = {
    for (final o in observations)
      if (o.check == 'screenshot')
        '${o.route}|${o.config}|${o.state}': o.artifact!,
  };

  // Text an ellipsis already shortens at 1x is truncated by design.
  final ellipsizedAt1x = {
    for (final o in observations)
      if (o.check == 'text' && !o.config.contains('-2x-'))
        for (final problem in (o.detail! as List).cast<Map<String, Object?>>())
          if (problem['kind'] == 'ellipsis')
            '${o.route}|${o.state}|${problem['text']}',
  };
  final findings = <String, Finding>{};
  final routesByFamily = <String, Set<String>>{};
  final unmapped = <String>{};
  final problems = <_Problem>[];
  for (final o in observations) {
    if (o.route.startsWith('planted/')) continue;
    final family = _familyOf(o.route, families);
    if (family == null) {
      unmapped.add(o.route);
      continue;
    }
    routesByFamily.putIfAbsent(family, () => {}).add(o.route);
    for (final (severity, summary, example) in _grade(
      o,
      chromeLabels,
      ellipsizedAt1x,
    )) {
      problems.add(
        _Problem(
          observation: o,
          family: family,
          severity: severity,
          summary: summary,
          example: example,
        ),
      );
    }
  }
  // An open state that only moved focus repeats what the same route showed
  // at rest in the same configuration. Each resting problem cancels one such
  // repeat; whatever else the open state shows is its own evidence.
  final atRest = <String, int>{};
  for (final problem in problems) {
    if (problem.observation.state == 'rest') {
      atRest.update(problem.occurrence, (n) => n + 1, ifAbsent: () => 1);
    }
  }
  for (final problem in problems) {
    final o = problem.observation;
    final open = o.state == 'open';
    if (open && (atRest[problem.occurrence] ?? 0) > 0) {
      atRest.update(problem.occurrence, (n) => n - 1);
      continue;
    }
    final summary = open ? 'when open, ${problem.summary}' : problem.summary;
    final finding = findings.putIfAbsent(
      '${problem.family}|${problem.check}|$summary',
      () => Finding(
        family: problem.family,
        check: problem.check,
        severity: problem.severity,
        summary: summary,
      ),
    );
    if (problem.severity.index < finding.severity.index) {
      finding.severity = problem.severity;
    }
    finding.routes.add(o.route);
    if (problem.example case final example?) finding.examples.add(example);
    finding.configs.add(o.config);
    final shot = shots['${o.route}|${o.config}|${o.state}'];
    if (shot != null && finding.evidence.length < 2) {
      finding.evidence.add(shot);
    }
  }
  final reviewed = _mergeVisual(dir, families, findings, stderr);
  final untested = run
      .skippedFamilies(families)
      .difference(routesByFamily.keys.toSet());
  for (final family in families) {
    if (!routesByFamily.containsKey(family) && !untested.contains(family)) {
      findings['$family|story'] = Finding(
        family: family,
        check: 'story',
        severity: Severity.medium,
        summary: 'no Widgetbook story, so nothing below was checked',
      );
    }
  }

  final sorted = findings.values.toList()
    ..sort(
      (a, b) => a.severity.index != b.severity.index
          ? a.severity.index.compareTo(b.severity.index)
          : a.family != b.family
          ? a.family.compareTo(b.family)
          : a.check.compareTo(b.check),
    );
  File('${dir.path}/issues.md').writeAsStringSync(_issues(sorted));
  File('${dir.path}/findings.json').writeAsStringSync(
    const JsonEncoder.withIndent(' ').convert([
      for (final f in sorted)
        {
          'family': f.family,
          'check': f.check,
          'severity': f.severity.name,
          'summary': f.summary,
          'examples': f.examples.toList(),
          'configs': (f.configs.toList()..sort()),
          'evidence': f.evidence.toList(),
        },
    ]),
  );
  File(
    '${dir.path}/matrix.md',
  ).writeAsStringSync(_matrix(families, routesByFamily, untested, sorted));

  final counts = {
    for (final severity in Severity.values)
      severity.name: sorted.where((f) => f.severity == severity).length,
  };
  stdout
    ..writeln('observations: ${observations.length}')
    ..writeln(
      'families: ${families.length}, with stories: ${routesByFamily.length}'
      '${untested.isEmpty ? '' : ', untested: ${untested.length}'}',
    )
    ..writeln('findings: $counts')
    ..writeln('unmapped routes: ${unmapped.isEmpty ? 'none' : unmapped}')
    ..writeln(
      'visually reviewed: ${reviewed.length}/${families.length}'
      '${reviewed.length < families.length ? ', missing ${families.where((f) => !reviewed.contains(f)).join(' ')}' : ''}',
    )
    ..writeln('wrote matrix.md, issues.md and findings.json in ${dir.path}');
  if (before != null) _compare(run, _Run(before), families, stdout);

  return plantedOk ? 0 : 1;
}

/// Compares this run with an earlier one.
///
/// Automated findings match on family, check, severity and summary. Visual
/// rows were written by a person from screenshots, so a changed shot only marks
/// them stale. Shots compare by bytes: Flutter's PNG encoder is deterministic,
/// and a byte-only difference errs toward a second look. So does a shot only
/// one run recorded.
void _compare(_Run now, _Run before, List<String> families, StringSink stdout) {
  // A family either run filtered out, even in part, was not measured twice.
  final notCompared = {
    ...now.skippedFamilies(families),
    ...before.skippedFamilies(families),
  }.toList()..sort();
  final skippedShots = {
    for (final route in [...now.skipped, ...before.skipped]) _slug(route),
  };
  Map<String, Map<String, Object?>> automated(_Run run) => {
    for (final finding
        in (jsonDecode(File('${run.dir.path}/findings.json').readAsStringSync())
                as List<Object?>)
            .cast<Map<String, Object?>>())
      if (finding['check'] != 'visual' &&
          !notCompared.contains(finding['family']))
        _diffKey(finding): finding,
  };
  final was = automated(before);
  final found = automated(now);
  final resolved = was.keys.where((key) => !found.containsKey(key)).toList()
    ..sort();
  final added = found.keys.where((key) => !was.containsKey(key)).toList()
    ..sort();

  // A run's screenshot records are its inventory. The directory may also
  // hold PNG files of an earlier run that this one never wrote.
  String routeOf(String shot) => shot.split('/')[1];
  Map<String, File> shots(_Run run) => {
    for (final o in run.observations)
      if (o.check == 'screenshot' &&
          !skippedShots.contains(routeOf(o.artifact!)))
        o.artifact!: File('${run.dir.path}/${o.artifact}'),
  };
  final oldShots = shots(before);
  final newShots = shots(now);
  final oldRoutes = {for (final shot in oldShots.keys) routeOf(shot)};
  final newRoutes = {for (final shot in newShots.keys) routeOf(shot)};
  // A shot either run lacks changes its route as much as one that differs.
  final changed = <String>{
    for (final shot in {...oldShots.keys, ...newShots.keys})
      if (oldRoutes.contains(routeOf(shot)) &&
          newRoutes.contains(routeOf(shot)) &&
          !_sameBytes(oldShots[shot], newShots[shot]))
        routeOf(shot),
  };
  final appeared = newRoutes.difference(oldRoutes);
  final gone = oldRoutes.difference(newRoutes);

  final stale = [
    for (final file in before.dir.listSync().whereType<File>())
      if (file.path.split('/').last.startsWith('visual-'))
        for (final line in file.readAsLinesSync())
          if (line.trim().isNotEmpty)
            if (jsonDecode(line) case final Map<String, Object?> row
                when row['severity'] != 'none' &&
                    (changed.contains(_evidenceRoute(row)) ||
                        gone.contains(_evidenceRoute(row))))
              row,
  ];

  String line(String label, Map<String, Object?> finding) =>
      '  $label ${finding['severity']} ${finding['family']} '
      '${finding['check']}: ${finding['summary']}';
  final name = before.dir.path.split('/').where((part) => part.isNotEmpty).last;
  stdout
    ..writeln(
      'against $name: ${was.length} -> ${found.length} automated findings',
    )
    ..writeln('resolved ${resolved.length}, added ${added.length}');
  if (notCompared.isNotEmpty) {
    stdout.writeln('not compared: ${notCompared.join(' ')}');
  }
  for (final key in resolved) {
    stdout.writeln(line('RESOLVED', was[key]!));
  }
  for (final key in added) {
    stdout.writeln(line('ADDED', found[key]!));
  }
  stdout
    ..writeln(
      'routes: ${changed.length} changed, ${appeared.length} new, '
      '${gone.length} gone',
    )
    ..writeln('visual rows to look at again: ${stale.length}');
  for (final row in stale) {
    stdout.writeln(
      '  ${row['severity']} ${row['family']}: ${row['summary']} '
      '(${row['evidence']})',
    );
  }
  File('${now.dir.path}/diff-vs-$name.json').writeAsStringSync(
    const JsonEncoder.withIndent(' ').convert({
      'resolved': [for (final key in resolved) was[key]],
      'added': [for (final key in added) found[key]],
      'changed_routes': changed.toList()..sort(),
      'new_routes': appeared.toList()..sort(),
      'gone_routes': gone.toList()..sort(),
      'stale_visual': stale,
      'not_compared': notCompared,
    }),
  );
}

/// Pixel counts drop out, so an overflow that moves by a few pixels is the
/// same finding.
String _diffKey(Map<String, Object?> finding) =>
    '${finding['family']}|${finding['check']}|${finding['severity']}|'
    '${(finding['summary']! as String).replaceAll(RegExp(r'\d+(\.\d+)?(?= ?(px|pixels)\b)'), 'N')}';

/// Evidence may point into an earlier run, as in `../full-6/shots/<route>/x.png`.
String _evidenceRoute(Map<String, Object?> row) {
  final parts = (row['evidence']! as String).split('/');
  return parts[parts.length - 2];
}

bool _sameBytes(File? a, File? b) {
  if (a == null || b == null || !a.existsSync() || !b.existsSync()) {
    return false;
  }
  final x = a.readAsBytesSync();
  final y = b.readAsBytesSync();
  if (x.length != y.length) return false;
  for (var i = 0; i < x.length; i++) {
    if (x[i] != y[i]) return false;
  }
  return true;
}

/// The severity policy. Returns one (severity, summary, example) per distinct
/// problem in [o], or nothing when it passed or is informational only. Rows
/// with the same summary merge, and their examples are listed together.
List<(Severity, String, String?)> _grade(
  Observation o,
  Set<String> chromeLabels,
  Set<String> ellipsizedAt1x,
) {
  final isDefault = o.config == _defaultConfig;
  final bigText = o.config.contains('-2x-');
  final dark = o.config.startsWith('dark') ? 'dark' : 'light';
  List<Map<String, Object?>> rows() =>
      (o.detail! as List).cast<Map<String, Object?>>();

  switch (o.check) {
    case 'render':
    case 'interaction':
      if (o.status != 'fail') return const [];
      final when = o.check == 'render' ? 'rendering' : 'keyboard or hover';
      return [
        for (final message in (o.detail! as List).cast<String>())
          (
            isDefault ? Severity.critical : Severity.high,
            'throws during $when: ${_short(message)}',
            null,
          ),
      ];
    case 'isolation':
      if (o.status != 'fail') return const [];
      return [
        (
          Severity.medium,
          'story keeps state outside its widgets, so its later '
              'configurations start from changed state',
          null,
        ),
      ];
    case 'text':
      return [
        for (final problem in rows())
          if (problem['kind'] == 'ellipsis')
            if (bigText &&
                !ellipsizedAt1x.contains(
                  '${o.route}|${o.state}|${problem['text']}',
                ))
              (
                Severity.low,
                'text gains an ellipsis at 200% text size',
                '"${problem['text']}"',
              )
            else
              ...[]
          else
            (
              bigText ? Severity.medium : Severity.high,
              'text ${problem['kind']} at ${bigText ? '200%' : '100%'} text size',
              '"${problem['text']}"',
            ),
      ];
    case 'contrast':
      return [
        for (final problem in rows())
          if (!chromeLabels.contains(problem['text']))
            (
              Severity.medium,
              '${problem['text'] == '[icon]' ? 'icon' : 'text'} contrast '
                  '${problem['ratio']} below ${problem['required']}: '
                  '${problem['ink']} on ${problem['background']}',
              problem['text'] == '[icon]' ? null : '"${problem['text']}"',
            ),
      ];
    case 'labels':
      if (o.status != 'fail') return const [];
      return [
        for (final node in _nodes(o.detail! as String))
          if (_quoted(node, 'hint') case final hint?)
            (Severity.medium, 'named only by its placeholder', '"$hint"')
          else
            (Severity.high, 'control with no accessible name', null),
      ];
    case 'names':
      return [
        if ((o.detail! as List).isNotEmpty)
          (Severity.high, 'control with no accessible name', null),
      ];
    case 'targetSize':
      if (o.status != 'fail') return const [];
      return [
        for (final node in _nodes(o.detail! as String))
          // Only text fields report a value length. Their semantics rect is
          // the editable line, but a tap anywhere in the field box focuses
          // the field (checked on text, search, password, tag and combobox
          // fields), so the line is not the pointer target. A node with no
          // tap action, such as an adjustable value, is not one either.
          if (!node.contains('currentValueLength') &&
              RegExp(r'actions: \[[^\]]*\btap\b').hasMatch(node))
            (Severity.medium, 'target smaller than 24x24', _size(node)),
      ];
    case 'keyboard':
      final detail = o.detail! as Map<String, Object?>;
      final stops = detail['tabStops']! as int;
      final focusable = detail['focusableNodes']! as int;
      if (o.status == 'fail') {
        return [
          (
            Severity.high,
            'Tab reaches no control, though $focusable node(s) are focusable',
            null,
          ),
        ];
      }
      // Radio groups and grids take one stop and move with arrow keys, so a
      // shortfall is a lead to check, not a defect by itself.
      if (stops < focusable) {
        return [
          (
            Severity.low,
            'Tab reaches fewer controls than are focusable; confirm the rest are arrow-key groups',
            '$stops of $focusable',
          ),
        ];
      }
      return const [];
    case 'focusVisible':
      return [
        for (final stop in rows())
          if (stop['changed'] == 0)
            (Severity.high, 'focus shows no visible change', _rect(stop))
          else if ((stop['delta']! as int) < _faintFocusDelta)
            (
              Severity.low,
              'focus indicator is faint ($dark)',
              'strongest change ${stop['delta']}/255',
            ),
      ];
    case 'hover':
      return [
        for (final stop in rows())
          if (stop['changed'] == 0)
            (Severity.low, 'hover shows no change ($dark)', _rect(stop))
          else if ((stop['delta']! as int) < _faintHoverDelta)
            (
              Severity.low,
              'hover change is faint ($dark)',
              'strongest change ${stop['delta']}/255',
            ),
      ];
    default:
      return const [];
  }
}

String _rect(Map<String, Object?> stop) {
  final rect = (stop['rect']! as List).cast<int>();
  return '${rect[2]}x${rect[3]} at ${rect[0]},${rect[1]}';
}

/// The width and height of a guideline node, from its `Rect.fromLTRB`.
String _size(String node) {
  final match = RegExp(
    r'Rect\.fromLTRB\(([\d.-]+), ([\d.-]+), ([\d.-]+), ([\d.-]+)\)',
  ).firstMatch(node);
  if (match == null) return _flags(node);
  final [l, t, r, b] = [for (var i = 1; i <= 4; i++) double.parse(match[i]!)];
  return '${(r - l).round()}x${(b - t).round()}';
}

/// Splits a guideline reason into one chunk per failing semantics node.
List<String> _nodes(String reason) =>
    reason.split('SemanticsNode#').skip(1).toList();

String? _quoted(String node, String field) =>
    RegExp('$field: "((?:[^"\\\\]|\\\\.)*)"').firstMatch(node)?[1];

String _flags(String node) =>
    RegExp(r'flags: \[([^\]]*)\]').firstMatch(node)?[0] ?? '';

/// Axis labels the demo's catalog helper draws around each grid. They belong
/// to the demo, not to Fortal.
Set<String> _catalogAxisLabels(Map<String, Object?> catalog) => {
  for (final family in catalog['families']! as List<Object?>)
    for (final axis
        in (((family! as Map<String, Object?>)['enums']
                        as Map<String, Object?>?)
                    ?.values ??
                const [])
            .cast<Map<String, Object?>>())
      for (final value in (axis['values']! as List).cast<String>()) value,
};

String? _familyOf(String route, List<String> families) {
  const aliases = {
    'linechart': 'chart',
    'checkboxgroup': 'checkbox',
    'textfield': 'text_field',
    'textarea': 'text_area',
  };
  final group = route
      .split('/')[1]
      .replaceAll('<object>', '')
      .replaceFirst(RegExp('^(fortal|remix)'), '');
  if (aliases[group] case final alias?) return alias;
  for (final family in families) {
    if (family.replaceAll('_', '') == group) return family;
  }

  return null;
}

String _short(String text) {
  final line = text.split('\n').first.trim();
  return line.length > 160 ? '${line.substring(0, 160)}...' : line;
}

/// Adds findings from the visual triage files, `visual-*.jsonl`, and returns
/// the families they cover. A `none` line records a family reviewed clean.
Set<String> _mergeVisual(
  Directory dir,
  List<String> families,
  Map<String, Finding> findings,
  StringSink stderr,
) {
  final reviewed = <String>{};
  for (final file in dir.listSync().whereType<File>()) {
    if (!file.path.split('/').last.startsWith('visual-')) continue;
    for (final line in file.readAsLinesSync()) {
      if (line.trim().isEmpty) continue;
      final row = jsonDecode(line) as Map<String, Object?>;
      final family = row['family']! as String;
      if (!families.contains(family)) {
        stderr.writeln('visual: unknown family $family in ${file.path}');
        continue;
      }
      reviewed.add(family);
      final severity = row['severity']! as String;
      if (severity == 'none') continue;
      final summary = row['summary']! as String;
      final finding = findings.putIfAbsent(
        '$family|visual|$summary',
        () => Finding(
          family: family,
          check: 'visual',
          severity: Severity.values.byName(severity),
          summary: summary,
        ),
      );
      finding.evidence.add(row['evidence']! as String);
    }
  }

  return reviewed;
}

bool _verifyPlanted(List<Observation> observations, StringSink stdout) {
  final failed = {
    for (final o in observations)
      if (o.status == 'fail') (o.route, o.check, o.state),
  };
  if (!observations.any((o) => o.route.startsWith('planted/'))) {
    stdout.writeln('planted: not run');
    return true;
  }
  var ok = true;
  for (final MapEntry(key: route, value: (check, state))
      in _plantedExpectations.entries) {
    final caught = failed.contains((route, check, state));
    ok &= caught;
    stdout.writeln(
      'planted $route expects $check${state == 'rest' ? '' : ' when $state'}: '
      '${caught ? 'VERIFIED' : 'NOT VERIFIED'}',
    );
  }

  return ok;
}

String _issues(List<Finding> findings) {
  final out = StringBuffer()
    ..writeln('# Fortal review findings')
    ..writeln()
    ..writeln(
      'Generated by `apps/demo/tool/review.sh`. One row per distinct problem, '
      'most severe first. Configs list where the problem shows.',
    )
    ..writeln();
  for (final severity in Severity.values) {
    final group = findings.where((f) => f.severity == severity).toList();
    if (group.isEmpty) continue;
    out
      ..writeln('## ${severity.name} (${group.length})')
      ..writeln()
      ..writeln('| family | check | problem | configs | evidence |')
      ..writeln('| --- | --- | --- | --- | --- |');
    for (final f in group) {
      final configs = f.configs.length == 8
          ? 'all 8'
          : (f.configs.toList()..sort()).join(', ');
      out.writeln(
        '| ${f.family} | ${f.check} | ${f.summary.replaceAll('|', r'\|')}'
        '${f.examples.isEmpty ? '' : ' (${f.examples.take(4).join(', ')})'} '
        '| $configs | ${f.evidence.map((e) => '[shot]($e)').join(' ')} |',
      );
    }
    out.writeln();
  }

  return out.toString();
}

String _matrix(
  List<String> families,
  Map<String, Set<String>> routes,
  Set<String> untested,
  List<Finding> findings,
) {
  String cell(String family, String check) {
    if (untested.contains(family)) return 'untested';
    if (!routes.containsKey(family)) return 'n/a';
    final worst = findings
        .where((f) => f.family == family && f.check == check)
        .map((f) => f.severity)
        .fold<Severity?>(
          null,
          (a, b) => a == null || b.index < a.index ? b : a,
        );
    return worst?.name ?? 'ok';
  }

  final out = StringBuffer()
    ..writeln('# Fortal review matrix')
    ..writeln()
    ..writeln(
      'Each cell is the worst finding for that family and check, or `ok`. '
      '`n/a` means the family has no Widgetbook story, and `untested` that '
      'the run was filtered to other stories.',
    )
    ..writeln()
    ..writeln('| family | stories | ${_columns.join(' | ')} |')
    ..writeln('| --- | --- | ${_columns.map((_) => '---').join(' | ')} |');
  for (final family in families) {
    out.writeln(
      '| $family | ${routes[family]?.length ?? 0} | '
      '${_columns.map((check) => cell(family, check)).join(' | ')} |',
    );
  }

  return out.toString();
}
