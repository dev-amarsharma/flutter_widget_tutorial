import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../services/app_config_service.dart';
import '../services/premium_access.dart';
import '../services/purchase_service.dart';
import '../theme/glow_theme.dart';
import '../widgets/glow_widgets.dart';

/// What the user was trying to do when the paywall opened.
enum PaywallTrigger { general, lesson, quiz }

typedef OffersLoader = Future<OffersResult> Function();

/// Opens the paywall. Resolves to true when the user has Pro afterwards.
Future<bool> showPaywall(
  BuildContext context, {
  PaywallTrigger trigger = PaywallTrigger.general,
  String? lockedTitle,
}) async {
  if (!premiumAccess.enabled) return true;
  await Navigator.of(context).push(
    MaterialPageRoute<void>(
      fullscreenDialog: true,
      builder: (_) => PaywallScreen(trigger: trigger, lockedTitle: lockedTitle),
    ),
  );
  return purchaseService.isPro.value;
}

/// Runs [action] when the user has Pro, or after they buy it.
Future<void> requirePro(
  BuildContext context, {
  required bool locked,
  required VoidCallback action,
  PaywallTrigger trigger = PaywallTrigger.general,
  String? lockedTitle,
}) async {
  if (!locked) {
    action();
    return;
  }
  final ok = await showPaywall(
    context,
    trigger: trigger,
    lockedTitle: lockedTitle,
  );
  if (ok && context.mounted) action();
}

class PaywallScreen extends StatefulWidget {
  const PaywallScreen({
    super.key,
    this.trigger = PaywallTrigger.general,
    this.lockedTitle,
    this.offersLoader,
  });

  final PaywallTrigger trigger;
  final String? lockedTitle;

  /// Defaults to [PurchaseService.loadOffers]; replaceable for previews.
  final OffersLoader? offersLoader;

  @override
  State<PaywallScreen> createState() => _PaywallScreenState();
}

