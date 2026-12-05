import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart' show AppLifecycleListener;
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/billing_client_wrappers.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_config.dart';
import 'app_config_service.dart';

const String _ownedKey = 'owned_product_ids';
const String _legacyAdsRemovedKey = 'ads_removed';
const String _passUntilKey = 'pro_pass_until_ms';
const String _passPurchasesKey = 'pro_pass_purchase_ids';

/// The plans offered on the paywall.
enum ProPlan { monthly, yearly, lifetime, dayPass }

/// A plan with its store price, ready to show and buy.
class PlanOffer {
  final ProPlan plan;
  final ProductDetails product;

  /// Price per billing period (or the one-time price), already formatted
  /// by the store in the user's currency.
  final String price;
  final double rawPrice;
  final String currencySymbol;

  /// e.g. "7-day free trial", when the store offers one to this user.
  final String? trialLabel;

  const PlanOffer({
    required this.plan,
    required this.product,
    required this.price,
    required this.rawPrice,
    this.currencySymbol = '',
    this.trialLabel,
  });

  bool get isSubscription => plan == ProPlan.monthly || plan == ProPlan.yearly;
}

/// Result of asking the store for the plans.
class OffersResult {
  final Map<ProPlan, PlanOffer> offers;

  /// Set when the store could not be reached or no plan was found.
  final String? problem;

  const OffersResult(this.offers, {this.problem});

  bool get isEmpty => offers.isEmpty;
}

enum PurchaseOutcome { purchasing, pending, purchased, canceled, error }

class PurchaseEvent {
  final PurchaseOutcome outcome;
  final String? productId;
  final String? message;

  const PurchaseEvent(this.outcome, {this.productId, this.message});
}

/// Owns everything bought in the app: the Pro plans (and a "Remove ads"
/// purchase, if one is ever sold or restored).
///
/// Entitlements are cached on the device and re-checked with Google Play on
/// start and whenever the app returns to the foreground, so an expired or
/// refunded subscription stops granting Pro.
class PurchaseService {
  /// True when ads should not be shown (Remove ads bought, or Pro).
  final ValueNotifier<bool> adsRemoved = ValueNotifier(false);

  /// True while the user has an active Pro plan.
  final ValueNotifier<bool> isPro = ValueNotifier(false);

  /// Latest purchase flow update, for the paywall to react to.
  final ValueNotifier<PurchaseEvent?> lastEvent = ValueNotifier(null);

  /// The product whose Google Play sheet is open, if any. Play reports a
  /// cancelled or failed sheet without a product ID, so this names it.
  String? _buyingProductId;

  StreamSubscription<List<PurchaseDetails>>? _subscription;
  AppLifecycleListener? _lifecycle;
  Set<String> _owned = {};

  /// End of the current day pass, if one was bought.
  DateTime? _passUntil;
  Timer? _passTimer;

  /// Day-pass purchases already turned into time, so a purchase that is
  /// delivered twice is not counted twice.
  List<String> _passPurchaseIds = [];

  /// The active Google Play subscription, needed to switch plans.
  GooglePlayPurchaseDetails? _activeSubscription;

  PremiumConfig get _config => appConfigService.config.premium;

  bool get _storeSupported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  /// The Pro plan the user currently has, strongest first.
  ProPlan? get activePlan {
    final c = _config;
    if (_owned.contains(c.lifetimeProductId)) return ProPlan.lifetime;
    if (_owned.contains(c.yearlyProductId)) return ProPlan.yearly;
    if (_owned.contains(c.monthlyProductId)) return ProPlan.monthly;
    if (passUntil != null) return ProPlan.dayPass;
    return null;
  }

  /// End of the active day pass, or null when there is none.
  DateTime? get passUntil {
    final until = _passUntil;
    return until != null && until.isAfter(DateTime.now()) ? until : null;
  }

  /// True for subscriptions and lifetime, false for a day pass alone.
  bool get hasLastingPro =>
      _config.enabled && _owned.any(_config.proProductIds.contains);

