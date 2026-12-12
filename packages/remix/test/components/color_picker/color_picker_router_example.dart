import 'package:flutter/widgets.dart';
import 'package:remix/remix.dart';

void main() {
  runApp(
    WidgetsApp.router(
      color: const Color(0xFFFFFFFF),
      routerDelegate: _PickerRouter(),
    ),
  );
}

/// A custom router can build its page directly, without a Navigator.
class _PickerRouter extends RouterDelegate<Object> with ChangeNotifier {
  @override
  Widget build(BuildContext context) => Overlay.wrap(
    child: const Center(child: SizedBox(width: 280, child: RemixColorPicker())),
  );

  @override
  Future<bool> popRoute() async => false;

  @override
  Future<void> setNewRoutePath(Object configuration) async {}
}
