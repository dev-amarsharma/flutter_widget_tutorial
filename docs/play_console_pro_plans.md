# Pro plans: Play Console setup

Package: `digimonk.flutter.tutorial` (the `applicationId` in
`android/app/build.gradle.kts`).

**Pro** unlocks the advanced tracks, removes all ads (banner and
full-screen) and gives instant quiz revives without a video. It is sold four
ways. The product IDs must match `premium` in `assets/app_config.json`
exactly.

| Plan | Play Console type | Product ID | Base plan / offer |
|------|-------------------|------------|-------------------|
| Monthly | Subscription | `pro_monthly` | `monthly`, auto-renewing, 1 month (P1M) |
| Yearly | Subscription | `pro_yearly` | `yearly`, auto-renewing, 1 year (P1Y), offer `free-trial-7d` |
| Day pass (24 h) | One-time product, consumed by the app | `pro_day_pass` | — |
| Lifetime | One-time product | `pro_lifetime` | — |

**Fast setup:** `docs/play_console_products.json` holds all four products as
Google Play Developer API request bodies (listings, base plans, prices and
the 7-day yearly trial). Its `_notes` list the endpoints.

## Suggested prices

These are suggestions only. Change them in Play Console as you like; the app
always shows the price Google Play returns, in the user's currency.

| Plan | India | US |
|------|-------|----|
| Day pass | ₹29 | $0.99 |
| Monthly | ₹199 | $2.99 |
| Yearly | ₹1,499 | $19.99 (about 37% less than 12 × monthly in INR) |
| Lifetime | ₹2,999 | $39.99 |

## What is free

From `premium` in `assets/app_config.json`:

- `freeTrackIds`: **Dart Foundations**, **Flutter Basics**, **Layouts & Lists**
  and **Forms & Navigation** (the four beginner tracks, 45 lessons) are
  completely free.
- `freePreviewLessonsPerTrack: 1`: the first lesson of each of the other
  seven tracks (Async, APIs & Storage, State Management, Responsive UI & Motion,
  Architecture & Platform, Firebase, Test, Optimise & Ship, Projects) is
  free. Their other lessons are Pro (35 lessons today).
- A locked lesson shows its title and first section ("Why it matters"),
  then a gold "Keep reading with Pro" card.
- The older reference catalog (lessons not in `topics_manifest.json`) stays
  free.
- Lesson order applies to everyone: a lesson opens only after the
  prerequisites listed in `topics_manifest.json` are finished. Pro does not
  skip it.

## 1. Subscriptions

1. Play Console → the app → **Monetize with Play → Products →
   Subscriptions** → **Create subscription**.
2. Product ID `pro_monthly`, name "Flutter Pro Monthly". **Add base plan**:
   ID `monthly`, **Auto-renewing**, billing period **1 month**, set prices,
   **Activate**.
3. Product ID `pro_yearly`, name "Flutter Pro Yearly". Base plan `yearly`,
   billing period **1 year**, **Activate**.
4. Free trial: open the `yearly` base plan → **Add offer** → ID
   `free-trial-7d`, eligibility **New customer acquisition**, one **Free
   trial** phase of **7 days** → **Activate**. The paywall finds the offer
   and shows "Start 7-day free trial". Google Play returns the offer only to
   eligible users, so returning users see the normal price.

Switching between monthly and yearly replaces the current subscription
(`ReplacementMode.withTimeProration`), so nobody pays for two plans.

## 2. Lifetime

**Monetize with Play → Products → In-app products → Create product**:
`pro_lifetime`, "Flutter Pro Lifetime", set a price, **Activate**.

## 3. Day pass

Subscriptions are at least one week long, so the 24-hour plan is a normal
one-time product: `pro_day_pass`, "Flutter Pro Day Pass", **Activate**.

How the app handles it:

- When Google Play reports the purchase, the app saves "Pro until
  purchase time + 24 h" on the device and **only then** consumes the
  purchase. Consuming makes it buyable again and also acknowledges it.
- Buying again while a pass is running adds another 24 hours.
- If the app closes between payment and consumption, the next start (or
  resume) finds the unconsumed pass, grants it and consumes it.
- The same purchase is never counted twice.
- The length comes from `dayPassHours`.
- Because the pass is consumed, it is not restored on another device or
  after a reinstall.

## 4. Entitlements

- Purchases are cached on the device so Pro works offline.
- They are re-checked with Google Play at start and every time the app
  returns to the foreground. An expired, cancelled or refunded subscription
  stops granting Pro.
- Subscriptions and lifetime purchases are acknowledged, otherwise Google
  refunds them after 3 days.
- Closing the Google Play sheet makes the paywall button usable again. If no
  result arrives, the button re-enables 3 seconds after the app resumes.
- **Restore purchases** is on the paywall and in Settings. **Manage
  subscription** opens Google Play's subscription page for this package.
- Set `privacyPolicyUrl` and `termsUrl` in `app_config.json` to show those
  links on the paywall. Google Play requires a privacy policy for apps that
  sell subscriptions.

## 5. Testing

Real purchases only work in a build installed from Google Play.

1. Upload a release build to an **internal testing** track.
2. Add your Google account under **Setup → License testing** (test cards,
   nothing is charged; test subscriptions renew every few minutes).
3. Install the app from the internal-testing link.
4. Check each plan, cancelling the sheet, restoring, and the day pass running
   out.
