import 'package:flutter/widgets.dart';
import 'package:remix/remix.dart';

import '../theme/theme.dart';
import '../motion/motion.dart';
import 'avatar.dart';

/// The sizes an avatar group comes in: avatar sizes 2 to 5. Pixel values
/// are at 100% theme scaling.
enum FortalAvatarGroupSize {
  /// 28px avatars.
  size1,

  /// 36px avatars. The default.
  size2,

  /// 48px avatars.
  size3,

  /// 64px avatars.
  size4,
}

/// One person in a [FortalAvatarGroup].
@immutable
class FortalAvatarGroupMember {
  const FortalAvatarGroupMember(
    this.name, {
    required this.initials,
    this.image,
    this.accent,
  }) : assert(name != ''),
       assert(initials != '');

  /// The person's name. The group announces it; it is never drawn.
  final String name;

  /// One or two characters, shown until [image] loads, or instead of it.
  final String initials;

  /// The person's picture.
  final ImageProvider<Object>? image;

  /// The accent that tints this member's avatar. Null keeps the ambient one.
  final FortalAccentColor? accent;
}

/// A stack of soft avatars for the people behind something, at most [max]
/// wide. When there are more members than that, the last slot is a `+N`
/// counter for the rest.
///
/// Each avatar overlaps the one before it by 6px and wears a 2px ring in the
/// surface color inside a 1px gray hairline, so the faces stay distinct where
/// they cross. The hovered face rises above its neighbours and its hairline
/// darkens over 150ms. A member with an [FortalAvatarGroupMember.accent]
/// keeps a tint of that accent. The counter is a muted circle in secondary
/// gray with tabular figures, and a changed count rises in (or drops in, when
/// it falls) with a short blur.
///
/// The group is one node to assistive technology. It announces
/// [semanticLabel], or every member's name, the counted ones included.
class FortalAvatarGroup extends StatefulWidget {
  const FortalAvatarGroup({
    super.key,
    required this.members,
    this.size = .size2,
    this.max = 4,
    this.highContrast = false,
    this.semanticLabel,
    this.style = const AvatarStyler.create(),
  }) : assert(max > 0),
       assert(semanticLabel == null || semanticLabel != '');

  /// The people shown, in order.
  final List<FortalAvatarGroupMember> members;

  /// The avatar size.
  final FortalAvatarGroupSize size;

  /// How many avatars the row shows, the count included.
  ///
  /// Up to [max] members all show. With more, the first `max - 1` show and
  /// a `+N` counts the rest, up to `99+`, so `max: 1` shows only the count.
  final int max;

  /// Strengthens every avatar as [FortalAvatar.highContrast] does, and
  /// darkens the hairlines to gray step 10.
  final bool highContrast;

  /// Replaces the announced list of names.
  final String? semanticLabel;

  /// Merged last into every avatar, the count included.
  final AvatarStyler style;

  @override
  State<FortalAvatarGroup> createState() => _FortalAvatarGroupState();
}

class _FortalAvatarGroupState extends State<FortalAvatarGroup> {
  int? _hovered;
  int? _named;
  int _rest = 0;
  FortalSwapDirection _countDirection = .up;

