import 'package:flutter/widgets.dart';
import 'package:remix/remix.dart';
import 'package:demo/ui/ui.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

@widgetbook.UseCase(name: 'Hover Card Component', type: FortalHoverCard)
Widget buildHoverCardUseCase(BuildContext context) => Center(
  child: _HoverCardStory(
    name: context.knobs.string(label: 'name', initialValue: 'Ana Souza'),
    role: context.knobs.string(
      label: 'role',
      initialValue: 'Product designer, Payments',
    ),
  ),
);

class _HoverCardStory extends StatefulWidget {
  const _HoverCardStory({required this.name, required this.role});

  final String name;
  final String role;

  @override
  State<_HoverCardStory> createState() => _HoverCardStoryState();
}

class _HoverCardStoryState extends State<_HoverCardStory> {
  var _open = false;
  var _profileOpens = 0;

  @override
  Widget build(BuildContext context) {
    final handle = '@${widget.name.toLowerCase().replaceAll(' ', '.')}';

    return Column(
      mainAxisSize: .min,
      spacing: 12,
      children: [
        Row(
          mainAxisSize: .min,
          children: [
            const FortalText('Reviewed by '),
            FortalHoverCard(
              onOpenChanged: (open) => setState(() => _open = open),
              content: FortalHoverCardProfile(
                name: widget.name,
                role: widget.role,
                bio: 'Leads the checkout redesign. Ask about payment flows.',
                stats: const [
                  FortalHoverCardStat(value: '128', label: 'Reviews'),
                  FortalHoverCardStat(value: '34', label: 'Designs'),
                ],
                meta: const FortalText('Lisbon · 14:32 local time'),
              ),
              child: FortalLink(
                handle,
                onPressed: () => setState(() => _profileOpens += 1),
              ),
            ),
          ],
        ),
        FortalText(
          _profileOpens > 0
              ? 'Profile opened $_profileOpens×'
              : _open
              ? 'Card open'
              : 'Rest the pointer on the name, or tab to it',
          size: .size1,
          style: TextStyler().color(FortalTokens.gray11()),
        ),
      ],
    );
  }
}
