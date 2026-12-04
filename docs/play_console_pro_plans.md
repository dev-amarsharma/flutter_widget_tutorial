# Pro plans: Play Console setup

The app sells **Pro**, which unlocks the advanced tracks, removes ads, gives
instant quiz revives and opens the code playground. Pro is offered four
ways. The product IDs below must match `premium` in
`assets/app_config.json` exactly.

| Plan | Play Console type | Product ID | Base plan |
|------|-------------------|------------|-----------|
| Monthly | Subscription | `pro_monthly` | auto-renewing, billing period 1 month |
| Yearly | Subscription | `pro_yearly` | auto-renewing, billing period 1 year |
| Lifetime | One-time product (in-app) | `pro_lifetime` | — |
| Day pass (24 h) | One-time product (in-app), consumed by the app | `pro_day_pass` | — |

**Fast setup:** `docs/play_console_products.json` holds every product as a
Google Play Developer API request body (listings, base plans, prices,
the 7-day yearly trial). Paste it to an automation agent or use it with the
API directly. Its `_notes` list the endpoints.

The older `remove_ads` one-time product keeps working for people who bought
it (it removes ads only, it does not unlock Pro). See
`play_console_remove_ads_iap.md`.

Package: `digimonk.compose.tutorial`

## 1. Subscriptions (monthly and yearly)

1. Play Console → your app → **Monetize with Play → Products → Subscriptions**
   → **Create subscription**.
2. Product ID `pro_monthly`, name "Pro Monthly". Save.
3. **Add base plan** → ID e.g. `monthly`, type **Auto-renewing**, billing
   period **1 month**, set prices, **Activate**.
4. Repeat for `pro_yearly` ("Pro Yearly", billing period **1 year**).
5. Optional free trial (recommended on yearly): open the yearly base plan →
   **Add offer** → eligibility **New customer acquisition** → phase
   **Free trial**, e.g. 7 days → **Activate**.
   The paywall detects the offer automatically and shows
   "Start 7-day free trial". Google Play only returns offers the signed-in
   user is eligible for, so returning users see the normal price.

## 2. Lifetime (one-time product)

1. **Monetize with Play → Products → In-app products → Create product**.
2. Product ID `pro_lifetime`, name "Pro Lifetime", set a price, **Activate**.

## 2b. Day pass (one-time product)

Google Play subscriptions are at least one week long, so the "try it for a
day" plan is a one-time product:

1. **Monetize with Play → Products → In-app products → Create product**.
2. Product ID `pro_day_pass`, name "Pro Day Pass", a low price (e.g. ₹29),
   **Activate**.

The app consumes the purchase after recording 24 hours of Pro on the
device, so the user can buy it again; buying during an active pass adds 24
hours. The length comes from `dayPassHours` in `app_config.json`. Because it
is consumed, a day pass is not restored after reinstalling the app or on
another device.

## 3. Pricing guidance

Prices are set only in Play Console; the app shows whatever Play returns, in
the user's currency. A common shape is yearly ≈ 6–8 × monthly, and
lifetime ≈ 1.5–2.5 × yearly. The paywall shows "SAVE n%" on the yearly plan
when it is at least 5% cheaper than 12 monthly payments.

## 4. Testing

1. **Setup → License testing**: add the Google accounts you test with. Their
   purchases are free, and test subscriptions renew every few minutes, so
   you can watch renewals and expiry.
2. Upload a build to an internal testing track and install it from Play.
   Google Play Billing only works for an app that exists in Play Console
   with the same package name and a version that includes billing.
3. Check: buy each plan, restore on a second device, cancel a test
   subscription and reopen the app — Pro should switch off after it expires.

## 5. How the app decides who has Pro

- `lib/services/purchase_service.dart` asks Google Play for the user's
  current purchases at start-up and whenever the app returns to the
  foreground. Expired, cancelled-and-ended or refunded subscriptions are not
  returned, so Pro turns off by itself. Purchases are acknowledged
  (required within 3 days or Google refunds them).
- The result is cached on the device, so Pro keeps working offline.
- Switching between monthly and yearly replaces the old subscription
  (prorated) instead of creating a second one.

**Recommended before scale:** verify purchase tokens on a server with the
Google Play Developer API and Real-time developer notifications. The app
currently trusts Google Play's on-device answer, which is fine to launch but
can be bypassed on rooted devices.

## 6. Choosing what is locked

Edit `premium` in `assets/app_config.json`:

| Key | Meaning |
|-----|---------|
| `enabled` | `false` turns all locks and Pro screens off |
| `freeTrackIds` | Tracks everyone can study (IDs from `topics_manifest.json`) |
| `freePreviewLessonsPerTrack` | First lessons of each Pro track that stay free |
| `lockCodePlayground` | Whether the code playground needs Pro |
| `dayPassProductId`, `dayPassHours` | The day pass product and how long it lasts |
| `privacyPolicyUrl`, `termsUrl` | Shown as links on the paywall when set |

Locked lessons still show their title and overview as a free preview, then
ask the user to unlock.

Separately, every lesson opens only after its `prerequisites` (in
`topics_manifest.json`) are finished, for free and Pro users alike. Lesson of
the Day, the daily challenge and track quizzes only use lessons the user can
open.
