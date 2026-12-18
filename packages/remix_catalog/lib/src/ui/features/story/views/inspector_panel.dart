import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:mix/mix.dart';

import '../../../../domain/models/resolved_props.dart';
import '../../../core/shell_style.dart';

/// The Inspector and Motion tabs: the resolved style of the component on
/// the canvas, as it paints right now.
///
/// After each frame it reads the outermost Mix [StyleSpecProvider] below
/// [canvasKey], so hover, press and running animations show up as they
/// happen, and stories need no setup. It does no work while nothing
/// redraws, and none at all while the Preview tab is open, since it is
/// only built for these tabs.
class InspectorPanel extends StatefulWidget {
  const InspectorPanel({
    super.key,
    required this.canvasKey,
    this.motion = false,
  });

  /// Key of the canvas widget whose child is the story's root widget.
  final GlobalKey canvasKey;

  /// Shows durations (the Motion tab) instead of the style sections.
  final bool motion;

  @override
  State<InspectorPanel> createState() => _InspectorPanelState();
}

class _InspectorPanelState extends State<InspectorPanel> {
  var _props = const <ResolvedProp>[];
  var _hasSpec = false;

  @override
  void initState() {
    super.initState();
    _probeAfterFrame();
  }

  /// Reads the canvas after the next frame, then again after every frame
  /// that follows. A post-frame callback never asks for a frame itself, so
  /// an idle canvas costs nothing.
  void _probeAfterFrame() {
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _probe();
      _probeAfterFrame();
    });
  }

  void _probe() {
    final canvas = widget.canvasKey.currentContext;
    if (canvas is! Element) return;

    Element? root;
    canvas.visitChildElements((child) => root ??= child);
    final spec = root == null ? null : _firstSpec(root!);
    final props = spec == null ? const <ResolvedProp>[] : resolvedProps(spec);

    if ((spec != null) == _hasSpec && listEquals(props, _props)) return;
    setState(() {
      _hasSpec = spec != null;
      _props = props;
    });
  }

  @override
  Widget build(BuildContext context) {
    final groups = widget.motion
        ? [
            if (_props.where(isMotionProp).toList() case final motion
                when motion.isNotEmpty)
              SpecGroup('Durations', motion),
          ]
        : groupSpecProps(_props);

    if (groups.isEmpty) {
      return Text(
        !_hasSpec
            ? 'No Mix style on the canvas.'
            : widget.motion
            ? 'No motion values on this component.'
            : 'This component has no resolved values.',
        style: ShellText.body.copyWith(color: ShellColors.muted),
      );
    }

    return ListView(
      padding: .zero,
      children: [
        for (final (i, group) in groups.indexed)
          _Section(group: group, divided: i > 0),
      ],
    );
  }
}

/// The resolved spec of the first [StyleSpecProvider] in depth-first order:
/// the root of the first styled component.
Object? _firstSpec(Element element) {
  final widget = element.widget;
  if (widget is StyleSpecProvider) return widget.spec.spec;

  Object? found;
  element.visitChildElements((child) => found ??= _firstSpec(child));

  return found;
}

class _Section extends StatelessWidget {
  const _Section({required this.group, required this.divided});

  final SpecGroup group;
  final bool divided;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: .only(top: divided ? 16 : 0, bottom: 16),
      decoration: divided
          ? const BoxDecoration(
              border: Border(top: BorderSide(color: ShellColors.border)),
            )
          : null,
      child: Column(
        crossAxisAlignment: .stretch,
        children: [
          Text(group.label.toUpperCase(), style: ShellText.specSection),
          for (final prop in group.props) _Row(prop: prop),
        ],
      ),
    );
  }
}

/// One resolved value: its path, then its value in a chip on the end.
class _Row extends StatelessWidget {
  const _Row({required this.prop});

  final ResolvedProp prop;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const .symmetric(vertical: 8),
      child: Row(
        spacing: 12,
        children: [
          Expanded(
            child: Text(
              prop.path,
              style: ShellText.spec.copyWith(color: ShellColors.secondary),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          ConstrainedBox(
            // Long values, such as shadows, ellipsize instead of squeezing
            // the path out.
            constraints: const BoxConstraints(maxWidth: 160),
            child: _Value(prop: prop),
          ),
        ],
      ),
    );
  }
}

class _Value extends StatelessWidget {
  const _Value({required this.prop});

  final ResolvedProp prop;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const .symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: ShellColors.input,
        borderRadius: .circular(4),
      ),
      child: Row(
        mainAxisSize: .min,
        spacing: 6,
        children: [
          if (prop.swatch case final swatch?)
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                color: swatch,
                border: .all(color: ShellColors.track),
                borderRadius: .circular(2),
              ),
            ),
          Flexible(
            child: Text(
              prop.value,
              style: ShellText.spec.copyWith(color: ShellColors.text),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
