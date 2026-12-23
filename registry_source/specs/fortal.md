# Fortal specification

Fortal is an independent, Fortaleza-inspired design system on Remix and Naked
UI. This specification, not another component library, owns its visual contract.
The [machine-readable catalog](fortal_catalog.json) lists every shipped family,
its axes, constructor defaults, and behavior. The public component APIs remain
size-linked recipes over Remix; no behavioral component is reimplemented.

In the catalog, `recipe` overrides the family ID when locating its Dart file.
An axis with `enumOwner` uses that family's enum. The owner can set `enumRecipe`
when its enum declarations live outside its widget recipe.

## Sources and decisions

Fortal's visual values are its own foundation. The colour literals live in
[`fortal_colors.json`](fortal_colors.json), a file of Dart colour literals
that `tool/fortal_palettes/generate.dart` renders into the installed Dart
source; the type ramp, radius ladder, shadows and motion constants are set in
the theme layer. The [design provenance](../docs/fortal/refresh-brief.md)
records the original Fortaleza brief, and the
[architecture decision](../../../ARCHITECTURE.md#fortal-owns-its-visual-contract-fortal-adr-0003)
records that Fortal owns its visual contract. Geometry, components, behavior
and the contrast gates remain Fortal's. Remix Icons remain the icon source.

## Accents and the neutral

Select an accent with `FortalTheme(accent: .mar, child: child)`. Every accent
shares one untinted neutral scale. An accent recolours the selection controls
(checkbox, radio, switch, slider, toggle group), accent text, soft tints, the
focus outline and the chart series. It never recolours the page, panels,
borders, body text or the solid button, which is ink under every accent.
There is no separate gray selector.

| Accent | Dart value | Hue | Step 9, light / dark |
| --- | --- | --- | --- |
| Orla | `orla` | neutral | `#353535` / `#bebebe` |
| Mar | `mar` | green | `#0db879` / `#53dca6` |
| Céu | `ceu` | blue | `#0562ef` / `#6ba3ff` |
| Serra | `serra` | violet | `#7747ff` / `#a78bff` |
| Sol | `sol` | amber | `#f3ad20` / `#ffcb62` |
| Duna | `duna` | coral | `#f15f55` / `#ff9386` |
| Caju | `caju` | orange | `#f48120` / `#ffad5e` |
| Jambo | `jambo` | rose | `#ed4e9d` / `#ff8bc5` |

Orla is the default. The page is neutral step 1 (white, `#141414` in dark),
input surfaces are step 2 (white, `#191919` in dark), and floating panels
(`colorPanelSolid`) are the raised surface: white in light and `#1f1f1f` in
dark, one step above the input surface. The translucent panel is the raised
surface at 88 percent. Body text is step 12 (`#0b0b0b`, `#f2f2f2` in dark),
secondary text step 11 and muted text step 10. The borders are steps 6 to 8
(`border-subtle`, `border`, `border-strong`), which in light sit lighter than
the hover fills at steps 4 and 5; the scale is role-anchored, not monotone.

Error roles keep the dedicated `fortalError` palette (installed as
`<prefix>Error`), built from the danger rose `#bb2c54` (`#f0738f` in dark).
Error is not a theme choice. Status examples must retain labels or icons
because similar hues cannot carry meaning alone. A custom `accentPalette`
takes the shared neutral. A named accent clears an inherited custom accent,
as before.

## Scales and functional roles

Each accent has twelve opaque and twelve alpha steps. Steps 9, 10 and 11
are the accent, its strong tone and that tone again; step 3 is the subtle
tint; step 8 is the strong tone at 72 percent; steps 1, 2, 4, 5, 6 and 7 are
the subtle tint at 0.25, 0.5, 1.4, 1.8, 2.4 and 3.2 times its alpha; opaque
steps 1 to 8 composite the alpha step over the page; step 12 mixes the strong
tone halfway to the foreground in OKLab.

| Steps | Role |
| --- | --- |
| 1–2 | Page tints |
| 3 | The soft fill (`accentSurface`) |
| 4–5 | Hovered and pressed soft fills |
| 6–7 | Soft borders |
| 8 | The focus outline tone |
| 9 | The accent swatch: progress fill, selected calendar day |
| 10–11 | The strong tone: a swatch's hover and accent text |
| 12 | Strong text |

### Control contrast in both appearances

Both contrast modes preserve the raw foundation scales. In light and dark
appearances, the following requirements apply on the page, solid panels and
translucent panels over the page, for all eight built-in accents.

- `accentSolid` and `accentSolidHover` keep **4.5:1** against `accentContrast`
  for normal, hovered and pressed buttons. The resting solid is neutral step
  12 with the page colour as its label.
- Empty checkboxes, radios and text inputs use `controlBorder`, fitted from
  neutral step 8 toward step 12 to keep **3:1**. `controlTrack` fits the off
  switch and empty slider rail to **3:1**. `controlTrackHover` is gray 10.
- `accentIndicator`, `accentTrack` and `accentMarkHover` move toward accent
  step 10 only as far as needed for **3:1** against both the surface and
  the soft control tint. `accentIndicatorContrast` keeps the preferred ink
  where it reaches **3:1** against that indicator, including checks, mixed
  dashes and radio dots.
- Switch and slider thumbs keep **3:1** through their fill or the 2px
  `accentThumbRing`. `accentRange` remains the foundation's slider colour.
  `accentSwatchContrast` is the ink on a step-9 swatch.
- `focus8` fits the accent's 72% focus colour to **3:1**. The source alpha
  colours `focusA8` and `focusA5` remain available.
- Bare progress bars keep a **3:1** boundary against the surrounding surface
  and a **3:1** fill against the remaining track.

Status and categorical colours (`success`, `warning`, `info` and the seven
`tone*` colours) stay independent of the accent. Check hand-authored palettes
and backgrounds such as images in their actual context.

### High contrast

`FortalThemeData.highContrast` or `FortalTheme(highContrast: true)` also
fits `accentContent` and `accentContentAlpha` for **4.5:1** on soft fills and
neutral surfaces, and strong text for **7:1** on steps 1–5. It fits the
control border against the off track, always draws a thumb outline and
strengthens secondary text. Per-family `highContrast` parameters keep their
step-12 fill and step-1 knockout treatment on top of the switch.

### Custom palette generation

`generate.dart --name brand --seed '#8038CC'` generates a separate OKLCH
brand palette. The generated brand uses WCAG luminance, Björn Ottosson's
OKLab equations, and the existing gamut and role fitting against the shared
neutral's page and panel. A generated palette carries no pinned roles, so the
theme fits its content, focus, mark ink and thumb ring in both modes.

Near-white custom seeds can blend into the page even with readable labels.
Use an available `highContrast: true` treatment or a visible outline when the
fill must identify the control. Check the actual component on its host surface.

## Fixed scales and geometry

- Spacing: **4, 8, 12, 16, 24, 32, 40, 48, 64px** (`space1`–`space9`) plus the
  off-ladder **18, 20 and 56px** (`space18`, `space20`, `space56`), multiplied
  by scaling. Control heights are **32, 40, 44 and 48px**
  (`controlHeight1`–`controlHeight4`). Component and agent recipes use these
  tokens whenever a dimension has an equivalent step. Specialized measurements
  (20px icons, tiny indicators, em-relative inline typography, and bounded
  agent viewports) remain named tokens or proportions. The select trigger
  chevron and its item check marks are 16px (`space4`) and scale.
- Type: **12, 13, 15, 17, 20, 22, 28, 34, 40px** (`text1`–`text9`), plus
  `textField` at **14px** for typed text. Steps 1 to 6 are body text in Inter
  at 1.4 leading (1.2 at step 5, 1.15 at step 6) and −0.01em tracking (−0.02em
  at step 6); steps 7 to 9 are display text in Geist at 1.1 leading and
  −0.03em. Leading is split evenly around the glyphs, as a CSS line box does.
  Accordion and disclosure size 2 use `text2`. The theme sets body text to
  `RemixFonts.inter`, display text to `RemixFonts.geist` and code to
  `RemixFonts.geistMono`; the unnamed `FortalThemeData` constructor accepts a
  null family to leave it to the application. The Fortal registry therefore
  declares `remix_ui_fonts`.
- Radius: `none`, `small`, `medium` (default), `large`, `full`; scaling:
  90, 95, 100 (default), 105, 110 percent. At medium the ladder is
  **6, 10, 12, 14, 16, 20, 24px** (`radius1`–`radius7`): 14 is the control
  radius, 12 and 16 its small and large offsets, 10 the radius of items inside
  a control, 6 small marks, 20 the panel radius and 24 the surface radius.
  Other factors scale the whole ladder. `highContrast` remains available per
  family and on the theme.
- Toggles at sizes 1–3 have the Button minimum heights, 32/40/44px, labelled or
  icon-only, with content centred and horizontal padding only. They grow
  beyond that only when their content is taller, as with enlarged text. A
  toggle is drawn like a toggle-group item: gray-11 text that turns to ink on
  hover (over gray 3) and when on, over the accent's indicator mixed 11% (14%
  in dark) into the surface; disabled shows 45% of the toggle.
