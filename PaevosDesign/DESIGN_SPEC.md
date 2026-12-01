# Current design authority — SwiftUI handoff, November 27, 2026

The user confirmed that **Paevos-SwiftUI-Design-Handoff.zip replaces Final v13 as the design authority**. All new UI work must follow this handoff. Earlier specifications and references below are historical; they do not override this handoff.

## Required references

- [Handoff README](reference/SwiftUIHandoff2026-11-27/README.md)
- [SwiftUI build guide](reference/SwiftUIHandoff2026-11-27/SWIFTUI_BUILD_GUIDE.md): implementation, interaction, data integrity, and validation requirements.
- [App screenshots](reference/SwiftUIHandoff2026-11-27/screenshots/app/)
- [Onboarding screenshots](reference/SwiftUIHandoff2026-11-27/screenshots/onboarding/)
- [Interactive app source](reference/SwiftUIHandoff2026-11-27/reference-source/paevos-connected/green-directions/): selected parameters are `direction=forest&dark=accent&theme=dark&idea=glance`.
- [Interactive onboarding source](reference/SwiftUIHandoff2026-11-27/reference-source/revolut-onboarding/)

## Governing direction

Use black backgrounds, neutral dark account cards, off-white text, and selective deep forest surfaces. Preserve authentic logo colors. Navigation uses a Home / Activity / Budget / Goals capsule plus a separate smaller circular Ask control. Ask uses the open “At a glance” design. This replaces Final v13's single white four-icon pill.

Derive shared SwiftUI tokens and reusable components from the supplied styles and screenshots; do not hardcode design values in feature views. Preserve existing work and user data. Reference balances and other illustrative values are development fixtures, never live user data. Follow the build guide for honest backend, permission, and purchase states.

After changing a screen, build the actual target, run it in the simulator, and compare against the corresponding handoff screenshot at the same device width. Follow the build guide's interaction, accessibility, persistence, and user-isolation validation requirements. Importing this reference does not mean the native implementation is complete.

---

## Historical specifications (superseded)

The following text is preserved for context. Statements of authority in this historical section applied before the November 27 handoff and are no longer current.

> **Final v13 is the current design authority.** Read [v13 README](FinalV13/README.md) and [screen references](FinalV13/images/). Navigation uses one white 300 × 58 pill with four accessible icons and an active dot. This replaces the split navigation and scroll-collapse behavior.

> **Previous v10 handoff.** Read [v10 README](FinalV10/README.md) and [screen references](FinalV10/images/) before changing screens. These supersede conflicting older appearance and navigation rules below.

> **Ask and navigation update:** The latest [Ask and navigation handoff](AskAndNavigation/README.md) and [images](AskAndNavigation/images/) govern Ask and the shared navigation on all tabs. This supersedes their earlier mockups.

> **Goals update, November 19, 2026:** Goals, detail, edit, and new-goal screens follow [the Goals handoff](Goals/redlines/) and [screenshots](Goals/screenshots/). The requested navigation override is a Home / Activity / Goals pill with a separate Ask Paevos island beside it.

> **Mint Premier v5 supersedes the older design below.** For the Activity tab (Insights, Budgets, and Transactions), use [the v5 specification](MintPremierV5/SPEC.md), [tokens](MintPremierV5/tokens.json), and [reference screenshots](MintPremierV5/screenshots/). Source: PaevosApp_MintPremier_v5.zip, delivered November 19, 2026. The older spec is retained for historical context.

# Paevos Design Spec (After v2)

Source of truth for the Home, Money health, Spending, Advisor and Plan screens.
The HTML files in `reference/` are web mockups of the same screens. When this
spec and a mockup disagree, this spec wins. Build in SwiftUI for iOS 26.

## Non-negotiables

1. Flat background `bg` on every screen. No gradients, glows, blobs or landscape shapes.
2. One dark hero block per screen, max. It holds the one number that matters.
3. Color carries meaning only: good / warn / bad for scores and verdicts, teal for the selected item. Everything else is ink, grays and white.
4. Icons are monochrome SF Symbols (or the stroke icons in the mockups). No sparkle icon anywhere. The advisor uses the Paevos coin-stack mark.
5. Money: dollars large, cents at 0.375x size in a dimmer color. Always tabular digits.
6. Labels are sentence case. No ALL CAPS eyebrow labels (the only uppercase is FAIR inside the health ring).
7. Glass only on the tab bar. Cards are opaque white.
8. No cards inside cards.

