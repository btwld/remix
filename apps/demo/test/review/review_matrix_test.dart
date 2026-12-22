/// Renders every Widgetbook route in light and dark, at 1x and 2x text, left
/// to right and right to left, and writes one JSON line per observation.
///
/// `apps/demo/tool/review.sh <out dir>` runs it with the planted stories and
/// writes the report. To run the two steps by hand, from `apps/demo`:
///
/// ```sh
/// flutter test test/review/review_matrix_test.dart \
///   --dart-define=FORTAL_REVIEW_OUT=<absolute dir>
/// dart run tool/review_report.dart <absolute dir>
/// ```
///
/// `--dart-define=FORTAL_REVIEW_ONLY=<substring>` limits the run to matching
/// routes; `tool/review.sh` passes the environment variable of that name on. The test records what it sees. Severity is decided by the report.
library;

import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:demo/main.dart';
import 'package:demo/main.directories.g.dart';
import 'package:demo/ui/ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:widgetbook/widgetbook.dart';

import '../support/review_fonts.dart';

const _out = String.fromEnvironment('FORTAL_REVIEW_OUT');
const _only = String.fromEnvironment('FORTAL_REVIEW_ONLY');

/// Adds stories with one known defect each, so a run can prove every check
/// fires. `tool/review.sh <out dir>` sets this and has the report verify them.
const _planted = bool.fromEnvironment('FORTAL_REVIEW_PLANTED');

final _directories = [...directories, if (_planted) plantedStories];

/// Long enough for Fortal's focus, hover and press transitions to settle.
const _settle = Duration(milliseconds: 400);

/// Starts any transition in one frame, then lets it run. A single long pump
/// paints the frame in which the transition starts, at elapsed zero.
Future<void> _settleFrames(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(_settle);
}

/// WCAG 2.2 success criterion 2.5.8, Target Size (Minimum).
const _targetSize = MinimumTapTargetGuideline(
  size: Size(24, 24),
  link: 'https://www.w3.org/WAI/WCAG22/Understanding/target-size-minimum',
);

final class ReviewConfig {
  const ReviewConfig({
    required this.dark,
    required this.textScale,
    required this.direction,
  });

  final bool dark;
  final double textScale;
  final TextDirection direction;

  String get id =>
      '${dark ? 'dark' : 'light'}-${textScale.toStringAsFixed(0)}x-'
      '${direction.name}';

  /// Keyboard and hover depend on theme, not on text size or direction.
  bool get drivesInput => textScale == 1 && direction == TextDirection.ltr;

  Map<String, Object> toJson() => {
    'theme': dark ? 'dark' : 'light',
    'text': textScale,
    'dir': direction.name,
  };
}

final _configs = [
  for (final dark in [false, true])
    for (final textScale in [1.0, 2.0])
      for (final direction in [TextDirection.ltr, TextDirection.rtl])
        ReviewConfig(dark: dark, textScale: textScale, direction: direction),
];

void main() {
  if (_out.isEmpty) {
    test(
      'review matrix',
      () {},
      skip: 'Pass --dart-define=FORTAL_REVIEW_OUT=<dir> to run it.',
    );
    return;
  }

  setUpAll(loadReviewFonts);

  // One file per process, so parallel shards never share a writer.
  final log = File('$_out/observations-$pid.jsonl')
    ..createSync(recursive: true);
  final scope = reviewScope(_directories, only: _only);
  // The report cannot tell a family the filter skipped from one with no
  // story unless the run says what it left out.
  File(
    '$_out/scope.json',
  ).writeAsStringSync(jsonEncode({'only': _only, 'skipped': scope.skipped}));

  for (final route in scope.routes) {
    for (final config in _configs) {
      testWidgets(
        'review $route ${config.id}',
        (tester) => reviewRoute(
          tester,
          route,
          config,
          log: log,
          directories: _directories,
        ),
      );
    }
  }
}

/// Splits the routes under [directories] into those a run filtered to [only]
/// reviews and those it skips. The planted stories are never skipped, so a
/// filtered run still proves its checks fire.
({List<String> routes, List<String> skipped}) reviewScope(
  List<WidgetbookNode> directories, {
  required String only,
}) {
  final all = WidgetbookRoot(
    children: directories,
  ).leaves.whereType<WidgetbookUseCase>().map((useCase) => useCase.path);

  bool reviewed(String path) =>
      path.startsWith('planted/') || path.contains(only);

  return (
    routes: [...all.where(reviewed)],
    skipped: [...all.where((path) => !reviewed(path))],
  );
}

