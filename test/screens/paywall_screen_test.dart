import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_tutorial/screens/paywall_screen.dart';
import 'package:flutter_tutorial/services/app_config_service.dart';
import 'package:flutter_tutorial/services/premium_access.dart';
import 'package:flutter_tutorial/services/purchase_service.dart';
import 'package:flutter_tutorial/theme/glow_theme.dart';

import '../helpers/font_errors.dart';

PlanOffer _offer(ProPlan plan, String price, double raw, {String? trial}) =>
    PlanOffer(
      plan: plan,
      product: ProductDetails(
        id: plan.name,
        title: plan.name,
        description: '',
        price: price,
        rawPrice: raw,
        currencyCode: 'INR',
        currencySymbol: '₹',
      ),
      price: price,
      rawPrice: raw,
      currencySymbol: '₹',
      trialLabel: trial,
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    SharedPreferences.setMockInitialValues({});
    await appConfigService.loadConfig();
    await premiumAccess.init();
  });

  Future<void> pumpPaywall(WidgetTester tester, OffersLoader loader) async {
    tester.view.physicalSize = const Size(412 * 3, 915 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: GlowTheme.build(),
        home: PaywallScreen(offersLoader: loader),
      ),
    );
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 300));
    }
  }

  testWidgets(
    'shows plans, savings and a trial call to action',
    (tester) => ignoringFontErrors(() async {
      await purchaseService.debugSetOwned({});
      await pumpPaywall(
        tester,
        () async => OffersResult({
          ProPlan.monthly: _offer(ProPlan.monthly, '₹199', 199),
          ProPlan.yearly: _offer(
            ProPlan.yearly,
            '₹1,499',
            1499,
            trial: '7-day free trial',
          ),
          ProPlan.lifetime: _offer(ProPlan.lifetime, '₹2,999', 2999),
          ProPlan.dayPass: _offer(ProPlan.dayPass, '₹29', 29),
        }),
      );
      expect(tester.takeException(), isNull);
      // The CTA sits in a fixed bar, the plans in the scrolling list.
      expect(find.text('Start 7-day free trial'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Lifetime'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Yearly'), findsOneWidget);
      expect(find.text('Monthly'), findsOneWidget);
      expect(find.text('Lifetime'), findsOneWidget);
      expect(find.text('SAVE 37%'), findsOneWidget);

      await tester.tap(find.text('Lifetime'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Unlock forever · ₹2,999'), findsOneWidget);
      expect(find.textContaining('No subscription'), findsOneWidget);

      await tester.tap(find.text('Day pass'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Try Pro for 24 hours · ₹29'), findsOneWidget);
      expect(find.textContaining('ends by itself'), findsOneWidget);
    }),
  );

  testWidgets(
    'explains when the store has no plans',
    (tester) => ignoringFontErrors(() async {
      await purchaseService.debugSetOwned({});
      await pumpPaywall(
        tester,
        () async => const OffersResult({}, problem: 'Store offline.'),
      );
      expect(tester.takeException(), isNull);
      expect(find.text('Store offline.'), findsOneWidget);
      expect(find.text('Try again'), findsOneWidget);
    }),
  );

  testWidgets(
    'a day pass holder still sees the plans',
    (tester) => ignoringFontErrors(() async {
      await purchaseService.debugSetOwned({});
      purchaseService.debugSetPassUntil(
        DateTime.now().add(const Duration(hours: 5)),
      );
      addTearDown(() => purchaseService.debugSetPassUntil(null));
      await pumpPaywall(
        tester,
        () async => OffersResult({
          ProPlan.monthly: _offer(ProPlan.monthly, '₹199', 199),
          ProPlan.dayPass: _offer(ProPlan.dayPass, '₹29', 29),
        }),
      );
      expect(tester.takeException(), isNull);
      expect(find.textContaining('day pass is active until'), findsOneWidget);
      expect(find.text("You're Pro"), findsNothing);
      // Clear the pass inside the test so its expiry timer is cancelled
      // before flutter_test checks for pending timers.
      purchaseService.debugSetPassUntil(null);
    }),
  );

  testWidgets(
    'shows the active plan to Pro users',
    (tester) => ignoringFontErrors(() async {
      await purchaseService.debugSetOwned({'pro_yearly'});
      await pumpPaywall(tester, () async => const OffersResult({}));
      expect(tester.takeException(), isNull);
      expect(find.text("You're Pro"), findsOneWidget);
      expect(find.text('Manage subscription'), findsOneWidget);
    }),
  );

  testWidgets(
    're-enables the button when the Play sheet is cancelled',
    (tester) => ignoringFontErrors(() async {
      await purchaseService.debugSetOwned({});
      await pumpPaywall(
        tester,
        () async => OffersResult({
          ProPlan.monthly: _offer(ProPlan.monthly, '₹199', 199),
        }),
      );
      purchaseService.lastEvent.value = const PurchaseEvent(
        PurchaseOutcome.purchasing,
        productId: 'pro_monthly',
      );
      await tester.pump();
      expect(find.text('Opening Google Play…'), findsOneWidget);

      await purchaseService.debugHandleUpdates([
        PurchaseDetails(
          purchaseID: '',
          productID: '',
          verificationData: PurchaseVerificationData(
            localVerificationData: '',
            serverVerificationData: '',
            source: 'google_play',
          ),
          transactionDate: null,
          status: PurchaseStatus.canceled,
        ),
      ], buying: 'pro_monthly');
      await tester.pump();
      expect(find.text('Opening Google Play…'), findsNothing);
      expect(find.text('Get Pro · ₹199/month'), findsOneWidget);
    }),
  );

  testWidgets(
    're-enables the button 3 s after returning without a result',
    (tester) => ignoringFontErrors(() async {
      await purchaseService.debugSetOwned({});
      await pumpPaywall(
        tester,
        () async => OffersResult({
          ProPlan.monthly: _offer(ProPlan.monthly, '₹199', 199),
        }),
      );
      purchaseService.lastEvent.value = const PurchaseEvent(
        PurchaseOutcome.purchasing,
        productId: 'pro_monthly',
      );
      await tester.pump();
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('Opening Google Play…'), findsOneWidget);
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('Opening Google Play…'), findsNothing);
    }),
  );
}
