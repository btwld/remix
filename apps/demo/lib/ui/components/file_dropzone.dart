import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:remix/remix.dart';
import 'package:remix_ui_icons/remix_ui_icons.dart';

import '../motion/motion.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'icon_button.dart';
import 'progress.dart';
import 'typography.dart';

/// Where a [FortalDropzoneFile] stands.
enum FortalDropzoneFileStatus {
  /// A plain selection, with no upload.
  none,
  uploading,
  uploaded,
  failed,
}

/// One row of a [FortalFileDropzone]'s list. The app owns the file; this is
/// what the row shows.
@immutable
class FortalDropzoneFile {
  const FortalDropzoneFile({
    required this.id,
    required this.name,
    required this.size,
    this.status = .none,
    this.progress = 0,
    this.error,
    this.retryable = true,
  }) : assert(progress >= 0 && progress <= 1);

  /// Stays the same for the life of the row.
  final Object id;
  final String name;

  /// The size as the app formats it, such as `2.4 MB`.
  final String size;

  final FortalDropzoneFileStatus status;

  /// Upload progress from 0 to 1, read while [status] is uploading.
  final double progress;

  /// Why the upload failed, read while [status] is failed.
  final String? error;

  /// Whether a failed row offers Retry.
  final bool retryable;
}

/// Where a [FortalFileDropzone] lists its files.
enum FortalDropzoneListPlacement { below, inside }

/// The words a [FortalFileDropzone] shows and announces.
@immutable
class FortalFileDropzoneMessages {
  const FortalFileDropzoneMessages({
    this.uploading = 'Uploading',
    this.uploaded = 'Uploaded',
    this.failed = 'Upload failed',
    this.retry = 'Retry',
    this.remove = 'Remove',
    this.announceAdded = _announceAdded,
    this.announceRemoved = _announceRemoved,
    this.announceUploaded = _announceUploaded,
    this.announceFailed = _announceFailed,
  });

  /// Before the percentage while a file uploads.
  final String uploading;
  final String uploaded;

  /// The reason shown when a failed file has no error of its own.
  final String failed;

  /// The Retry button's label; its accessible name adds the file name.
  final String retry;

  /// The Remove button's accessible name, before the file name.
  final String remove;

  final String Function(String name) announceAdded;
  final String Function(String name) announceRemoved;
  final String Function(String name) announceUploaded;
  final String Function(String name, String reason) announceFailed;
}

String _announceAdded(String name) => '$name added';
String _announceRemoved(String name) => '$name removed';
String _announceUploaded(String name) => '$name uploaded';
String _announceFailed(String name, String reason) => '$name failed. $reason';

/// A file drop target the app drives: the zone, its prompt and a file list.
///
/// The zone is one button. [onPressed] runs when it is pressed; open the
/// file picker there. Flutter has no file drop of its own, so the app wires
/// its drop plugin and sets [dragging] while files are over the zone, and
/// lists the files it took in [files]. Validation, uploads and retries are
/// the app's: [onRetry] and [onRemove] report the row's button, [error]
/// shows a message under the zone and shakes it.
///
/// The zone is a 24px-cornered surface in a 1px dashed edge, fitted so every
/// dash is the same length. Three paper sheets sit over the [label], the
/// [description] and an optional [note]. Under the pointer the zone takes
/// the muted fill and the sheets fan out. While [dragging] the dashes close
/// into one accent-tinted line, the sheets spread wider, the label turns to
/// [dropLabel] and the zone breathes. [compact] folds the sheets and the
/// note away and steps the corner down to 20px.
///
/// Each row shows a type glyph, the name, the size and the status; an upload
/// shows a 4px bar and a counted percentage on one spring, a finished upload
/// draws a check, and a failure shows its reason, shakes and offers Retry.
/// Rows drop in one after another and fold away when removed. Under 440px
/// Retry keeps only its icon; under 300px the glyph steps aside.
///
/// Each status change is announced once: a file added, removed, uploaded or
/// failed, and a new [error]. A failure that arrives with a new [error] is
/// announced by its file alone, since the row already says why. When the row
/// holding keyboard focus is removed, focus moves to the nearest control
/// that stays: a neighbouring row, or the zone. Under reduced motion changes
/// fade or jump, and nothing shakes or breathes.
///
/// ```dart
/// FortalFileDropzone(
///   onPressed: pickFiles,
///   dragging: isDragging,
///   files: [
///     for (final upload in uploads)
///       FortalDropzoneFile(
///         id: upload.id,
///         name: upload.name,
///         size: formatSize(upload.bytes),
///         status: upload.status,
///         progress: upload.progress,
///       ),
///   ],
///   onRemove: (file) => cancel(file.id),
/// )
/// ```
class FortalFileDropzone extends StatelessWidget {
  const FortalFileDropzone({
    super.key,
    required this.onPressed,
    this.label = 'Add files',
    this.description = 'Drop files here or choose from your device',
    this.note,
    this.dropLabel = 'Drop to add files',
    this.dragging = false,
    this.dragPosition,
    this.compact = false,
    this.error,
    this.files = const [],
    this.listPlacement = .below,
    this.onRetry,
    this.onRemove,
    this.messages = const FortalFileDropzoneMessages(),
  });

  /// Runs when the zone is pressed. Null disables the zone.
  final VoidCallback? onPressed;

  final String label;
  final String description;

  /// A small line under the description, such as the accepted types.
  final String? note;

  /// The label while [dragging].
  final String dropLabel;

  /// Whether files are over the zone.
  final bool dragging;

  /// Where the dragged files are, as a fraction of the zone's width and
  /// height. While [dragging], a faint wash and a brighter stretch of the
  /// edge sit under that point. Left null, neither shows.
  final Offset? dragPosition;

  /// Folds the sheets and the note away, for a list that needs the room.
  /// The sheets come back while [dragging].
  final bool compact;

  /// A message under the zone, such as why files were refused.
  final String? error;

  final List<FortalDropzoneFile> files;
  final FortalDropzoneListPlacement listPlacement;
  final ValueChanged<FortalDropzoneFile>? onRetry;
  final ValueChanged<FortalDropzoneFile>? onRemove;
  final FortalFileDropzoneMessages messages;