/// Reviews [route] from [directories] in one [config] and appends what it
/// sees to [log]. Screenshots and semantics dumps land beside [log].
Future<void> reviewRoute(
  WidgetTester tester,
  String route,
  ReviewConfig config, {
  required File log,
  required List<WidgetbookNode> directories,
}) async {
  final out = log.parent.path;
  final catalog = route.contains('catalog');
  final ratio = catalog ? 0.5 : 1.0;
  tester.view.devicePixelRatio = 1;
  // Catalog stories show every enum combination at once.
  tester.view.physicalSize = catalog
      ? Size(4000, 3000 * config.textScale)
      : const Size(1600, 1200);
  addTearDown(tester.view.reset);
  final semantics = tester.ensureSemantics();

  final slug = route.replaceAll(RegExp('[^a-z0-9]+'), '_');
  void record(
    String check,
    String status,
    Object? detail, {
    String state = 'rest',
    String? path,
  }) {
    log.writeAsStringSync(
      '${jsonEncode({'route': route, 'config': config.toJson(), 'state': state, 'check': check, 'status': status, 'detail': ?detail, 'artifact': ?path})}\n',
      mode: FileMode.append,
      flush: true,
    );
  }

  final errors = <FlutterErrorDetails>[];
  final previous = FlutterError.onError;
  FlutterError.onError = errors.add;
  // flutter_test paints shadows unblurred by default; review the real ones.
  debugDisableShadows = false;
  try {
    final shotKey = GlobalKey();

    /// Shows the story from nothing, as the first frame of a new session.
    Future<void> mount() async {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(
        // A dialog, sheet or drawer pushes its route onto the root navigator,
        // beside the story's page. This shell owns that navigator, so the
        // screenshot and the configuration cover every route, not the story's
        // alone.
        MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            brightness: config.dark ? Brightness.dark : Brightness.light,
          ),
          builder: (context, child) => RepaintBoundary(
            key: shotKey,
            child: Directionality(
              textDirection: config.direction,
              child: MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(textScaler: TextScaler.linear(config.textScale)),
                child: child!,
              ),
            ),
          ),
          home: Widgetbook(
            initialRoute: Uri(
              path: '/',
              queryParameters: {
                'path': route,
                'preview': '',
                if (config.dark) 'theme': '{name:dark}',
              },
            ).toString(),
            addons: [FortalThemeAddon()],
            // Widgetbook's own app resets the direction to its locale's.
            appBuilder: (context, child) => Directionality(
              textDirection: config.direction,
              child: storyHost(context, child),
            ),
            directories: directories,
          ),
        ),
      );
      // Spinner and Skeleton never settle, so pump a fixed time instead.
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 100));
    }

    await mount();

    final mismatch = _configMismatch(tester, route, config);
    if (mismatch != null) throw _HarnessFailure(mismatch);
    record('render', errors.isEmpty ? 'pass' : 'fail', _describe(errors));
    var reported = errors.length;

    RenderRepaintBoundary shell() => tester.renderObject(find.byKey(shotKey));
    final boundary = shell();

    /// Runs the checks that read one still frame, for the resting story and
    /// again for whatever its first control opens.
    Future<List<_Node>> inspect(String state) async {
      final suffix = state == 'rest' ? '' : '-$state';
      final shot = 'shots/$slug/${config.id}$suffix.png';
      final pixels = await _writePng(tester, boundary, '$out/$shot', ratio);
      // runAsync reports what its callback throws and returns null. Left in
      // `errors`, the cause would be blamed on the story's next interaction.
      if (pixels == null) {
        final cause = _describe(errors.skip(reported)).join('; ');
        throw _HarnessFailure('screenshot $shot was not written: $cause');
      }
      record('screenshot', 'info', null, state: state, path: shot);

      final text = _textProblems(boundary);
      record(
        'text',
        text.isEmpty
            ? 'pass'
            : text.every((problem) => problem['kind'] == 'ellipsis')
            ? 'info'
            : 'fail',
        text.take(12).toList(),
        state: state,
      );

      final contrast = _contrastProblems(boundary, pixels, ratio);
      record(
        'contrast',
        contrast.isEmpty ? 'pass' : 'fail',
        contrast,
        state: state,
      );

      // Flutter's textContrastGuideline compares the two most common colors
      // in a node's whole rect, which on a card is card against page, not
      // text. _contrastProblems measures the text's own color instead.
      for (final (check, guideline) in [
        ('targetSize', _targetSize),
        ('labels', labeledTapTargetGuideline),
      ]) {
        final evaluation = await guideline.evaluate(tester);
        record(
          check,
          evaluation.passed ? 'pass' : 'fail',
          evaluation.reason,
          state: state,
        );
      }

      final nodes = _semanticNodes(tester);
      final unnamed = [
        for (final node in nodes)
          if (node.interactive && !node.named) node.describe(),
      ];
      record(
        'names',
        unnamed.isEmpty ? 'pass' : 'fail',
        unnamed.take(12).toList(),
        state: state,
      );
      if (!config.dark && config.textScale == 1) {
        final dump = 'semantics/$slug/${config.id}$suffix.txt';
        File('$out/$dump')
          ..createSync(recursive: true)
          ..writeAsStringSync(nodes.map((node) => node.describe()).join('\n'));
        record('semantics', 'info', null, state: state, path: dump);
      }

      return nodes;
    }

    final nodes = await inspect('rest');

    if (config.drivesInput) {
      final focusable = nodes.where((node) => node.focusable).length;
      final stops = await _tabStops(tester, boundary, ratio);
      record('keyboard', focusable > 0 && stops.isEmpty ? 'fail' : 'pass', {
        'tabStops': stops.length,
        'focusableNodes': focusable,
      });
      record(
        'focusVisible',
        stops.any((stop) => stop.changed.pixels == 0) ? 'fail' : 'pass',
        [for (final stop in stops) stop.toJson()],
      );
      final hovered = await _hover(tester, boundary, ratio, stops);
      record(
        'hover',
        hovered.any((stop) => stop.changed.pixels == 0) ? 'info' : 'pass',
        [for (final stop in hovered) stop.toJson()],
      );
    }
    if (errors.length > reported) {
      record('interaction', 'fail', _describe(errors.skip(reported)));
      reported = errors.length;
    }

    final opened = await _open(tester, boundary, ratio);
    if (opened != null) {
      record('open', 'info', opened);
      await inspect('open');
    }
    if (errors.length > reported) {
      record(
        'interaction',
        'fail',
        _describe(errors.skip(reported)),
        state: 'open',
      );
    }

    // A story can keep state outside its widgets, as a catalog that holds its
    // controllers in a top-level map does. What the keys above changed there
    // would be the next configuration's resting state.
    final fresh = [for (final node in nodes) node.describe()];
    Future<bool> leaked() async {
      await mount();
      final resting = [
        for (final node in _semanticNodes(tester)) node.describe(),
      ];
      return !listEquals(fresh, resting);
    }

    var restored = true;
    if (await leaked()) {
      // The same keys put a toggle back. Nothing the harness can send puts
      // back a value the story replaced, so that is recorded for the report:
      // this story's later rows start from the changed state.
      await _open(tester, shell(), ratio);
      restored = !await leaked();
    }
    record(
      'isolation',
      restored ? 'pass' : 'fail',
      restored
          ? null
          : 'a fresh mount no longer rests as it did before the first '
                'control was activated',
    );
    await tester.pumpWidget(const SizedBox.shrink());
  } on _HarnessFailure catch (failure) {
    record('harness', 'fail', failure.message);
  } finally {
    debugDisableShadows = true;
    semantics.dispose();
    FlutterError.onError = previous;
  }
}

