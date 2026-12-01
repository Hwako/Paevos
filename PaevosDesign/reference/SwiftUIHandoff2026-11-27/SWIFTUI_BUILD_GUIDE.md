# Paevos SwiftUI build guide

## Objective

Implement the included approved app and onboarding **in the actual Paevos iOS project**, as native SwiftUI views and interactions. Treat the screenshots as visual references and the included HTML/CSS/JS as the executable specification for layout and behavior. Reproduce the chosen design at iPhone scale; don't substitute the older green-heavy native screens, a simplified placeholder shell, static image screens, or a localhost web preview.

The current working tree and Supabase work may be uncommitted. Inspect `AGENTS.md`, `git status`, the current Xcode target, and existing models before making changes. Do not replace or delete user data. Several design iterations exist; the `green-directions` folder with `direction=forest` is the selected main-app reference. Use the onboarding files in this package, and the notes below, when older copies disagree.

## Visual system

- Match the dark reference: black screen backgrounds, off-white primary text, neutral gray secondary text, thin subdued borders, and no neon, bloom, or decorative glow. Use a deep forest surface for the Afford it entry and relevant positive result treatment; keep it selective. Bank, institution, and merchant logos retain their authentic colors.
- Use the existing app font/assets where appropriate; inspect `base.css` and `premium.css` for exact font declarations, type scale, padding, corner radii, and component states. The screenshots contain the exact device composition. Define shared SwiftUI tokens rather than scattering values through views.
- Keep the split bottom navigation: Home, Activity, Budget, Goals in one capsule, and a separate smaller circular Ask control. Preserve the demo's tab order, labels, spacing, selection states, and safe-area behavior.
- Account cards are dark neutral, including when selected. Do not introduce green-tinted screen backgrounds. Use actual brand marks when available; retain their colors.
- The app screenshots show illustrative numbers. In production derive all numbers, dates, transactions, bills and charts from actual user data; use considered empty, loading, offline and error states when there is no data. Do not display fake balances as live data.

## Onboarding

Use the ordered images in `screenshots/onboarding`, along with `onboarding.js` and `style.css`, to implement the actual sequence and the back/skip states. It includes splash, welcome with animated graph and numbers, four short Look Inside tours, sign-up method/contact/code, name, goals and preferences, pay rhythm/income, accounts, check-in time, notifications, Face ID, the vertical two-tier paywall, bank connection, build/review, and final ready screen. The Look Inside screens should show quick moving simulations of the relevant app interactions, not static placeholder cards. Keep motion restrained and provide a Reduce Motion alternative.

The paywall remains vertical and retains the approved personality treatment. Base is $5.99/month or $49.99/year and supports up to 3 bank connections. Pro is $9.99/month or $79.99/year, supports more connections, and adds deeper debt planning, investments, and longer history. The exact Pro connection limit was not decided; do not invent a number. There is no free tier. Display actual App Store product prices and terms once RevenueCat/StoreKit products are configured; don't claim a purchase has happened in a preview.

The review screen between account setup and Home should use the same review visual language as Home, and only present transactions that actually need review. Do not imply a connection, notification permission, biometric enrollment, or purchase succeeded unless it really did.

## App screens and behavior

**Home:** reproduce the header/date, centered total cash and interactive balance line, horizontally scrollable account cards, reorder action, Afford it forest row, upcoming bills and review row. The line chart responds to touch and drag, not hover; expose useful accessibility labels and selected values. Account order is user-controlled and persists. Account details use the approved dark neutral presentation. Do not present inferred bank data as verified balances.

**Activity:** reproduce the spent-so-far hero, daily bars, breakdown, display-only Top places, transaction filters and search. The sleek Add transaction action sits below the horizontal filter pills, not next to search. Transaction rows show merchant artwork when available and a clean fallback otherwise. Top places must not react to taps. If a transaction's category is uncertain, let the user review it.

**Budget:** retain the month / left-to-spend overview and calendar, category list, then a restrained Add category control. A category opens the compact editor rather than a full-screen page. Built-in categories are Groceries, Dining & coffee, Transport, Shopping, Entertainment, Health, Personal care and Other; each has a line icon. Custom categories use one or two initials. Only show categories with transactions, a configured budget, or explicitly enabled by the user. Bills are separate from budgets. Settings is available from Home, not the Budget header.

**Goals:** reproduce the savings ring, Saving and Paying down sections with their totals and naturally integrated inline Add goal / Add payoff actions. Use understated goal iconography. Goal details show progress and the amount field; the Add action belongs beside the field, with quieter Edit and Delete text actions instead of three stacked pills. Delete needs confirmation. A payoff can eventually track eligible connected liabilities; do not invent a payoff date when inputs don't support one.

**Ask:** use the first open "At a glance" direction, preserving the normal frame and navigation. Show the headline, a few understated contextual values, and suggested questions with an integrated composer. Avoid big nested cards or new chrome. If no assistant service is connected, make that state clear rather than returning simulated answers as real financial advice.

**Afford it and Bills:** each opens in an approximately three-quarter-height presentation, with access to larger content as needed. Bills should be clean, minimal, easy to scan; keep its existing information, not oversized add buttons. Build all calculations from current reliable data and explicitly handle unavailable data.

**Settings:** reproduce the finished settings design rather than an incomplete menu. Implement only controls actually supported by the backend/device; user profile, connections, membership, security, privacy, notifications, help, export and account deletion must have honest states and real service behavior before launch.

## Backend and security boundaries

The existing Supabase project has initial `savings_goals` and `budget_categories` tables; inspect the project and migration in the actual repository before changing schema. Use authenticated user sessions and verified row-level access controls. Test at least two isolated users, unauthenticated access, token refresh, failure and account switching. Preserve existing local goals/budgets; don't silently merge or discard them. Avoid storing financial secrets in the client.

Plaid's transaction response may include `merchant_name` and `logo_url`; show a trusted available logo with a safe fallback. Bank connection, item/token handling, transactions, liability sync and webhook verification require authenticated server-side code. The existing local Plaid sandbox server is not production-ready. RevenueCat entitlements and webhook processing must be enforced server-side; do not grant access based solely on client state.

## Validation and completion

1. Implement and build the real Xcode target. Use the existing iOS simulator; don't replace user files or erase simulator data.
2. Compare native screenshots against the corresponding PNGs at the same device width, once with illustrative development-only fixtures and once with empty/real data. Development fixtures must be clearly distinguished from real user data and must never ship as account balances.
3. Test tab navigation, touch/drag chart, account reorder, 3/4 sheets, budget edit/add category, goals add/edit/delete, bills, review, search, Ask, onboarding back/skip, and both paywall selections. Check safe areas, scrolling, keyboard, dark/light mode, Dynamic Type and VoiceOver.
4. Test data persistence and user isolation independently of visual matching; test signed-out, signed-in, offline and failed-network cases. Test Plaid and RevenueCat only in appropriate sandbox environments.
5. Report any missing screens, interactions or backend paths honestly. A successful build, a static mockup, or a simulator displaying empty placeholders is not proof of an exact visual or functional match.