  String productIdOf(ProPlan plan) => switch (plan) {
    ProPlan.monthly => _config.monthlyProductId,
    ProPlan.yearly => _config.yearlyProductId,
    ProPlan.lifetime => _config.lifetimeProductId,
    ProPlan.dayPass => _config.dayPassProductId,
  };

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _owned = (prefs.getStringList(_ownedKey) ?? const <String>[]).toSet();
    if (prefs.getBool(_legacyAdsRemovedKey) ?? false) {
      _owned.add(_config.removeAdsProductId);
    }
    final passMs = prefs.getInt(_passUntilKey);
    _passUntil =
        passMs == null ? null : DateTime.fromMillisecondsSinceEpoch(passMs);
    _passPurchaseIds = prefs.getStringList(_passPurchasesKey) ?? [];
    _apply();

    if (!_storeSupported) return;
    _subscription = InAppPurchase.instance.purchaseStream.listen(
      _onPurchaseUpdate,
      onDone: () => _subscription?.cancel(),
      onError: (_) {},
    );
    unawaited(refreshEntitlements());
    // Re-check with Google Play whenever the app comes back, so a
    // cancelled, expired or refunded plan stops granting Pro.
    _lifecycle = AppLifecycleListener(
      onResume: () => unawaited(refreshEntitlements()),
    );
  }

  void _apply() {
    final c = _config;
    final pass = passUntil;
    isPro.value = hasLastingPro || (c.enabled && pass != null);
    adsRemoved.value = isPro.value || _owned.contains(c.removeAdsProductId);

    // Turn Pro off by itself when the day pass runs out.
    _passTimer?.cancel();
    if (pass != null) {
      _passTimer = Timer(
        pass.difference(DateTime.now()) + const Duration(seconds: 1),
        _apply,
      );
    }
  }

  /// Adds [_config.dayPassHours] of Pro for a day-pass purchase. Time is
  /// counted from the purchase, or from the end of a pass that is still
  /// running, so buying again while active extends it.
  Future<void> _grantPass(PurchaseDetails purchase) async {
    final key =
        purchase.purchaseID ?? purchase.verificationData.serverVerificationData;
    if (_passPurchaseIds.contains(key)) return;

    final now = DateTime.now();
    final boughtMs = int.tryParse(purchase.transactionDate ?? '');
    var start =
        boughtMs == null ? now : DateTime.fromMillisecondsSinceEpoch(boughtMs);
    if (start.isAfter(now)) start = now;
    final running = passUntil;
    if (running != null && running.isAfter(start)) start = running;

    _passUntil = start.add(Duration(hours: _config.dayPassHours));
    _passPurchaseIds = [..._passPurchaseIds, key];
    if (_passPurchaseIds.length > 50) {
      _passPurchaseIds = _passPurchaseIds.sublist(_passPurchaseIds.length - 50);
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_passUntilKey, _passUntil!.millisecondsSinceEpoch);
    await prefs.setStringList(_passPurchasesKey, _passPurchaseIds);
    _apply();
  }

  /// Consumes a day pass so it can be bought again. Consuming also
  /// acknowledges it, so Google does not refund it.
  Future<void> _consume(PurchaseDetails purchase) async {
    try {
      await InAppPurchase.instance
          .getPlatformAddition<InAppPurchaseAndroidPlatformAddition>()
          .consumePurchase(purchase);
    } catch (e) {
      debugPrint('Could not consume day pass: $e');
    }
  }

  Future<void> _saveOwned(Set<String> owned) async {
    _owned = owned;
    _apply();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_ownedKey, owned.toList());
    await prefs.setBool(
      _legacyAdsRemovedKey,
      owned.contains(_config.removeAdsProductId),
    );
  }

  Set<String> get _knownProductIds => {
    ..._config.proProductIds,
    _config.removeAdsProductId,
    _config.dayPassProductId,
  };

  /// Asks Google Play what the user owns right now. Returns null when the
  /// store could not answer (offline, no Play account); the cache is kept.
  Future<bool?> refreshEntitlements() async {
    if (!_storeSupported) return null;
    try {
      if (!await InAppPurchase.instance.isAvailable()) return null;
      final addition =
          InAppPurchase.instance
              .getPlatformAddition<InAppPurchaseAndroidPlatformAddition>();
      final response = await addition.queryPastPurchases();
      if (response.error != null) return null;

      final owned = <String>{};
      GooglePlayPurchaseDetails? activeSub;
      for (final purchase in response.pastPurchases) {
        final wrapper = purchase.billingClientPurchase;
        if (wrapper.purchaseState != PurchaseStateWrapper.purchased) continue;
        final ids = wrapper.products.where(_knownProductIds.contains);
        if (ids.isEmpty) continue;
        if (ids.contains(_config.dayPassProductId)) {
          // A pass that was paid for but not consumed yet (for example the
          // app closed mid-purchase): grant it now, then consume it.
          await _grantPass(purchase);
          await _consume(purchase);
          continue;
        }
        owned.addAll(ids);
        if (ids.any(
          (id) =>
              id == _config.monthlyProductId || id == _config.yearlyProductId,
        )) {
          activeSub = purchase;
        }
        // Google refunds purchases that are not acknowledged in 3 days.
        if (purchase.pendingCompletePurchase) {
          await InAppPurchase.instance.completePurchase(purchase);
        }
      }
      _activeSubscription = activeSub;
      await _saveOwned(owned);
      return owned.any(_config.proProductIds.contains);
    } catch (e) {
      debugPrint('Purchase refresh failed: $e');
      return null;
    }
  }

  Future<void> _onPurchaseUpdate(List<PurchaseDetails> purchases) async {
    for (final purchase in purchases) {
      final id = purchase.productID;
      if (id.isEmpty &&
          (purchase.status == PurchaseStatus.canceled ||
              purchase.status == PurchaseStatus.error)) {
        // Closing the sheet (or a failure before Play knew the product)
        // comes back with an empty product ID.
        final buying = _buyingProductId;
        _buyingProductId = null;
        lastEvent.value =
            purchase.status == PurchaseStatus.canceled
                ? PurchaseEvent(PurchaseOutcome.canceled, productId: buying)
                : PurchaseEvent(
                  PurchaseOutcome.error,
                  productId: buying,
                  message: _friendlyError(purchase.error),
                );
        continue;
      }
      if (id == _buyingProductId && purchase.status != PurchaseStatus.pending) {
        _buyingProductId = null;
      }
      if (!_knownProductIds.contains(id)) {
        if (purchase.pendingCompletePurchase) {
          await InAppPurchase.instance.completePurchase(purchase);
        }
        continue;
      }

      if (id == _config.dayPassProductId) {
        await _onPassUpdate(purchase);
        continue;
      }

      switch (purchase.status) {
        case PurchaseStatus.pending:
          lastEvent.value = PurchaseEvent(
            PurchaseOutcome.pending,
            productId: id,
            message:
                'Payment pending. Pro unlocks as soon as Google Play '
                'confirms it.',
          );
        case PurchaseStatus.purchased:
        case PurchaseStatus.restored:
          await _saveOwned({..._owned, id});
          if (purchase is GooglePlayPurchaseDetails &&
              (id == _config.monthlyProductId ||
                  id == _config.yearlyProductId)) {
            _activeSubscription = purchase;
          }
          lastEvent.value = PurchaseEvent(
            PurchaseOutcome.purchased,
            productId: id,
          );
        case PurchaseStatus.canceled:
          lastEvent.value = PurchaseEvent(
            PurchaseOutcome.canceled,
            productId: id,
          );
        case PurchaseStatus.error:
          lastEvent.value = PurchaseEvent(
            PurchaseOutcome.error,
            productId: id,
            message: _friendlyError(purchase.error),
          );
      }

      if (purchase.pendingCompletePurchase) {
        await InAppPurchase.instance.completePurchase(purchase);
      }
    }
  }

  Future<void> _onPassUpdate(PurchaseDetails purchase) async {
    final id = purchase.productID;
    switch (purchase.status) {
      case PurchaseStatus.pending:
        lastEvent.value = PurchaseEvent(
          PurchaseOutcome.pending,
          productId: id,
          message:
              'Payment pending. Your day pass starts as soon as Google '
              'Play confirms it.',
        );
      case PurchaseStatus.purchased:
      case PurchaseStatus.restored:
        await _grantPass(purchase);
        await _consume(purchase);
        lastEvent.value = PurchaseEvent(
          PurchaseOutcome.purchased,
          productId: id,
        );
      case PurchaseStatus.canceled:
        lastEvent.value = PurchaseEvent(
          PurchaseOutcome.canceled,
          productId: id,
        );
      case PurchaseStatus.error:
        lastEvent.value = PurchaseEvent(
          PurchaseOutcome.error,
          productId: id,
          message: _friendlyError(purchase.error),
        );
    }
  }

  String _friendlyError(IAPError? error) {
    final code = error?.message ?? '';
    if (code.contains('itemAlreadyOwned')) {
      return 'You already own this. Tap "Restore purchases".';
    }
    if (code.contains('serviceUnavailable') || code.contains('network')) {
      return 'Google Play is not reachable. Check your connection.';
    }
    return 'The purchase did not go through. You were not charged.';
  }

  /// Loads the Pro plans and their prices from Google Play.
  Future<OffersResult> loadOffers() async {
    if (!_storeSupported) {
      return const OffersResult({}, problem: 'Purchases need Google Play.');
    }
    try {
      if (!await InAppPurchase.instance.isAvailable()) {
        return const OffersResult(
          {},
          problem:
              'Google Play is not available. Check that you are signed '
              'in and online.',
        );
      }
      final ids = {for (final p in ProPlan.values) productIdOf(p)};
      final response = await InAppPurchase.instance.queryProductDetails(ids);
      final offers = <ProPlan, PlanOffer>{};
      for (final plan in ProPlan.values) {
        final candidates =
            response.productDetails
                .where((d) => d.id == productIdOf(plan))
                .toList();
        final offer = offerFromProducts(plan, candidates);
        if (offer != null) offers[plan] = offer;
      }
      if (offers.isEmpty) {
        return OffersResult(
          offers,
          problem:
              response.error?.message ??
              'Plans are not available right now. Please try again later.',
        );
      }
      return OffersResult(offers);
    } catch (e) {
      return OffersResult({}, problem: 'Could not load plans: $e');
    }
  }

  /// Starts buying [offer]. Switching between monthly and yearly replaces
  /// the current subscription instead of adding a second one.
  Future<bool> buy(PlanOffer offer) async {
    _buyingProductId = offer.product.id;
    lastEvent.value = PurchaseEvent(
      PurchaseOutcome.purchasing,
      productId: offer.product.id,
    );
    try {
      final current = _activeSubscription;
      final PurchaseParam param;
      if (offer.isSubscription &&
          current != null &&
          current.productID != offer.product.id) {
        param = GooglePlayPurchaseParam(
          productDetails: offer.product,
          changeSubscriptionParam: ChangeSubscriptionParam(
            oldPurchaseDetails: current,
            replacementMode: ReplacementMode.withTimeProration,
          ),
        );
      } else {
        param = PurchaseParam(productDetails: offer.product);
      }
      // The day pass is consumed by this service once it is granted
      // (autoConsume off), so a crash in between cannot lose it.
      // Subscriptions are bought with buyNonConsumable too.
      final started =
          offer.plan == ProPlan.dayPass
              ? await InAppPurchase.instance.buyConsumable(
                purchaseParam: param,
                autoConsume: false,
              )
              : await InAppPurchase.instance.buyNonConsumable(
                purchaseParam: param,
              );
      if (!started) {
        _buyingProductId = null;
        lastEvent.value = PurchaseEvent(
          PurchaseOutcome.error,
          productId: offer.product.id,
          message: 'Could not open Google Play. Please try again.',
        );
      }
      return started;
    } catch (e) {
      _buyingProductId = null;
      lastEvent.value = PurchaseEvent(
        PurchaseOutcome.error,
        productId: offer.product.id,
        message: 'Could not start the purchase: $e',
      );
      return false;
    }
  }

  /// Re-checks purchases with the store. Returns true when Pro is active,
  /// false when nothing was found, null when the store could not answer.
  Future<bool?> restorePurchases() async {
    final found = await refreshEntitlements();
    if (found == null && _storeSupported) {
      try {
        await InAppPurchase.instance.restorePurchases();
      } catch (_) {}
    }
    return found;
  }

  /// Test and preview hook: sets what the user owns without a store.
  @visibleForTesting
  Future<void> debugSetOwned(Set<String> owned) => _saveOwned(owned);

  /// Test hook: feeds purchase updates as if Google Play sent them.
  @visibleForTesting
  Future<void> debugHandleUpdates(
    List<PurchaseDetails> purchases, {
    String? buying,
  }) {
    _buyingProductId = buying;
    return _onPurchaseUpdate(purchases);
  }

  /// Test and preview hook: sets the day pass end without a store.
  @visibleForTesting
  void debugSetPassUntil(DateTime? until) {
    _passUntil = until;
    _apply();
  }

  /// Test hook: grants a day pass as if [purchase] had just arrived.
  @visibleForTesting
  Future<void> debugGrantPass(PurchaseDetails purchase) => _grantPass(purchase);

  void dispose() {
    _passTimer?.cancel();
    _lifecycle?.dispose();
    _subscription?.cancel();
    adsRemoved.dispose();
    isPro.dispose();
    lastEvent.dispose();
  }
}

