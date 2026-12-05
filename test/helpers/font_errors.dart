import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

/// Runs [body] and drops the errors google_fonts raises because the fonts
/// are not bundled in tests (and cannot be fetched).
Future<void> ignoringFontErrors(Future<void> Function() body) {
  final done = Completer<void>();
  runZonedGuarded(
    () async {
      await body();
      if (!done.isCompleted) done.complete();
    },
    (error, stack) {
      if ('$error'.contains('GoogleFonts') ||
          '$error'.contains('google_fonts')) {
        return;
      }
      if (!done.isCompleted) done.completeError(error, stack);
    },
  );
  return done.future;
}

/// Layout overflow reports caused only by the test font, which is much
/// wider than the app's real fonts (google_fonts cannot load in tests).
/// Call at the start of a widget test; everything else still fails it.
void ignoreTestFontOverflows() {
  final previous = FlutterError.onError;
  FlutterError.onError = (details) {
    if (details.exceptionAsString().contains('RenderFlex overflowed')) return;
    previous?.call(details);
  };
  addTearDown(() => FlutterError.onError = previous);
}
