part of 'menu.dart';

/// Base sealed class for all menu item types.
///
/// This ensures type safety and exhaustive pattern matching when
/// handling ordinary, checkbox, radio, submenu, section, and divider data.
sealed class RemixMenuItemData<T> {
  const RemixMenuItemData({this.key});

  /// Optional caller-owned identity for the rendered item root.
  final Key? key;
}

/// Data class representing a selectable menu item.
///
/// Used with [RemixMenu]'s items list to define selectable menu items.
final class RemixMenuItem<T> extends RemixMenuItemData<T> {
  /// The value associated with this menu item.
  /// Passed to onSelected callback when item is activated.
  final T value;

  /// The text label to display, or `null` for an icon-only item.
  final String? label;

  /// Icon to display before the label.
  final IconData? leadingIcon;

  /// Icon to display after the label.
  final IconData? trailingIcon;

  /// Text to display after the label, such as a keyboard shortcut or a count.
  ///
  /// Appears before [trailingIcon]. Style it with
  /// [MenuItemStyler.trailingText].
  final String? trailingText;

  /// Whether this item can be selected.
  final bool enabled;

  /// Whether the menu closes when this item is activated.
  final bool closeOnActivate;

  /// Optional accessible name.
  ///
  /// Defaults to [label], followed by [trailingText] on a new line when set.
  /// Icon-only items must provide this.
  final String? semanticLabel;

  /// Per-item visual style applied after [MenuStyler.item].
  final MenuItemStyler style;

  const RemixMenuItem({
    super.key,
    required this.value,
    this.label,
    this.leadingIcon,
    this.trailingIcon,
    this.trailingText,
    this.enabled = true,
    this.closeOnActivate = true,
    this.semanticLabel,
    this.style = const MenuItemStyler.create(),
  }) : assert(label != '', 'Item labels must not be empty'),
       assert(trailingText != '', 'Item trailing text must not be empty'),
       assert(semanticLabel != '', 'Item semantic labels must not be empty'),
       assert(
         label != null || leadingIcon != null || trailingIcon != null,
         'At least one of label or icon must be provided',
       ),
       assert(
         label != null || semanticLabel != null,
         'Icon-only menu items require a semanticLabel',
       );
}

/// A controlled checkbox item in a [RemixMenu].
///
/// Activation can invoke both the root [RemixMenu.onSelected] callback with
/// [value] and [onChanged] with the toggled checked value, in that order.
final class RemixMenuCheckboxItem<T> extends RemixMenuItemData<T> {
  const RemixMenuCheckboxItem({
    super.key,
    required this.value,
    required this.label,
    required this.checked,
    this.onChanged,
    this.leadingIcon,
    this.trailingIcon,
    this.trailingText,
    this.enabled = true,
    this.closeOnActivate = true,
    this.semanticLabel,
    this.style = const MenuItemStyler.create(),
  }) : assert(label != '', 'Item labels must not be empty'),
       assert(trailingText != '', 'Item trailing text must not be empty'),
       assert(semanticLabel != '', 'Item semantic labels must not be empty');

  /// The value reported to [RemixMenu.onSelected].
  final T value;

  /// The visible item label.
  final String label;

  /// The controlled checked state.
  final bool checked;

  /// Called with the toggled checked state after root selection is reported.
  final ValueChanged<bool>? onChanged;

  /// Optional icon before the label.
  final IconData? leadingIcon;

  /// Optional content icon in the trailing slot.
  final IconData? trailingIcon;

  /// Optional text after the label, such as a keyboard shortcut or a count.
  ///
  /// Appears before [trailingIcon]. Style it with
  /// [MenuItemStyler.trailingText].
  final String? trailingText;

  /// Whether the item participates in interaction.
  final bool enabled;

  /// Whether activation closes the complete menu hierarchy.
  final bool closeOnActivate;

  /// Optional accessible name.
  ///
  /// Defaults to [label], followed by [trailingText] on a new line when set.
  final String? semanticLabel;

  /// Per-item visual style applied after the menu-wide shared and checkbox
  /// item styles.
  final MenuItemStyler style;
}

/// A controlled mutually exclusive section in a [RemixMenu].
///
/// The list must not be mutated while a panel is being built. A panel takes an
/// immutable snapshot and requires [value] to match exactly one unique item.
/// The group is behavioral; configure menu-wide row visuals with
/// [MenuStyler.radioItem] or override an individual radio item's style.
final class RemixMenuRadioGroup<T> extends RemixMenuItemData<T> {
  const RemixMenuRadioGroup({
    super.key,
    required this.value,
    required this.items,
    this.onChanged,
    this.enabled = true,
  }) : assert(value != null, 'Radio group values must not be null');

  /// The non-null controlled selected value required by Naked.
  final T value;

  /// The radio items in this section.
  final List<RemixMenuRadioItem<T>> items;

  /// Called after root selection is reported, including for [value] itself.
  final ValueChanged<T>? onChanged;

  /// Whether every item in the group participates in interaction.
  final bool enabled;
}

/// A selectable item in a [RemixMenuRadioGroup].
final class RemixMenuRadioItem<T> {
  const RemixMenuRadioItem({
    this.key,
    required this.value,
    required this.label,
    this.leadingIcon,
    this.trailingIcon,
    this.trailingText,
    this.enabled = true,
    this.closeOnActivate = true,
    this.semanticLabel,
    this.style = const MenuItemStyler.create(),
  }) : assert(label != '', 'Item labels must not be empty'),
       assert(trailingText != '', 'Item trailing text must not be empty'),
       assert(semanticLabel != '', 'Item semantic labels must not be empty');