- Toggle groups hold their items in a 3px-padded gray-2 frame with a gray-7
  border, a 14px corner and 2px gaps: 28, 36 and 44px items at sizes 1 to 3,
  with an 11px corner and the item height as minimum width. One fill, the
  toggle's on fill rounded to 15px (or gray 3 in a gray-7 border for
  `surface`), glides to the on item. Segmented controls put content-width
  segments (28, 32 and 36px, 10px corner) on a gray-3 track in the same
  frame; a gray-2 pill with a gray-7 border and the resting shadow glides to
  the selected segment. Labels are gray 10 until hovered, pressed or selected
  (gray 11 at rest under the theme's high contrast, 4.5:1 on the track) and
  stay medium weight. Both glides run 200ms on the standard ease, the
  pace measured against the reference. The items of both sit inside the
  group's own height and take no 40px hit target of their own.
- Compact painted controls retain their sizes, inside a **40px minimum hit
  target**, which does not shrink at 90/95% scaling. Hosts must leave room for
  that target instead of imposing a smaller tight constraint.
- Focus: one **2px `focus8` outline, 2px outside** the painted control, the
  fitted accent focus colour. The helper reads `focusRingWidth` and
  `focusRingOffset`; it never changes layout or replaces a variant's border.
  Text inputs show it on focus in high contrast. Other controls show it on
  keyboard-visible focus. Disabled controls do not ring. Sortable table headers measure the
  outline from inside their cell padding, keeping the complete ring visible
  within the table's rounded clip.
- Shadows: six levels. Levels 1, 3 and 5 are the resting, raised and floating
  shadows (offsets 1, 6 and 20px, blurs 2, 18 and 48px in light, each above
  level 1 with a second tight layer; one denser layer in dark); levels 2 and 4
  sit midway between their neighbours and level 6 extends level 5 by a
  quarter. `shadowThumb` is the three-layer shadow of switch and slider
  thumbs. CSS blur values are converted with `fortalBlurRadius` so Flutter's
  Gaussian matches the designed one.
- Motion: `FortalMotion` holds the durations (instant 100, fast 150, exit
  140, standard 200, considered 360ms), the eases (enter, standard, exit and
  in-out cubic béziers), the springs (responsive, gentle, snappy, smooth,
  morph and the 440ms transform spring) and the stagger steps. Motion does not
  vary with the accent, appearance, radius or scaling, so these are constants
  rather than scope tokens.

## Motion helpers

The `motion` item (`motion/motion.dart`) holds the visual-only helpers that
compositions build on where one Mix animation config per styler is not
enough. None of them handles pointer input, focus, keyboard, semantics or
form state.

- `FortalTiming` is one value's motion: `FortalCurveTiming` (a duration and a
  curve, starting at rest) or `FortalSpringTiming` (a `SpringDescription`
  that starts from the value's current velocity). The named timings are
  `enter` (200ms ease-enter), `fade` (150ms ease-standard), `instant` (100ms
  ease-standard), `snappy`, `smooth`, `morph`, `pressIn` and `pressRelease`.
- `FortalSpringCurve` turns a spring into a `Curve` with its `duration`: the
  time the spring stays within 0.3% of its travel. `FortalSpringCurve.css` is
  the 440ms transform ease.
- `FortalAnimatedVisual` animates opacity, offset, scale and blur with a
  separate timing per channel (`FortalVisualTiming`), for a spring on the
  transform beside a short curve on opacity.
- `FortalSwap` cross-swaps a child when its key or type changes. The outgoing
  child leaves layout at once and keeps painting at its last size.
  `FortalSwapMotion.icon` is the icon switcher (scale 0.6, 2px blur, snappy
  in, 150ms out). `FortalTextSwap` swaps strings with
  `FortalSwapMotion.text` (0.3em rise out of a 4px blur over 200ms, 0.3em
  lift into a 2px blur over 150ms) and can stagger the new words by
  `staggerWord`. It wraps unless `maxLines` caps its lines, with `overflow`
  for the text past the cap. Staggered words are boxes of their own in the
  line, so under a cap each word keeps to one line and overflows the same
  way.
- `FortalSizeMorph` springs its size toward its child's, with separate width
  and height timings, clipping while they differ.
- `FortalIndicatorTrack` paints an indicator behind the
  `FortalIndicatorAnchor` that matches `selected` and springs it to the next
  one, keeping velocity when the selection changes again in mid-flight.
- `FortalRollingText` rolls each digit on a 0 to 9 wheel in the direction the
  number moved (1.05em per step, opacity `1 - d^1.5 × 1.1`, blur `3d` px,
  0.2em feathered edges); new place values grow in on `morph`, old ones
  leave on `smooth`.
- `FortalUnderline` draws a line a given offset below the first baseline,
  which `TextDecoration` cannot.

Under reduced motion (`RemixReducedMotionBuilder`) every helper jumps to its
end state, except that opacity fades over `instant`: swaps crossfade, and
sizes, indicators and wheels move at once.

## Components

`classic` is absent from button, icon button, card, checkbox, radio, switch,
slider, progress, text field, text area, segmented control, and kbd. There are
no aliases or deprecations. Kbd has one look (`soft`) and segmented control
one (`surface`); neither takes a `variant`. Other variants
and behavioral APIs are listed in the catalog. Toast's independent `classic`
floating treatment is not a raised-card/control variant and uses the ordinary
elevation scale.

Resting cards and controls cast no shadow and carry no gradients. Crisp inset
frames are borders, not elevation. A hovered button or card may cast the
resting or raised shadow and thumbs carry `shadowThumb`; menus, popovers,
dialogs, tooltips and toasts cast the floating levels.

Fortal's elevation shadows carry no ring, so the anchored menu, select,
popover and combobox panels share a 1px gray-7 edge. The menu paints its
edge as a foreground decoration, so items sized to a panel width keep it.

The menu trigger is a 32px framed control: gray 2 in a gray-7 frame with a
14px corner, 12px padding, a 13px medium label, a gray-11 leading icon and a
15px gray-10 chevron. Under the pointer it mutes to gray 3 with a gray-8 frame
and the resting shadow; pressed takes gray 4; while open it keeps the muted
fill and strong frame and turns the chevron over. The panel opens 6px below
the trigger, aligned to its end edge, at least 192px wide with 5px of padding
inside its edge and a 20px corner. It fades in over 150ms while it rises 5px
and grows from 97% toward the trigger on the 440ms CSS spring; its rows fade
and drop 2px into place, 35ms apart for the first four. Rows stay mounted
through entry and exit so early keyboard navigation keeps focus. The panel leaves in 100ms,
sinking half as far. Rows are 36px (32px at size 1) with an 11px inset, a 14px
corner, 13px gray-12 labels and 16px gray-11 icons; `solid` marks the row
under the pointer or keyboard with gray 3, `soft` with the accent's third
alpha step, and a disabled row shows at 45%. Dividers are 1px gray 6 across
the panel's content box, 4px above and below.

Text fields are 32, 40 and 44px tall (`controlHeight1`–`controlHeight3`) and
text areas at least 2.75 times that (88, 110 and 121px), with a 14px
(`radius4`) corner, a 13px inset (12px plus the painted 1px frame) and 14px
`textField` text at every size. Surface fields and areas use the gray-2 fill
inside the `controlBorder` frame, so a field without a visible label can still
be found. Soft fields use the gray-3 fill inside the same frame. Hover and focus
turn the frame gray-12; there is no focus ring unless the theme asks for high
contrast. Error replaces the frame with error step 8 through hover and focus,
and the label stays gray-12. Disabled moves the fill to gray-3, keeps the
resting frame and fades the box (0.5 for a field, 0.6 for an area). The label
is 13px medium with 8px below it; the helper row is 12px gray-10 and the error
row 12px error-11, each with 8px above it inside the row, so a row that
closes takes its gap with it. Rows open on the smooth spring, fade in over
150ms and rise out of a 4px blur over 200ms; they close on the same spring and
fade out over 100ms. Frame and fill changes take 150ms on the standard ease.

Select triggers are 32, 40 and 44px tall with a 14px corner, a 13px inset,
a 12px gap and 13px text. The surface trigger is gray-2 inside a gray-7
frame (`controlBorder` with `highContrast`); hover, press and the open panel
move it to gray-3 inside a gray-8 frame, and keyboard focus adds the gray-8
frame to the focus ring. Soft rests at gray-3 in gray-8 and engages at gray-4;
ghost has no fill until engaged. Disabled fades the trigger to 0.5. A trigger
always paints its value or gray-10 placeholder and a gray-10 chevron, so under
WCAG 1.4.11 its frame is not the information that identifies it; a text field
can be empty and unlabelled, so its frame is. The chevron turns half a turn
while open on the transform spring, which the trigger's colors share. A new
value rises 0.35em out of a 4px blur over 200ms (an earlier one drops) while
the old one leaves 0.3em into a 2px blur over 150ms. The panel is the raised
surface in a gray-7 frame with the floating shadow, a 16px corner, 6px
padding plus 2px above and below the list, 4px off the trigger and at least
as wide. It grows in from 6px toward the trigger and 0.97 scale over 200ms on
the enter ease, and leaves to half that offset and 0.98 over 100ms; under
reduced motion it only fades. Items are 36px rows with a 10px corner, 11px
before and 10px after, 13px text and a 16px check; pointer, keyboard and
press take the gray-3 fill over 100ms, and `highContrast` moves surface and
ghost highlights to accent step 12 under step 1 text. Disabled items fade to
0.45.

Checkbox, radio and switch draw the control ink (`accentIndicator`,
`accentTrack`) under every accent. The checkbox is an 18px square with a 5px
corner in a 1px `controlBorder` frame that turns gray 10 on hover; selected,
its fill springs in from 60% and its 1.75px check draws on along its length,
then morphs point by point into the dash. The radio is a 17px circle whose 7px
dot stays mounted: it grows from 40% when chosen and previews at 22% while an
empty radio is pressed. The radio `card` variant wraps mark and copy in a
framed card row with 12px padding that fills gray 3 on hover and takes a
control-ink frame over a 5% tint when selected. Labels are 13px medium, 12px
from the control, with a muted description 2px below; radio labels read
gray 11 until selected. The switch is a 42 by 24 pill with a 3px inset and an
18px thumb in `shadowThumb` that glides on the smooth spring and stretches 5px
while held. Off tracks are `controlTrack` (`controlTrackHover` on hover) under
`controlThumb`; on thumbs are `accentThumb` with a 2px `accentThumbRing`
where the thumb needs an outline, or `accent1` against the high-contrast
`accent12` track. Selected
soft switches put a control-ink thumb on a 10% tint, `accentContent` under the
theme's high contrast. Disabled checkboxes, radios and switches fade to 50%
and keep their state colours. Their focus ring circles the 40px touch target
with the 14px control corner.

Sliders take a 6px `controlTrack` rail and an `accentRange` fill under a
22px `controlThumb` lifted by `shadowThumb`, in a 40px row (5px, 18px and the
40px touch target at size 1; 7px, 24px and 44px at size 3). The thumb carries
a 2px `accentThumbRing` where the fill needs an outline and in high contrast.
A held thumb lifts to 116%. Keys, track presses
and new values glide it on the snappy spring while a dragged thumb follows the
pointer. Thumbs draw no hover look. The soft range mixes the control ink 55%
toward the track. Disabled sliders fade to 50% and keep their colours; the
thumb keeps the contiguous slider focus ring. Geometry and state precedence are
shared with the range slider.

Progress bars carry their value without text, in two extents. The bar is a
5, 7 or 9px pill with a 1px `controlBorder` and a gray 3 track. The fill uses
accent step 9 (step 8 for soft), moving to step 10 where needed for 3:1 on
the remaining track. It slides in at full width to keep its rounded end at
every value. The theme or family `highContrast` flag uses step 12 for the
fill and gray 10 for the border. A full `FortalProgress` fills in the success color in
both looks; a caller's fill still wins. Value and semantics are unchanged.

Buttons and icon buttons are 32, 40, 44 and 48px tall at sizes 1 to 4 (the
`controlHeight` steps), with 12, 14, 16 and 16px corners, 12, 16, 18 and 20px
side padding plus the 1px frame, a 13px medium label and 16px icons at every
size. Every variant is ink and neutral under every accent. Solid keeps its ink
fill in every state: hover shows 91% of the button and casts the resting
shadow, press 84%, disabled 52%. With visible focus or high contrast, hover
and press recolour the fill so that the ring stays opaque. Surface fills with gray 2 inside a gray-7
frame, outline is the same frame with no fill; both mute to gray 3 and cast
the resting shadow on hover and take gray 4 on press. Soft is a gray-3 fill
that deepens to gray 4. Ghost is the full control box with gray-11 text that
turns ink over a gray-3 fill on hover. Disabled non-solid buttons draw gray-10
text. A held button scales to 97% (an icon button to 96%). Every change runs
150ms on the standard ease. Loading keeps the resting look; the label fades
out and a 1.5px three-quarter ring fades and grows in, turning once per 700ms.
High contrast fills solid with accent step 12 and moves frames to gray 8 and
ghost text to ink. No solid state filters the painted subtree, and
`fortalClearFilter()` still clears a caller's own filter when disabled.

The polish board presents all families and sizes in light/dark pairs on a 4px
grid. Check padding against height, text centering, matched icon size/gap,
40px hit targets, and distinct hover/press/disabled states in both modes.
Caller style overrides are always merged last.

## Tabs

The tab bar hugs its tabs: a gray-3 fill inside a 1px gray-7 border with
14px corners. Each tab carries half of the 4px gap on either side, so the
gap holds in whatever row the caller lays the tabs out in. The selected tab
shows a raised pill: gray 2 with a 1px gray-7 border, 11px corners and
`shadow1`, inset 4px from the top and bottom of the tab's 40px touch target,
so a 32px pill sits in a 42px bar. The pill glides over 200ms on
`easeStandard`; a capture of the reference glide fits that ease (sum of
squared error .013) and not the snappy spring (.52). Triggers are 32px tall
with 11px corners, an 88px minimum width (64px at size 1), 12px side padding
(8px) and a 13px (12px) medium label that never changes weight. Labels are
gray 10 at rest, gray 12 under the pointer and accent 11 when selected; a
disabled tab shows at 50%. Colours change over 150ms.

High contrast, from the theme or a tab's `highContrast`, lifts resting labels
to gray 11 and the selected label to accent 12 (4.5:1 on the bar and the
pill), and the theme's switch moves both borders to gray 10 (3:1 on the bar
and the page).

