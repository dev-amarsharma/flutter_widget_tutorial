import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_tutorial/main.dart';
import 'package:flutter_tutorial/services/app_config_service.dart';
import 'package:flutter_tutorial/services/performance_service.dart';
import 'package:flutter_tutorial/services/premium_access.dart';
import 'package:flutter_tutorial/services/purchase_service.dart';

import 'helpers/font_errors.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    SharedPreferences.setMockInitialValues({});
    await performanceService.init();
    await appConfigService.loadConfig();
    await premiumAccess.init();
  });

  Future<void> pumpHome(WidgetTester tester) async {
    tester.view.physicalSize = const Size(412 * 3, 915 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    ignoreTestFontOverflows();
    await tester.pumpWidget(const MyApp());
    for (var i = 0; i < 6; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 30)),
      );
      await tester.pump(const Duration(milliseconds: 300));
    }
  }

  // "Remove ads" keeps the ad SDK out of the test without unlocking Pro.
  testWidgets(
    'home invites free users to Go Pro',
    (tester) => ignoringFontErrors(() async {
      await purchaseService.debugSetOwned({'remove_ads'});
      await pumpHome(tester);
      expect(tester.takeException(), isNull);
      expect(find.text('Learn Flutter'), findsOneWidget);
      expect(find.text('Go Pro'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    }),
  );

  testWidgets(
    'home shows the day pass and when it ends',
    (tester) => ignoringFontErrors(() async {
      await purchaseService.debugSetOwned({});
      purchaseService.debugSetPassUntil(
        DateTime.now().add(const Duration(hours: 3)),
      );
      addTearDown(() => purchaseService.debugSetPassUntil(null));
      await pumpHome(tester);
      expect(tester.takeException(), isNull);
      expect(find.text('PRO DAY PASS'), findsOneWidget);
      expect(find.textContaining('Everything unlocked until'), findsOneWidget);
      expect(find.text('Go Pro'), findsNothing);
      // Clear the pass inside the test so its expiry timer is cancelled
      // before flutter_test checks for pending timers.
      purchaseService.debugSetPassUntil(null);
      await tester.pumpWidget(const SizedBox());
    }),
  );

  testWidgets(
    'Pro users see no Pro upsell',
    (tester) => ignoringFontErrors(() async {
      await purchaseService.debugSetOwned({'pro_yearly'});
      await pumpHome(tester);
      expect(tester.takeException(), isNull);
      expect(find.text('Go Pro'), findsNothing);
      expect(find.text('PRO DAY PASS'), findsNothing);
      await tester.pumpWidget(const SizedBox());
    }),
  );
}
