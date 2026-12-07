import 'package:flutter/foundation.dart';

/// Whether the app runs on the web, where the semantics tree keeps overlay
/// children beside the page's node instead of grafting them after their
/// anchor. Tests set it to cover the web path on the VM; this file is not
/// exported.
bool debugNakedIsWeb = kIsWeb;
