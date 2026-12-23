import 'package:flutter/widgets.dart';
import 'package:remix/remix.dart';
import 'package:demo/ui/ui.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

@widgetbook.UseCase(name: 'Scroll Area Component', type: FortalScrollArea)
Widget buildScrollAreaUseCase(BuildContext context) => Center(
  child: _ScrollAreaStory(
    orientation: context.knobs.object.dropdown(
      label: 'orientation',
      options: FortalScrollAreaOrientation.values,
      labelBuilder: (orientation) => orientation.name,
    ),
    scrollbars: context.knobs.object.dropdown(
      label: 'scrollbars',
      options: FortalScrollbars.values,
      labelBuilder: (scrollbars) => scrollbars.name,
    ),
    fade: context.knobs.double.slider(
      label: 'fade',
      initialValue: 28,
      min: 0,
      max: 64,
    ),
  ),
);

const _branches = ['main', 'release/2.4', 'fix/checkout-total', 'feat/search'];
const _authors = ['Ana', 'Leo', 'Mia', 'Rui', 'Tomás'];

final _deploys = [
  for (var i = 0; i < 40; i += 1)
    (
      number: 2041 - i,
      branch: _branches[i % _branches.length],
      author: _authors[i % _authors.length],
      minutes: 3 + i * 17,
    ),
];

String _ago(int minutes) =>
    minutes < 60 ? '$minutes min ago' : '${minutes ~/ 60} h ago';

class _ScrollAreaStory extends StatefulWidget {
  const _ScrollAreaStory({
    required this.orientation,
    required this.scrollbars,
    required this.fade,
  });

  final FortalScrollAreaOrientation orientation;
  final FortalScrollbars scrollbars;
  final double fade;

  @override
  State<_ScrollAreaStory> createState() => _ScrollAreaStoryState();
}

class _ScrollAreaStoryState extends State<_ScrollAreaStory> {
  final _vertical = ScrollController();
  final _horizontal = ScrollController();

  @override
  void dispose() {
    _vertical.dispose();
    _horizontal.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final both = widget.orientation == .both;
    final Widget child = switch (widget.orientation) {
      .vertical => ListView(
        controller: _vertical,
        children: [for (final deploy in _deploys) _Row(deploy)],
      ),
      .horizontal => ListView(
        controller: _vertical,
        scrollDirection: .horizontal,
        padding: const EdgeInsets.all(12),
        children: [for (final deploy in _deploys) _Tile(deploy)],
      ),
      .both => SingleChildScrollView(
        controller: _vertical,
        child: SingleChildScrollView(
          controller: _horizontal,
          scrollDirection: .horizontal,
          child: SizedBox(
            width: 720,
            child: Column(
              children: [
                for (final deploy in _deploys) _Row(deploy, wide: true),
              ],
            ),
          ),
        ),
      ),
    };

    return SizedBox(
      width: 380,
      height: widget.orientation == .horizontal ? 148 : 320,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border.all(color: FortalTokens.gray7.resolve(context)),
          borderRadius: BorderRadius.circular(16),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: FortalScrollArea(
            // A new orientation swaps the scrollable, so start it fresh.
            key: ValueKey(widget.orientation),
            controller: _vertical,
            horizontalController: both ? _horizontal : null,
            orientation: widget.orientation,
            scrollbars: widget.scrollbars,
            fade: widget.fade,
            semanticLabel: 'Recent deploys',
            child: child,
          ),
        ),
      ),
    );
  }
}

typedef _Deploy = ({int number, String branch, String author, int minutes});

class _Row extends StatelessWidget {
  const _Row(this.deploy, {this.wide = false});

  final _Deploy deploy;
  final bool wide;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
    child: Row(
      spacing: 12,
      children: [
        FortalText('#${deploy.number}', size: .size2, weight: .medium),
        Expanded(
          child: FortalText(deploy.branch, size: .size2, truncate: true),
        ),
        if (wide) SizedBox(width: 120, child: FortalText(deploy.author)),
        FortalText(
          _ago(deploy.minutes),
          size: .size1,
          style: TextStyler().color(FortalTokens.gray11()),
        ),
      ],
    ),
  );
}

class _Tile extends StatelessWidget {
  const _Tile(this.deploy);

  final _Deploy deploy;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.only(end: 8),
    child: SizedBox(
      width: 148,
      child: FortalCard(
        child: Column(
          crossAxisAlignment: .start,
          spacing: 4,
          children: [
            FortalText('#${deploy.number}', size: .size2, weight: .medium),
            FortalText(deploy.branch, size: .size1, truncate: true),
            FortalText(
              '${deploy.author} · ${_ago(deploy.minutes)}',
              size: .size1,
              style: TextStyler().color(FortalTokens.gray11()),
            ),
          ],
        ),
      ),
    ),
  );
}
