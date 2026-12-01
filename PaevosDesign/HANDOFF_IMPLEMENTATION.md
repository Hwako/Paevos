# November 27 SwiftUI handoff implementation

The current native entry point is `PaevosApp` → `PremiumExperience`, with `OnboardingView` for setup. The selected forest handoff remains the authority in `DESIGN_SPEC.md`.

## Implemented

- Shared system-font, color, surface, spacing, and shape roles in `HandoffDesign.swift`; four-tab capsule and separate Ask island.
- Home: recorded cash, touch-selectable balance history, account cards with supplied bank marks, manual account detail/edit, persistent reorder, Afford it, bills, and review empty state.
- Activity: spending bars, weekly comparison, category ring, display-only Top places, search/filter, transaction creation/detail/deletion.
- Budget: month calendar and daily guide, category limits, compact editing, custom categories, transaction categories without limits.
- Goals: savings ring, next milestone, goal contribution/edit/delete confirmation, manual payoff creation/detail/edit/delete.
- Ask: open At a glance layout, contextual values, suggested questions, local composer, explicit service-unavailable state.
- Settings: profile, connections, membership, display, notifications, security, manual-record export, support and legal availability states.
- Onboarding: splash, welcome, four animated native tours, email account access/verification state, name, goals/help, pay/income, account types, check-in, actual notification permission, biometric availability explanation, vertical Base/Pro plan preview, connection availability, setup/review/ready.

## Data boundaries

Existing `premiumGoals`, `premiumBudgets`, and `manualTransactions` device storage is preserved. Existing cloud goals and budgets retain their Supabase paths. New manual account, bill, payoff, history, and signed-in transaction records use a separate per-user archive; signing in never silently merges device records. Bank marks identify institutions only; manual balances are explicitly labeled.

Debug launch arguments `--handoff-fixtures` and `--handoff-tab=0` through `4` provide memory-only example data. `--handoff-onboarding=0` through `22` selects setup screens without resetting completion or simulator data. Example data is labeled and cannot write to the existing goal/budget/transaction stores. Release builds do not enable these launch overrides.

## Verification

- Xcode BuildProject passed with no errors during the fidelity correction, including the exclusive weekly date-boundary fix and custom screen implementations.
- Simulator build and launch succeeded on iPhone 17e / iOS 26.3.
- Simulator screenshot comparison covers the five main tabs and onboarding welcome; refinements include navigation background, example badge, category ring, budget calendar, typography, and goal milestone presentation.
- Isolated Swift checks passed for manual-record persistence, two-user separation, signed-out separation, and preservation of unreadable stored data. The check used a unique temporary defaults suite and removed it afterward.
- Existing Supabase user isolation, token refresh, and real network failure paths were not exercised by those local storage checks.

## Remaining integration and verification limits

This is not a claim of pixel-perfect equivalence or production readiness. The available simulator is too old for Xcode device interaction (requires iOS 27); screenshots can be captured, but automated touch/drag, keyboard, VoiceOver, and all detail-sheet interactions have not been verified. Full light-mode and accessibility-size comparison remains outstanding.

The screenshot-fidelity correction replaces system-style forms and cards with the supplied composition: exact split-currency roles, full-bleed cash history, textured account cards, stroked navigation glyphs, grouped budget categories, segmented savings arc, milestone badge, and timeline. The first correction captures render all navigation glyphs on all five tabs. Measured vertical discrepancies led to explicit currency line heights, a shorter Goals container, tighter timeline rows, and corrected Budget calendar spacing. The weekly comparison now excludes the ending boundary of the previous week so Sunday transactions are not counted twice. Final recapture results are recorded below.

Live Plaid linking/sync, StoreKit or RevenueCat checkout/restore, the assistant service, biometric app locking, cloud account deletion, support destinations, and legal documents are not configured here. Their screens state this honestly. No bank connection, purchase, biometric enrollment, or assistant answer is simulated as real. Email uses the existing password-based Supabase flow; phone/social auth and code-based verification are not fabricated. Payoff dates and deposit forecasts are omitted when reliable inputs are absent.

Manual records, empty states, and service-unavailable states necessarily differ from populated design screenshots. Text entry, date selection, and pickers remain native controls inside custom handoff surfaces. Onboarding tours are native illustrative simulations rather than full copies of every reference interaction. Detail sheets and all onboarding states still require a complete visual and interaction acceptance pass.

## Screenshot fidelity correction evidence

The correction pass was run at 390-point width on iPhone 17e / iOS 26.3. Home account-card top measured 446 points against the reference 447, Afford it top 668 against 669, and navigation top 754 against 754. Activity now shows $336 this week, $268 last week, and a $68 increase using the supplied development transactions. Goals uses the reference arc, milestone, and vertical timeline, with Add a goal visible above navigation. Budget calendar spacing and day shapes were tightened after simulator comparison. Ask uses explicit headline line heights and the smaller reference eyebrow labels.

Additional captures cover welcome, all four tours, goal and help choices, and the plan preview. These are visual checks, not a claim that every secondary sheet or touch interaction has passed acceptance. Onboarding Ask has its own editorial preview, as shown in its supplied screenshot. Topic icons and labels are separate to prevent glyph fallback from distorting chip layout. The installed simulator renders supplied emoji as missing-glyph boxes even with an explicit emoji font, so semantic multicolor SF Symbols are used for those chips; this is a known difference from the reference.

Final Xcode build: `BuildProject-Log-20261127-104521.txt`, successful with no errors. Final screenshot artifacts are `/tmp/paevos-final-home.png`, `/tmp/paevos-final-ask.png`, `/tmp/paevos-final-tour5.png`, `/tmp/paevos-verified-activity.png`, `/tmp/paevos-verified-budget.png`, and `/tmp/paevos-verified-goals.png`. Remaining measured difference: Home currency group is approximately 10 points wider than the supplied reference; secondary detail-sheet visual acceptance and interactions remain outstanding. Main navigation glyphs and labels render completely in these captures.