  @override
  Widget build(BuildContext context) {
    final members = widget.members;
    if (members.isEmpty) return const SizedBox.shrink();

    final scaling = FortalTheme.of(context).scaling.factor;
    final (avatarSize, extent) = switch (widget.size) {
      .size1 => (FortalAvatarSize.size2, 28.0),
      .size2 => (FortalAvatarSize.size3, 36.0),
      .size3 => (FortalAvatarSize.size4, 48.0),
      .size4 => (FortalAvatarSize.size5, 64.0),
    };
    final shown = members.length <= widget.max
        ? members.length
        : widget.max - 1;
    final rest = members.length - shown;
    if (rest != _rest) {
      _countDirection = rest < _rest ? .down : .up;
      _rest = rest;
    }
    final count = rest > 99 ? '99+' : '+$rest';
    final slots = shown + (rest > 0 ? 1 : 0);
    final step = (extent - _overlap) * scaling;

    Widget slot(int index, Widget avatar) => PositionedDirectional(
      key: ValueKey(index),
      start: index * step,
      top: 0,
      child: MouseRegion(
        onEnter: (_) => setState(() {
          _hovered = index;
          if (index < shown) _named = index;
        }),
        onExit: (_) => setState(() {
          if (_hovered == index) _hovered = null;
        }),
        child: avatar,
      ),
    );

    AvatarStyler ring(int index) => _ring(
      hovered: _hovered == index,
      highContrast: widget.highContrast,
    ).merge(widget.style);

    final children = [
      for (final (index, member) in members.take(shown).indexed)
        slot(
          index,
          _tinted(
            member.accent,
            FortalAvatar.soft(
              label: member.initials,
              foregroundImage: member.image,
              size: avatarSize,
              highContrast: widget.highContrast,
              fallbackLength: _fallbackLength(member.initials),
              style: member.accent == null
                  ? ring(index)
                  : _accentTint(widget.highContrast).merge(ring(index)),
            ),
          ),
        ),
      if (rest > 0)
        slot(
          shown,
          FortalAvatar.soft(
            label: count,
            size: avatarSize,
            highContrast: widget.highContrast,
            fallbackLength: _fallbackLength(count),
            labelBuilder: (context, spec, label) => FortalTextSwap(
              label,
              style: spec.style,
              direction: _countDirection,
              alignment: Alignment.center,
            ),
            style: _counter(widget.highContrast).merge(ring(shown)),
          ),
        ),
    ];
    final hovered = _hovered;
    if (hovered != null && hovered < children.length) {
      children.add(children.removeAt(hovered));
    }

    return Semantics(
      container: true,
      label:
          widget.semanticLabel ??
          members.map((member) => member.name).join(', '),
      child: ExcludeSemantics(
        child: SizedBox(
          width: slots * step + _overlap * scaling,
          height: extent * scaling,
          child: Stack(
            clipBehavior: .none,
            children: [
              ...children,
              if (_named case final named? when named < shown)
                _NameTip(
                  name: members[named].name,
                  center: named * step + extent * scaling / 2,
                  gap: extent * scaling + FortalTokens.space2.resolve(context),
                  visible: _hovered == named,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The member's name in an ink pill [gap] above the face centred on
/// [center]. It fades in and rises 3px over 150ms while [visible].
class _NameTip extends StatelessWidget {
  const _NameTip({
    required this.name,
    required this.center,
    required this.gap,
    required this.visible,
  });

  final String name;
  final double center;
  final double gap;
  final bool visible;

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    const reach = 240.0;

    return PositionedDirectional(
      start: center - reach,
      width: reach * 2,
      bottom: gap,
      child: IgnorePointer(
        child: TweenAnimationBuilder<double>(
          tween: Tween(end: visible ? 1 : 0),
          duration: still ? Duration.zero : FortalMotion.fast,
          curve: FortalMotion.easeStandard,
          builder: (context, shown, child) => Opacity(
            opacity: shown,
            child: Transform.translate(
              offset: Offset(0, still ? 0 : 3 * (1 - shown)),
              child: child,
            ),
          ),
          child: Align(
            alignment: Alignment.bottomCenter,
            child: Box(
              style: BoxStyler()
                  .color(FortalTokens.gray12())
                  .borderRadius(.all(FortalTokens.radiusCircle()))
                  .padding(
                    .symmetric(
                      horizontal: FortalTokens.space2(),
                      vertical: FortalTokens.space1(),
                    ),
                  ),
              child: StyledText(
                name,
                style: TextStyler()
                    .style(FortalTokens.text1.mix())
                    .fontWeight(FortalTokens.fontWeightMedium())
                    .color(FortalTokens.colorBackground())
                    .maxLines(1),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// How far each avatar slides under the next, at 100% scaling.
const _overlap = 6.0;

/// The 2px surface ring inside a 1px hairline every face and the counter
/// wear; the hovered face's hairline darkens.
AvatarStyler _ring({required bool hovered, required bool highContrast}) =>
    AvatarStyler()
        .border(
          .all(
            BorderSideMix(
              color: FortalTokens.colorSurface(),
              width: FortalTokens.borderWidth2(),
            ),
          ),
        )
        .shadow(
          BoxShadowMix(
            color: highContrast
                ? FortalTokens.gray10()
                : hovered
                ? FortalTokens.gray8()
                : _groupHairline(),
            spreadRadius: FortalTokens.borderWidth1(),
          ),
        )
        .animate(
          const CurveAnimationConfig(
            duration: FortalMotion.fast,
            curve: FortalMotion.easeStandard,
          ),
        );

/// Gray 7, or gray 10 under the theme's high contrast.
final _groupHairline = ContextToken<Color>(
  (context) => FortalTheme.of(context).highContrast
      ? FortalTokens.gray10.resolve(context)
      : FortalTokens.gray7.resolve(context),
);

/// The `+N` counter: secondary gray figures of one width, ink under high
/// contrast.
AvatarStyler _counter(bool highContrast) => AvatarStyler()
    .labelColor(highContrast ? FortalTokens.gray12() : _counterInk())
    .label(TextStyler().fontFeatures(const [FontFeature.tabularFigures()]));

/// Gray 11, or gray 12 under the theme's high contrast.
final _counterInk = ContextToken<Color>(
  (context) => FortalTheme.of(context).highContrast
      ? FortalTokens.gray12.resolve(context)
      : FortalTokens.gray11.resolve(context),
);

/// A member's own accent tint over the neutral soft avatar.
AvatarStyler _accentTint(bool highContrast) => AvatarStyler()
    .color(FortalTokens.accentA3())
    .labelColor(
      highContrast
          ? FortalTokens.accent12()
          : FortalTokens.accentContentAlpha(),
    );

/// [avatar] under [accent], or under the ambient accent when it is null.
Widget _tinted(FortalAccentColor? accent, Widget avatar) => accent == null
    ? avatar
    : FortalTheme(accent: accent, hasBackground: false, child: avatar);

/// The avatar's one- or two-character fallback typography for [label].
int _fallbackLength(String label) => label.characters.length == 1 ? 1 : 2;
