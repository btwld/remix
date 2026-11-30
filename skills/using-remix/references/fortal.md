# Fortal Reference

<!-- remix-preset: fortal -->

Rules for the Fortal preset that are easy to get wrong from a widget's name
or dartdoc alone. For component variants, sizes, and defaults, the installed
recipe's enum in `lib/ui/components/<name>.dart` is authoritative — this
source is owned and may be edited. The
[generated catalog](https://github.com/btwld/remix/blob/main/docs/fortal/catalog.mdx)
describes the owned Fortal families. For install commands, scope
placement, and theme selection shared with the Vanilla preset, see the
[main skill](../SKILL.md).

Sections: [Presets and recipes](#presets-and-recipes) ·
[Typography](#typography) · [Scope and theme config](#scope-and-theme-config) ·
[Token rules](#token-rules) · [Palettes and review](#palettes-and-review) ·
[Focus rings](#focus-rings).

## Presets and recipes

Each recipe is `fortal<Name>Style(...)` returning a `*Styler`, with a generated
`Fortal<Name>` adapter. Prefer named constructors for fixed variants:

```dart
import 'package:flutter/widgets.dart';
import 'ui/ui.dart';

Widget saveButton(VoidCallback save) =>
    FortalButton.soft(label: 'Save', onPressed: save, size: .size3);
```

Fortal preset styles resolve `FortalTokens`, so a `FortalTheme` ancestor is
required. Every variant has a matching named constructor; reserve the
unnamed constructor's `variant:` parameter for runtime-selected values.
Generic presets infer their type from required values and item lists, so
`FortalRadio.soft(value: 'option')` does not need an explicit `<String>`.
`add chart` additionally installs the chart recipe's own `mix_chart`
dependency; import `mix_chart` directly for its data models, since the owned
barrel does not re-export it.
Chart series start with the accent and stay at 3:1 on the page and panels.
Pie labels are off by default; when you turn them on, color each slice's
label with `<prefix>PieSliceLabelColor(sliceColor)`, which takes no
`BuildContext`, unlike Vanilla's.

Components that expose `highContrast` use it to strengthen their active or
foreground treatment — do not assume the option exists on every family; check
the catalog. Soft badges pair `accentA3`/`accentContentAlpha`; all eight built-in
accents pass 4.5:1 over the page and solid panel in both modes.
`highContrast: true` strengthens the foreground to step 12.

## Typography

`FortalText`, `FortalHeading`, `FortalCode`, and `FortalKbd` are Fortal
recipes — base Remix ships no equivalent, and Vanilla supplies the same
item names with its own variants. `FortalLink` is Fortal's themed
wrapper over `RemixLink`, which is base Remix (the Vanilla preset also ships
a `link` item generating `<Prefix>Link`). All five typography widgets share
one `FortalTextSize` (`size1`–`size9`). `FortalTextWeight` (`light`,
`regular`, `medium`, `bold`) is shared by `FortalText`, `FortalHeading`,
`FortalCode`, and `FortalLink` only — `FortalKbd` pins its own weight and
takes no `weight` parameter.

Rules that matter when writing code:

- Omitting `size` pins the `text3` token metrics. `FortalText` also pins
  regular weight and neutral `gray-12`; `FortalHeading` pins neutral
  `gray-12` and defaults to `size6`/`bold`. Fortal typography never derives
  its token run from the ambient `DefaultTextStyle`. Transparent,
  non-accent `FortalCode.ghost` is the deliberate exception and retains only
  the ambient foreground, so it can blend into surrounding text.
- `headingLevel` drives accessibility only; it never changes the visual
  `size`. Page titles are level 1, sections and cards below them level 2.
- Colour is opt-in: `accent: true` gives `accent-a11`, and adding
  `highContrast: true` promotes it to `accent-12`. `highContrast` alone does
  nothing.
- `truncate: true` wins over `softWrap` and forces one ellipsized line.
- A `FortalLink` **without** `onPressed` is disabled, exactly like one with
  `enabled: false`: no focus stop, no link role, no activation. Only an
  actionable link underlines. It activates on pointer and **Enter**, not
  Space; use `FortalButton` when Space should activate. `linkUrl` is
  assistive metadata and is never launched — navigation belongs in
  `onPressed`, and passing `linkUrl` without `onPressed` asserts.

## Scope and theme config

`FortalTheme` takes `theme`, `darkTheme`, `mode`, `accent`,
`accentPalette`, `panelBackground`, `radius`, `scaling`, `hasBackground`, `orderOfModifiers`,
and `child` — see [theme selection](../SKILL.md#place-the-theme-scope) for
the shared `theme`/`darkTheme`/`mode` rules. `FortalThemeConfig` is the
immutable config object form (`FortalThemeData extends FortalThemeConfig`):

Use one `const FortalThemeConfig(accent: .mar)` in both
`theme` and `darkTheme` when the config should follow either brightness.

Leave `brightness` unset on `brand` itself: the scope fills it per slot,
light for `theme` and dark for `darkTheme`, so the same config object works
in both places without forcing one brightness onto the other.

`panelBackground` defaults to solid (zero blur); translucent is opt-in; `radius`
selects `none|small|medium|large|full`; `scaling` selects 90–110%; and
`hasBackground` controls whether the scope paints the resolved page
background behind its child.

## Token rules

Full token catalog lives in the installed `ui/theme/tokens.dart` — these are
the rules that are not obvious from a token's name:

- `radiusFull` resolves to **zero** unless the active theme's `radius` is
  `.full`; it is not a fixed pill radius. Use `radiusCircle` instead for a
  shape that must stay circular regardless of the theme's radius setting.
- `colorPanel` follows `panelBackground`: it resolves to `colorPanelSolid`
  when `panelBackground == .solid`, otherwise to `colorPanelTranslucent`.
- `colorBackground` and `colorPanelSolid` use the selected theme’s paired `gray1`/`gray2` in
  both modes. Error tokens use the dedicated error red (`<prefix>Error` in
  `ui/theme/fortal_colors.dart`) regardless of the active accent or a custom
  palette; it is not a selectable accent, and Caju is an orange-red accent.
- Component sizing frequently reuses space tokens rather than fixed
  literals and does not always step evenly — e.g. `FortalProgress` heights
  are `space1`/`progressHeight2`/`space2` (4/6/8px) × the theme's `scaling`,
  not an evenly-stepped 4/8/12.
- `blackA1`–`blackA12` and `whiteA1`–`whiteA12` (alpha scales), `colorPanel`,
  `radiusCircle`, and `focusA5` all exist alongside the documented accent,
  gray, space, radius, text, shadow, border, and animation token families.

See [Styling](styling.md#styling-with-installed-tokens) for the token
call-form mechanics (`.mix()`, `.resolve(context)`).

## Palettes and review

The accents are `orla` (neutral), `mar` (green), `ceu` (blue), `serra`
(violet), `sol` (amber), `duna` (coral), `caju` (orange) and `jambo` (rose).
For destructive or negative content, scope the error palette with
`accentPalette:` instead of choosing Jambo or Duna, and keep a text label or
icon. The default is `orla`. Every accent shares one untinted neutral; there
is no `gray:` configuration or gray selector. An accent recolours selection
controls, accent text, soft tints, the focus outline and chart series, never
the page, panels, borders, body text or the solid button. Custom
`accentPalette:` source remains supported and has its content, focus, mark
ink and thumb ring fitted. `FortalTheme(highContrast: true)` moves the quiet
control border, off track and thumb outline to values that meet 3:1.

The twelve flat-control families expose no `classic` constructor. Kbd defaults
to `soft`; segmented control has only `surface`. Toast's independent `classic`
variant remains a floating notification surface. Resting cards and controls have no
elevation, surface fields use gray2 with the `controlBorder` frame (select
triggers keep gray7). Most focus rings use the `focus8` role, the accent's
strong tone at 72 percent, at 2px with a 2px gap; sliders use contiguous
accent11 rings. Labelled fills
(solid buttons, badges, avatars, menu highlights) read `accentSolid` and
`accentSolidHover` with `accentContrast`. `accentIndicator`/`accentTrack` are the mark
fill of selected controls and progress, and checks read
`accentIndicatorContrast`; pair a custom fill with the matching role. Labelled
solids are ink under every accent, with the page colour as their label. `accentMarkHover` pairs
selected marks/tracks with their hover or pressed fill; mark ink follows both. Normal selected surface-switch thumbs and enabled slider thumbs are
white with an `accentThumbRing` outline, transparent unless the theme sets
`highContrast` (slider edges use gray3 in dark); off switch thumbs are white
with a `controlBorder` ring. Progress tracks are edged in
`controlBorder`. Selected soft thumbs keep accentContent (accent12 at
high contrast), selected high-contrast surface thumbs keep accent1, and
disabled thumbs keep gray2 with a gray6 border.
The type ramp is 12/13/15/17/20/22/28/34/40, body text in Inter and
`text7` to `text9` in Geist; `textField` is the 14px typed-text style.

Generate custom brand source from a checkout with
`registry_source/tool/fortal_palettes/generate.dart --name brand --seed '#8038CC'
--type-prefix Acme --output /path/to/app/lib/ui/theme/brand_colors.dart`.
Match the app prefix, import that file, and pass `accentPalette: brand`.
A named `accent` in a nested scope clears the inherited custom palette.

The independent contract is `registry_source/specs/fortal.md` and its catalog;
`tool/check_fortal.dart` verifies APIs and test ownership. Use the
`apps/demo/lib/polish_main.dart` playground to review every size/variant in
both modes on a 4px grid, with palette and interaction-state selectors.

## Focus rings

Fortal uses one shared outline from `focus8`, `focusRingWidth`, and
`focusRingOffset` (2px wide, 2px outside by default). Effects-capable controls
paint it through `containerEffects`, accordion/disclosure use `triggerEffects`,
switches use `trackEffects`. Sliders use `thumbFocusEffects` with accent11
and a zero gap so neighbouring handles keep contiguous rings. Rings take
no layout space. Disabled controls do not ring.

Select panels use `minWidth(remixAnchorWidth())`; a smaller `maxWidth` override
must also replace that minimum.

## Slider intervals

Install `range_slider` for `<Prefix>RangeSlider` and its shared `slider`
dependency. Both recipes expose `size` (size1–size3), `variant` (surface/soft),
and `highContrast`; caller style merges last. Independent thumbs have hover,
press and contiguous keyboard-focus rings. Normal scaling reserves 48px.
Give `semanticLabels` distinct localized names; the widget takes
`semanticFormatterCallbacks` for custom value announcements.
See [Slider](https://github.com/btwld/remix/blob/main/docs/components/slider.mdx).

## Combobox

`remix add combobox` installs `<Prefix>Combobox<T>` with `theme`, `motion` and
`text_field`. Use `variant: .surface|.soft` and `size: .size1|.size2|.size3`;
defaults are surface and size2. Its field reuses TextField's geometry with its
own frame (quiet at rest, accent while focused, strong over the muted fill
while open). The floating suggestion panel grows in from the field, and rows
share one muted fill for hover, keyboard and press, with the shared overflow
fades. Acceptance updates the editor; there is no per-option selected state,
and no disabled-row style yet for rows that `isOptionDisabled` marks. See
[Combobox](https://github.com/btwld/remix/blob/main/docs/components/combobox.mdx).

## Calendar family

Install `calendar`, `range_calendar`, `date_picker` and `date_range_picker`
for the corresponding `<Prefix>Calendar`, `<Prefix>RangeCalendar`,
`<Prefix>DatePicker` and `<Prefix>DateRangePicker` hand-written composites.
They keep Remix's names and controlled civil-date APIs. Pickers compose the
outline Button, Popover and calendar recipes; each child styler merges last.
Calendar day targets are 44px and scale with text, including navigation and
selector chevrons. Today uses gray12 bold ink and a ring. The outlined draft
de-emphasizes the committed range, with a brighter focus contour in dark mode.
Month/year panels are capped and keep a visible scroll thumb. Localize labels,
`semanticLabel`, `placeholder` and optional trigger formatters in the app.
See [Calendar](https://github.com/btwld/remix/blob/main/docs/components/calendar.mdx),
[Range Calendar](https://github.com/btwld/remix/blob/main/docs/components/range_calendar.mdx),
[Date Picker](https://github.com/btwld/remix/blob/main/docs/components/date_picker.mdx)
and [Date Range Picker](https://github.com/btwld/remix/blob/main/docs/components/date_range_picker.mdx).

## Avatar group

`remix add avatar_group` installs `<Prefix>AvatarGroup`, a hand-written row of
`<Prefix>Avatar`s with no generated part. Pass
`<Prefix>AvatarGroupMember(name, initials: ..., image: ..., accent: ...)`
values; each member is a soft avatar under its own accent. `size: .size1`–`.size4`
picks avatar sizes 1–4 (default size2) and the gap. `max` (default 4) counts
every visible slot: more members than `max` show `max - 1` avatars and a solid
`+N` for the rest, capped at `99+`. The avatars never overlap, because Fortal has no
seam ring or corner cut to separate them. The row is one semantics node
naming every member unless you pass `semanticLabel`.

## Breadcrumbs

`remix add breadcrumbs` installs `<Prefix>Breadcrumbs`, a one-line trail of
`<Prefix>BreadcrumbItem(label, onPressed: ..., semanticLabel: ...)` steps with
`size: .size1`–`.size3` (default size2). A step with `onPressed` is a
`<Prefix>Link`, with its focus ring and Enter activation; a step without one is
muted text. The last step is the current page in strong medium text and is
never a link. Chevrons mirror in right-to-left text and are hidden from
assistive technology. Steps keep their width while the trail fits; past
that, short steps stay whole and the longer ones ellipsize. The trail is a
navigation landmark named "Breadcrumb"; pass a localized `semanticLabel`.

## Search field

`remix add search_field` installs `<Prefix>SearchField`. It uses
`NakedSearchField` for [shared search behavior](components.md#forms) and
`<Prefix>TextField` for the editor, matching its `variant` (`.surface`, `.soft`)
and `size` (`.size1`–`.size3`, default size2). `semanticLabel` is required;
pass `label` to show one above the field. There is no helper text. Clear sits
in a 24px slot the field always reserves, with a 40px target that does not
increase the field height or overlap the editor's tap area. It is not a Tab
stop. Localize `clearSemanticLabel`.

## Action button

`remix add action_button` installs `<Prefix>ActionButton`, a solid
`<Prefix>Button` that runs `onAction` (a `Future<void> Function()`) and shows
its phase in place: `pendingLabel` beside a spinner, then `successLabel`
beside a drawn check, back to `label` after `resetAfter`. It stays enabled
while pending and ignores repeat presses. Pass `onActionError` to handle a
throw; without `onAction` the button is disabled.

## Copy button

`remix add copy_button` installs `<Prefix>CopyButton`. Pass the `value` to
copy. `variant` is `.outline` (default) or `.plain`; `iconOnly` shows the
glyph alone in a 32px square and names it by `label`. It confirms with
"Copied" and a drawn check, or "Failed" when the clipboard refuses, then
resets after `resetAfter`. `onCopied` runs after each successful copy.
Localize `label`, `copiedLabel` and `failedLabel`.

## Split button

`remix add split_button` installs `<Prefix>SplitButton<T>`: `label`,
optional `icon` and `onPressed` for the main half, and `items` with
`onSelected` for the menu. `variant` is `.solid` (default) or `.surface`.
Style a destructive row with `fortalMenuItemStyle(size: .size1,
destructive: true)`. The chevron half is named "<label> more actions";
pass a localized `menuSemanticLabel`.

## Pagination

`remix add pagination` installs `<Prefix>Pagination`. Pass `page` (from 1),
`pageCount` and `onPageChanged`; the app owns the page. A null
`onPageChanged` disables every control. Localize `previousSemanticLabel`,
`nextSemanticLabel`, `pageSemanticLabel` and `currentPageSemanticHint`, the
hint the current page's button reads.

## Password field

`remix add password_field` installs `<Prefix>PasswordField`, a
`<Prefix>TextField` that obscures its text and shows it while the toggle is
on. It takes the text field's `controller`, `focusNode`, `label`,
`hintText`, `helperText`, `errorText` and callbacks. Localize
`showSemanticLabel` and `hideSemanticLabel`.

## Button group

`remix add button_group` installs `<Prefix>ButtonGroup<T>`. Pass `items`,
a list of `<Prefix>ButtonGroupItem` with a `label`, an `icon`, or both, and
`onPressed`; an item without a label needs a `semanticLabel`. `variant` is
`.outline` (default) or `.solid`; `size` is `.size2` (default, 40px) or
`.size1` (32px). `menuItems` with `onMenuSelected` adds the chevron
segment; localize `menuSemanticLabel`. List the labels a segment will show
later in `reserve` so it keeps one width. Each segment is its own button
in the tab order; the group adds no group role or arrow-key movement.

## Stepper

`remix add stepper` installs `<Prefix>Stepper`, a read-only steps indicator.
Pass `steps` (`<Prefix>Step(label:, description:, error:)`) and `current`,
the index in progress; the app owns it, and `steps.length` completes the
flow. `orientation: Axis.vertical` stacks the steps; `details: .current`
keeps only the current description; `compact` shows markers only. A
horizontal stepper needs a bounded width and folds into markers at 480px or
narrower. Localize `completeLabel`, the four `*SemanticLabel` strings and
`stepAnnouncement`. It takes no input: put your own buttons beside it.

## Empty state

`remix add empty_state` installs `<Prefix>EmptyState`. Pass `title` and
`body`; `icon` defaults to the folder and `action` takes one control (wrap
several in a `Wrap` with 12px spacing). It fills the width it is given, so
centre it in the empty area. Change `title`, `body` or `icon` in place to
show the result of an action: the copy swaps and the block resizes. Set
`headingLevel` to fit the page outline and `semanticLabel` to name the
region.

## Hover card

`remix add hover_card` installs `<Prefix>HoverCard` and
`<Prefix>HoverCardProfile`. Wrap a trigger (`child`) and pass `content`; the
card opens on a 500ms hover or keyboard focus and is read-only, so keep
actions out of it. The trigger keeps its own tap, focus and name: use a link
or a button when the trigger should be reachable by keyboard. For a person,
pass `<Prefix>HoverCardProfile(name:, role:, image:, bio:, stats:, meta:)`.
Restyle with `fortalHoverCardStyle` or the `style` parameter.

## Drawer

`remix add drawer` installs `<Prefix>Drawer`, `<Prefix>DrawerSide` and
`show<Prefix>Drawer`. Open it with
`show<Prefix>Drawer(context: context, barrierLabel: 'Dismiss', builder: (context) => <Prefix>Drawer(title:, onClose: () => Navigator.pop(context), closeLabel:, side:, child:))`.
The title, close callback and close label are required. Sides are physical.
There is no drag or swipe to dismiss. Restyle with `fortalDrawerStyle` or the
`style` parameter.

## Time picker

`remix add time_picker` installs `<Prefix>TimePicker`, `<Prefix>Time` and
`<Prefix>TimeFormat`. Pass `label`, `value` (a `<Prefix>Time(hour, minute)`
or null) and `onChanged`; set `minuteStep` (1, 5, 10, 15 or 30) and
`format`. Give it a bounded width. Restyle with `fortalTimePickerStyle` or
the `style` parameter, a `SelectStyler`.

## Scroll area

`remix add scroll_area` installs `<Prefix>ScrollArea`. Wrap your scrollable
and give both the same `ScrollController`:
`<Prefix>ScrollArea(controller: c, child: ListView(controller: c, ...))`. For
two axes, set `orientation: .both`, nest a horizontal scrollable inside the
vertical one and pass its controller as `horizontalController`. Use
`scrollbars: .always` where the bar is the only sign of more content, and
`fade: 0` over content that must reach the edge.

## File dropzone

`remix add file_dropzone` installs `<Prefix>FileDropzone`. It draws the drop
target and the list; bring the rest. Open your file picker in `onPressed`.
Wire a drop plugin and set `dragging` while files hover (and `dragPosition`,
a fraction of the zone, for the light under the pointer). Keep the files in
your state and pass them as `files`, updating `status` and `progress` as
uploads run; set `error` when you refuse files. Handle `onRetry` and
`onRemove`. Set `compact` once the list needs the room.

## Surface

`remix add surface` installs `<Prefix>Surface` and `<prefix>SurfaceStyle()`,
the card recipe at four levels of emphasis: `.surface` (the card), `.soft`
(accent wash), `.quiet` (faint neutral wash) and `.inverse` (the card in the
opposite appearance, for the one block a page leads with; everything inside
resolves in that appearance). Sizes `.size1`–`.size5` take the card's padding
and corners (default size2), and `padded: false` runs content to the frame.
None casts a shadow. With `onPressed` the whole surface is one button and its
required `semanticLabel` replaces the child's semantics.