/// Focuses the first control, then activates it with Enter, then Shift+F10,
/// and reports the first key that showed something outside the control: a
/// tooltip on focus, a dialog, a menu, a popover, an expanded panel. Returns
/// null when none did.
Future<String?> _open(
  WidgetTester tester,
  RenderRepaintBoundary boundary,
  double ratio,
) async {
  _blur();
  await _settleFrames(tester);
  final before = await _pixels(tester, boundary, ratio);
  final everything = Rect.fromLTWH(
    0,
    0,
    before.width / ratio,
    before.height / ratio,
  );
  Rect? control;
  for (final (name, press) in [
    ('Tab', () => tester.sendKeyEvent(LogicalKeyboardKey.tab)),
    ('Enter', () => tester.sendKeyEvent(LogicalKeyboardKey.enter)),
    (
      'Shift+F10',
      () async {
        await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
        await tester.sendKeyEvent(LogicalKeyboardKey.f10);
        await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      },
    ),
  ]) {
    await press();
    await _settleFrames(tester);
    await tester.pump(_settle);
    if (control == null) {
      final node = FocusManager.instance.primaryFocus;
      final object = node?.context?.findRenderObject();
      if (node is FocusScopeNode || object is! RenderBox || !object.hasSize) {
        return null;
      }
      control = _globalRect(object).inflate(8);
    }
    final after = await _pixels(tester, boundary, ratio);
    final outside =
        _changed(before, after, everything, ratio).pixels -
        _changed(before, after, control, ratio).pixels;
    // A caret or ripple stays inside the control; an overlay does not.
    if (outside > 200) return name;
  }

  return null;
}

