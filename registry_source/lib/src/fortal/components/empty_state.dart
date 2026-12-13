import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:remix/remix.dart';
import 'package:remix_ui_icons/remix_ui_icons.dart';

import '../motion/motion.dart';
import '../theme/theme.dart';
import 'heading.dart';
import 'typography.dart';

/// A centered message for a view with nothing to show: an icon tile, a
/// title, a body line and an optional action.
///
/// The 24px [icon] sits in a 40px round tile with a 1px border and the muted
/// fill. The [title] is 15px medium, 18px under the tile; the [body]
/// is 13px secondary text, 8px under the title and at most 288px wide; the
/// [action] sits 18px under the copy. The state fills its width and pads
/// 18px at the sides and 24px to 40px above and below, growing with the
/// window.
///
/// The tile settles in once when the state first appears. When [icon],
/// [title] or [body] change, the glyph crossfades and the copy rises
/// in while the old copy leaves and the block springs to its new height.
/// Under reduced motion the changes fade only.
///
/// [title] is a heading at [headingLevel]. [semanticLabel] names the state
/// as a region.
///
/// ```dart
/// FortalEmptyState(
///   title: 'No projects yet',
///   body: 'Create a project to start tracking work.',
///   action: FortalButton(label: 'New project', onPressed: create),
/// )
/// ```
class FortalEmptyState extends StatelessWidget {
  const FortalEmptyState({
    super.key,
    this.icon = RemixIcons.folder,
    required this.title,
    required this.body,
    this.action,
    this.headingLevel = 3,
    this.semanticLabel,
  }) : assert(semanticLabel == null || semanticLabel != '');

  /// The glyph in the tile.
  final IconData icon;

  final String title;

  /// The explanation under the title.
  final String body;

  /// A control under the copy, or a `Wrap` of several.
  final Widget? action;

  final int headingLevel;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final highContrast = FortalTheme.maybeOf(context)?.highContrast ?? false;
    final action = this.action;
    final gap = FortalTokens.space18.resolve(context);
    // 8% of the window width, held between 24px and 40px.
    final vertical = (MediaQuery.sizeOf(context).width * _verticalShare).clamp(
      FortalTokens.space5.resolve(context),
      FortalTokens.space7.resolve(context),
    );

    final content = Padding(
      padding: EdgeInsets.symmetric(vertical: vertical, horizontal: gap),
      child: Column(
        mainAxisSize: .min,
        children: [
          ExcludeSemantics(
            child: FortalAnimatedVisual(
              initial: _tileStart,
              visual: FortalVisual.rest,
              timing: _tileIn,
              child: Container(
                width: FortalTokens.space7.resolve(context),
                height: FortalTokens.space7.resolve(context),
                alignment: .center,
                decoration: BoxDecoration(
                  shape: .circle,
                  color: FortalTokens.gray3.resolve(context),
                  border: Border.all(
                    color:
                        (highContrast
                                ? FortalTokens.gray10
                                : FortalTokens.gray7)
                            .resolve(context),
                    width: FortalTokens.borderWidth1.resolve(context),
                  ),
                ),
                child: FortalSwap(
                  alignment: Alignment.center,
                  child: Icon(
                    icon,
                    key: ValueKey(icon),
                    size: FortalTokens.space5.resolve(context),
                    color: FortalTokens.gray11.resolve(context),
                  ),
                ),
              ),
            ),
          ),
          FortalSizeMorph(
            widthTiming: _jump,
            heightTiming: FortalTiming.smooth,
            alignment: Alignment.topCenter,
            child: Column(
              mainAxisSize: .min,
              children: [
                SizedBox(height: gap),
                FortalSwap(
                  alignment: Alignment.topCenter,
                  motion: FortalSwapMotion.text(fontSize: _titleSize),
                  child: _Balanced(
                    key: ValueKey(title),
                    child: FortalHeading(
                      title,
                      headingLevel: headingLevel,
                      size: .size3,
                      weight: .medium,
                      align: .center,
                      style: TextStyler().height(_leading),
                    ),
                  ),
                ),
                SizedBox(height: FortalTokens.space2.resolve(context)),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: _copyWidth),
                  child: FortalSwap(
                    alignment: Alignment.topCenter,
                    motion: FortalSwapMotion.text(fontSize: _bodySize),
                    child: _Balanced(
                      key: ValueKey(body),
                      child: StyledText(
                        body,
                        style: fortalOwnTextStyle(
                          TextStyler(
                            style: FortalTokens.text2.mix(),
                          ).color(FortalTokens.gray11()).textAlign(.center),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (action != null) ...[SizedBox(height: gap), action],
        ],
      ),
    );

    return SizedBox(
      width: double.infinity,
      child: semanticLabel == null
          ? content
          : Semantics(
              container: true,
              explicitChildNodes: true,
              label: semanticLabel,
              child: content,
            ),
    );
  }
}

/// Balances lines without adding a line or splitting a word that would fit.
class _Balanced extends SingleChildRenderObjectWidget {
  const _Balanced({super.key, super.child});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderBalanced();
}

class _RenderBalanced extends RenderProxyBox {
  @override
  void performLayout() {
    final child = this.child;
    final full = constraints.maxWidth;
    if (child == null ||
        !constraints.hasBoundedWidth ||
        child.getMaxIntrinsicWidth(double.infinity) <= full) {
      super.performLayout();

      return;
    }
    final height = child.getMinIntrinsicHeight(full);
    // A broken word can still fit on the same number of lines.
    var low = constraints.constrainWidth(
      child.getMinIntrinsicWidth(double.infinity),
    );
    var high = full;
    while (high - low > 1) {
      final middle = (low + high) / 2;
      if (child.getMinIntrinsicHeight(middle) > height) {
        low = middle;
      } else {
        high = middle;
      }
    }
    child.layout(constraints.copyWith(maxWidth: high), parentUsesSize: true);
    size = constraints.constrain(child.size);
  }
}

const _verticalShare = 0.08;
const _copyWidth = 288.0;
const _titleSize = 15.0;
const _bodySize = 13.0;
const _leading = 1.4;

const _tileStart = FortalVisual(opacity: 0, scale: 0.92);
const _tileIn = FortalVisualTiming.all(
  FortalCurveTiming(FortalMotion.considered, FortalMotion.easeEnter),
);

/// Width follows the copy at once; only the height springs.
const _jump = FortalCurveTiming(Duration.zero, Curves.linear);
