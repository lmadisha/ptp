# ADR-0020: PTP is free, with an optional StoreKit 2 tip jar

- **Status:** Proposed
- **Date:** 2026-12-03

## Context
Plan task 3.2 left pricing open. The owner chose "free + tip jar" on 2026-12-03 (#134). A paid app or a subscription would put protection behind a payment, and PTP's value depends on people actually running it. ADR-0002 already assigns payments to Apple (StoreKit) and rules out a PTP server. App Review Guideline 3.1.1 requires in-app tips to use In-App Purchase, and lets tips unlock nothing.

## Decision
- The app is free on the App Store. Every feature is available without paying.
- The iPhone Settings screen has a "Support PTP" section with three **consumable** In-App Purchases: `com.lmadisha.ptp.tip.small`, `com.lmadisha.ptp.tip.medium` and `com.lmadisha.ptp.tip.large`. Prices are set in App Store Connect, not in code.
- StoreKit 2 only: `Product.products(for:)`, `purchase()`, check the `VerificationResult`, then `finish()`. StoreKit talks to Apple's App Store; PTP adds no network code, so hard rule 1 holds.
- A tip unlocks nothing. PTP stores no receipt, purchase history or tip state; after a purchase it shows a thank-you until the screen closes.
- If the products fail to load (no network, not set up), the section is hidden. Nothing on the watch.
- `PTPApp/Tips.storekit` is a local StoreKit configuration for Simulator testing only.

## Consequences
- No revenue is guaranteed; tips may not cover the developer account fee.
- The App Privacy answers gain a Purchases note: Apple processes the purchase, and the developer sees only aggregate sales in App Store Connect. The label stays "Data Not Collected" because PTP collects nothing itself; recheck this before submission.
- The three products must be created in App Store Connect by the owner before release.
- Revisit if a paid tier is needed (for example the MDM business tier in ADR-0002), or if Apple changes its tipping rules.
