import 'package:flutter/widgets.dart';
import 'package:remix/remix.dart';

void main() {
  runApp(
    WidgetsApp(
      color: const Color(0xFFFFFFFF),
      builder: (context, _) => const Center(
        child: SizedBox(width: 560, height: 280, child: MailLayoutExample()),
      ),
    ),
  );
}

class MailLayoutExample extends StatefulWidget {
  const MailLayoutExample({super.key});

  @override
  State<MailLayoutExample> createState() => _MailLayoutExampleState();
}

class _MailLayoutExampleState extends State<MailLayoutExample> {
  List<double> _sizes = const [1, 3];

  @override
  Widget build(BuildContext context) {
    return RemixResizablePanels(
      semanticLabel: 'Mail',
      sizes: _sizes,
      onSizesChanged: (next) => setState(() => _sizes = next),
      panels: const [
        RemixResizablePanel(
          semanticLabel: 'Folders',
          minSize: 120,
          collapsible: true,
          child: Center(child: Text('Folders')),
        ),
        RemixResizablePanel(
          semanticLabel: 'Messages',
          minSize: 200,
          child: Center(child: Text('Messages')),
        ),
      ],
      style: ResizablePanelsStyler()
          .border(.color(const Color(0xFFE0E0E0)))
          .resizeMotion(
            const CurveAnimationConfig(
              duration: Duration(milliseconds: 150),
              curve: Curves.easeOut,
            ),
          )
          .handle(
            ResizableHandleStyler()
                .color(const Color(0xFFE0E0E0))
                .grip(
                  BoxStyler()
                      .width(4)
                      .height(32)
                      .borderRadius(.circular(2))
                      .color(const Color(0x00000000)),
                )
                .restore(
                  BoxStyler()
                      .width(16)
                      .height(40)
                      .borderRadius(.circular(8))
                      .color(const Color(0xFFF2F2F2)),
                )
                .restoreGap(4)
                .restoreIcon(IconStyler().size(12))
                .onHovered(
                  ResizableHandleStyler()
                      .color(const Color(0xFF9E9E9E))
                      .grip(BoxStyler().color(const Color(0xFF9E9E9E))),
                )
                .onFocusVisible(
                  ResizableHandleStyler().color(const Color(0xFF0059B3)),
                )
                .onPressed(
                  ResizableHandleStyler()
                      .color(const Color(0xFF616161))
                      .grip(BoxStyler().color(const Color(0xFF212121))),
                ),
          ),
    );
  }
}