/// The run cannot be trusted for this route. The report refuses to grade a
/// run that recorded one.
final class _HarnessFailure implements Exception {
  _HarnessFailure(this.message);

  final String message;
}

String? _configMismatch(
  WidgetTester tester,
  String route,
  ReviewConfig config,
) {
  // The last app is Widgetbook's own, inside the harness shell.
  final state = WidgetbookState.of(
    tester.element(find.byType(MaterialApp).last),
  );
  if (state.useCase?.path != route) return 'opened ${state.useCase?.path}';
  final story = find.descendant(
    of: find.byType(FortalTheme),
    matching: find.byType(ColoredBox),
  );
  if (story.evaluate().isEmpty) return 'no FortalTheme in the story';
  final context = tester.element(story.first);
  if (FortalTheme.of(context).isDark != config.dark) return 'theme not applied';
  if (Directionality.of(context) != config.direction) {
    return 'direction not applied';
  }
  final scale = MediaQuery.textScalerOf(context).scale(10) / 10;
  if (scale != config.textScale) return 'text scale is $scale';

  return null;
}

List<String> _describe(Iterable<FlutterErrorDetails> errors) => [
  for (final error in errors.take(5))
    error.exceptionAsString().split('\n').first,
];

/// Writes the render cropped to its content, so the file shows the component
/// rather than an empty stage around it. Returns the uncropped pixels, which
/// the contrast check reads rather than rasterizing the frame a second time.
Future<_Pixels?> _writePng(
  WidgetTester tester,
  RenderRepaintBoundary boundary,
  String path,
  double ratio,
) {
  return tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: ratio);
    try {
      final raw = (await image.toByteData())!.buffer.asUint8List();
      final box = _contentBox(raw, image.width, image.height);
      final recorder = ui.PictureRecorder();
      Canvas(
        recorder,
      ).drawImageRect(image, box, Offset.zero & box.size, Paint());
      final cropped = await recorder.endRecording().toImage(
        box.width.toInt(),
        box.height.toInt(),
      );
      try {
        final bytes = await cropped.toByteData(format: ui.ImageByteFormat.png);
        final file = File(path);
        await file.parent.create(recursive: true);
        await file.writeAsBytes(bytes!.buffer.asUint8List());
      } finally {
        cropped.dispose();
      }

      return (rgba: raw, width: image.width, height: image.height);
    } finally {
      image.dispose();
    }
  });
}

/// The bounds of every pixel that differs from the stage color, grown by 16
/// pixels. The stage is the color most corners share, since content can touch
/// corners, as an app bar spans the top. Ties go to the bottom corners.
Rect _contentBox(Uint8List rgba, int width, int height) {
  int at(int x, int y) => (y * width + x) * 4;
  final corners = [
    at(width - 1, height - 1),
    at(0, height - 1),
    at(width - 1, 0),
    at(0, 0),
  ];
  int argb(int i) =>
      rgba[i + 3] << 24 | rgba[i] << 16 | rgba[i + 1] << 8 | rgba[i + 2];
  final stage = corners
      .map(argb)
      .reduce(
        (a, b) =>
            corners.where((i) => argb(i) == a).length >=
                corners.where((i) => argb(i) == b).length
            ? a
            : b,
      );
  var left = width, top = height, right = 0, bottom = 0;
  for (var y = 0; y < height; y++) {
    for (var x = 0; x < width; x++) {
      if (argb(at(x, y)) == stage) continue;
      if (x < left) left = x;
      if (x > right) right = x;
      if (y < top) top = y;
      if (y > bottom) bottom = y;
    }
  }
  if (right < left) {
    return Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble());
  }

  return Rect.fromLTRB(
    math.max(0, left - 16).toDouble(),
    math.max(0, top - 16).toDouble(),
    math.min(width, right + 17).toDouble(),
    math.min(height, bottom + 17).toDouble(),
  );
}

typedef _Pixels = ({Uint8List rgba, int width, int height});

Future<_Pixels> _pixels(
  WidgetTester tester,
  RenderRepaintBoundary boundary,
  double ratio,
) async {
  final pixels = await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: ratio);
    try {
      final bytes = await image.toByteData();
      return (
        rgba: bytes!.buffer.asUint8List(),
        width: image.width,
        height: image.height,
      );
    } finally {
      image.dispose();
    }
  });

  return pixels!;
}

