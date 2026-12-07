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
/// FortalPagination(page: page, pageCount: 12, onPageChanged: setPage)
/// ```
class FortalPagination extends StatefulWidget {
  const FortalPagination({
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
  State<FortalPagination> createState() => _FortalPaginationState();
}

String _pageLabel(int page) => 'Page $page';

/// The window shows up to this many pages.
const _window = 5;

class _FortalPaginationState extends State<FortalPagination> {
  late int _start = _startOf(widget);

  /// How many slots the window moved on its last change.
  int _shift = 0;

  int get _pageCount => widget.pageCount < 0 ? 0 : widget.pageCount;

  int get _page => _pageCount == 0 ? 0 : widget.page.clamp(1, _pageCount);

  static int _startOf(FortalPagination widget) {
    final count = widget.pageCount < 0 ? 0 : widget.pageCount;
    if (count == 0) return 1;
    final page = widget.page.clamp(1, count);
    final last = count - (_window - 1);

    return (page - 2).clamp(1, last < 1 ? 1 : last);
  }

  @override
  void didUpdateWidget(FortalPagination oldWidget) {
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

    return FortalIndicatorTrack(
      selected: page,
      timing: FortalTiming.morph,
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
              style: fortalPaginationStepStyle(),
            ),
            for (final number in visible)
              // The anchor holds the number's slot, so the mark measures
              // where the number lays out, not where it slides.
              FortalIndicatorAnchor(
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
                    style: fortalPaginationPageStyle(current: number == page),
                  ),
                ),
              ),
            RemixIconButton(
              icon: RemixIcons.chevronRight,
              semanticLabel: widget.nextSemanticLabel,
              onPressed: page < count ? go(page + 1) : null,
              style: fortalPaginationStepStyle(),
            ),
          ],
        ),
      ),
    );
  }
}

/// A page number. The [current] page is ink and draws no hover fill, so the
/// mark under it shows.
ButtonStyler fortalPaginationPageStyle({bool current = false}) {
  final ink = FortalTokens.gray12();

  return ButtonStyler()
      .animate(_fill)
      .size(_control(), _control())
      .mainAxisAlignment(.center)
      .borderRadius(.all(FortalTokens.radius4OrFull()))
      .color(fortalClear(FortalTokens.gray3))
      .label(
        .style(FortalTokens.text1.mix())
            .fontFeatures(const [FontFeature.tabularFigures()])
            .color(current ? ink : FortalTokens.gray11()),
      )
      .onHovered(
        current
            ? ButtonStyler()
            : ButtonStyler().color(FortalTokens.gray3()).label(.color(ink)),
      )
      .onFocusVisible(.containerEffects(fortalFocusOutline()))
      .onDisabled(
        ButtonStyler()
            .containerEffects(.outline(.style(.none)))
            .wrap(.opacity(_disabledOpacity)),
      );
}

/// The previous and next steps: a page control with a 16px chevron that
/// presses to 0.96.
IconButtonStyler fortalPaginationStepStyle() => IconButtonStyler()
    .animate(_fill)
    .size(_control(), _control())
    .borderRadius(.all(FortalTokens.radius4OrFull()))
    .color(fortalClear(FortalTokens.gray3))
    .icon(.size(FortalTokens.space4()).color(FortalTokens.gray11()))
    .scale(1)
    .onHovered(
      IconButtonStyler()
          .color(FortalTokens.gray3())
          .icon(.color(FortalTokens.gray12())),
    )
    .onPressed(IconButtonStyler().scale(_pressedScale))
    .onFocusVisible(.containerEffects(fortalFocusOutline()))
    .onDisabled(
      IconButtonStyler()
          .color(fortalClear(FortalTokens.gray3))
          .icon(.color(FortalTokens.gray11()))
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
    final highContrast = FortalTheme.maybeOf(context)?.highContrast ?? false;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: FortalTokens.gray2.resolve(context),
        border: Border.all(
          color: highContrast
              ? FortalTokens.gray10.resolve(context)
              : FortalTokens.gray7.resolve(context),
          width: FortalTokens.borderWidth1.resolve(context),
        ),
        borderRadius: BorderRadius.all(
          FortalTokens.radius4OrFull.resolve(context),
        ),
        boxShadow: FortalTokens.shadow1.resolve(context),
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
  late final _clock = FortalMotionClock(this, () => setState(() {}));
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
      ..animate(_x, widget.shift * slot, FortalTiming.instant, jump: true)
      ..animate(_x, 0, FortalTiming.smooth);
    if (fadeIn) {
      _clock
        ..animate(_opacity, 0, FortalTiming.instant, jump: true)
        ..animate(_opacity, 1, FortalTiming.enter);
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

const _control = FortalTokens.controlHeight1;

final _fill = AnimationConfig.curve(
  duration: FortalMotion.fast,
  curve: FortalMotion.easeStandard,
);