  @override
  Widget build(BuildContext context) => RemixReducedMotionBuilder(
    builder: (context, reduceMotion) {
      final inside = listPlacement == .inside;
      final list = _FileList(
        files: files,
        inside: inside,
        reduceMotion: reduceMotion,
        onRetry: onRetry,
        onRemove: onRemove,
        messages: messages,
      );

      return _Announcements(
        files: files,
        error: error,
        messages: messages,
        child: Column(
          crossAxisAlignment: .stretch,
          mainAxisSize: .min,
          children: [
            _Zone(
              onPressed: onPressed,
              label: label,
              description: description,
              note: note,
              dropLabel: dropLabel,
              dragging: dragging,
              dragPosition: dragPosition,
              compact: compact,
              error: error,
              rowsInside: inside && files.isNotEmpty,
              reduceMotion: reduceMotion,
              list: inside ? list : null,
            ),
            _ErrorRow(text: error, reduceMotion: reduceMotion),
            if (!inside) list,
          ],
        ),
      );
    },
  );
}

/// Announces what changed between two builds of the dropzone.
class _Announcements extends StatefulWidget {
  const _Announcements({
    required this.files,
    required this.error,
    required this.messages,
    required this.child,
  });

  final List<FortalDropzoneFile> files;
  final String? error;
  final FortalFileDropzoneMessages messages;
  final Widget child;

  @override
  State<_Announcements> createState() => _AnnouncementsState();
}

class _AnnouncementsState extends State<_Announcements> {
  // A copy, so an app that edits its list in place is still heard.
  late List<FortalDropzoneFile> _files;

  @override
  void initState() {
    super.initState();
    _files = List.of(widget.files);
  }

