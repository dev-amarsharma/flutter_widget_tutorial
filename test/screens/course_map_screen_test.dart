import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_tutorial/screens/course_map_screen.dart';
import 'package:flutter_tutorial/services/app_config_service.dart';
import 'package:flutter_tutorial/services/catalog_service.dart';
import 'package:flutter_tutorial/theme/glow_theme.dart';

/// Runs [body] while dropping the errors google_fonts raises because the
/// fonts are not bundled for tests (the app fetches them at runtime).
Future<void> ignoringFontErrors(Future<void> Function() body) {
  final done = Completer<void>();
  runZonedGuarded(() async {
    await body();
    if (!done.isCompleted) done.complete();
  }, (error, stack) {
    if ('$error'.contains('GoogleFonts')) return;
    if (!done.isCompleted) done.completeError(error, stack);
  });
  return done.future;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
    SharedPreferences.setMockInitialValues({});
  });

  Future<void> pumpMap(WidgetTester tester) async {
    tester.view.physicalSize = const Size(412 * 3, 915 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final sections = await tester.runAsync(() async {
      await appConfigService.loadConfig();
      return catalogService.loadCatalogSections();
    });
    await tester.pumpWidget(
      MaterialApp(
        theme: GlowTheme.build(),
        home: CourseMapScreen(
          sections: sections!,
          onOpenLesson: (item, color) async {},
        ),
      ),
    );
    // Let the curriculum map asset load, then settle entrance animations.
    await tester.runAsync(() => Future<void>.delayed(
          const Duration(milliseconds: 300),
        ));
    await tester.pump(const Duration(seconds: 2));
  }

  testWidgets('Route tab lays out and paints without errors', (tester) =>
      ignoringFontErrors(() async {
    await pumpMap(tester);
    await tester.tap(find.text('Route'));
    await tester.pump(const Duration(seconds: 2));

    expect(tester.takeException(), isNull);
    expect(find.text('STAGE 1'), findsOneWidget);

    await tester.drag(find.byType(ListView).first, const Offset(0, -3000));
    await tester.pump(const Duration(seconds: 2));
    expect(tester.takeException(), isNull);
  }));

  testWidgets('Bridges tab and a track page render without errors',
      (tester) => ignoringFontErrors(() async {
    await pumpMap(tester);
    await tester.tap(find.text('Bridges'));
    await tester.pump(const Duration(seconds: 2));
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Route'));
    await tester.pump(const Duration(seconds: 2));
    await tester.tap(find.text('Algorithm Analysis').hitTestable().first);
    // The pushed page is offstage for its first frame, so pump a few.
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 500));
    }
    expect(tester.takeException(), isNull);
    expect(find.text('MEMORY HOOK'), findsOneWidget);
    expect(find.text('What is DSA'), findsOneWidget);

    await tester.drag(find.byType(Scrollable).hitTestable().last, const Offset(0, -4000));
    await tester.pump(const Duration(seconds: 1));
    expect(tester.takeException(), isNull);
  }));
}
