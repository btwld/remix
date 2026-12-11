import 'package:flutter/widgets.dart';
import 'package:demo/ui/ui.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

@widgetbook.UseCase(name: 'Stepper Component', type: FortalStepper)
Widget buildStepperUseCase(BuildContext context) => Center(
  child: _StepperStory(
    orientation: context.knobs.object.dropdown(
      label: 'orientation',
      options: Axis.values,
      labelBuilder: (axis) => axis.name,
    ),
    details: context.knobs.object.dropdown(
      label: 'details',
      options: FortalStepperDetails.values,
      labelBuilder: (details) => details.name,
    ),
    compact: context.knobs.boolean(label: 'compact'),
    declineCard: context.knobs.boolean(label: 'Decline the card'),
  ),
);

const _payment = 2;

class _StepperStory extends StatefulWidget {
  const _StepperStory({
    required this.orientation,
    required this.details,
    required this.compact,
    required this.declineCard,
  });

  final Axis orientation;
  final FortalStepperDetails details;
  final bool compact;
  final bool declineCard;

  @override
  State<_StepperStory> createState() => _StepperStoryState();
}

class _StepperStoryState extends State<_StepperStory> {
  var _current = 1;

  /// Set when Continue is pressed on Payment while the card is declined.
  var _declined = false;

  List<FortalStep> get _steps => [
    const FortalStep(label: 'Cart', description: '3 items'),
    const FortalStep(label: 'Shipping', description: 'Address and speed'),
    FortalStep(
      label: 'Payment',
      description: 'Card or bank transfer',
      error: _declined ? 'Card declined. Try another card.' : null,
    ),
    const FortalStep(label: 'Review', description: 'Confirm and pay'),
  ];

  void _continue() => setState(() {
    if (_current == _payment && widget.declineCard) {
      _declined = true;
      return;
    }
    _declined = false;
    _current += 1;
  });

  void _back() => setState(() {
    _declined = false;
    _current -= 1;
  });

  @override
  Widget build(BuildContext context) {
    final steps = _steps;
    final done = _current == steps.length;
    final vertical = widget.orientation == .vertical;

    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: vertical ? 320 : 560),
      child: Column(
        mainAxisSize: .min,
        crossAxisAlignment: .stretch,
        spacing: 24,
        children: [
          FortalStepper(
            steps: steps,
            current: _current,
            orientation: widget.orientation,
            details: widget.details,
            compact: widget.compact,
            completeLabel: 'Order placed',
          ),
          Row(
            mainAxisAlignment: .end,
            spacing: 8,
            children: [
              FortalButton.ghost(
                label: 'Back',
                onPressed: _current > 0 ? _back : null,
              ),
              FortalButton(
                label: done
                    ? 'Start over'
                    : _current == steps.length - 1
                    ? 'Place order'
                    : 'Continue',
                onPressed: done
                    ? () => setState(() => _current = 0)
                    : _continue,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
