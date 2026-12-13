// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'bottom_sheet.dart';

// **************************************************************************
// MixWidgetGenerator
// **************************************************************************

/// The Fortal bottom sheet recipe: a solid panel up to 576px wide on the
/// bottom edge, with a 24px top radius, a 1px `gray7` frame open at the
/// bottom, and the floating shadow.
///
/// A 36 by 5px `gray8` grabber bar sits above a header with a 17px medium
/// title, a 13px `gray11` description and a quiet 32px close button. The
/// body scrolls below the header with 13px text; a `gray7` line fades in
/// under the header once it does. The sheet rests at 45% of the screen
/// height and grows with its content to 92%.
///
/// [highContrast], or the theme's switch, moves the frame, the grabber bar
/// and the header line to `gray10`.
class FortalBottomSheet extends StatelessWidget {
  const FortalBottomSheet({
    super.key,
    this.highContrast = false,
    this.style = const BottomSheetStyler.create(),
    this.child,
    this.title,
    this.description,
    this.onClose,
    this.closeLabel,
    this.showHandle = true,
    this.modal = true,
    this.semanticLabel,
  });

  final bool highContrast;

  final BottomSheetStyler style;

  final Widget? child;

  final String? title;

  final String? description;

  final VoidCallback? onClose;

  final String? closeLabel;

  final bool showHandle;

  final bool modal;

  final String? semanticLabel;

  @override
  Widget build(BuildContext _) {
    return RemixBottomSheet(
      style: fortalBottomSheetStyle(highContrast: highContrast, style: style),
      title: title,
      description: description,
      onClose: onClose,
      closeLabel: closeLabel,
      showHandle: showHandle,
      modal: modal,
      semanticLabel: semanticLabel,
      child: child,
    );
  }
}