/// Counts pixels inside [area] that differ between [before] and [after], and
/// the largest channel difference among them. Test renders are deterministic,
/// so any difference is a real change.
({int pixels, int delta}) _changed(
  _Pixels before,
  _Pixels after,
  Rect area,
  double ratio,
) {
  final scaled = Rect.fromLTRB(
    area.left * ratio,
    area.top * ratio,
    area.right * ratio,
    area.bottom * ratio,
  );
  final left = scaled.left.floor().clamp(0, before.width);
  final right = scaled.right.ceil().clamp(0, before.width);
  final top = scaled.top.floor().clamp(0, before.height);
  final bottom = scaled.bottom.ceil().clamp(0, before.height);
  var pixels = 0;
  var delta = 0;
  for (var y = top; y < bottom; y++) {
    for (var x = left; x < right; x++) {
      final i = (y * before.width + x) * 4;
      var pixel = 0;
      for (var channel = 0; channel < 4; channel++) {
        final d = (before.rgba[i + channel] - after.rgba[i + channel]).abs();
        if (d > pixel) pixel = d;
      }
      if (pixel > 0) pixels++;
      if (pixel > delta) delta = pixel;
    }
  }

  return (pixels: pixels, delta: delta);
}

Rect _globalRect(RenderBox box) =>
    MatrixUtils.transformRect(box.getTransformTo(null), Offset.zero & box.size);

final class _Stop {
  _Stop(this.widget, this.rect, this.changed);

  final String widget;
  final Rect rect;
  final ({int pixels, int delta}) changed;

  Map<String, Object> toJson() => {
    'widget': widget,
    'rect': [
      rect.left,
      rect.top,
      rect.width,
      rect.height,
    ].map((value) => value.round()).toList(),
    'changed': changed.pixels,
    'delta': changed.delta,
  };
}

/// Returns focus to the route's scope. Unfocusing the scope itself would move
/// focus above the app's shortcuts, where Tab does nothing.
void _blur() {
  final node = FocusManager.instance.primaryFocus;
  if (node is! FocusScopeNode) node?.unfocus();
}

/// Tabs through the story and measures how much each focused control's area
/// changes against the unfocused render.
Future<List<_Stop>> _tabStops(
  WidgetTester tester,
  RenderRepaintBoundary boundary,
  double ratio,
) async {
  _blur();
  await _settleFrames(tester);
  final before = await _pixels(tester, boundary, ratio);
  final stops = <_Stop>[];
  final seen = <FocusNode>{};
  for (var press = 0; press < 40; press++) {
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await _settleFrames(tester);
    final node = FocusManager.instance.primaryFocus;
    if (node == null || !seen.add(node)) break;
    if (node is FocusScopeNode) continue;
    final object = node.context?.findRenderObject();
    if (object is! RenderBox || !object.attached || !object.hasSize) continue;
    final rect = _globalRect(object);
    final after = await _pixels(tester, boundary, ratio);
    stops.add(
      _Stop(
        node.context!.widget.runtimeType.toString(),
        rect,
        _changed(before, after, rect.inflate(6), ratio),
      ),
    );
  }
  _blur();
  await _settleFrames(tester);

  return stops;
}

/// Hovers each tab stop and measures how much its area changes.
Future<List<_Stop>> _hover(
  WidgetTester tester,
  RenderRepaintBoundary boundary,
  double ratio,
  List<_Stop> stops,
) async {
  final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await mouse.addPointer(location: const Offset(-10, -10));
  await _settleFrames(tester);
  final before = await _pixels(tester, boundary, ratio);
  final hovered = <_Stop>[];
  for (final stop in stops.take(15)) {
    await mouse.moveTo(stop.rect.center);
    await _settleFrames(tester);
    final after = await _pixels(tester, boundary, ratio);
    hovered.add(
      _Stop(stop.widget, stop.rect, _changed(before, after, stop.rect, ratio)),
    );
    await mouse.moveTo(const Offset(-10, -10));
    await _settleFrames(tester);
  }
  await mouse.removePointer();

  return hovered;
}

List<Map<String, Object>> _textProblems(RenderObject root) {
  final found = <Map<String, Object>>[];
  void visit(RenderObject node) {
    if (node is RenderParagraph && node.hasSize) {
      final text = node.text.toPlainText().trim();
      final kind = text.isEmpty ? null : _textProblem(node);
      if (kind != null) {
        found.add({
          'kind': kind,
          'text': text.length > 40 ? '${text.substring(0, 40)}...' : text,
        });
      }
    }
    node.visitChildren(visit);
  }

  visit(root);

  return found;
}

