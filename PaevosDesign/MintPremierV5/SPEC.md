# Paevos app: build spec, Mint Premier v5 (all screens)

Goal: the whole SwiftUI app (51 screens, 14 motions) must look identical to the reference screenshots. Same font, same sizes, same spacing, same colors in the same places, same copy, same behavior. Do not redesign, add widgets, swap the tab bar, or "improve" anything.

Reference frame: 390 x 844 pt. Units below are pt. In the mockups 1 css px equals 1 pt.

## 0. How to use this pack

1. `screenshots/` has every screen at 2x. Files ending in `_full-length` show the whole scroll. The others show the first 844 pt.
2. `redlines/*.md` and `redlines/*.json` list every text and every box on every screen with x, y, width, height, font size, weight, color, tracking, line height, fill, radius and shadow. These were measured from the reference render. When this spec and a redline disagree, the redline wins.
3. `mockups/*.dc.html` are the live references. Open them in a browser with `support.js` beside them. They load Outfit from Google Fonts.
4. `tokens.json` has every color, radius, shadow and spacing value in one place.
5. Build each screen, render it in the simulator at 390 x 844, and compare it with the screenshot side by side. Do not call it done until the overlay matches.

Things the mockups fake and the app must not draw: the black Dynamic Island pill, the white home-indicator bar, any status bar. Use the real system ones and the real safe-area insets.

## 1. Font

Family: **Outfit** (Google Fonts, SIL Open Font License). Bundle the static TTFs, register them under `UIAppFonts`, and use them for every piece of text in the app. Do not use SF Pro, Inter, rounded system fonts or any serif.

| Weight name | CSS weight | Static file | PostScript name |
|---|---:|---|---|
| ExtraLight | 200 | Outfit-ExtraLight.ttf | Outfit-ExtraLight |
| Light | 300 | Outfit-Light.ttf | Outfit-Light |
| Regular | 400 | Outfit-Regular.ttf | Outfit-Regular |
| Medium | 500 | Outfit-Medium.ttf | Outfit-Medium |
| SemiBold | 600 | Outfit-SemiBold.ttf | Outfit-SemiBold |

If you use the variable font instead, use `Font.custom("Outfit", size:)` with `.weight()` and confirm every weight renders.

Tracking (letter spacing) is set in em in the mockups. Every text element has a default of **-0.01em**. Convert to points with `.tracking(em * size)`:

| Role | em | Example |
|---|---:|---|
| Default text | -0.01 | 16 pt text: -0.16 pt |
| Section titles | -0.02 | 19 pt: -0.38 pt |
| Wordmark | -0.03 | 21 pt: -0.63 pt |
| Page titles | -0.035 | 38 pt: -1.33 pt |
| Big numbers 34 pt | -0.04 | -1.36 pt |
| Big numbers 50 pt | -0.045 | -2.25 pt |
| Hero balance 54 pt | -0.05 | -2.7 pt |
| Sheet number 54 pt | -0.05 | -2.7 pt |

Numbers: every money amount uses tabular (fixed width) digits. Apply `.monospacedDigit()` and confirm the columns line up as they do in the screenshots. Amounts never wrap and never shrink. Minus signs are the true minus character (U+2212), not a hyphen: "−$142".

Dynamic Type: use `Font.custom(_, size:, relativeTo:)`. Reflow text, never clip or shrink it.

## 2. Colors

Full list in `tokens.json`. Placement rules:

| Token | Value | Where it is used |
|---|---|---|
| Page gradient | 170 deg: #F1F7EE 0%, #E4EFE2 45%, #D6E5D6 100% | Background of every screen |
| Page glow | radial white 85% to 0% at 68%, 360 x 360 at x -90, y -60 | Soft light, top left of every screen |
| Page sheen | 340 x 520 at x 170, y 260, linear 100 deg white 0% to 50%, skewed -12 deg | Faint diagonal light, right side of every screen |
| Text | #0F2F2A | All primary text on light surfaces |
| Text secondary | #6C8079 | Dates, sublines, labels, kv labels, axis text on light |
| Placeholder | #5E726C | "Ask about this week", "Search merchants" |
| Forest | #0E3B33 | Primary buttons, switch on, chart line, links, active chip, progress fill |
| Forest gradient | 160 deg: #15493E 0%, #0B3029 55%, #08251F 100% | Hero card, tab bar, Ask coin button |
| Lime | #B7DE8A | Hero line, "Up $88 this week" on dark, cushion area fill |
| Gold | #C9A25D | Hero card ring, tab bar rings, gold rule beside notes, pace tick, paycheck dot |
| Gold text | #9A7633 | Gold icon glyph (Coming up first row), the "Paycheck" dot label if needed |
| Gold light | #E7CF98 | "You owe" amount on dark, projection dash on dark, "Fri" label |
| Gold gradient | 135 deg #EAD6A2 to #C9A25D | Only inside the coin icon art. No gold gradient pills anywhere |
| Hairline | rgba(15,47,42,0.14) | Row dividers (0.5 pt), icon ring (1 pt), outlined buttons, inputs |
| Dark hairline | rgba(255,255,255,0.16) | Divider inside the hero card (0.5 pt) |