`FortalTabView` is hand-written so that it can default its transition. The
panel sits 16px under the bar in 13px gray-11 text. The incoming panel fades
in over 200ms on `easeEnter` while it slides 8px into place on the smooth
spring; the outgoing panel fades out over 100ms while it slides 6px the
other way, out of layout. The slide follows the direction the selection
moved. A `null` `transitionBuilder` swaps at once, as reduced motion does.
Wrap the views in `FortalSizeMorph` to spring the height between panels.

## Accordion and disclosure

An accordion is a flush list. Each item carries a 1px gray-7 bottom rule, and
`FortalAccordionGroup` wraps `RemixAccordionGroup` under the rule above the
first item. Triggers have no fill: 44px tall at size 2 (40px at size 1, 76px
at size 3), 8px top and bottom (18px at size 3), no side inset, and 18px
between the title and the 17px chevron. Titles are 13px medium (12px, 17px),
gray 12 at rest and gray 11 under the pointer. The chevron is gray 10 at rest
and gray 12 under the pointer and while open, when it turns half a turn.
Colours and the turn ride the snappy spring. Panels are 13px gray-11 text
with 24px at the end and 18px below (40px and 20px at size 3, in 15px text).
`soft` keeps the list and draws the chevron and the open title in accent 11
(accent 12 under high contrast). A disabled item shows at 50%.

Panel height opens over 200ms on `easeEnter` and closes over 150ms on
`easeStandard` through `contentMotion`; captures of the reference fit those
curves (summed squared error .009 and .0003) and not the smooth spring its
source names. `FortalAccordion` is hand-written with the generated
constructors so it can default `fortalAccordionTransition`: the content's
opacity, a 6px rise and a 2px blur follow the panel's height, and the content
stays in the semantics tree while it fades in.

A disclosure draws one such item between a top and a bottom rule. Its trigger
is the caller's widget, so it takes the title text and gray-10 icons through
the default text and icon themes, and the icons turn gray 12 (accent 11 for
`soft`) under the pointer and while open.

High contrast moves every rule to gray 10, 3:1 on the page in both modes.

## Color picker

`FortalColorPicker` is a 304px panel on `colorPanelSolid` in a gray-7 frame
with a 26px corner. The panel insets 6px (14px at the bottom) and each
control sits 8px further in, 14px from the edge. It holds a 164px saturation
and brightness area with a 16px corner, a hue bar and an opacity bar drawn as
14px pills inside 24px pointer targets, a 40px hex input and a row of
swatches. Painted parts sit 14px apart, 16px above the input.

Every thumb is a 22px circle filled with the color it reports, inside a 3px
white ring over a `0 2px 8px` 30 percent shadow, with a 1px 12 percent inner
edge. A held thumb grows to 1.2 times on the 440ms spring curve. The area and
the bars carry a 1px 8 percent inner edge. The input is gray 3 in a gray-7
frame with a 14px (`radius4`) corner, 10px side insets and 12px tabular gray-12
text; hover and focus move the frame to gray 12. Text that is not a color,
such as `#12`, keeps that frame while it is typed and moves it to `error8`
when Enter submits it. Swatches are 26px chips in 30px targets, 6px apart in a
32px row, with a 1px 10 percent inner edge; the current one is drawn at 78
percent inside a 2px gray-12 ring. More swatches than the row holds scroll
sideways; the row paints out to the panel's frame, so a swatch at either end
keeps its whole focus ring, and Tab scrolls the focused swatch or the add
button into view. Transparent colors show a 5px checker: `#d7d7d7` on white,
`#4d4d4d` on `#2e2e2e` in dark.

The panel floats on `0 18px 36px` 12 percent and `0 2px 6px` 6 percent
shadows, `0 20px 44px` 50 percent in dark. Keyboard focus draws the 2px
`focus8` ring 2px clear of the thumb's circle or of the swatch; the input
marks focus with its gray-12 frame. `highContrast`, or the theme's switch, moves the
panel, area, bar, input and chip edges to gray 10 and adds a 2px `#0b0b0b` ring
outside each thumb's white ring, so one of the two rings stands 3:1 clear of
any color under the thumb; the focus ring then sits 2px clear of the dark
ring. Thumbs jump to the value; nothing follows the
pointer on a spring. Tests cover the default geometry and colors, each focus
ring, the held thumb with and without reduced motion, the error edge, contrast
ratios in both modes under the flag and the theme switch, first-frame
semantics, right-to-left and caller insets.

