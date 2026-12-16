## Unreleased

### Features

- Styled text fields show a Cut, Copy, Paste and Select All menu by default,
  and a framed touch magnifier: an outlined pill on iOS and a shadowed lens on
  Android. Pass `contextMenuBuilder` or `magnifierConfiguration` to replace
  them.
- Tree view: add `RemixTreeView<T>` and `RemixTreeNode<T>` on `NakedTree`.
  `TreeViewSpec` has a frame, a per-level `indent`, an unresolved `item`
  style that each row resolves (with `onExpanded` and `onBranch` variants), a
  `selection` fill that glides between rows on `selectionMotion`,
  `disclosureMotion` for the chevron's quarter turn, and `rowMotion`
  (`TreeViewRowMotion`) for rows growing, fading and sliding in and out.
  `TreeViewItemSpec` styles the row box, focus effects, disclosure glyph,
  icon, label and branch guide. Re-export `NakedTreeItemState`.
- Re-export `NakedScrollbar` and `NakedTabsScope` from `package:remix/remix.dart`.
- State animations from a style's `.animate(...)` land on their end value in
  one frame while motion is reduced (`MediaQuery.disableAnimations` or the
  platform's `reduceMotion`). This covers every widget built on
  `RemixStyleSpecBuilder`, plus calendar days and slider thumbs.
- Tabs: add `transitionBuilder` and `animationStyle` to `RemixTabView`. The
  builder receives the direction the selection moved along the bar's axis.
  Views still swap at once by default. Needs the `NakedTabView` transition
  from the next Naked UI release.
- Accordion: add `AccordionSpec.contentMotion` for the open and close timing,
  a curve or spring config. The default trigger shows the `trailingIcon`
  style's icon, when set, in place of the plus and minus.
- Add `CheckboxSpec.indicatorBuilder`, set from a style, which builds the
  checkbox indicator in every state so it can animate its mark in and out.
- Add `RadioSpec.keepIndicatorMounted`, which keeps the radio indicator built
  while unselected so a style can animate it out.
- Add `description` to `RemixCheckbox`, `RemixCheckboxGroupItem` and
  `RemixRadio`, shown under the label and read as the hint, with
  `description`, `descriptionSpacing`, `controlAlignment`, `row` and
  `rowEffects` style slots on `CheckboxSpec` and `RadioSpec`. `row` draws a
  box around the control and its copy, such as a bordered card row.
- Add `SliderSpec.thumbMotion`, a curve or spring that moves slider and range
  slider thumbs to values set by keys, track presses or the app. Dragged
  thumbs still follow the pointer.
- Add `SliderSpec.thumbOverlay`, a builder for a widget drawn over each
  slider and range slider thumb, such as a value bubble, given the thumb's
  index, value and states in `RemixSliderThumbOverlayInfo`.
- Calendars accept a `CalendarSpec.monthTransition`, a `RemixMonthTransition`
  that animates the weeks when the displayed month changes, with the outgoing
  and incoming grids both mounted and the direction known. Unset, the month
  swaps at once.
- Calendars accept `CalendarSpec.fixedWeeks`. When true, every month lays out
  six week rows, padding with empty rows, so the height never changes. Unset,
  the row count follows the month.
- Calendars accept a `CalendarSpec.selectionLayer` builder that paints beneath
  the days with the grid geometry and the visible selection
  (`RemixCalendarSelection`: start and end cells and one segment per week).
  Unset, nothing is painted and the layout is unchanged.
- Add `trailingIcon`, `textBuilder`, `footerBuilder` and `closeDelay` to
  `RemixDatePicker` and `RemixDateRangePicker`. The footer sits under the
  calendar at its width; the delay keeps the panel open briefly after a pick
  and is skipped under reduced motion.
- `RemixDialog` takes `onClose` and `closeLabel` for a close button at the end
  of a header row. `DialogStyler.header`, `.body`, and `.closeButton` style
  that layout; without a header style or `onClose`, dialogs keep one column.
- `TooltipStyler` sets `transitionBuilder`, `animationStyle`, and
  `positioning`, so a style can carry tooltip motion and placement. Widget
  arguments still win; ones left at their defaults let the style decide.
- `ToastStyler` sets `animationStyle` and `transitionBuilder`, which
  `RemixToastScope` reads from its style to time and draw each toast's
  entrance and exit, and `iconContainer`, a box around the leading icon.
  `RemixToastScope.defaultTransitionBuilder` is the existing fade and slide.
- `RemixCallout` takes a `title` above its `text`, and `onDismiss` with
  `dismissLabel` for a close button at the end of the row.
  `CalloutStyler.title`, `.content`, and `.closeButton` style them.
- `ProgressStyler.indicatorFill(RemixProgressFill.slide)` keeps the indicator
  at full width and slides it in from the start edge instead of shrinking
  it. `shrink` stays the default.
- `SkeletonStyler` sets the pulse `curve`, a `delay` before the first leg,
  and a number of `cycles` after which the pulse rests on its base frame.
  The defaults keep the endless linear pulse.
- `RemixPanelTransition.reducedMotionDuration` keeps a short panel open and
  close while the user asks to reduce motion. Without it, panels still open
  and close at once.
- `showRemixDialog` and `showRemixAlertDialog` forward `reducedMotionDuration`
  to Naked UI, so a dialog can keep a short fade under reduced motion.
- `ToastStyler.reducedMotionDuration` keeps a short toast fade under reduced
  motion; `RemixToastScope.defaultTransitionBuilder` then drops its travel.
- `SkeletonStyler.revealDuration`, `.revealCurve`, and `.revealOffset`
  crossfade from the placeholder to the child when loading ends. Without
  them the child still appears at once.
- Add `RemixContextMenu`, the menu panel opened at a point on a region by a
  secondary click, a touch long press, or the ContextMenu key. It reuses
  `RemixMenu`'s items and `MenuStyler`.
- Add `RemixPanelTransitionInfo.openPosition`, the point a panel opened at,
  so a transition can grow from the pointer. A context menu that moves to a
  new point while open or closing replays its open transition.
- Add `ButtonSpec.loadingTransition` and `RemixLoadingTransition`, so a
  style can animate the swap between a button's content and its spinner. The
  default still swaps at once.
- Add `indicator`, `indicatorEffects` and `indicatorMotion` to
  `SegmentedControlSpec`. The indicator draws one surface behind the selected
  segment and glides when the selection changes, like the tabs indicator.
- Add `indicator`, `indicatorEffects` and `indicatorMotion` to
  `ToggleGroupSpec`, with the same gliding indicator.
- Add `SegmentedControlSpec.segmentSizing` and `RemixSegmentSizing`.
  `RemixSegmentSizing.content` sizes each segment to its content instead of
  the largest segment. The default stays equal.
- The default and builder `RemixMenu` triggers resolve their style with
  `WidgetState.selected` while the menu is open, until its exit transition
  starts, so `MenuTriggerStyler().onSelected(...)` styles the open trigger.
- Add `RemixMenuTrigger.trailingIcon` and `MenuTriggerSpec.trailingIcon`. The
  default trigger shows an icon after its label when either sets one.
- Add `MenuSpec.positioning`. `RemixMenu.positioning` is now optional; when
  it is omitted, the style's positioning places the root panel, then the
  previous default.
- Add `MenuSpec.itemTransition` and `RemixMenuItemTransition`. The builder
  wraps each root-panel entry with the panel animation and the entry's index,
  so rows can stagger.
- Add `ButtonStyler.onLoading`. It applies while a `RemixButton` is loading
  and, declared after `onDisabled`, overrides the disabled look.
- Add `RemixSegmentedControlItem.trailing` for content after the label, such
  as a count badge.
- Tag input: add `RemixTagInput`, `TagInputSpec`, and `TagInputTagSpec` on
  Naked UI's `NakedTagInput`. Tags resolve their own style (`onSelected` while
  picked), and each remove button resolves an `IconButtonStyler` in its own
  state.
