# naked_ui

A Flutter UI library for headless widgets. No styling, just behavior. Build custom UIs with full semantics and observable states like hovered, focused, pressed, dragged, and others.

Naked UI uses Flutter's widget primitives and does not require a Material host.

## Features

- No styling: Completely naked components for total design control.
- Full semantics: Built-in accessibility for screen readers and assistive tools.
- Observable states: Track hover, focus, drag, and more.
- Builder APIs: Composable widgets for custom UI logic.

## Documentation

📚 **[View full documentation](https://fluttermix.com/naked-ui/docs/)**

Explore the [Naked UI website](https://fluttermix.com/naked-ui/) for an overview,
or see the [documentation source](../../naked_ui_docs/README.md) to contribute.

## Supported Components

- NakedButton — button interactions (hover, press, focus)
- NakedCalendar / NakedCalendarDay — controlled civil-date selection with keyboard navigation and discoverable unavailable days
- NakedRangeCalendar / CivilDateRange — complete inclusive ranges with a local draft and unavailable-interior checks over the shared calendar engine
- NakedLink — link semantics and Enter-only activation
- NakedListbox — visible single- or multi-selection with keyboard focus independent of selection
- NakedCheckbox — toggle behavior and semantics
- NakedCheckboxGroup / NakedCheckboxGroupItem — controlled multi-selection with independent checkbox options
- NakedCombobox — autocomplete field on Flutter's RawAutocomplete
- NakedRadio / NakedRadioGroup — single‑select radio on RawRadio with group management
- NakedSelect — caller-controlled selection and controlled/uncontrolled opening with keyboard navigation
- NakedResizablePanels — panes resized through focusable handles by drag or keyboard, with caller-owned sizes
- NakedNumberField — spin button behavior for a caller-built numeric editor and step controls: bounds, steps, keys, and draft commits
- NakedScrollbar — styleable scrollbar thumb and track
- NakedSearchField — clearable search input behavior for a caller-built editor, with focus restoration and IME-safe Escape
- NakedTagInput / NakedTagInputTag — commits typed text into a caller-owned tag list, with keyboard picking and a remove action per tag
- NakedSlider — arbitrary multi-thumb slider with per-thumb focus + semantics
- NakedAreaSlider — two-axis slider: one thumb moved across an area by pointer or keys
- NakedTextField — headless text input on EditableText with observable interaction states
- NakedTextMagnifier — headless text magnifier on RawMagnifier with line-jump animation
- NakedToggle / NakedToggleGroup — toggle button or switch behavior and single-select groups
- NakedTabs — tablist + roving focus
- NakedAccordion — expandable/collapsible sections
- NakedDisclosure — standalone show/hide button and panel
- NakedMenu — anchored menu with checkbox/radio items + recursive submenus
- NakedContextMenu — menu opened at the pointer by right click, long press, or the menu key
- NakedMenubar — menu bar that closes sibling menus and moves with the arrow keys
- NakedToolbar — one Tab stop and horizontal arrow-key focus for existing actions
- NakedTree — nested rows with roving focus, caller-owned expansion and single selection, and expand and collapse keys
- NakedDialog — normal and alert dialog (`showNakedAlertDialog`) semantics + modal focus trap
- NakedTooltip — hover, focus, and touch tooltip on `RawTooltip` with hoverable content and collision-aware positioning
- NakedPopover — anchored, dismissible overlay with optional separate anchor
- NakedToastScope — queued, nonmodal toasts with status/alert semantics

## Basic Usage Pattern

1. Build your custom visuals using standard Flutter widgets
2. Wrap the visuals in the corresponding Naked component
3. React to typed state callbacks or use the builder snapshot to style interaction states

## Examples

### Alert Dialog

Use `showNakedAlertDialog` for urgent acknowledgements or destructive
confirmations, not ordinary modal content. Its builder returns only the visual
contents; the helper adds the single alert-dialog semantics wrapper, always
moves focus inside, and keeps outside-barrier dismissal disabled by default.
Escape and platform Back safely cancel with a null result.

Keep the initial focus node in the caller's `State` and dispose it there. For
irreversible work, focus the least destructive action. For a simple
acknowledgement, focus the expected action. Long structured content can instead
focus a non-action container near the beginning.

```dart
showNakedAlertDialog<bool>(
  context: context,
  barrierColor: Colors.black54,
  semanticLabel: localizedDeleteProjectTitle,
  initialFocusNode: cancelFocusNode,
  builder: (dialogContext) => YourStyledAlertContents(
    cancelFocusNode: cancelFocusNode,
    onCancel: () => Navigator.of(dialogContext).pop(false),
    onConfirm: () => Navigator.of(dialogContext).pop(true),
  ),
);
```

`semanticLabel` must be non-empty and localized. If a consumer deliberately
enables `barrierDismissible`, it must also pass a non-empty localized
`barrierLabel`, provide an explicit safe cancel action, and test every
cancellation result. Naked UI never disposes the caller's focus node and does
not provide styling or localized product copy.

### Custom Button
Create a button with custom styling that responds to interaction states.

```dart
NakedButton(
  onPressed: () => print('Clicked'),
  builder: (context, state, child) => Container(
    padding: const EdgeInsets.all(12),
    color: state.when(
      pressed: Colors.blue.shade900,
      hovered: Colors.blue.shade700,
      focused: Colors.blue.shade600,
      orElse: Colors.blue,
    ),
    child: const Text('Click Me', style: TextStyle(color: Colors.white)),
  ),
)
```

### Custom Link

Use a Link for navigation rather than styling a Button like text. Naked UI owns
the link interaction contract; the caller owns routing or launching. Enter and
Numpad Enter activate, while Space remains available to the page. A Link is
interactive only when `enabled` is true and `onPressed` is non-null.

`linkUrl` is optional semantics metadata. On Flutter web it also becomes an
anchor `href`, so omit it when `onPressed` performs navigation; otherwise one
DOM activation can have two navigation owners. Validate destinations before
passing them to either API. Modified-click policy belongs to the caller or an
opt-in anchor/launcher layer.

```dart
NakedLink(
  onPressed: () => Navigator.of(context).pushNamed('/docs'),
  child: const Text('Documentation'),
  builder: (context, state, child) => DecoratedBox(
    decoration: BoxDecoration(
      color: state.isHovered ? Colors.blue.shade50 : Colors.transparent,
      border: Border.all(
        color: state.isFocused ? Colors.blue : Colors.transparent,
      ),
    ),
    child: child,
  ),
)
```

### Custom Checkbox
Build a checkbox with custom visuals while maintaining proper state management.

```dart
class SimpleCheckbox extends StatefulWidget {
  const SimpleCheckbox({super.key});

  @override
  State<SimpleCheckbox> createState() => _SimpleCheckboxState();
}

class _SimpleCheckboxState extends State<SimpleCheckbox> {
  bool checked = false;

  @override
  Widget build(BuildContext context) {
    return NakedCheckbox(
      value: checked,
      onChanged: (value) => setState(() => checked = value!),
      builder: (context, state, child) => Container(
        width: 24,
        height: 24,
        color: state.when(
          hovered: Colors.grey.shade300,
          focused: Colors.blue.shade100,
          orElse: state.isChecked ? Colors.blue : Colors.grey.shade200,
        ),
        child: state.isChecked ? const Icon(Icons.check, size: 16) : null,
      ),
    );
  }
}
```

### Custom Menu
Create a dropdown menu with custom styling and menu items.

```dart
final menuController = MenuController();

NakedMenu<String>(
  controller: menuController,
  onSelected: (value) => print('Selected: $value'),
  builder: (context, state, child) => Container(
    padding: const EdgeInsets.all(8),
    color: state.when(
      hovered: Colors.grey.shade300,
      pressed: Colors.grey.shade400,
      orElse: state.isOpen ? Colors.grey.shade200 : Colors.white,
    ),
    child: Text(state.isOpen ? 'Close' : 'Menu'),
  ),
  overlayBuilder: (context, info) => Container(
    color: Colors.white,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        NakedMenuItem(
          value: 'edit',
          builder: (context, state, child) => Container(
            padding: const EdgeInsets.all(8),
            color: state.isHovered ? Colors.blue.shade100 : Colors.white,
            child: const Text('Edit'),
          ),
        ),
        NakedMenuItem(
          value: 'delete',
          builder: (context, state, child) => Container(
            padding: const EdgeInsets.all(8),
            color: state.isHovered ? Colors.red.shade100 : Colors.white,
            child: const Text('Delete'),
          ),
        ),
      ],
    ),
  ),
)
```

## Builder Pattern

Naked UI components use the builder pattern to give you access to the current interaction state, allowing you to drive your own visual design and behavior:

```dart
NakedButton(
  builder: (context, state, child) {
    // Access state properties directly
    if (state.isPressed) {
      // Handle pressed state
    }
    if (state.isHovered) {
      // Handle hover state
    }
    if (state.isFocused) {
      // Handle focus state
    }

    // Use state.when() for conditional styling
    final color = state.when(
      pressed: Colors.blue.shade800,
      hovered: Colors.blue.shade600,
      orElse: Colors.blue,
    );

    return YourWidget(color: color);
  },
  // Other properties...
)
```
See each component's documentation for details on all available configuration options.
