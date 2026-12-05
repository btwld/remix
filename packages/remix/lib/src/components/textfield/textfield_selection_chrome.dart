part of 'textfield.dart';

// Default magnifier and context menu for styled text fields. The raw
// NakedTextField stays headless; these defaults apply only when the caller
// passes no magnifierConfiguration or contextMenuBuilder.

/// The touch magnifier for [color], framed in the platform's shape.
///
/// iOS gets a pill outlined in [color] that does not zoom, as in Cupertino.
/// Android and Fuchsia get a rounded lens with a soft shadow that zooms
/// 1.25x, as in Material. Desktop platforms get no magnifier.
TextMagnifierConfiguration _remixMagnifierConfiguration(Color color) {
  switch (defaultTargetPlatform) {
    case TargetPlatform.iOS:
      return NakedTextMagnifier.configuration(
        size: const Size(80, 47.5),
        magnificationScale: 1,
        decoration: MagnifierDecoration(
          shape: RoundedRectangleBorder(
            side: BorderSide(color: color, width: 2),
            borderRadius: const BorderRadius.all(Radius.elliptical(60, 50)),
          ),
          shadows: const [
            BoxShadow(
              color: Color(0x19000000),
              blurRadius: 11,
              spreadRadius: 0.2,
              blurStyle: BlurStyle.outer,
            ),
          ],
        ),
      );
    case TargetPlatform.android:
    case TargetPlatform.fuchsia:
      return NakedTextMagnifier.configuration(
        size: const Size(77.37, 37.9),
        decoration: const MagnifierDecoration(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(40)),
          ),
          shadows: [
            BoxShadow(
              color: Color(0x19000000),
              offset: Offset(0, 2),
              blurRadius: 1.5,
              spreadRadius: 0.75,
            ),
          ],
        ),
      );
    case TargetPlatform.linux:
    case TargetPlatform.macOS:
    case TargetPlatform.windows:
      return TextMagnifierConfiguration.disabled;
  }
}

/// The Cut, Copy, Paste and Select All menu for a styled text field.
///
/// Buttons come from [EditableTextState.contextMenuButtonItems], so the menu
/// offers only the edits the field allows, plus any labelled custom items.
/// System actions such as Look Up, Search Web and Share are left out to keep
/// the touch menu on one row; pass a [RemixTextField.contextMenuBuilder] to
/// offer them. Touch platforms show a row above the selection; desktop
/// platforms show a column at the pointer.
Widget _remixTextFieldContextMenu(
  BuildContext context,
  EditableTextState editableTextState,
) {
  final items = editableTextState.contextMenuButtonItems;
  if (items.isEmpty) return const SizedBox.shrink();

  return _RemixTextFieldContextMenu(
    anchors: editableTextState.contextMenuAnchors,
    items: items,
  );
}

class _RemixTextFieldContextMenu extends StatelessWidget {
  const _RemixTextFieldContextMenu({
    required this.anchors,
    required this.items,
  });

  // Space between the selection and the menu. On iOS the start handle's dot
  // sits above the line, so the menu clears it.
  static double get _anchorGap =>
      defaultTargetPlatform == TargetPlatform.iOS ? 20 : 8;
  // Space kept between the menu and the screen edge.
  static const double _screenPadding = 8;

  final TextSelectionToolbarAnchors anchors;
  final List<ContextMenuButtonItem> items;

  static bool get _isDesktop => switch (defaultTargetPlatform) {
    TargetPlatform.macOS ||
    TargetPlatform.linux ||
    TargetPlatform.windows => true,
    _ => false,
  };

  static String _label(
    WidgetsLocalizations localizations,
    ContextMenuButtonItem item,
  ) {
    final label = item.label;
    if (label != null) return label;

    return switch (item.type) {
      ContextMenuButtonType.cut => localizations.cutButtonLabel,
      ContextMenuButtonType.copy => localizations.copyButtonLabel,
      ContextMenuButtonType.paste => localizations.pasteButtonLabel,
      ContextMenuButtonType.selectAll => localizations.selectAllButtonLabel,
      ContextMenuButtonType.lookUp ||
      ContextMenuButtonType.searchWeb ||
      ContextMenuButtonType.share ||
      ContextMenuButtonType.liveTextInput ||
      ContextMenuButtonType.delete ||
      ContextMenuButtonType.custom => '',
    };
  }