/// Names how [paragraph] fails to show all of its text, or null when it does.
String? _textProblem(RenderParagraph paragraph) {
  if (paragraph.didExceedMaxLines) {
    // Without an ellipsis nothing marks the lines that were dropped.
    return paragraph.overflow == TextOverflow.ellipsis ? 'ellipsis' : 'cut';
  }
  final width = paragraph.size.width;
  if (!paragraph.softWrap &&
      paragraph.getMaxIntrinsicWidth(double.infinity) > width + 1) {
    return 'cut';
  }
  if (paragraph.getMaxIntrinsicHeight(width) > paragraph.size.height + 1) {
    return 'squeezed';
  }
  final box = _globalRect(paragraph);
  for (var up = paragraph.parent; up != null; up = up.parent) {
    // Scrolled content is clipped on purpose.
    if (up is RenderAbstractViewport) return null;
    final clips =
        up is RenderClipRect ||
        up is RenderClipRRect ||
        up is RenderClipRSuperellipse ||
        up is RenderClipPath;
    if (clips && up is RenderBox) {
      final clip = _globalRect(up).inflate(1);
      if (box.left < clip.left ||
          box.top < clip.top ||
          box.right > clip.right ||
          box.bottom > clip.bottom) {
        return 'clipped';
      }
    }
  }

  return null;
}

/// WCAG 1.4.3 for every paragraph: its declared color, faded by ancestor
/// opacity, against the most common pixel behind it. Disabled controls are
/// exempt, and so is text beneath an open popup route: a scrim may dim it,
/// and the resting state already checked it.
List<Map<String, Object>> _contrastProblems(
  RenderObject root,
  _Pixels shot,
  double ratio,
) {
  final ordered = <RenderObject>[];
  void collect(RenderObject node) {
    ordered.add(node);
    node.visitChildren(collect);
  }

  collect(root);
  // Children paint in order, and each overlay entry above the last, so text
  // that comes before a popup route's barrier lies beneath the popup. A page
  // route's barrier is neither dismissible nor tinted; a menu's or sheet's is
  // one or both. A Fortal alert dialog's is neither (it paints its own scrim
  // and cannot be dismissed), so the start of each popup route's content also
  // counts. ModalRoute.of would name the route, but calling it outside a build
  // registers dependencies the framework then rejects, so the route is read
  // from the scope widget it publishes.
  final barriers = {
    for (final element in find.byType(ModalBarrier).evaluate())
      if ((element.widget as ModalBarrier).dismissible ||
          ((element.widget as ModalBarrier).color?.a ?? 0) > 0)
        element.renderObject,
    for (final element
        in find
            .byWidgetPredicate(
              (widget) => widget.runtimeType.toString() == '_ModalScopeStatus',
            )
            .evaluate())
      if ((element.widget as dynamic).route is PopupRoute) element.renderObject,
  };
  final covered = ordered.lastIndexWhere(barriers.contains);
  final found = <Map<String, Object>>[];
  for (final (index, node) in ordered.indexed) {
    if (node is! RenderParagraph || !node.hasSize || index < covered) {
      continue;
    }
    final problem = _contrastProblem(node, shot, ratio);
    if (problem != null) found.add(problem);
  }

  return found;
}

Map<String, Object>? _contrastProblem(
  RenderParagraph paragraph,
  _Pixels shot,
  double ratio,
) {
  final text = paragraph.text.toPlainText().trim();
  TextStyle? leaf;
  paragraph.text.visitChildren((span) {
    final style = span.style;
    if (style?.color == null && style?.foreground == null) return true;
    leaf = style;
    return false;
  });
  final style = paragraph.text.style?.merge(leaf) ?? leaf;
  final color = style?.color;
  if (text.isEmpty || style == null || color == null) return null;
  if (style.foreground != null) return null;
  var alpha = color.a;
  for (var up = paragraph.parent; up != null; up = up.parent) {
    if (up is RenderSemanticsAnnotations && up.properties.enabled == false) {
      return null;
    }
    if (up is RenderOpacity) alpha *= up.opacity;
    if (up is RenderAnimatedOpacity) alpha *= up.opacity.value;
  }
  if (alpha == 0) return null;
  final background = _background(shot, _globalRect(paragraph), ratio, color);
  if (background == null) return null;
  final ink = Color.alphaBlend(color.withValues(alpha: alpha), background);
  // Icon fonts draw glyphs from the private use area. WCAG 1.4.11 asks 3:1
  // of meaningful graphics, as 1.4.3 does of large text.
  final icon = text.runes.every(
    (rune) => (rune >= 0xE000 && rune <= 0xF8FF) || rune >= 0xF0000,
  );
  // An icon painted in its own background color is hidden on purpose, such
  // as a check mark held in place while unchecked. Words are meant to be
  // read, so the same match on text is a 1:1 failure.
  if (icon && ink.toARGB32() == background.toARGB32()) return null;
  final lighter = math.max(
    ink.computeLuminance(),
    background.computeLuminance(),
  );
  final darker = math.min(
    ink.computeLuminance(),
    background.computeLuminance(),
  );
  final contrast = (lighter + 0.05) / (darker + 0.05);
  final size = paragraph.textScaler.scale(style.fontSize ?? 14);
  final bold = (style.fontWeight ?? FontWeight.normal).value >= 700;
  final required = icon || size >= 24 || (bold && size >= 18.66) ? 3.0 : 4.5;
  if (contrast >= required) return null;
  String hex(Color c) =>
      '#${c.toARGB32().toRadixString(16).padLeft(8, '0').substring(2)}';

  return {
    'text': icon
        ? '[icon]'
        : text.length > 40
        ? '${text.substring(0, 40)}...'
        : text,
    'ratio': double.parse(contrast.toStringAsFixed(2)),
    'required': required,
    'ink': hex(ink),
    'background': hex(background),
  };
}