/// "today, 5:30 PM", "tomorrow, 9:05 AM" or "12 Mar, 8:00 PM".
String formatPassEnd(DateTime end, {DateTime? now}) {
  final current = now ?? DateTime.now();
  final today = DateTime(current.year, current.month, current.day);
  final day = DateTime(end.year, end.month, end.day);
  final hour = end.hour % 12 == 0 ? 12 : end.hour % 12;
  final time =
      '$hour:${end.minute.toString().padLeft(2, '0')} '
      '${end.hour < 12 ? 'AM' : 'PM'}';
  final diff = day.difference(today).inDays;
  if (diff == 0) return 'today, $time';
  if (diff == 1) return 'tomorrow, $time';
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  return '${end.day} ${months[end.month - 1]}, $time';
}

/// Picks the offer to show for [plan] from the store's product entries.
///
/// Google Play returns one entry per subscription offer (the base plan plus
/// any promotional offers the user is eligible for). A free-trial offer is
/// preferred; the price shown is always the recurring price.
PlanOffer? offerFromProducts(ProPlan plan, List<ProductDetails> candidates) {
  if (candidates.isEmpty) return null;
  PlanOffer? best;
  for (final details in candidates) {
    var price = details.price;
    var rawPrice = details.rawPrice;
    String? trial;
    if (details is GooglePlayProductDetails &&
        details.subscriptionIndex != null) {
      final offerDetails =
          details.productDetails.subscriptionOfferDetails![details
              .subscriptionIndex!];
      final phases = offerDetails.pricingPhases;
      final recurring = phases.last;
      price = recurring.formattedPrice;
      rawPrice = recurring.priceAmountMicros / 1000000.0;
      if (phases.length > 1 && phases.first.priceAmountMicros == 0) {
        trial = trialLabelFromPeriod(phases.first.billingPeriod);
      }
    }
    final offer = PlanOffer(
      plan: plan,
      product: details,
      price: price,
      rawPrice: rawPrice,
      currencySymbol: details.currencySymbol,
      trialLabel: trial,
    );
    if (best == null || (best.trialLabel == null && trial != null)) {
      best = offer;
    }
  }
  return best;
}

/// Turns an ISO 8601 period such as "P7D", "P1W" or "P1M" into
/// "7-day free trial", "1-week free trial" or "1-month free trial".
String? trialLabelFromPeriod(String isoPeriod) {
  final match = RegExp(r'^P(\d+)([DWMY])$').firstMatch(isoPeriod);
  if (match == null) return null;
  final count = int.parse(match.group(1)!);
  final unit = switch (match.group(2)) {
    'D' => 'day',
    'W' => 'week',
    'M' => 'month',
    _ => 'year',
  };
  return '$count-$unit free trial';
}

/// How much cheaper a year is than twelve monthly payments, in percent.
/// Returns null when there is no saving to show.
int? yearlySavingsPercent({required double monthly, required double yearly}) {
  if (monthly <= 0 || yearly <= 0) return null;
  final percent = ((1 - yearly / (monthly * 12)) * 100).floor();
  return percent >= 5 ? percent : null;
}

final purchaseService = PurchaseService();