## Color tokens

| Token | Hex | Use |
|---|---|---|
| bg | #F2F1EC | Screen background |
| surface | #FFFFFF | Cards |
| surfaceBorder | #102A30 at 6% | 1pt card border |
| control | #E6E5DF | Icon buttons, segmented control track |
| divider | #EEEDE8 | Row dividers, bar tracks |
| ringTrack | #E3E2DC | Health ring track |
| ink | #102A30 | Primary text, selected tab icon |
| secondary | #56676B | Secondary text |
| tertiary | #8A9799 | Cents on light, "/100", tiny meta |
| iconMuted | #6B7A7E | Unselected tab icons |
| hero | #0E2F31 | Hero blocks, primary dark buttons |
| heroSecondary | #9FBDB6 | Labels and captions on hero |
| heroCents | #6F8F88 | Cents on hero |
| heroBody | #D7E6E2 | Body text on hero |
| teal | #087E8B | Selected bar, goal rings |
| deepTeal | #075B63 | Links |
| seafoam | #53C6A2 | Accent on hero only (today segment, chart line, "Biggest lever" label) |
| good | #168A61 (text #0E6B4A) | Score >= 70 |
| warn | #C98A1E (text #8A6212) | Score 40 to 69 |
| bad | #D95C4F (text #A8392D) | Score < 40 |
| account1..4 | #1E4A4F, #163E43, #113438, #0E2F31 | Account stack, back to front |

## Type (SF Pro, `.monospacedDigit()` on every number)

| Style | Size / weight | Tracking | Use |
|---|---|---|---|
| heroNumber | 80 / semibold | -4.4 | Home "safe to spend" |
| bigNumber | 52 to 56 / semibold | -2.7 | Spending total, Plan amount |
| ringNumber | 52 / semibold | -2 | Health ring |
| cents | 0.375 x number size / semibold | 0 | Cents next to big numbers |
| screenTitle | 26 / bold | -0.8 | "Spending", "Plan", "Morning, Hamza" |
| advisorHeadline | 30 / bold | -1.05 | Advisor brief |
| section | 18 / bold | -0.36 | "Accounts", "Where it went", "Priorities" |
| rowTitle | 15 / semibold | 0 | List row titles |
| body | 16 / medium | 0 | Paragraphs |
| caption | 13 to 14 / medium | 0 | Secondary lines |
| micro | 11 to 12 / medium | 0 | Chart axis, legend, strip labels |

## Shape and spacing

- Screen side margin: 16 for cards, 20 for headers and section titles.
- Top of content: 60pt below the top of the screen (under the status bar).
- Radii: hero 26, cards 22, account rows 18, quick action circles 52pt diameter, buttons capsule.
- Card padding 16. Hero padding 20 vertical, 22 horizontal (Home) or 20 all round.
- Gap between header and hero 16, between sections 20, section title to card 10.
- List rows: 52 to 64pt tall, 1pt `divider` between rows, none above the first.
- Touch targets at least 44pt.

## Tab bar

- Floating capsule, 300 x 60pt, centered, 26pt above the bottom edge.
- `.glassEffect(.regular, in: .capsule)` (see `swiftui` skill). 5 equal slots, icon only, 22pt icons.
- Order: Home, Spending, Ask Paevos (coin mark), Plan, More.
- Selected: icon `ink`, 50pt capsule behind it filled `ink` at 8%. Unselected: `iconMuted`.
- Coin mark is gray when unselected, full brand colors when Advisor is selected.
- Every item needs an accessibility label.
- Option: use the native iOS 26 `TabView` instead and accept its default look. Custom is only worth it for the icon-only capsule.

## Motion