Three optional parts fill the picker's `header`, `details` and
`swatchesLeading` builders. `FortalColorPickerHeader` is a 32px chip of the
color with a 1px 10 percent inner edge, the name in 12px gray 11 over the hex
text in 13px medium tabular gray 12, and a Done button. The row is at least
32px tall and grows with larger text. The Done button is a 32px square with a
12px corner and an 18px check in gray 11 that fills with gray 3 and turns
gray 12 under the pointer and shrinks to 0.96 while held. The chip sits 6px
from the panel's edge and the area 14px under it. `FortalColorPickerContrast`
shows a 36 by 28px sample of the color on a background (white by default) with
a 9px corner and a gray-7 frame, the WCAG 2 ratio in 13px medium tabular
gray 12, a 12px gray-11 caption that gives way first, and the grade in a 22px
pill: `success` on a 14 percent tint of itself for AAA (7:1) and AA (4.5:1),
`warning` on 16 percent for AA large (3:1), `error8` on 12 percent for Fails.
The sample and pill grow with larger text, and the grade moves to a new line
when it cannot fit beside the sample and ratio. The readout measures the
selected color over the background, including its opacity when the alpha
control is hidden. A Display P3 color or background is measured in sRGB.
The unrounded ratio determines the grade. If rounding to two decimal places
would raise it, show the ratio as below the cutoff, such as `<4.5:1`.
Assistive technology gets the row as one sentence, with “below 4.50 to 1”
for that example. Custom labels receive the unrounded ratio.
`FortalColorPickerAddSwatch` is a 30px circle with a dashed gray-8 edge and a
16px plus in gray 11; it reports a press and stores nothing, so the app owns
the swatch list. Done and Save commit a valid pending hex edit once, including
when activated by assistive technology. Save uses the color the owner accepts
on rebuild. If the owner declines or the edit is invalid, Save uses the last
accepted color. Removing or disabling Save during that rebuild cancels the
request. Both buttons take Fortal's focus ring.

`FortalColorPickerPopover` opens the whole panel from a swatch trigger: a 44px
pill on `colorPanelSolid` with a gray-7 frame, the resting shadow, the 32px
chip 6px from its start edge, and the name over the hex text with 16px after
it. Larger text makes the trigger taller. The frame turns gray 8 under the
pointer and keyboard focus draws the focus ring; a touch or click anywhere
hides the ring again. The trigger's frame and the grade pill change at once
under reduced motion, iOS Reduce Motion included. The popover owns the
trigger's press, focus and semantics and draws no frame of its own. The panel
opens at once over the trigger, measured from the trigger's laid-out height,
and prefers to sit one pixel out on each side; against a viewport edge,
collision handling shifts it inside, so that side's offset becomes zero. The
panel stays inside the safe area and above the keyboard, scrolls when it is
taller than the space it has, and takes its width from the picker's style, so
a caller's width wins. Done closes it. Under `highContrast`, or the theme's
switch, the panel frame, chip, sample, dashed and trigger edges move to gray
10 and the grade's text to gray 12. Format switching, saved-swatch editing, an eyedropper and a reveal
animation are not built. Tests cover the full cell's geometry, text values,
the grade thresholds and tones, presses, first-frame semantics with and
without reduced motion, focus rings, 24px targets, the popover's open, close
and placement, a short viewport, the keyboard, 200% text, right-to-left, a
caller's width, eight swatches, iOS Reduce Motion, a Display P3 surface, and
contrast ratios in both modes under the flag and the theme switch with the
panel open.

## Combobox

Combobox promotes `apps/demo/lib/components/combobox.dart` into the registry.
Its surface/soft and size1/size2/size3 axes match TextField; it calls the same
field recipe for geometry, text and disabled look, with its own frame: gray-7
at rest on surface, the accent frame while focused with the panel closed, and
gray-8 over the gray-3 fill while hovered or open (the pointer wins over
focus; error keeps error step 8). The floating panel is `colorPanelSolid` in a
gray-7 frame with the floating shadow (`shadow5`), a 20px (`radius6`) corner,
5px padding, an 8px gap, a 300px height bound and no drawn scroll thumb. It
rises 6px and grows from 0.97 at its top edge on the snappy spring while it
fades in over 150ms, and leaves 4px up to 0.98 over 100ms; under reduced
motion it only fades. Rows grow from a 36px minimum with 12px horizontal and
6px vertical padding, a 15px corner, 13px gray-12 labels and one gray-3 fill
for hover, keyboard highlight and press over 80ms. Acceptance appears as the
field value; there is no persistent selected state, and rows that
`isOptionDisabled` marks have no disabled style yet. No preset behavior is
added. Test coverage includes both modes, every accent, field states,
contrast, panel motion and RTL at 200% text.

## Card

A card is the page surface (`colorSurface`) inside a 1px gray 7 frame with a
20px corner and 18px padding (size1, the default); size2 is 20px padding, and
sizes 3 to 5 pad 24, 32 and 48px inside a 24px corner. On hover the frame
darkens to gray 8, the raised shadow (`shadow3`) appears and the card lifts
2px, all on the snappy spring; the hover variant owns that timing, so focus
lands at once. Keyboard focus darkens the frame inside the shared focus ring.
There is no press fill; selection tints the card gray 3. `padded: false` runs
content to the frame for full-bleed media. The ghost card has no fill or frame
until hovered or focused (gray alpha 3) and sits in a negative margin equal to
its padding. High contrast, from the theme switch, draws the frame in gray 10
and the hovered or focused frame in gray 11.

## Data table

The data table defaults to `surface`: a `colorSurface` panel inside a 1px
gray 7 frame with a 14px corner (radius step 4). size2, the default, pads
cells 16px across with no vertical padding, in a 44px header and 52px rows,
with 13px text tracked -0.01em; size1 is 12px, 12px text, a 40px header (the
touch target) and 44px rows, and size3 is 20px, 15px text, 48px and 60px.
Header labels are medium gray 10; a hovered or focused sortable header turns
its label gray 12 and shows a gray 10 arrow at 60%, 6px from the label and
leading it in end-aligned columns. Every state draws the same `arrowUp`
glyph, 16px at size2. The sorted column is tinted from header to last row
with the foreground at the alpha that lays gray 3 over the surface, so row
hover and selection still show through; its label and arrow are gray 12, and
a descending sort turns the arrow a half turn on the snappy spring. Gray 7
rules the header and the footer, gray 6 the rows, and the surface drops the
last row's rule. Rows fill with 3% of the foreground on hover, 8% of the
accent when selected and 11% when both, easing over 200ms; labels ease over
150ms. The selection column is 44px and never narrower than the touch
target. `ghost` keeps the cells and rules on the page with no frame.

`FortalDataTableSelectionFooter`, passed as `footerBuilder`, shows `N rows`
or `N selected` in gray 12 beside a quiet Clear selection button, 44px tall
under a gray 7 rule; the count swaps with the motion kit's text swap and the
arriving text keeps its semantics. The labels are the caller's.

High contrast, from the theme switch, draws the header labels and footer in
gray 11, the hover arrow in solid gray 11, and the frame and every rule in
gray 10.

## Text, code, keys, dividers and charts

These families have no counterpart in the reference set, so they take the
neutral language of the badge, avatar and table. Text, heading and
typography keep the foundation's type ramp (Inter body, Geist display) and
gray 12 ink. Inline code is set in Geist Mono (Menlo and Consolas as
fallbacks); `soft` is a gray 3 fill under gray 12 ink and `outline` a 1px
gray 7 ring, like a neutral badge, and both take the accent only with
`accent: true`; `solid` stays ink. A key cap is a gray 3 fill inside a 1px
gray 7 hairline under gray 11 text. Dividers are the gray 7 page hairline.
Charts draw gray 6 gridlines, the table's row rule, and ring their points in
the surface colour. High contrast, the family flag or the theme switch, lifts
the code ring and the key-cap hairline to gray 10 and key text to gray 12;
the theme switch also draws dividers in gray 10.

## Avatar

Every avatar is a circle at every theme radius: 24, 28, 36 (size3, the
default), 48, 64, 88, 96, 128 and 160px. `soft`, the default, is neutral under
every accent: a gray 3 fill inside a 1px gray 7 hairline under gray 12
initials. `solid` keeps the accent's solid roles, ink under every accent. One
and two initials share each size's medium label: 10, 10, 12, 13, 15 and 20px,
then 20px scaled with the circle from 88px, tracked -0.01em. Icons fill half
the circle. A photo that loads after the first frame fades in from a 4px blur
over 200ms on the enter curve; reduced motion swaps it at once. High
contrast, the family flag or the theme switch, draws the hairline in gray 10.

`FortalAvatarStatusDot`, passed as the avatar's `badge`, draws presence at
the bottom end corner inside the hairline: a success-green dot for online and
a gray 10 dot for offline, 8px at sizes 1 and 2 (1.5px ring), 10, 12 and 13px
at sizes 3 to 5, and 14px inset 4px from size 6 (2px rings in the surface
colour, inside a gray 7 hairline at 70%). A new status grows in from 0.6 on
the snappy spring while the old one shrinks away over 150ms.

## Avatar group

Avatar group stacks soft avatars: `FortalAvatarGroupSize` size1–size4 select
avatar sizes 2–5 (28/36/48/64px; size2, 36px, is the default). Each avatar
slides 6px under the next, later faces on top, and wears a 2px ring in the
surface colour inside a 1px gray 7 hairline, so faces stay distinct where they
cross. A hovered face rises above its neighbours, its hairline darkens to
gray 8 over 150ms, and an ink pill with the member's name rises 3px into view
8px above it. A member that names an `accent` keeps that accent's tint.
`max` (default 4) counts every visible slot, the count included: a group of
up to `max` members shows them all; a larger one shows the first `max − 1`
and a `+N` counter for the rest, capped at `99+`. The counter is a soft
avatar with gray 11 tabular figures; a changed count rises in (or drops in,
when it falls) with a short blur.

The row is one semantics node labelled with every member's name, the counted
ones included, or with `semanticLabel`; it has no focus stop, and the name pill
is visual only. `highContrast` reaches every avatar, draws every hairline in
gray 10 and the count in gray 12, and the theme's high contrast lifts the
hairlines the same way. A caller `style` merges last into each. Tests cover
both modes, per-member accents, images, the count and its edges (`max` 1,
exactly `max`, one more, 150 members), hover, RTL order and 200% text.

