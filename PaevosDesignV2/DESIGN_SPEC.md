# Paevos design spec, v2 (Home, Spending, Plan, Paevos)

This is the single source of truth for rebuilding the four approved screens in SwiftUI, one to one.

- Reference images are in `reference/`.
- The interactive originals are in `mockups/`. Open them in Chrome to inspect any value; every style is inline.
- All measurements are in **points**. The mockups are drawn at a 390 pt wide canvas, so 1 CSS px = 1 pt.
- On wider phones, keep the 20 pt side margins and let content stretch.

---

## 0. Ground rules

1. **Match the reference images.** If this spec and an image disagree, the image wins. Flag the mismatch in your summary.
2. **Use native components wherever the design allows.**
   - Use `TabView` with `Tab(role: .search)` for the separated Ask button.
   - Use `Picker(.segmented)` where the design shows a segmented control.
   - Use `Slider` with tick marks, `.sheet` with detents, `Menu`, and Swift Charts.
3. **Glass is for the navigation layer only.** That means the tab bar, the Ask button, the toolbar circle buttons, and the composer on the Paevos screen. Never put glass on content.
4. **No gradients.** The only exception is the fade behind the Paevos composer. No glows, no drop-shadow halos, no emoji, no purple.
5. **One accent: mint.**
   - **Gold means "watch out"** and nothing else (over budget, price going up, near a limit).
   - **Rust means "costs you more"** (high-APR balances, spending up vs. last month).
6. **Numbers:**
   - Use monospaced digits (`.monospacedDigit()`) everywhere.
   - Money that rolls or changes uses `.contentTransition(.numericText())`.
7. **Copy:**
   - Copy text exactly as written in this spec.
   - Use curly apostrophes (’) and the true minus sign (−) for negatives.
   - Never use em dashes.
8. **Motion:**
   - Animate only on load or in response to an event.
   - Nothing loops while idle. The only exceptions are the Paevos listening/speaking states.
   - Use springs, not linear timing.
9. **Haptics:**
   - `.sensoryFeedback(.selection)` on segmented and tap-to-select interactions.
   - `.success` when a proposal is applied.
   - `.impact(weight: .light)` when a new charge lands.

---

## 1. Design tokens

All tokens live in `SwiftUI/PvTheme.swift`. Use them; don't hand-type hex.

### 1.1 Color

| Token | Hex | Use |
|---|---|---|
| `green` | #0E2C2E | Brand green: Home hero, Paevos background, primary buttons, dark tiles |
| `greenRaised` | #133B3D | Paevos avatar fill |
| `page` | #EDF1EE | Light page background (Home lower half, Spending, Plan) |
| `band` | #E3EAE6 | Shaded section band (full-bleed, no corners) |
| `ink` | #0F2224 | Primary text on light |
| `ink2` | #4A5759 | Secondary body on light |
| `sub` | #66777A | Captions on light |
| `tert` | #8A9896 | Tertiary on light |
| `hairline` | #0E2C2E @ 16% | 0.5 pt dividers on light |
| `onGreen` | #F1F4F3 | Primary text on green |
| `onGreenBody` | #D3DFDB | Body text on green |
| `onGreenSub` | #9DB5B0 | Secondary on green |
| `onGreenTert` | #7E9A95 | Tertiary on green |
| `mint` | #8FF0CC | The accent. Positive state, today markers, active, Paevos |
| `mintDeep` | #2FA77A | Goals, debt-free flag |
| `goodText` | #1F6E4E | Positive text on light ("$138 under pace") |
| `link` | #0F5A60 | "See All" links on light |
| `warnText` | #946510 | Gold text on light |
| `warnFill` | #C9963A | Gold fill on light (over-budget ring) |
| `warnOnGreen` | #E3BE72 | Gold on dark |
| `rust` | #A9532F | "Up vs. October", high-APR balances |
| `debt` | #D9774F | Debt bars and blocks |

**Category palette** (Spending, Paevos story). It's the same everywhere: mint always means Groceries.

| Category | Fill | Line (sparklines, darker) |
|---|---|---|
| Groceries | #7FE0B8 | #2FA77A |
| Dining | #F4A988 | #D9774F |
| Fun | #C9B6F2 | #8E72D6 |
| Transport | #7CCAD9 | #3A9BB0 |
| Shopping | #9DB8F5 | #5B82D9 |

**Paycheck blocks** (Plan):

| Block | Fill |
|---|---|
| Rent | #0E2C2E |
| Bills | #4F7D78 |
| Debt | #D9774F |
| Goals | #2FA77A |
| Flexible | #BFE8D6 |

**Wallet cards:**

| Card | Fill |
|---|---|
| Sapphire | #2A5A5B |
| Active Cash | #2F544D |
| 360 Checking | #285262 |
| Advantage | #1B6A69 |
| Front card (whichever is selected) | #A6EFD2 with ink #0B2A2B |