  /// Optional caller-owned identity for the rendered radio item root.
  final Key? key;

  /// The value reported to both root and group callbacks.
  final T value;

  /// The visible item label.
  final String label;

  /// Optional icon before the label.
  final IconData? leadingIcon;

  /// Optional content icon in the trailing slot.
  final IconData? trailingIcon;

  /// Optional text after the label, such as a keyboard shortcut or a count.
  ///
  /// Appears before [trailingIcon]. Style it with
  /// [MenuItemStyler.trailingText].
  final String? trailingText;

  /// Whether this item participates in interaction.
  final bool enabled;

  /// Whether activation closes the complete menu hierarchy.
  final bool closeOnActivate;

  /// Optional accessible name.
  ///
  /// Defaults to [label], followed by [trailingText] on a new line when set.
  final String? semanticLabel;

  /// Per-item visual style applied after the menu-wide shared and radio item
  /// styles.
  final MenuItemStyler style;
}

/// A recursively nestable submenu in a [RemixMenu].
///
/// The list must not be mutated while a panel is being built. Each nested
/// panel consumes an immutable snapshot independently from its parent.
final class RemixMenuSubmenu<T> extends RemixMenuItemData<T> {
  static const _defaultLtrPositioning = OverlayPositionConfig(
    side: OverlaySide.right,
    alignment: OverlayAlignment.start,
    sideOffset: 4,
  );
  static const _defaultRtlPositioning = OverlayPositionConfig(
    side: OverlaySide.left,
    alignment: OverlayAlignment.start,
    sideOffset: 4,
  );

  const RemixMenuSubmenu({
    super.key,
    required this.label,
    required this.items,
    this.leadingIcon,
    this.trailingIcon,
    this.trailingText,
    this.controller,
    this.enabled = true,
    this.hoverDelay = const Duration(milliseconds: 100),
    OverlayPositionConfig? positioning,
    this.focusNode,
    this.semanticLabel,
    this.onOpen,
    this.onClose,
    this.onOpenRequested,
    this.onCloseRequested,
    this.style = const MenuItemStyler.create(),
  }) : positioning = positioning ?? _defaultLtrPositioning,
       _usesDefaultPositioning = positioning == null,
       assert(label != '', 'Item labels must not be empty'),
       assert(trailingText != '', 'Item trailing text must not be empty'),
       assert(semanticLabel != '', 'Item semantic labels must not be empty');

  /// The visible submenu trigger label.
  final String label;

  /// The nested menu items.
  final List<RemixMenuItemData<T>> items;

  /// Optional icon before the label.
  final IconData? leadingIcon;

  /// Optional trailing icon replacing the default directional chevron.
  final IconData? trailingIcon;

  /// Optional text after the label, such as a count.
  ///
  /// Appears before the chevron or [trailingIcon]. Style it with
  /// [MenuItemStyler.trailingText].
  final String? trailingText;

  /// Optional controller for programmatic submenu control.
  final MenuController? controller;

  /// Whether the submenu trigger participates in interaction.
  final bool enabled;

  /// Delay before pointer hover opens or closes the submenu.
  final Duration hoverDelay;

  /// Child-panel placement relative to the submenu trigger.
  ///
  /// When omitted, the panel opens toward logical end: right in left-to-right
  /// layouts and left in right-to-left layouts. An explicit configuration
  /// keeps its physical [OverlayPositionConfig.side] in either direction.
  final OverlayPositionConfig positioning;

  final bool _usesDefaultPositioning;

  /// Optional caller-owned focus node for the submenu trigger.
  final FocusNode? focusNode;

  /// Optional accessible name.
  ///
  /// Defaults to [label], followed by [trailingText] on a new line when set.
  final String? semanticLabel;

  /// Called after the submenu opens.
  final VoidCallback? onOpen;

  /// Called after the submenu closes.
  final VoidCallback? onClose;

  /// Intercepts open requests, like [RemixMenu.onOpenRequested] for the root
  /// panel. The panel shows when `showOverlay` is called. When null, the
  /// submenu shows at once.
  final RawMenuAnchorOpenRequestedCallback? onOpenRequested;

  /// Intercepts close requests so the submenu can play an exit transition,
  /// like [RemixMenu.onCloseRequested] for the root panel.
  ///
  /// The panel stays mounted and [MenuController.isOpen] stays true until
  /// `hideOverlay` is called; then [onClose] runs and focus returns as usual.
  /// Until then, hover and keys do not reopen the submenu. When the whole menu
  /// closes, the submenu hides with the root panel. When null, the submenu
  /// hides at once.
  final RawMenuAnchorCloseRequestedCallback? onCloseRequested;

  /// Per-trigger visual style applied after the menu-wide shared and submenu
  /// item styles.
  final MenuItemStyler style;

  OverlayPositionConfig _resolvePositioning(TextDirection direction) =>
      _usesDefaultPositioning && direction == TextDirection.rtl
      ? _defaultRtlPositioning
      : positioning;
}

