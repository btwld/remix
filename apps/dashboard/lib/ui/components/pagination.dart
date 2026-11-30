import 'package:flutter/widgets.dart';
import 'package:remix/remix.dart';
import 'package:remix_ui_icons/remix_ui_icons.dart';

import '../motion/motion.dart';
import '../theme/theme.dart';

/// Page navigation: previous and next steps around a window of up to five
/// page numbers centered on [page], with one mark that travels to the
/// current page.
///
/// Every control is a 32px square with a 14px corner and no fill, in 12px
/// tabular secondary text that inks over the muted fill under the pointer;
/// the controls sit 4px apart and wrap when the row is too narrow. The
/// current page is ink over the mark: the surface fill in a 1px border with
/// the resting shadow, springing to the next page. The steps press to 0.96
/// and show at 40% at either end of the range. When the window shifts, the
/// numbers slide along like a belt and the new ones fade in.
///
/// Pages count from 1. [onPageChanged] receives the page to show; the app
/// owns [page]. Each control is a button of its own, named by
/// [pageSemanticLabel], [previousSemanticLabel] and [nextSemanticLabel]; the
/// current page's button also reads [currentPageSemanticHint].
///
/// ```dart
/// UiPagination(page: page, pageCount: 12, onPageChanged: setPage)
/// ```
class UiPagination extends StatefulWidget {
  const UiPagination({
    super.key,
    required this.page,
    required this.pageCount,
    this.onPageChanged,
    this.previousSemanticLabel = 'Previous page',
    this.nextSemanticLabel = 'Next page',
    this.pageSemanticLabel = _pageLabel,
    this.currentPageSemanticHint = 'Current page',
  });

  final int page;
  final int pageCount;

  /// Null disables every control.
  final ValueChanged<int>? onPageChanged;

  final String previousSemanticLabel;
  final String nextSemanticLabel;

  /// Names a page button; "Page 3" by default.
  final String Function(int page) pageSemanticLabel;

  /// Read after the current page's name, the only signal assistive
  /// technology gets for which page is showing.
  final String currentPageSemanticHint;

  @override
  State<UiPagination> createState() => _UiPaginationState();
}

String _pageLabel(int page) => 'Page $page';

/// The window shows up to this many pages.
const _window = 5;

class _UiPaginationState extends State<UiPagination> {
  late int _start = _startOf(widget);

  /// How many slots the window moved on its last change.
  int _shift = 0;

  int get _pageCount => widget.pageCount < 0 ? 0 : widget.pageCount;

  int get _page => _pageCount == 0 ? 0 : widget.page.clamp(1, _pageCount);

  static int _startOf(UiPagination widget) {
    final count = widget.pageCount < 0 ? 0 : widget.pageCount;
    if (count == 0) return 1;
    final page = widget.page.clamp(1, count);
    final last = count - (_window - 1);

    return (page - 2).clamp(1, last < 1 ? 1 : last);
  }

  @override
  void didUpdateWidget(UiPagination oldWidget) {
    super.didUpdateWidget(oldWidget);
    final start = _startOf(widget);
    if (start != _start) {
      _shift = start - _start;
      _start = start;
    }
  }

  @override
  Widget build(BuildContext context) {
    final count = _pageCount;
    final page = _page;
    final onPageChanged = widget.onPageChanged;
    void Function()? go(int target) =>
        onPageChanged == null ? null : () => onPageChanged(target);

    final visible = [
      for (var index = 0; index < (count < _window ? count : _window); index++)
        _start + index,
    ];

    return UiIndicatorTrack(
      selected: page,
      timing: UiTiming.snappy,
      indicator: const _Mark(),
      child: RemixReducedMotionBuilder(
        builder: (context, reduceMotion) => Wrap(
          spacing: _gap,
          runSpacing: _gap,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            RemixIconButton(
              icon: RemixIcons.chevronLeft,
              semanticLabel: widget.previousSemanticLabel,
              onPressed: page > 1 ? go(page - 1) : null,
              style: uiPaginationStepStyle(),
            ),
            for (final number in visible)
              // The anchor holds the number's slot, so the mark measures
              // where the number lays out, not where it slides.
              UiIndicatorAnchor(
                key: ValueKey(number),
                value: number,
                child: _Belt(
                  start: _start,
                  shift: _shift,
                  reduceMotion: reduceMotion,
                  child: RemixButton(
                    label: '$number',
                    semanticLabel: widget.pageSemanticLabel(number),
                    semanticHint: number == widget.page
                        ? widget.currentPageSemanticHint
                        : null,
                    onPressed: go(number),
                    style: uiPaginationPageStyle(current: number == page),
                  ),
                ),
              ),
            RemixIconButton(
              icon: RemixIcons.chevronRight,
              semanticLabel: widget.nextSemanticLabel,
              onPressed: page < count ? go(page + 1) : null,
              style: uiPaginationStepStyle(),
            ),
          ],
        ),
      ),
    );
  }
}