## Badge

A badge is a 24px label (size2, the default) with 10px sides, a 6px corner
and 12px medium text on a line box of its own height, tracked -0.005em with
tabular figures; size1 is 20px (8px sides, 5px corner, 11px text) and size3
28px (12px, 7px, 13px). The corner follows radius step 1, so it scales with the
theme radius and becomes a pill under `FortalRadius.full` or `pill: true`.
Every variant draws a 1px border, transparent unless it strokes, so all four
keep one box.

Colour comes from `FortalBadgeTone`, not the ambient accent. `neutral`, the
default, is the secondary gray, so a badge stays gray under every accent;
`accent` follows the theme accent; `success`, `info`, `warning` and `danger`
read the status roles and `teal` to `amber` the categorical tones. Each tone
mixes in OKLab: the tint is 10% of the tone over the surface (12% in dark),
the label 84% of the tone over the foreground (94% in dark, 76% for the warm
warning and amber in light), the hairline 14% of the tone over gray 7 (22% in
dark). `soft` is the tint, `surface` adds the hairline, `outline` keeps the
hairline over no fill. `solid` is ink (gray 12 under the page colour) for
neutral, the accent's solid roles for `accent`, and the tone under the page
colour otherwise. Colours ease over 200ms on the standard curve.

High contrast, from `highContrast: true` or the theme switch, mixes the label
at 45% of the tone (at least 7:1 on its tint in both appearances, every tone
and accent) and strokes the hairline in the full tone (at least 3:1 on the
page). Solid labels keep at least 4.5:1.

## Breadcrumbs

Breadcrumbs promote the dashboard header's trail into the registry: a
hand-written row of `FortalBreadcrumbItem(label, onPressed:, semanticLabel:)`
steps. `FortalBreadcrumbsSize` size1–size3 set text1/text2/text3 (12, 13 and
15px); chevrons are 16/13 of the text size and sit 6/13 of it from the steps,
so size2, the default and the dashboard's, has 16px chevrons 6px away. Every
step sits in a 2px by 4px inset with 7px corners, which shape its focus
ring. A step with `onPressed` is a `FortalLink` at the trail's size in gray
11 that turns accent 11 under the pointer with an underline in its own colour
at 45%, and keeps the link's 40px target, focus ring and Enter activation. A
step without one is gray 10 regular text. The last step is the current page
in accent 11 medium and is never a link, whatever its `onPressed`. Colours
change over 150ms. High contrast lifts plain steps to gray 11 (4.5:1), the
current page to accent 12 and the chevrons to gray 10 (3:1).

Chevrons are gray-8 `chevronRight` glyphs, mirrored in right-to-left text and
excluded from semantics. The trail keeps to one line. Every step keeps its
natural width while the trail fits; past that, the chevrons and gaps keep
theirs and the steps take fair shares of the rest, so a short step stays
whole and the longer ones ellipsize. Even shares, as flexible row children
take, would cut a long step beside a short one when the whole trail fits.
A step narrower than one glyph and an ellipsis paints nothing, so no step is
cut below that floor: the text's font size, the ellipsis and the step's
inset, at the ambient text scale. Where a share would fall under it, the
leading steps collapse one by one into a single muted "…" mark, with the
chevron of the last of them after it, until every step still showing
reaches the floor. A leading step no wider than the mark stays ahead of it,
because the mark in its place would take as much room. The current page
never collapses; when nothing else can, it takes what is left. The mark
takes no pointer. Collapsed steps keep their semantics nodes and their
keyboard focus, whose ring draws around the mark. A collapsed step paints
nothing inside its own box, so a label short enough to fit the mark's width
never shows over it. A mark that does not show
and a chevron between collapsed steps are left out of layout, painting and
semantics.
Item `semanticLabel`s replace their labels. The trail is a navigation landmark
whose steps stay their own nodes, named by its `semanticLabel` or
"Breadcrumb". The layout reports its first step's baseline, dry and laid out,
and clips its painting when even the mark and one chevron are wider than the
box. Tests cover both modes, sizes, keyboard focus and activation, fitting,
truncation and collapsing, RTL and 200% text.

## Link

A link is accent text (accent 12 under `highContrast`). Its underline, shown
per `underline`, is the text's own colour at 45%, and whole under
`highContrast`, where `auto` always underlines.

## Search field

`FortalSearchField` uses `NakedSearchField` for behavior and `FortalTextField`
for the editor. The size (`size1`–`size3`) and variant (`surface` or `soft`)
match the text field at each text scale. An optional `label` shows above the
field; `semanticLabel` names it either way. There is no helper text. The
leading 18px (`space18`) `search` glyph is gray-10 at rest and gray-12 while
the field is focused or filled. `textInputAction` defaults to search.
Caller-supplied controllers and focus nodes remain caller-owned. Removing the
caller's controller preserves its last editing value.

The clear button is a 24px circle with a 16px `close` glyph in gray-10; under
the pointer it takes the gray-3 fill and a gray-12 glyph, and a press scales
it to 0.96. It sits in a 24px slot the field always reserves at its end, so
the editor's width and tap area do not change when Clear appears, and its
`touchTargetMin` (40px minimum) target is centered on that slot inside the
field. It grows in from 0.8 out of a 2px blur (scale on the snappy spring,
fade over 150ms) and leaves the same way in 100ms. Clear is visible only when
the field is enabled, editable, and nonempty. It shares the editor's tap
region, takes no Tab stop, and has its own semantics node so Flutter web does
not lose editor focus when it appears.

Clear empties the text, calls `onChanged('')` before `onCleared`, and returns
focus to the editor whether activated by tap, semantics, or Escape. An Escape
that clears also consumes repeats and release. During active composition in
an enabled, editable field, the input method keeps the press through release.
A fresh Escape in a read-only or empty field bubbles, even if a read-only
editor retains a composing range. A caller `style` merges last.

## Action button

`FortalActionButton` composes `FortalButton.solid` at `size2`: 40px tall,
18px (`space18`) sides, an 8px gap and a 17px trailing icon slot. Hover
adds the resting shadow and keeps the fill and opacity; a press scales to
0.97 without thinning; disabled shows at 70%. The widget holds one visual
phase (`FortalActionPhase` idle, pending, success) and runs `onAction`:
pending shows `pendingLabel` ("Saving") beside a 16px spinner, keeps the
button enabled and focused, ignores presses and does not scale; success shows
`successLabel` ("Saved") beside a check that draws its stroke over 200ms
after 50ms, and returns to idle after `resetAfter` (2400ms). A failure
returns the button to idle. The `onActionError` supplied at the press
receives the error and stack trace even if the button has since rebuilt.
Disposal cancels delivery to that handler. Without a handler, errors reach
the zone. If the idle, pending, success or accessible label changes during
a run, the button keeps the original progress text and accessible name
until completion. It then shows the replacement action idle, without a
success announcement. A replacement during success immediately clears that
feedback. Rebuilding callbacks alone preserves the run and reset deadline.
Use a new widget key to distinguish actions that share every label.
The new label rises 2px over 150ms with ease-enter as the old
label fades over 100ms. The width follows on the snappy spring.
The arrow leaves 8px forward and returns from 6px behind; the spinner and
the check grow from 0.6 out of a 2px blur. Under reduced motion everything
crossfades over 100ms and the check is drawn at once. Semantics, focus and
keys are the button's own.

## Copy button

`FortalCopyButton` composes `FortalButton` at `size1`: `outline` is the
`surface` look and `plain` the `ghost` look. It is 32px tall with 12px
sides, a 14px corner (`radius4`), 13px medium text and a 16px glyph 8px
before the label. Outline hover mutes the fill to gray 3 with no shadow;
plain hover inks gray-11 text to gray 12 over gray 3. Disabled shows at 50%
and keeps its colors. The label keeps the width of the widest of `label`,
`copiedLabel` and `failedLabel`, so the button never resizes; `iconOnly`
makes it a 32px square named by `label`. A press writes `value` to the
clipboard. Success draws a check in `success` and shows "Copied"; a refused
write shows an alert mark in `error9` and "Failed"; both reset after
`resetAfter` (1800ms). Each successful write calls its original `onCopied`
while the button remains mounted. Only the latest press can update the
label, glyph and announcement. Changing `value` clears feedback and
invalidates pending visual and spoken updates, even if the old value returns.
Glyphs grow from 0.7 on the snappy spring and fade over 100ms.
The check draws over 200ms after 60ms and redraws on every copy.
The new word rises 3px over 200ms after 40ms while the old one lifts 3px
over 100ms; the glyph color moves over 150ms. Under the theme's high
contrast the outline border is gray 10.

## Split button