  @override
  Widget build(BuildContext context) {
    final localizations =
        Localizations.of<WidgetsLocalizations>(context, WidgetsLocalizations) ??
        const DefaultWidgetsLocalizations();
    final dark = MediaQuery.platformBrightnessOf(context) == Brightness.dark;
    final palette = _MenuPalette(dark: dark);
    final desktop = _isDesktop;

    final buttons = [
      for (final item in items)
        if (_label(localizations, item).isNotEmpty)
          _RemixTextFieldContextMenuButton(
            label: _label(localizations, item),
            onPressed: item.onPressed,
            palette: palette,
            desktop: desktop,
          ),
    ];
    if (buttons.isEmpty) return const SizedBox.shrink();

    final Widget menu = DecoratedBox(
      key: const ValueKey('remix-text-field-context-menu'),
      decoration: BoxDecoration(
        color: palette.surface,
        border: Border.all(color: palette.border),
        borderRadius: const BorderRadius.all(Radius.circular(8)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x29000000),
            offset: Offset(0, 4),
            blurRadius: 12,
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: desktop
            ? IntrinsicWidth(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: buttons,
                ),
              )
            // Wraps onto a second line when the screen is too narrow.
            : Wrap(children: buttons),
      ),
    );

    final padding = MediaQuery.paddingOf(context);
    final Offset primary = anchors.primaryAnchor;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        _screenPadding,
        padding.top + _screenPadding,
        _screenPadding,
        _screenPadding,
      ),
      child: CustomSingleChildLayout(
        delegate: desktop
            ? DesktopTextSelectionToolbarLayoutDelegate(
                anchor:
                    primary -
                    Offset(_screenPadding, padding.top + _screenPadding),
              )
            : TextSelectionToolbarLayoutDelegate(
                anchorAbove:
                    primary -
                    Offset(
                      _screenPadding,
                      padding.top + _screenPadding + _anchorGap,
                    ),
                anchorBelow:
                    (anchors.secondaryAnchor ?? primary) -
                    Offset(
                      _screenPadding,
                      padding.top + _screenPadding - _anchorGap,
                    ),
              ),
        child: menu,
      ),
    );
  }
}

class _MenuPalette {
  const _MenuPalette({required this.dark});

  final bool dark;

  Color get surface => dark ? const Color(0xFF26262B) : const Color(0xFFFFFFFF);
  Color get border => dark ? const Color(0x24FFFFFF) : const Color(0x1F000000);
  Color get text => dark ? const Color(0xFFF4F4F5) : const Color(0xFF18181B);
  Color get hover => dark ? const Color(0x1FFFFFFF) : const Color(0x0F000000);
  Color get pressed => dark ? const Color(0x33FFFFFF) : const Color(0x1F000000);
}

class _RemixTextFieldContextMenuButton extends StatelessWidget {
  const _RemixTextFieldContextMenuButton({
    required this.label,
    required this.onPressed,
    required this.palette,
    required this.desktop,
  });

  final String label;
  final VoidCallback? onPressed;
  final _MenuPalette palette;
  final bool desktop;

  @override
  Widget build(BuildContext context) {
    return NakedButton(
      onPressed: onPressed,
      enabled: onPressed != null,
      builder: (context, state, child) {
        final background = state.isPressed
            ? palette.pressed
            : state.isHovered || state.isFocused
            ? palette.hover
            : null;

        return DecoratedBox(
          decoration: BoxDecoration(
            color: background,
            borderRadius: const BorderRadius.all(Radius.circular(6)),
          ),
          child: child,
        );
      },
      child: Padding(
        padding: desktop
            ? const EdgeInsets.symmetric(horizontal: 10, vertical: 6)
            : const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Text(
          label,
          maxLines: 1,
          style: TextStyle(
            color: palette.text,
            fontSize: 14,
            height: 20 / 14,
            decoration: TextDecoration.none,
          ),
        ),
      ),
    );
  }
}