/// The most common pixel in [area] that is not the text's own color. Glyphs
/// cover a minority of a paragraph's box, so this is the surface behind it.
/// An area of nothing but the text's color is that surface too: the glyphs
/// cannot be told from it.
Color? _background(_Pixels shot, Rect area, double ratio, Color text) {
  final left = (area.left * ratio).floor().clamp(0, shot.width);
  final right = (area.right * ratio).ceil().clamp(0, shot.width);
  final top = (area.top * ratio).floor().clamp(0, shot.height);
  final bottom = (area.bottom * ratio).ceil().clamp(0, shot.height);
  final counts = <int, int>{};
  for (var y = top; y < bottom; y++) {
    for (var x = left; x < right; x++) {
      final i = (y * shot.width + x) * 4;
      final rgba = shot.rgba;
      final argb =
          rgba[i + 3] << 24 | rgba[i] << 16 | rgba[i + 1] << 8 | rgba[i + 2];
      counts[argb] = (counts[argb] ?? 0) + 1;
    }
  }
  final ranked = counts.entries.toList()
    ..sort((a, b) => b.value.compareTo(a.value));
  final textArgb = text.withValues(alpha: 1).toARGB32();
  for (final entry in ranked) {
    if (entry.key != textArgb) return Color(entry.key);
  }

  return ranked.isEmpty ? null : Color(textArgb);
}

final class _Node {
  _Node(this.data);

  final SemanticsData data;

  bool get focusable => data.flagsCollection.isFocused != ui.Tristate.none;

  bool get interactive =>
      focusable ||
      data.hasAction(SemanticsAction.tap) ||
      data.hasAction(SemanticsAction.increase) ||
      data.hasAction(SemanticsAction.decrease);

  bool get named =>
      data.label.trim().isNotEmpty ||
      data.value.trim().isNotEmpty ||
      data.tooltip.trim().isNotEmpty ||
      data.hint.trim().isNotEmpty;

  String describe() {
    final flags = data.flagsCollection;
    final roles = [
      if (flags.isButton) 'button',
      if (flags.isTextField) 'textField',
      if (flags.isSlider) 'slider',
      if (flags.isLink) 'link',
      if (flags.isHeader) 'header',
      if (flags.isImage) 'image',
      if (flags.isInMutuallyExclusiveGroup) 'radio',
      if (flags.isChecked != ui.CheckedState.none)
        'checked=${flags.isChecked.name}',
      if (flags.isToggled != ui.Tristate.none)
        'toggled=${flags.isToggled.name}',
      if (flags.isSelected != ui.Tristate.none)
        'selected=${flags.isSelected.name}',
      if (flags.isExpanded != ui.Tristate.none)
        'expanded=${flags.isExpanded.name}',
      if (flags.isEnabled == ui.Tristate.isFalse) 'disabled',
      if (focusable) 'focusable',
    ];
    String quoted(String value) => jsonEncode(value.trim());

    return [
      roles.isEmpty ? 'node' : roles.join(','),
      if (data.label.trim().isNotEmpty) 'label=${quoted(data.label)}',
      if (data.value.trim().isNotEmpty) 'value=${quoted(data.value)}',
      if (data.tooltip.trim().isNotEmpty) 'tooltip=${quoted(data.tooltip)}',
      if (data.hint.trim().isNotEmpty) 'hint=${quoted(data.hint)}',
    ].join(' ');
  }
}

