import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:registry_source/fortal.dart';
import 'package:remix/remix.dart';
import 'package:remix_ui_icons/remix_ui_icons.dart';

import '../helpers/contrast.dart';
import '../helpers/test_helpers.dart';

const _boundary = Key('boundary');
const _note = 'Up to 5 files';

const _brief = FortalDropzoneFile(id: 'a', name: 'brief.pdf', size: '2.4 MB');
const _photo = FortalDropzoneFile(
  id: 'b',
  name: 'photo.png',
  size: '820 KB',
  status: .uploading,
  progress: 0.4,
);
const _notes = FortalDropzoneFile(
  id: 'c',
  name: 'notes.txt',
  size: '12 KB',
  status: .uploaded,
  progress: 1,
);
const _photoDone = FortalDropzoneFile(
  id: 'b',
  name: 'photo.png',
  size: '820 KB',
  status: .uploaded,
  progress: 1,
);
const _video = FortalDropzoneFile(
  id: 'd',
  name: 'video.mov',
  size: '48 MB',
  status: .failed,
  error: 'Connection lost',
);

Widget _zone({
  VoidCallback? onPressed,
  bool enabled = true,
  bool dragging = false,
  Offset? dragPosition,
  bool compact = false,
  String? error,
  String? note = _note,
  List<FortalDropzoneFile> files = const [],
  FortalDropzoneListPlacement listPlacement = .below,
  ValueChanged<FortalDropzoneFile>? onRetry,
  ValueChanged<FortalDropzoneFile>? onRemove,
  double width = 420,
  bool reduceMotion = false,
}) => MediaQuery(
  data: MediaQueryData(disableAnimations: reduceMotion),
  child: RepaintBoundary(
    key: _boundary,
    child: Padding(
      padding: const EdgeInsets.all(8),
      child: SizedBox(
        width: width,
        child: FortalFileDropzone(
          onPressed: enabled ? onPressed ?? () {} : null,
          note: note,
          dragging: dragging,
          dragPosition: dragPosition,
          compact: compact,
          error: error,
          files: files,
          listPlacement: listPlacement,
          onRetry: onRetry,
          onRemove: onRemove,
        ),
      ),
    ),
  ),
);

final _surfaceFinder = find.byKey(const Key('fortal-dropzone-surface'));

final _sheetsBox = find.byWidgetPredicate(
  (widget) => widget is SizedBox && widget.width == 36 && widget.height == 44,
);

/// The zone's painter, read through its public fields.
dynamic _surface(WidgetTester tester) =>
    tester.widget<CustomPaint>(_surfaceFinder).painter;

Rect _zoneRect(WidgetTester tester) => tester.getRect(_surfaceFinder);

/// The back, side and front sheets, in paint order.
List<Element> _sheets(WidgetTester tester) => find
    .descendant(
      of: find.byType(FortalFileDropzone),
      matching: find.byType(AnimatedContainer),
    )
    .evaluate()
    .take(3)
    .toList();

Offset _centerOf(Element element) {
  final box = element.renderObject! as RenderBox;

  return box.localToGlobal(box.size.center(Offset.zero));
}

/// Where a 36 x 44 sheet's centre lands after it turns [degrees] about its
/// bottom centre and moves by [offset].
Offset _sheetCenter(Offset bottomCenter, double degrees, Offset offset) {
  final turn = degrees * math.pi / 180;

  return bottomCenter +
      Offset(22 * math.sin(turn), -22 * math.cos(turn)) +
      offset;
}

RenderParagraph _paragraph(WidgetTester tester, String text) =>
    tester.renderObject<RenderParagraph>(find.text(text).last);

Future<ui.Image> _capture(WidgetTester tester) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(_boundary),
  );

  return (await tester.runAsync(boundary.toImage))!;
}

/// The colours along row [y] of [image], one per pixel from [from] to [to].
Future<List<Color>> _row(
  WidgetTester tester,
  ui.Image image,
  int y,
  int from,
  int to,
) async {
  final data = (await tester.runAsync(
    () => image.toByteData(format: ui.ImageByteFormat.rawRgba),
  ))!;

  return [
    for (var x = from; x < to; x++)
      Color.fromARGB(
        data.getUint8((y * image.width + x) * 4 + 3),
        data.getUint8((y * image.width + x) * 4),
        data.getUint8((y * image.width + x) * 4 + 1),
        data.getUint8((y * image.width + x) * 4 + 2),
      ),
  ];
}

/// Every label in the semantics tree.
List<String> _semanticLabels(WidgetTester tester) {
  final labels = <String>[];
  void visit(SemanticsNode node) {
    if (node.label.isNotEmpty) labels.add(node.label);
    node.visitChildren((child) {
      visit(child);

      return true;
    });
  }

  visit(
    tester.binding.renderViews.first.owner!.semanticsOwner!.rootSemanticsNode!,
  );

  return labels;
}

