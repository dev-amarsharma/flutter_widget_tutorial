import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/billing_client_wrappers.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_config.dart';
import 'app_config_service.dart';

/// Kept for code that predates the Pro plans.
const String removeAdsProductId = 'remove_ads';

const String _ownedKey = 'owned_product_ids';
const String _legacyAdsRemovedKey = 'ads_removed';

/// The plans offered on the paywall.
enum ProPlan { monthly, yearly, lifetime }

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

  bool get isSubscription => plan != ProPlan.lifetime;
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

/// Owns everything bought in the app: the Pro plans and the older
/// "Remove ads" purchase.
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

  StreamSubscription<List<PurchaseDetails>>? _subscription;
  Set<String> _owned = {};

  /// The active Google Play subscription, needed to switch plans.
  GooglePlayPurchaseDetails? _activeSubscription;

  PremiumConfig get _config => appConfigService.config.premium;

  bool get _storeSupported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  /// The Pro plan the user currently owns, strongest first.
  ProPlan? get activePlan {
    final c = _config;
    if (_owned.contains(c.lifetimeProductId)) return ProPlan.lifetime;
    if (_owned.contains(c.yearlyProductId)) return ProPlan.yearly;
    if (_owned.contains(c.monthlyProductId)) return ProPlan.monthly;
    return null;
  }

  String productIdOf(ProPlan plan) => switch (plan) {
        ProPlan.monthly => _config.monthlyProductId,
        ProPlan.yearly => _config.yearlyProductId,
        ProPlan.lifetime => _config.lifetimeProductId,
      };

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _owned = (prefs.getStringList(_ownedKey) ?? const <String>[]).toSet();
    if (prefs.getBool(_legacyAdsRemovedKey) ?? false) {
      _owned.add(_config.removeAdsProductId);
    }
    _apply();

    if (!_storeSupported) return;
    _subscription = InAppPurchase.instance.purchaseStream.listen(
      _onPurchaseUpdate,
      onDone: () => _subscription?.cancel(),
      onError: (_) {},
    );
    unawaited(refreshEntitlements());
  }

  void _apply() {
    final c = _config;
    isPro.value = c.enabled && _owned.any(c.proProductIds.contains);
    adsRemoved.value = isPro.value || _owned.contains(c.removeAdsProductId);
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

  Set<String> get _knownProductIds =>
      {..._config.proProductIds, _config.removeAdsProductId};

  /// Asks Google Play what the user owns right now. Returns null when the
  /// store could not answer (offline, no Play account); the cache is kept.
  Future<bool?> refreshEntitlements() async {
    if (!_storeSupported) return null;
    try {
      if (!await InAppPurchase.instance.isAvailable()) return null;
      final addition = InAppPurchase.instance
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
        owned.addAll(ids);
        if (ids.any((id) =>
            id == _config.monthlyProductId || id == _config.yearlyProductId)) {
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
      if (!_knownProductIds.contains(id)) {
        if (purchase.pendingCompletePurchase) {
          await InAppPurchase.instance.completePurchase(purchase);
        }
        continue;
      }

      switch (purchase.status) {
        case PurchaseStatus.pending:
          lastEvent.value = PurchaseEvent(
            PurchaseOutcome.pending,
            productId: id,
            message: 'Payment pending. Pro unlocks as soon as Google Play '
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
          lastEvent.value = PurchaseEvent(PurchaseOutcome.purchased, productId: id);
        case PurchaseStatus.canceled:
          lastEvent.value = PurchaseEvent(PurchaseOutcome.canceled, productId: id);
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
          problem: 'Google Play is not available. Check that you are signed '
              'in and online.',
        );
      }
      final ids = {for (final p in ProPlan.values) productIdOf(p)};
      final response = await InAppPurchase.instance.queryProductDetails(ids);
      final offers = <ProPlan, PlanOffer>{};
      for (final plan in ProPlan.values) {
        final candidates = response.productDetails
            .where((d) => d.id == productIdOf(plan))
            .toList();
        final offer = offerFromProducts(plan, candidates);
        if (offer != null) offers[plan] = offer;
      }
      if (offers.isEmpty) {
        return OffersResult(
          offers,
          problem: response.error?.message ??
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
      // Subscriptions are bought with buyNonConsumable too.
      final started =
          await InAppPurchase.instance.buyNonConsumable(purchaseParam: param);
      if (!started) {
        lastEvent.value = PurchaseEvent(
          PurchaseOutcome.error,
          productId: offer.product.id,
          message: 'Could not open Google Play. Please try again.',
        );
      }
      return started;
    } catch (e) {
      lastEvent.value = PurchaseEvent(
        PurchaseOutcome.error,
        productId: offer.product.id,
        message: 'Could not start the purchase: $e',
      );
      return false;
    }
  }

  /// Initiates the one-time "Remove Ads" purchase.
  /// Returns false when IAP is unavailable or the product is not found.
  Future<bool> buyRemoveAds() async {
    if (!_storeSupported) return false;
    if (!await InAppPurchase.instance.isAvailable()) return false;

    final response = await InAppPurchase.instance
        .queryProductDetails({_config.removeAdsProductId});
    if (response.productDetails.isEmpty) return false;

    final param = PurchaseParam(
      productDetails: response.productDetails.first,
    );
    return InAppPurchase.instance.buyNonConsumable(purchaseParam: param);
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

  void dispose() {
    _subscription?.cancel();
    adsRemoved.dispose();
    isPro.dispose();
    lastEvent.dispose();
  }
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
      final offerDetails = details
          .productDetails.subscriptionOfferDetails![details.subscriptionIndex!];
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
