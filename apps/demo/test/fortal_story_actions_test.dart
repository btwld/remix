import 'dart:ui' show PointerDeviceKind;

import 'package:demo/main.dart';
import 'package:demo/main.directories.g.dart';
import 'package:demo/ui/ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:widgetbook/widgetbook.dart';

Future<void> _openStory(
  WidgetTester tester,
  String route, {
  Size size = const Size(1000, 720),
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    Widgetbook(
      initialRoute: Uri(
        path: '/',
        queryParameters: {'path': 'components/$route', 'preview': ''},
      ).toString(),
      addons: [FortalThemeAddon()],
      appBuilder: storyHost,
      directories: directories,
      home: const SizedBox.shrink(),
    ),
  );
  await tester.pumpAndSettle();
}

Finder _iconButton(String label) => find.byWidgetPredicate(
  (widget) => widget is FortalIconButton && widget.semanticLabel == label,
);

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('app bar goes back, filters orders, and creates an order', (
    tester,
  ) async {
    await _openStory(
      tester,
      'remixappbar/page-header',
      size: const Size(390, 720),
    );
    await _tap(tester, _iconButton('Back'));
    expect(find.text('Workspace'), findsOneWidget);
    await _tap(tester, find.text('View orders'));

    await _tap(tester, _iconButton('Search orders'));
    await tester.enterText(find.byType(EditableText), 'ORLA');
    await tester.pump();
    expect(find.text('Orla notebook'), findsOneWidget);
    expect(find.text('Mar Aberto print'), findsNothing);
    await _tap(tester, _iconButton('Back'));
    expect(find.text('Mar Aberto print'), findsOneWidget);

    await _tap(tester, find.text('New order'));
    await tester.enterText(find.byType(EditableText), 'Studio poster');
    await tester.pump();
    await _tap(tester, find.text('Create order'));
    expect(find.text('Orders'), findsOneWidget);
    expect(find.text('Studio poster'), findsOneWidget);
  });

  testWidgets('breadcrumb links navigate to their parent pages', (
    tester,
  ) async {
    await _openStory(tester, 'fortalbreadcrumbs/breadcrumbs-component');

    await _tap(tester, find.text('Collection'));
    expect(find.text('Prints from the coastal series'), findsOneWidget);
    expect(find.text('Mar Aberto, a print in four colors'), findsNothing);
    await _tap(tester, find.text('Studio'));
    expect(find.text('Independent print studio'), findsOneWidget);
    expect(find.text('Collection'), findsNothing);
    await _tap(tester, find.text('Browse collection'));
    await _tap(tester, find.text('View print'));
    expect(find.text('Screen print on cotton paper'), findsOneWidget);
  });

  testWidgets('dialog revokes access only on confirmation', (tester) async {
    await _openStory(tester, 'remixdialog/dialog-component');

    await _tap(tester, find.text('Open Dialog'));
    await _tap(tester, find.text('Cancel'));
    expect(find.text('Application access is active'), findsOneWidget);
    expect(find.byType(FortalDialog), findsNothing);

    await _tap(tester, find.text('Open Dialog'));
    await tester.tapAt(const Offset(20, 20));
    await tester.pumpAndSettle();
    expect(find.byType(FortalDialog), findsNothing);
    expect(find.text('Application access is active'), findsOneWidget);

    await _tap(tester, find.text('Open Dialog'));
    await _tap(tester, find.widgetWithText(FortalButton, 'Revoke access'));
    expect(find.byType(FortalDialog), findsNothing);
    expect(find.text('Application access revoked'), findsOneWidget);
  });

  testWidgets('alert dialog distinguishes cancellation from deletion', (
    tester,
  ) async {
    await _openStory(tester, 'remixdialog/alert-dialog');

    final trigger = find.text('Delete project');
    await _tap(tester, trigger);
    await _tap(tester, find.text('Cancel'));
    expect(find.text('Demo project is active'), findsOneWidget);

    await _tap(tester, trigger);
    await _tap(
      tester,
      find.descendant(of: find.byType(FortalDialog), matching: trigger),
    );
    expect(find.byType(FortalDialog), findsNothing);
    expect(find.text('Demo project deleted'), findsOneWidget);
  });

  testWidgets('menu reports the selected item', (tester) async {
    await _openStory(tester, 'remixmenu/menu-component');

    expect(find.text('Sorted by: Newest first'), findsOneWidget);
    await _tap(tester, find.text('Sort by'));
    await _tap(tester, find.text('Oldest first'));
    expect(find.text('Sorted by: Oldest first'), findsOneWidget);
    expect(find.text('Sorted by: Newest first'), findsNothing);
  });

  testWidgets('popover copies the sample invitation', (tester) async {
    MethodCall? clipboardWrite;
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') clipboardWrite = call;
      return null;
    });
    addTearDown(
      () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
    );

    await _openStory(tester, 'remixpopover/popover-component');
    await _tap(tester, find.text('Invite'));
    await _tap(tester, find.byType(FortalCopyButton));
    expect(clipboardWrite?.arguments, {
      'text': 'https://example.com/invite/demo-project',
    });
    expect(
      find.byWidgetPredicate((w) => w is FortalButton && w.label == 'Copied'),
      findsOneWidget,
    );
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('rating story starts from four stars every time it opens', (
    tester,
  ) async {
    FortalRating rating() => tester.widget(find.byType(FortalRating));

    await _openStory(tester, 'remixrating/rating-component');
    expect(rating().value, 4);
    rating().onChanged!(1);
    await tester.pump();
    expect(rating().value, 1);

    await tester.pumpWidget(const SizedBox.shrink());
    await _openStory(tester, 'remixrating/rating-component');
    expect(rating().value, 4);
  });

  testWidgets('popover reopens when Invite is clicked while it is closing', (
    tester,
  ) async {
    await _openStory(tester, 'remixpopover/popover-component');
    await _tap(tester, find.text('Invite'));
    expect(find.text('Invite teammates'), findsOneWidget);

    await tester.tap(find.text('Invite'));
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text('Invite teammates'), findsOneWidget);
    await _tap(tester, find.text('Invite'));
    expect(find.text('Invite teammates'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('text field clears edits and disposes its controller', (
    tester,
  ) async {
    await _openStory(tester, 'remixtextfield/textfield-component');
    final input = find.byType(EditableText);
    final controller = tester.widget<EditableText>(input).controller;

    expect(_iconButton('Clear'), findsNothing);
    await tester.enterText(input, 'ORD-1042');
    await tester.pump();
    expect(controller.text, 'ORD-1042');
    expect(tester.widget<EditableText>(input).focusNode.hasFocus, isTrue);
    await _tap(tester, _iconButton('Clear'));
    expect(controller.text, isEmpty);
    expect(_iconButton('Clear'), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    expect(() => controller.addListener(() {}), throwsFlutterError);
  });

  testWidgets('pressing the revenue surface opens and closes its breakdown', (
    tester,
  ) async {
    await _openStory(tester, 'fortalsurface/surface-component');

    final surface = find.byType(FortalSurface);
    final online = find.text(r'Online sales · R$ 9.300');
    expect(online, findsNothing);
    await _tap(tester, surface);
    expect(online, findsOneWidget);
    await _tap(tester, surface);
    expect(online, findsNothing);
  });

  testWidgets('the shipping link opens a local destination and can return', (
    tester,
  ) async {
    await _openStory(tester, 'fortallink/shipping-policy');

    await _tap(tester, find.text('Read the shipping policy'));
    expect(find.text('Orders ship within two business days.'), findsOneWidget);
    await _tap(tester, find.text('Back'));
    expect(find.text('Read the shipping policy'), findsOneWidget);
    expect(find.text('Orders ship within two business days.'), findsNothing);
  });

  testWidgets('tooltip explains the order total and its button reveals it', (
    tester,
  ) async {
    await _openStory(tester, 'remixtooltip/tooltip-component');

    final trigger = find.text('Show order total');
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: tester.getCenter(trigger));
    addTearDown(mouse.removePointer);
    await mouse.moveTo(tester.getCenter(trigger));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
    expect(find.text('Total includes shipping and tax'), findsOneWidget);

    await _tap(tester, trigger);
    expect(find.text(r'Order total: $42.00'), findsOneWidget);
    await _tap(tester, find.text('Hide order total'));
    expect(find.text(r'Order total: $42.00'), findsNothing);
  });

  testWidgets(
    'dropzone retries a transient failure and rejects oversized files',
    (tester) async {
      final semantics = tester.ensureSemantics();
      try {
        await _openStory(tester, 'fortalfiledropzone/file-dropzone-component');
        expect(find.textContaining('Simulated uploads'), findsOneWidget);

        final add = find.text('Add sample file');
        for (var i = 0; i < 3; i++) {
          await tester.tap(add);
          await tester.pump();
        }
        await tester.pump(const Duration(seconds: 3));
        await tester.pumpAndSettle();

        FortalFileDropzone zone() =>
            tester.widget(find.byType(FortalFileDropzone));
        FortalDropzoneFile file(String name) =>
            zone().files.singleWhere((file) => file.name == name);
        const valid = 'site-photo.jpg';
        const oversized = 'contract-scan.tiff';
        expect(file(valid).status, FortalDropzoneFileStatus.failed);
        expect(file(oversized).status, FortalDropzoneFileStatus.failed);
        expect(file(oversized).progress, 0);
        expect(find.text('Over the 10 MB limit.'), findsOneWidget);
        expect(find.bySemanticsLabel('Retry $oversized'), findsNothing);

        zone().onRetry!(file(oversized));
        await tester.tap(find.bySemanticsLabel('Retry $valid'));
        await tester.pump();
        expect(file(valid).status, FortalDropzoneFileStatus.uploading);
        expect(file(oversized).status, FortalDropzoneFileStatus.failed);

        await tester.pump(const Duration(seconds: 3));
        await tester.pumpAndSettle();
        expect(file(valid).status, FortalDropzoneFileStatus.uploaded);
        expect(file(oversized).status, FortalDropzoneFileStatus.failed);
      } finally {
        semantics.dispose();
      }
    },
  );

  testWidgets('desktop sidebar stays inline after selecting a destination', (
    tester,
  ) async {
    await _openStory(tester, 'fortalsidebarlayout/responsive-workspace');

    expect(_iconButton('Open navigation'), findsNothing);
    await _tap(tester, find.text('Settings'));
    expect(find.text('Shipping notifications are on'), findsOneWidget);
    expect(find.text('Overview'), findsOneWidget);
  });

  testWidgets(
    'compact sidebar dismisses and selects from the navigation sheet',
    (tester) async {
      await _openStory(
        tester,
        'fortalsidebarlayout/responsive-workspace',
        size: const Size(390, 720),
      );

      final open = _iconButton('Open navigation');
      expect(find.text('Settings'), findsNothing);
      await _tap(tester, open);
      expect(find.text('Settings'), findsOneWidget);
      await tester.tapAt(const Offset(380, 300));
      await tester.pumpAndSettle();
      expect(find.text('Settings'), findsNothing);
      expect(find.text('Three orders to ship'), findsOneWidget);

      await _tap(tester, open);
      await _tap(tester, find.text('Settings'));
      expect(find.text('Shipping notifications are on'), findsOneWidget);
      expect(find.text('Overview'), findsNothing);
      expect(open, findsOneWidget);
    },
  );

  testWidgets('text area saves multiline notes explicitly', (tester) async {
    await _openStory(tester, 'fortaltextarea/delivery-notes');

    const notes = 'Use the side door.\nLeave the parcel at reception.';
    await tester.enterText(find.byType(EditableText), notes);
    await tester.pump();
    expect(find.text('No notes saved'), findsOneWidget);
    await _tap(tester, find.text('Save notes'));
    expect(find.text('Saved: $notes'), findsOneWidget);
  });
}