/// [token] as the dropzone resolves it.
Color _token(WidgetTester tester, MixToken<Color> token) =>
    token.resolve(tester.element(find.byType(FortalFileDropzone)));

void main() {
  group('FortalFileDropzone zone look', () {
    testWidgets('a 24px-cornered surface in a dashed gray-8 edge, padded 26 '
        'over 34 and 18 at the sides', (tester) async {
      await tester.pumpRemixApp(_zone(), accent: .orla);
      await tester.pumpAndSettle();
      final surface = _surface(tester);
      final zone = _zoneRect(tester);
      final sheetsBox = tester.getRect(_sheetsBox);
      final label = tester.getRect(find.text('Add files'));
      final hint = tester.getRect(
        find.text('Drop files here or choose from your device'),
      );
      final note = tester.getRect(find.text(_note));

      expect(surface.radius, 24);
      expect(surface.fill, _token(tester, FortalTokens.gray2));
      expect(surface.edge, _token(tester, FortalTokens.gray8));
      expect(surface.closed, 0);
      expect(zone.width, 420);
      expect(sheetsBox.size, const Size(36, 44));
      expect(sheetsBox.top - zone.top, 26 + 10);
      expect(sheetsBox.center.dx, closeTo(zone.center.dx, 0.5));
      expect(label.top - sheetsBox.bottom, 14);
      expect(hint.top - label.bottom, 6);
      expect(note.top - hint.bottom, 6);
      expect(zone.bottom - note.bottom, 34);

      final labelStyle = _paragraph(tester, 'Add files').text.style!;
      expect(labelStyle.fontSize, 13);
      expect(labelStyle.fontWeight, FontWeight.w500);
      expect(labelStyle.color, _token(tester, FortalTokens.gray12));
      expect(
        _paragraph(
          tester,
          'Drop files here or choose from your device',
        ).text.style!.color,
        _token(tester, FortalTokens.gray11),
      );
      final noteStyle = _paragraph(tester, _note).text.style!;
      expect(noteStyle.fontSize, 12);
      expect(noteStyle.color, _token(tester, FortalTokens.gray10));
    });

    testWidgets('the edge is equal 3.5px dashes, and dragging closes them '
        'into one line', (tester) async {
      await tester.pumpRemixApp(_zone(), accent: .orla);
      await tester.pumpAndSettle();
      final zone = _zoneRect(tester);
      final origin = tester.getTopLeft(find.byKey(_boundary));
      final y = (zone.top - origin.dy).round();
      final from = (zone.left - origin.dx + 40).round();
      final to = (zone.right - origin.dx - 40).round();

      final page = (await _row(
        tester,
        await _capture(tester),
        y + 4,
        from,
        from + 1,
      )).single;
      List<int> runs(List<Color> pixels) {
        final lengths = <int>[];
        var run = 0;
        for (final pixel in pixels) {
          final inked = (pixel.r - page.r).abs() > 0.05;
          if (inked) {
            run++;
          } else if (run > 0) {
            lengths.add(run);
            run = 0;
          }
        }

        if (run > 0) lengths.add(run);

        return lengths;
      }

      var dashes = runs(
        await _row(tester, await _capture(tester), y, from, to),
      );
      // 340px of straight edge in 7px periods, cut at both ends.
      expect(dashes.length, inInclusiveRange(46, 50));
      // Antialiased ends can add a pixel to each side of a 3.5px dash.
      for (final dash in dashes.skip(1).take(dashes.length - 2)) {
        expect(dash, inInclusiveRange(3, 5));
      }

      // Reduced motion holds the zone still, so the row stays on the edge.
      await tester.pumpRemixApp(
        _zone(dragging: true, reduceMotion: true),
        accent: .orla,
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(_surface(tester).closed, 1);
      dashes = runs(await _row(tester, await _capture(tester), y, from, to));
      expect(dashes, hasLength(1));
    });

    testWidgets('under the pointer the zone takes the muted fill, the edge '
        'gray 10 and the sheets fan out', (tester) async {
      await tester.pumpRemixApp(_zone(), accent: .orla);
      await tester.pumpAndSettle();
      final sheets = _sheets(tester);
      final box = tester.getRect(_sheetsBox);
      final bottom = box.bottomCenter;
      expect(
        _centerOf(sheets[0]),
        offsetMoreOrLessEquals(_sheetCenter(bottom, -10, const Offset(-9, 2))),
      );
      expect(
        _centerOf(sheets[1]),
        offsetMoreOrLessEquals(_sheetCenter(bottom, 10, const Offset(9, 2))),
      );

      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      await mouse.moveTo(_zoneRect(tester).center);
      await tester.pumpAndSettle();

      expect(_surface(tester).fill, _token(tester, FortalTokens.gray3));
      expect(_surface(tester).edge, _token(tester, FortalTokens.gray10));
      expect(
        _centerOf(_sheets(tester)[0]),
        offsetMoreOrLessEquals(_sheetCenter(bottom, -15, const Offset(-13, 2))),
      );
      expect(
        _centerOf(_sheets(tester)[2]),
        offsetMoreOrLessEquals(_sheetCenter(bottom, 0, const Offset(0, -2))),
      );
      await mouse.removePointer();
    });

    testWidgets('a disabled zone keeps its rest look under the pointer', (
      tester,
    ) async {
      await tester.pumpRemixApp(_zone(enabled: false), accent: .orla);
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      await mouse.moveTo(_zoneRect(tester).center);
      await tester.pumpAndSettle();
      expect(_surface(tester).fill, _token(tester, FortalTokens.gray2));
      await mouse.removePointer();
    });

    testWidgets('dragging tints the fill and edge with the accent, spreads '
        'the sheets, swaps the label and lights the pointer', (tester) async {
      await tester.pumpRemixApp(_zone(), accent: .orla);
      await tester.pumpAndSettle();
      await tester.pumpRemixApp(
        _zone(dragging: true, dragPosition: const Offset(0.25, 0.5)),
        accent: .orla,
      );
      await tester.pump();
      // The new label is there on the first frame while the old one leaves.
      expect(find.text('Drop to add files'), findsOneWidget);
      expect(find.text('Add files'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 500));
      final accent = _token(tester, FortalTokens.accent9);
      final surface = _surface(tester);
      expect(
        surface.fill,
        Color.lerp(_token(tester, FortalTokens.gray2), accent, 0.025),
      );
      expect(
        surface.edge,
        Color.lerp(_token(tester, FortalTokens.gray7), accent, 0.4),
      );
      expect(surface.pointer, const Offset(0.25, 0.5));
      expect(find.text('Add files'), findsNothing);
      // Read inside the zone, so its breathing scale drops out.
      final zone = tester.firstRenderObject<RenderBox>(_surfaceFinder);
      final bottom = zone.globalToLocal(
        tester
            .firstRenderObject<RenderBox>(_sheetsBox)
            .localToGlobal(const Offset(18, 44)),
      );
      expect(
        zone.globalToLocal(_centerOf(_sheets(tester)[1])),
        offsetMoreOrLessEquals(
          _sheetCenter(bottom, 22, const Offset(20, -2)),
          epsilon: 0.3,
        ),
      );
    });

    testWidgets('dragging breathes 1.2% on a 2.2s loop and stops after', (
      tester,
    ) async {
      double scale() => tester
          .widget<Transform>(
            find
                .ancestor(of: _surfaceFinder, matching: find.byType(Transform))
                .first,
          )
          .transform
          .getMaxScaleOnAxis();

      await tester.pumpRemixApp(_zone(dragging: true));
      await tester.pump(const Duration(milliseconds: 1100));
      expect(scale(), closeTo(1.012, 0.0005));
      await tester.pump(const Duration(milliseconds: 1100));
      expect(scale(), closeTo(1, 0.0005));

      await tester.pumpRemixApp(_zone());
      await tester.pumpAndSettle();
      expect(scale(), 1);
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('under reduced motion the zone does not breathe', (
      tester,
    ) async {
      await tester.pumpRemixApp(_zone(dragging: true, reduceMotion: true));
      await tester.pump(const Duration(milliseconds: 1100));
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('compact folds the sheets and note and steps the corner to '
        '20px; dragging brings the sheets back', (tester) async {
      await tester.pumpRemixApp(_zone(compact: true));
      await tester.pumpAndSettle();
      final zone = _zoneRect(tester);
      final label = tester.getRect(find.text('Add files'));
      final hint = tester.getRect(
        find.text('Drop files here or choose from your device'),
      );
      expect(_surface(tester).radius, 20);
      expect(find.text(_note), findsNothing);
      expect(_sheetsBox, findsNothing);
      expect(label.top - zone.top, 16);
      expect(zone.bottom - hint.bottom, 16);

      await tester.pumpRemixApp(_zone(compact: true, dragging: true));
      await tester.pump(const Duration(milliseconds: 600));
      expect(_sheetsBox, findsOneWidget);
      expect(find.text(_note), findsNothing);
    });

    testWidgets('the corner springs between 24px and 20px', (tester) async {
      await tester.pumpRemixApp(_zone());
      await tester.pumpAndSettle();
      await tester.pumpRemixApp(_zone(compact: true));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      final during = _surface(tester).radius as double;
      expect(during, inExclusiveRange(20, 24));
      await tester.pumpAndSettle();
      expect(_surface(tester).radius, 20);
    });
  });

  group('FortalFileDropzone zone behaviour', () {
    testWidgets('the zone is one button named by the label and described by '
        'the description and note', (tester) async {
      final semantics = tester.ensureSemantics();
      var presses = 0;
      await tester.pumpRemixApp(_zone(onPressed: () => presses++));
      final node = tester.getSemantics(find.bySemanticsLabel('Add files'));
      expect(node.flagsCollection.isButton, isTrue);
      expect(node.hint, 'Drop files here or choose from your device\n$_note');

      await tester.tap(_surfaceFinder);
      expect(presses, 1);
      expect(tester.getSize(_surfaceFinder).height, greaterThan(24));
      semantics.dispose();
    });

    testWidgets('a disabled zone takes no press', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpRemixApp(_zone(enabled: false));
      final node = tester.getSemantics(find.bySemanticsLabel('Add files'));
      expect(node.getSemanticsData().hasAction(SemanticsAction.tap), isFalse);
      semantics.dispose();
    });

    testWidgets('keyboard focus rings the zone in focus 8, 2px outside', (
      tester,
    ) async {
      final previous = FocusManager.instance.highlightStrategy;
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTraditional;
      addTearDown(() => FocusManager.instance.highlightStrategy = previous);

      await tester.pumpRemixApp(_zone(), accent: .orla);
      await tester.pumpAndSettle();
      final zone = _zoneRect(tester);
      final origin = tester.getTopLeft(find.byKey(_boundary));
      final y = (zone.center.dy - origin.dy).round();
      final x = (zone.left - origin.dx).round() - 3;
      final page = (await _row(
        tester,
        await _capture(tester),
        y,
        x,
        x + 1,
      )).single;

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      final ring = (await _row(
        tester,
        await _capture(tester),
        y,
        x,
        x + 1,
      )).single;
      final focus8 = _token(tester, FortalTokens.focus8);

      final expected = Color.alphaBlend(focus8, page);
      expect(ring, isNot(page));
      expect(ring.r, closeTo(expected.r, 0.05));
      expect(ring.g, closeTo(expected.g, 0.05));
      expect(ring.b, closeTo(expected.b, 0.05));
    });
  });

  group('FortalFileDropzone error', () {
    testWidgets('a new error opens under the zone, is announced and shakes '
        'the zone', (tester) async {
      await tester.pumpRemixApp(_zone(), accent: .orla);
      await tester.pumpAndSettle();
      expect(tester.takeAnnouncements(), isEmpty);

      const message = 'You can add up to 5 files.';
      final semantics = tester.ensureSemantics();
      await tester.pumpRemixApp(_zone(error: message), accent: .orla);
      expect(tester.takeAnnouncements().single.message, message);
      expect(_semanticLabels(tester), contains(message));
      semantics.dispose();
      double shift() => tester
          .widget<Transform>(
            find
                .ancestor(of: _surfaceFinder, matching: find.byType(Transform))
                .at(1),
          )
          .transform
          .getTranslation()
          .x;

      await tester.pump();
      // Halfway through the first of six 70ms steps, eased out.
      await tester.pump(const Duration(milliseconds: 35));
      expect(shift(), closeTo(-7 * Curves.easeOut.transform(0.5), 0.3));
      await tester.pumpAndSettle();
      expect(shift(), 0);
      final text = tester.getRect(find.text(message));
      expect(text.top - _zoneRect(tester).bottom, 12);
      expect(
        _paragraph(tester, message).text.style!.color,
        _token(tester, FortalTokens.error9),
      );
      final icon = tester.widget<Icon>(find.byIcon(RemixIcons.warning));
      expect(icon.size, 14);
      expect(tester.getRect(find.byIcon(RemixIcons.warning)).top - text.top, 3);
    });

    testWidgets('under reduced motion an error does not shake', (tester) async {
      await tester.pumpRemixApp(_zone(reduceMotion: true));
      await tester.pumpRemixApp(_zone(error: 'No', reduceMotion: true));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 35));
      final shift = tester
          .widget<Transform>(
            find
                .ancestor(of: _surfaceFinder, matching: find.byType(Transform))
                .at(1),
          )
          .transform
          .getTranslation()
          .x;
      expect(shift, 0);
    });
  });

  group('FortalFileDropzone rows', () {
    testWidgets('a row: glyph, name, size and status in a 58px box', (
      tester,
    ) async {
      await tester.pumpRemixApp(
        _zone(files: const [_brief, _video], onRetry: (_) {}),
        accent: .orla,
      );
      await tester.pumpAndSettle();
      final row = tester.getRect(
        find
            .ancestor(
              of: find.text('brief.pdf'),
              matching: find.byType(AnimatedContainer),
            )
            .first,
      );
      expect(row.top - _zoneRect(tester).bottom, 4 + 8);
      expect(row.height, greaterThanOrEqualTo(58));
      expect(row.width, 420);
      final glyph = tester.getRect(find.byIcon(RemixIcons.file).first);
      expect(glyph.size, const Size.square(20));
      expect(glyph.center.dx - row.left, 1 + 9 + 20);
      expect(
        tester.getRect(find.text('brief.pdf')).left - row.left,
        1 + 9 + 40 + 12,
      );

      final name = _paragraph(tester, 'brief.pdf').text.style!;
      expect(name.fontSize, 13);
      expect(name.fontWeight, FontWeight.w500);
      final size = _paragraph(tester, '2.4 MB').text.style!;
      expect(size.fontSize, 12);
      expect(size.color, _token(tester, FortalTokens.gray10));

      final failedBox = tester.widget<AnimatedContainer>(
        find
            .ancestor(
              of: find.text('video.mov'),
              matching: find.byType(AnimatedContainer),
            )
            .first,
      );
      final edge = ((failedBox.decoration! as BoxDecoration).border! as Border)
          .top
          .color;
      expect(
        edge,
        Color.lerp(
          _token(tester, FortalTokens.gray7),
          _token(tester, FortalTokens.error9),
          0.26,
        ),
      );
      expect(
        _paragraph(tester, 'Connection lost').text.style!.color,
        _token(tester, FortalTokens.error9),
      );
    });

    testWidgets('Retry and Remove report their row and are named for it', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      final retried = <Object>[];
      final removed = <Object>[];
      await tester.pumpRemixApp(
        _zone(
          files: const [_video],
          onRetry: (file) => retried.add(file.id),
          onRemove: (file) => removed.add(file.id),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('Retry video.mov'), findsOneWidget);
      expect(find.bySemanticsLabel('Remove video.mov'), findsOneWidget);
      for (final label in ['Retry video.mov', 'Remove video.mov']) {
        expect(
          tester.getSize(find.bySemanticsLabel(label)).shortestSide,
          greaterThanOrEqualTo(24),
        );
      }
      await tester.tap(find.bySemanticsLabel('Retry video.mov'));
      await tester.tap(find.bySemanticsLabel('Remove video.mov'));
      expect(retried, ['d']);
      expect(removed, ['d']);
      semantics.dispose();
    });

    for (final (action, remove) in [
      ('Retry', true),
      ('Remove', true),
      ('Retry', false),
    ]) {
      testWidgets('releasing $action after upload starts and '
          '${remove ? 'the row exits' : 'the row stays'} does nothing', (
        tester,
      ) async {
        final calls = <String>[];
        Future<void> show(List<FortalDropzoneFile> files) =>
            tester.pumpRemixApp(
              _zone(
                files: files,
                onRetry: (_) => calls.add('Retry'),
                onRemove: (_) => calls.add('Remove'),
              ),
            );

        await show(const [_video]);
        await tester.pumpAndSettle();
        final press = await tester.startGesture(
          tester.getCenter(find.bySemanticsLabel('$action video.mov')),
        );
        await show([
          FortalDropzoneFile(
            id: _video.id,
            name: _video.name,
            size: _video.size,
            status: .uploading,
          ),
        ]);
        if (remove) await show(const []);
        await tester.pump(const Duration(milliseconds: 16));
        expect(find.byIcon(RemixIcons.refresh), findsOneWidget);
        await press.up();
        await tester.pumpAndSettle();
        expect(calls, isEmpty);
      });
    }

    testWidgets('Retry shows only for a retryable failure with onRetry', (
      tester,
    ) async {
      await tester.pumpRemixApp(_zone(files: const [_video]));
      await tester.pumpAndSettle();
      expect(find.text('Retry'), findsNothing);

      await tester.pumpRemixApp(
        _zone(
          files: const [
            FortalDropzoneFile(
              id: 'd',
              name: 'video.mov',
              size: '48 MB',
              status: .failed,
              retryable: false,
            ),
          ],
          onRetry: (_) {},
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Retry'), findsNothing);
      expect(find.text('Upload failed'), findsOneWidget);
    });

    testWidgets('an upload shows a 4px accent bar and counts with it on one '
        'spring', (tester) async {
      await tester.pumpRemixApp(_zone(files: const [_photo]), accent: .orla);
      await tester.pumpAndSettle();
      expect(find.text('Uploading 40%'), findsOneWidget);
      final bar = tester.widget<FortalProgress>(find.byType(FortalProgress));
      expect(bar.value, 0.4);
      expect(bar.semanticsLabel, 'Uploading photo.png');
      expect(tester.getSize(find.byType(FortalProgress)).height, 4);

      await tester.pumpRemixApp(
        _zone(
          files: const [
            FortalDropzoneFile(
              id: 'b',
              name: 'photo.png',
              size: '820 KB',
              status: .uploading,
              progress: 0.8,
            ),
          ],
        ),
        accent: .orla,
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      final value = tester
          .widget<FortalProgress>(find.byType(FortalProgress))
          .value;
      // The smooth spring is 52% of the way after 100ms.
      expect(value, closeTo(0.4 + 0.4 * 0.52, 0.02));
      expect(find.text('Uploading ${(value * 100).round()}%'), findsOneWidget);
    });

    testWidgets('a finished upload fills the bar, then reads Uploaded with a '
        'drawn check, and is announced', (tester) async {
      await tester.pumpRemixApp(_zone(files: const [_photo]));
      await tester.pumpAndSettle();
      expect(tester.takeAnnouncements(), isEmpty);
      await tester.pumpRemixApp(_zone(files: const [_photoDone]));
      expect(tester.takeAnnouncements().single.message, 'photo.png uploaded');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.text('Uploaded'), findsNothing);
      await tester.pumpAndSettle();
      expect(find.text('Uploaded'), findsOneWidget);
      expect(find.byType(FortalProgress), findsNothing);
    });

    testWidgets('under reduced motion Uploaded shows at once', (tester) async {
      await tester.pumpRemixApp(
        _zone(files: const [_photo], reduceMotion: true),
      );
      await tester.pumpAndSettle();
      await tester.pumpRemixApp(
        _zone(files: const [_notes], reduceMotion: true),
      );
      await tester.pump();
      expect(find.text('Uploaded'), findsOneWidget);
    });

    testWidgets('a failure is announced with its reason and shakes the row', (
      tester,
    ) async {
      await tester.pumpRemixApp(_zone(files: const [_photo]));
      await tester.pumpAndSettle();
      await tester.pumpRemixApp(
        _zone(
          files: const [
            FortalDropzoneFile(
              id: 'b',
              name: 'photo.png',
              size: '820 KB',
              status: .failed,
              error: 'Too large',
            ),
          ],
        ),
      );
      expect(
        tester.takeAnnouncements().single.message,
        'photo.png failed. Too large',
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 35));
      final shift = tester
          .widget<Transform>(
            find
                .ancestor(
                  of: find.text('photo.png'),
                  matching: find.byType(Transform),
                )
                .first,
          )
          .transform
          .getTranslation()
          .x;
      expect(shift, closeTo(-7 * Curves.easeOut.transform(0.5), 0.3));
      await tester.pumpAndSettle();
    });

    testWidgets('a new row is readable on its first frame and opens from '
        'nothing; the next one follows 56ms later', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpRemixApp(_zone());
      await tester.pumpAndSettle();
      await tester.pumpRemixApp(_zone(files: const [_brief, _photo]));

      expect(_semanticLabels(tester), contains('brief.pdf'));
      expect(_semanticLabels(tester), contains('photo.png'));
      double height(String name) => tester
          .getSize(
            find
                .ancestor(
                  of: find.text(name),
                  matching: find.byType(FortalSizeMorph),
                )
                .last,
          )
          .height;
      expect(height('brief.pdf'), 0);

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 56));
      final first = height('brief.pdf');
      expect(first, greaterThan(0));
      expect(height('photo.png'), lessThan(first));
      await tester.pumpAndSettle();
      expect(height('brief.pdf'), greaterThanOrEqualTo(58 + 8));
      semantics.dispose();
    });

    testWidgets('a removed row leaves the semantics tree at once and the '
        'list after it folds', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpRemixApp(_zone(files: const [_brief, _video]));
      await tester.pumpAndSettle();
      await tester.pumpRemixApp(_zone(files: const [_video]));
      await tester.pump();

      expect(_semanticLabels(tester), isNot(contains('brief.pdf')));
      expect(find.text('brief.pdf'), findsOneWidget);
      await tester.pumpAndSettle();
      expect(find.text('brief.pdf'), findsNothing);
      semantics.dispose();
    });

    testWidgets('removing the dropzone mid-change leaves nothing running or '
        'pending', (tester) async {
      await tester.pumpRemixApp(
        _zone(dragging: true, files: const [_brief, _photo]),
      );
      await tester.pumpRemixApp(
        _zone(dragging: true, error: 'No', files: const [_photo]),
      );
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pumpRemixApp(const SizedBox());

      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('under 440px Retry keeps only its icon; under 300px the '
        'glyph steps aside', (tester) async {
      await tester.pumpRemixApp(
        _zone(width: 400, files: const [_video], onRetry: (_) {}),
      );
      await tester.pumpAndSettle();
      expect(find.text('Retry'), findsNothing);
      expect(find.byIcon(RemixIcons.refresh), findsOneWidget);
      expect(find.byIcon(RemixIcons.file), findsOneWidget);

      await tester.pumpRemixApp(
        _zone(width: 280, files: const [_video], onRetry: (_) {}),
      );
      await tester.pumpAndSettle();
      expect(find.byIcon(RemixIcons.file), findsNothing);
      final row = tester.getRect(
        find
            .ancestor(
              of: find.text('video.mov'),
              matching: find.byType(AnimatedContainer),
            )
            .first,
      );
      expect(tester.getRect(find.text('video.mov')).left - row.left, 1 + 14);
    });

    testWidgets('rows mirror in right-to-left text', (tester) async {
      await tester.pumpRemixApp(
        _zone(files: const [_brief]),
        textDirection: TextDirection.rtl,
      );
      await tester.pumpAndSettle();
      final row = tester.getRect(
        find
            .ancestor(
              of: find.text('brief.pdf'),
              matching: find.byType(AnimatedContainer),
            )
            .first,
      );
      expect(
        row.right - tester.getRect(find.byIcon(RemixIcons.file)).center.dx,
        1 + 9 + 20,
      );
      expect(
        tester.getRect(find.byIcon(RemixIcons.close)).center.dx,
        lessThan(row.center.dx),
      );
    });

    testWidgets('the list sits inside the zone, 12px in, when asked', (
      tester,
    ) async {
      await tester.pumpRemixApp(
        _zone(files: const [_brief], listPlacement: .inside),
      );
      await tester.pumpAndSettle();
      final zone = _zoneRect(tester);
      final row = tester.getRect(
        find
            .ancestor(
              of: find.text('brief.pdf'),
              matching: find.byType(AnimatedContainer),
            )
            .first,
      );
      expect(row.left - zone.left, 12);
      expect(zone.right - row.right, 12);
      expect(zone.bottom - row.bottom, 12);
      expect(
        tester.getRect(find.text(_note)).bottom,
        lessThan(row.top - 26 + 1),
      );
    });
  });

  group('FortalFileDropzone announcements', () {
    Future<List<String>> change(
      WidgetTester tester, {
      required List<FortalDropzoneFile> from,
      required List<FortalDropzoneFile> to,
      String? error,
    }) async {
      await tester.pumpRemixApp(_zone(files: from));
      await tester.pumpAndSettle();
      expect(tester.takeAnnouncements(), isEmpty, reason: 'first build');
      await tester.pumpRemixApp(_zone(files: to, error: error));
      final said = [
        for (final announcement in tester.takeAnnouncements())
          announcement.message,
      ];
      await tester.pumpAndSettle();
      expect(tester.takeAnnouncements(), isEmpty, reason: 'said once');

      return said;
    }

    testWidgets('a file added is announced once', (tester) async {
      expect(await change(tester, from: const [], to: const [_brief]), [
        'brief.pdf added',
      ]);
    });

    testWidgets('a file that arrives failed is announced as failed', (
      tester,
    ) async {
      expect(
        await change(tester, from: const [_brief], to: const [_brief, _video]),
        ['video.mov failed. Connection lost'],
      );
    });

    testWidgets('a file removed is announced once', (tester) async {
      expect(
        await change(tester, from: const [_brief, _notes], to: const [_notes]),
        ['brief.pdf removed'],
      );
    });

    testWidgets('a failure that arrives with a new error is announced once, '
        'by its file', (tester) async {
      const refused = FortalDropzoneFile(
        id: 'b',
        name: 'photo.png',
        size: '820 KB',
        status: .failed,
        error: 'too big',
      );
      expect(
        await change(
          tester,
          from: const [_photo],
          to: const [refused],
          error: 'Too big',
        ),
        ['photo.png failed. too big'],
      );
      expect(find.text('Too big'), findsOneWidget);
    });

    testWidgets('a failure and a different new error are each announced '
        'once', (tester) async {
      expect(
        await change(
          tester,
          from: const [_brief],
          to: const [_brief, _video],
          error: 'Only 5 files allowed',
        ),
        ['video.mov failed. Connection lost', 'Only 5 files allowed'],
      );
    });

    testWidgets('two failures arriving with an error that repeats the second '
        'one are each announced once, by their files', (tester) async {
      const lost = FortalDropzoneFile(
        id: 'b',
        name: 'photo.png',
        size: '820 KB',
        status: .failed,
        error: 'Connection lost',
      );
      const refused = FortalDropzoneFile(
        id: 'c',
        name: 'scan.tiff',
        size: '48 MB',
        status: .failed,
        error: 'Too big',
      );
      expect(
        await change(
          tester,
          from: const [_brief],
          to: const [_brief, lost, refused],
          error: 'too big',
        ),
        ['photo.png failed. Connection lost', 'scan.tiff failed. Too big'],
      );
    });

    testWidgets('a list edited in place is still announced', (tester) async {
      final files = [_brief];
      await tester.pumpRemixApp(_zone(files: files));
      await tester.pumpAndSettle();
      files.add(_notes);
      await tester.pumpRemixApp(_zone(files: files));
      expect(tester.takeAnnouncements().single.message, 'notes.txt added');
      await tester.pumpAndSettle();
    });
  });

  group('FortalFileDropzone focus', () {
    bool holdsFocus(String label) {
      final at = FocusManager.instance.primaryFocus?.context;
      final focused = find.byElementPredicate((element) => element == at);
      final named = find.bySemanticsLabel(label);

      return find
              .descendant(of: named, matching: focused)
              .evaluate()
              .isNotEmpty ||
          find.ancestor(of: named, matching: focused).evaluate().isNotEmpty;
    }

    for (final width in [400.0, 540.0]) {
      testWidgets('Tab skips both actions on a folding row at ${width}px', (
        tester,
      ) async {
        final retried = <Object>[];
        final removed = <Object>[];
        Future<void> show(List<FortalDropzoneFile> files) =>
            tester.pumpRemixApp(
              _zone(
                width: width,
                files: files,
                onRetry: (file) => retried.add(file.id),
                onRemove: (file) => removed.add(file.id),
              ),
            );
        Future<void> tab() async {
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pump();
        }

        await show(const [_video, _brief]);
        await tester.pumpAndSettle();
        await tab();
        await tab();
        expect(holdsFocus('Retry video.mov'), isTrue);
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pumpAndSettle();
        expect(retried, ['d']);

        await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
        await tab();
        await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
        expect(holdsFocus('Add files'), isTrue);
        await show(const [_brief]);
        await tester.pump(const Duration(milliseconds: 16));
        expect(find.text('video.mov'), findsOneWidget);
        await tab();
        expect(holdsFocus('Remove brief.pdf'), isTrue);
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pumpAndSettle();
        expect(retried, ['d']);
        expect(removed, ['a']);
      });
    }

    testWidgets('removing the focused row moves focus to the next row, then '
        'the previous one, then the zone', (tester) async {
      final semantics = tester.ensureSemantics();
      Future<void> show(List<FortalDropzoneFile> files) async {
        await tester.pumpRemixApp(_zone(files: files, onRemove: (_) {}));
        await tester.pump();
      }

      await show(const [_brief, _photo, _notes]);
      await tester.pumpAndSettle();
      for (var presses = 0; presses < 8; presses++) {
        if (holdsFocus('Remove photo.png')) break;
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
      }
      expect(holdsFocus('Remove photo.png'), isTrue);

      await show(const [_brief, _notes]);
      expect(holdsFocus('Remove notes.txt'), isTrue);
      await tester.pumpAndSettle();
      expect(holdsFocus('Remove notes.txt'), isTrue);

      await show(const [_brief]);
      expect(holdsFocus('Remove brief.pdf'), isTrue);

      await show(const []);
      expect(holdsFocus('Add files'), isTrue);
      await tester.pumpAndSettle();
      expect(holdsFocus('Add files'), isTrue);
      semantics.dispose();
    });

    testWidgets('removing a row leaves focus alone when it is elsewhere', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpRemixApp(
        _zone(files: const [_brief, _notes], onRemove: (_) {}),
      );
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(holdsFocus('Add files'), isTrue);

      await tester.pumpRemixApp(_zone(files: const [_notes], onRemove: (_) {}));
      await tester.pumpAndSettle();
      expect(holdsFocus('Add files'), isTrue);
      semantics.dispose();
    });
  });

  group('FortalFileDropzone high contrast', () {
    for (final mode in [FortalThemeMode.light, FortalThemeMode.dark]) {
      testWidgets('theme high contrast lifts the edge to 3:1 and holds the '
          'text at 4.5:1 in ${mode.name}', (tester) async {
        Future<void> pump({required bool highContrast}) async {
          await tester.pumpRemixApp(
            _zone(files: const [_brief, _video], error: 'Too many files'),
            accent: .orla,
            mode: mode,
            highContrast: highContrast,
          );
          await tester.pumpAndSettle();
        }

        await pump(highContrast: false);
        final fill = _surface(tester).fill as Color;
        if (mode == .light) {
          expect(
            contrastRatio(_surface(tester).edge as Color, fill),
            lessThan(3),
          );
          expect(
            contrastRatio(_paragraph(tester, _note).text.style!.color!, fill),
            lessThan(4.5),
          );
        }

        await pump(highContrast: true);
        expect(
          contrastRatio(_surface(tester).edge as Color, fill),
          greaterThanOrEqualTo(3),
        );
        for (final text in [
          'Add files',
          'Drop files here or choose from your device',
          _note,
          'Too many files',
          '2.4 MB',
          'Connection lost',
        ]) {
          expect(
            contrastRatio(_paragraph(tester, text).text.style!.color!, fill),
            greaterThanOrEqualTo(4.5),
            reason: text,
          );
        }
      });
    }
  });
}
