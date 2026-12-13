import 'package:flutter/widgets.dart';
import 'package:naked_ui/naked_ui.dart';

import '../src/example_app.dart';
import 'naked_slider.0.dart' show SliderThumbPainter, SliderTrackPainter;

void main() =>
    runApp(const ExampleApp(child: Center(child: AreaSliderExample())));

class AreaSliderExample extends StatefulWidget {
  const AreaSliderExample({super.key});

  @override
  State<AreaSliderExample> createState() => _AreaSliderExampleState();
}

class _AreaSliderExampleState extends State<AreaSliderExample> {
  Offset _value = const Offset(0.6, 0.8);

  void _update(Offset value) => setState(() => _value = value);

  String _percent(double value) => '${(value * 100).round()}%';

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 304,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: 180,
              child: NakedAreaSlider(
                value: _value,
                onChanged: _update,
                semanticLabel: 'Saturation and brightness',
                semanticFormatterCallback: (value) =>
                    'Saturation ${_percent(value.dx)}, brightness ${_percent(value.dy)}',
                verticalSemanticActionLabels: const (
                  increase: 'Increase brightness',
                  decrease: 'Decrease brightness',
                ),
                builder: (context, state, child) => DecoratedBox(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: AlignmentDirectional.centerStart,
                      end: AlignmentDirectional.centerEnd,
                      colors: [Color(0xFFFFFFFF), Color(0xFF0044FF)],
                    ),
                  ),
                  child: DecoratedBox(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0x00000000), Color(0xFF000000)],
                      ),
                    ),
                    child: _thumb(state),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            // Web screen readers can use a standard slider for either axis.
            _channel(
              'Saturation',
              _value.dx,
              (x) => _update(Offset(x, _value.dy)),
            ),
            _channel(
              'Brightness',
              _value.dy,
              (y) => _update(Offset(_value.dx, y)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _thumb(NakedAreaSliderState state) {
    final alignment = state.thumbAlignment;
    return Align(
      alignment: alignment,
      // Center the thumb on the selected point, including at the edges.
      child: FractionalTranslation(
        translation: Offset(alignment.x / 2, alignment.y / 2),
        child: DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: const Color(0xFFFFFFFF), width: 3),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF142344),
                spreadRadius: state.isFocused ? 3 : 1,
                blurStyle: BlurStyle.outer,
              ),
            ],
          ),
          child: const SizedBox.square(dimension: 20),
        ),
      ),
    );
  }

  Widget _channel(String label, double value, ValueChanged<double> update) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ExcludeSemantics(child: Text('$label ${_percent(value)}')),
        SizedBox(
          height: 48,
          child: NakedSlider(
            values: [value],
            max: 1,
            step: 0.01,
            onChanged: (next) => update(next.single),
            semanticLabels: [label],
            builder: (context, state, _) => CustomPaint(
              painter: SliderTrackPainter(
                value: state.visualPercentageAt(0),
                startValue: state.visualPercentageOf(0),
                activeTrackColor: const Color(0xFF174CCE),
                trackColor: const Color(0xFFD8DFED),
              ),
              foregroundPainter: SliderThumbPainter(
                value: state.visualPercentageAt(0),
                thumbColor: const Color(0xFFFFFFFF),
                thumbSize: state.isFocused ? 22 : 18,
                borderColor: const Color(0xFF142344),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