/// A labelled group of entries in a [RemixMenu], such as "Recent" or
/// "Density".
///
/// The [label] is a heading row above [items]. It cannot be focused, selected
/// or activated, so keyboard navigation moves past it. Assistive technology
/// reads the section as one group named [label] that holds its items.
/// Style the heading menu-wide with [MenuStyler.sectionLabel], which merges
/// after [MenuStyler.item], or per section with [labelStyle].
///
/// The list must not be mutated while a panel is being built.
///
/// ```dart
/// RemixMenu<String>(
///   trigger: const RemixMenuTrigger(label: 'Workspace'),
///   items: const [
///     RemixMenuSection(
///       label: 'Recent',
///       items: [
///         RemixMenuItem(value: 'alpha', label: 'Alpha'),
///         RemixMenuItem(value: 'beta', label: 'Beta'),
///       ],
///     ),
///   ],
///   onSelected: (value) => debugPrint(value),
/// )
/// ```
final class RemixMenuSection<T> extends RemixMenuItemData<T> {
  const RemixMenuSection({
    super.key,
    required this.label,
    required this.items,
    this.labelStyle = const MenuItemStyler.create(),
  }) : assert(label != '', 'Section labels must not be empty');

  /// The visible heading and the group's accessible name.
  final String label;

  /// The entries in this section.
  final List<RemixMenuItemData<T>> items;

  /// Heading style applied after the menu-wide shared and section-label
  /// styles.
  final MenuItemStyler labelStyle;
}

/// Data class representing a menu divider.
///
/// Used with [RemixMenu]'s items list to visually separate groups of items.
final class RemixMenuDivider<T> extends RemixMenuItemData<T> {
  const RemixMenuDivider({super.key});
}

/// An overlay menu configured with trigger and item data.
/// All styling is centralized in [MenuStyler] and passed directly to children.
///
/// ## Example
///
/// ```dart
/// // Simple usage - controller created automatically
/// RemixMenu<String>(
///   trigger: RemixMenuTrigger(label: 'Options', icon: Icons.more_vert),
///   items: <RemixMenuItemData<String>>[
///     RemixMenuItem(value: 'copy', label: 'Copy', leadingIcon: Icons.copy),
///     RemixMenuItem(value: 'paste', label: 'Paste', leadingIcon: Icons.paste),
///     RemixMenuDivider(),
///     RemixMenuItem(value: 'delete', label: 'Delete', leadingIcon: Icons.delete),
///   ],
///   onSelected: (value) => debugPrint('Selected: $value'),
/// )
///
/// // Advanced usage - provide controller for programmatic control
/// final menuController = MenuController();
/// RemixMenu<String>(
///   controller: menuController,
///   trigger: RemixMenuTrigger(label: 'Options'),
///   items: [...],
///   onSelected: (value) => debugPrint(value),
/// )
///
/// // Custom visual content — builder output must not be a nested button
/// RemixMenu<String>(
///   trigger: RemixMenuTrigger.builder(
///     label: 'Account menu',
///     builder: (context, state, defaultTrigger) => const Text('LF'),
///   ),
///   items: [...],
/// )
///
/// // A real button as the trigger
/// RemixMenu<String>(
///   trigger: RemixMenuTrigger.control(
///     builder: (context, menu) => RemixButton(
///       label: 'Actions',
///       focusNode: menu.focusNode,
///       onPressed: menu.toggle,
///     ),
///   ),
///   items: [...],
/// )
/// ```
class RemixMenu<T> extends StatefulWidget {
  const RemixMenu({
    super.key,
    required this.trigger,
    required this.items,
    this.controller,
    this.onSelected,
    this.onOpen,
    this.onClose,
    this.onCanceled,
    this.onOpenRequested,
    this.onCloseRequested,
    this.consumeOutsideTaps = true,
    this.useRootOverlay = false,
    this.closeOnClickOutside = true,
    this.triggerFocusNode,
    OverlayPositionConfig? positioning,
    this.semanticLabel,
    this.excludeSemantics = false,
    this.style = const MenuStyler.create(),
    this.styleSpec,
  }) : positioning = positioning ?? const OverlayPositionConfig(),
       _usesDefaultPositioning = positioning == null;

  /// Trigger configuration for the menu's button.
  ///
  /// A configuration object, not a widget. Use [RemixMenuTrigger] for the
  /// standard label/icon surface, [RemixMenuTrigger.builder] for custom visual
  /// content, or [RemixMenuTrigger.control] for a caller-owned button.
  final RemixMenuTrigger trigger;

  /// The declarative ordinary, compound, submenu, section, and divider data.
  final List<RemixMenuItemData<T>> items;

  /// Optional controller for programmatic control of the menu state.
  /// If not provided, an internal controller will be created automatically.
  final MenuController? controller;

  /// Called when an item is selected.
  final ValueChanged<T>? onSelected;

  /// Called when the menu opens.
  final VoidCallback? onOpen;

  /// Called when the menu closes.
  final VoidCallback? onClose;

  /// Called when the menu closes without a selection.
  final VoidCallback? onCanceled;

  /// Open/close interceptors (for example, to drive animations).
  ///
  /// A [MenuStyler.panelTransition] runs inside these: the open transition
  /// starts when `showOverlay` mounts the panel, and the `hideOverlay` passed to
  /// [onCloseRequested] plays the exit transition before the panel hides.
  /// Without a transition they behave as before.
  final RawMenuAnchorOpenRequestedCallback? onOpenRequested;

  final RawMenuAnchorCloseRequestedCallback? onCloseRequested;

  /// Whether taps outside the overlay close the menu.
  final bool closeOnClickOutside;

  /// Whether outside taps on the trigger are consumed.
  final bool consumeOutsideTaps;