class _PaywallScreenState extends State<PaywallScreen>
    with WidgetsBindingObserver {
  late Future<OffersResult> _offers;
  ProPlan _selected = ProPlan.yearly;
  bool _busy = false;
  String? _pendingMessage;
  Timer? _unstick;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    purchaseService.lastEvent.value = null;
    purchaseService.lastEvent.addListener(_onPurchaseEvent);
    purchaseService.isPro.addListener(_onProChanged);
    _offers = _load();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Safety net: if the Play sheet closed and no result arrived shortly
    // after coming back, let the user tap the button again.
    if (state != AppLifecycleState.resumed || !_busy) return;
    _unstick?.cancel();
    _unstick = Timer(const Duration(seconds: 3), () {
      final last = purchaseService.lastEvent.value?.outcome;
      if (mounted && _busy && last == PurchaseOutcome.purchasing) {
        setState(() => _busy = false);
      }
    });
  }

  @override
  void dispose() {
    _unstick?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    purchaseService.lastEvent.removeListener(_onPurchaseEvent);
    purchaseService.isPro.removeListener(_onProChanged);
    super.dispose();
  }

  Future<OffersResult> _load() async {
    final result = await (widget.offersLoader ?? purchaseService.loadOffers)();
    if (mounted && !result.offers.containsKey(_selected)) {
      final first = ProPlan.values.where(result.offers.containsKey);
      if (first.isNotEmpty) setState(() => _selected = first.first);
    }
    return result;
  }

  void _retry() => setState(() => _offers = _load());

  void _onProChanged() {
    if (mounted) setState(() {});
  }

  void _onPurchaseEvent() {
    final event = purchaseService.lastEvent.value;
    if (event == null || !mounted) return;
    switch (event.outcome) {
      case PurchaseOutcome.purchasing:
        setState(() => _busy = true);
      case PurchaseOutcome.pending:
        setState(() {
          _busy = false;
          _pendingMessage = event.message;
        });
      case PurchaseOutcome.purchased:
        setState(() {
          _busy = false;
          _pendingMessage = null;
        });
        HapticFeedback.mediumImpact();
        if (purchaseService.isPro.value) {
          showGlowToast(
            context,
            message: 'Welcome to Pro! Everything is unlocked.',
            icon: Icons.workspace_premium_rounded,
            color: GlowColors.gold,
          );
          Navigator.of(context).maybePop();
        }
      case PurchaseOutcome.canceled:
        setState(() => _busy = false);
      case PurchaseOutcome.error:
        setState(() => _busy = false);
        showGlowToast(
          context,
          message: event.message ?? 'Purchase failed.',
          icon: Icons.error_outline_rounded,
          color: GlowColors.pink,
        );
    }
  }

  Future<void> _buy(PlanOffer offer) async {
    HapticFeedback.selectionClick();
    await purchaseService.buy(offer);
  }

  Future<void> _restore() async {
    setState(() => _busy = true);
    final found = await purchaseService.restorePurchases();
    if (!mounted) return;
    setState(() => _busy = false);
    showGlowToast(
      context,
      message: switch (found) {
        true => 'Pro restored. Welcome back!',
        false => 'No active Pro purchase found on this Google account.',
        null => 'Could not reach Google Play. Try again later.',
      },
      icon:
          found == true
              ? Icons.workspace_premium_rounded
              : Icons.info_outline_rounded,
      color: found == true ? GlowColors.gold : GlowColors.orange,
    );
    if (found == true) Navigator.of(context).maybePop();
  }

  void _openUrl(String url) {
    if (url.isEmpty) return;
    launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  }

  void _manageSubscription() {
    final config = appConfigService.config;
    var url = config.premium.manageSubscriptionsUrl;
    final plan = purchaseService.activePlan;
    final package = config.packageName;
    if (plan != null && plan != ProPlan.lifetime && package != null) {
      url = '$url?sku=${purchaseService.productIdOf(plan)}&package=$package';
    }
    _openUrl(url);
  }

  @override
  Widget build(BuildContext context) {
    // A day pass alone still sees the plans, to keep Pro after it ends.
    final isPro = purchaseService.hasLastingPro;
    return Scaffold(
      body: GlowBackground(
        accent: GlowColors.gold,
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 10, 14, 0),
                child: Row(
                  children: [
                    GlowIconButton(
                      icon: Icons.close_rounded,
                      tooltip: 'Close',
                      onPressed: () => Navigator.of(context).maybePop(),
                    ),
                    const Spacer(),
                    if (!isPro)
                      TextButton(
                        onPressed: _busy ? null : _restore,
                        child: Text(
                          'Restore',
                          style: GlowText.body(
                            size: 14,
                            weight: FontWeight.w700,
                            color: GlowColors.mistMuted,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Expanded(
                child:
                    isPro
                        ? _ProActiveView(onManage: _manageSubscription)
                        : FutureBuilder<OffersResult>(
                          future: _offers,
                          builder:
                              (context, snapshot) => _buildOffers(
                                snapshot.connectionState == ConnectionState.done
                                    ? snapshot.data
                                    : null,
                              ),
                        ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOffers(OffersResult? result) {
    final offers = result?.offers ?? const <ProPlan, PlanOffer>{};
    final selected = offers[_selected];
    final savings =
        offers[ProPlan.monthly] != null && offers[ProPlan.yearly] != null
            ? yearlySavingsPercent(
              monthly: offers[ProPlan.monthly]!.rawPrice,
              yearly: offers[ProPlan.yearly]!.rawPrice,
            )
            : null;

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
            children: [
              _Header(trigger: widget.trigger, lockedTitle: widget.lockedTitle),
              const SizedBox(height: 20),
              const _BenefitList(),
              const SizedBox(height: 22),
              if (purchaseService.passUntil != null) ...[
                _Notice(
                  icon: Icons.timer_rounded,
                  color: GlowColors.gold,
                  text:
                      'Your day pass is active until '
                      '${formatPassEnd(purchaseService.passUntil!)}. Pick a '
                      'plan to keep Pro after that.',
                ),
                const SizedBox(height: 14),
              ],
              if (_pendingMessage != null) ...[
                _Notice(
                  icon: Icons.hourglass_top_rounded,
                  color: GlowColors.orange,
                  text: _pendingMessage!,
                ),
                const SizedBox(height: 14),
              ],
              if (result == null)
                const Padding(
                  padding: EdgeInsets.all(28),
                  child: Center(
                    child: CircularProgressIndicator(color: GlowColors.gold),
                  ),
                )
              else if (offers.isEmpty)
                _Notice(
                  icon: Icons.cloud_off_rounded,
                  color: GlowColors.pink,
                  text: result.problem ?? 'Plans are not available right now.',
                  action: 'Try again',
                  onAction: _retry,
                )
              else
                for (final plan in const [
                  ProPlan.yearly,
                  ProPlan.monthly,
                  ProPlan.dayPass,
                  ProPlan.lifetime,
                ])
                  if (offers[plan] != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _PlanCard(
                        offer: offers[plan]!,
                        selected: plan == _selected,
                        savingsPercent: plan == ProPlan.yearly ? savings : null,
                        onTap: () {
                          HapticFeedback.selectionClick();
                          setState(() => _selected = plan);
                        },
                      ),
                    ),
              if (selected != null) ...[
                const SizedBox(height: 4),
                _FinePrint(offer: selected),
              ],
              const SizedBox(height: 12),
              _Links(
                onRestore: _busy ? null : _restore,
                onManage: _manageSubscription,
                onOpenUrl: _openUrl,
              ),
            ],
          ),
        ),
        if (selected != null)
          Container(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
            decoration: BoxDecoration(
              color: GlowColors.deepNight.withValues(alpha: 0.95),
              border: const Border(top: BorderSide(color: GlowColors.border)),
            ),
            child: GlowButton(
              label: _busy ? 'Opening Google Play…' : _ctaLabel(selected),
              icon: Icons.workspace_premium_rounded,
              color: GlowColors.gold,
              onPressed: _busy ? null : () => _buy(selected),
            ),
          ),
      ],
    );
  }

  static int _hours() => appConfigService.config.premium.dayPassHours;

  static String _ctaLabel(PlanOffer offer) {
    if (offer.trialLabel != null) return 'Start ${offer.trialLabel}';
    return switch (offer.plan) {
      ProPlan.lifetime => 'Unlock forever · ${offer.price}',
      ProPlan.yearly => 'Get Pro · ${offer.price}/year',
      ProPlan.monthly => 'Get Pro · ${offer.price}/month',
      ProPlan.dayPass =>
        purchaseService.passUntil != null
            ? 'Add ${_hours()} hours · ${offer.price}'
            : 'Try Pro for ${_hours()} hours · ${offer.price}',
    };
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.trigger, this.lockedTitle});

  final PaywallTrigger trigger;
  final String? lockedTitle;

  @override
  Widget build(BuildContext context) {
    final appName = appConfigService.config.appName;
    final subtitle = switch (trigger) {
      PaywallTrigger.lesson =>
        lockedTitle == null
            ? 'This lesson is part of Pro.'
            : '"$lockedTitle" is a Pro lesson.',
      PaywallTrigger.quiz => 'This branch challenge needs Pro lessons.',
      PaywallTrigger.general => 'Learn the whole route, without ads.',
    };
    return Column(
      children: [
        Container(
          width: 84,
          height: 84,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(
              colors: [Color(0xFFFFE7A3), GlowColors.gold],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: GlowColors.gold.withValues(alpha: 0.45),
                blurRadius: 36,
              ),
            ],
          ),
          child: const Icon(
            Icons.workspace_premium_rounded,
            size: 46,
            color: GlowColors.deepNight,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          '$appName Pro',
          textAlign: TextAlign.center,
          style: GlowText.display(size: 28),
        ),
        const SizedBox(height: 6),
        Text(
          subtitle,
          textAlign: TextAlign.center,
          style: GlowText.caption(size: 14.5),
        ),
      ],
    );
  }
}

class _BenefitList extends StatelessWidget {
  const _BenefitList();

  @override
  Widget build(BuildContext context) {
    final access = premiumAccess;
    final config = appConfigService.config.premium;
    final benefits = <(IconData, Color, String, String)>[
      (
        Icons.account_tree_rounded,
        GlowColors.glow,
        'All ${access.totalTrackCount} learning tracks',
        '${access.proLessonCount} more lessons: async, state, '
            'networking, navigation, slivers and more',
      ),
      (
        Icons.block_rounded,
        GlowColors.orange,
        'No ads',
        'No banners, videos or full-screen ads',
      ),
      (
        Icons.favorite_rounded,
        GlowColors.pink,
        'Unlimited quiz revives',
        'Get a heart back instantly, no video needed',
      ),
      (
        Icons.timer_rounded,
        GlowColors.cyan,
        'Try it for a day',
        'A ${config.dayPassHours}-hour pass unlocks everything, no renewal',
      ),
    ];
    return GlassCard(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
      child: Column(
        children: [
          for (final (icon, color, title, subtitle) in benefits)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  IconTile(icon: icon, color: color, size: 38),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: GlowText.body(
                            size: 15,
                            weight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(subtitle, style: GlowText.caption(size: 12.5)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({
    required this.offer,
    required this.selected,
    required this.onTap,
    this.savingsPercent,
  });

  final PlanOffer offer;
  final bool selected;
  final int? savingsPercent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (title, period) = switch (offer.plan) {
      ProPlan.yearly => ('Yearly', '/ year'),
      ProPlan.monthly => ('Monthly', '/ month'),
      ProPlan.lifetime => ('Lifetime', 'once'),
      ProPlan.dayPass => ('Day pass', '24 hours'),
    };
    final detail = switch (offer.plan) {
      ProPlan.yearly => _perMonth(offer),
      ProPlan.monthly => 'Cancel anytime',
      ProPlan.lifetime => 'Pay once, keep Pro forever',
      ProPlan.dayPass => 'Try everything for a day. No renewal.',
    };
    final badge = switch (offer.plan) {
      ProPlan.yearly =>
        savingsPercent != null ? 'SAVE $savingsPercent%' : 'BEST VALUE',
      ProPlan.lifetime => 'NO RENEWALS',
      ProPlan.monthly => null,
      ProPlan.dayPass => 'TRY IT',
    };

    return Pressable(
      onTap: onTap,
      pressedScale: 0.98,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.fromLTRB(14, 14, 16, 14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color:
              selected
                  ? GlowColors.gold.withValues(alpha: 0.1)
                  : GlowColors.moss.withValues(alpha: 0.7),
          border: Border.all(
            color: selected ? GlowColors.gold : GlowColors.border,
            width: selected ? 2 : 1,
          ),
          boxShadow:
              selected
                  ? [
                    BoxShadow(
                      color: GlowColors.gold.withValues(alpha: 0.2),
                      blurRadius: 20,
                    ),
                  ]
                  : null,
        ),
        child: Row(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: selected ? GlowColors.gold : Colors.transparent,
                border: Border.all(
                  color: selected ? GlowColors.gold : GlowColors.mistFaint,
                  width: 2,
                ),
              ),
              child:
                  selected
                      ? const Icon(
                        Icons.check_rounded,
                        size: 16,
                        color: GlowColors.deepNight,
                      )
                      : null,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(title, style: GlowText.title(size: 18)),
                      if (badge != null)
                        GlowPill(text: badge, color: GlowColors.gold),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    offer.trialLabel != null
                        ? '${offer.trialLabel}, then $detail'
                        : detail,
                    style: GlowText.caption(size: 12.5),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(offer.price, style: GlowText.number(size: 19)),
                Text(period, style: GlowText.caption(size: 11.5)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  static String _perMonth(PlanOffer offer) {
    final monthly = offer.rawPrice / 12;
    if (monthly <= 0) return 'Billed once a year';
    final amount =
        monthly >= 100
            ? monthly.round().toString()
            : monthly.toStringAsFixed(2);
    return '${offer.currencySymbol}$amount a month, billed yearly';
  }
}

class _FinePrint extends StatelessWidget {
  const _FinePrint({required this.offer});

  final PlanOffer offer;

  @override
  Widget build(BuildContext context) {
    final text =
        offer.isSubscription
            ? [
              if (offer.trialLabel != null)
                'You will not be charged during the ${offer.trialLabel}. '
                    'Cancel before it ends to pay nothing.',
              'Payment is charged to your Google Play account. The '
                  'subscription renews automatically at ${offer.price} per '
                  '${offer.plan == ProPlan.yearly ? 'year' : 'month'} until you '
                  'cancel. Cancel anytime in Google Play > Payments & '
                  'subscriptions.',
            ].join(' ')
            : offer.plan == ProPlan.dayPass
            ? 'One-time payment of ${offer.price} through Google Play. Pro '
                'is unlocked for 24 hours from purchase and then ends by '
                'itself. Nothing renews. Buying again adds another 24 hours.'
            : 'One-time payment of ${offer.price} through Google Play. '
                'No subscription and no renewals.';
    return Text(
      text,
      textAlign: TextAlign.center,
      style: GlowText.caption(size: 11.5, color: GlowColors.mistFaint),
    );
  }
}

class _Links extends StatelessWidget {
  const _Links({
    required this.onRestore,
    required this.onManage,
    required this.onOpenUrl,
  });

  final VoidCallback? onRestore;
  final VoidCallback onManage;
  final ValueChanged<String> onOpenUrl;

  @override
  Widget build(BuildContext context) {
    final config = appConfigService.config.premium;
    Widget link(String text, VoidCallback? onTap) => TextButton(
      onPressed: onTap,
      style: TextButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        minimumSize: const Size(0, 36),
      ),
      child: Text(
        text,
        style: GlowText.caption(size: 12, color: GlowColors.mistMuted),
      ),
    );
    return Wrap(
      alignment: WrapAlignment.center,
      children: [
        link('Restore purchases', onRestore),
        link('Manage subscription', onManage),
        if (config.termsUrl.isNotEmpty)
          link('Terms', () => onOpenUrl(config.termsUrl)),
        if (config.privacyPolicyUrl.isNotEmpty)
          link('Privacy', () => onOpenUrl(config.privacyPolicyUrl)),
      ],
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice({
    required this.icon,
    required this.color,
    required this.text,
    this.action,
    this.onAction,
  });

  final IconData icon;
  final Color color;
  final String text;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      accent: color,
      padding: const EdgeInsets.all(14),
      child: Column(
        children: [
          Row(
            children: [
              Icon(icon, color: color),
              const SizedBox(width: 12),
              Expanded(child: Text(text, style: GlowText.body(size: 13.5))),
            ],
          ),
          if (action != null) ...[
            const SizedBox(height: 12),
            GhostButton(
              label: action!,
              icon: Icons.refresh_rounded,
              color: color,
              height: 44,
              onPressed: onAction,
            ),
          ],
        ],
      ),
    );
  }
}

class _ProActiveView extends StatelessWidget {
  const _ProActiveView({required this.onManage});

  final VoidCallback onManage;

  @override
  Widget build(BuildContext context) {
    final plan = purchaseService.activePlan;
    final planText = switch (plan) {
      ProPlan.lifetime => 'Lifetime Pro. Thank you for your support!',
      ProPlan.yearly => 'Yearly plan · renews through Google Play',
      ProPlan.monthly => 'Monthly plan · renews through Google Play',
      ProPlan.dayPass =>
        purchaseService.passUntil == null
            ? 'Day pass'
            : 'Day pass · until ${formatPassEnd(purchaseService.passUntil!)}',
      null => 'Pro is active on this device.',
    };
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
      children: [
        const _Header(trigger: PaywallTrigger.general),
        const SizedBox(height: 22),
        GlassCard(
          accent: GlowColors.gold,
          glowing: true,
          child: Row(
            children: [
              const IconTile(
                icon: Icons.verified_rounded,
                color: GlowColors.gold,
                filled: true,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("You're Pro", style: GlowText.title(size: 19)),
                    const SizedBox(height: 2),
                    Text(planText, style: GlowText.caption(size: 13)),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        const _BenefitList(),
        if (plan == ProPlan.monthly || plan == ProPlan.yearly) ...[
          const SizedBox(height: 18),
          GhostButton(
            label: 'Manage subscription',
            icon: Icons.settings_rounded,
            color: GlowColors.gold,
            onPressed: onManage,
          ),
        ],
      ],
    );
  }
}
