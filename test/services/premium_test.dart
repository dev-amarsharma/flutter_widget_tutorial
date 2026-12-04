import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_tutorial/models/app_config.dart';
import 'package:flutter_tutorial/services/app_config_service.dart';
import 'package:flutter_tutorial/services/premium_access.dart';
import 'package:flutter_tutorial/services/purchase_service.dart';
import 'package:flutter_tutorial/widgets/pro_widgets.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await appConfigService.loadConfig();
    await premiumAccess.init();
  });

  setUp(() => purchaseService.debugSetOwned({}));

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