  /// Whether to target the root overlay instead of the nearest ancestor.
  final bool useRootOverlay;

  /// Optional focus node for the trigger.
  ///
  /// A [RemixMenuTrigger.control] receives it as
  /// [RemixMenuTriggerHandle.focusNode]; without one the menu owns a node for
  /// the control.
  final FocusNode? triggerFocusNode;

  /// Where the panel opens relative to the trigger.
  ///
  /// When omitted, the style's [MenuSpec.positioning] applies, and without
  /// one the panel opens below the trigger, aligned to its start.
  final OverlayPositionConfig positioning;

  final bool _usesDefaultPositioning;

  /// The semantic label for the menu trigger.
  ///
  /// Standard triggers keep descendant-derived names unless this is set.
  /// Builder-backed triggers use this value when set and otherwise fall back
  /// to [RemixMenuTrigger.label]. Must be null for a
  /// [RemixMenuTrigger.control], whose button owns its label.
  final String? semanticLabel;

  /// Whether to hide the menu trigger from the semantic tree.
  ///
  /// Naked applies this to the trigger only. The overlay content is mounted
  /// into the ambient [Overlay], a sibling subtree that `ExcludeSemantics`
  /// cannot reach, so an open menu keeps announcing its items.
  final bool excludeSemantics;

  /// The style configuration for the menu.
  final MenuStyler style;

  /// Optional raw style spec that bypasses fluent style resolution.
  final MenuSpec? styleSpec;

  static final styleFrom = MenuStyler.new;

  @override
  State<RemixMenu<T>> createState() => _RemixMenuState<T>();
}