- Bottom sheet: add `showRemixBottomSheet` and `RemixBottomSheet` on the
  existing Naked dialog route (focus trap, Escape and barrier dismissal,
  focus return, dialog semantics). The route anchors the sheet to the bottom
  edge and slides it by its own height on `curve` and `reverseCurve`.
  `BottomSheetSpec` styles the panel, a drawn grabber `handle`, the `header`
  row with title, description and close button, a `divider` and the
  scrolling `body`, and bounds the height with `minHeightFactor` and
  `maxHeightFactor`. `onScrolledUnder` styles the sheet while its body is
  scrolled.
- Resizable panels: add `RemixResizablePanels` and `RemixResizablePanel` on
  `NakedResizablePanels`. `ResizablePanelsSpec` has a frame, an unresolved
  `handle` style that each handle resolves (with an `onCollapsed` variant),
  `handleExtent`, `handleHitExtent`, and `resizeMotion` and `collapseMotion`
  for the glide after a key press or a change of the caller's sizes.
  `ResizableHandleSpec` styles the line, focus effects, grip, and the restore
  tab of a hidden pane. A pane squeezed below its minimum fades with the room
  it has left. Re-export `NakedResizableHandleState`,
  `NakedResizablePanelSide` and `NakedResizableSemanticFormatter`.
- Color picker: add `RemixColorPicker` on `NakedAreaSlider`, `NakedSlider`,
  `NakedTextField` and `NakedRadioGroup`: a saturation and brightness area, a
  hue bar, an optional opacity bar, an optional hex input and optional
  swatches. The value is an `HSVColor`, owned by the caller or kept by the
  picker from `initialValue`. `ColorPickerSpec` styles the container, area,
  bar track, thumb, input, swatches and transparency checker; each control
  resolves the style under its own widget states. `RemixColorPickerLabels`
  holds the words given to assistive technology. Re-export
  `NakedAreaSliderState`. The `header`, `details` and `swatchesLeading`
  builders place a caller's widgets above the area, under the input and at
  the start of the swatch row. A bar's gradient, thumb travel and pointer
  map share the track's content box, inside its margin, border and padding.
  The hex input commits only an edit the user typed, and a press outside it
  commits that edit before the press lands. Sizes the style leaves unset fall
  back to defaults under any inherited or local style, for `styleSpec` too.
  Consecutive edits build on the latest request until the owner rebuilds
  or the frame ends. This uses the input callbacks in the next Naked UI
  release.
- Re-export `NakedPopoverState`, so a popover's trigger content can read the
  trigger's hovered and focused states.

### Fixes

- Text field selection handles take the platform shape: a stem along the
  selected line with a dot on iOS, with no visible caret handle, and a
  teardrop under the selection on Android. Desktop platforms, including
  desktop browsers, draw no touch handles, as in Flutter's own text fields.
  Before, every handle hung below the line with its dot to one side, and an
  autofocused field on desktop showed a handle under the caret.
- Accordion: toggling a panel mid-transition turns the same panel around
  instead of growing a second one while the first fades.
- `RemixButton` and `RemixIconButton` keep their subtree mounted and their
  size under tight constraints when `loading` changes. A loading button in a
  fixed-width parent no longer shrinks to its content.
- Tag input: the labelled editor is the field's only tappable semantics node.
  Before, the shell's tap handler added a second node with a tap action and no
  name, which screen readers announced as an unlabelled control. Tapping the
  shell's padding still focuses the editor.

## 1.0.0-rc.7

### Fixes