### 1.2 Type

Use **SF Pro** (system font). The mockups use Inter only because browsers don't ship SF.

Tracking values are given in em. Convert with `tracking = em * size`; `PvTheme` has `.pvTracking(_ em:)` for this.

| Role | Size | Weight | Tracking | Notes |
|---|---|---|---|---|
| Hero money (Home) | 72 | semibold | −0.055 em | `$` is 30 medium, raised 30 pt, color `onGreenSub`. Cents are 28 medium, `onGreenTert` |
| Hero money (Spending) | 60 | semibold | −0.055 | `$` 28 raised 24, color `sub`. Cents 26, `tert` |
| Hero date (Plan "June 2029") | 52 | semibold | −0.05 | |
| Large title | 34 | bold | −0.03 | "Spending", "Plan". Use `.navigationTitle` with `.large` if you can match the look; otherwise use custom text |
| Paevos greeting | 30 | bold | −0.03 | Two lines, second line `onGreenTert`-ish (#6F8C87) |
| Section title (h2) | 22 | bold | −0.02 | Color `green` on light |
| Paevos voice (inline message) | 20 (Home) / 19 (Spending, Plan) | medium | −0.02 / −0.015 | line-height 1.34 to 1.5 |
| Body | 17 | regular | 0 | |
| Body emphasized | 17 | semibold | | |
| Subheadline | 15 | regular/medium | | |
| Footnote | 13 | regular | | |
| Caption | 12 | regular | | |
| Caption 2 | 11 | regular | | Chart axis labels |

### 1.3 Spacing, radius, elevation

| Element | Value |
|---|---|
| Screen side margin | 20 |
| Section gap | 28 to 40 (per screen below) |
| Shaded band padding | 24 top, 22 to 26 bottom |
| Hero bottom corners (Home) | 36 |
| Floating white panel (Plan "Pay extra") | 28, with shadow `0 14 30 −18 #0E2C2E @30%` |
| Inset grouped list (Spending, legacy) | 26 |
| Wallet card | 18, aspect 1.586 : 1 |
| Paycheck blocks | 22 (big), 18 (small) |
| Buttons (capsule) | height 38 (inline actions), 40 (Paevos proposals), 50 (Home afford entry) |
| Tab bar | 64 tall, capsule, floating 30 pt above bottom. Ask button 64 circle, 16 pt from right |
| Glass circle buttons | 40 |

### 1.4 Signature materials (`PvComponents.swift`)

- **Guilloche rosette.** An engraved banknote rosette: 22 closed curves, r = 150 + 22·sin(9t+φ) + 10·sin(4t−φ). Stroke `mint` 0.7 pt.
  - Home hero: opacity 9%, top-right, offset (−70 top, −150 right), 420 pt.
  - Spending header: same rosette in `green` at 7%.
  - Plan: none.
  - Paevos: 8%, centered at top.
- **Guilloche waves.** Fine sine lines: 18 lines on the front wallet card (`#0B2A2B` @ 9%), 22 lines clipped inside the Plan debt mountain (mint @ 13%).
- **CoinMark.** The Paevos logo (`assets/paevos-mark.svg`), the stacked coins. Used for:
  - the avatar, 34 pt circle in `green` with an inset 1 pt mint @ 30% ring
  - the Ask tab icon
  - the Dynamic Island leading item
  - the Paevos screen presence (84 pt)
- **MoneyText.** Raised `$`, whole dollars, small cents.

### 1.5 Motion

| Event | Spec |
|---|---|
| Screen appear | Sections rise 16 pt + fade, staggered 0.06 to 0.1 s, spring(response 0.55, damping 0.85) |
| Home number count-up | 0 → value over 0.6 s ease-out cubic, then `.numericText()` on changes |
| Wallet fan-out | Cards start stacked at 0 offset, fan to 30 pt steps after 0.18 s, spring |
| Bars, rings, jars | Grow from 0 on appear, 0.9 to 1.2 s ease-out |
| Bubbles (Spending) | Scale 0 → 1.06 → 1, staggered 0.08 s |
| Charge lands | New value rolls (0.6 s); Dynamic Island expands for 3.2 s; light impact haptic |
| Selection | Selected item scales 1.1 to 1.2, others fade to 30 to 55% |
| Paevos | Messages rise 10 pt + fade (0.45 s). Ring around the avatar rotates slowly (14 s per turn) only while listening or replying. Waveform bars pulse only while listening or replying |

---

## 2. App shell

- **Tab bar.** Native iOS 26 `TabView` with four tabs: **Home** (house), **Spending** (creditcard), **Plan** (clock / chart.pie), **More** (ellipsis grid).
  - Add a fifth `Tab(role: .search)` for **Ask Paevos**. Its label is the CoinMark image.
  - iOS 26 renders the search-role tab as the separate glass circle on the right, which is exactly the design.
  - Selecting it presents the Paevos screen full-screen. Use `.fullScreenCover` or treat it as a tab whose content is the Paevos view; either is fine, but it must look like `reference/06-paevos.png`.
  - Keep the tab bar visible on Home, Spending and Plan. Hide it on Paevos.
- **Status bar.** System.
  - Light content (white) on Home and Paevos.
  - Dark content on Spending and Plan.
- **Dynamic Island Live Activity (ActivityKit).** `reference/01-home.png` shows the compact state and `03-home-live-activity.png` the expanded one.
  - **Compact leading:** CoinMark, 20×14.
  - **Compact trailing:** safe-to-spend, e.g. "$70.70", 14 semibold, mint.
  - **Expanded,** shown when a charge posts:
    - leading: 44 pt CoinMark circle on `green`
    - center: "Starbucks · Sapphire" (15 semibold) over the note "Second coffee this week" (13, #A6B2B0)
    - trailing: "−$5.75" (15 semibold) over "$64.95 left" (12, mint)

---

## 3. Home (`reference/01, 02, 03`, `mockups/Home25.dc.html`)

**Role:** the cockpit. Dark top, light bottom, one glance.

### 3.1 Hero (dark)

The hero background is `green`, with bottom corners 36. It extends **196 pt below the "Accounts" row** so the wallet stack straddles the seam.

1. **Header row** (top padding 62 from the screen top, i.e. below the status bar):
   - Left: "Hi, Hamza" (17 semibold, `onGreen`) over "Tuesday, November 10" (13, `onGreenSub`), 1 pt gap.
   - Right: a 40 pt glass circle with a bell icon. Its badge is an 18 pt mint capsule with "2" in 11 bold #0B2A2B, offset (−2, −2), with a 2 pt `green` ring. It opens Bills.
2. **Safe to spend** (28 pt below the header):
   - Row: "Safe to spend" (15, `onGreenSub`) on the left, a segmented capsule control on the right.
   - The control has **Today** and **Till payday** inside a 3 pt padded track, `onGreen` @ 8%.
   - The selected pill is `onGreen` @ 16% with `onGreen` text; the unselected text is `onGreenSub`. Both are 13 semibold, 26 tall.
   - Use a custom capsule picker, styled as shown. A native segmented control on dark won't match.
3. **Number:** MoneyText 72 (see type).
   - "On pace" (13 semibold, mint) right-aligned on the baseline.
   - **Till payday** animates the number up by 3 × $83 = $249 (0.55 s).
4. **Pay-period runway chart** (20 pt below):
   - **Caption row:** "Today, so far" on the left (13, `onGreenSub`), "$12.30" on the right (13 semibold, `onGreen`). It changes when a bar is tapped:
     - past day: "Sat, Nov 7 · Dinner out, your biggest day" / "$112.40 · $29 over"
     - future day: "· ahead of you" / "$83 planned"
   - **Bars:** 14 bars (Oct 31 to Nov 13), 76 pt tall area, 5 pt gaps, corner radius 4. Scale: $120 = 76 pt.
     - Past ≤ $83: mint @ 38%. Past > $83: gold `#D9B26A` @ 75%. Today: solid mint. Future: clear with a 1 pt dashed `onGreen` @ 28% outline at the $83 height.
     - Selected past bar: mint @ 90%, or gold `#E6C27C` if over.
   - **Dashed line** at $83 (1 pt, `onGreen` @ 30%), labeled "$83 a day" (11, `onGreenSub`) just above the left end.
   - **Day letters** under the bars: S S M T W T F S S M T W T F (11). Selected is `onGreen` 700; the rest `onGreenTert`.
   - **Footer:** "Averaging $77 a day" on the left, "Payday Friday" on the right (13, `onGreenSub`).
   - Build with **Swift Charts**: `BarMark`, a `RuleMark` for the $83 line, and `.chartOverlay` for taps.
5. **Paevos line** (16 below, 15, `onGreenBody`): "Quiet day. GEICO’s $142 on Friday is already set aside." After a charge, it becomes the charge reaction, e.g. "Starbucks went on Sapphire. Normal for you. $64.95 left today."
6. **"Can I afford something?" button** (16 below):
   - Full width, 50 tall, capsule, mint @ 8% fill, 1 pt mint @ 35% stroke.
   - Leading: an arrows icon in mint. Label 16 semibold `onGreen`. Trailing: a chevron in `onGreenSub`.
   - Opens the afford sheet (3.4).
7. **Accounts row** (26 above, 12 below):
   - "Accounts" (17 semibold).
   - Right: "Net **$2,512.30**" (15, `onGreenSub` / `onGreen` semibold) and a plain ••• button (no glass) that opens a native `Menu`:
     - Pay Sapphire statement
     - Move money
     - Add an account
     - divider
     - Hide balances / Show balances (eye icon)
   - **Hide balances** replaces every balance with "••••". Use `.privacySensitive()` / `.redacted` logic.

### 3.2 Wallet stack (straddles the seam)

- Four cards, full width (350), aspect 1.586, radius 18, stacked with **30 pt vertical steps**. Total stack height = 3 × 30 + 221.
- Cards behind the front one scale `0.955 + position × 0.015` (top-anchored). The front card has scale 1.
- **Order** (back to front): Sapphire Preferred, Active Cash, 360 Checking, **Advantage (front by default)**.
- **Tap a back card** to bring it to the front (spring 0.45 s). The new front card turns mint.
- **Card layout:**
  - Name (15 semibold), left 18, top 13. Balance (15 semibold) right-aligned on the same row.
  - Bank and type (12, dim) at top 34.
  - Front card only, at the bottom 16: meta label (12 dim) over meta value (17 semibold) on the left; "•••• 4410" (13, dim, tracking 0.06 em) on the right.
- **Front card:** fill #A6EFD2, ink #0B2A2B, dim #0B2A2B @ 62%, with guilloche waves.
  - Shadow: inset top highlight white @ 65%, plus `0 24 40 −20 #081E1F @ 70%`.
- **Back cards:** their fill colors, ink `onGreen`, dim `onGreen` @ 62%. Inset top highlight white @ 10%, plus shadow `0 −6 16 −10 black @ 55%`.

| Card | Bank · type | Balance | Meta label → value | Last 4 |
|---|---|---|---|---|
| Sapphire Preferred | Chase · Credit | −$742.30 | Statement due Nov 21 → $742.30 | 4821 |
| Active Cash | Wells Fargo · Credit | −$315.40 | Statement due Nov 28 → $315.40 | 7730 |
| 360 Checking | Capital One · Debit | $1,420.00 | In this month → +$620.00 | 1102 |
| Advantage | Bank of America · Debit | $2,150.00 | Pays your bills → GEICO Fri, rent Dec 1 | 4410 |

### 3.3 Lower half (light, `page`)

1. **Paevos says** (30 pt below the stack). This is not a card. It's a row:
   - A 34 pt avatar, then a column:
     - "**Paevos** · Subscription · Sunday" (13, `sub`; "Paevos" in `ink` semibold), with "1 more" right-aligned.
     - The sentence (20 medium, `ink`): "Netflix goes up to $15.49 Sunday. You watched twice last month."
     - Buttons, 14 pt below:
       - **Remind me to cancel:** 38 tall capsule, `green` fill, `onGreen` text, 15 semibold.
       - **Keep it:** same shape, `green` @ 7% fill, `ink` text.
   - Tapping either resolves the row in place: a check icon plus "I’ll remind you Saturday morning." in `goodText`, with an "Undo" link. The next item then appears:
     - "Payday · Friday": "Friday’s paycheck leaves about $310 spare. Move $200 to your emergency fund?"
     - Buttons: **Move $200 Friday** / **Not this time**.
2. **Next 7 days band** (`band`, full-bleed, 30 pt above, padding 24/22):
   - Title "Next 7 days" with **See All ›** (15, `link`) on the right. Under it: "Cash on hand across checking" (13, `sub`).
   - Event sentence (15 medium, 12 pt below), e.g. "Friday: paycheck +$1,240, GEICO −$142. Up to $4,407."
   - **Route chart:** 350 × 150. Cash-on-hand values, Nov 7 to Nov 16:
     3810, 3742, 3631, 3557.70 (today), 3474.70, 3391.70, 4406.70, 4323.70, 4224.70, 4141.70
     - Today's base is 3570 − today's spend.
     - Past segment: solid `green` 2.4 pt. Future: dotted (1 on, 6 off) `green` 2.4 pt.
     - Area fill: `green` @ 4.5%. A dashed vertical rule at today.
     - Curves are smooth (cubic, horizontal tangents): `LineMark` + `.interpolationMethod(.monotone)`.
   - **Waypoints:**
     - Today: a 14 pt solid `green` dot.
     - Friday (paycheck): a 30 pt circle with an arrow-up icon.
     - Sunday (Netflix): a 30 pt circle with a play icon, **icon in gold** (`warnText`) because the price is going up.
     - Unselected: white fill, `green` icon, 1.5 pt `green` @ 25% inner ring, 3 pt `band` halo.
     - Selected: `green` fill, white icon, 1.12 scale, a 5 pt `green` @ 12% halo.
     - Tapping a waypoint changes the sentence:
       - Today: "Today: $3,558. About $83 a day until Friday."
       - Sunday: "Sunday: Netflix renews at $15.49, up $2. Week ends near $4,142."
   - **Date labels:** 7 8 9 **Today** 11 12 13 14 15 16 (12). Today is a `green` capsule with white text.
3. **This month** (28 pt below the band): title plus **See All ›** (opens Spending).
   - Four 66 pt rings, 6 pt stroke, track `green` @ 8%, grow on appear.
   - Groceries 79% ($95 left), Dining 64% ($90 left), Fun 38% ($124 left), Transport 51% ($59 left).
   - Ring color `green`; **gold `warnFill` when ≥ 85%** (after the Trader Joe’s charge Groceries goes to 92%, gold).
   - Percentage in the center (15 semibold). Name (13 semibold) and "$X left" (12, `sub`; gold if warned) underneath.

### 3.4 Afford sheet (`reference/02`)

- `.sheet` with `.presentationDetents([.medium, .large])`. No custom background; the system glass sheet is fine. Light content.
- Grabber, then "Can I afford it?" (17 semibold) with a 30 pt circular close button on the right.
- Amount: 60 semibold centered ("$140").
- A native `Slider` from 5 to 500, step 5, tinted `green`.
- **Presets:** three equal capsules, 34 tall: "Dinner · $60", "Concert · $140", "Trip · $400". Selected is `green` fill with white text; the others have a hairline stroke.
- **Verdict panel** (radius 22, padding 16). Title 17 bold, body 15 #2C3B3D:

  | Condition | Title | Fill / title color | Body |
  |---|---|---|---|
  | amt ≤ today’s left | **Yes, easily** | #DDF4E9 / #0F5A3F | "You’d still have $X left today. Nothing changes for the rest of the week." |
  | amt ≤ left + 3 × 83 | **Yes, with a lighter few days** | #F6EEDA / #7A5410 | "That leaves about $Y a day until Friday’s paycheck, instead of $83. GEICO is still covered." (Y = floor((till − amt) / 3)) |
  | otherwise | **Not before payday** | #EEF1EF / ink | "That’s $Z more than you have until Friday. Wait for the $1,240 paycheck and it fits, with rent already set aside." |

- "Ask Paevos" link (15 semibold, `link`) at the bottom opens Paevos.

### 3.5 Prototype-only, do NOT build

The "Prototype controls" row on Home (Light, Dark, Simulate a charge) exists only to demo states in the mockup. Instead, wire "a charge lands" to real Plaid transaction updates.

---

## 4. Spending (`reference/04`, `mockups/Spending12.dc.html`)

**Role:** the statement. Light page, objects instead of lists.

1. **Header** (light):
   - The guilloche rosette in `green` @ 7%, top-right.
   - A glass "November ⌄" pill (40 tall, 15 semibold), top-right. Use a native `Menu` to switch months.
   - Large title **Spending**.
2. **Total:** MoneyText 60, "$692.40". Line under it (15, `sub`): "of $2,490 · **$138 under pace** (`goodText` semibold) · 20 days left".
3. **Category bubbles** (350 × 270, 22 pt below).
   - Circles sized by sqrt(spend). Exact centers and radii in pt:

     | Category | Center | r | Label | Amount |
     |---|---|---|---|---|
     | Groceries | (100, 150) | 92 | 15 semibold | 30 bold |
     | Dining | (250, 112) | 62 | 15 | 20 |
     | Fun | (232, 224) | 42 | 12 | 14 |
     | Transport | (312, 218) | 38 | 12 | 14 |
     | Shopping | (178, 30) | 30 | 12 | 14 |

   - Fill = category color. Text #0B2A2B. Each shows its name and rounded amount ($356, $160, $76, $61, $40).
   - **Groceries is selected by default.** Selected gets a ring: 3 pt `page` gap, then 2 pt `green`. Unselected bubbles drop to 55% opacity while one is selected. Tap again to deselect.
   - **Caption** (17 medium, min 2 lines):
     - selected: "Groceries: 79% of its budget, up 18% from October. Mostly Trader Joe’s."
     - none: "Bigger bubble, more money. Tap one to see what’s inside."

   | Category | Spent | Budget | vs Oct | Top merchant |
   |---|---|---|---|---|
   | Groceries | $355.50 | $450 | +18% | Trader Joe’s |
   | Dining | $160.00 | $250 | +22% | Bestia |
   | Fun | $76.00 | $200 | −10% | Dave & Buster’s |
   | Transport | $61.20 | $120 | +4% | Uber |
   | Shopping | $39.70 | $500 | −64% | Amazon |

4. **Where it went** (`band`, padding 24/22): title, plus subtitle "From your cards to your categories".
   - A **flow (Sankey) chart**, 350 × 306. Use `SankeyLayout` in `PvComponents.swift` and draw with `Canvas`/`Path`.
   - **Left nodes:** 6 pt `green` bars at x 76–82, gap 28. Labels right-aligned in a 70 pt column on the left: name 13 semibold, amount 12 `sub`.
   - **Right nodes:** 6 pt bars in category colors at x 268–274, gap 14. Labels at x 282.
   - **Scale:** 250 pt = $692.40.
   - **Ribbons:** cubic from x 82 to 268, control points at the mid-x. Fill category color @ 62%. When something is selected, matching ribbons go to 90% and others to 12%.
   - **Flows:**
     - Sapphire: Groceries 196.40, Dining 122.10, Shopping 39.70
     - Advantage: Groceries 159.10, Dining 25.40, Fun 30.00
     - Active Cash: Dining 12.50, Fun 46.00, Transport 61.20
   - **Trace caption** (15 medium):
     - default: "Tap a card or a category to trace it." (`sub`)
     - category: "Groceries: $196 on Sapphire, $159 on Advantage."
     - card: "Active Cash: $13 dining, $46 fun, $61 transport."
5. **Paevos says** (30 below; same pattern as Home):
   - "Paevos · Card rewards"
   - "$159 of groceries went on Advantage, a debit card that earns nothing. On Active Cash it would have earned $3.18."
   - Buttons: **Switch to Active Cash** / **Not now**. Done text: "Done. I’ll nudge you if groceries land on Advantage."
6. **Your week** (40 below): title plus "Average spend by day".
   - Seven capsule bars, 32 wide, radius 16. Height ∝ value, $112.40 = 130 pt. They grow from the bottom on appear.
   - Values: S $67, M $80, T $78, W $91, T $55, F $49, **S $112**.
   - Saturday is dining coral #F4A988 with its value in `rust`; the others are #C5DCD3 with values in `sub`. Values sit above the bars (12 semibold); weekday letters below (13 semibold).
   - Sentence (17 medium): "Saturdays cost you the most, about $112. Weekdays average $70."
7. **Top spots** (`band`, padding top 24, no bottom padding so the podium sits on the band's edge):
   - Title plus "Where you spent the most in November".
   - Podium, three columns with 8 pt gaps, bottom-aligned:

     | Place | Column | Fill | Height | Number color | Label | Detail |
     |---|---|---|---|---|---|---|
     | 2nd | left | #2F5553 | 96 | white | Bestia | $112 · 1 visit |
     | 1st | middle | `green` | 140 | mint | Trader Joe’s | $281 · 6 trips |
     | 3rd | right | #4F7D78 | 68 | white | Ralphs | $74 · 2 trips |

   - Blocks: top corners 18. Rank number 28 bold, 12 pt from the top.
   - Above each block: a category dot (8 pt) with the name (15 semibold), then the detail (13 `sub`).
   - Blocks grow up on appear.

---

## 5. Plan (`reference/05`, `mockups/Plan11.dc.html`)

**Role:** the future. One big shape (the debt mountain) and tactile objects.

1. **Header** (light): a 40 pt light-glass "+" circle (top-right, opens New goal), then large title **Plan**.
   - "Debt-free in" (15 `sub`) over **June 2029** (52 semibold, `green`).
   - Line under it: "**$15,118** to go · 2 years, 7 months" (15, `sub`; the amount in `ink` semibold).
2. **Debt mountain** (full-bleed, 390 × 236, 18 pt below):
   - An area of **total debt by month** from the payoff simulation (`PayoffEngine.swift`).
   - x: month 0 → (max(plan, minimums-only) + 2). y: $15,200 = 178 pt above the baseline at y 200.
   - Fill `green`, with guilloche waves clipped inside (mint @ 13%) and a 2 pt mint top edge. On appear it grows up from the baseline (scaleY 0 → 1, anchor bottom, 0.9 s).
   - **Minimums-only comparison:** a dotted `green` line (1.6 pt, 1.5 on / 5 off, 55% opacity). Hidden when extra = $0.
   - **Baseline:** dashed, `green` @ 25%.
   - **Waypoints:** a numbered 22 pt circle where each debt is paid off, in payoff order. White fill, 12 bold number, 2 pt `green` ring. Selected: mint fill, 1.2 scale.
     - If two waypoints are less than 24 pt apart horizontally, push the later one 28 pt down into the mountain.
     - The last waypoint sits on the baseline with a small **flag**: a pole from −12 to −44, and a `mintDeep` triangle (0,−44) → (18,−38) → (0,−32).
   - **Axis:** "Now" at the left; year labels at each January (skip any closer than 44 pt to the left edge), 12 `sub`.
   - **Legend row:** a "Your plan" swatch on the left; "Minimums only · Jul 2030" (dotted swatch) on the right.
   - **Waypoint sentence** (17 medium):
     - default (last): "June 2029. Student loan is the last one. After this you owe nothing."
     - others: "April 2027. Sapphire is gone and its $35 payment rolls into active cash."
3. **Pay extra panel:** white, radius 28, padding 18, soft shadow.
   - Top row: "Pay extra" (17 semibold) on the left; a native segmented `Picker` **Avalanche | Snowball** on the right.
   - Amount: "**$150** /mo" (40 semibold `green`; "/mo" 17 `sub`).
   - Native `Slider` from 0 to 400, step 25, with **17 tick marks**, tint `green`.
   - **Tradeoff sentence** (15, `ink2`), recomputed live:
     - at $150: "Your current plan. 13 months faster than minimums only, $635 less interest."
     - above $150: "N months sooner. Flexible spending drops to $X a day."
     - below $150: "N months later. Flexible spending rises to $X a day."
     - at $0: "Minimums only. Flexible spending goes up to $X a day."
   - **Changing extra or method re-runs the engine.** The mountain, date, countdown, waypoints, paycheck blocks and payoff order all update together, with a spring.
4. **Your paycheck** (40 below): title plus "$5,373 a month, every dollar assigned".
   - **Blocks** (216 tall, 4 pt gaps):
     - Left: **Flexible**. Width = flex / income. Fill #BFE8D6, ink #0B2A2B. "Flexible" (13 semibold) at the top; at the bottom "$2,490" (28 semibold) over "$83 a day · 46%" (13, #2C5A4E).
     - Right column, top: **Rent**. Height = 1650 / (1650 + others). `green` fill, "Rent" (13 semibold `onGreenSub`), "$1,650" (24 semibold `onGreen`).
     - Right column, bottom row: **Bills $398**, **Debt $535**, **Goals $300**. Equal widths, radius 18, white text (12 semibold label, 15 semibold amount).
   - **Live:** Debt = $385 minimums + extra. Flexible = 2490 − (extra − 150).
5. **Payoff order** (40 below): title, with "Highest interest first" or "Smallest balance first" (13 `sub`) on the right.
   - Row per debt, in payoff order:
     - A 22 pt number badge (#1 is `green` with a mint number; the others `green` @ 8% with `ink`).
     - Name (17 semibold) with the balance (17 semibold) on the right.
     - A 10 pt bar (track `green` @ 7%). Width = balance / $9,200. Fill `debt` for cards, `green` for loans.
     - Under it: "Lender · APR" (13 `sub`) on the left, payoff month (13 semibold `ink`) on the right.
   - Footer: "Synced through Plaid · **Connect another loan**" (link).

   | Debt | Lender | APR | Balance | Min |
   |---|---|---|---|---|
   | Sapphire | Chase | 24.99% | $742.30 | $35 |
   | Active Cash | Wells Fargo | 21.24% | $315.40 | $25 |
   | Car loan | Toyota Financial | 6.4% | $4,860.00 | $210 |
   | Student loan | Nelnet | 4.99% | $9,200.00 | $115 |

6. **Paevos says:**
   - "Paevos · Sapphire, due Nov 21"
   - "Pay Sapphire’s $742.30 in full and skip about $15 of interest. Advantage still covers GEICO and rent."
   - Buttons: **Pay in full Nov 21** / **Minimum only**.
   - Applying removes Sapphire from the simulation. Debt-free becomes April 2029 and the mountain shrinks. Done text: "Scheduled. The mountain above just got smaller."
7. **Goals:** title, then three columns, each a **jar**:
   - Jar: 86 × 150, radius 43, white, inner 1 pt hairline, soft shadow.
   - Liquid fills from the bottom to the percentage, with a 10 pt wave cap on top. Liquid grows on appear (1.1 s).
   - Percentage (17 bold `green`) at the top. Under the jar: name (15 semibold), "$1,850 of $5k" (13 `sub`), ETA (13 semibold `goodText`).

   | Jar | Fill | % | Saved | ETA |
   |---|---|---|---|---|
   | Emergency | #7FE0B8 | 37% | $1,850 of $5k | Oct 2027 ($300 a month) |
   | Japan trip | #7CCAD9 | 27% | $640 of $2.4k | May 2028 (starts after Active Cash is paid, $150 a month) |

   - Third column: a dashed "New goal" jar (1.5 pt dashed `green` @ 25%, "+" icon), labeled "New goal" / "Car, home, trip".
   - Note (15, `ink2`): "Japan starts saving in Jun 2027, right after Active Cash is paid off. Debt first, then the fun stuff."

---

## 6. Paevos (`reference/06, 07, 08`, `mockups/Paevos14.dc.html`)

**Role:** your agent. Simple, warm, voice first.

- **Background:** `green` everywhere, with the guilloche rosette (mint, 8%) centered behind the top. Close button: 40 pt glass circle, top-left. No tab bar. No title.
- **Empty state** (`06`):
  - Presence: an 84 pt avatar (CoinMark 44 × 31) inside a 140 pt **guilloche ring**: 16 curves, r = 56 + 5·sin(8t+φ), mint 0.6 pt @ 55%. The ring rotates only while listening or replying.
  - 26 pt below: "Good evening, Hamza." (30 bold `onGreen`) and "How can I help?" (30 bold #6F8C87), centered.
  - **Suggestions** (40 below, full width): three plain rows with hairline tops, 17 `onGreenBody`, mint → arrow on the right:
    - "Tell me my November story"
    - "My income just dropped"
    - "I got some extra money"
  - The greeting time adapts: Good morning / afternoon / evening.
- **Composer** (bottom, padding 18/16/30, over a fade from clear to `green`):
  - A 52 pt glass capsule field, "Message Paevos". A 40 pt white circular send button appears only when there's text.
  - A **60 pt mint mic button** (`#8FF0CC`, #0B2A2B icon, soft mint shadow).
- **Listening** (`08`): the composer becomes one glass capsule (60 tall) containing:
  - 7 mint waveform bars (3 × 24, pulsing)
  - the live transcript (16, `onGreen`; "Listening…" in `onGreenSub` before any words)
  - a 44 pt stop button
  - Use `SpeechAnalyzer` (iOS 26) or `SFSpeechRecognizer`. Send automatically on end of speech.
- **Conversation** (`07`):
  - The hero shrinks (top padding 70 → 10) and the suggestions disappear.
  - **Your messages:** right-aligned mint bubbles (#8FF0CC, ink #0B2A2B, 17), max 280 wide, corners 22/22/6/22.
  - **Paevos messages:** NOT bubbles. Plain 18 pt `#E6EEEB` text, line-height 1.5. A 28 pt avatar only on the first message of a run; later messages align to the same indent (38 pt).
  - **Replying indicator:** a 28 pt avatar plus 5 pulsing mint waveform bars (3 × 18). The ring around the main avatar rotates.
  - Paevos replies in 2 to 3 short messages with about 1 s between them.
- **Proposal panel** (inside the conversation, indented 38):
  - Panel: radius 24, white @ 5%, inner 1 pt white @ 7%.
  - Title (15 semibold) with a total on the right (13 semibold mint), 12 pt gap.
  - Rows: label (15) over note (12 `onGreenSub`) on the left. On the right: old value struck through (#7E9A95), "→", then the new value (mint semibold).
  - Impact sentence (15 `#C9D8D4`).
  - Buttons:
    - **Apply changes:** mint fill, #0B2A2B, 15 bold, 40 tall.
    - **Change something:** white @ 10%.
  - **Applied:** each row's right side becomes "✓ new value" in mint, ticking in one by one (0.12 s stagger). Footer: "Applied to Plan and Home" with **Undo**. Success haptic.
- **Story widget:** 10 day bars (64 tall, colored by each day’s top category, the biggest day at full opacity), then four chapters on a vertical timeline:
  - **The grocery stretch**, Nov 1–4, $332: "Three Trader Joe’s runs and a $98 night at Dave & Buster’s."
  - **The quiet part**, Nov 5–6, $104: "Chipotle and one Uber. Your two cheapest days."
  - **The big night**, Nov 7, $112: "Bestia. Your biggest day this month, and worth it."
  - **Back on track**, Nov 8–10, $144: "Amazon, one more grocery run, and lunch today."
- **Scripted flows** are the demo content. In production, an LLM writes them from real data, but proposals must call the same `PayoffEngine` / budget logic so the numbers match Plan.
  - **Income drop:** see the reply text in the mockup.
    - Proposal: Extra debt payment $150 → $0; Emergency fund $300 → $200; Everyday spending $83/day → $78/day; "$400 covered".
    - "Change something" offers Option B: extra $150 → $0; emergency fund $300 → $50.
  - **Bonus $3,000:** split Sapphire $742 → $0, Active Cash $315 → $0, Emergency fund $1,850 → $3,050, Japan $640 → $1,040, Yours to enjoy $0 → $343. Show a colored split bar above the rows.

---

## 7. Data and logic

- `SwiftUI/PvMockData.swift` has every number above. Build against it first, then swap in Plaid and Supabase.
- `SwiftUI/PayoffEngine.swift` is a direct port of the mockup's simulation:
  - monthly interest, then minimums, then extra to the target
  - the target is the highest APR (Avalanche) or the smallest balance (Snowball)
  - freed minimums roll forward
  - it records the payoff month and the total-debt series
- Safe-to-spend today = $83 daily allowance − today’s spend. Till payday = today’s left + $83 × days until payday.

---

## 8. Acceptance checklist

Codex should go through this list before calling a screen done.

- [ ] Side-by-side simulator screenshot (iPhone 16 / 6.1") vs `reference/` looks the same at a glance: layout, colors, sizes, order.
- [ ] No custom glass on content; glass only on the tab bar, Ask button, toolbar circles, sheet and composer.
- [ ] All money uses monospaced digits. Negatives use "−". Apostrophes are curly.
- [ ] Every interactive element listed above works: segmented, waypoints, bubbles, ribbons, slider, apply/undo, menu, hide balances.
- [ ] Animations run on appear and on events only. Nothing loops while idle (except Paevos listening/replying).
- [ ] VoiceOver: charts have accessible summaries; buttons have labels; the selected state is announced.
- [ ] Dynamic Type: text scales without clipping up to XL (hero numbers can cap).
- [ ] Light/dark: these screens are designed as shown. Keep the Home hero and Paevos dark; keep Spending and Plan light. Don't auto-invert.