List<_Node> _semanticNodes(WidgetTester tester) {
  final root =
      tester.binding.renderViews.first.owner?.semanticsOwner?.rootSemanticsNode;
  final nodes = <_Node>[];
  bool visit(SemanticsNode node) {
    if (!node.isInvisible && !node.isMergedIntoParent) {
      nodes.add(_Node(node.getSemanticsData()));
    }
    node.visitChildren(visit);

    return true;
  }

  if (root != null) visit(root);

  return nodes;
}

/// One defect per story. Each name is the check the report expects to fail.
final plantedStories = WidgetbookComponent(
  name: 'planted',
  useCases: [
    WidgetbookUseCase(
      name: 'render',
      builder: (_) => const Center(
        child: SizedBox(
          width: 100,
          child: Row(children: [SizedBox(width: 300, height: 20)]),
        ),
      ),
    ),
    WidgetbookUseCase(
      name: 'text',
      builder: (_) => const Center(
        child: SizedBox(width: 200, height: 8, child: Text('Squeezed label')),
      ),
    ),
    WidgetbookUseCase(
      name: 'text clipped',
      builder: (_) => const Center(
        child: SizedBox(
          width: 200,
          height: 8,
          child: ClipRect(
            child: OverflowBox(
              maxHeight: 100,
              alignment: Alignment.topCenter,
              child: Text('Clipped label'),
            ),
          ),
        ),
      ),
    ),
    // The second line is dropped with no ellipsis to mark it.
    WidgetbookUseCase(
      name: 'text lines',
      builder: (_) => const Center(
        child: SizedBox(
          width: 200,
          child: Text(
            'First line\nSecond line',
            maxLines: 1,
            overflow: TextOverflow.clip,
          ),
        ),
      ),
    ),
    WidgetbookUseCase(
      name: 'targetSize',
      builder: (_) => Center(
        child: Semantics(
          label: 'Tiny',
          button: true,
          child: GestureDetector(
            onTap: () {},
            child: const SizedBox.square(dimension: 10),
          ),
        ),
      ),
    ),
    WidgetbookUseCase(
      name: 'labels',
      builder: (_) => Center(
        child: GestureDetector(
          onTap: () {},
          child: const SizedBox.square(dimension: 40),
        ),
      ),
    ),
    WidgetbookUseCase(
      name: 'contrast',
      builder: (_) => const Center(
        child: ColoredBox(
          color: Color(0xFFFFFFFF),
          child: Text('Faint', style: TextStyle(color: Color(0xFFEEEEEE))),
        ),
      ),
    ),
    // Placeholders ignore the pointer; the contrast check must still see them.
    WidgetbookUseCase(
      name: 'contrast ignored',
      builder: (_) => const Center(
        child: IgnorePointer(
          child: ColoredBox(
            color: Color(0xFFFFFFFF),
            child: Text('Faint', style: TextStyle(color: Color(0xFFEEEEEE))),
          ),
        ),
      ),
    ),
    WidgetbookUseCase(
      name: 'contrast same',
      builder: (_) => const Center(
        child: ColoredBox(
          color: Color(0xFFFFFFFF),
          child: Text('Blank', style: TextStyle(color: Color(0xFFFFFFFF))),
        ),
      ),
    ),
    // A dialog shows in the root navigator, beside the story's route.
    WidgetbookUseCase(
      name: 'contrast dialog',
      builder: (context) => Center(
        child: TextButton(
          onPressed: () => showDialog<void>(
            context: context,
            builder: (_) => const Center(
              child: ColoredBox(
                color: Color(0xFFFFFFFF),
                child: Text(
                  'Faint',
                  style: TextStyle(color: Color(0xFFEEEEEE)),
                ),
              ),
            ),
          ),
          child: const Text('Open'),
        ),
      ),
    ),
    WidgetbookUseCase(
      name: 'interaction',
      builder: (_) => Center(
        child: TextButton(
          onPressed: () => throw StateError('pressed'),
          child: const Text('Throws'),
        ),
      ),
    ),
    WidgetbookUseCase(
      name: 'focusVisible',
      builder: (_) => Center(
        child: Semantics(
          label: 'Silent',
          button: true,
          child: Focus(
            child: GestureDetector(
              onTap: () {},
              child: const ColoredBox(
                color: Color(0xFF3366FF),
                child: SizedBox.square(dimension: 40),
              ),
            ),
          ),
        ),
      ),
    ),
    WidgetbookUseCase(
      name: 'keyboard',
      builder: (_) => Center(
        child: Semantics(
          label: 'Unreachable',
          button: true,
          child: Focus(
            skipTraversal: true,
            child: GestureDetector(
              onTap: () {},
              child: const SizedBox.square(dimension: 40),
            ),
          ),
        ),
      ),
    ),
  ],
);
