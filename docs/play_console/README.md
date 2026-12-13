# Play Console product catalogue

Everything Javagorithms sells on Google Play (package `digimonk.dsa.tutorial`). The IDs match
`premium` in `assets/app_config.json`. **IDs can never be renamed or reused once created**, so
they stay as they are (`pro_*`, `remove_ads`) even though the app is now called Javagorithms.

| File | What it creates | Where in Play Console |
| --- | --- | --- |
| `subscriptions.json` | Pro Monthly and Pro Yearly (with a 7-day free trial on yearly) | Monetize with Play › Products › Subscriptions |
| `onetime_products.json` | Pro Lifetime, Pro Day Pass, Remove Ads | Monetize with Play › Products › In-app products |

The same products as Google Play Developer API request bodies (with endpoints, INR and USD
prices) are in `docs/play_console_products.json`. Step-by-step console instructions are in
`docs/play_console_pro_plans.md`.

## What Pro unlocks

All 13 tracks (the first four are free), the code playground, no ads and instant quiz revives.

## Prices (suggested; Play converts the base price per country)

| Product | ID | Type | India | US |
| --- | --- | --- | --- | --- |
| Pro Monthly | `pro_monthly` (base plan `monthly`) | Subscription, 1 month | INR 199 | USD 2.99 |
| Pro Yearly | `pro_yearly` (base plan `yearly`) | Subscription, 1 year, 7-day free trial | INR 1,499 | USD 19.99 |
| Pro Lifetime | `pro_lifetime` | One-time, permanent | INR 2,999 | USD 39.99 |
| Pro Day Pass | `pro_day_pass` | One-time, consumed by the app | INR 29 | USD 0.99 |
| Remove Ads | `remove_ads` | One-time, permanent | INR 149 | USD 1.99 |

The app shows whatever price Play returns, so prices can be changed in Play Console at any time.

## Notes

- **Consumable vs. permanent:** Play has no such setting on the product. The app consumes
  `pro_day_pass` after granting 24 hours of Pro (`dayPassHours`), so it can be bought again;
  buying during an active pass adds 24 hours. `pro_lifetime` and `remove_ads` are never consumed,
  so they are restored on reinstall. Keep `multiQuantity` off.
- **Why the day pass is not a subscription:** Google Play subscriptions are at least one week long.
- **Remove Ads** only removes ads; it does not unlock Pro. Pro already includes no ads.
- **Free trial:** the paywall finds the `free-trial-7d` offer by itself and shows "Start 7-day free
  trial". Play only returns offers the signed-in user is eligible for.
- **Before products can be created** the app needs a merchant account and an uploaded build that
  includes the Play Billing library (any testing track is enough).
- **Testing:** add tester Gmail accounts under Settings › License testing; they are never charged.