  @override
  void didUpdateWidget(_Announcements old) {
    super.didUpdateWidget(old);
    final lines = _statusChanges(_files, old.error, widget);
    _files = List.of(widget.files);
    for (final line in lines) {
      unawaited(
        SemanticsService.sendAnnouncement(
          View.of(context),
          line,
          Directionality.of(context),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// One line per change a sighted user sees since [files] and [error].
List<String> _statusChanges(
  List<FortalDropzoneFile> files,
  String? error,
  _Announcements now,
) {
  final messages = now.messages;
  final before = {for (final file in files) file.id: file};
  final kept = {for (final file in now.files) file.id};
  final lines = <String>[];
  final failedReasons = <String>{};
  for (final file in now.files) {
    final was = before[file.id];
    if (was?.status == file.status) continue;
    if (file.status == .failed) {
      final reason = _reason(file, messages);
      failedReasons.add(reason.toLowerCase());
      lines.add(messages.announceFailed(file.name, reason));
    } else if (was == null) {
      lines.add(messages.announceAdded(file.name));
    } else if (file.status == .uploaded) {
      lines.add(messages.announceUploaded(file.name));
    }
  }
  for (final file in files) {
    if (!kept.contains(file.id)) {
      lines.add(messages.announceRemoved(file.name));
    }
  }
  final shown = now.error;
  // A zone error that repeats a failed file's reason was just said with it.
  if (shown != null &&
      shown.isNotEmpty &&
      shown != error &&
      !failedReasons.contains(shown.toLowerCase())) {
    lines.add(shown);
  }

  return lines;
}

String _reason(FortalDropzoneFile file, FortalFileDropzoneMessages messages) {
  final error = file.error;

  return error == null || error.isEmpty ? messages.failed : error;
}

typedef _Look = ({Color fill, Color edge, double closed});

class _Zone extends StatefulWidget {
  const _Zone({
    required this.onPressed,
    required this.label,
    required this.description,
    required this.note,
    required this.dropLabel,
    required this.dragging,
    required this.dragPosition,
    required this.compact,
    required this.error,
    required this.rowsInside,
    required this.reduceMotion,
    required this.list,
  });

  final VoidCallback? onPressed;
  final String label;
  final String description;
  final String? note;
  final String dropLabel;
  final bool dragging;
  final Offset? dragPosition;
  final bool compact;
  final String? error;
  final bool rowsInside;
  final bool reduceMotion;
  final Widget? list;

  @override
  State<_Zone> createState() => _ZoneState();
}

class _ZoneState extends State<_Zone> with TickerProviderStateMixin {
  late final _breathe = AnimationController(
    vsync: this,
    duration: _breathePeriod,
  );
  late final _shake = AnimationController(vsync: this, duration: _shakeLength);
  bool _hovered = false;
  bool _pressed = false;

  /// The last drag position, so the light fades out where it was.
  Offset? _pointer;

  bool get _enabled => widget.onPressed != null;

  @override
  void initState() {
    super.initState();
    _pointer = widget.dragPosition;
    _syncBreathe();
  }

  @override
  void didUpdateWidget(_Zone old) {
    super.didUpdateWidget(old);
    _pointer = widget.dragPosition ?? _pointer;
    _syncBreathe();
    final error = widget.error;
    if (error != null && error.isNotEmpty && error != old.error) {
      if (!widget.reduceMotion) _shake.forward(from: 0);
    }
  }

  void _syncBreathe() {
    final on = widget.dragging && !widget.reduceMotion;
    if (on && !_breathe.isAnimating) {
      unawaited(_breathe.repeat());
    } else if (!on && _breathe.isAnimating) {
      _breathe
        ..stop()
        ..value = 0;
    }
  }

  @override
  void dispose() {
    _breathe.dispose();
    _shake.dispose();
    super.dispose();
  }

  void _setHovered(bool value) {
    if (_hovered != value) setState(() => _hovered = value);
  }

  void _setPressed(bool value) {
    if (_pressed != value) setState(() => _pressed = value);
  }

  _Look _look(BuildContext context) {
    final highContrast = FortalTheme.maybeOf(context)?.highContrast ?? false;
    final surface = FortalTokens.gray2.resolve(context);
    final muted = FortalTokens.gray3.resolve(context);
    final accent = FortalTokens.accent9.resolve(context);
    if (widget.dragging) {
      return (
        fill: Color.lerp(surface, accent, _dragFillShare)!,
        edge: highContrast
            ? FortalTokens.accent11.resolve(context)
            : Color.lerp(
                FortalTokens.gray7.resolve(context),
                accent,
                _dragEdgeShare,
              )!,
        closed: 1,
      );
    }
    final active = _enabled && (_hovered || _pressed);

    return (
      fill: active ? muted : surface,
      edge: (highContrast || active ? FortalTokens.gray10 : FortalTokens.gray8)
          .resolve(context),
      closed: 0,
    );
  }

  @override
  Widget build(BuildContext context) {
    final reduce = widget.reduceMotion;
    final look = _look(context);
    final radius = widget.compact ? _compactRadius : _radius;
    final fan = widget.dragging
        ? _Fan.dragging
        : _enabled && _hovered
        ? _Fan.hovered
        : _Fan.rest;
    final top = widget.compact ? _compactTop : _top;
    final bottom = switch ((widget.compact, widget.rowsInside)) {
      (true, true) => _compactBottomInside,
      (true, false) => _compactBottom,
      (false, true) => _bottomInside,
      (false, false) => _bottom,
    };
    Duration motion(Duration duration) => reduce ? Duration.zero : duration;

    final prompt = _Prompt(
      label: widget.dragging ? widget.dropLabel : widget.label,
      description: widget.description,
      note: widget.note,
      showSheets: !widget.compact || widget.dragging,
      showNote: !widget.compact,
      fan: fan,
      dragging: widget.dragging,
      reduceMotion: reduce,
    );

    final trigger = MouseRegion(
      onEnter: (_) => _setHovered(true),
      onExit: (_) => _setHovered(false),
      child: Listener(
        onPointerDown: (_) => _setPressed(true),
        onPointerUp: (_) => _setPressed(false),
        onPointerCancel: (_) => _setPressed(false),
        child: RemixButton(
          label: widget.label,
          semanticHint: widget.compact || widget.note == null
              ? widget.description
              : '${widget.description}\n${widget.note}',
          onPressed: widget.onPressed,
          style: ButtonStyler()
              .mainAxisSize(.max)
              .borderRadius(.all(Radius.circular(radius)))
              .onFocusVisible(.containerEffects(fortalFocusOutline())),
          textBuilder: (context, _, _) => SizedBox(
            width: double.infinity,
            child: TweenAnimationBuilder<EdgeInsets>(
              tween: EdgeInsetsTween(
                end: EdgeInsets.fromLTRB(_side, top, _side, bottom),
              ),
              duration: motion(FortalSpringCurve.smooth.duration),
              curve: FortalSpringCurve.smooth,
              builder: (context, padding, child) =>
                  Padding(padding: padding, child: child),
              child: prompt,
            ),
          ),
        ),
      ),
    );

    final list = widget.list;
    final body = Column(
      crossAxisAlignment: .stretch,
      mainAxisSize: .min,
      children: [trigger, ?list],
    );

    return AnimatedBuilder(
      animation: Listenable.merge([_breathe, _shake]),
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: radius),
        duration: motion(FortalSpringCurve.css.duration),
        curve: FortalSpringCurve.css,
        builder: (context, corner, child) => TweenAnimationBuilder<_Look>(
          tween: _LookTween(end: look),
          duration: motion(FortalMotion.standard),
          curve: FortalMotion.easeStandard,
          builder: (context, look, child) => CustomPaint(
            key: const Key('fortal-dropzone-surface'),
            painter: _SurfacePainter(
              fill: look.fill,
              edge: look.edge,
              closed: look.closed,
              radius: corner,
              pointer: _pointer,
              light: FortalTokens.accent9.resolve(context),
            ),
            child: child,
          ),
          child: child,
        ),
        child: body,
      ),
      builder: (context, child) => Transform.translate(
        offset: Offset(_shakeOffset(_shake.value), 0),
        child: Transform.scale(
          scale: 1 + _breatheGrowth * _breatheShape(_breathe.value),
          child: child,
        ),
      ),
    );
  }
}

class _LookTween extends Tween<_Look> {
  _LookTween({super.end});

  @override
  _Look lerp(double t) {
    final from = begin ?? end!;
    final to = end!;

    return (
      fill: Color.lerp(from.fill, to.fill, t)!,
      edge: Color.lerp(from.edge, to.edge, t)!,
      closed: from.closed + (to.closed - from.closed) * t,
    );
  }
}

/// The zone's fill and its 1px edge, half a pixel in from each side. The
/// edge's length is fitted to the perimeter so every dash is the same:
/// [closed] 0 draws 3.5px dashes in 7px periods, 1 a solid line.
///
/// With a [pointer], [closed] also fades in a 260px wash of the accent at 6%
/// inside the zone and a 180px light of the accent on a 1.5px ring at its
/// edge, both centred on the pointer and clear from 70% of their radius.
class _SurfacePainter extends CustomPainter {
  const _SurfacePainter({
    required this.fill,
    required this.edge,
    required this.closed,
    required this.radius,
    required this.pointer,
    required this.light,
  });

  final Color fill;
  final Color edge;
  final double closed;
  final double radius;
  final Offset? pointer;
  final Color light;

  Paint _glow(Offset center, double radius, Color color) => Paint()
    ..shader = RadialGradient(
      colors: [color, color.withValues(alpha: 0)],
      stops: const [0, _lightStop],
    ).createShader(Rect.fromCircle(center: center, radius: radius));

  @override
  void paint(Canvas canvas, Size size) {
    final box = Offset.zero & size;
    final outer = RRect.fromRectAndRadius(box, Radius.circular(radius));
    canvas.drawRRect(outer, Paint()..color = fill);
    final pointer = this.pointer;
    final center = pointer == null || closed == 0
        ? null
        : Offset(pointer.dx * size.width, pointer.dy * size.height);
    if (center != null) {
      canvas.drawRRect(
        outer,
        _glow(
          center,
          _washRadius,
          light.withValues(alpha: light.a * _washShare * closed),
        ),
      );
    }
    final inner = box.deflate(_edgeWidth / 2);
    final corner = math.max(
      0.0,
      math.min(radius - _edgeWidth / 2, inner.shortestSide / 2),
    );
    final path = Path()
      ..addRRect(RRect.fromRectAndRadius(inner, Radius.circular(corner)));
    canvas.drawPath(
      closed >= 1 ? path : dashed(path, closed),
      Paint()
        ..color = edge
        ..style = PaintingStyle.stroke
        ..strokeWidth = _edgeWidth,
    );
    if (center != null) {
      canvas.drawDRRect(
        outer,
        outer.deflate(_ringWidth),
        _glow(center, _ringRadius, light.withValues(alpha: light.a * closed)),
      );
    }
  }

  /// [path] cut into equal dashes, each [closed] of the way from half its
  /// period to all of it and growing toward both ends.
  static Path dashed(Path path, double closed) {
    final out = Path();
    for (final metric in path.computeMetrics()) {
      final length = metric.length;
      final count = math.max(8, (length / _dashPeriod).round());
      final period = length / count;
      final dash = period * (0.5 + 0.5 * closed);
      final lead = period * 0.25 * closed;
      for (var i = 0; i < count; i++) {
        final start = i * period - lead;
        final end = start + dash;
        if (start < 0) {
          out.addPath(metric.extractPath(length + start, length), Offset.zero);
          out.addPath(metric.extractPath(0, end), Offset.zero);
        } else {
          out.addPath(
            metric.extractPath(start, math.min(end, length)),
            Offset.zero,
          );
        }
      }
    }

    return out;
  }

  @override
  bool shouldRepaint(_SurfacePainter old) =>
      old.fill != fill ||
      old.edge != edge ||
      old.closed != closed ||
      old.radius != radius ||
      old.pointer != pointer ||
      old.light != light;
}

/// A decaying side-to-side shake: 0, -7, 6, -4, 3, -1.5, 0 px, each step
/// easing out.
double _shakeOffset(double t) {
  if (t <= 0 || t >= 1) return 0;
  final steps = _shakeKeys.length - 1;
  final at = t * steps;
  final index = at.floor();

  return _shakeKeys[index] +
      (_shakeKeys[index + 1] - _shakeKeys[index]) *
          Curves.easeOut.transform(at - index);
}

/// Up and back over one breath, easing in and out each way.
double _breatheShape(double t) =>
    FortalMotion.easeInOut.transform(t < 0.5 ? t * 2 : (1 - t) * 2);

/// One sheet's rotation (radians) and offset.
typedef _Pose = ({double turn, Offset offset});

/// Where the back, side and front sheets sit.
@immutable
class _Fan {
  const _Fan(this.back, this.side, this.front);

  static const rest = _Fan(
    (turn: -10 * _degree, offset: Offset(-9, 2)),
    (turn: 10 * _degree, offset: Offset(9, 2)),
    (turn: 0, offset: Offset.zero),
  );
  static const hovered = _Fan(
    (turn: -15 * _degree, offset: Offset(-13, 2)),
    (turn: 15 * _degree, offset: Offset(13, 2)),
    (turn: 0, offset: Offset(0, -2)),
  );
  static const dragging = _Fan(
    (turn: -22 * _degree, offset: Offset(-20, -2)),
    (turn: 22 * _degree, offset: Offset(20, -2)),
    (turn: 0, offset: Offset(0, -8)),
  );

  final _Pose back;
  final _Pose side;
  final _Pose front;

  static _Pose _lerpPose(_Pose a, _Pose b, double t) => (
    turn: a.turn + (b.turn - a.turn) * t,
    offset: Offset.lerp(a.offset, b.offset, t)!,
  );

  _Fan lerpTo(_Fan other, double t) => _Fan(
    _lerpPose(back, other.back, t),
    _lerpPose(side, other.side, t),
    _lerpPose(front, other.front, t),
  );
}

class _FanTween extends Tween<_Fan> {
  _FanTween({super.end});

  @override
  _Fan lerp(double t) => (begin ?? end!).lerpTo(end!, t);
}

class _Prompt extends StatelessWidget {
  const _Prompt({
    required this.label,
    required this.description,
    required this.note,
    required this.showSheets,
    required this.showNote,
    required this.fan,
    required this.dragging,
    required this.reduceMotion,
  });

  final String label;
  final String description;
  final String? note;
  final bool showSheets;
  final bool showNote;
  final _Fan fan;
  final bool dragging;
  final bool reduceMotion;

  @override
  Widget build(BuildContext context) {
    final note = this.note;

    return Column(
      crossAxisAlignment: .stretch,
      mainAxisSize: .min,
      children: [
        _Slot(
          open: showSheets,
          child: Center(
            child: Padding(
              padding: const EdgeInsets.only(top: 10, bottom: 14),
              child: _Sheets(
                fan: fan,
                dragging: dragging,
                reduceMotion: reduceMotion,
              ),
            ),
          ),
        ),
        FortalSwap(
          alignment: Alignment.topCenter,
          motion: FortalSwapMotion.text(fontSize: _labelSize),
          child: _text(
            label,
            key: ValueKey(label),
            token: FortalTokens.text2,
            color: FortalTokens.gray12,
            weight: FontWeight.w500,
            singleLine: true,
          ),
        ),
        const SizedBox(height: 6),
        _text(
          description,
          token: FortalTokens.text2,
          color: FortalTokens.gray11,
        ),
        if (note != null)
          _Slot(
            open: showNote,
            child: Padding(
              padding: const EdgeInsets.only(top: 6),
              child: _text(
                note,
                token: FortalTokens.text1,
                color: _muted(context),
              ),
            ),
          ),
      ],
    );
  }
}

/// Gray 10, or gray 11 under the theme's high contrast.
MixToken<Color> _muted(BuildContext context) =>
    (FortalTheme.maybeOf(context)?.highContrast ?? false)
    ? FortalTokens.gray11
    : FortalTokens.gray10;

Widget _text(
  String text, {
  Key? key,
  required TextStyleToken token,
  required MixToken<Color> color,
  FontWeight? weight,
  bool singleLine = false,
  TextAlign align = TextAlign.center,
}) {
  var style = TextStyler(
    style: token.mix(),
  ).color(color()).height(_leading).textAlign(align);
  if (weight != null) style = style.fontWeight(weight);
  if (singleLine) style = style.maxLines(1).overflow(.ellipsis);

  return StyledText(text, key: key, style: fortalOwnTextStyle(style));
}

/// A part of the prompt that folds its height away and fades.
class _Slot extends StatelessWidget {
  const _Slot({required this.open, required this.child});

  final bool open;
  final Widget child;

  @override
  Widget build(BuildContext context) => FortalSizeMorph(
    widthTiming: _jump,
    heightTiming: FortalTiming.smooth,
    alignment: Alignment.topCenter,
    child: FortalSwap(
      alignment: Alignment.topCenter,
      motion: _slotFade,
      child: open
          ? KeyedSubtree(key: const ValueKey(true), child: child)
          : const SizedBox(key: ValueKey(false), width: double.infinity),
    ),
  );
}

class _Sheets extends StatelessWidget {
  const _Sheets({
    required this.fan,
    required this.dragging,
    required this.reduceMotion,
  });

  final _Fan fan;
  final bool dragging;
  final bool reduceMotion;

  @override
  Widget build(BuildContext context) {
    final ink = (dragging ? FortalTokens.gray11 : _muted(context)).resolve(
      context,
    );
    final lifted = fortalThemeHighContrast(context);
    final border =
        (lifted
                ? FortalTokens.gray10
                : dragging
                ? FortalTokens.gray8
                : FortalTokens.gray7)
            .resolve(context);
    final colors = Duration(
      milliseconds: reduceMotion ? 0 : FortalMotion.standard.inMilliseconds,
    );

    return ExcludeSemantics(
      child: SizedBox(
        width: _sheetWidth,
        height: _sheetHeight,
        child: TweenAnimationBuilder<_Fan>(
          tween: _FanTween(end: fan),
          duration: reduceMotion
              ? Duration.zero
              : FortalSpringCurve.css.duration,
          curve: FortalSpringCurve.css,
          builder: (context, fan, _) => Stack(
            clipBehavior: Clip.none,
            children: [
              for (final (pose, front) in [
                (fan.back, false),
                (fan.side, false),
                (fan.front, true),
              ])
                Positioned.fill(
                  child: Transform.translate(
                    offset: pose.offset,
                    child: Transform.rotate(
                      angle: pose.turn,
                      alignment: Alignment.bottomCenter,
                      child: _Sheet(
                        ink: ink,
                        border: border,
                        duration: colors,
                        arrowLift: front && dragging ? -3 : 0,
                        showArrow: front,
                        reduceMotion: reduceMotion,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Sheet extends StatelessWidget {
  const _Sheet({
    required this.ink,
    required this.border,
    required this.duration,
    required this.arrowLift,
    required this.showArrow,
    required this.reduceMotion,
  });

  final Color ink;
  final Color border;
  final Duration duration;
  final double arrowLift;
  final bool showArrow;
  final bool reduceMotion;

  @override
  Widget build(BuildContext context) => AnimatedContainer(
    duration: duration,
    curve: FortalMotion.easeStandard,
    decoration: BoxDecoration(
      color: FortalTokens.colorPanelSolid.resolve(context),
      border: Border.all(color: border),
      borderRadius: BorderRadius.circular(_sheetRadius),
      boxShadow: const [
        BoxShadow(
          color: Color(0x0D000000),
          offset: Offset(0, 1),
          blurRadius: 2,
        ),
        BoxShadow(
          color: Color(0x0A000000),
          offset: Offset(0, 3),
          blurRadius: 8,
        ),
      ],
    ),
    child: Stack(
      children: [
        // Only the front sheet is written on; the ones behind it are blank.
        if (showArrow)
          for (final (top, width) in [(8.0, 16.0), (13.0, 11.0)])
            Positioned(
              top: top,
              left: 7,
              child: Container(
                width: width,
                height: 2,
                decoration: BoxDecoration(
                  color: ink.withValues(
                    alpha: fortalThemeHighContrast(context) ? 1 : 0.3,
                  ),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
        if (showArrow)
          Positioned(
            left: 0,
            right: 0,
            bottom: 5,
            child: TweenAnimationBuilder<double>(
              tween: Tween(end: arrowLift),
              duration: reduceMotion
                  ? Duration.zero
                  : FortalSpringCurve.css.duration,
              curve: FortalSpringCurve.css,
              builder: (context, lift, child) =>
                  Transform.translate(offset: Offset(0, lift), child: child),
              child: Icon(RemixIcons.arrowUp, size: 14, color: ink),
            ),
          ),
      ],
    ),
  );
}

class _ErrorRow extends StatelessWidget {
  const _ErrorRow({required this.text, required this.reduceMotion});

  final String? text;
  final bool reduceMotion;

  @override
  Widget build(BuildContext context) {
    final text = this.text;
    final danger = FortalTokens.error9.resolve(context);
    final shown = text != null && text.isNotEmpty;

    return FortalSizeMorph(
      widthTiming: _jump,
      heightTiming: FortalTiming.smooth,
      alignment: Alignment.topCenter,
      child: FortalSwap(
        alignment: Alignment.topCenter,
        motion: FortalSwapMotion.text(fontSize: _labelSize),
        child: !shown
            ? const SizedBox(
                key: ValueKey<String?>(null),
                width: double.infinity,
              )
            : Padding(
                key: ValueKey(text),
                padding: const EdgeInsets.only(top: 12),
                child: Row(
                  crossAxisAlignment: .start,
                  spacing: 6,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 3),
                      child: Icon(RemixIcons.warning, size: 14, color: danger),
                    ),
                    Expanded(
                      child: _text(
                        text,
                        token: FortalTokens.text2,
                        color: FortalTokens.error9,
                        align: TextAlign.start,
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}

final class _Entry {
  _Entry(this.file, {required this.delay, required this.fresh});

  FortalDropzoneFile file;
  final Duration delay;
  final bool fresh;
  bool leaving = false;
  Timer? removal;
}

class _FileList extends StatefulWidget {
  const _FileList({
    required this.files,
    required this.inside,
    required this.reduceMotion,
    required this.onRetry,
    required this.onRemove,
    required this.messages,
  });

  final List<FortalDropzoneFile> files;
  final bool inside;
  final bool reduceMotion;
  final ValueChanged<FortalDropzoneFile>? onRetry;
  final ValueChanged<FortalDropzoneFile>? onRemove;
  final FortalFileDropzoneMessages messages;

  @override
  State<_FileList> createState() => _FileListState();
}

class _FileListState extends State<_FileList> {
  late List<_Entry> _entries = [
    for (final file in widget.files)
      _Entry(file, delay: Duration.zero, fresh: false),
  ];

  @override
  void didUpdateWidget(_FileList old) {
    super.didUpdateWidget(old);
    final incoming = {for (final file in widget.files) file.id: file};
    final known = {for (final entry in _entries) entry.file.id: entry};
    var batch = 0;
    final next = <_Entry>[];
    for (final file in widget.files) {
      final entry = known[file.id];
      if (entry != null && !entry.leaving) {
        entry.file = file;
        next.add(entry);
      } else {
        entry?.removal?.cancel();
        next.add(
          _Entry(
            file,
            delay: widget.reduceMotion
                ? Duration.zero
                : _rowStagger * math.min(batch++, _maxStagger),
            fresh: true,
          ),
        );
      }
    }
    // Leaving rows keep their place while they fold.
    for (final (index, entry) in _entries.indexed) {
      if (incoming.containsKey(entry.file.id)) continue;
      if (!entry.leaving) {
        entry.leaving = true;
        entry.removal = Timer(
          widget.reduceMotion ? FortalMotion.instant : _leaveLength,
          () => setState(() => _entries.remove(entry)),
        );
      }
      next.insert(math.min(index, next.length), entry);
    }
    _entries = next;
    _rehomeFocus();
  }

  /// A folding row disables its buttons, which would drop keyboard focus.
  /// Hands it to the nearest control of this dropzone that stays; on a tie
  /// the one further down wins, so focus keeps its place in the list.
  void _rehomeFocus() {
    final focused = FocusManager.instance.primaryFocus;
    final from = focused?.context;
    if (focused == null || from == null || !_leaving(from)) return;
    final zone = context.findAncestorWidgetOfExactType<FortalFileDropzone>();
    final origin = focused.rect.center;
    FocusNode? nearest;
    for (final node
        in focused.enclosingScope?.traversalDescendants ??
            const <FocusNode>[]) {
      final at = node.context;
      if (at == null || _leaving(at)) continue;
      if (at.findAncestorWidgetOfExactType<FortalFileDropzone>() != zone) {
        continue;
      }
      final best = nearest;
      if (best == null) {
        nearest = node;
        continue;
      }
      final gap = (node.rect.center - origin).distance;
      final bestGap = (best.rect.center - origin).distance;
      if (gap < bestGap ||
          (gap == bestGap && node.rect.center.dy > best.rect.center.dy)) {
        nearest = node;
      }
    }
    nearest?.requestFocus();
  }

  /// Whether [at] sits in a row of this list that is folding away.
  bool _leaving(BuildContext at) {
    final key = at.findAncestorWidgetOfExactType<_FileRow>()?.key;

    return _entries.any((entry) => entry.leaving && ObjectKey(entry) == key);
  }

  @override
  void dispose() {
    for (final entry in _entries) {
      entry.removal?.cancel();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final present = _entries.any((entry) => !entry.leaving);
    final padding = widget.inside
        ? EdgeInsets.fromLTRB(12, 0, 12, present ? 12 : 0)
        : EdgeInsets.only(top: present ? 4 : 0);

    return TweenAnimationBuilder<EdgeInsets>(
      tween: EdgeInsetsTween(end: padding),
      duration: widget.reduceMotion
          ? Duration.zero
          : FortalSpringCurve.smooth.duration,
      curve: FortalSpringCurve.smooth,
      builder: (context, padding, child) =>
          Padding(padding: padding, child: child),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;

          return Column(
            crossAxisAlignment: .stretch,
            mainAxisSize: .min,
            children: [
              for (final entry in _entries)
                _FileRow(
                  key: ObjectKey(entry),
                  file: entry.file,
                  delay: entry.delay,
                  fresh: entry.fresh,
                  leaving: entry.leaving,
                  reduceMotion: widget.reduceMotion,
                  iconOnlyRetry: width <= _iconOnlyRetryWidth,
                  showGlyph: width > _noGlyphWidth,
                  onRetry: widget.onRetry,
                  onRemove: widget.onRemove,
                  messages: widget.messages,
                ),
            ],
          );
        },
      ),
    );
  }
}

class _FileRow extends StatefulWidget {
  const _FileRow({
    super.key,
    required this.file,
    required this.delay,
    required this.fresh,
    required this.leaving,
    required this.reduceMotion,
    required this.iconOnlyRetry,
    required this.showGlyph,
    required this.onRetry,
    required this.onRemove,
    required this.messages,
  });

  final FortalDropzoneFile file;
  final Duration delay;
  final bool fresh;
  final bool leaving;
  final bool reduceMotion;
  final bool iconOnlyRetry;
  final bool showGlyph;
  final ValueChanged<FortalDropzoneFile>? onRetry;
  final ValueChanged<FortalDropzoneFile>? onRemove;
  final FortalFileDropzoneMessages messages;

  @override
  State<_FileRow> createState() => _FileRowState();
}

class _FileRowState extends State<_FileRow>
    with SingleTickerProviderStateMixin {
  late final _shake = AnimationController(vsync: this);
  late bool _open = !widget.fresh;

  /// Whether the bar has reached the end, so the row may read Uploaded.
  late bool _filled;

  bool get _retryable => widget.file.status == .failed && widget.file.retryable;

  void _retry() {
    // A press can finish on the outgoing button that FortalSwap still paints.
    if (!widget.leaving && _retryable) widget.onRetry?.call(widget.file);
  }

  @override
  void initState() {
    super.initState();
    _filled = widget.file.status != .uploading;
    if (!_open) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() => _open = true);
      });
      if (widget.file.status == .failed) {
        _shakeAfter(widget.delay + _arrivalShakeLead);
      }
    }
  }

  @override
  void didUpdateWidget(_FileRow old) {
    super.didUpdateWidget(old);
    final status = widget.file.status;
    if (status == old.file.status || widget.leaving) return;
    if (status == .uploading) _filled = false;
    if (status == .failed) _shakeAfter(Duration.zero);
  }

  void _shakeAfter(Duration lead) {
    if (widget.reduceMotion) return;
    _shake
      ..duration = lead + _shakeLength
      ..forward(from: 0);
  }

  @override
  void dispose() {
    _shake.dispose();
    super.dispose();
  }

  double _shakeValue() {
    final total = _shake.duration?.inMicroseconds ?? 0;
    if (total == 0) return 0;
    final lead = total - _shakeLength.inMicroseconds;
    final elapsed = _shake.value * total - lead;

    return elapsed <= 0 ? 0 : elapsed / _shakeLength.inMicroseconds;
  }

  @override
  Widget build(BuildContext context) {
    final reduce = widget.reduceMotion;
    final open = _open && !widget.leaving;
    final row = AnimatedBuilder(
      animation: _shake,
      builder: (context, child) => Transform.translate(
        offset: Offset(_shakeOffset(_shakeValue()), 0),
        child: child,
      ),
      // A swap can still be painting an old Retry button during the fold.
      child: ExcludeFocus(
        excluding: widget.leaving,
        child: IgnorePointer(ignoring: widget.leaving, child: _rowBox(context)),
      ),
    );

    return FortalSizeMorph(
      widthTiming: _jump,
      heightTiming: FortalTiming.smooth.delayed(
        widget.leaving ? Duration.zero : widget.delay,
      ),
      alignment: Alignment.topCenter,
      child: Align(
        alignment: Alignment.topCenter,
        heightFactor: open ? 1 : 0,
        child: ExcludeSemantics(
          excluding: widget.leaving,
          child: FortalAnimatedVisual(
            initial: widget.fresh && !reduce ? _rowStart : null,
            visual: widget.leaving ? _rowGone : FortalVisual.rest,
            timing: widget.leaving
                ? _rowLeave
                : FortalVisualTiming(
                    opacity: FortalTiming.enter.delayed(widget.delay),
                    transform: FortalTiming.smooth.delayed(widget.delay),
                    blur: FortalTiming.enter.delayed(widget.delay),
                  ),
            child: Padding(padding: const EdgeInsets.only(top: 8), child: row),
          ),
        ),
      ),
    );
  }

  Widget _rowBox(BuildContext context) {
    final file = widget.file;
    final failed = file.status == .failed;
    final border = fortalHairline.resolve(context);
    final retry = _retryable && widget.onRetry != null;

    return AnimatedContainer(
      duration: widget.reduceMotion ? Duration.zero : FortalMotion.standard,
      curve: FortalMotion.easeStandard,
      constraints: const BoxConstraints(minHeight: _rowHeight),
      padding: EdgeInsetsDirectional.fromSTEB(
        widget.showGlyph ? 9 : 14,
        8,
        8,
        8,
      ),
      decoration: BoxDecoration(
        color: FortalTokens.gray2.resolve(context),
        border: Border.all(
          color: failed
              ? Color.lerp(
                  border,
                  FortalTokens.error9.resolve(context),
                  _failedEdgeShare,
                )!
              : border,
        ),
        borderRadius: BorderRadius.all(FortalTokens.radius4.resolve(context)),
      ),
      child: Row(
        spacing: 12,
        children: [
          if (widget.showGlyph)
            SizedBox.square(
              dimension: 40,
              child: Center(
                child: ExcludeSemantics(
                  child: Icon(
                    RemixIcons.file,
                    size: 20,
                    color: FortalTokens.gray11.resolve(context),
                  ),
                ),
              ),
            ),
          Expanded(child: _copy(context)),
          Row(
            mainAxisSize: .min,
            children: [
              FortalSizeMorph(
                widthTiming: FortalTiming.smooth,
                heightTiming: _jump,
                alignment: AlignmentDirectional.centerEnd,
                child: FortalSwap(
                  motion: _retryMotion,
                  child: retry
                      ? Padding(
                          key: const ValueKey(true),
                          // The button's touch target already gives it
                          // room above and below.
                          padding: const EdgeInsetsDirectional.only(
                            start: 3,
                            end: 6,
                          ),
                          child: _retryButton(file),
                        )
                      : const SizedBox(key: ValueKey(false)),
                ),
              ),
              FortalIconButton.ghost(
                size: .size1,
                icon: RemixIcons.close,
                semanticLabel: '${widget.messages.remove} ${file.name}',
                onPressed: widget.onRemove == null || widget.leaving
                    ? null
                    : () => widget.onRemove!(file),
                style: IconButtonStyler()
                    .borderRadius(.all(const Radius.circular(_pill)))
                    .icon(.size(16)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _retryButton(FortalDropzoneFile file) {
    final semanticLabel = '${widget.messages.retry} ${file.name}';
    final retry = widget.leaving ? null : _retry;
    if (widget.iconOnlyRetry) {
      return FortalIconButton.surface(
        size: .size1,
        icon: RemixIcons.refresh,
        semanticLabel: semanticLabel,
        onPressed: retry,
        style: IconButtonStyler()
            .size(_retryHeight, _retryHeight)
            .borderRadius(.all(const Radius.circular(_pill)))
            .icon(.size(14)),
      );
    }

    return FortalButton.surface(
      size: .size1,
      label: widget.messages.retry,
      leadingIcon: RemixIcons.refresh,
      semanticLabel: semanticLabel,
      onPressed: retry,
      style: ButtonStyler()
          .minHeight(_retryHeight)
          .padding(.only(left: 10, right: 12))
          .spacing(5)
          .borderRadius(.all(const Radius.circular(_pill)))
          .icon(.size(14))
          .label(.style(FortalTokens.text1.mix())),
    );
  }

  Widget _copy(BuildContext context) {
    final file = widget.file;
    final reduce = widget.reduceMotion;
    final target = switch (file.status) {
      .uploading => file.progress,
      .uploaded => 1.0,
      .none || .failed => 0.0,
    };

    return TweenAnimationBuilder<double>(
      tween: Tween(end: target),
      duration: reduce ? Duration.zero : FortalSpringCurve.smooth.duration,
      curve: FortalSpringCurve.smooth,
      onEnd: () {
        if (file.status == .uploaded && !_filled) {
          setState(() => _filled = true);
        }
      },
      builder: (context, value, _) {
        if (file.status == .uploaded && !_filled && value >= _filledAt) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted && !_filled) setState(() => _filled = true);
          });
        }
        final phase = file.status == .uploaded && !_filled && !reduce
            ? FortalDropzoneFileStatus.uploading
            : file.status;

        return Column(
          crossAxisAlignment: .stretch,
          mainAxisSize: .min,
          children: [
            _text(
              file.name,
              token: FortalTokens.text2,
              color: FortalTokens.gray12,
              weight: FontWeight.w500,
              singleLine: true,
              align: TextAlign.start,
            ),
            const SizedBox(height: 1),
            _meta(context, phase, value),
            FortalSizeMorph(
              widthTiming: _jump,
              heightTiming: FortalTiming.smooth,
              alignment: Alignment.topCenter,
              child: FortalSwap(
                motion: _slotFade,
                child: phase == .uploading
                    ? Padding(
                        key: const ValueKey(true),
                        padding: const EdgeInsets.only(top: 7, bottom: 2),
                        child: FortalProgress(
                          value: value,
                          semanticsLabel:
                              '${widget.messages.uploading} ${file.name}',
                          style: ProgressStyler()
                              .container(
                                .height(_barHeight)
                                    .border(.all(.width(0)))
                                    .borderRadius(
                                      .all(const Radius.circular(_pill)),
                                    ),
                              )
                              .track(
                                .height(_barHeight).color(fortalHairline()),
                              )
                              .indicator(.height(_barHeight)),
                        ),
                      )
                    : const SizedBox(
                        key: ValueKey(false),
                        width: double.infinity,
                      ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _meta(
    BuildContext context,
    FortalDropzoneFileStatus phase,
    double value,
  ) {
    final file = widget.file;
    final muted = _muted(context);
    final danger = FortalTokens.error9.resolve(context);
    Widget small(String text, MixToken<Color> color) => _text(
      text,
      token: FortalTokens.text1,
      color: color,
      singleLine: true,
      align: TextAlign.start,
    );
    final Widget? status = switch (phase) {
      .none => null,
      .uploading => small(
        '${widget.messages.uploading} ${(value.clamp(0, 1) * 100).round()}%',
        muted,
      ),
      .uploaded => Row(
        mainAxisSize: .min,
        spacing: 5,
        children: [
          _DrawnCheck(
            color: FortalTokens.success.resolve(context),
            reduceMotion: widget.reduceMotion,
          ),
          small(widget.messages.uploaded, FortalTokens.gray11),
        ],
      ),
      .failed => Row(
        mainAxisSize: .min,
        spacing: 5,
        children: [
          ExcludeSemantics(
            child: Icon(RemixIcons.warning, size: 14, color: danger),
          ),
          Flexible(
            child: small(_reason(file, widget.messages), FortalTokens.error9),
          ),
        ],
      ),
    };

    return Row(
      children: [
        small(file.size, muted),
        if (status != null) ...[
          ExcludeSemantics(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: small('·', muted),
            ),
          ),
          Expanded(
            child: FortalSwap(
              motion: FortalSwapMotion.text(fontSize: _metaSize),
              // The percentage counts in place; only a new phase swaps.
              child: KeyedSubtree(key: ValueKey(phase), child: status),
            ),
          ),
        ],
      ],
    );
  }
}

/// The circle closes over 200ms, then the tick draws through it.
class _DrawnCheck extends StatelessWidget {
  const _DrawnCheck({required this.color, required this.reduceMotion});

  final Color color;
  final bool reduceMotion;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: TweenAnimationBuilder<double>(
      tween: Tween(begin: reduceMotion ? 1 : 0, end: 1),
      duration: reduceMotion ? Duration.zero : _checkLength,
      builder: (context, t, _) => CustomPaint(
        size: const Size.square(14),
        painter: _CheckPainter(color: color, t: t),
      ),
    ),
  );
}

class _CheckPainter extends CustomPainter {
  const _CheckPainter({required this.color, required this.t});

  final Color color;

  /// Time through the draw, 0 to 1 over [_checkLength].
  final double t;

  static final _circle = Path()
    ..addArc(
      Rect.fromCircle(center: const Offset(12, 12), radius: 9.5),
      -math.pi / 2,
      2 * math.pi - 1e-6,
    );
  static final _tick = Path()
    ..moveTo(8.2, 12.4)
    ..lineTo(10.8, 15)
    ..lineTo(15.8, 9.8);

  static double _part(double t, Duration lead) {
    final total = _checkLength.inMicroseconds;
    final local =
        (t * total - lead.inMicroseconds) /
        FortalMotion.standard.inMicroseconds;

    return FortalMotion.easeEnter.transform(local.clamp(0.0, 1.0));
  }

  static Path _trim(Path path, double fraction) {
    final out = Path();
    for (final metric in path.computeMetrics()) {
      out.addPath(metric.extractPath(0, metric.length * fraction), Offset.zero);
    }

    return out;
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.25
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas
      ..drawPath(_trim(_circle, _part(t, Duration.zero)), paint)
      ..drawPath(_trim(_tick, _part(t, _tickLead)), paint);
  }

  @override
  bool shouldRepaint(_CheckPainter old) => old.color != color || old.t != t;
}

const _degree = math.pi / 180;
const _radius = 24.0;
const _compactRadius = 20.0;
const _edgeWidth = 1.0;
const _dashPeriod = 7.0;
const _side = 18.0;
const _top = 26.0;
const _compactTop = 16.0;
const _bottom = 34.0;
const _bottomInside = 26.0;
const _compactBottom = 16.0;
const _compactBottomInside = 8.0;
const _dragFillShare = 0.025;
const _washRadius = 260.0;
const _washShare = 0.06;
const _ringRadius = 180.0;
const _ringWidth = 1.5;
const _lightStop = 0.7;
const _dragEdgeShare = 0.4;
const _failedEdgeShare = 0.26;
const _breathePeriod = Duration(milliseconds: 2200);
const _breatheGrowth = 0.012;
const _shakeLength = Duration(milliseconds: 420);
const _shakeKeys = [0.0, -7.0, 6.0, -4.0, 3.0, -1.5, 0.0];
const _arrivalShakeLead = Duration(milliseconds: 300);
const _sheetWidth = 36.0;
const _sheetHeight = 44.0;
const _sheetRadius = 7.0;
const _labelSize = 13.0;
const _metaSize = 12.0;
const _leading = 1.4;
const _rowHeight = 58.0;
const _rowStagger = Duration(milliseconds: 56);
const _maxStagger = 7;
const _leaveLength = Duration(milliseconds: 440);
const _barHeight = 4.0;
const _filledAt = 0.995;
const _retryHeight = 30.0;
const _pill = 999.0;
const _iconOnlyRetryWidth = 440.0;
const _noGlyphWidth = 300.0;
const _checkLength = Duration(milliseconds: 360);
const _tickLead = Duration(milliseconds: 160);

const _rowStart = FortalVisual(
  opacity: 0,
  offset: Offset(0, -22),
  scale: 0.94,
  blur: FortalMotion.blurSoft,
);
const _rowGone = FortalVisual(
  opacity: 0,
  scale: 0.97,
  blur: FortalMotion.blurSubtle,
);
const _rowLeave = FortalVisualTiming(
  opacity: FortalCurveTiming(
    FortalMotion.fast,
    FortalMotion.easeStandard,
    delay: Duration(milliseconds: 40),
  ),
  transform: FortalTiming.fade,
  blur: FortalTiming.fade,
);

const _slotFade = FortalSwapMotion(
  enter: FortalSwapPhase(
    visual: FortalVisual(opacity: 0),
    timing: FortalVisualTiming.all(FortalTiming.enter),
  ),
  exit: FortalSwapPhase(
    visual: FortalVisual(opacity: 0),
    timing: FortalVisualTiming.all(FortalTiming.fade),
  ),
);

const _retryMotion = FortalSwapMotion(
  enter: FortalSwapPhase(
    visual: FortalVisual(opacity: 0, scale: 0.8, blur: FortalMotion.blurSubtle),
    timing: FortalVisualTiming(
      opacity: FortalTiming.enter,
      transform: FortalTiming.snappy,
      blur: FortalTiming.snappy,
    ),
  ),
  exit: FortalSwapPhase(
    visual: FortalVisual(opacity: 0),
    timing: FortalVisualTiming.all(FortalTiming.instant),
  ),
);

/// Width follows at once; only the other axis springs.
const _jump = FortalCurveTiming(Duration.zero, Curves.linear);
