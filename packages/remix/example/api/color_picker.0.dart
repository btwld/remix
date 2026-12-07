import 'package:flutter/widgets.dart';
import 'package:remix/remix.dart';

void main() {
  runApp(
    WidgetsApp(
      color: const Color(0xFFFFFFFF),
      pageRouteBuilder: <T>(settings, builder) =>
          PageRouteBuilder<T>(pageBuilder: (context, _, _) => builder(context)),
      home: const Center(
        child: SizedBox(width: 280, child: ColorPickerExample()),
      ),
    ),
  );
}

class ColorPickerExample extends StatefulWidget {
  const ColorPickerExample({super.key});

  @override
  State<ColorPickerExample> createState() => _ColorPickerExampleState();
}

class _ColorPickerExampleState extends State<ColorPickerExample> {
  HSVColor _color = const HSVColor.fromAHSV(1, 223, 0.82, 1);

  static const _white = Color(0xFFFFFFFF);
  static const _ink = Color(0xFF1F1F1F);

  @override
  Widget build(BuildContext context) {
    return RemixColorPicker(
      value: _color,
      onChanged: (next) => setState(() => _color = next),
      semanticLabel: 'Accent color',
      swatches: const [
        Color(0xFF2F6BFF),
        Color(0xFF16A34A),
        Color(0xFFF59E0B),
        Color(0xFF1F1F1F),
      ],
      style: RemixColorPicker.styleFrom()
          .spacing(12)
          .area(BoxStyler().height(160).borderRadius(.circular(12)))
          .track(BoxStyler().height(12).borderRadius(.circular(6)))
          .thumb(
            BoxStyler()
                .size(22, 22)
                .borderRadius(.circular(11))
                .border(.all(.color(_white).width(3)))
                .shadow(.color(const Color(0x4D000000)).blurRadius(6)),
          )
          .input(
            BoxStyler()
                .height(36)
                .padding(.symmetric(horizontal: 10))
                .alignment(.centerLeft)
                .borderRadius(.circular(8))
                .border(.all(.color(const Color(0xFFD4D4D4)))),
          )
          .inputText(TextStyler().fontSize(13).color(_ink))
          .swatches(FlexBoxStyler().spacing(6))
          .swatch(BoxStyler().size(28, 28).borderRadius(.circular(14)))
          .swatchChip(BoxStyler().size(24, 24).borderRadius(.circular(12)))
          .onFocused(
            ColorPickerStyler()
                .thumb(BoxStyler().border(.all(.color(_ink).width(3))))
                .input(BoxStyler().border(.all(.color(_ink))))
                .swatch(BoxStyler().border(.all(.color(_ink).width(2)))),
          ),
    );
  }
}
