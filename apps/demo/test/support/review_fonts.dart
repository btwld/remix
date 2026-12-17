import 'dart:io';

import 'package:flutter/services.dart';

/// Loads real faces so test renders show legible text instead of Ahem boxes.
///
/// Paths are relative to `apps/demo`, where `flutter test` runs.
Future<void> loadReviewFonts() async {
  // Nested themes and editable controls can request packaged faces directly.
  // Load them alongside the board fonts so hints render as legible text.
  for (final (family, face) in [
    ('FortalReview', 'Geist'),
    ('Roboto', 'Geist'),
    ('packages/remix_ui_fonts/Geist', 'Geist'),
    ('packages/remix_ui_fonts/Inter', 'Inter'),
  ]) {
    final loader = FontLoader(family);
    for (final weight in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
      loader.addFont(
        File(
          '../../packages/remix_ui_fonts/lib/fonts/${face.toLowerCase()}/$face-$weight.ttf',
        ).readAsBytes().then((bytes) => ByteData.sublistView(bytes)),
      );
    }
    await loader.load();
  }
  // Fortal code names the packaged Geist Mono; Menlo is its fallback.
  for (final family in ['Menlo', 'packages/remix_ui_fonts/GeistMono']) {
    final mono = FontLoader(family);
    for (final weight in ['Regular', 'Medium']) {
      mono.addFont(
        File(
          '../../packages/remix_ui_fonts/lib/fonts/geist/GeistMono-$weight.ttf',
        ).readAsBytes().then((bytes) => ByteData.sublistView(bytes)),
      );
    }
    await mono.load();
  }
  await (FontLoader(
    'MaterialIcons',
  )..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
  // Packaged icon fonts register under `packages/<package>/<family>`.
  // Without this, RemixIcons glyphs (for example the picker triggers'
  // calendar icon) paint as missing-glyph boxes in the goldens.
  await (FontLoader('packages/remix_ui_icons/RemixIcons')..addFont(
        File(
          '../../packages/remix_ui_icons/lib/src/generated/fonts/RemixIcons.otf',
        ).readAsBytes().then((bytes) => ByteData.sublistView(bytes)),
      ))
      .load();
}