`FortalSplitButton` joins a `RemixButton` and a `FortalMenu` trigger in one
pill: a 1px edge around both halves and a 1px hairline between them. The
`solid` default is gray 12 with gray-1 text, a 14px corner (13px on the
halves inside the edge), a 40px main half with 16px sides and a 38px
chevron half behind a hairline of gray 12 mixed 18% toward the page; hover
mixes the fill 12% toward the page and press or open 20%. `surface` is
gray 2 inside a gray-7 border (gray 10 under the theme's high contrast),
fully round, with a 32px main half at least 142px wide, 12px sides and 12px
text, a 32px chevron half behind a gray-6 hairline, gray-3 hover and gray 3
mixed 55% toward gray 7 for press and open. Disabled halves show at 52%.
The pill presses to 0.97 over 100ms with the main half and springs back on
the 440ms spring; the chevron half never scales. The 16px chevron turns
over on the 440ms spring while the menu is open. The menu is a `size1`
`FortalMenu` opened 4px below the chevron half, aligned to its end, 12px
from the viewport. Disabling the split button immediately dismisses the
menu and cancels any pending selection. A changed label rises in and the
main half's width follows on the snappy spring. A changed icon swaps on
the icon motion.

## Pagination

`FortalPagination` lays out a previous step, up to five page buttons and a
next step, 4px apart, wrapping when the row is too narrow. The window is
centered on `page` and clamped to `1..pageCount`. Every control is a 32px
(`controlHeight1`) square with a 14px corner (`radius4`), no fill and no
touch-target growth, in 12px (`text1`) tabular gray-11 text or a 16px
chevron; hover fills gray 3 and inks to gray 12 over 150ms. The current page
is gray 12 over one mark: gray 2 in a 1px gray-7 border (gray 10 under the
theme's high contrast) with the resting shadow, which moves to the next
current page on the snappy spring. The steps press to 0.96 and show at 40%
at either end of the range. When the window shifts, every number starts the
shift's slots along (a slot is ten ninths of a control) and springs home on
the smooth spring, and arriving numbers fade in over 200ms (ease-enter);
leaving numbers go at once. Under reduced motion nothing slides and the mark
jumps. Pages are named "Page n"; the steps "Previous page" and "Next
page". The mark, step targets and "Current page" hint all use the nearest
available page. A range change never calls `onPageChanged`. An empty
range has no current page and both steps are disabled.

## Password field

`FortalPasswordField` is a default `FortalTextField` (40px, gray-2 fill in
the strong border that inks under the pointer and while focused) with
`obscureText` until the toggle shows the password. The toggle is a 30px
button with a 14px corner, inset 4px inside the border on the top, bottom
and end, with no gap before the text. Its 18px eye (stroke 1.75) is gray 10,
gray 12 under the pointer over gray 3 and while the password shows; it
presses to 0.96. Showing draws a slash across the eye over 200ms
(ease-standard), cutting a 5-unit gap in the outline beneath it; hiding
undraws it. Under reduced motion the slash jumps. The toggle is named "Show
password" or "Hide password" for what it will do. Pointer activation keeps
editor focus and selection. Keyboard users can Tab to the toggle. Corrections,
suggestions, smart quotes, smart dashes and personalized keyboard learning
stay off in both states. Autofill hints default to `password`.

## Button group

`FortalButtonGroup` lays `RemixButton` and `RemixIconButton` segments in one
frame: a 1px edge with a 14px corner around segments that have no fill of
their own. `size2` (default) is 40px tall with 38px segments and 14px
sides; `size1` is 32px with 30px segments and 12px sides. Text is 13px
medium; a segment is at least as wide as it is tall, and one without a
label is a square. `outline` (default) is gray 2 inside a gray-7 border
(gray 10 under the theme's high contrast, dividers too) with gray-12 text;
`solid` is gray 12 with gray-1 text. A 1px divider stands between
segments, 11px from the top and bottom (9px at `size1`): the border color
on `outline`, gray 12 mixed 20% toward the page on `solid`. One highlight
sits 3px inside the active segment with a 10px corner: gray 3 on
`outline`, mixed 30% toward gray 8 while pressed; gray 12 mixed 13% toward
the page on `solid`, 22% while pressed. The active segment is the one
under the pointer, else the pressed one, else the chevron while its menu
is open; a segment that cannot be pressed never takes it. The highlight
appears in place over 150ms, travels between segments on the snappy
spring, fades out over 150ms where it sat, and jumps under reduced motion;
the dividers beside it fade out. A pressed segment's content dips to 0.97
(0.9 for a square) over 100ms and returns on the 440ms spring. The
optional chevron segment is 34px wide (26px at `size1`) in gray 11 (`solid`:
gray 12 mixed 72% toward the page), takes the text color and turns over on
the 440ms spring while its menu is open, and never dips. Its `FortalMenu`
is at least 208px wide, opens 6px below the chevron and ends on the
frame's end edge, 12px from the viewport. A disabled group shows at 52%; a
disabled segment shows its content at 40%. A segment keeps the width of
the widest label in its `reserve`, so a change between them swaps in
place; any other label change springs the width. Labels keep to one line.
Segments keep their natural widths while the group fits its box; in a
narrower one the squares and the chevron keep theirs, and the labelled
segments take fair shares of the rest, shortest first, with their labels
ellipsized. Even shares, as flexible row children take, would cut a long
label beside a short one in a group that fits. No labelled segment narrows
under its least width: its sides around its icon and the gap after it, and
never less than its height. A group too narrow even for those becomes a
horizontal viewport: it clips the segments and their highlight at the frame,
keeps every segment's semantics node, and scrolls a segment into view when
keyboard focus or assistive technology reaches it. A pointer does not scroll
it. The clip applies only then, so the focus ring of a group that fits shows
outside the frame. Keyboard focus draws the focus ring on the
segment. A segment follows its action across a reorder,
including a move into the first position. The group matches the accessible
name and occurrence by default. Supply a stable `FortalButtonGroupItem.key`
when names repeat or change to preserve focus and label transitions.
Removing a focused action lets Flutter restore the previous focus in the
scope. Disabling the group closes the menu.

## Stepper

`FortalStepper` is a read-only steps indicator; the app owns `current`, and
`steps.length` marks the flow complete. Each `FortalStep` is a 28px marker
over a 13px (`text2`) medium label on a 20px line, 12px below the marker, and
an optional 12px (`text1`) gray-10 description 2px under it. A horizontal
stepper fills its width: every step but the last takes an equal share and
keeps 16px clear at its end. A vertical stepper puts the text 12px beside the
marker, 4px down, with 18px under each step (20px when `compact`).

An upcoming step is a surface (gray 2) disc in a 1px gray-8 stroke with its
number in 12px medium tabular gray 10 and a gray-10 label. The current step
has a 1.5px accent-9 stroke, a gray-12 number and label, and a 36px ring in
accent A3 behind the disc. A complete step is an accent-9 disc with a 14px
check in the accent swatch contrast and a gray-11 label. A step with `error`
is a disc tinted 10% toward error 9 in a 1.5px error-9 stroke with a 14px
alert; its message replaces the description in error 9, and its ring, when
current, is error 9 at 16%.

Connectors are 2px gray-7 pills that start 8px after one marker and end 8px
before the next; the accent-9 fill scales from the finished step's edge (the
right edge in right-to-left, the top when vertical).

`details: current` shows only the current step's description; errors always
show. `compact`, or a horizontal stepper 480px wide or narrower, shows the
markers only, and a horizontal one names the current step (or
`completeLabel`) 12px underneath.

When `current` moves, each connector fills or drains on the smooth spring,
80ms after the one before it. A glyph leaves over 150ms (scale 0.5, 2px
blur) while the next arrives on the snappy spring; the check draws its stroke
over 200ms (ease-enter) 40ms later, and the alert's dot grows in 160ms later.
The ring grows from 0.6 on the snappy spring 120ms after the last connector
starts and leaves over 150ms. Disc, ring and label colours move over 200ms.
Descriptions rise in out of a 4px blur while their slot springs to the new
height. Under reduced motion every change is immediate.

Under the theme's high contrast the upcoming stroke and the track are gray
10, muted numbers, labels and descriptions are gray 11, the accent stroke
and complete disc are accent 11 with the check in the page colour, and the
connector fill is accent 12.

Each step is one semantics node named by its label and status ("Account,
Completed"; "Current step"; "Not started"; "Error"), with the description or
error as its value. A new current step is announced politely ("Step 2 of 4:
Workspace"), as are `completeLabel` and a new error. The stepper takes no
input.

## Empty state

`FortalEmptyState` fills its width and centres a column: a 40px round tile
(gray 3 in a 1px gray-7 border) holding a 24px gray-11 `icon` (the folder by
default); the `title`, 18px below, in 15px (`text3`) medium gray 12 on a 1.4
line; the `body`, 8px below, in 13px (`text2`) gray 11, at most 288px wide;
and an optional `action` 18px under the copy. Side padding is 18px. Vertical
padding is 8% of the window width, held between 24px and 40px. Title and
body wrap into lines of even length: each takes the narrowest width that
keeps its line count.

The tile fades in from 0.92 over 360ms (ease-enter) when the state first
appears. A new `icon` swaps with the icon motion. A new `title` or `body`
rises in out of a 4px blur over 200ms while the old one lifts away over
150ms, and the copy block springs to its new height on the smooth spring.
Under reduced motion the tile and the swaps fade only and the height jumps.

Under the theme's high contrast the tile border is gray 10.

The title is a heading at `headingLevel` (3 by default); the tile is
decorative; `semanticLabel` names the state as a region. The arriving copy
is in the semantics tree from its first frame and the leaving copy is not.

## Hover card

`FortalHoverCard` is a second recipe on `RemixTooltip`
(`fortalHoverCardStyle`): a read-only panel at most 296px wide with 16px
padding, a 20px (`radius6`) corner, a 1px gray-7 border, the raised surface
(`colorPanelSolid`), the floating shadow (`shadow5`) and 15px (`text3`)
gray-12 text. It opens 8px under the trigger's start edge, 12px inside the
window, after the pointer rests on the trigger for 500ms, at once on
keyboard focus, and inside the 300ms skip window of another tooltip. It
closes 140ms after the pointer leaves both the trigger and the card.

The card grows from 96% and travels 4px away from its trigger on the smooth
spring, pivoting on the corner nearest the trigger, while it fades in over
160ms (ease-enter). It leaves in 120ms, moving back over the first 100ms.
Under reduced motion it only fades.

`FortalHoverCardProfile` is a person preview: a 48px round portrait (the
image, or the name's initials in 13px medium on gray 3, in a 1px gray-7
border) 12px beside a 15px medium name and a 13px gray-11 role, each on one
line; a 13px gray-11 bio; numbers in 15px medium tabular figures over 12px
gray-10 labels, 20px apart, 12px under a 1px gray-6 rule; and a 12px gray-10
footer line. Rows sit 12px apart and settle in from 4px below over 200ms,
40ms after the card opens and 35ms apart.

Under the theme's high contrast the frame, the portrait border and the rule
are gray 10 and muted text is gray 11.

The trigger child is visual content: the hover card takes no tap, focus or
name from it. The card is not focusable and is read with the trigger as its
tooltip; `semanticLabel` replaces that text.

## Drawer

`FortalDrawer` is the Fortal dialog recipe (`fortalDialogStyle`) on a panel
anchored to one screen edge (`fortalDrawerStyle`), shown with
`showFortalDrawer` over `showRemixDialog`. `side` is right (the default),
left, top or bottom, and is physical: it does not flip in right-to-left
layouts. The panel fits above the keyboard. Its surface reaches the screen
on the anchored edge while its header and body stay inside the safe area.

A side panel is `min(480px, screen width - 16px)` wide and full height. A
top or bottom panel is full width and at most `min(512px, screen height)`
tall, and hugs shorter content. The two corners away from the screen edge
have a 22px radius; every side but the screen edge has a 1px gray-7 border.
The panel uses the raised surface (`colorPanelSolid`) and the floating
shadow (`shadow5`). The header pads 20px, holds the 17px medium title, the
13px gray-11 description (at most 512px wide) 8px below it and the dialog's
32px close button 18px after them, over a 1px divider. The body pads 20px,
scrolls under the header and sets 13px gray-12 text. A bottom panel draws
a 36 by 4px gray-8 grab bar at 75% opacity, 9px inside its top border; it
is decoration and takes no drag. On screens 640px wide or narrower a side
panel leaves 12px of the screen, the radius is 18px and the padding 18px.

The scrim is the theme overlay at 38% with a 4px blur. It fades in over
200ms (ease-enter) and out over 150ms (ease-standard). The panel springs in
from its edge on the smooth spring at full opacity, and returns to it in
200ms (ease-standard), holding full opacity for the first 65% and fading
over the rest. Under reduced motion the scrim and panel only fade, over
100ms.

Under the theme's high contrast the border, the divider and the grab bar
are gray 10, and the grab bar is opaque.

The close button, focus trap, Escape and scrim dismissal, focus return and
dialog semantics are `RemixDialog`'s.

## Time picker

`FortalTimePicker` is a facade over `RemixSelect<FortalTime>` styled with
`fortalTimePickerStyle`, which reshapes the surface `fortalSelectStyle`. The
listbox, keyboard, selection, focus and semantics are the select's, and the
value is the caller's (`value`, `onChanged`).

The field stacks a 13px medium gray-12 label, the trigger and an optional
12px gray-10 description, 8px apart, and fills the width it is given. The
trigger is 40px tall with a 12px inset inside its 1px frame, a 16px gray-10
clock and a 9px gap before the time, which is 13px gray-12 in tabular
figures (`9:00 AM`, or `09:00` for `FortalTimeFormat.twentyFourHour`). The
placeholder (`Select a time`) is gray 10. Hover, press and the open menu
strengthen the frame and take the muted fill; the chevron turns and a new
time rolls in as in the select.

Options run every `minuteStep` minutes from midnight (15 by default; 1, 5,
10, 15 or 30). If the caller's time falls between options, it keeps its
own selected row in time order until the caller replaces it. Changing the
interval alone never calls `onChanged`.

The menu opens 6px under the trigger at its width, at most
250px tall, with 5px padding, a 20px (`radius6`) corner, a 1px gray-7
border, the raised surface and the floating shadow. Options are 36px rows
with a 12px inset, a 15px corner and 13px tabular text; the highlighted row
takes gray 3 over 80ms, and the chosen time ends in a 6px gray-12 dot.

The clock is painted by the recipe; Remix icons have no clock. The visible
label is excluded from semantics because the trigger carries it as its name.
Under the theme's high contrast, or `highContrast`, the field takes the
select's high contrast look, the clock, placeholder and description are
gray 11, and the dot on a highlighted row is accent step 1.

## Scroll area

`FortalScrollArea` decorates the caller's scrollable, which takes the same
`controller` (and, for `orientation: both`, a nested horizontal scrollable on
`horizontalController`). Scrolling, wheel, keyboard, thumb drag and track
paging are Flutter's own; the platform's scrollbars are turned off under the
area only.

Each bar is a 5px pill of gray 12 at 30%, 4px from the outer edge, 3px short
of each end and at least 28px long. Over the track or while dragged it is
7px at 46%. With both axes each bar stops 13px short of the corner. Bars sit
on the right and bottom edges in either text direction. A touch takes the
thumb within 24px of its centre; a mouse takes the 13px strip.

`scrollbars: auto` shows the bars while scrolling and while the pointer is
over the area, and hides them `hideDelay` (900ms) after scrolling stops,
fading over 360ms; `always` keeps them whenever the content overflows.
Content that fits draws no bar. Under reduced motion the bars appear and
hide at once.

Each edge with content past it fades out over the hidden distance, up to
`fade` (28px), so the fade grows in with the first pixels of scroll; 0 turns
the fades off. Horizontal fades follow the reading direction.

Under the theme's high contrast the bars are gray 10, and gray 11 over the
track. `semanticLabel` names the area as a region.

## File dropzone

`FortalFileDropzone` draws a file drop target and its file list; the app owns
the files. Flutter has no file drop or file picker, so the app opens its
picker in `onPressed`, sets `dragging` (and optionally `dragPosition`) from
its drop plugin, and lists `FortalDropzoneFile` rows (`name`, the formatted
`size`, `status` none, uploading, uploaded or failed, `progress` 0 to 1,
`error`, `retryable`). `onRetry` and `onRemove` report the row's button.

The zone is one `RemixButton` named by `label` and described by
`description` and `note`, in a 24px-cornered surface (gray 2) with a 1px
gray-8 dashed edge half a pixel in: 3.5px dashes in 7px periods, the count
fitted to the perimeter (at least 8). Three 36 x 44 sheets (a 7px corner,
1px gray-7 border, the raised surface, two faint lines and a 14px up
arrow) sit 10px under the 26px top padding, over the 13px medium `label`
(gray 12), the 13px `description` (gray 11) 6px below and the 12px `note`
(gray 10) 6px below that; 34px pads the bottom and 18px the sides. Under the
pointer the fill is gray 3, the edge gray 10 and the sheets fan from
-10/10 degrees to -15/15. While `dragging` the fill takes 2.5% of the
accent, the edge 40% of it and closes into a solid line over 200ms, the
sheets spread to -22/22 degrees and lift, the label swaps to `dropLabel`,
and the zone breathes to 1.012 every 2.2s. A `dragPosition` adds a 260px
wash of the accent at 6% and a 180px light on a 1.5px ring at the edge.
`compact` folds the sheets and note on the smooth spring, pads 16px top and
bottom, and steps the corner to 20px. Keyboard focus draws the Fortal focus
ring around the zone.

A new `error` opens 12px under the zone in 13px error-9 text after a 14px
warning glyph, is announced, and shakes the zone 7px side to side over
420ms.

Rows sit 4px under the zone (or inside it, 12px in) with 8px between them:
a 58px box with a 1px gray-7 border, a 14px corner, 8px padding (9px at
the start), a 20px file glyph in a 40px box, the 13px medium name and a
12px gray-10 meta line (size, a dot and the status). An upload shows
`Uploading NN%` over a 4px accent bar on a gray-7 track, both driven by one
smooth spring; a finished upload reads `Uploaded` with a drawn success
check once the bar is full, and the bar folds away; a failure shows its
reason in error 9, tints the border 26% toward error 9, shakes, and offers
a 30px pill Retry when `onRetry` is set and the file is retryable. Remove
is a ghost icon button. New rows open from nothing, rising 22px from 0.94
out of a 4px blur, 56ms apart. Removed rows leave the semantics tree and
keyboard traversal immediately. Their actions are disabled as they fold
away. Under 440px Retry keeps only its icon; under 300px the
glyph steps aside. Each status change is announced once: a file added, removed,
uploaded or failed, and a new error. Removing the row that holds keyboard
focus moves focus to the nearest row that stays, or to the zone.

Under the theme's high contrast the edge is gray 10 (accent 11 while
dragging) and muted text gray 11. Under reduced motion changes fade or
jump, and nothing breathes or shakes.

## Surface

Surface promotes the dashboard's emphasis surfaces into the registry. The card
has one resting look, so a page built from cards alone asks the same
attention of every block; `FortalSurfaceVariant` settles that hierarchy once.
`fortalSurfaceStyle()` is the card recipe at a `FortalCardSize`
(size1–size5: 18/20/24/32/48px padding, radius 6/6/7/7/7, that is 20/20/24/24/24px;
default size2) with the variant's fill and hairline. Emphasis comes from fill
and contrast alone: unlike the card, no surface variant lifts or casts a
shadow on hover.

| Variant | Rest | Hover | Press |
| --- | --- | --- | --- |
| `surface` | colorSurface, gray7 frame | gray8 frame | no change |
| `soft` | accentA3, accentA4 frame | accentA5 frame | accentA4 fill |
| `quiet` | grayA2, grayA3 frame | grayA4 frame | grayA3 fill |
| `inverse` | the surface card in the opposite appearance | | |

`FortalSurface` renders `inverse` inside a nested theme in the other mode with
no background, so its text, controls and charts resolve their own tokens and
keep their contrast: a dark panel in light mode and a light one in dark mode,
for the one block a page leads with. `padded: false` runs content to the
frame, as a cover image or a table needs.

With `onPressed` the whole surface is one button: it takes the hover, press,
the card's focus ring and Enter/Space, and its required `semanticLabel`
replaces the child's own semantics. Without `onPressed`, a `semanticLabel`
names the surface as a container. A caller `style` merges last. This absorbs
the dashboard's pressable surface; its `standard` and `tinted` emphases are
`surface` and `soft`. Tests cover every variant in both modes, sizes,
interaction fills, inverse contrast for every accent, keyboard focus, RTL and
200% text, and `spec_conformance` holds every variant flat.

## Enforcement

- `tool/check_fortal.dart` (`melos run fortal:check`) holds the catalog against
  source enums, defaults, public constructors, recipe inventory, and tests.
- `tool/fortal_palettes/generate.dart --check` rejects drift between
  `fortal_colors.json` and the generated Dart source.
- `test/fortal/fortal_foundation_test.dart` checks the foundation scales and
  fitted control roles in both contrast modes for each accent and appearance,
  plus the type ramp, radius ladder, shadow conversion and motion constants.
- `test/fortal/palette_contrast_test.dart` checks, under the high contrast
  switch, labels on the labelled pair, marks on the mark fill, alpha soft
  labels composited over their tints, and the ramp targets for every accent
  and the error red. It also covers non-curated/extreme brand seeds, dark
  mark placement, family inks, distinct hovers for labelled solids, the error
  red's separation from Caju, and the `controlBorder`, `controlTrack` and
  `accentThumbRing` guarantees.
- `test/fortal/fortal_on_solid_ink_test.dart` resolves real button, badge,
  checkbox, radio and switch styles for every palette in both modes through
  idle, hover and press under the high contrast switch. Labels must read
  `contrast` on the labelled fill; checks and dots the derived mark ink on the
  indicator; switch thumbs white with their outline.
- `test/fortal/fortal_custom_palette_roles_test.dart` covers hand-authored
  split palettes (bright indicator beside a deep labelled solid), reuse of a
  supplied ink only where it reaches 3:1, five-argument constructors, a solid
  without hover, a deep track against a dark page, and the two-argument
  `computeAccentThumbRing` call.
- `test/dashboard/dashboard_theme_panel_test.dart` renders the theme panel and
  checks every selected accent swatch's tick on its fill, idle, hovered and
  pressed, in both modes.
- `test/fortal/fortal_control_contrast_render_test.dart` renders mounted
  controls with high contrast off and on across all palettes, surfaces and
  appearances. It measures empty outlines, checks, mixed dashes, radio dots,
  off and selected switch thumbs, slider thumbs, progress track and fill
  extents at 0, part and full, text input borders, and solid
  and high-contrast button labels and focus rings through hover, press and
  focus combinations, including a real pointer hover followed by a press.
- `test/fortal/spec_conformance_test.dart` checks theme defaults, token values,
  error roles independent of accents and custom palettes, flat surfaces, filled
  fields, and scaling.
- Focus, control matrices, keyboard/semantics and theme-scope tests retain
  Remix/Naked UI behavior coverage. Fortal-owned goldens cover both modes.
- `tool/generate_fortal_catalog.dart --check`, `docs:check`, registry derivation,
  and installed-consumer checks prevent source/documentation/distribution drift.

### Slider and range slider

`range_slider` installs `FortalRangeSlider`, depending on the shared `slider`
recipe. Both use `FortalSliderSize` (size1–size3), `FortalSliderVariant`
(surface, soft), and high contrast. The demo's reviewed slider treatment is the
source for their shared polish: 48px interaction height at normal scaling,
accentA7/2px hover halo, accentA6/space1 press halo with an accent12 edge,
and a contiguous accent11/2px visible-focus ring. The zero focus gap prevents
rail-coloured notches between neighbouring handles. Dark idle handles use a
neutral gray3 edge. Disabled sliders show gray5 rail, gray8 interval and a
gray4 light / gray9 dark face with gray9 hairline, using srcOver in both modes;
interaction halos are suppressed. Per-thumb state belongs to Remix.
Two ordered values, minimum spacing, snapping, RTL and semantics retain Remix's
API.

## Calendar and picker families

Four independently installable hand-written composites retain Remix's
controlled civil-date APIs; CalendarSpec has no widget generator target, and
pickers combine five independently overridable child stylers.

- Calendar: 328px wide at normal scale, seven day slots that scale with text.
  Each day is a circle 2px in from each side of its slot, with 4px between
  rows, and every month shows six weeks so the height never changes. The
  header is `fortalCalendarHeader`: the month and year in text3 medium on the
  left, and 32px pill buttons with 16px gray11 chevrons on the right that fill
  gray3 under the pointer and sink to 96% while held. Weekdays are text1
  medium gray10 on a 24px line, 6px above the days; the header sits 14px above
  them.
- Days: text2 tabular gray12 numbers, gray3 under the pointer, 94% while held,
  medium when today. Unavailable and disabled days are gray10 at 42%;
  unavailable days add a strike. The keyboard ring is the shared outline.
- Selection: painted under the days by `fortalCalendarSelectionLayer`, an
  accent9 disc on each end and, for ranges, an accentSurface pill across each
  week. Discs glide on the morph spring and grow from 70% when the selection
  arrives. Selected and end numbers are medium `accentSwatchContrast`, or
  black or white where a palette's swatch ink falls under 4.5:1 on the disc.
  A range draft tints the days it would cover.
- Months slide one slot and 16px on the smooth spring and fade toward 40% as
  they leave (`fortalCalendarMonthTransition`).
- Pickers: the date picker trigger is a 40px field with the 14px control
  corner, a 1px gray7 frame on gray2, a 16px gray10 calendar icon and
  chevron 9px from 13px tabular text, 12px in from each side; hover and the
  open state take gray3 and a gray8 frame, and the trigger never scales. The
  value fills the trigger so the chevron sits at its end. The range trigger
  is a raised field with an 18px corner, the resting shadow, 13px medium
  text, 10px gaps and 14/12px inline padding. Popovers open 8px below the
  trigger: 320px wide with 16px padding and the 20px panel corner for a date,
  10px padding and a 26px corner for a range. They drop 8px and grow from 95%
  on the snappy spring while fading in, and leave over 150ms
  (`fortalCalendarPanelTransition`). Calendars inside are 288px (date) and
  252px (range) wide. `fortalCalendarFooter` prints the selection, or the
  empty-selection label, in muted 12px text under a gray6 rule. A pick closes
  the popover after 300ms, so the disc lands first. Nested month and year
  selector panels cap at six touch targets for a date and six and a half
  for a range, plus the two borders. The caps scale with text to keep the
  lower edge clear of the day numbers. Both have a persistent gray9 scroll
  cue.
- Caller styles merge last. `summaryBuilder`, localized labels, RTL and range
  semantics pass through unchanged. No new date or interaction machinery.

The calendar regression suite exercises both modes, actual pointer and keyboard
states, geometry, contrast and 200% RTL. The polish board adds all four families
to Inputs, so its Linux Inputs master must be regenerated on Linux.

## Charts

The `chart` item styles `mix_chart`'s line, bar and pie charts; data, bounds,
ticks, tooltips and semantics stay `mix_chart`'s. The plot is transparent and
frameless and clips its marks.

- Value axis: `mix_chart` measures formatted ticks and reserves enough width
  for their labels and `space2` label space. Line-chart ticks stay centered
  on their values (`fitInside` off), so the top tick extends half a label
  line above the chart: leave that room above a line chart inside a clipping
  parent. Bar charts keep their end ticks fitted inside, because `mix_chart`
  clips the whole bar chart, labels included. The category axis keeps its
  edge labels inside the plot.
- Labels are `text1` in `gray11`; the horizontal grid is `grayA5` at
  `borderWidth1`.
- Series colors meet WCAG 1.4.11's 3:1 on the page and the solid and
  translucent panels. `fortalChartPalette` starts with the accent's
  `accentIndicator`, then the other named families without the accent's own;
  `computeChartSeries` takes each family's first step from 9 that keeps
  Fortal's 3.05:1 mark margin there, and does the same for an accent
  indicator that falls short. `highContrast` uses step 12 throughout. Color
  never carries meaning alone: label the series or slices.
- Series order after the accent: Mar, Caju, Céu, Serra, Sol, Duna, Jambo,
  then Orla's gray. Green, orange and blue are the most distinct families, so
  they lead; violet, amber, coral and rose follow, and gray, the least
  distinct, is last.
- Pie labels are off by default. A chart that shows them colors each slice's
  label with `fortalPieSliceLabelColor(sliceColor)` (installed as
  `<prefix>PieSliceLabelColor`), which picks white or Orla's dark step-1 ink
  to meet WCAG 1.4.3's 4.5:1 on every series color.
- Legends are the caller's, as in Vanilla: the `chart` item ships none. The
  `dashboard_demo` item's `FortalDashboardChartLegend` is a worked example.
- Bars round all four corners with `radius2`, as Vanilla's do. `mix_chart`
  applies one radius to positive and negative bars alike, so rounding only
  the top would round a negative bar at its baseline.
- A marker on an axis bound is cut by the plot's clip. Give the data room
  past its extremes with the axis bounds; turning clipping off would let
  lines cross the axes when bounds are narrower than the data or the
  viewport zooms.