- Screen entrance: each block fades in and rises 8pt, 0.5s spring, staggered 0.05s.
- Home hero number counts 0 to value over 0.9s, ease out. Use `.contentTransition(.numericText(value:))`.
- Rings draw from 0 over 1.2s. Bars grow from the left over 0.8s.
- Spending chart line draws over 1.2s.
- Press: scale 0.95 to 0.97 with a quick spring.
- Haptics: `.sensoryFeedback(.selection, trigger:)` on segmented controls, row expands and tab changes.
- Advisor status dot pulses opacity 1 to 0.35 every 2.4s. Nothing else loops.

## Screens

### Home
1. Header: date (13 medium, secondary), "Morning, Hamza" (screenTitle). Right: 40pt circle bell button on `control`.
2. Hero (hero color, radius 26): "Safe to spend today" (14, heroSecondary). $83 heroNumber with cents. "Bills and a buffer are already set aside." (14, heroSecondary). 5-segment strip, 4pt tall, 4pt gaps: first segment seafoam, rest white at 14%. Under it "Today" left, "Payday Monday" right (12, heroSecondary).
3. Quick actions: 4 equal columns. 52pt white circles with 1pt border, 20pt icon, label 12 medium below. Afford it?, Bills, Goals, Health. Health shows a mini ring (warn color) with "41" inside instead of an icon and opens Money health.
4. Bill card (white): 40pt date tile (bg color, "FRI" 9 bold coral #B4492F, "6" 16 bold), "Car insurance" + "Last paid $142 on Oct 6", amount right. Footer row with divider: "3 bills before payday" (deepTeal) left, "Missing a bill?" (secondary) right.
5. "Accounts" section title, total right with dim cents. Account stack: 46pt rows overlapping by 6pt, colors account1..4 back to front, top corners rounded 18, last one fully rounded. Each row: 2-letter monogram (12 bold, heroSecondary), account name, balance with dim cents. No bank logos.

### Money health (pushed from Home)
1. Nav: back chevron, centered "Money health" (16 semibold).
2. 168pt ring, 12pt stroke, warn color, ringTrack behind. "41" ringNumber, "FAIR" 13 semibold warn text. Below: "Out of 100 · up 3 since last week" (14, secondary).
3. White card, 4 factor rows, tap to expand one at a time: name (rowTitle) + score in tone text color + "/100" tertiary, 5pt bar in tone color on divider track, expanded shows a one-line reason (13, #3F5054).
   - Bills on time 90 (good), Spending pace 40 (warn), Saving 12 (bad), Debt 22 (bad). Saving open by default.
4. Hero card "Biggest lever" (13 semibold seafoam), message (16 medium), "Set it up" capsule button on bg color with hero text.
The score must come from a real, explainable formula. These values are sample data.

### Spending
1. Title "Spending" + segmented control Week / Month / Year (control track, white selected pill).
2. Hero: "Spent in November", $1,968 bigNumber with cents, "$126 less than October by this day" (14 semibold seafoam, down-right arrow). Line chart 96pt tall: this month solid seafoam 2.5pt with an end dot, October dashed white at 28%. Axis labels Nov 1 / Nov 30, legend in the middle.
3. "Where it went" section + "Tap for details" (13 secondary). White card of category rows: name, percent (tertiary), amount; 4pt bar scaled to the largest category; selected row bar teal, others #9DB3AE; expanded row shows a note and an optional "Review" link.

### Advisor
1. Pulsing good dot + "Paevos is watching 4 accounts" (13 secondary).
2. Headline "You're steady, but the next five days matter." (advisorHeadline), paragraph (16, #3F5054).
3. Stat strip: 3 columns between hairlines, number 20 semibold, label 12 secondary. $83 a day, $229 bills ahead, $172 not assigned.
4. "Ask me" section, white card with 4 expandable prompt rows (chevron rotates 90 degrees when open).
5. Composer: white capsule 52pt, 98pt from bottom, dark circular send button.

### Plan
1. Title "Plan" + 40pt add button on `control`.
2. Hero: "Not assigned this month", $172 with cents, 3-way segmented control on white 7% (Save / Pay off / Set aside, selected pill bg color). The selection changes the explanation line and the full-width capsule button ("Save $172", "Pay $172", "Set aside $172").
3. "Priorities" section with "$1,200 a month" right. White card, 4 rows: 36pt ring (teal for goals, hero color for debts), name, sub line, percent, monthly amount.