Rules: gold is an accent, never a fill for a large area, never a gradient on text. No other greens, no blues, no reds anywhere in these screens. Positive and negative amounts are not colored (all amounts use text color). The only colored text amounts are "Up $88 this week" (lime on dark), "$1,057" owed on dark (gold light), and "Up $88 this week" on the Balance screen (#2F7A55).

## 3. Layout rules

- Page margin for text and lists: **24 pt** each side. Hero and big cards: **18 pt** each side.
- Header row: top padding **64 pt**, side padding **22 pt**.
- Section blocks start **26 pt** below the previous block (22 pt for the date-grouped All transactions list). Section header to first row: 2 pt.
- List row: height from content, padding **11 pt** top and bottom, icon 36 pt circle, gap 13 pt. Divider is a 0.5 pt hairline between rows (none above the first row).
- Bottom clearance for the floating tab bar: scroll content ends **140 pt** below the last element.
- Tab bar floats above content. Content scrolls under it. It does not push content.

## 4. Components

### 4.1 Header, Home (logo bar)
Row: padding 64 / 22 / 0 / 22, space-between, centered.
- Left: coin icon (22 x 22, see 4.14) then 8 pt gap, then wordmark "paevos" (lowercase, no period) 21 pt, weight 500, tracking -0.63, color #0F2F2A.
- Right: menu button 40 x 40 circle, fill #FFFFFF, shadow 0 6 14 -8 rgba(15,47,42,0.3). Icon: two lines, path `M5 8h14M9 16h10`, 20 pt, stroke 1.8, round caps, color #0F2F2A. Opens Settings.
- Date line below: padding 14 / 24 / 0, "Thursday, Nov 12", 14 pt, 400, #6C8079.

### 4.2 Header, detail screens
Row: padding 64 / 22 / 0. Left: back button 40 x 40 white circle (same shadow), chevron `M15 5l-7 7 7 7`, 20 pt, stroke 1.8. Right: an empty 40 pt spacer.
Title block: padding 14 / 24 / 0. Title 38 pt, weight 200, line height 1.05 (40 pt), tracking -1.33. Subtitle below, margin-top 6, 13 pt, 400, #6C8079.

### 4.3 Big number
50 pt, weight 200, line height 1.05, tracking -2.25, tabular. Optional unit text after it: 15 pt, weight 400, #6C8079, tracking 0, example "available now", "2 purchases". Sub-note under it: 14 pt, #6C8079, margin-top 4.

### 4.4 Hero card (Home)
Margin 12 / 18 / 0 / 18. Radius **32**. Padding 22 / 22 / 18 / 22. Fill: forest gradient. Shadow: `0 28 36 -24 rgba(10,46,40,0.7)` plus inner 1 pt ring `rgba(201,162,93,0.4)`.
Contents top to bottom:
1. Row (space-between, baseline): "Checking ••2210" 14 pt white at 65% opacity; "Up $88 this week" 13.5 pt #B7DE8A.
2. Balance "$3,418": 54 pt, weight 200, line height 1.04, tracking -2.7, tabular, white, margin-top 2.
3. Chart, margin-top 16 (see 4.12).
4. Footer: margin-top 12, padding-top 13, top border 0.5 pt rgba(255,255,255,0.16). Row, space-between, baseline, 13.5 pt. "All accounts" white 60% then "$5,908" weight 500 white. "You owe" white 60% then "$1,057" weight 500 #E7CF98.
Tap: opens Balance history.

### 4.5 Section header
Padding 26 / 24 / 0. Row, space-between, baseline. Title 19 pt, weight 500, tracking -0.38, #0F2F2A. Right text: 13.5 pt, weight 500, #0E3B33. This is used for links ("See all", "All bills"), counts ("6 this week", "2 this week") and the daily totals on the Activity list. The two inline headers on Home (November: "$36 under plan"; This week: "Mon to Thu") are the exception: 13.5 pt, weight 400, #6C8079.

### 4.6 List row
Padding 11 / 0, gap 13, centered vertically.
- Icon circle 36 x 36. Fill none. Ring: 1 pt inner stroke hairline. Glyph 17 pt, stroke 1.6, round caps and joins, color #0F2F2A. Gold variant (urgent bill only): ring `#C9A25D`, glyph `#9A7633`.
- Text column: name 16 pt, weight 500, line height 1.2 (19 pt), #0F2F2A. Subline 12.5 pt, 400, #6C8079, margin-top 2. Separator in sublines is a bullet with spaces: "Dining • Thu".
- Amount right: 16 pt, weight 400, tabular, #0F2F2A. Format "−$12.00" for transactions, "−$142" for planned bills.
Glyph set (24 grid, thin outline): cart, fork and knife (dining), bus (transport), bag (shopping), shield (insurance), receipt (subscription), phone, bank (income), calendar (rent). Draw the glyphs from the SVG paths in `ICONS.md` (24 pt grid, stroke 1.6). Use SF Symbols only if they match the line weight in the screenshots. The app shows these category glyphs, not merchant logos.

### 4.7 Key value row
Padding 13 / 0. Space-between, baseline. Label 15 pt, 400, #6C8079. Value 16 pt, 400, tabular, #0F2F2A. Emphasis row (totals): label color #0F2F2A and value weight 500. Optional label subline 12.5 pt #6C8079, margin-top 2. Hairline between rows.

### 4.8 Note with gold rule
Padding-left 14. Left border 2 pt #C9A25D. Text 14.5 pt (Home, Dining) or 14 pt (Payment details), line height 1.45, #0F2F2A (Home, Dining) or #6C8079 (Payment details).

### 4.9 Buttons
Height 52, radius 26, 16 pt, weight 500, centered. Primary: fill #0E3B33, text white. Secondary: fill none, 1 pt inset ring hairline, text #0F2F2A. Text link: 14.5 pt, weight 500, #0E3B33. Two buttons side by side (guide sheet): equal width, gap 10.

### 4.10 Ask pill
Padding 26 / 24 / 0. Height 52, radius 26, 1 pt border hairline, fill rgba(255,255,255,0.6), padding 0 / 6 / 0 / 18. Placeholder 15 pt #5E726C. Right: coin button 40 x 40 circle, forest gradient fill, inner ring 1 pt rgba(201,162,93,0.5), coin icon 22 pt centered. Tap: opens the Ask tab with the field focused. On Dining it reads "Ask Paevos about dining" with height 54.

### 4.11 Tab bar
Floating pill. Bottom offset 26 pt (above the home indicator), centered. Height 64, padding 0 / 9, radius 32, gap 4. Fill forest gradient. Shadow `0 18 30 -14 rgba(10,46,40,0.6)`, inner top highlight `0 1 0 rgba(255,255,255,0.14)`, inner ring 1 pt `rgba(201,162,93,0.3)`.
Items (left to right): Home, Ask (coin icon), Activity (three lines), Goals (target rings).
- Active item: 92 x 46, radius 23, fill #FFFFFF, text and icon #0E3B33, ring `0 0 0 2 rgba(201,162,93,0.65)`, icon 21 pt, then label 13 pt weight 500, gap 7.
- Inactive item: 48 x 46, no fill, icon 21 pt, stroke 1.8, color white at 80%, no label.
- The Ask icon is the coin (gold top ellipse, mint bottom ellipse) in both states.
All four tabs always show. Detail screens that push from Home keep the bar visible with Home active (Balance, Payment details, This week, Dining, Transaction detail). The Activity screens (Insights, Budgets, All transactions) keep the bar with Activity active. Edit payment, Your numbers and the sheet hide it.

### 4.12 Charts
All charts are drawn with Swift Charts or `Path`. No chart library styling, no default axes, no default legends. Text in charts is Outfit.

**Hero line (dark card).** Plot 310 x 82, labels row below at y 101. Values for Nov 5 to Nov 12: 3330, 3296, 3204, 3260, 3236, 3352, 3390, 3418. Y range 3150 to 3450. X: points spaced 238/7 from x 0. Grid lines at $3,200 and $3,400: 0.5 pt white 12%, labels "$3.2k" "$3.4k" 10 pt white 50%, right aligned at x 310, lines stop at x 284. Line: lime, 2.2 pt, round. End dot: radius 4.5 lime with 2 pt #0E3B33 stroke. Projection: dashed `3 4`, 2 pt, #E7CF98, from the end dot to x 284 at the $3,276 height, ending in a hollow ring radius 4, 1.6 pt stroke #E7CF98. X labels 10.5 pt: "Nov 5" white 50% at x 0, "Today" white at the end dot x, "Fri" #E7CF98 at x 284.

**November cushion chart (light).** Plot 342 x 120, x labels at y 140. Shows days of cushion against an even pace of $53.33 a day ($1,600 over 30 days). Cushion = 53.33 x day minus cumulative spend. Values for Nov 1 to Nov 12: 15, 57, 46, 79, 57, 104, 105, 49, 94, 89, 91, 36 (dollars under pace). Starts at (Nov 1, 0). X: Nov 1 at x 4, Nov 30 at x 284 (9.655 per day). Y: 0 at the bottom, 130 dollars at the top (0.923 pt per dollar). Grid: lines at 0, 50 and 100, 0.5 pt hairline, running to x 292. Labels 10 pt #6C8079, right aligned at x 342: "Even pace", "$50 under", "$100 under". Area under the line to Nov 12: #B7DE8A at 55%. Line: #0E3B33, 2.4 pt, round. Today: vertical 0.5 pt dotted `2 3` line in #6C8079 full height; dot radius 5 #0E3B33 with 2.2 pt #F4F8F2 stroke. Projection: dotted `1 5`, 2 pt round, #0E3B33, from (Nov 12, 36) to (Nov 30, 90) with a hollow ring radius 3.2, 1.6 pt stroke. Labels: "$36" 11 pt weight 500 #0F2F2A, starts 10 pt right of the dot and 19 pt below it; "$90" 10.5 pt centered 19 pt below the end ring; "Nov 8" 10.5 pt #6C8079 centered 17 pt under the Nov 8 peak dip. X labels 10.5 pt: "Nov 1" #6C8079, "Today" #0F2F2A, "Nov 30" #6C8079.
Caption below the chart (margin-top 10): 13 pt, #6C8079, line height 1.45: "Your cushion against an even pace of $53 a day. Big days on Nov 8 and Nov 12 ate into it. At your current pace it grows to about $90."

**Balance history chart (light).** Plot 342 x 150, x labels at y 170. 20 points from Oct 14 to Today: 2900, 2860, 2760, 2700, 2600, 2540, 2480, 2420, 2380, 4830, 3630, 3500, 3330, 3296, 3204, 3260, 3236, 3352, 3390, 3418. Y range 2200 to 5000. X spans 0 to 298. Grid at $3k and $4k, 0.5 pt hairline, labels 10 pt #6C8079 right aligned at x 342. Fill: gradient #2F6B4C at 22% to 0% top to bottom. Line #0E3B33, 2.2 pt round. End dot radius 4.5 #0E3B33 with 2 pt #F4F8F2 stroke. Paycheck dot (Nov 2, 4830) radius 3.5 #C9A25D with label "Paycheck" 10.5 pt #6C8079, 9 pt above. Range tabs above chart: "7D", "30D", "90D", "1Y", gap 22, 14 pt. Active (30D): #0F2F2A, weight 500, 2 pt bottom border #0E3B33, padding-bottom 5. Others #6C8079.

**Category comparison bars.** Each row: padding 12 / 0. Title 16 pt weight 500 on the left, delta right 14 pt tabular ("−$66"). Below (margin-top 7, gap 3): two bars, 6 pt tall, radius 3, each followed by its dollar value at 11.5 pt tabular. This week bar #0E3B33, last week bar rgba(15,47,42,0.22). Bar width = value / 130 of the available width. Legend above the first row, 12 pt #6C8079, bars 14 x 6.

**Progress track.** 6 pt tall, radius 3, track rgba(15,47,42,0.1), fill #0E3B33.

### 4.13 Inputs and controls
- Field row (edit screens): padding 15 / 0, label 15 pt #6C8079 left, value 16 pt #0F2F2A right followed by chevron (8 x 14, stroke 1.6, #6C8079) with 8 pt gap. Hairline between rows.
- Switch: 50 x 30, radius 15, on fill #0E3B33, off fill rgba(15,47,42,0.18), thumb 24 pt white with a small shadow, 3 pt inset. Row label 16 pt, subline 12.5 pt #6C8079. Use a custom toggle style, not the system green.
- Search: height 46, radius 23, fill rgba(255,255,255,0.65), 1 pt hairline inner ring, padding 0 / 16, magnifier 17 pt stroke #5E726C, text 15 pt #5E726C, gap 10.
- Chips: height 34, radius 17, padding 0 / 15, gap 8, 14 pt. Selected: fill #0E3B33, text white, weight 500. Unselected: no fill, 1 pt hairline ring. Row scrolls horizontally with 24 pt leading inset.
- Note field: height 48, radius 16, 1 pt hairline ring, fill rgba(255,255,255,0.55), padding 0 / 16, placeholder 15 pt #7A8C86.

### 4.14 Coin icon
22 x 22 viewBox 24. Two ellipses, rx 7, ry 3.2, centered at x 12: top ellipse cy 9 fill #C9A25D, bottom ellipse cy 14 fill #53C6A2. This is the brand mark and the Ask tab icon. Do not substitute the old stacked-pill logo.

### 4.15 Sheet (Daily guide)
Presented at the large detent but top edge at y 150 of 844. Fill #F6FAF4, top corners 34, shadow `0 -20 40 -20 rgba(10,46,40,0.45)`, padding 10 / 24 / 0. Behind it the Home content is dimmed with rgba(15,47,42,0.42). Grabber 38 x 5, radius 3, rgba(15,47,42,0.22), centered. Close button 32 x 32 circle, fill rgba(15,47,42,0.07), X icon 12 pt stroke 1.6. Hides the tab bar.

### 4.16 Tab header (Ask, Goals)
Below the logo bar (4.1). Padding 14 / 24 / 0. Title 38 pt weight 200, tracking -0.035em (-1.33 pt), line height 1.05. Optional subtitle 13 pt #6C8079, margin-top 6.

### 4.17 Progress row and budget row
Open row on the page, no card. Hairline 0.5 pt on top except the first row. Padding 14 pt vertical (goal rows) or 13 pt (budget rows).
- Line 1: name 16 pt weight 500 at left. Amount at right 15 pt weight 400, tabular. Goal rows show "$2,490" in #0F2F2A then " of $5,000" in #6C8079. Budget rows show "$174 left".
- Track: margin-top 9 (goal) or 8 (budget), height 5, radius 3, fill rgba(15,47,42,0.10). Fill: #0E3B33, radius 3, width = fraction of the track.
- Caption: margin-top 7 (goal) or 6 (budget), 12.5 pt #6C8079. Goal: status sentence. Budget: "$126 of $300".
- Share variant (not used in v5): amount at right is the spend, the track is followed by a 30 pt wide right-aligned percent, 12.5 pt #6C8079, 10 pt gap.

### 4.18 Radio row
Padding 15 pt vertical, gap 14, hairline on top except first. Title 16 pt (weight 500 when selected, 400 otherwise). Subline 12.5 pt #6C8079, margin-top 2. Control at right, 24 x 24: selected is a #0E3B33 circle with a 10 pt white dot in the center. Unselected is a 1.5 pt rgba(15,47,42,0.14) ring.

### 4.19 Filter chip
Height 34, padding 0 15, radius 17, text 14 pt. Selected: fill #0E3B33, white text, weight 500. Unselected: inset 1 pt hairline ring, text #0F2F2A weight 400. Chips wrap with an 8 pt gap, 12 pt below the label above.

### 4.20 Text tabs
Gap 22 pt. Text 14.5 pt. Selected: #0F2F2A, weight 500, 2 pt #0E3B33 underline, 6 pt below the text. Others #6C8079.

### 4.21 Spend calendar (explored, not used in v5)
7 equal columns across the 342 pt content width, 4 pt row gap. Weekday initials 11.5 pt #6C8079 centered. Day cell: 58 pt tall, corner 16, padding-top 7, gap 5. Day number 11.5 pt (#0F2F2A for past days and today, #6C8079 at 75% for future days, weight 500 for today). Circle area 30 pt tall. Circle diameter = 8 + sqrt(spend / 164) x 24 pt. Fill #0E3B33 when spend is above the even pace ($53.33), otherwise #8FBF9F. Today has a 1 pt #C9A25D ring around the whole cell. An expected payment is a hollow 14 pt circle with a 1.5 pt #C9A25D ring. Nov 1, 2026 is a Sunday.

### 4.22 More charts (light versions, all drawn at design width 342). Screens 09 and 11 use the dark versions in 4.35. Goal chart (screen 21) is still used as written.
Daily bars (light, reference). Plot width 296, 30 slots of 9.867 pt, bar width 60% of the slot, top corners 2. Height 132 pt = $200. Axis labels right at x 342: "$0", "$100", "$200", 10 pt #6C8079, grid lines 0.5 pt hairline. Bars above $53.33: #0E3B33. Bars at or below: #8FBF9F. Future days: 2 pt tall hairline stubs. Even pace line 1 pt #C9A25D dashed 3 / 3, label "Even pace, $53 a day" 10.5 pt weight 500 #9A7633 starting at slot 13, 7 pt above the line. Peak label "$164" 11 pt weight 500 centered over Nov 8, 6 pt above the bar. X labels at y 152: "Nov 1" left, "Today" (weight 500, #0F2F2A) under Nov 12, "Nov 30" right edge of the plot. Total height 158.
Six months (light, reference). Plot width 296, 6 slots, bar width 30, corner 4. Height 150 pt = $1,800. Past months: fill rgba(15,47,42,0.16), value inside the top (9.5 pt #0F2F2A, 14 pt below the top): 1,455 1,386 1,318 1,402 1,300. November: solid #0E3B33 bar to $604 with "604" inside in white 10.5 pt weight 500, and a dashed outline (1.3 pt #0E3B33, dash 3 / 3) up to $1,510 with "1,510" inside the top. Plan line at $1,600, 1 pt #C9A25D dashed 3 / 3, label "Plan $1,600" 10.5 pt weight 500 #9A7633 at the right edge. Month labels 10.5 pt at y 170 (November weight 500, #0F2F2A). Total height 176.
Goal chart (screen 21). Y range $1,500 to $5,500 over 140 pt. X: 27 monthly slots (Jun 2026 to Aug 2028) at 6 + i x 316 / 26. History line 2.4 pt #0E3B33, round joins. Projection 2 pt #0E3B33, dotted (dash 1 / 5, round caps). Target line at $5,000: 1 pt #C9A25D dashed 3 / 3, label "Goal $5,000" 10.5 pt weight 500 #9A7633 above the line at left. Today dot r 5, fill #0E3B33, 2.2 pt #F4F8F2 ring, label "$2,490" 11 pt weight 500 18 pt below. End marker r 3.4, 1.6 pt ring. X labels at y 160: "Jun '26", "Today", "Aug '28". Total height 168.

### 4.23 Keypad (screen 15)
Panel pinned to the bottom: fill rgba(255,255,255,0.55), top corners 30, 1 pt hairline on top, padding 12 / 24 / 30. Primary button first (padding 4 / 0 / 8). Grid 3 columns x 4 rows, row height 56, keys 1 2 3 / 4 5 6 / 7 8 9 / . 0 delete. Digits 28 pt weight 300, tracking -0.02em. Delete icon 26 x 20, stroke 1.6, #0F2F2A.

### 4.24 Chat bubble (screen 19)
User: right aligned, max width 78%, padding 12 / 16, corners 22 22 6 22, fill #0E3B33, text white 15.5 pt line height 1.35. Answer: no bubble, 16.5 pt line height 1.5 #0F2F2A on the page.

### 4.25 Destructive
Text: #A8412C. Button: 52 pt tall capsule, fill #A8412C, white 16 pt weight 500. This is the only red in the app. Use it only for delete and remove.

### 4.26 Composer pill (Ask)
Same as the Ask pill (4.10) but 54 pt tall, inset 18 pt from the sides, pinned 108 pt above the bottom edge, above the tab bar. Placeholder 15 pt #5E726C.

### 4.27 Banner row (offline)
Padding 12 pt vertical, 0.5 pt #C9A25D line on top, 0.5 pt hairline under. Glyph 20 pt #9A7633, gap 12. Title 15 pt weight 500. Subline 12.5 pt #6C8079. Action at right 14.5 pt weight 500 #0E3B33.

### 4.28 Skeleton
Blocks fill rgba(15,47,42,0.09), radius 8 (circles for avatars). On the forest card: rgba(255,255,255,0.14) and 0.08 for the chart block. Sweep: a 40% wide gradient, transparent to rgba(255,255,255,0.55) to transparent, moving left to right, 1.4 s linear, repeating.

### 4.29 Sheet variants
Same as 4.15. Top edge differs: 150 (Daily guide, Filters), 130 (Category), 420 (Delete). Title row: 19 pt weight 500 left, close button right, 18 pt below the grabber.

### 4.30 Glyphs added
Settings and states use the glyphs in ICONS.md section "Added in v4". Same style as the existing ones (24 grid, 1.6 stroke, round caps and joins, no fill).

### 4.31 Goal card (screen 20)
Real card, 18 pt side margins (so 354 pt wide), 12 pt apart. Padding 20 / 20 / 16. Corner 28. Fill rgba(255,255,255,0.74). Edges: inset 1 pt rgba(255,255,255,0.9) and 0.5 pt rgba(15,47,42,0.10). Shadow 0 18 32 -20 rgba(15,47,42,0.38).
- Left: progress ring 76 x 76. Track rgba(15,47,42,0.10), stroke 7. Progress #0E3B33, stroke 7, round cap, starts at 12 o'clock and runs clockwise, radius 28. Center text: percent 16 pt weight 300, tracking -0.02em, with a 10 pt "%" 1 pt to the right.
- Right, 18 pt from the ring: name 17 pt weight 500; amount 30 pt weight 200 tracking -0.04em, margin-top 4, then " of $5,000" 14 pt weight 400 #6C8079; status line margin-top 7, 13 pt #6C8079, with a 7 pt #2F7A55 dot and 7 pt gap.
- Footer: margin-top 16, padding-top 12, 0.5 pt hairline on top, 13 pt #6C8079. Left "$120 a month", right "Savings ••8841".

### 4.32 Debt card (screen 20)
The hero card style (4.4): forest gradient, 34 corner, inset 1 pt rgba(201,162,93,0.55), shadow 0 22 34 -22 rgba(10,46,40,0.7), sheen as in 4.4. 18 pt side margins, padding 24 / 24 / 12.
- "You owe" 14 pt white 70%. Amount 46 pt weight 200 tracking -0.045em, margin-top 2. Delta line 13.5 pt #B7DE8A, margin-top 4: "$186 less than Oct 14".
- Rows (margin-top 14): padding 13 vertical, 0.5 pt rgba(255,255,255,0.16) between rows. Name 15 pt white at left; "$742" 15 pt weight 500 plus " owed" 400 white 60% at right. Bar 5 pt, radius 3, track rgba(255,255,255,0.16), fill #B7DE8A, width = paid down / starting balance. Caption margin-top 6, 12 pt white 60%: "$120 paid down of $862".

### 4.33 Add card
Margin 14 / 18 / 0, height 64, corner 28, inset 1.5 pt rgba(15,47,42,0.20). Plus icon 18 pt and "New goal" 16 pt weight 500 #0E3B33, 10 pt gap, centered.

### 4.34 Segmented switch (Activity)
Margin 16 / 18 / 0. Container padding 4, corner 22, fill rgba(15,47,42,0.08). Two equal options, each 38 tall, corner 18, label 14 pt, tracking -0.01em. Selected: fill #FFFFFF, weight 500, text #0F2F2A, shadow 0 4 10 -6 rgba(15,47,42,0.45). Unselected: text #6C8079. The white pill slides between options (see motion 13).

### 4.35 Insights hero
The hero card style (4.4): forest gradient, corner 34, inset 1 pt rgba(201,162,93,0.55), shadow 0 22 34 -22 rgba(10,46,40,0.7), sheen as in 4.4. Margin 14 / 18 / 0, padding 22 / 22 / 18, text white.
- Top row: "Spent in November" 14 pt white 70% at left. Toggle at right: container padding 3, corner 15, fill rgba(255,255,255,0.12). Options "Daily" and "6 months": height 26, padding 0 11, corner 13, 12.5 pt. Selected: fill rgba(255,255,255,0.95), text #0F2F2A, weight 500. Unselected: white 75%.
- Amount row, margin-top 6: "$604" 44 pt weight 200, tracking -0.045em, line height 1.05, tabular. At right, baseline aligned with 5 pt bottom padding: "$36 under plan" 13.5 pt #B7DE8A.
- Chart, margin-top 14, width 306 (hero inner width), drawn from a 306 x 114 box.
  - Daily: 30 slots, slot = 302 / 30, bar width 62% of the slot, top corners 2. Plot height 92 pt = $190. Bars above the even pace ($53.33): #B7DE8A. Bars at or below: rgba(183,222,138,0.36). Future days: 2 pt rgba(255,255,255,0.18) stubs. Even pace line: 1 pt #C9A25D, dash 3 3, label "Even pace, $53 a day" 10 pt weight 500 #E3C58A starting at slot 13.5, 6 pt above the line. Peak label "$164" 10.5 pt weight 500 white, 5 pt above the Nov 8 bar. X labels at y 110: "Nov 1" left, "Today" (white, weight 500) centered under day 12, "Nov 30" right, 10.5 pt white 55%.
  - 6 months: 6 slots of (306 - 34) / 6, bar width 28, corner 4, plot height 92 pt = $1,800. Past months fill rgba(255,255,255,0.22) with the total inside the top (9.5 pt white 85%, 13 pt below the top). November: dashed outline #B7DE8A 1.3 pt (dash 3 3) to $1,510 with "1,510" inside the top (9.5 pt white, weight 500), solid #B7DE8A bar to $604. Plan line at $1,600: 1 pt #C9A25D dash 3 3 with "Plan $1,600" 10 pt weight 500 #E3C58A right aligned 5 pt above it. Month labels 10.5 pt white 55% (Nov white weight 500).
- Stats row, margin-top 16, padding-top 14, 0.5 pt rgba(255,255,255,0.16) on top, three equal columns. Value 20 pt weight 300 tracking -0.03em tabular. Label 12 pt white 62%, margin-top 1. Daily: "$50" a day so far, "$53" even pace, "$1,510" on pace to finish. 6 months: "$1,372" monthly average, "$1,300" last month, "$1,510" on pace for Nov.

### 4.36 Section label (card pages)
Padding 24 / 26 / 0 (26 above Recent). Row, space-between, baseline. Title 18 pt weight 500, tracking -0.02em. Right text 14 pt weight 500 #0E3B33.

### 4.37 Insight card and bar rows
Card: margin 10 / 18 / 0, padding 18 / 20 / 16, corner 28, glass (same fill, edges and shadow as 4.31). Title 16.5 pt weight 500, tracking -0.02em, line height 1.25. Visual margin-top 4. Body margin-top 11, 13.5 pt #6C8079, line height 1.45.
- Bar row: margin-top 9, gap 10. Label 12.5 pt #6C8079, width 84, one line. Track flexible, height 10, corner 5, fill rgba(15,47,42,0.08), fill color per card. Value 13.5 pt weight 500, tabular, width 74, right aligned, one line. Widths are the value divided by the largest value in the card.
- Weekends card: Weekdays "$39 a day" #0E3B33; Weekends "$85 a day" #C9A25D.
- Groceries card: This month "$238" #0E3B33; Usual by now "$202" rgba(15,47,42,0.28).
- Projection track (Dining card): margin-top 14, height 10, corner 5, fill rgba(15,47,42,0.08). Solid #0E3B33 to 42%. Outline only (1.3 pt #0E3B33 at 55% opacity) to 86.7%, drawn under the solid fill. Labels row margin-top 8, height 16, 12 pt #6C8079: "$126 now" at left, "About $260 by Nov 30" centered at 55%, "$300" at right.

### 4.38 Where it went card
Card as 4.37, padding 18 / 20 / 6, margin-top 14. Header row: "Where it went" 17 pt weight 500 tracking -0.02em, right "$32 below your usual" 13 pt #6C8079. Split bar: margin-top 14, height 10, gap 3, one segment per category sorted high to low, flex proportional to spend, corner 5. Rows (margin-top 4): padding 12 vertical, 0.5 pt hairline between, gap 12. Dot 10 pt in the category color, name 16 pt weight 500 (flex), delta 12.5 pt ("+$36 vs usual" #9A7633 when above, "−$26 vs usual" #2F7A55 when below), amount 16 pt tabular, width 48, right aligned.
Category colors (everywhere): Groceries #2F7A55, Dining #7CC3A0, Shopping #B7DE8A, Transport #E3C58A, Other #9FB8AE, Goals and buffer #C9A25D.

### 4.39 Recent card
Card as 4.37, margin-top 10, padding 8 / 20 / 0. Three transaction rows (4.6) with the first row pulled up 4 pt. Footer: 0.5 pt hairline on top, padding 13 / 0 / 11, centered, gap 8: "See all transactions" 14.5 pt weight 500 #0E3B33 and an 8 x 14 chevron in #0E3B33 (stroke 1.6).

### 4.40 Budgets hero and plan bar
Hero card style as 4.35, padding 22 / 24 / 20.
- Top row: "Monthly plan" 14 pt white 70%. Pill "Edit plan" at right: height 30, padding 0 13, corner 15, inset 1 pt rgba(201,162,93,0.7), sliders glyph 14 pt white, 13 pt weight 500 white, 6 pt gap.
- "$1,600" 46 pt weight 200, tracking -0.045em, margin-top 2.
- Plan bar, margin-top 16: height 12, gap 3, corner 6 per segment, flex proportional to each budget, in the category colors. When the rows add up to more than the plan the bar is drawn over the total and a 1.5 pt wide, 20 pt tall white tick (4 pt above the bar) marks the plan edge.
- Status line, margin-top 14, 13.5 pt. Balanced: white 85%, an 18 pt #B7DE8A circle with a 12 pt #0E3B33 check, 8 pt gap, "Every dollar has a job. Nothing is unassigned." Over plan: color #F0D9A6, an 18 pt #E3C58A circle with "!" (12 pt, weight 700, #0E3B33), "$40 more than your plan. Take it from another row."

### 4.41 Budget card (stepper and slider)
Card: margin 10 / 18 / 0, padding 16 / 18 / 15, corner 28, glass as 4.31. Hot state (the row that was just changed): add inset 1.5 pt #C9A25D.
- Top row: dot 10 pt (category color) and name 16.5 pt weight 500, tracking -0.02em, gap 10. Stepper at right: container padding 3, corner 19, fill rgba(15,47,42,0.07) (hot: rgba(201,162,93,0.22)), gap 2. Buttons 32 x 32 circles, fill white, shadow 0 3 8 -4 rgba(15,47,42,0.4), glyph "−" or "+" 19 pt weight 300. Value 16 pt weight 500, tabular, min width 58, centered. Step $10. Tapping the value opens 15.
- Slider, margin-top 16: track height 8, corner 4, fill rgba(15,47,42,0.08). Scale is $0 to $600 across the full width for every row. Budget fill rgba(15,47,42,0.18) (hot: rgba(201,162,93,0.5)) from 0 to the budget. Spent fill #0E3B33 from 0 to the spent amount. Handle 24 pt circle, white, ring 1.5 pt #0E3B33 (hot: #C9A25D), shadow 0 4 8 -3 rgba(15,47,42,0.5), centered on the budget end. Dragging snaps to $10.
- Caption, margin-top 11, 12.5 pt #6C8079, space-between: "$238 spent, $212 left" at left; at right, when the amount was changed, "+$40" (or "−$40") weight 500 #9A7633. Goals and buffer has no spent fill and the caption "Set aside before you spend".

### 4.42 Add a category button
Margin 12 / 18 / 0, height 56, corner 28, inset 1.5 pt rgba(15,47,42,0.20). Plus glyph 18 pt and "Add a category" 16 pt weight 500 #0E3B33, gap 10, centered.

### 4.43 Action bar (Budgets while adjusting)
Pinned 30 pt above the bottom, 18 pt side margins, z above the content. Padding 10, corner 34, gap 10, fill rgba(255,255,255,0.86), 0.5 pt rgba(15,47,42,0.14) edge, shadow 0 18 30 -16 rgba(15,47,42,0.5). "Undo": width 110, height 52, corner 26, inset 1 pt hairline, 16 pt weight 500. "Save changes": flexible, height 52, corner 26, fill #0E3B33, inset 0.5 pt rgba(201,162,93,0.5), white 16 pt weight 500. The tab bar is hidden while this bar is shown.

### 4.44 Fix card
Card as 4.37, margin-top 12, padding 16 / 18 / 16. Title 15 pt weight 500. Chips margin-top 10, wrap, gap 8, height 34, padding 0 14, corner 17, 13.5 pt. Suggested chip: fill #0E3B33, white, weight 500. Other chips: inset 1 pt hairline. "Raise plan to $1,640": inset 1 pt #C9A25D, text #9A7633. The suggested chip is the row with the most room (budget minus spent).

### 4.45 Search field and filter button
Margin 14 / 18 / 0, gap 10. Field: flexible, height 46, corner 23, fill rgba(255,255,255,0.70), inset 1 pt hairline, padding 0 16, gap 10, magnifier 17 pt #5E726C, placeholder "Search merchants" 15 pt #5E726C. Filter button: 46 x 46 circle, same fill and ring, sliders glyph 19 pt #0F2F2A. Chips below (4.19) use fill rgba(255,255,255,0.55) when unselected and sit at 12 pt above and 18 pt side padding.

### 4.46 Day card
Card: margin 12 / 18 / 0, padding 14 / 20 / 4, corner 28, glass as 4.31. Header row: day 15 pt weight 500, day total 13.5 pt #6C8079 tabular. Rows (4.6, margin-top 4) with the first row having no top hairline.


### Navigation map
- Tabs: Home (01), Ask (18), Activity (09 Insights, 12 Budgets), Goals (20). Floating tab bar (4.11) on top level screens and on pushed screens that show it (see the checklist in section 9).
- Home: hero to 02; Coming up row to 03; All bills to 17; See how to 05; November block to 09; Recent row to 10; See all to 14; This week to 07; Ask pill to 18; menu button to 27.
- 05 Adjust to 06; 06 Next payday to 16; 09 and 12 switch each other in place; 09 6 months toggle to 11; 12 stepper amount or Edit plan to 15; 12 any change to 13, 13 Save or Undo back to 12; 03 Edit to 04.
- 09 See all to 14; 09 Recent row to 10; 09 Where it went row to 08; 14 row to 10; 14 filter button to 33; 10 Category Change to 31; 10 See all purchases to 32; 10 Always sort link asks once.
- 18 suggestion to 19; 18 See Pro to 45; 19 limit reached to 47.
- 20 goal to 21; 21 Edit to 22; 20 New goal to 23.
- 27 rows: Your numbers 06, Budgets 12, Accounts 24, Alerts 28, Privacy 29, Paevos Pro 49, Sign out to 37.
- 24 account to 25; 24 needs attention to 26; 29 Delete to 30 to 37.
- States: 34 when no account, 35 while loading, 36 when offline.

## 5. Screens

Each screen below lists order, copy and tap targets. Exact positions are in the redline file with the same name.

### 01 Home (`01-Home`)
Scroll screen, 1668 pt tall in the reference. Tab: Home active.
Order and spacing:
1. Header with logo and menu (4.1) and date line.
2. Hero card (4.4).
3. Section "Coming up", right link "All bills". Rows: shield "Car insurance" subline "Tomorrow • Checking after $3,276" amount "−$142" (gold variant icon); receipt "Spotify" "Sun, Nov 15" "−$12"; phone "Phone" "Tue, Nov 17" "−$58". Then a right-aligned line, padding 4 / 24 / 0: "Around $83 a day until payday." in 13.5 pt #6C8079 followed by "See how" 14.5 pt weight 500 #0E3B33. Do not show $83 anywhere else on Home. It must not be a tile, card or large number.
4. November block: padding 26 / 24 / 0. Header "November" left, "$36 under plan" right (13.5 pt #6C8079). Amount "$604" 34 pt weight 200 tracking -1.36 then "of $1,600" 14 pt #6C8079. Cushion chart (4.12) margin-top 16, caption.
5. Section "Recent", right link "See all". Rows: fork "Starbucks" "Dining • Pending" "−$12.00"; cart "Ralphs" "Groceries • Thu" "−$38.20"; fork "Chipotle" "Dining • Wed" "−$18.40".
6. This week block: padding 26 / 24 / 0. Header "This week" left, "Mon to Thu" right. "$172" 34 pt weight 200 then "$102 less than $274" 14 pt #6C8079 (gap 10, baseline). Note with gold rule, margin-top 12, 14.5 pt: "Dining drove it. Two meals out, $30, against five, $96. At this pace Dining ends November near $260, under your $300."
7. Ask pill (4.10), then "Synced just now" centered 12.5 pt #6C8079 (padding 16 / 24 / 140).
Taps: menu button to Settings. Hero to 02. Coming up first row to 03. "All bills" to Bills. "See how" to 05. November block to 09 (Activity, Insights). Recent row to 10. "See all" to 14 (All transactions). This week block to 07. Ask pill to the Ask tab.

### 02 Balance history (`02-Balance-history`)
Pushed from Home hero. Tab bar shown. Title "Checking", subtitle "••2210 at Chase". Big number "$3,418" with unit "available now", under it "Up $88 this week" 14 pt #2F7A55. Range tabs, chart (4.12). kv rows: "Highest, Nov 2" $4,830; "Lowest, Oct 30" $2,380; "Average" $3,214 (padding-top 14). Section "Accounts": kv rows "Checking ••2210" $3,418; "Savings ••8841" $2,490; "Card ••4821" owe $742; "Card ••0937" owe $315; total row "All accounts" $5,908 (emphasis). Section "Large moves": bank "Paycheck" "Income • Nov 2" "+$2,450"; calendar "Rent" "Housing • Nov 3" "−$1,200".

### 03 Payment details (`03-Payment-details`)
Pushed from a Coming up row. Title "Car insurance", subtitle "Expected payment". Big "$142", note "Fri, Nov 13 • From Checking ••2210". kv: "Checking now" $3,418; "After payment" $3,276 (emphasis). Section "Details": "Repeats" "Monthly, on the 13th"; "Last paid" "Oct 13, $142"; "Seen in your history" "6 payments"; "Category" "Insurance". Note with gold rule (14 pt, #6C8079, padding-top 22): "Paevos spotted this from your past payments. It does not pay bills or move money. It only plans around it." Primary button "Edit expected payment" (padding-top 26), below it centered link "Stop expecting this" (14 pt gap).

### 04 Edit payment (`04-Edit-payment`)
Pushed over 03. No tab bar. Title "Edit payment", subtitle "Car insurance". Field rows: Name "Car insurance"; Amount "$142"; Next date "Fri, Nov 13"; Repeats "Monthly"; From "Checking ••2210". Switch row "Plan around this", subline "Counts toward your suggestion", on. Line 13.5 pt #6C8079: "After payment, checking would be $3,276." Buttons "Save" (primary) and "Cancel" (secondary), 12 pt apart.

### 05 Daily guide sheet (`05-Daily-guide-sheet`)
Sheet over Home (4.15). Label "Today's guide" 15 pt #6C8079. Big number "$83" 54 pt weight 200 tracking -2.7, then "a day until payday on Dec 2. A guide, not a limit." 14 pt #6C8079. kv rows (margin-top 18): "Checking now" $3,418; "Expected payments" −$642 with subline "Insurance, Spotify, phone, card payments"; "Buffer you keep" −$1,116; "Left until payday" $1,660 (emphasis); "Days to payday" "÷ 20". Footnote 13 pt #6C8079 line height 1.45: "Pending purchases can change this. Paevos plans with your numbers and never moves money." Buttons side by side: "Adjust" (secondary) and "Review payments" (primary). Math must be computed from live data: 3,418 minus 642 minus 1,116 = 1,660, divided by 20 days, rounded to the nearest dollar.

### 06 Your numbers (`06-Your-numbers`)
Pushed from "Adjust". No tab bar. Title "Your numbers", subtitle "These shape the guide". Field rows: Buffer $1,116; Next payday Dec 2, 2026; Expected income $2,450. Switch row "Plan around expected payments", subline "Insurance, Spotify, phone, cards", on. Section "Preview": "$83" 30 pt weight 200 then "a day" 14 pt, and note 13.5 pt "These settings change the guide only. They do not move money." Buttons Save and Cancel.

### 07 This week (`07-This-week`)
Pushed from Home. Title "This week", subtitle "Mon, Nov 9 to Thu, Nov 12". Big "$172". Note "$102 less than the same days last week, $274". Section "By category" with legend and four bar rows (4.12): Dining 30 vs 96 (−$66); Groceries 114 vs 118 (−$4); Shopping 22 vs 46 (−$24); Transport 6 vs 14 (−$8). Section "Purchases", right "6 this week": Starbucks Dining • Thu −$12.00; Ralphs Groceries • Thu −$38.20; Chipotle Dining • Wed −$18.40; Whole Foods Groceries • Tue −$76.10; Metro Transport • Tue −$6.00; Target Shopping • Mon −$21.60. Tapping the Dining bar row opens 08.

### 08 Dining (`08-Dining`)
Title "Dining", subtitle "Mon, Nov 9 to Thu, Nov 12". Big "$30" with unit "2 purchases". Note "$66 less than the same days last week, $96". Note with gold rule (padding-top 22): "Last week was five meals out. This week, two. At this pace Dining ends November near $260, under your $300." Section "November": "$126" 30 pt weight 200 then "of $300" 14 pt, "42%" right 13.5 pt #6C8079, progress track at 42%. Section "Purchases", right "2 this week": Starbucks, Chipotle rows. Ask pill "Ask Paevos about dining".

### 09 Activity, Insights (default view) (`09-Activity-Insights`)
Tab 3 (Activity). Tab bar shown, Activity active. Scroll, about 1700 pt.
Order and spacing:
1. Logo bar (4.1), then tab header (4.16): title "Activity", no subtitle.
2. Segmented switch (4.34), margin-top 16: Insights (selected), Budgets.
3. Insights hero (4.35), margin-top 14: "Spent in November" and the Daily / 6 months toggle (Daily selected), "$604" and "$36 under plan", the dark daily chart, then three stats: "$50 a day so far", "$53 even pace", "$1,510 on pace to finish".
4. Section label (4.36) "Paevos noticed", padding-top 24, no right text.
5. Insight card 1 (4.37): "Weekends cost you twice as much". Bars: Weekdays $39 a day (forest, 39 of 85), Weekends $85 a day (gold, full). Body: "Nov 8 alone was $164. Your weekday spending is steady."
6. Insight card 2: "Groceries is running ahead of usual". Bars: This month $238 (forest, full), Usual by now $202 (rgba(15,47,42,0.28), 202 of 238). Body: "You still have $212 left, about $12 a day until Nov 30."
7. Insight card 3: "Dining is where you are saving". Track with a solid forest fill to 42% ($126), an outlined projection to 86.7% (about $260), labels "$126 now", "About $260 by Nov 30", "$300". Body: "Two meals out this week against five last week."
8. Where it went card (4.38), margin-top 14: header "Where it went" and "$32 below your usual", split bar, then five rows high to low: Groceries +$36 vs usual $238; Dining −$26 vs usual $126; Shopping −$16 vs usual $112; Other −$14 vs usual $82; Transport −$12 vs usual $46.
9. Section label "Recent", right "See all", padding-top 26. Recent card (4.39): Starbucks Dining • Pending −$12.00; Ralphs Groceries • Thu −$38.20; Chipotle Dining • Wed −$18.40; footer "See all transactions" with a forest chevron.
10. Bottom spacer 130 pt above the tab bar.
Taps: Budgets switch shows 12 in place (no push). 6 months toggle shows 11. A recent row opens 10. "See all" and "See all transactions" push 14. A "Where it went" row opens 08 for that category. The insight cards are not tappable.

### 10 Transaction detail (`10-Transaction-detail`)
Title "Chipotle", subtitle "Wed, Nov 11 • Posted". Big "−$18.40". Section "Details": "Account" "Card ••4821"; "Category" "Dining" plus link "Change"; "Date" "Wed, Nov 11"; "Status" "Posted". Section "How Paevos sorted it": 14.5 pt #6C8079 line height 1.5: "Your bank labels this as Food and Drink, restaurant. Paevos files it under Dining. If you change it, Paevos remembers for Chipotle." Section "Note": note field "Add a note". Two text links stacked, gap 14, 15 pt weight 500 #0E3B33: "Always sort Chipotle as Dining", "See all Chipotle purchases".

### 11 Activity, Insights with 6 months (`11-Activity-Insights-6-months`)
Same screen as 09 with the hero toggle on 6 months. Scroll, about 1700 pt.
Order and spacing:
1. Everything below the hero is identical to 09.
2. Hero chart swaps to the dark six month chart (4.35): five past months as rgba(255,255,255,0.22) bars with their totals inside the top (1,455 1,386 1,318 1,402 1,300), November as a dashed lime outline to $1,510 with a solid lime bar to $604, dashed gold plan line "Plan $1,600" above the bars.
3. Stats row: "$1,372 monthly average", "$1,300 last month", "$1,510 on pace for Nov".
Taps: Daily toggle returns to 09. Tapping a month bar is not designed (section 8).

### 12 Activity, Budgets (`12-Activity-Budgets`)
Tab 3 (Activity), Budgets view. Tab bar shown, Activity active. Scroll, about 1500 pt.
Order and spacing:
1. Logo bar, tab header "Activity", segmented switch (4.34) with Budgets selected.
2. Budgets hero (4.40): "Monthly plan" with an "Edit plan" pill, "$1,600", the plan split bar (six segments: 450 / 300 / 250 / 200 / 190 / 210 in the category colors), status line "Every dollar has a job. Nothing is unassigned." with a lime check.
3. Section label "Where it goes", right "Drag or tap + and −", padding-top 22.
4. Six budget cards (4.41), 10 pt apart: Groceries $450 (238 spent, 212 left), Dining $300 (126, 174), Shopping $250 (112, 138), Transport $200 (46, 154), Other $190 (82, 108), Goals and buffer $210 (caption "Set aside before you spend", no spent fill).
5. Add a category button (4.42), margin-top 12.
6. Footnote, padding-top 14, 12.5 pt #6C8079: "The dark part of each bar is what you have spent so far. Moving money here never moves real money."
Taps: Stepper and slider edit in place and change the screen to 13. Tapping the amount in a stepper opens 15 for that row. Edit plan opens 15 titled Monthly plan. Add a category: see section 8. Insights switch shows 09.

### 13 Activity, Budgets while adjusting (`13-Activity-Budgets-adjusting`)
State of 12 after any row changes and the rows no longer add up to the plan. Tab bar hidden, the action bar (4.43) is pinned instead. Scroll, about 1600 pt.
Order and spacing:
1. Same top as 12. Hero status line becomes a warning (4.40): "$40 more than your plan. Take it from another row." The plan bar shows the extra $40 and a white tick at the plan edge.
2. Fix card (4.44), margin-top 12: "Where should the $40 come from?" with chips "Shopping −$40" (suggested, filled), "Other −$40", "Goals and buffer −$40", "Raise plan to $1,640" (gold outline).
3. Section label "Where it goes" without right text.
4. Budget cards as in 12. The changed row is hot (4.41): Dining shows $340, gold ring on the card, gold tinted stepper, handle and fill in gold, caption "$126 spent, $214 left" and "+$40" at right.
5. Action bar (4.43) pinned 30 pt above the bottom: Undo and Save changes.
Taps: A suggestion chip moves that amount out of that row and returns to 12 style with the new numbers. Raise plan to $1,640 changes the plan and clears the warning. Undo restores the last saved budgets and returns to 12. Save changes writes the budgets (see section 6) and returns to 12.

### 14 All transactions (`14-All-transactions`)
Pushed from 09 (See all) and from Home (Recent, See all). Tab bar shown, Activity active. Scroll, about 1020 pt.
Order and spacing:
1. Header detail (4.2): title "Transactions", subtitle "All accounts, November".
2. Search field and filter button (4.45), margin-top 14. Chips row (4.19) All (selected), Dining, Groceries, Transport, Shopping, scrolling sideways.
3. Group by control, margin 14 / 24 / 0: "Group by" 13.5 pt #6C8079 at left, text tabs (4.20) Day (selected), Merchant at right.
4. Day cards (4.46), 12 pt apart: Thu, Nov 12 −$50.20 (Starbucks Dining • Pending −$12.00, Ralphs Groceries • Posted −$38.20); Wed, Nov 11 −$18.40 (Chipotle); Tue, Nov 10 −$82.10 (Whole Foods −$76.10, Metro −$6.00); Mon, Nov 9 −$21.60 (Target).
Taps: Row opens 10. Filter button opens 33. Group by Merchant is not designed (section 8). Back returns to the previous screen.

### 15 Set a budget (`15-Set-a-budget`)
Presented from 12 (tap the amount in a stepper) and from Edit plan (then the top label reads Monthly plan and the amount starts at $1,600). Full screen with its own keypad. No tab bar.
Order and spacing:
1. Top row: close button (40 pt white circle, X) left, category name "Dining" centered 15 pt #6C8079.
2. Question, 25 pt weight 300, tracking -0.03em, line height 1.2: "How much do you want to spend on Dining each month?" (padding-top 30).
3. Amount "$300" 64 pt weight 200 tracking -0.05em with a 2 pt wide, 52 pt tall forest cursor 4 pt after the last digit. Below, 14 pt #6C8079: "You spent $291 a month on average over the last three months."
4. Note with gold rule, padding-top 22: "This leaves $210 for goals and buffer. Your plan stays at $1,600."
5. Keypad panel pinned to the bottom (4.23): fill rgba(255,255,255,0.55), top corners 30, 1 pt hairline on top, padding 12 / 24 / 30. Primary button "Save" first, then the 3 x 4 keypad.
Taps: Save returns to 12 with the new amount (and to 13 if the rows no longer add up). Close returns without saving. The note recomputes live from the typed amount.

### 16 Payday (`16-Payday`)
Pushed from 06 Your numbers, Next payday, and from Settings. No tab bar.
Order and spacing:
1. Header detail: title "Payday", subtitle "Sets when your month resets".
2. Field rows (4.13): How often "Monthly"; Date "The 2nd"; Expected amount "$2,450".
3. Section "If the 2nd is not a working day". Radio rows (4.18): "The last working day before" subline "Most people choose this" (selected); "The first working day after" subline "Wait for it to land"; "Always on the 2nd" subline "Even on weekends".
4. Section "Next payday": "Wed, Dec 2" 30 pt weight 200, then 13.5 pt #6C8079: "20 days away. This is the date the daily guide counts down to."
5. Buttons Save and Cancel, padding-top 28.
Taps: Save returns and refreshes the daily guide.

### 17 Bills, coming up (`17-Bills-coming-up`)
Pushed from Home, "All bills". Tab bar shown, Home active. About 915 pt.
Order and spacing:
1. Header detail: title "Coming up", subtitle "Before payday, Dec 2".
2. Big number "$642" with unit "expected". Line: "Checking would be $2,776 after these. Paevos plans around them."
3. Section "This week", right "$212": shield "Car insurance" "Fri, Nov 13 • Checking ••2210" −$142; receipt "Spotify" "Sun, Nov 15" −$12; phone "Phone" "Tue, Nov 17" −$58.
4. Section "Next week", right "$430": card "Card ••4821" "Fri, Nov 20 • Payment you set" −$250; card "Card ••0937" "Mon, Nov 23 • Payment you set" −$180.
5. Note with gold rule, padding-top 22: "Paevos found these in your past payments. It does not pay bills." Then link "Add an expected payment" (14.5 pt weight 500 #0E3B33, padding-top 18).
Taps: Tap a row to open 03. "Add an expected payment" opens 04 empty.

### 18 Ask, start (`18-Ask-start`)
Tab 2 (Ask). Tab bar shown, Ask active. Composer pinned above the tab bar.
Order and spacing:
1. Logo bar (4.1) and tab header (4.16): title "Ask", subtitle "Check a purchase, a bill, or your month."
2. Usage line, 12.5 pt #6C8079, padding-top 8: "3 of 5 free checks left this week. " then link "See Pro". Free-tier numbers are drafts, see the Pro doc.
3. Section "Try asking". Rows with the chat glyph: "Can I afford a $120 jacket?" "Uses your balance and payments"; "What is coming before payday?" "Your expected payments"; "How much can I spend this weekend?" "Based on your daily guide".
4. Section "Recent": "Is my Dining budget on track?" "Yesterday"; "When does my insurance come out?" "Mon".
5. Composer (4.26): "Ask Paevos".
Taps: Tap a suggestion to send it and open 19. See Pro opens 45.

### 19 Ask, thread (`19-Ask-thread`)
Opens from 18. Tab bar shown, Ask active.
Order and spacing:
1. Logo bar and title "Ask".
2. User message, right aligned, padding-top 22: forest bubble, white 15.5 pt, padding 12 / 16, corners 22 22 6 22, max width 78%. Text: "Can I afford a $120 jacket?"
3. Answer, padding-top 22, 16.5 pt line height 1.5: "Yes. After your $142 car insurance on Friday you would still have $3,156 in checking, and your daily guide only moves from $83 to $77." The two money values that matter ("$3,156") are weight 500.
4. Label "What Paevos used" 13.5 pt #6C8079, then key value rows (4.7): Checking now $3,418; Car insurance, Fri Nov 13 −$142; The jacket −$120; Checking after $3,156 (emphasis).
5. Follow ups, padding-top 20, gap 14, links (4.9 link): "What if it is $200?", "Show my Shopping budget".
6. Composer: "Ask a follow up".
Taps: Answers are generated from the user's real numbers only. Never show a number the data does not support. A follow up link sends that text as the next message. When the weekly limit is hit, show Pro 3 (47).

### 20 Goals (`20-Goals`)
Tab 4 (Goals). Tab bar shown, Goals active. Scroll, about 1216 pt.
Order and spacing:
1. Logo bar and tab header: title "Goals".
2. Big number "$3,110" with unit "saved toward goals". Line: "$210 a month from your plan goes to goals and buffer."
3. Section "Saving" (padding-top 22). Goal cards (4.31), 12 pt apart: "Emergency fund" $2,490 of $5,000, ring 50%, status "On track for Aug 2028", footer "$120 a month" and "Savings ••8841"; "Trip to Japan" $620 of $1,800, ring 34%, status "On track for Dec 2027", footer "$90 a month" and "Savings ••8841".
4. Section "Paying down" (padding-top 24). Debt card (4.32), the one dark card on this screen: "You owe" 14 pt, "$1,057" 46 pt weight 200, "$186 less than Oct 14" 13.5 pt lime. Two rows: "Card ••4821" $742 owed, bar 120 of 862 paid down; "Card ••0937" $315 owed, bar 66 of 381 paid down.
5. Add card (4.33): dashed-look outlined capsule, 64 pt tall, plus icon and "New goal" 16 pt weight 500 #0E3B33.
Taps: Tap a goal card to open 21. Tap the debt card to open Accounts (24) filtered to cards. New goal opens 23.

### 21 Goal detail (`21-Goal-detail`)
Pushed from 20. Tab bar shown, Goals active. About 977 pt.
Order and spacing:
1. Header detail: title "Emergency fund", subtitle "Savings ••8841".
2. Big number "$2,490" with unit "of $5,000". Line: "Halfway. At $120 a month you reach it around Aug 2028."
3. Goal chart (4.22), padding 20 / 24 / 0.
4. Section "Details": Set aside each month $120; Account Savings ••8841; Target $5,000; Reached Aug 2028.
5. Note with gold rule: "Paevos tracks this goal. It does not move money. Make the transfer in your bank."
6. Secondary-style primary button "Edit goal" (4.9 primary), padding-top 22.
Taps: Edit goal opens 22.

### 22 Edit goal (`22-Goal-edit`)
Pushed from 21. No tab bar.
Order and spacing:
1. Header detail: title "Edit goal", subtitle "Emergency fund".
2. Field rows: Name "Emergency fund"; Target "$5,000"; Set aside each month "$120"; Account "Savings ••8841".
3. Line 13.5 pt #6C8079: "At $120 a month you reach $5,000 around Aug 2028." (recomputed live).
4. Buttons Save and Cancel, padding-top 28.
5. Centered text "Delete goal" 14.5 pt weight 500, destructive color #A8412C, padding-top 22. Tapping it asks to confirm with a system alert.
Taps: Save returns to 21.

### 23 New goal (`23-Goal-new`)
Pushed from 20, New goal. No tab bar.
Order and spacing:
1. Header detail: title "New goal", subtitle "Takes a minute".
2. Question 22 pt weight 300 tracking -0.025em: "What are you working toward?"
3. Radio rows: "Save for something" "A trip, a fund, a purchase" (selected); "Pay down what I owe" "Cards and loans".
4. Field rows: Name (placeholder "Trip to Japan" in #7A8C86), Target "$1,800", Set aside each month "$90".
5. Line 13.5 pt #6C8079: "That would reach $1,800 around Dec 2027, and leaves $120 of your $210 for other goals."
6. Primary button "Add goal", padding-top 26.
Taps: Add goal returns to 20 with the goal added.

### 24 Accounts (`24-Accounts`)
Pushed from Settings, Accounts. No tab bar.
Order and spacing:
1. Header detail: title "Accounts", subtitle "Read-only through Plaid".
2. Big number "$5,908" with unit "in cash". Line: "You owe $1,057 on two cards."
3. Section "Cash": bank "Checking ••2210" "Chase • Synced 9:41 AM" $3,418; bank "Savings ••8841" "Chase • Synced 9:41 AM" $2,490.
4. Section "You owe": card "Card ••4821" "Chase • Synced 9:41 AM" $742; card "Card ••0937" "Chase • Synced 9:41 AM" $315.
5. Add row: hairline circle with plus, "Connect another bank" 16 pt weight 500 #0E3B33. This is the single gate point for the number of banks (Free is limited, see Pro).
Taps: Tap an account to open 25. Connect another bank opens Plaid Link. A bank that needs attention shows a gold glyph row and opens 26.

### 25 Account detail (`25-Account-detail`)
Pushed from 24. No tab bar.
Order and spacing:
1. Header detail: title "Card ••4821", subtitle "Chase".
2. Big number "$742" with unit "owed". Line: "Synced today at 9:41 AM".
3. Section "Details": Payment you expect "$250 on Fri, Nov 20"; Type "Credit card"; Last four "4821". Only show rows the bank actually provides.
4. Switch row "Include in my budget", subline "Counts in your plan and daily guide", on.
5. Section "Recent", right "See all": Chipotle (Dining • Wed, −$18.40), Target (Shopping • Mon, −$21.60).
6. Text "Remove this account" 14.5 pt weight 500 #A8412C, padding-top 22.
Taps: Remove asks to confirm, then unlinks the account in Plaid and deletes its data in Paevos.

### 26 Sign in again (`26-Sign-in-again`)
From Accounts or a Home banner when Plaid returns ITEM_LOGIN_REQUIRED. No tab bar.
Order and spacing:
1. Header detail: title "Chase", subtitle "Needs you to sign in again".
2. Statement 25 pt weight 300 tracking -0.03em, line height 1.2: "Your bank asked Paevos to check it is still you."
3. Key value rows: Opens "Chase's own sign in page"; Paevos sees "Never your password"; Money "Nothing moves".
4. Note with gold rule: "Until you sign in, Paevos shows your last numbers from Nov 12 at 9:41 AM."
5. Primary button "Sign in to Chase", then centered link "Not now".
Taps: Sign in launches Plaid Link in update mode. Success returns to 24 and refreshes.

### 27 Settings (`27-Settings`)
Presented from the Home menu button. Pushed screen, no tab bar. About 978 pt.
Order and spacing:
1. Header detail: title "Settings". Profile row: 52 pt hairline circle with the user glyph, "Hamza" 18 pt weight 500, "Signed in with Apple" 13 pt #6C8079, hairline under.
2. Section "Your plan": Your numbers "Buffer, payday, income"; Budgets "Five categories"; Accounts "Chase, 4 accounts". Each row has a chevron.
3. Section "Paevos": Alerts "Payments, pace, low balance"; Privacy and security "Face ID, your data"; Paevos Pro "Free plan".
4. Section "Help": Help "Questions and how it works"; Send feedback; Sign out (no chevron).
5. Footer 12.5 pt #6C8079: "Paevos reads your accounts through Plaid. It cannot move money." then "Paevos 1.0 (42)" (use the real version).
Taps: Your numbers opens 06. Budgets opens 14. Accounts opens 24. Alerts opens 28. Privacy opens 29. Paevos Pro opens 49 (Pro 5). Sign out returns to Welcome (37).

### 28 Alerts (`28-Alerts`)
Pushed from 27. No tab bar.
Order and spacing:
1. Header detail: title "Alerts", subtitle "Only when it matters".
2. Switch rows (4.13): "A payment is coming" "The day before" on; "You are over pace" "When you pass the even pace for 3 days" on; "Checking is low" "Below $100" on; "Weekly summary" "Mondays at 9:00 AM" off.
3. Note with gold rule, padding-top 20: "Alerts use notifications on this phone. Paevos never texts or emails."
Taps: Toggles save immediately. The first time one turns on, ask for notification permission.

### 29 Privacy and security (`29-Privacy-and-security`)
Pushed from 27. No tab bar.
Order and spacing:
1. Header detail: title "Privacy and security".
2. Switch rows: "Face ID" "Ask each time Paevos opens" on; "Hide balances on open" "Tap to reveal" off.
3. Section "Your data": export glyph "Export my data" "A file of your accounts and purchases" chevron; trash glyph "Delete my account and data" "Removes everything from Paevos" chevron.
4. Footer 13.5 pt #6C8079: "Paevos can read balances and transactions only. It cannot see your bank password or move money."
Taps: Export shares a file through the share sheet. Delete opens 30.

### 30 Delete confirm (`30-Delete-confirm`)
Sheet over 29. Large detent, top edge at y 420 (a short sheet). No tab bar.
Order and spacing:
1. Sheet (4.15) with title "Delete everything?" 19 pt weight 500 and the close button.
2. Body 15 pt #6C8079 line height 1.5, margin-top 14: "This removes your account, your plan, your goals and every connected bank from Paevos. It cannot be undone. Your bank accounts are not touched."
3. Destructive button "Delete everything" (4.25), margin-top 24. Secondary button "Cancel", margin-top 12.
Taps: Delete runs the account deletion, then returns to Welcome (37).

### 31 Category picker (`31-Category-picker`)
Sheet over 10, from Category "Change". Top edge at y 130.
Order and spacing:
1. Sheet with title "Category".
2. Rows with a 36 pt hairline glyph circle: Dining (fork, selected, check at right), Groceries (cart), Shopping (bag), Transport (bus), Housing (bank), Insurance (shield), Subscriptions (phone), Other (tag). Check icon is 20 pt, forest, stroke 2.
Taps: Picking a row closes the sheet and asks once "Always sort Chipotle as Dining?" through the link on 10.

### 32 Merchant history (`32-Merchant-history`)
Pushed from 10, "See all Chipotle purchases". No tab bar.
Order and spacing:
1. Header detail: title "Chipotle", subtitle "All purchases".
2. Big number "$247" with unit "in 2026". Line: "14 visits, $17.64 on average. Always sorted as Dining."
3. Day groups (same as 09): "Wed, Nov 11" "−$18.40"; "Tue, Nov 3" "−$16.80"; "Tue, Oct 27" "−$19.10". Each row fork "Chipotle" "Dining • Posted".
Taps: Tap a row to open 10.

### 33 Activity filters (`33-Activity-filters`)
Sheet over 09. Top edge at y 150.
Order and spacing:
1. Sheet with title "Filters".
2. Label "Account" 13.5 pt #6C8079 then chips (4.19): All (selected), Checking, Savings, Cards.
3. Label "Category" (margin-top 20): All, Dining (selected), Groceries (selected), Shopping, Transport.
4. Label "Date" (margin-top 20): Last 7 days, Last 30 days (selected), This month, Custom.
5. Primary button "Show 24 purchases" (margin-top 26), centered link "Reset" (margin-top 14).
Taps: The count in the button updates live. Reset clears every chip.

### 34 Empty, no bank yet (`34-Empty-no-bank`)
Home when no account is connected. Tab bar shown, Home active.
Order and spacing:
1. Logo bar and date line.
2. Centered block, padding-top 70: 84 pt circle, white 50% fill, 1 pt gold ring, coin mark inside. Statement 30 pt weight 200 tracking -0.04em, line height 1.1: "Connect a bank to see your money." Support 14.5 pt #6C8079, max width 280: "Paevos reads your balances and purchases. It never moves money."
3. Primary button "Connect a bank", centered link "Add by hand instead".
4. Two rows: eye glyph "Read-only" "See balances and purchases only"; lock glyph "Private" "Your data stays with you".
Taps: Connect a bank opens Plaid Link. Add by hand opens the Add account form (not designed, reuse 04 field layout).

### 35 Loading, skeleton (`35-Loading-skeleton`)
Home while the first sync loads. Tab bar shown.
Order and spacing:
1. Logo bar and date line.
2. Hero card at its normal size (292 pt tall) with skeleton blocks in white at 14% and 8% (4.28): a 36% wide label bar, a 62% wide number bar 46 pt tall, a full width chart block 82 pt tall, two footer bars.
3. Below, a 34% wide section title block 18 pt tall and three skeleton rows: 36 pt circle, two text bars (44% and 64% wide), an amount bar 46 x 14.
Taps: Blocks sweep with a light gradient, 1.4 s linear, repeat. When data arrives, cross fade to Home over 0.25 s. This is the only screen that loops motion.

### 36 Offline (`36-Offline`)
Home with no connection. Tab bar shown.
Order and spacing:
1. Logo bar and date line.
2. Banner row (4.27) padding 16 / 24 / 0: wifi glyph in goldText, title "You are offline", subline "Showing numbers from 9:41 AM", right link "Retry".
3. The normal hero card and Coming up block with the last cached data.
Taps: The banner disappears when the connection returns. Retry re-runs the sync. Never block the screen.

### 37 to 44 Onboarding (`37-Onb-1-Welcome` to `44-Onb-8-All-set`)
Eight steps from first open to Home: Welcome, Create account (Sign in with Apple is the system button, black), Connect (three trust points: Read-only, Private, Yours), Choose your bank (Plaid Link owns this screen in the real app, the design shows the hand-off), Accounts found (toggle "In budget" per account), Your plan (built from the last three months), Your goals (multi-select chips, no numbers), All set (the first read). The screenshots and redlines are the source of truth for copy and spacing. These were drawn in the earlier Mint Premier pass; colors, font and tokens are the same as everywhere else in this spec. No progress bar color other than forest and lime.

### 45 to 50 Pro (`45-Pro-1-Paywall` to `50-Pro-6-Where-Pro-shows-up`) and 51 alternative paywall
Rules: Pro is never a pop-up at launch, it appears only when the user taps something Pro includes. Every dismissible paywall has a visible close button. No free trial unless the product offers one. No user counts, star ratings or testimonials. Never say Paevos moves money. RevenueCat: entitlement id `pro`, offering `default`, two packages (yearly, monthly). Prices in the mockups ($48 a year, $6 a month) are placeholders. Free tier limits (1 bank, 5 checks a week, limited Ask, basic insights) are drafts: decide them before building and keep ONE gate point for how many banks can be linked.
- 45 Paywall: close, four benefits, two plan cards (yearly preselected), exact billing line, Restore purchases, Terms, Privacy.
- 46 Free and Pro comparison.
- 47 Limit reached in Ask: weekly checks used, resets Monday, buttons See Pro and Wait until Monday.
- 48 You are on Pro (receipt comes from Apple).
- 49 Plan in Settings: Pro shows current plan, Change plan, Manage in Apple ID, Restore purchases, Billing help (RevenueCat Customer Center). Free shows this week's usage and See Pro.
- 50 Where Pro shows up: locked inline row with a PRO tag, usage count in Ask, gate on Connect another bank.
- 51 Alternative paywall: forest hero card with "Paevos Pro", the line "See all of your money, with no limits.", price "$48" with "a year, about $4 a month". Section "Included with Pro": Every bank you use (Connect more than one); Ask without a weekly limit (Check any purchase, any time); Full insights and history (Every month, every category); Payment planning (Expected payments and the daily guide). Yearly and Monthly radio rows, primary "Continue", billing line "$48 is charged today to your Apple ID. It renews each year until you cancel in Settings.", links Restore purchases, Terms, Privacy. Pick 45 or 51, not both.

## 6. Data and logic

All money values in the mockups are sample data. In the app:
- Balances, bills and transactions come from Plaid (read only). Paevos never moves money, never pays a bill and never enforces a limit.
- Category is Paevos' own 5-category mapping: user rules first, Plaid's category second, Claude only for low confidence cases.
- "Expected payments" come from detected recurring transactions plus user edits (screens 03 and 04).
- Daily guide: (checking now minus expected payments until payday minus buffer) divided by days to payday. Show the rounded dollar value. This is a suggestion, not a budget.
- Cushion chart: cushion(day) = (monthly suggested total / days in month) x day minus cumulative spend. Start at 0. Projection: current average daily spend continued to month end.
- Week comparisons use the same weekdays and the same number of days in both weeks.
- Copy that states conclusions ("Dining drove it", "ends November near $260") is generated from the numbers. Never show a sentence the numbers do not support. If there is no clear driver, drop the note.

Added in v4:
- Budgets: category budgets come from the plan built in onboarding (Groceries $450, Dining $300, Shopping $250, Transport $200, Other $190 = $1,390). The plan ceiling is $1,600. Goals and buffer = plan minus the category budgets ($210).
- Daily bars and the six-month chart come from posted plus pending purchases, excluding bills and transfers. The even pace is the plan divided by days in the month ($1,600 / 30 = $53.33). Over pace means a day above that.
- Projection for the month: current average daily spend continued to month end ($1,510 in the sample).
- Goals: set aside amount is what the user chose. Reached date = remaining / monthly amount, rounded up to the month. Paevos never moves money for a goal. Account balance changes are only read.
- Ask: answers come from tools that read budgets, balances, expected payments and goals. The model never invents a figure and never moves money. Free usage is counted per week and resets Monday.
- Accounts: show only the fields the bank returns. Liabilities data (due dates, minimums) needs a separate Plaid product, verify coverage before showing it.
- Insights (v5): the even pace is the plan divided by days in the month. On pace to finish = average daily spend so far x days in the month. Usual by now = the average of the last three full months of spend in that category up to the same day of the month; hide the usual comparison until there are two full months. Weekday versus weekend = total spend on Mon to Fri days divided by those days, against Sat and Sun. Show at most three findings under "Paevos noticed", ranked by dollar impact, and drop any finding whose data is missing. The figures in the mockup (usual $202 and so on, $85 against $39) are sample values consistent with the sample data.
- Budgets (v5): the plan is the ceiling. Rows (five categories plus Goals and buffer) can be moved between with a $10 step. Unassigned = plan minus the sum of all rows. Over plan is when the sum is above the plan: show the warning, show the fix card, and disable Save changes. Under plan is allowed: the hero shows "$X is unassigned" in white 85%. Minimum for a row is $0 and the caption warns when the budget is below what is already spent. Save writes one row per category per month to Supabase (user_id, month, category, amount) and applies from this month on. Undo restores the last saved rows. This never moves money.
- Delete my data: remove Plaid items, then every row for the user in Supabase, then the RevenueCat subscriber record stays with Apple.

## 7. Motion

Mockup 52 (`mockups/52-Motion.dc.html`, screenshot `screenshots/52-Motion.png`) shows fourteen live loops. This table is the spec; where the table and a loop disagree, the table wins. The real app does not loop anything except the skeleton. Respect Reduce Motion: replace every move with a plain 0.2 s cross fade.

| # | Event | Motion (SwiftUI) |
|---:|---|---|
| 1 | Tab bar selection | White pill moves with `matchedGeometryEffect`, `.spring(response: 0.4, dampingFraction: 0.8)`. The label fades in at 0.15 s. Haptic: selection. |
| 2 | Number changes | `.contentTransition(.numericText())` inside `withAnimation(.snappy(duration: 0.35))`. 16 pt travel, 30 ms stagger left to right. Hero balance, the $83 guide, every amount that updates after sync. |
| 3 | Chart first appearance | Line draws left to right over 0.8 s, ease out (0.2, 0.7, 0.2, 1), starting 0.1 s after the screen appears. End dot scales 0 to 1.25 to 1 at 0.8 s. Dashed projection fades in over 0.35 s. Once per launch, not on every return. Cushion and daily bars: area or bars fade in over 0.4 s, then the line draws over 0.7 s, triggered when the block first scrolls into view. |
| 4 | Bar fill (budgets, goals, category bars) | Width from 0 on appear, `.spring(response: 0.8, dampingFraction: 0.9)`. Once per screen. |
| 5 | Sheet | System `.sheet`, large detent only, `presentationCornerRadius(34)`. Scrim to 42% black. Swipe down dismisses. Haptic: soft impact at the detent. |
| 6 | Row insert (new purchase after sync) | `.transition(.move(edge: .top).combined(with: .opacity))` over 0.35 s, rows below move with it. Haptic: light impact. |
| 7 | Button press | Scale 0.98 and opacity 0.85 in 0.12 s while down, back in 0.2 s. No bounce. |
| 8 | Skeleton | Loading screen only (35). 1.4 s linear sweep, repeats. Cross fade to real content over 0.25 s. |
| 9 | Screen enter | On push, blocks fade up in order: 0.5 s ease out, 12 pt travel, 60 ms stagger. Hero first, then each section. Once per visit. |
| 10 | Switch | Knob travels 20 pt, 0.25 s ease in out, track hairline gray to #0E3B33 at the same time. Haptic: selection. |
| 11 | Budget drag | The handle follows the finger 1:1 and snaps to $10. The amount uses `.contentTransition(.numericText())`. The plan bar segments resize with `.snappy(duration: 0.25)`. Haptic: selection on every step, soft impact when the total crosses the plan. |
| 12 | Over plan fix | The hero status line cross fades in 0.25 s. The fix card enters with `.move(edge: .top).combined(with: .opacity)` over 0.30 s, 12 pt travel. The changed card's gold ring animates in 0.2 s. Haptic: warning when it first goes over, success when it is fixed. |
| 13 | Segmented switch | White pill slides with `matchedGeometryEffect`, `.spring(response: 0.35, dampingFraction: 0.85)`. Content below cross fades in 0.2 s. Haptic: selection. |
| 14 | Chart toggle | Old bars fade out in 0.2 s, new bars grow from the baseline in 0.5 s ease out (0.2, 0.7, 0.2, 1), labels fade with them. Haptic: selection. |

Other motion:
- Push and pop: system NavigationStack push, default iOS spring. Back swipe enabled. Tab bar stays put on screens that show it.
- Row tap: background fades to rgba(15,47,42,0.06) in 0.12 s while pressed, out in 0.2 s. No scale.
- Chips: selected state animates fill in 0.2 s. Haptic: selection.
- Balance chart range change: cross fade 0.25 s, line redraws over 0.5 s.
- Budgets (12, 13): bars fill from 0 on first appear only. After that, every change is the drag motion (11), never a refill. Save changes: success haptic, the action bar slides out in 0.25 s and the tab bar returns.
- Keypad (15): digits update with numericText. No key animation beyond the system highlight.
- Ask thread: the user bubble appears instantly, the answer fades in over 0.3 s, then the "What Paevos used" rows fade up with a 60 ms stagger.
- Pull to refresh: system control. After sync the "Synced just now" line fades in.
- Haptics list: selection (tab, chip, switch), light impact (new row), soft impact (sheet detent), success (goal saved, sign in again succeeds). No haptic on scroll.

Where each motion applies: 01 Home 2, 3, 9. 02 3. 05 5. 06 and 16 10. 09 and 11 3, 9, 13, 14. 12 and 13 4, 11, 12. 20, 21 4. 17 and 14 6. 18, 19 9. 28, 29, 25 10. 35 8. Every button 7. Every tab change 1.

Do not add parallax, bouncing numbers, confetti, glows, shimmer on loaded screens or animated gradients.

## 8. Not designed here (do not invent)

Ask before building, or reuse the nearest screen and mark it in the PR:
- Expected payments list (guide sheet "Review payments"). Reuse 17.
- Add account by hand form. Reuse the 04 field layout.
- Add an expected payment (empty 04).
- Dark mode, iPad, widgets, Live Activity, notification content, search results and empty search, split transaction, Dynamic Type at the largest sizes.
- Category month view (tap a row in Where it went on 09). Reuse 08.
- Group by Merchant on 14. Reuse the Day card with one row per merchant: name, visits, total and a thin share bar.
- Add a category form (12). Reuse the 04 field layout: Name, Monthly amount.
- Tapping a month bar on 11.
- The Month detail options explored earlier (calendar, balance tab, plan tab) were dropped.
- Plaid Link, Sign in with Apple and the RevenueCat paywall chrome are system or SDK screens, not drawn.

## 9. Acceptance checklist

- [ ] Outfit is the only font, in the weights listed, with the tracking listed.
- [ ] Page gradient, glow and sheen match on every screen.
- [ ] Hero card, tab bar and sheets use the forest gradient and the gold ring exactly.
- [ ] Gold appears only where this spec places it. No gold gradient pills, no gold text gradients.
- [ ] No cards except the hero card, the sheets, the tab bar and, on Goals (20) and the Activity screens (09, 11, 12, 13, 14), the goal, debt, add, insight, budget, fix and day cards. Everything else is open rows on the page with hairlines.
- [ ] All spacing matches the redlines within 1 pt.
- [ ] Every screen compared to its screenshot at 390 x 844 on a real or simulated device. Differences listed in the PR.
- [ ] Charts match values, grid, labels, dash patterns and dot sizes (4.12 and 4.22).
- [ ] All amounts use tabular digits and true minus signs. No em dashes in any copy.
- [ ] Tab bar shown, Home active: 01, 02, 03, 07, 08, 10, 17, 34, 35, 36. Activity active: 09, 11, 12, 14. Ask active: 18, 19. Goals active: 20, 21. Hidden everywhere else (13 shows the action bar instead).
- [ ] #A8412C appears only on delete and remove actions (22, 25, 29 row, 30).
- [ ] Budgets drag, over plan and fix card behave as section 6 and motions 11 and 12 describe.
- [ ] Motion matches section 7. Reduce Motion, VoiceOver labels and Dynamic Type work without clipping.
- [ ] No screen, control, section or icon exists that is not in the screenshots.
