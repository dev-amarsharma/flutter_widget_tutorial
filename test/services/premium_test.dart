import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_tutorial/models/app_config.dart';
import 'package:flutter_tutorial/models/catalog_section.dart';
import 'package:flutter_tutorial/services/app_config_service.dart';
import 'package:flutter_tutorial/services/daily_challenge_service.dart';
import 'package:flutter_tutorial/services/lesson_of_day_service.dart';
import 'package:flutter_tutorial/services/performance_service.dart';
import 'package:flutter_tutorial/services/premium_access.dart';
import 'package:flutter_tutorial/services/purchase_service.dart';
import 'package:flutter_tutorial/widgets/pro_widgets.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    // The user has finished the first lesson only.
    SharedPreferences.setMockInitialValues({
      'read_assets_list': ['kotlin_variables'],
    });
    await performanceService.init();
    await appConfigService.loadConfig();
    await premiumAccess.init();
  });

  setUp(() async {
    await purchaseService.debugSetOwned({});
    purchaseService.debugSetPassUntil(null);
  });

  PurchaseDetails passPurchase(String id, DateTime boughtAt) =>
      PurchaseDetails(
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
      expect(c.freeTrackIds, contains('kotlin_foundations'));
    });

    test('is off when the section is missing', () {
      expect(PremiumConfig.fromJson(const {}).enabled, isFalse);
    });
  });

  group('PremiumAccess', () {
    test('free tracks are never locked', () {
      expect(premiumAccess.isProTrack('kotlin_foundations'), isFalse);
      expect(premiumAccess.isTopicLocked(topicId: 'kotlin_variables'), isFalse);
      expect(premiumAccess.isTopicLocked(topicId: 'suspend_functions'), isFalse);
    });

    test('first lesson of a Pro track is a free preview', () {
      expect(premiumAccess.isProTrack('data_and_network'), isTrue);
      expect(premiumAccess.isTopicLocked(topicId: 'coroutines_basics'), isFalse);
      expect(premiumAccess.isTopicLocked(topicId: 'dispatcher_context'), isTrue);
    });

    test('lessons can be found by asset path', () {
      expect(
        premiumAccess.isTopicLocked(assetPath: 'assets/clean_architecture.md'),
        isTrue,
      );
    });

    test('any Pro plan unlocks everything; Remove ads does not', () async {
      await purchaseService.debugSetOwned({'remove_ads'});
      expect(purchaseService.adsRemoved.value, isTrue);
      expect(premiumAccess.isTopicLocked(topicId: 'dispatcher_context'), isTrue);
      expect(premiumAccess.isPlaygroundLocked, isTrue);

      for (final id in ['pro_monthly', 'pro_yearly', 'pro_lifetime']) {
        await purchaseService.debugSetOwned({id});
        expect(purchaseService.isPro.value, isTrue, reason: id);
        expect(purchaseService.adsRemoved.value, isTrue, reason: id);
        expect(
          premiumAccess.isTopicLocked(topicId: 'dispatcher_context'),
          isFalse,
          reason: id,
        );
        expect(premiumAccess.isPlaygroundLocked, isFalse, reason: id);
      }
    });

    test('active plan prefers lifetime over subscriptions', () async {
      await purchaseService.debugSetOwned({'pro_monthly', 'pro_lifetime'});
      expect(purchaseService.activePlan, ProPlan.lifetime);
      await purchaseService.debugSetOwned({'pro_monthly'});
      expect(purchaseService.activePlan, ProPlan.monthly);
    });

    test('counts Pro content for the paywall copy', () {
      expect(premiumAccess.proTrackCount, 6);
      expect(premiumAccess.totalTrackCount, 10);
      // 69 lessons in Pro tracks minus one free preview per track.
      expect(premiumAccess.proLessonCount, 63);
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

    test('a cancel without a product ID is reported as cancelled', () async {
      purchaseService.lastEvent.value =
          const PurchaseEvent(PurchaseOutcome.purchasing);
      await purchaseService.debugHandleUpdates(
        [emptyUpdate(PurchaseStatus.canceled)],
        buying: 'pro_yearly',
      );
      final event = purchaseService.lastEvent.value!;
      expect(event.outcome, PurchaseOutcome.canceled);
      expect(event.productId, 'pro_yearly');
    });

    test('a failure without a product ID is reported as an error', () async {
      final failed = emptyUpdate(PurchaseStatus.error)
        ..error = IAPError(
          source: 'google_play',
          code: 'purchase_error',
          message: 'BillingResponse.error',
        );
      await purchaseService.debugHandleUpdates(
        [failed],
        buying: 'pro_day_pass',
      );
      expect(purchaseService.lastEvent.value!.outcome, PurchaseOutcome.error);
    });
  });

  group('day pass', () {
    test('unlocks Pro for 24 hours from the purchase', () async {
      final bought = DateTime.now().subtract(const Duration(hours: 1));
      await purchaseService.debugGrantPass(passPurchase('pass-a', bought));
      expect(purchaseService.isPro.value, isTrue);
      expect(purchaseService.hasLastingPro, isFalse);
      expect(purchaseService.activePlan, ProPlan.dayPass);
      expect(
        purchaseService.passUntil,
        bought.add(const Duration(hours: 24)).copyWith(microsecond: 0),
      );
      expect(premiumAccess.isTopicLocked(topicId: 'dispatcher_context'),
          isFalse);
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
      expect(
        purchaseService.passUntil,
        first.add(const Duration(hours: 24)),
      );
    });

    test('an expired pass grants nothing', () async {
      final bought = DateTime.now().subtract(const Duration(hours: 25));
      await purchaseService.debugGrantPass(passPurchase('pass-e', bought));
      expect(purchaseService.passUntil, isNull);
      expect(purchaseService.isPro.value, isFalse);
      expect(purchaseService.adsRemoved.value, isFalse);
    });

    test('formats the end time', () {
      final now = DateTime(2026, 3, 10, 9);
      expect(formatPassEnd(DateTime(2026, 3, 10, 17, 5), now: now),
          'today, 5:05 PM');
      expect(formatPassEnd(DateTime(2026, 3, 11, 0, 30), now: now),
          'tomorrow, 12:30 AM');
      expect(formatPassEnd(DateTime(2026, 3, 14, 8), now: now),
          '14 Mar, 8:00 AM');
    });
  });

  group('lesson order', () {
    test('a lesson opens only after its prerequisites', () {
      expect(premiumAccess.missingPrerequisites(topicId: 'val_vs_var'),
          isEmpty);
      expect(premiumAccess.isOpen(topicId: 'val_vs_var'), isTrue);
      expect(
        premiumAccess.missingPrerequisites(topicId: 'type_inference'),
        ['val_vs_var'],
      );
      expect(premiumAccess.isOpen(topicId: 'type_inference'), isFalse);
    });

    test('also applies when found by asset path', () {
      expect(
        premiumAccess.isOpen(assetPath: 'assets/type_inference.md'),
        isFalse,
      );
    });

    test('Pro does not skip the order', () async {
      await purchaseService.debugSetOwned({'pro_lifetime'});
      expect(premiumAccess.isOpen(topicId: 'type_inference'), isFalse);
    });
  });

  group('free-content filters', () {
    CatalogItem item(String id) => CatalogItem(
          name: id,
          assetPath: 'assets/$id.md',
          quizAssetPath: 'assets/${id}_quiz.json',
          topicId: id,
          category: 'c',
          level: 'beginner',
          type: 'concept',
        );

    test('lesson of the day skips locked and Pro lessons', () async {
      final sections = [
        CatalogSection(
          title: 's',
          items: [
            item('kotlin_variables'), // finished
            item('type_inference'), // waiting for val_vs_var
            item('dispatcher_context'), // Pro
            item('val_vs_var'), // the only open lesson
          ],
        ),
      ];
      for (var i = 0; i < 3; i++) {
        SharedPreferences.setMockInitialValues({});
        final pick = await LessonOfDayService().getLessonOfDay(
          sections,
          isRead: performanceService.isRead,
          isAvailable: (i) => premiumAccess.isOpen(
            topicId: i.topicId,
            assetPath: i.assetPath,
          ),
        );
        expect(pick?.topicId, 'val_vs_var');
      }
    });

    test('daily challenge only uses allowed lessons', () async {
      final sections = [
        CatalogSection(
          title: 's',
          items: [item('dispatcher_context'), item('val_vs_var')],
        ),
      ];
      final none = await DailyChallengeService().loadQuestions(
        sections,
        include: (_) => false,
      );
      expect(none, isEmpty);
      final free = await DailyChallengeService().loadQuestions(
        sections,
        include: (i) => !premiumAccess.isTopicLocked(topicId: i.topicId),
      );
      expect(free, isNotEmpty);
    });
  });

  group('pricing helpers', () {
    test('trial labels', () {
      expect(trialLabelFromPeriod('P7D'), '7-day free trial');
      expect(trialLabelFromPeriod('P1W'), '1-week free trial');
      expect(trialLabelFromPeriod('P1M'), '1-month free trial');
      expect(trialLabelFromPeriod('bogus'), isNull);
    });

    test('yearly savings', () {
      expect(yearlySavingsPercent(monthly: 199, yearly: 1499), 37);
      expect(yearlySavingsPercent(monthly: 100, yearly: 1200), isNull);
      expect(yearlySavingsPercent(monthly: 0, yearly: 1200), isNull);
    });

    test('offerFromProducts uses the store price for plain products', () {
      final offer = offerFromProducts(ProPlan.lifetime, [
        ProductDetails(
          id: 'pro_lifetime',
          title: 'Lifetime',
          description: '',
          price: r'$29.99',
          rawPrice: 29.99,
          currencyCode: 'USD',
          currencySymbol: r'$',
        ),
      ]);
      expect(offer!.price, r'$29.99');
      expect(offer.isSubscription, isFalse);
      expect(offerFromProducts(ProPlan.monthly, const []), isNull);
    });
  });

  group('lessonPreview', () {
    test('keeps the title and first section only', () {
      const lesson = '# Title\n\n## Overview\nIntro text.\n\n'
          '## Details\nSecret.\n\n## More\nAlso secret.';
      final preview = lessonPreview(lesson);
      expect(preview, contains('Intro text.'));
      expect(preview, isNot(contains('Secret.')));
    });

    test('never stops inside a code block', () {
      final lesson = '${'word ' * 130}\n\n```kotlin\nval a = 1\n\nval b = 2\n```'
          '\n\nafter\n\n${'tail ' * 200}';
      final preview = lessonPreview(lesson);
      expect('```'.allMatches(preview).length.isEven, isTrue);
    });
  });
}