class _RemixMenuState<T> extends State<RemixMenu<T>>
    with SingleTickerProviderStateMixin {
  late final MenuController _internalController;
  late final _panelTransition = RemixPanelTransitionHandle(vsync: this);
  late final _triggerContentKey = GlobalKey();
  FocusNode? _ownedControlFocusNode;

  @override
  void initState() {
    super.initState();
    _internalController = widget.controller ?? MenuController();
  }

  @override
  void dispose() {
    _panelTransition.dispose();
    _ownedControlFocusNode?.dispose();
    super.dispose();
  }

  // Note: MenuController doesn't require disposal - it's not a ChangeNotifier

  MenuStyler _buildStyle() {
    return MenuStyler()
        .trigger(MenuTriggerStyler().mainAxisSize(.min))
        .overlay(_menuPanelBaseStyle)
        .merge(widget.style);
  }

  MenuController get _effectiveController =>
      widget.controller ?? _internalController;

  FocusNode get _controlFocusNode =>
      widget.triggerFocusNode ??
      (_ownedControlFocusNode ??= FocusNode(debugLabel: 'RemixMenu control'));

  String? get _resolvedTriggerSemanticLabel {
    if (widget.trigger.builder == null) {
      return widget.semanticLabel;
    }
    return widget.semanticLabel ?? widget.trigger.label;
  }

  Widget _buildDefaultTrigger(MenuTriggerSpec triggerSpec) {
    return RemixFlexBoxAdapter(
      styleSpec: triggerSpec.container,
      direction: Axis.horizontal,
      containerEffects: triggerSpec.containerEffects,
      children: [
        if (widget.trigger.icon != null)
          StyledIcon(icon: widget.trigger.icon!, styleSpec: triggerSpec.icon),
        Flexible(
          child: StyledText(
            widget.trigger.label!,
            styleSpec: triggerSpec.label,
          ),
        ),
        if (widget.trigger.trailingIcon != null ||
            triggerSpec.trailingIcon.spec.icon != null)
          StyledIcon(
            icon: widget.trigger.trailingIcon,
            styleSpec: triggerSpec.trailingIcon,
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final style = _buildStyle();
    final control = widget.trigger.control;
    assert(
      control == null || widget.semanticLabel == null,
      'RemixMenu.semanticLabel does not apply to RemixMenuTrigger.control; '
      'give the control its own label.',
    );

    final anchor = NakedMenu<T>(
      overlayBuilder: (context, info) => RemixAnchorScope(
        width: info.anchorRect.width,
        child: _RemixMenuPanel<T>(
          info: info,
          style: style,
          styleSpec: widget.styleSpec,
          transition: _panelTransition,
          items: widget.items,
          hasRootSelectionCallback: widget.onSelected != null,
        ),
      ),
      controller: _effectiveController,
      onSelected: widget.onSelected,
      onOpen: widget.onOpen,
      onClose: widget.onClose,
      onCanceled: widget.onCanceled,
      onOpenRequested: (position, showOverlay) =>
          _panelTransition.openRequested(
            position,
            showOverlay,
            widget.onOpenRequested,
            isOpen: () => _effectiveController.isOpen,
          ),
      onCloseRequested: (hideOverlay) =>
          _panelTransition.closeRequested(hideOverlay, widget.onCloseRequested),
      consumeOutsideTaps: widget.consumeOutsideTaps,
      useRootOverlay: widget.useRootOverlay,
      closeOnClickOutside: widget.closeOnClickOutside,
      openOnTap: control == null,
      triggerFocusNode: control == null
          ? widget.triggerFocusNode
          : _controlFocusNode,
      positioning: widget._usesDefaultPositioning
          ? _styledMenuPositioning(context, style, widget.styleSpec) ??
                widget.positioning
          : widget.positioning,
      constrainToAvailableSpace: true,
      semanticLabel: _resolvedTriggerSemanticLabel,
      excludeSemantics: widget.excludeSemantics,
      // Render trigger from RemixMenuTrigger data
      builder: (context, state, _) {
        if (control != null) {
          return control(
            context,
            RemixMenuTriggerHandle._(
              isOpen: state.isOpen,
              controller: _effectiveController,
              focusNode: _controlFocusNode,
              isExiting: () => _panelTransition.isExiting,
            ),
          );
        }

        final controller = NakedMenuState.controllerOf(context);
        // The trigger reads as selected while the menu is open and not yet
        // closing, so an open style reverses as soon as the exit starts.
        return FocusVisibilityScope(
          child: ListenableBuilder(
            listenable: Listenable.merge([controller, _panelTransition]),
            builder: (context, _) => WidgetStateProvider(
              states: {
                ...controller.value,
                if (state.isOpen && !_panelTransition.isExiting)
                  WidgetState.selected,
              },
              child: RemixStyleSpecBuilder<MenuSpec>(
                style: style,
                styleSpec: widget.styleSpec,
                builder: (context, spec) {
                  return StyleSpecBuilder(
                    // Mix otherwise reuses the previous timing when the
                    // preference and a hover or press change in one frame.
                    key: ValueKey(remixReducedMotionOf(context)),
                    styleSpec: remixReducedMotionSpec(context, spec.trigger),
                    builder: (context, triggerSpec) {
                      final defaultTrigger = _buildDefaultTrigger(triggerSpec);
                      final triggerBuilder = widget.trigger.builder;
                      if (triggerBuilder == null) {
                        return defaultTrigger;
                      }
                      // Keep custom content mounted across driver changes.
                      return KeyedSubtree(
                        key: _triggerContentKey,
                        child: triggerBuilder(context, state, defaultTrigger),
                      );
                    },
                  );
                },
              ),
            ),
          ),
        );
      },
    );
    return _panelTransition.wrapAnchor(anchor);
  }
}

final _menuPanelBaseStyle = FlexBoxStyler()
    .mainAxisSize(.min)
    .wrap(.intrinsicWidth());

// Reads only the positioning property: resolving the whole menu style here
// would build item styles outside the overlay that scopes them.
OverlayPositionConfig? _styledMenuPositioning(
  BuildContext context,
  MenuStyler style,
  MenuSpec? styleSpec,
) {
  if (styleSpec != null) return styleSpec.positioning;
  final inherited = Style.maybeOf<MenuSpec>(context);
  final effective = inherited is MenuStyler ? inherited.merge(style) : style;
  return MixOps.resolve(context, effective.$positioning);
}

/// The styled panel of a [RemixMenu] or [RemixContextMenu]: the overlay box,
/// its transition, and the item rows.
class _RemixMenuPanel<T> extends StatelessWidget {
  const _RemixMenuPanel({
    super.key,
    required this.info,
    required this.style,
    required this.styleSpec,
    required this.transition,
    required this.items,
    required this.hasRootSelectionCallback,
  });

  final RawMenuOverlayInfo info;
  final MenuStyler style;
  final MenuSpec? styleSpec;
  final RemixPanelTransitionHandle transition;
  final List<RemixMenuItemData<T>> items;
  final bool hasRootSelectionCallback;

  @override
  Widget build(BuildContext context) {
    final position = info.position;
    return RemixStyleSpecBuilder<MenuSpec>(
      style: style,
      styleSpec: styleSpec,
      builder: (context, spec) {
        final inherited = Style.maybeOf<MenuSpec>(context);
        final effectiveStyle = inherited is MenuStyler
            ? inherited.merge(style)
            : style;
        return RemixPanelTransitionHost(
          handle: transition,
          transition: spec.panelTransition,
          anchorRect: info.anchorRect,
          openPosition: position == null
              ? null
              : info.anchorRect.topLeft + position,
          child: _RemixMenuItemsPanel<T>(
            itemTransition: spec.itemTransition,
            panelAnimation: transition,
            items: items,
            overlayStyleSpec: spec.overlay,
            containerEffects: spec.containerEffects,
            dividerStyleSpec: spec.divider,
            hasRootSelectionCallback: hasRootSelectionCallback,
            itemStyles: styleSpec == null
                ? _RemixMenuItemStyles.fromStyler(effectiveStyle)
                : _RemixMenuItemStyles.fromSpec(spec),
          ),
        );
      },
    );
  }
}

enum _RemixMenuItemKind { ordinary, checkbox, radio, submenu, sectionLabel }

/// The row's accessible name: an explicit [semanticLabel] wins; otherwise the
/// visible [label] and [trailingText], one per line, so a shortcut is read.
String _semanticLabelOf(
  String? semanticLabel,
  String? label,
  String? trailingText,
) => semanticLabel ?? [?label, ?trailingText].join('\n');

/// Carries either unresolved fluent styles or one fully resolved raw spec.
///
/// Keeping the complete menu style together makes the base-to-semantic merge
/// order explicit without threading a parallel set of fields through every
/// recursive submenu panel.
final class _RemixMenuItemStyles {
  const _RemixMenuItemStyles.fromStyler(MenuStyler this.styler) : spec = null;

  const _RemixMenuItemStyles.fromSpec(MenuSpec this.spec) : styler = null;

  final MenuStyler? styler;
  final MenuSpec? spec;

  StyleSpec<MenuItemSpec> resolve(
    BuildContext context,
    _RemixMenuItemKind kind,
    MenuItemStyler itemStyle,
  ) {
    final resolvedSpec = spec;
    if (resolvedSpec != null) {
      return switch (kind) {
        .ordinary => resolvedSpec.item,
        .checkbox => resolvedSpec.checkboxItem ?? resolvedSpec.item,
        .radio => resolvedSpec.radioItem ?? resolvedSpec.item,
        .submenu => resolvedSpec.submenuItem ?? resolvedSpec.item,
        .sectionLabel => resolvedSpec.sectionLabel ?? resolvedSpec.item,
      };
    }

    return _MenuItemProjection(
      styler!,
      kind,
      itemStyle,
    ).build(context).spec.item;
  }
}

/// Projects an item only after Mix has merged the menu's active variants.
final class _MenuItemProjection extends MenuStyler {
  _MenuItemProjection(this.source, this.kind, this.itemStyle)
    : super.create(variants: source.$variants);

  final MenuStyler source;
  final _RemixMenuItemKind kind;
  final MenuItemStyler itemStyle;

  @override
  MenuStyler merge(MenuStyler? other) =>
      _MenuItemProjection(source.merge(other), kind, itemStyle);

  @override
  StyleSpec<MenuSpec> resolve(BuildContext context) {
    final semanticStyle = switch (kind) {
      .ordinary => null,
      .checkbox => source.$checkboxItem,
      .radio => source.$radioItem,
      .submenu => source.$submenuItem,
      .sectionLabel => source.$sectionLabel,
    };
    final mergedStyle = MixOps.merge(
      MixOps.merge(source.$item, semanticStyle),
      Prop.maybeMix<StyleSpec<MenuItemSpec>>(itemStyle),
    );
    return StyleSpec(
      spec: MenuSpec(
        item:
            MixOps.resolve(context, mergedStyle) ??
            const StyleSpec(spec: MenuItemSpec()),
      ),
    );
  }

  @override
  List<Object?> get props => [source, kind, itemStyle];
}

/// One renderer intentionally serves root and recursive submenu overlays so
/// item, divider, decoration, and choice-row layout cannot drift.
class _RemixMenuItemsPanel<T> extends StatelessWidget {
  const _RemixMenuItemsPanel({
    this.itemTransition,
    this.panelAnimation,
    required this.items,
    required this.overlayStyleSpec,
    required this.containerEffects,
    required this.dividerStyleSpec,
    required this.hasRootSelectionCallback,
    required this.itemStyles,
  });

  /// Only the root panel passes these; submenu entries are never wrapped.
  final RemixMenuItemTransition? itemTransition;
  final RemixPanelTransitionHandle? panelAnimation;

  final List<RemixMenuItemData<T>> items;
  final StyleSpec<FlexBoxSpec> overlayStyleSpec;
  final RemixBoxEffectsSpec? containerEffects;
  final StyleSpec<DividerSpec> dividerStyleSpec;
  final bool hasRootSelectionCallback;
  final _RemixMenuItemStyles itemStyles;

  @override
  Widget build(BuildContext context) {
    final snapshot = List<RemixMenuItemData<T>>.unmodifiable(items);
    final hasChoiceItems = _hasChoiceItems(snapshot);

    final rows = snapshot
        .map((item) => _buildEntry(context, item, hasChoiceItems))
        .toList(growable: false);
    final transition = itemTransition;

    return RemixFlexBoxAdapter(
      styleSpec: overlayStyleSpec,
      direction: Axis.vertical,
      containerEffects: containerEffects,
      scrollable: true,
      children: transition == null
          ? rows
          : [
              for (final (index, entry) in rows.indexed)
                KeyedSubtree(
                  // The caller's key belongs to the entry alone.
                  key: entry.key == null ? null : ValueKey(entry.key),
                  child: transition.builder(
                    context,
                    RemixMenuItemTransitionInfo(
                      animation:
                          panelAnimation?.animation ?? kAlwaysCompleteAnimation,
                      index: index,
                      count: rows.length,
                    ),
                    entry,
                  ),
                ),
            ],
    );
  }

  /// Whether any row in the panel, including rows inside sections, reserves
  /// the leading choice slot.
  static bool _hasChoiceItems<T>(Iterable<RemixMenuItemData<T>> items) =>
      items.any(
        (item) => switch (item) {
          RemixMenuCheckboxItem<T>() || RemixMenuRadioGroup<T>() => true,
          RemixMenuSection<T>(:final items) => _hasChoiceItems(items),
          _ => false,
        },
      );

  Widget _buildEntry(
    BuildContext context,
    RemixMenuItemData<T> item,
    bool reserveChoiceSlot,
  ) {
    return switch (item) {
      RemixMenuItem<T>() => _buildOrdinaryItem(item, reserveChoiceSlot),
      RemixMenuCheckboxItem<T>() => _buildCheckboxItem(item, reserveChoiceSlot),
      RemixMenuRadioGroup<T>() => _buildRadioGroup(item, reserveChoiceSlot),
      RemixMenuSubmenu<T>() => _buildSubmenu(context, item, reserveChoiceSlot),
      RemixMenuSection<T>() => _buildSection(context, item, reserveChoiceSlot),
      RemixMenuDivider<T>() => StyleSpecBuilder(
        key: item.key,
        styleSpec: dividerStyleSpec,
        builder: (context, dividerSpec) => RemixDivider(styleSpec: dividerSpec),
      ),
    };
  }

  /// Stacks grouped rows with the panel's own spacing and direction, so a
  /// group never changes the layout.
  Widget _group(List<Widget> children) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: overlayStyleSpec.spec.flex?.spec.spacing ?? 0,
      verticalDirection:
          overlayStyleSpec.spec.flex?.spec.verticalDirection ??
          VerticalDirection.down,
      children: children,
    );
  }

  Widget _buildOrdinaryItem(RemixMenuItem<T> item, bool reserveChoiceSlot) {
    return NakedMenuItem<T>(
      key: item.key,
      value: item.value,
      enabled: item.enabled,
      semanticLabel: _semanticLabelOf(
        item.semanticLabel,
        item.label,
        item.trailingText,
      ),
      closeOnActivate: item.closeOnActivate,
      builder: (context, state, _) => _RemixMenuItemContent(
        // An icon-only row keeps an empty label line, so it is as tall as
        // labeled rows.
        label: item.label ?? '',
        leadingIcon: item.leadingIcon,
        trailingIcon: item.trailingIcon,
        trailingText: item.trailingText,
        style: item.style,
        kind: .ordinary,
        controller: NakedMenuItemState.controllerOf<T>(context),
        reserveChoiceSlot: reserveChoiceSlot,
        itemStyles: itemStyles,
      ),
    );
  }

  Widget _buildSection(
    BuildContext context,
    RemixMenuSection<T> section,
    bool reserveChoiceSlot,
  ) {
    final entries = List<RemixMenuItemData<T>>.unmodifiable(section.items);
    assert(entries.isNotEmpty, 'Menu sections must contain at least one item');

    // One node, named by the heading, that holds the section's items. Flutter
    // web exposes a labelled node with children as an ARIA group, which a
    // menu may own; a heading role would not be. The visible heading is
    // excluded so the name is read once.
    return Semantics(
      key: section.key,
      container: true,
      explicitChildNodes: true,
      label: section.label,
      child: _group([
        ExcludeSemantics(
          child: _RemixMenuItemContent(
            label: section.label,
            style: section.labelStyle,
            kind: .sectionLabel,
            controller: null,
            reserveChoiceSlot: reserveChoiceSlot,
            itemStyles: itemStyles,
          ),
        ),
        for (final entry in entries)
          _buildEntry(context, entry, reserveChoiceSlot),
      ]),
    );
  }

  Widget _buildCheckboxItem(
    RemixMenuCheckboxItem<T> item,
    bool reserveChoiceSlot,
  ) {
    return NakedMenuCheckboxItem<T>(
      key: item.key,
      value: item.value,
      checked: item.checked,
      onChanged: item.onChanged,
      // Deliberate duplication of Naked's enabled formula: Naked's root menu
      // scope installs an internal selection handler even when the public
      // onSelected is null, so its own callback guard can never disable an
      // item. Remix must gate on the public callbacks itself.
      enabled:
          item.enabled && (item.onChanged != null || hasRootSelectionCallback),
      semanticLabel: _semanticLabelOf(
        item.semanticLabel,
        item.label,
        item.trailingText,
      ),
      closeOnActivate: item.closeOnActivate,
      builder: (context, state, _) => _RemixMenuItemContent(
        label: item.label,
        leadingIcon: item.leadingIcon,
        trailingIcon: item.trailingIcon,
        trailingText: item.trailingText,
        showIndicator: item.checked,
        style: item.style,
        kind: .checkbox,
        controller: NakedMenuItemState.controllerOf<T>(context),
        reserveChoiceSlot: reserveChoiceSlot,
        itemStyles: itemStyles,
      ),
    );
  }

  Widget _buildRadioGroup(
    RemixMenuRadioGroup<T> group,
    bool reserveChoiceSlot,
  ) {
    final radioItems = List<RemixMenuRadioItem<T>>.unmodifiable(group.items);
    assert(
      radioItems.isNotEmpty,
      'Radio groups must contain at least one item',
    );
    assert(
      radioItems.map((item) => item.value).toSet().length == radioItems.length,
      'Radio group item values must be unique',
    );
    assert(
      radioItems.where((item) => item.value == group.value).length == 1,
      'A radio group value must match exactly one item',
    );

    return NakedMenuRadioGroup<T>(
      key: group.key,
      value: group.value,
      onChanged: group.onChanged,
      enabled: group.enabled,
      child: _group(
        radioItems
            .map(
              (item) => NakedMenuRadioItem<T>(
                key: item.key,
                value: item.value,
                // Same public-callback gate as checkbox items; see
                // _buildCheckboxItem for why Naked cannot own this.
                enabled:
                    item.enabled &&
                    (group.onChanged != null || hasRootSelectionCallback),
                semanticLabel: _semanticLabelOf(
                  item.semanticLabel,
                  item.label,
                  item.trailingText,
                ),
                closeOnActivate: item.closeOnActivate,
                builder: (context, state, _) => _RemixMenuItemContent(
                  label: item.label,
                  leadingIcon: item.leadingIcon,
                  trailingIcon: item.trailingIcon,
                  trailingText: item.trailingText,
                  showIndicator: item.value == group.value,
                  style: item.style,
                  kind: .radio,
                  controller: NakedMenuItemState.controllerOf<T>(context),
                  reserveChoiceSlot: reserveChoiceSlot,
                  itemStyles: itemStyles,
                ),
              ),
            )
            .toList(growable: false),
      ),
    );
  }

  Widget _buildSubmenu(
    BuildContext context,
    RemixMenuSubmenu<T> submenu,
    bool reserveChoiceSlot,
  ) {
    return NakedMenuSubmenu<T>(
      key: submenu.key,
      controller: submenu.controller,
      enabled: submenu.enabled,
      hoverDelay: submenu.hoverDelay,
      positioning: submenu._resolvePositioning(Directionality.of(context)),
      focusNode: submenu.focusNode,
      semanticLabel: _semanticLabelOf(
        submenu.semanticLabel,
        submenu.label,
        submenu.trailingText,
      ),
      onOpen: submenu.onOpen,
      onClose: submenu.onClose,
      onOpenRequested: submenu.onOpenRequested,
      onCloseRequested: submenu.onCloseRequested,
      overlayBuilder: (context, info) => _RemixMenuItemsPanel<T>(
        items: submenu.items,
        overlayStyleSpec: overlayStyleSpec,
        containerEffects: containerEffects,
        dividerStyleSpec: dividerStyleSpec,
        hasRootSelectionCallback: hasRootSelectionCallback,
        itemStyles: itemStyles,
      ),
      builder: (context, state, _) => _RemixMenuItemContent(
        label: submenu.label,
        leadingIcon: submenu.leadingIcon,
        trailingIcon: submenu.trailingIcon,
        trailingText: submenu.trailingText,
        submenuOpen: state.isOpen,
        style: submenu.style,
        kind: .submenu,
        controller: NakedMenuState.controllerOf(context),
        reserveChoiceSlot: reserveChoiceSlot,
        itemStyles: itemStyles,
      ),
    );
  }
}

class _RemixMenuItemContent extends StatelessWidget {
  const _RemixMenuItemContent({
    required this.label,
    required this.style,
    required this.kind,
    required this.controller,
    required this.reserveChoiceSlot,
    required this.itemStyles,
    this.leadingIcon,
    this.trailingIcon,
    this.trailingText,
    this.showIndicator = false,
    this.submenuOpen = false,
  });

  static const _defaultIndicatorSize = 9.0;

  final String label;
  final IconData? leadingIcon;
  final IconData? trailingIcon;
  final String? trailingText;
  final bool showIndicator;
  final bool submenuOpen;
  final MenuItemStyler style;
  final _RemixMenuItemKind kind;

  /// The row's interaction states, or `null` for a section heading, which
  /// has none.
  final WidgetStatesController? controller;
  final bool reserveChoiceSlot;
  final _RemixMenuItemStyles itemStyles;

  StyleSpec<MenuItemSpec> _resolveStyle(BuildContext context) =>
      itemStyles.resolve(context, kind, style);

  @override
  Widget build(BuildContext context) {
    final controller = this.controller;
    if (controller == null) return _buildStyled(const <WidgetState>{});

    // Keeps onFocusVisible item styles in step with pointer and keyboard
    // input, which the manual WidgetStateProvider below does not track.
    return FocusVisibilityScope(
      child: ListenableBuilder(
        listenable: controller,
        builder: (context, child) => _buildStyled({
          ...controller.value,
          if (submenuOpen) WidgetState.selected,
        }),
      ),
    );
  }

  Widget _buildStyled(Set<WidgetState> states) {
    return WidgetStateProvider(
      states: states,
      child: Builder(
        builder: (context) => StyleSpecBuilder<MenuItemSpec>(
          styleSpec: _resolveStyle(context),
          builder: (context, spec) => _buildRow(context, spec),
        ),
      ),
    );
  }

  Widget _buildRow(BuildContext context, MenuItemSpec spec) {
    final flexSpec = spec.container.spec.flex?.spec;
    final itemAxis = flexSpec?.direction ?? Axis.horizontal;
    final indicatorSize = spec.indicator.spec.size ?? _defaultIndicatorSize;
    final indicatorSpec = spec.indicator.spec.size == null
        ? spec.indicator.copyWith(
            spec: spec.indicator.spec.copyWith(size: indicatorSize),
          )
        : spec.indicator;

    Widget? trailing;
    if (trailingIcon != null) {
      trailing = StyledIcon(icon: trailingIcon!, styleSpec: spec.trailingIcon);
    } else if (kind == .submenu) {
      trailing = RemixPathIcon(
        key: ValueKey('remix-menu-submenu-chevron-$label'),
        glyph: RemixPathGlyph.thickChevronRight,
        styleSpec: spec.trailingIcon,
        matchTextDirection: true,
      );
    }

    return RemixFlexBoxAdapter(
      styleSpec: spec.container,
      containerEffects: spec.containerEffects,
      children: [
        if (reserveChoiceSlot)
          Visibility.maintain(
            visible: showIndicator,
            child: RemixPathIcon(
              key: ValueKey('remix-menu-indicator-$label'),
              glyph: RemixPathGlyph.thickCheck,
              styleSpec: indicatorSpec,
            ),
          ),
        if (leadingIcon != null)
          StyledIcon(icon: leadingIcon!, styleSpec: spec.leadingIcon),
        if (itemAxis == Axis.horizontal)
          Expanded(child: StyledText(label, styleSpec: spec.label))
        else
          StyledText(label, styleSpec: spec.label),
        if (trailingText case final text?)
          // Starts from the label's text style; `trailingText` overrides it.
          DefaultTextStyle.merge(
            style: spec.label.spec.style,
            child: StyledText(text, styleSpec: spec.trailingText),
          ),
        if (trailing != null) trailing,
      ],
    );
  }
}
