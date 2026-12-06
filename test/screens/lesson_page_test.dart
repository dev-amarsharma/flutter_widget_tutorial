import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_tutorial/services/app_config_service.dart';
import 'package:flutter_tutorial/services/performance_service.dart';
import 'package:flutter_tutorial/services/premium_access.dart';
import 'package:flutter_tutorial/services/purchase_service.dart';
import 'package:flutter_tutorial/theme/glow_theme.dart';
import 'package:flutter_tutorial/widget_preview_page.dart';

import '../helpers/font_errors.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    SharedPreferences.setMockInitialValues({
      'read_assets_list': ['dart_variables', 'functions_optional_parameters'],
    });
    await performanceService.init();
    await appConfigService.loadConfig();
    await premiumAccess.init();
  });

  // Each test runs in its own fake-time zone; a lesson load cached by an
  // earlier test would never complete in the next one.
  setUp(() => rootBundle.clear());

  Future<void> pumpLesson(
    WidgetTester tester, {
    required String topicId,
    required String title,
  }) async {
    tester.view.physicalSize = const Size(412 * 3, 915 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    ignoreTestFontOverflows();
    await tester.pumpWidget(
      MaterialApp(
        theme: GlowTheme.build(),
        home: WidgetPreviewPage(
          assetPath: 'assets/$topicId.md',
          quizAssetPath: 'assets/${topicId}_quiz.json',
          topicId: topicId,
          title: title,
          onMarkAsRead: (_, {topicId}) => null,
        ),
      ),
    );
    // Asset loads run outside fake time. Wait until the lesson text and
    // its topic details are in (or give up after a few seconds).
    for (var i = 0; i < 40; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump(const Duration(milliseconds: 300));
      final loading =
          find
              .byType(CircularProgressIndicator, skipOffstage: false)
              .evaluate()
              .isNotEmpty;
      final topicLoaded = find.text('BEFORE THIS').evaluate().isNotEmpty;
      if (!loading && topicLoaded && i >= 3) break;
    }
  }

  // "Remove ads" keeps ads out of the test (no ad SDK here) without
  // unlocking Pro.
  testWidgets(
    'a Pro lesson shows its first section and a Pro card',
    (tester) => ignoringFontErrors(() async {
      await purchaseService.debugSetOwned({'remove_ads'});
      await pumpLesson(tester, topicId: 'streams', title: 'Streams');
      expect(tester.takeException(), isNull);
      expect(find.text('Pro lesson · free preview'), findsOneWidget);
      expect(find.text('Keep reading with Pro'), findsOneWidget);
      expect(find.text('Unlock with Pro'), findsOneWidget);
      expect(
        find.textContaining(
          'Why it matters',
          findRichText: true,
          skipOffstage: false,
        ),
        findsWidgets,
      );
      expect(
        find.textContaining(
          'Common mistakes',
          findRichText: true,
          skipOffstage: false,
        ),
        findsNothing,
      );
      await tester.pumpWidget(const SizedBox());
    }),
  );

  testWidgets(
    'Pro opens the full lesson once earlier lessons are done',
    (tester) => ignoringFontErrors(() async {
      await purchaseService.debugSetOwned({'pro_lifetime', 'remove_ads'});
      performanceService.markAsRead(
        'assets/futures_async_await.md',
        topicId: 'futures_async_await',
      );
      await pumpLesson(tester, topicId: 'streams', title: 'Streams');
      expect(tester.takeException(), isNull);
      expect(find.text('Keep reading with Pro'), findsNothing);
      expect(
        find.textContaining(
          'Common mistakes',
          findRichText: true,
          skipOffstage: false,
        ),
        findsWidgets,
      );
      await tester.pumpWidget(const SizedBox());
    }),
  );

  testWidgets(
    'a lesson waits for its prerequisites, with links to them',
    (tester) => ignoringFontErrors(() async {
      await purchaseService.debugSetOwned({'remove_ads'});
      await pumpLesson(
        tester,
        topicId: 'main_runapp',
        title: 'main() and runApp()',
      );
      expect(tester.takeException(), isNull);
      expect(find.text('Finish the earlier lessons first'), findsOneWidget);
      expect(find.text('Flutter Project Structure'), findsWidgets);
      expect(find.text('Start: Flutter Project Structure'), findsOneWidget);
      // The lesson text itself stays hidden.
      expect(
        find.text('Claim +${PerformanceService.lessonXp} XP'),
        findsNothing,
      );
      await tester.pumpWidget(const SizedBox());
    }),
  );
}