- Text fields preserve uncontrolled drafts when labels, helper or error text,
  or semantics change, and when disabled and re-enabled (#536).
- Calendar days and range slider thumbs honor variant exit timing (#548).

### Dependencies

- Require Mix ^2.5.0 for reversible child animations (#548).
- Require Naked UI ^2.0.0-rc.4, which safely clears pressed state when a
  control becomes non-interactive (#537, #544).

### Documentation

- Update the README's CLI installation examples to `remix_cli` ^1.0.0-rc.3
  (#535, #545).

## 1.0.0-rc.6

### Features

- Add `RemixSidebarLayout` to show a sidebar inline or in a modal sheet below
  a configurable breakpoint. Use `RemixSidebarLayoutScope` to read the layout
  mode and open or close the sheet (#531).
- Add a `.wrap(WidgetModifierConfig)` named factory to 55 generated stylers
  (#532).

### Dependencies

- Raise the `mix_generator` dev dependency to ^2.3.0 (#532).

## 1.0.0-rc.5

### Features

- Menu, popover, select, and combobox: configure how panels enter and exit
  with `RemixPanelTransition` (#499, #502).
- Tabs: add a shared indicator that animates between selected tabs (#500).
- Re-export `NakedSearchField` and `NakedSearchFieldBindings` from
  `package:remix/remix.dart` for typed search-field compositions.

### Dependencies

- Require Naked UI ^2.0.0-rc.3 for combobox exits and the search field API.

## 1.0.0-rc.4

### Breaking changes

- `RemixMenuItemData` has a new entry, `RemixMenuSection`. An exhaustive
  `switch` over it must handle the new entry or add a wildcard (#479).

### Features

- Menu: add `RemixMenuSection`, a labelled group of entries. Style its heading
  with `MenuStyler.sectionLabel` or the section's `labelStyle` (#479).
- Menu: add `onOpenRequested` and `onCloseRequested` to `RemixMenuSubmenu`, so
  a submenu can run its own open and close transitions (#482).
- Combobox: add `isOptionDisabled` to show an option that cannot be chosen.
  Keys skip it, and Enter and taps do not accept it (#480).
- Dialog: add `reverseTransitionDuration` to `showRemixDialog` and
  `showRemixAlertDialog` to time the exit separately (#476).
- Spinner: add `sweepAngle` and `strokeCap` to `SpinnerStyler` (#477).
- Tooltip: add `animationStyle` and `transitionBuilder` to `RemixTooltip` to
  set its timing and replace the fade (#478).

### Dependencies

- Require Naked UI ^2.0.0-rc.2.

## 1.0.0-rc.3

### Features

- Add the experimental `package:remix/agent.dart` library for agent chat
  surfaces: a conversation that follows the live edge, messages, steps, tool
  calls with an approval card and an expandable output well, answers,
  sources, suggestions and a composer, with their models and behavior
  controllers. Its widgets have Mix specs with empty visual defaults; presets
  style them through registry recipes. It is outside Remix's stability
  promise, and `remix.dart` does not export it (#455, #457, #467, #470).
- Add named constructors and chainable methods for every
  `RemixLinearGradientMix` property: `colors`, `stops`, `begin`, `end`,
  `tileMode` and `transform` (#469).

### Documentation

- Introduce the experimental agent library in the README (#470), and add a
  Start with AI prompt and the `remix skills install` command (#428).

## 1.0.0-rc.2

### Dependencies

- Require Naked UI ^2.0.0-rc.1, its first 2.0 release candidate.

### Documentation

- Use the globally installed CLI and document the `remix skills install`
  command. Installation examples now select the CLI 1.0 release candidate.

## 1.0.0-rc.1

First release candidate for 1.0.0. `1.0.0-beta.19` was prepared but never
published; its change ships in this release.

### Features

- Add `CalendarStyler.call` to build a `RemixCalendar` with the owning style
  (#424).

## 1.0.0-beta.18

### Breaking changes

- Requires `naked_ui` ^2.0.0-beta.2.

### Features

- Add `RemixCombobox` for editable text with styled suggestions (#401).
- Add `RemixRangeSlider` for controlled lower and upper bounds (#402).
- Add `RemixCalendar` for controlled date selection (#403).
- Add `RemixDatePicker` for button-triggered calendar selection (#404).
- Add `RemixRangeCalendar` for controlled inclusive date ranges (#405).
- Add `RemixDateRangePicker` for button-triggered date-range selection (#406).
- Add `initialFocusNode`, `constrainToAvailableSpace`, and `avoidViewInsets`
  to `RemixPopover` and `PopoverStyler.call` for panel focus and sizing.
- Add `TooltipStyler.skipDelayDuration` to configure how long hover skips
  its opening delay after another tooltip closes (#407).

### Fixes

- `RemixTooltip` opens immediately on keyboard focus and skips the hover
  delay when moving between tooltips (#407).
- `RemixSelect` and `RemixMenu` panels also cap their width to the available
  overlay space when collision avoidance is on, so wide panels stay on screen
  (#403).

## 1.0.0-beta.17

### Breaking changes

- Require `naked_ui` ^2.0.0-beta.1.

### Fixes

- Checkbox indicators retain their requested size and center by default without
  overriding explicit alignment, expanding unsized controls, or changing tap
  targets.
- `RemixToggle` with `semanticLabel` now replaces the visible `label` text for
  assistive technology instead of concatenating both labels.

## 1.0.0-beta.16

### Fixes

- `RemixTooltip` no longer opens when a menu or dialog returns focus to its
  trigger after a click. It opens on hover and on keyboard focus, as the
  WAI-ARIA tooltip pattern describes.

## 1.0.0-beta.15

### Breaking changes

- `RemixMenuItem.label` is now `String?`. Omit it, rather than passing `''`,
  for an icon-only item, and set `semanticLabel`. Empty labels and semantic
  labels now fail an assert, like the other menu items.

### Features

- Add `trailingText` to `RemixMenuItem`, `RemixMenuCheckboxItem`,
  `RemixMenuRadioItem`, and `RemixMenuSubmenu` for a keyboard shortcut or
  count after the label. `MenuItemStyler.trailingText` styles it on top of
  the label's text style. Screen readers announce it after the label unless
  the item sets `semanticLabel`.

## 1.0.0-beta.14

### Breaking changes

- Item columns in scrolling `RemixMenu` panels styled through `overlay` and
  `RemixSelect` panels styled through `menuContainer` now shrink-wrap. Their
  `mainAxisAlignment` and `mainAxisSize.max` no longer distribute spare vertical
  space; callers relying on that distribution must revise their layout.
- `RemixToast` now extends `StatefulWidget`. Type references as `Widget`
  instead of `StatelessWidget`, and compose it rather than extending it.
- Radio and switch `semanticLabel` fields and styler parameters are now
  `String?`. Provide either `label` or `semanticLabel` for an accessible name.
- `RemixMenuTrigger.label` is now `String?`; `.control` triggers use their
  button's label.

### Features

- Add `OverlayPositionConfig.minimumAvailableHeight` for constrained menu and
  select panels. The default 48px threshold is configurable for row sizes and
  panel padding; zero keeps strict side-capping, including at zero headroom.
- Add `RemixMenuTrigger.control` for caller-owned buttons, with a handle for
  menu state, controller, focus return, and activation.
- Add toast action placement: `inline` shares the message row when it fits;
  `below` places the action under the title and description.
- Add `remixAnchorWidth` to size menu and select panels from their trigger.
- Add `containerEffects` to tab, toggle, toggle group item, select menu item,
  menu item, and menu trigger stylers, and `triggerEffects` to accordion and
  disclosure stylers. Focus rings can paint without changing layout.
- Add styled labels and `minimumTapTargetSize` to radios and switches. Each
  label shares the control's interaction target and accessible name.
- Add `RemixReducedMotionBuilder` to observe both MediaQuery and platform
  reduced-motion settings.

### Fixes

- Map slider input to the painted rail, including thumb and track clearance,
  so grabbing a thumb does not change its value before movement.
- Scroll oversized menu and select lists within their decorated panels. Fit
  root panels beside their triggers and choose the side with more room. Below
  `minimumAvailableHeight`, collision-avoiding panels may overlap the anchor
  within the collision-padded overlay bounds rather than collapsing. A short
  panel that fits stays beside its trigger. Submenus keep overlay room;
  scrolling columns size to content rather than distributing spare space.
- Allow caller-owned popover triggers to disable automatic activation and
  provide their focus node for focus return after dismissal.

- Constrain button labels to the space left beside icons, preserving loading
  geometry and allowing long labels to ellipsize. Unbounded horizontal layouts
  still shrink-wrap with explicit `mainAxisSize.max`, and intrinsic and dry
  sizing remain supported.
- Stack inline toast actions below the message when the available width or
  text scale leaves too little room for a row.
- Preserve content state when decorations change on tabs, toggles, toggle
  group items, select menu items, menu items, menu triggers, accordion
  triggers, and disclosure triggers.
- Allow labelled checkboxes in intrinsic-sizing parents such as
  `IntrinsicWidth`, `IntrinsicHeight`, and `AlertDialog` content.
- Honor platform reduced motion in select, accordion, skeleton, and sidebar
  animations, including transitions already running.
- Allow skeletons without a `MediaQuery` ancestor.
- Stop rebuilding sidebars for unrelated `MediaQuery` changes.
- Keep non-sortable data-table headers and their custom content independent
  of enclosing hover, press, and focus state.
- Keep accordion and disclosure panel content independent of trigger state.
- Keep sidebar header and footer content independent of its disabled state.
- Require `naked_ui ^1.4.0` for separate loading menu announcements, focus,
  slider-track geometry, and usable collision-padded overlay positioning.
- Correct arrow-key navigation in RTL tabs.

## 1.0.0-beta.13

### Breaking changes

- Remove `createSpinnerWidget`, `SliderSpec.defaultTrackThickness`, and
  `RemixDisclosureSpec`.

### Fixes

- App bars, badges, data lists, data tables, and links keep the text wrapping
  and overflow of an enclosing `DefaultTextStyle` when their content spec
  leaves them unset.
- Require `mix ^2.3.1`: when a value cannot be converted to a `Mix`, the
  latest source now wins.
- Require `naked_ui ^1.2.3`: Home and End in right-to-left tab bars move to
  the first and last tab.

## 1.0.0-beta.12

### Breaking changes

- Require Flutter 3.44 and Dart 3.12, the floor of `mix` 2.3.0. Applications
  on older Flutter keep resolving 1.0.0-beta.11.
- Rename `RemixStyleSpecBuilder.trackFocusHighlightMode` to
  `trackFocusVisibility`. It now mounts Mix's `FocusVisibilityScope` instead
  of tracking Flutter's focus highlight mode.

### Features

- Generated styler gradient factories (`linearGradient`, `radialGradient`,
  `sweepGradient`, and their `foreground…` forms) accept `transform`, as Mix's
  instance methods do.

### Fixes

- Hide focus rings after a pointer press until the next keyboard input,
  through Mix 2.3.0's `onFocusVisible`. On desktop, clicking a tab, slider
  thumb, select, or menu trigger no longer leaves a ring. The slider thumb,
  toggle group, segmented control, and menu items update when input switches
  between pointer and keyboard. Vanilla text fields still ring on click, as
  browsers do for text inputs. Requires `mix` 2.3.0.
- Require `naked_ui ^1.2.2`: one tooltip at a time, and no touch selection
  handles after a mouse right-click in text fields.

## 1.0.0-beta.11

### Breaking changes

- Replace `RemixTooltip.open` and `TooltipStyler.call(open: ...)` with
  `tooltipKey: GlobalKey<RawTooltipState>()`. Show a tooltip with
  `tooltipKey.currentState?.ensureTooltipVisible()` and observe visibility
  through `onOpenChanged`; controlled visibility is no longer supported.
  Tooltips now use Naked UI's `RawTooltip` implementation and fade animation.

### Features

- Add `RemixAppBar`, `AppBarStyler`, and `AppBarSpec` for host-owned page
  headers and toolbars, with leading, title, actions, and bottom slots,
  safe-area handling, and accessible title semantics.
- Styled text fields now draw Remix selection handles on touch platforms;
  the underlying `NakedTextField` remains headless. Supply `selectionControls`
  to replace the handles and `contextMenuBuilder` for a cut/copy/paste menu.

### Fixes

- Reduce sidebar collapse rebuilds while preserving destination styles,
  tooltip lifetime, and separate header/footer accessibility nodes.
- Preserve accordion and disclosure style equality and allow expansion
  variants to resolve outside their component scopes.
- Allow menu trigger labels to flex within constrained layouts.
- Require `naked_ui ^1.2.1` for the latest menu focus, nested submenu hover,
  and tooltip lifetime fixes.

## 1.0.0-beta.10

- **BREAKING**: Tabs apply their container styling to custom tab children; use the builder escape hatch for fully custom tab rendering.
- **BREAKING**: `RemixIconAlignment` is replaced by `RemixPlacement`. `ButtonSpec.iconAlignment` and the button styler's `iconAlignment` take a `RemixPlacement`.
- **BREAKING**: `RemixDataListItem.alignment` takes a Flutter `CrossAxisAlignment` (default `baseline`); `RemixDataListItemAlignment` is removed.
- **BREAKING**: `RemixDataTableColumn.alignment` takes an `AlignmentGeometry` (default `AlignmentDirectional.centerStart`); `RemixDataTableCellAlignment` is removed.
- Require `naked_ui` `^1.0.0`.
- Preserve inherited menu item styles, root menu and table variants, and tooltip text defaults.
- Add controlled sidebar collapse, coordinated width/content transitions configured with AnimationStyle, accessible icon-only destinations, and styled tooltips.
- Add controlled tooltip visibility and preserve enclosing dismissal actions when closed.
- Add `RemixToastScope`, `showRemixToast`, and the stateless `RemixToast`: queued, nonmodal notifications over `NakedToastScope` with six directional placements, same-id replacement, pause on hover, focus, and background, status or alert announcements, and composed action and close buttons styled through `ToastSpec`.
- `RemixButton` and `RemixIconButton` announce "<label>, loading" through a separate live region while `loading` is true, unless `excludeSemantics` is set.
- Export `RemixStyleSpecBuilder`, the builder every Remix component already uses to accept either a fluent style or a resolved `styleSpec`. Packages that compose Remix into their own surfaces previously had to reimplement that either/or, and the copies dropped the `controller` and focus-highlight plumbing that makes state variants resolve.
- Export the Naked UI constructor and state types required by generated
  application-owned Accordion, Disclosure, Slider, and Tabs recipes.

## 1.0.0-beta.9

 - **FIX**(data_list): bound minimum intrinsic width by maximum (#185).

## 1.0.0-beta.8

 - **FEAT**(sidebar): publish a Remix sidebar panel (#168).

## 1.0.0-beta.7

 - **REFACTOR**(remix): simplify composite surface rendering (#165).
 - **FEAT**(remix): give the two effect Mixes their dot-shorthand pair (#169).
 - **FEAT**(remix): add RemixMenuTrigger.builder for custom menu triggers (#166).
 - **FEAT**(remix): add disclosure component (#164).

## 1.0.0-beta.6

 - **FIX**: correct dashboard showcase and checkbox indicator regressions (#162).

## 1.0.0-beta.5

> Note: This release has breaking changes.

 - **FEAT**(remix): add styler field metadata, raise Mix floor to 2.2.0-beta.5 (#158).
 - **BREAKING** **REFACTOR**(remix): make interactive components visual-only over naked_ui (#157).
 - **BREAKING** **REFACTOR**(remix): generate callable component stylers (#152).
 - **BREAKING** **FEAT**(remix): add RemixLink and rebuild FortalLink on it (#151).

## 1.0.0-beta.4

- **BREAKING**: `RemixIconButton.semanticLabel` is required and must be
  nonblank. The generic `Icon Button` accessible name is removed.
- **BREAKING**: `RemixRadio.semanticLabel` and `RemixSwitch.semanticLabel`
  are required and must be nonblank. Adjacent `Text` is not an accessible
  name.
- **BREAKING**: `RemixSelect` with `onChanged == null` is a genuinely
  disabled control. A callback-less select no longer opens for inspection.
- **BREAKING**: `RemixSlider` requires `min < max` and
  `snapDivisions == null || snapDivisions > 0`.
- **BREAKING**: `showRemixDialog` requires a nonblank `barrierLabel` when
  `barrierDismissible` is true. `RemixDialog` requires `semanticLabel` or
  `title` when it owns the dialog role; a caller-owned ancestor dialog may
  provide the role and accessible name instead.
- **BREAKING**: `RemixTextField.readOnly` no longer resolves as
  `WidgetState.disabled`. A read-only field is styled as enabled, so themes
  that relied on the disabled visual for read-only need a dedicated recipe.
- **BREAKING**: `RemixButton` and `RemixIconButton` no longer mark the
  control as a semantic live region while `loading` is true. Entering the
  loading state is no longer announced; `naked_ui` has no replacement API
  yet.
- **FIX**: Compose `RemixTabBar` inside `NakedTabBar` so the tab list owns
  tab-bar semantics and keyboard traversal.
- **FIX**: `NakedButton` is the sole semantic and behavior owner for
  `RemixButton` and `RemixIconButton`. Visual content no longer republishes
  the accessible name.
- **FIX**: `RemixSelect` forwards the public `onChanged`, announces
  `semanticLabel ?? label`, and resolves option styles from
  `NakedSelectOptionState.controllerOf`. Each option row resolves only the
  item branch of the style, so per-item animation and widget modifiers
  render and the root modifiers are not re-applied per row.
- **FIX**: `RemixSlider` paints the range from Naked direction-aware visual
  percentages.
- **FIX**: `RemixSlider` centers the thumb on the track when the track is
  thicker than the thumb. The thumb previously ignored the horizontal inset
  the track takes from its padding, so it sat
  `trackThickness / 2 - thumbWidth / 2` short of the track at every value.
- **FIX**: `RemixRadio` uses `NakedRadioState.isSelected` and forwards
  grouping to `NakedRadioGroup`.
- **BREAKING**: Replace handwritten component `Styler.call(...)` extensions
  with generator-owned instance methods. Ordinary `.call(...)` and callable
  styler syntax remain source-compatible, but explicit references to the old
  `Remix*StylerRemixHelpers` call extensions are removed.
- **FEAT**: Add a generated callable widget surface to `DataTableStyler`.
- **BREAKING**: `RemixSelectTrigger` gains `collapsedIcon` and `expandedIcon`,
  replacing the hardcoded trigger chevron. Each state falls back independently,
  so a trigger that only sets one keeps the default for the other.
- **FEAT**: Forward semantic and behavioral parameters that the underlying Naked
  primitives already supported. `RemixRadio` and `RemixMenu` gain
  `semanticLabel` and `excludeSemantics`, `RemixSwitch` gains
  `excludeSemantics`, and the matching `Styler.call(...)` helpers accept the
  same values, closing eight audited gaps.
- **FIX**: Add `mouseCursor` to `RemixSelect` and `SelectStyler.call`, defaulting
  to `SystemMouseCursors.click` and forwarding it to `NakedSelect`, so a
  disabled trigger keeps the basic cursor.

## 1.0.0-beta.3

- **BREAKING**: Remove handwritten component styler aliases that duplicate the
  generated API. Use `color` for component surfaces; explicit child-slot
  methods such as `labelColor`, `iconColor`, `textColor`, and `contentTextStyle`
  for component parts; `size(width, height)` for square and fixed sizes; and
  `wrap(.rotate(...))` for whole-widget rotation.
- **BREAKING**: Remove `RemixBoxStylerConvenience` and its shorthand methods.
  Use the canonical compound forms such as `padding(.all(value))`,
  `margin(.horizontal(value))`, `border(.color(value))`,
  `borderRadius(.circular(value))`, and `transform(Matrix4.identity())`.
- **BREAKING**: Remove direct Material usage from the published packages.
  `remix` no longer imports `package:flutter/material.dart`, ships no Material
  default icons, and sets `uses-material-design: false`. Hosts on `WidgetsApp`
  or `CupertinoApp` no longer pull Material in through Remix.
- **FEAT**: Give `RemixAccordion` a panel container that owns the item's
  border, radius, fill, and clipping, removing the notched seam between an
  expanded trigger and its content. `AccordionSpec` gains `container` and
  `containerEffects`; `trigger` remains the forwarded part.
- **FIX**: Correct focus-visible state handling.
- **FIX**: Respect input modality when showing focus rings, so a pointer
  interaction no longer leaves a keyboard focus ring behind.
- **FIX**: Make checkbox styles value-comparable.
- **FIX**: Forward `excludeSemantics` on toggle.
- Raise the `naked_ui` floor to `^1.0.0-beta.10`, which adds
  `NakedAccordion.itemBuilder` and tracks accordion press state whenever the
  item is enabled rather than only when a callback is supplied.

## 1.0.0-beta.2

- **FEAT**: Lower the supported floor to Dart 3.11 / Flutter 3.41, matching
  `mix` and `naked_ui`, so the whole family installs together. Only one call
  required a newer SDK — `SizeTransition.alignment` in the default accordion
  transition — and it was replaced with the equivalent `axisAlignment`, which
  renders the identical alignment.
- **BREAKING**: Fortal (`FortalScope`, `Fortal*` widgets, `fortal*Style()`
  recipes, `FortalTokens`, and the Radix color swatches) moved to the new
  [`remix_fortal`](https://pub.dev/packages/remix_fortal) package. `remix` no
  longer exports any Fortal symbol and ships no theme. To keep using Fortal, add
  `remix_fortal` and import `package:remix_fortal/remix_fortal.dart` alongside
  `package:remix/remix.dart`.
- **FIX**: Center `RemixSegmentedControl` segment content along the main axis,
  matching the Radix segmented control item anatomy. Equal segments make most
  surfaces wider than their content, which previously start-aligned the
  icon/label cluster. An explicit item container `alignment` still overrides
  the centered default.
- **FEAT**: Add `RemixSegmentedControl`, an equal-segment single-select control
  mapped from Radix Segmented Control. A custom render object sizes every
  segment to the largest one and divides an explicit track extent equally,
  reporting intrinsics that stay consistent with layout so intrinsic-sizing
  parents wrap labels instead of overflowing. Selection is controlled and
  never cleared by reactivating the selected segment; `T extends Object` keeps
  `null` reserved as the no-selection sentinel and `onChanged` non-null.
  Roving keyboard focus, `Home`/`End`, optional looping, RTL-aware arrow
  navigation, per-item disabled state, and vertical orientation are supported,
  and each segment exposes one merged selected-button semantics node. No
  Fortal preset ships in v1, so callers own the visual layer.
- **FEAT**: Add `RemixTextArea`, a constructor-only multiline facade over
  `RemixTextField` with two-line auto-growing defaults and the canonical
  `TextFieldStyler` / `TextFieldSpec` styling surface.
- **BREAKING**: Change `TextFieldSpec.container` and
  `TextFieldStyler.container` from `FlexBoxSpec` / `FlexBoxStyler` to
  `BoxSpec` / `BoxStyler` because TextField and TextArea always render their
  input anatomy as a fixed horizontal row. The full forwarded Box surface is
  honored, generated `spacing` and `crossAxisAlignment` methods control the row
  directly, and the row follows the ambient text direction. Misleading Flex
  direction, main-axis, vertical-direction, text-direction, text-baseline, and
  `flex(FlexStyler)` container methods are no longer exposed.
- **FIX**: Render the separate label/input/helper `layout` as a real `FlexBox`
  so its full generated Flex direction surface is truthful. The base style
  preserves the existing vertical, min-size, start-aligned layout with 8px
  spacing, while explicit row layouts are now honored without a forced-column
  assertion.
- **FIX**: Remove the unreleased `RemixTextArea.styleFrom` affordance because
  the shared `TextFieldStyler` callable constructs a single-line
  `RemixTextField`. Pass a `TextFieldStyler` to `RemixTextArea.style` instead.
- **FIX**: Top-align multiline TextField hints and expose label, hint, helper,
  error, and interactive accessory semantics once. The composite gesture tap
  target is unchanged, but the field's semantic bounds now cover the editable
  area rather than the full container box; restoring full-box assistive-tech
  bounds needs an upstream naked_ui hook and is tracked there.
- **FIX**: Clear TextField hovered styling when the field is disabled while a
  pointer is over it. The hover region unmounts without an exit event, so the
  state previously leaked across a disable/re-enable cycle.
- **FEAT**: Add an optional styled `RemixCheckbox.label` inside the checkbox's
  pointer, focus, and single semantics target, with a 48-by-48 default minimum
  target and an explicit `Size.zero` compact opt-out. Mix now generates the
  label, label-spacing, interpolation, equality, and fluent label APIs, and
  generated Fortal checkbox wrappers forward the new widget parameters.
- **FEAT**: Add `RemixCheckboxGroup<T extends Object>` and
  `RemixCheckboxGroupItem<T extends Object>`, a controlled, layout-transparent
  coordinator for a typed `Set<T>` of checkbox options. The group owns selected
  values plus group-wide enabled/required semantics; items compose
  `RemixCheckbox`, require a visible `label`, accept `semanticLabel` as an
  accessible-name override, and forward `minimumTapTargetSize`, so existing
  `CheckboxStyler`/`fortalCheckboxStyle()` recipes apply unchanged while the
  entire labeled 48px target stays interactive. Emits a new unmodifiable set
  per change and renders a labeled semantics container with explicit checkbox
  children. Debug builds validate duplicate values, duplicate autofocus, and
  blank accessible names, and require a nonblank group `semanticLabel`
  whenever `isRequired` is true and semantics are not excluded.
- **BREAKING** **FEAT**: Add checkbox items, radio groups, and submenus to the
  sealed `RemixMenuItemData` hierarchy. Downstream exhaustive switches must
  handle the new cases or add a wildcard; no runtime migration is required.
- **FEAT**: Support reusable menu-wide customization by passing
  `fortalMenuStyle(...).merge(customStyle)` to `RemixMenu.style`; generated
  `FortalMenu` constructors remain recipe-only.
- **FEAT**: Add `RemixDataList`, a semantic label/value list mapped from
  Radix DataList. Horizontal orientation shares one negotiated label column
  across every row, supports intrinsic-width parents, and lets string values
  wrap unbroken identifiers at grapheme-safe boundaries while custom value
  widgets retain their intrinsic sizing; vertical orientation stacks label
  above value. Rows expose one `list`/`listItem` semantics pair with full-row
  bounds, interactive custom values stay actionable, `semanticValue` opts a
  display-only child into a summarized announcement, and
  `RemixDataListItem.key` gives rows stable identity across reorder, insertion,
  and removal.
- **FEAT**: Add the Remix rendering subsystem for layered inset and outer
  shadows, gradients, outlines, backdrop blur, blend modes, and ordered color
  filters used by the Radix-accurate Fortal recipes.
- **FEAT**: Expose the complete Fortal theme surface through `FortalScope`,
  including accent and gray palettes, brightness, panel backgrounds, radius,
  scaling, optional background painting, and modifier ordering.
- **FEAT**: Expose `ButtonStyler` as the canonical button styling API.
  `RemixButtonStyler` remains available as a deprecated compatibility alias.
- **FEAT**: Unprefixed styling names are now canonical for every component.
  `RemixXStyler` becomes `XStyler` and `RemixXSpec` becomes `XSpec` across
  Accordion, Avatar, Badge, Callout, Card, Checkbox, Dialog, Divider,
  IconButton, Menu, Popover, Progress, Radio, Select, Slider, Spinner, Switch,
  Tabs, TextField, Toggle, ToggleGroup, and Tooltip. Every `RemixXStyler` name
  remains as a deprecated source-compatible alias exported from
  `package:remix/remix.dart`, and every `RemixXSpec` name remains as a typedef
  beside its canonical spec, so existing code keeps compiling. Widgets, data
  classes, and rendering primitives keep the `Remix` prefix — for example
  `RemixButton`, `RemixMenu`, `RemixMenuItem`, `RemixBoxEffectsSpec`, and
  `RemixBoxStylerMixin` are unchanged. Public styler extension names such as
  `RemixCardStylerRemixHelpers` are also unchanged, so explicit extension
  invocation stays source-compatible.
- **BREAKING**: Rename Fortal recipe helpers from `fortalXStyler()` to
  `fortalXStyle()` so `@MixWidget` can infer every generated `FortalX` name.
  Remix component styler types such as `ButtonStyler` and
  `AvatarStyler` are unchanged.
- **FEAT**: Expose every Fortal recipe parameter on its generated widget,
  including `highContrast` and Avatar's `fallbackLength`, while retaining both
  the unnamed `variant:` constructor and generated named variant constructors.
- **FEAT**: Add `RemixSkeleton`, a decorative loading placeholder that keeps a
  child mounted for its geometry and local state while suppressing that child's
  paint, pointer input, keyboard focus, semantics, and tickers. The pulse
  interpolates the container fill between `color` and `pulseColor`, falls back
  to a composed whole-surface opacity fade whenever a gradient, image, or
  foreground decoration would mask that fill, and honours
  `MediaQuery.disableAnimationsOf` initially and on runtime changes.
- **FIX**: Allow `naked_ui` releases compatible with `^1.0.0-beta.8` so open
  labelled tooltips retain one interactive semantics node without hiding
  unlabelled overlay semantics.
- **FIX**: Keep dialog titles and actions fixed while structured descriptions
  and body content scroll within bounded dialogs.
- **FIX**: Resolve Fortal Avatar icon geometry through scaled design tokens for
  both the default icon and custom icon-builder paths.
- **FIX**: Keep Remix icon-button semantics on one interactive node across
  normal, loading, and excluded-semantics states.
- **FIX**: Support 200 percent text scaling in Fortal buttons and toggles
  without clipping labels or changing normal-scale geometry.
- **FIX**: Render `FortalSpinner` and Fortal button loading states with the
  eight fading Radix leaves while preserving the arc painter for plain
  `RemixSpinner`.

## 1.0.0-beta.1

- **BREAKING** **FIX**: `RemixDialog.child` now composes with `title`,
  `description`, and `actions` in `AlertDialog` order instead of silently
  discarding them. A lone `child` still fills the container directly, so fully
  custom dialog bodies are unaffected.

- **BREAKING**: Rename fluent style builders from `RemixXStyle` to `RemixXStyler` and Fortal helpers from `fortalXStyle()` to `fortalXStyler()`, matching Mix terminology (`BoxStyler`, `TextStyler`, `MixStyler`). Widget parameter stays `style:`. No deprecated aliases were kept for the removed `RemixXStyle` names.
- **BREAKING**: Public `styleSpec` is raw `RemixXSpec?` on all component surfaces (resolved via `RemixStyleSpecBuilder`); StyleWidget-based components converted to explicit widgets.
- **BREAKING**: `RemixSelect` overlay placement is `positioning: OverlayPositionConfig` (removed public `targetAnchor`/`followerAnchor`).
- **BREAKING**: Remove `enableFeedback` from `RemixRadio` (not exposed by `NakedRadio`).
- **BREAKING**: `RemixButtonStyler` unnamed constructor now takes unresolved stylers (`FlexBoxStyler`, `TextStyler`, `IconStyler`, `RemixSpinnerStyler`) instead of resolved `StyleSpec` values, matching sibling components.
- **BREAKING**: Rename `text` to `label` on `RemixAvatarSpec`/`RemixAvatarStyler` and `RemixBadgeSpec`/`RemixBadgeStyler` (fields, constructor params, and generated setters).
- **BREAKING**: Remove `RemixAvatarStyler.iconColor`/`.textColor` and `RemixCalloutStyler.iconColor`/`.textColor` factory constructors; use the `iconColor()`/`labelColor()`/`textColor()` instance methods instead.
- **BREAKING**: Rename `RemixSlider.enableHapticFeedback` to `enableFeedback`, matching the other interactive components.
- **BREAKING**: `onChanged` is now optional/nullable on `RemixSlider`, `RemixSwitch`, `RemixToggle`, and `RemixRadioGroup`; omitting it (or passing null) disables the control.
- **BREAKING**: `RemixButton.onPressed` and `RemixIconButton.onPressed` are no longer `required`; omitting them renders a disabled button.
- **BREAKING**: Remove the nonfunctional `RemixDialogStyler.overlay`, `RemixTextFieldStyler.cursorOffset`, and raw `RemixTextFieldSpec.spacing` APIs. Dialog barriers remain configured through `showRemixDialog(barrierColor:)`; Naked UI does not expose a cursor-offset override. The existing `RemixTextFieldStyler.spacing()` convenience still configures the input row.
- **BREAKING**: `package:remix/remix.dart` no longer exports `src/theme/remix_theme.dart` (`resolveRemixBrightness`/`resolveRemixBrightnessValues` were test-only helpers).
- **BREAKING**: Bump `mix` to ^2.1.0, `mix_annotations`/`mix_generator` to hosted `^2.1.2`, and `naked_ui` to `^1.0.0-beta.3` (stable 1.0 pub tag blocked until `naked_ui` is stable).
- **FIX**: Consume `naked_ui` beta.3's type-specific state scopes, including typed menu-item and select-option controllers, while preserving callback-optional `RemixSelect` browsing.
- **FIX**: Forward menu interception, outside-tap, root-overlay, close-on-outside-click, focus, and positioning options through `RemixMenuStyler.call()` and generated `FortalMenu` widgets.
- **FEAT**: Add `call()` widget-builder methods to all component stylers and reproducibly generate every `FortalX` convenience widget via `@MixWidget`, including generic Radio/Accordion/Menu/Select surfaces.
- **FEAT**: Add generated named constructors for Fortal variants (for example, `FortalButton.solid(...)`); Dart infers generic types for calls such as `FortalRadio.soft(...)`, and the unnamed constructors remain available.
- **FEAT**: Fortal wrappers for dialog, menu, select, tooltip, and tabs parts (`FortalTabBar`/`FortalTab`/`FortalTabView`).
- **FEAT**: Tooltip `dismissDuration` (hover-exit → `NakedTooltip.dismissDelay`); `showDuration` remains touch wait → `touchDelay`.
- **FEAT**: Add `positioning` (`OverlayPositionConfig`) to `RemixTooltip` and `enabled` to `RemixIconButton`.
- **FEAT**: Add `FortalAccordionVariant`/`FortalAccordionSize` parameters to `fortalAccordionStyler()`.
- **FIX**: Menu trigger renders icon before label.
- **FIX**: Fortal TextField disabled surface/soft use background-fill tokens (no debug `Colors.red`).
- **FIX**: `RemixMenuStyler.item(...)` default item styling is now applied to menu items (per-item styles override it); previously it was silently ignored.
- **FIX**: Forward TextField alignment, cursor, selection, scroll-padding, keyboard-appearance, outside-tap, pointer, and semantics values to `NakedTextField` while preserving widget-state variants.
- **FIX**: `showRemixDialog` works with or without a `MixScope`, and scoped dialog builders now receive a context below the cloned scope.
- **FIX**: Preserve nested spinner and divider animation/modifier metadata instead of dropping the enclosing `StyleSpec`.
- **FIX**: Apply `RemixButtonStyler.iconAlignment` to a single icon while preserving explicit leading/trailing positions when both are present.
- **FIX**: Apply `RemixTooltipStyler.label` to text descendants of custom tooltip content.
- **FEAT**: `FortalSelect` now includes its matching default item style, while per-item styles remain optional overrides.
- **FEAT**: `RemixIconButtonStyler.call()` and generated `FortalIconButton` widgets now forward the complete widget behavior surface.

## 0.2.0

- **FEAT**: Add RemixToggle component (#50).
- **FEAT**: Add backgroundColor, foregroundColor, shape and factory methods to RemixCalloutStyle (#49).
- **FEAT**: Add factory constructors and shape to RemixCardStyle (#48).
- **FEAT**: Align component style APIs with Material conventions (#47).
- **FEAT**: Rename badge color to backgroundColor, add foregroundColor and factory constructors (#46).
- **FEAT**: Add convenience factory methods to RemixAccordionStyle (#44).
- **FEAT**: Add convenience methods and factory constructors to RemixAvatarStyle (#45).
- **FEAT**: Add Material-like style convenience methods to RemixButtonStyle (#43).
- **FEAT**: Create FortalScope widget (#37).
- **FEAT**: Add leading and trailing icon support to RemixButton (#20).
- **FEAT**: Add call() method to design system styles (#30).
- **REFACTOR**: Migrate components to mix annotations and code generation (#35).
- **FIX**: Handle unbounded width constraints in RemixSelect (#31).
- **FIX**: Add slider min/max validation and export StyledTextStyleMixin (#32).
- **DOCS**: Fix component documentation to match Dart source code (#51).
- **CHORE**: Migrate to Dart 3.10 dot shorthand syntax (#34).
- **CHORE**: Fix documentation API references and add error logging (#33).

## 0.1.0-beta.3

- **FEAT**: Add iconAlignment property to Button component (#29).
- **CHORE**: Remove Mix 2.0 incompatible helpers and improve tests (#25).
- **TEST**: Add comprehensive tests for accordion and divider components (#27).

## 0.1.0-beta.2

 - Update dart min version to 3.10.0

## 0.1.0-beta.1

 - Update a dependency

## 0.0.4+2

 - Update a dependency to the latest release.

## 0.0.4+1

 - Update a dependency to the latest release.

## 0.0.4

 - **FEAT**: Support header on scaffold (#554).
 - **FEAT**: Accordion interaction based on open variable (#546).

## 0.0.3

 - **REFACTOR**: Create a new Architecture for remix's components (#446).
 - **REFACTOR**(remix): improve widgetbook navigation (#524).
 - **REFACTOR**: Add in code documentation and rename params for each component (#514).
 - **REFACTOR**: Remix progress (#429).
 - **REFACTOR**: small fixes on remix (#512).
 - **REFACTOR**: Rewrite Fortaleza theme using the new code gen for tokens (#528).
 - **REFACTOR**: Remix was rewritten using Fluent API (#476).
 - **REFACTOR**: Rewrite all components in the new Archtecture (#467).
 - **FIX**: Textfield helper Text (#531).
 - **FIX**: Toast animation trigger (#530).
 - **FEAT**: Create Textfield (#511).
 - **FEAT**: Chip component (#504).
 - **FEAT**: implement toast component (#503).
 - **FEAT**: Card has child instead of children parameter (#499).
 - **FEAT**: Create dark base theme for Remix (#498).
 - **FEAT**: remix-styling-configuration (#483).
 - **FEAT**: Segmented control (#479).
 - **FEAT**: Accordion component (#433).
 - **FEAT**: Slider component (#509).
 - **FEAT**: Add more directives to Colors (#477).
 - **FEAT**: Menu Item Component (#508).
 - **FEAT**: Add group feature to Radio (#435).
 - **FEAT**: Create Select component (#448).
 - **FEAT**: Add parameter onEnd for AnimatedStyle (#458).
 - **FEAT**: button supports component builder (#444).
 - **FEAT**: Create a theme for Remix (#470).
 - **FEAT**: Refactor Remix components (#428).
 - **FEAT**: Remix improvements and further improvements (#410).
 - **FEAT**: Rewrite FlexBox as a Mix's primitive component (#517).

## 0.0.2-alpha.3

 - Update a dependency to the latest release.

## 0.0.2-alpha.2

 - Update a dependency to the latest release.

## 0.0.2-alpha.1

 - First Release

## 0.0.2+6

 - Update a dependency to the latest release.

## 0.0.2+5

 - Update a dependency to the latest release.

## 0.0.2+4

 - Update a dependency to the latest release.

## 0.0.2+3

 - Update a dependency to the latest release.

## 0.0.2+2

 - Update a dependency to the latest release.

## 0.0.2+1

 - **DOCS**: improve mix theme data features explanations (#404).

## 0.0.2

 - **FEAT**: Ability to pass MixWidgetStateController to SpecBuilder (#391).
 - **FEAT**: Foundational components (#317).
