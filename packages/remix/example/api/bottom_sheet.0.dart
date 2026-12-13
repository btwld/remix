import 'package:flutter/material.dart';
import 'package:remix/remix.dart';

void main() {
  runApp(
    WidgetsApp(
      color: Colors.white,
      debugShowCheckedModeBanner: false,
      textStyle: const TextStyle(color: Color(0xFF202020), fontSize: 16),
      pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
        settings: settings,
        pageBuilder: (context, animation, secondaryAnimation) =>
            builder(context),
      ),
      home: const ColoredBox(color: Colors.white, child: BottomSheetExample()),
    ),
  );
}

final _sheetStyle = BottomSheetStyler()
    .maxWidth(560)
    .maxHeightFactor(.9)
    .color(Colors.white)
    .borderRadius(.top(const Radius.circular(20)))
    .handle(
      BoxStyler()
          .size(36, 5)
          .margin(.symmetric(vertical: 8))
          .borderRadius(.circular(3))
          .color(const Color(0xFFC4C4C4)),
    )
    .header(FlexBoxStyler().spacing(16).padding(.fromLTRB(20, 4, 12, 16)))
    .title(TextStyler().fontSize(17).fontWeight(.w500))
    .description(TextStyler().fontSize(13).color(const Color(0xFF585858)))
    .divider(BoxStyler().height(1).color(const Color(0x00E9E9E9)))
    .onScrolledUnder(
      BottomSheetStyler().divider(BoxStyler().color(const Color(0xFFE9E9E9))),
    )
    .body(BoxStyler().padding(.fromLTRB(20, 0, 20, 24)));

class BottomSheetExample extends StatelessWidget {
  const BottomSheetExample({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: RemixButton(
        label: 'Share',
        onPressed: () => showRemixBottomSheet<void>(
          context: context,
          barrierLabel: 'Dismiss',
          builder: (context) => RemixBottomSheet(
            title: 'Share this file',
            description: 'People with the link can view it.',
            onClose: () => Navigator.pop(context),
            closeLabel: 'Close',
            style: _sheetStyle,
            child: const Text('Copy the link or send it to your team.'),
          ),
        ),
      ),
    );
  }
}
