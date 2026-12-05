import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_tutorial/models/app_config.dart';
import 'package:flutter_tutorial/services/app_config_service.dart';
import 'package:flutter_tutorial/services/performance_service.dart';
import 'package:flutter_tutorial/services/premium_access.dart';
import 'package:flutter_tutorial/services/purchase_service.dart';
import 'package:flutter_tutorial/widgets/pro_widgets.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    // The user has finished the very first lesson only.
    SharedPreferences.setMockInitialValues({
      'read_assets_list': ['dart_variables'],
    });
    await performanceService.init();
    await appConfigService.loadConfig();
    await premiumAccess.init();
  });

  setUp(() async {
    await purchaseService.debugSetOwned({});
    purchaseService.debugSetPassUntil(null);
  });

  PurchaseDetails passPurchase(String id, DateTime boughtAt) => PurchaseDetails(
    purchaseID: id,
    productID: 'pro_day_pass',
    verificationData: PurchaseVerificationData(
      localVerificationData: '',
      serverVerificationData: id,
      source: 'google_play',
    ),
    transactionDate: '${boughtAt.millisecondsSinceEpoch}',
    status: PurchaseStatus.purchased,
  );

  group('PremiumConfig', () {
    test('reads the plans from app_config.json', () {
      final c = appConfigService.config.premium;
      expect(c.enabled, isTrue);
      expect(c.proProductIds, {'pro_monthly', 'pro_yearly', 'pro_lifetime'});
      expect(c.dayPassProductId, 'pro_day_pass');
      expect(c.dayPassHours, 24);
      expect(c.freeTrackIds, ['dart_foundations', 'flutter_basics']);
      expect(c.freePreviewLessonsPerTrack, 1);
    });

    test('uses this app\'s package for the Play links', () {
      expect(appConfigService.config.packageName, 'digimonk.flutter.tutorial');
    });

    test('is off when the section is missing', () {
      expect(PremiumConfig.fromJson(const {}).enabled, isFalse);
    });
  });

  group('Pro access', () {
    test('free tracks are never locked', () {
      expect(premiumAccess.isProTrack('dart_foundations'), isFalse);
      expect(premiumAccess.isProTrack('flutter_basics'), isFalse);
      expect(premiumAccess.isTopicLocked(topicId: 'final_vs_const'), isFalse);
      expect(premiumAccess.isTopicLocked(topicId: 'main_runapp'), isFalse);
    });

    test('the first lesson of a Pro track is a free preview', () {
      expect(premiumAccess.isProTrack('app_development'), isTrue);
      expect(
        premiumAccess.isTopicLocked(topicId: 'futures_async_await'),
        isFalse,
      );
      expect(premiumAccess.isTopicLocked(topicId: 'streams'), isTrue);
      expect(
        premiumAccess.isTopicLocked(topicId: 'customscrollview_slivers'),
        isFalse,
      );
    });

    test('lessons are also found by asset path', () {
      expect(
        premiumAccess.isTopicLocked(assetPath: 'assets/streams.md'),
        isTrue,
      );
    });

    test('any Pro plan unlocks everything; Remove ads does not', () async {
      await purchaseService.debugSetOwned({'remove_ads'});
      expect(purchaseService.adsRemoved.value, isTrue);
      expect(purchaseService.isPro.value, isFalse);
      expect(premiumAccess.isTopicLocked(topicId: 'streams'), isTrue);

      for (final id in ['pro_monthly', 'pro_yearly', 'pro_lifetime']) {
        await purchaseService.debugSetOwned({id});
        expect(purchaseService.isPro.value, isTrue, reason: id);
        expect(purchaseService.adsRemoved.value, isTrue, reason: id);
        expect(
          premiumAccess.isTopicLocked(topicId: 'streams'),
          isFalse,
          reason: id,
        );
      }
    });

    test('free users see ads', () {
      expect(purchaseService.isPro.value, isFalse);
      expect(purchaseService.adsRemoved.value, isFalse);
    });

    test('active plan prefers lifetime over subscriptions', () async {
      await purchaseService.debugSetOwned({'pro_monthly', 'pro_lifetime'});
      expect(purchaseService.activePlan, ProPlan.lifetime);
      await purchaseService.debugSetOwned({'pro_yearly', 'pro_monthly'});
      expect(purchaseService.activePlan, ProPlan.yearly);
      await purchaseService.debugSetOwned({});
      expect(purchaseService.activePlan, isNull);
    });

    test('counts Pro content for the paywall copy', () {
      expect(premiumAccess.totalTrackCount, 4);
      expect(premiumAccess.proTrackCount, 2);
      // 14 + 4 published lessons in Pro tracks, minus one preview each.
      expect(premiumAccess.proLessonCount, 16);
    });

    test('reports free previews that need a Pro lesson first', () {
      expect(premiumAccess.previewsBlockedByPro, {
        'customscrollview_slivers': ['layoutbuilder'],
      });
    });
  });

  group('lesson order', () {
    test('a lesson opens only after its prerequisites', () {
      expect(
        premiumAccess.missingPrerequisites(topicId: 'final_vs_const'),
        isEmpty,
      );
      expect(premiumAccess.isOpen(topicId: 'final_vs_const'), isTrue);
      expect(premiumAccess.missingPrerequisites(topicId: 'main_runapp'), [
        'flutter_project_structure',
      ]);
      expect(premiumAccess.isOpen(topicId: 'main_runapp'), isFalse);
    });

    test('also applies when found by asset path', () {
      expect(premiumAccess.isOpen(assetPath: 'assets/main_runapp.md'), isFalse);
    });

    test('Pro does not skip the order', () async {
      await purchaseService.debugSetOwned({'pro_lifetime'});
      expect(premiumAccess.isTopicLocked(topicId: 'streams'), isFalse);
      expect(premiumAccess.isOpen(topicId: 'streams'), isFalse);
      expect(premiumAccess.missingPrerequisites(topicId: 'streams'), [
        'futures_async_await',
      ]);
    });

    test('a Pro lesson is closed for free users even when in order', () {
      expect(premiumAccess.isOpen(topicId: 'streams'), isFalse);
    });

    test('finished lessons are always open in order', () {
      expect(
        premiumAccess.missingPrerequisites(topicId: 'dart_variables'),
        isEmpty,
      );
    });

    test('unpublished prerequisites do not block a lesson', () {
      expect(
        premiumAccess.missingPrerequisites(topicId: 'repaintboundary'),
        isNot(contains('performance_optimization_basics')),
      );
    });
  });

  group('closing the Play sheet', () {
    PurchaseDetails emptyUpdate(PurchaseStatus status) => PurchaseDetails(
      purchaseID: '',
      productID: '',
      verificationData: PurchaseVerificationData(
        localVerificationData: '',
        serverVerificationData: '',
        source: 'google_play',
      ),
      transactionDate: null,
      status: status,
    );

    test(
      'a cancel without a product ID is reported for the product bought',
      () async {
        purchaseService.lastEvent.value = const PurchaseEvent(
          PurchaseOutcome.purchasing,
        );
        await purchaseService.debugHandleUpdates([
          emptyUpdate(PurchaseStatus.canceled),
        ], buying: 'pro_yearly');
        final event = purchaseService.lastEvent.value!;
        expect(event.outcome, PurchaseOutcome.canceled);
        expect(event.productId, 'pro_yearly');
        expect(purchaseService.isPro.value, isFalse);
      },
    );

    test('a failure without a product ID is reported as an error', () async {
      final failed = emptyUpdate(PurchaseStatus.error)
        ..error = IAPError(
          source: 'google_play',
          code: 'purchase_error',
          message: 'BillingResponse.error',
        );
      await purchaseService.debugHandleUpdates([
        failed,
      ], buying: 'pro_day_pass');
      final event = purchaseService.lastEvent.value!;
      expect(event.outcome, PurchaseOutcome.error);
      expect(event.productId, 'pro_day_pass');
      expect(event.message, isNotEmpty);
    });
  });

  group('day pass', () {
    test('unlocks Pro for 24 hours from the purchase', () async {
      final bought = DateTime.now().subtract(const Duration(hours: 1));
      await purchaseService.debugGrantPass(passPurchase('pass-a', bought));
      expect(purchaseService.isPro.value, isTrue);
      expect(purchaseService.adsRemoved.value, isTrue);
      expect(purchaseService.hasLastingPro, isFalse);
      expect(purchaseService.activePlan, ProPlan.dayPass);
      expect(
        purchaseService.passUntil,
        DateTime.fromMillisecondsSinceEpoch(
          bought.millisecondsSinceEpoch,
        ).add(const Duration(hours: 24)),
      );
      expect(premiumAccess.isTopicLocked(topicId: 'streams'), isFalse);
    });

    test('is saved on the device', () async {
      final bought = DateTime.now();
      await purchaseService.debugGrantPass(passPurchase('pass-saved', bought));
      final prefs = await SharedPreferences.getInstance();
      expect(
        prefs.getInt('pro_pass_until_ms'),
        purchaseService.passUntil!.millisecondsSinceEpoch,
      );
      expect(
        prefs.getStringList('pro_pass_purchase_ids'),
        contains('pass-saved'),
      );
    });

    test('the same purchase delivered twice counts once', () async {
      final bought = DateTime.now();
      await purchaseService.debugGrantPass(passPurchase('pass-b', bought));
      final first = purchaseService.passUntil;
      await purchaseService.debugGrantPass(passPurchase('pass-b', bought));
      expect(purchaseService.passUntil, first);
    });

    test('buying again while active adds another 24 hours', () async {
      final bought = DateTime.now();
      await purchaseService.debugGrantPass(passPurchase('pass-c', bought));
      final first = purchaseService.passUntil!;
      await purchaseService.debugGrantPass(passPurchase('pass-d', bought));
      expect(purchaseService.passUntil, first.add(const Duration(hours: 24)));
    });

    test('an expired pass grants nothing', () async {
      final bought = DateTime.now().subtract(const Duration(hours: 25));
      await purchaseService.debugGrantPass(passPurchase('pass-e', bought));
      expect(purchaseService.passUntil, isNull);
      expect(purchaseService.isPro.value, isFalse);
      expect(purchaseService.adsRemoved.value, isFalse);
      expect(premiumAccess.isTopicLocked(topicId: 'streams'), isTrue);
    });

    test('Pro ends by itself when the pass runs out', () async {
      purchaseService.debugSetPassUntil(
        DateTime.now().add(const Duration(milliseconds: 200)),
      );
      expect(purchaseService.isPro.value, isTrue);
      await Future<void>.delayed(const Duration(milliseconds: 1400));
      expect(purchaseService.isPro.value, isFalse);
      expect(purchaseService.adsRemoved.value, isFalse);
    });

    test('formats the end time', () {
      final now = DateTime(2026, 3, 10, 9);
      expect(
        formatPassEnd(DateTime(2026, 3, 10, 17, 5), now: now),
        'today, 5:05 PM',
      );
      expect(
        formatPassEnd(DateTime(2026, 3, 11, 0, 30), now: now),
        'tomorrow, 12:30 AM',
      );
      expect(
        formatPassEnd(DateTime(2026, 3, 14, 8), now: now),
        '14 Mar, 8:00 AM',
      );
    });
  });

  group('pricing helpers', () {
    test('trial labels', () {
      expect(trialLabelFromPeriod('P7D'), '7-day free trial');
      expect(trialLabelFromPeriod('P1W'), '1-week free trial');
      expect(trialLabelFromPeriod('bogus'), isNull);
    });

    test('yearly savings', () {
      expect(yearlySavingsPercent(monthly: 199, yearly: 1499), 37);
      expect(yearlySavingsPercent(monthly: 2.99, yearly: 19.99), 44);
      expect(yearlySavingsPercent(monthly: 100, yearly: 1200), isNull);
    });

    test('offerFromProducts uses the store price for one-time products', () {
      final offer = offerFromProducts(ProPlan.lifetime, [
        ProductDetails(
          id: 'pro_lifetime',
          title: 'Lifetime',
          description: '',
          price: '₹2,999',
          rawPrice: 2999,
          currencyCode: 'INR',
          currencySymbol: '₹',
        ),
      ]);
      expect(offer!.price, '₹2,999');
      expect(offer.isSubscription, isFalse);
      expect(offerFromProducts(ProPlan.monthly, const []), isNull);
    });
  });

  group('lessonPreview', () {
    test('keeps the title, tagline and first section only', () {
      const lesson =
          '# Streams\n\nA tagline.\n\n---\n\n## Description\n'
          'Intro text.\n\n## Example\n```dart\nsecret();\n```\n\n'
          '## Key Points\nAlso secret.';
      final preview = lessonPreview(lesson);
      expect(preview, contains('A tagline.'));
      expect(preview, contains('Intro text.'));
      expect(preview, isNot(contains('secret')));
    });

    test('ignores headings inside code blocks', () {
      const lesson =
          '# T\n\n## Description\n```yaml\n# comment\n```\n'
          'More.\n\n## Example\nHidden.';
      final preview = lessonPreview(lesson);
      expect(preview, contains('More.'));
      expect(preview, isNot(contains('Hidden.')));
    });

    test('never stops inside a code block when there are no sections', () {
      final lesson =
          '${'word ' * 130}\n\n```dart\nvar a = 1;\n\nvar b = 2;\n```'
          '\n\nafter\n\n${'tail ' * 200}';
      final preview = lessonPreview(lesson);
      expect('```'.allMatches(preview).length.isEven, isTrue);
    });
  });
}