/// A page number. The [current] page is ink and draws no hover fill, so the
/// mark under it shows.
ButtonStyler uiPaginationPageStyle({bool current = false}) {
  final ink = UiTokens.gray12();

  return ButtonStyler()
      .animate(_fill)
      .size(_control(), _control())
      .mainAxisAlignment(.center)
      .borderRadius(.all(UiTokens.radius4OrFull()))
      .color(_transparent)
      .label(
        .style(UiTokens.text1.mix())
            .fontFeatures(const [FontFeature.tabularFigures()])
            .color(current ? ink : UiTokens.gray11()),
      )
      .onHovered(
        current
            ? ButtonStyler()
            : ButtonStyler().color(UiTokens.gray3()).label(.color(ink)),
      )
      .onFocusVisible(.containerEffects(uiFocusOutline()))
      .onDisabled(
        ButtonStyler()
            .containerEffects(.outline(.style(.none)))
            .wrap(.opacity(_disabledOpacity)),
      );
}

/// The previous and next steps: a page control with a 16px chevron that
/// presses to 0.96.
IconButtonStyler uiPaginationStepStyle() => IconButtonStyler()
    .animate(_fill)
    .size(_control(), _control())
    .borderRadius(.all(UiTokens.radius4OrFull()))
    .color(_transparent)
    .icon(.size(UiTokens.space4()).color(UiTokens.gray11()))
    .scale(1)
    .onHovered(
      IconButtonStyler()
          .color(UiTokens.gray3())
          .icon(.color(UiTokens.gray12())),
    )
    .onPressed(IconButtonStyler().scale(_pressedScale))
    .onFocusVisible(.containerEffects(uiFocusOutline()))
    .onDisabled(
      IconButtonStyler()
          .color(_transparent)
          .icon(.color(UiTokens.gray11()))
          .scale(1)
          .containerEffects(.outline(.style(.none)))
          .wrap(.opacity(_disabledOpacity)),
    );

/// The surface in a 1px border with the resting shadow, under the current
/// page. The border is gray 10 under the theme's high contrast.
class _Mark extends StatelessWidget {
  const _Mark();

  @override
  Widget build(BuildContext context) {
    final highContrast = UiTheme.maybeOf(context)?.highContrast ?? false;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: UiTokens.gray2.resolve(context),
        border: Border.all(
          color: highContrast
              ? UiTokens.gray10.resolve(context)
              : UiTokens.gray7.resolve(context),
          width: UiTokens.borderWidth1.resolve(context),
        ),
        borderRadius: BorderRadius.all(UiTokens.radius4OrFull.resolve(context)),
        boxShadow: UiTokens.shadow1.resolve(context),
      ),
    );
  }
}

/// Slides a page number by the window's shift when the window moves: every
/// number starts [shift] slots along and springs home, and a number that
/// just arrived fades in as well.
class _Belt extends StatefulWidget {
  const _Belt({
    required this.start,
    required this.shift,
    required this.reduceMotion,
    required this.child,
  });

  final int start;
  final int shift;
  final bool reduceMotion;
  final Widget child;

  @override
  State<_Belt> createState() => _BeltState();
}

class _BeltState extends State<_Belt> with SingleTickerProviderStateMixin {
  late final _clock = UiMotionClock(this, () => setState(() {}));
  late final _x = _clock.channel(0);
  late final _opacity = _clock.channel(1);
  bool _mounted = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_mounted) return;
    _mounted = true;
    // A number built while the window moves has just arrived.
    if (widget.shift != 0) _slide(fadeIn: true);
  }

  @override
  void didUpdateWidget(_Belt oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.start != oldWidget.start) _slide(fadeIn: false);
  }

  void _slide({required bool fadeIn}) {
    if (widget.reduceMotion) return;
    final slot = _control.resolve(context) * _slotWidths;
    _clock
      ..animate(_x, widget.shift * slot, UiTiming.instant, jump: true)
      ..animate(_x, 0, UiTiming.smooth);
    if (fadeIn) {
      _clock
        ..animate(_opacity, 0, UiTiming.instant, jump: true)
        ..animate(_opacity, 1, UiTiming.enter);
    }
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final rtl = Directionality.of(context) == TextDirection.rtl;

    return Opacity(
      opacity: _opacity.value.clamp(0.0, 1.0),
      // Numbers fading in stay readable to assistive technology.
      alwaysIncludeSemantics: true,
      child: Transform.translate(
        offset: Offset(rtl ? -_x.value : _x.value, 0),
        child: widget.child,
      ),
    );
  }
}

/// One page step is a button and its gap, ten ninths of a button width.
const _slotWidths = 10 / 9;
const _gap = 4.0;
const _pressedScale = 0.96;
const _disabledOpacity = 0.4;
const _transparent = Color(0x00000000);

const _control = UiTokens.controlHeight1;

final _fill = AnimationConfig.curve(
  duration: UiMotion.fast,
  curve: UiMotion.easeStandard,
);
