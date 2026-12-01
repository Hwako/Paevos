# Paevos design pack, final direction (v13, white nav)

Images are 2x (780x1688), iPhone 390x844 layout. Swift was not changed or compiled on the design side. This replaces the earlier v6 to v9 mockups.

## Global rules
- No gold anywhere.
- Cards are solid white (radius 24, hairline border, soft shadow). Do not blend cards into the background.
- Page background: gradient 175deg #F2F8EF, #E2EEE1, #D4E5D6.
- Text #0F2F2A, secondary #6C8079. Font Outfit (or SF Rounded), tabular figures. Big numbers weight 200, labels 500.
- Tint colors for status and variety: mint #D7EBDC, sky #D6E7EE, peach #F3E3D3, lime #E3F1C9. Red only appears in debt rings and the "over" accents (#C4583F, #8A5426).
- Category colors: Groceries #2F7A55, Dining #7CC3A0, Shopping #B7DE8A, Transport #7FB2C4, Other #9FB8AE, Goals #7C9AB5.
- Nav: one white pill, icons only, centered, 300x58, radius 29, 18pt from the bottom, white fill with a soft shadow. Four equal items: Home, Activity, Goals, Ask (the Ask item is the two-ellipse coin, mint over forest). Active item is forest #0E3B33 with a 4pt dot below it, inactive #8FA39B. Every icon needs an accessibility label. The Ask tab shows its dot on the Ask screen. No separate orb, no dark pill, no gold.
- Header: logo left, settings button right. Pushed screens use a blurred 96pt header with a back button and centered title.

## 01 Home (hero concept C)
- One number: "Spent this month $604" with a small "$32 under usual" tag.
- Under it, a 30-stripe day ribbon. One stripe per day, darker means more spent, today has a ring, future days are dashed. Tapping a stripe shows that day's total and purchases.
- Four buttons: Budget (opens Activity, Budgets), Ask (opens Ask), Afford it (opens the sheet in 03), Bills (opens the bills list).
- Coming up: only the next two bills as cards, with the same border and shadow as other cards, a date pill (Fri 13) and a countdown (Tomorrow). "All bills" opens the full list.
- Recent: three rows, the third peeks below the fold. See all opens the full transactions list.
- 02 shows the scrolled state.

## 03 Afford it sheet
- Opens from Home. The amount is free entry with the numeric keypad and a cursor. $50, $100 and $250 are optional shortcuts only.
- The verdict updates live. Rules: amount up to about $165 is "Yes, easily". Up to the $996 left is "Yes, but it shifts things" with new safe a day = (996 minus amount) / 18. Above that is "Not this month" with ways to make it fit.
- "Ask Paevos about it" continues in Ask. Read only, nothing moves money.

## 04 to 06 Insights (Activity tab)
- Few words, charts first, no bar charts.
- "Spent vs usual": line chart for Nov 1 to 12, spent line against a dashed usual line, mint fill between. Scrubbing shows a tooltip (Nov 8: $432 vs $424 usual).
- "Every day": calendar heatmap. Tapping a day opens that day.
- Scrolled: treemap "Where it went" in shades of green, Groceries marked over usual. "Month by month" line with a projected November.
- Tapping a category opens its detail (06): a step line of cumulative spend against the budget pace, with a dot per purchase and a tooltip, one sentence of advice, then the purchases list.
- Month history and the Groceries purchases beyond the first three are sample data. Replace with real data.

## 07 Budgets
- Original layout kept: forest plan card with allocation bar, then white category cards with stepper and slider and "spent, left" caption.

## 08 and 09 Goals
- One page. Top summary card: $3,110 saved, "+$210 this month", a six-month savings line, a green and blue split bar.
- Small heading "Goals" with the two goal cards (Emergency fund mint, Trip to Japan sky), each with a ring, "On track" status, monthly amount and next deposit. Edit opens that goal.
- Small heading "Paying down" with the total owed ($1,057) on the right and the two cards under it. Cards are white, no red background. Only the ring is red. Each shows owed, paid down, next payment and Edit.

## 10 Ask
- Oval "Ask anything" bar with up-arrow button, a compact "Can I afford it?" tile (same flow as 03), three specific suggestions built from the user's own data, clock button opens Recent questions.

## 11 Recent questions
- Themed pushed screen: back, Clear, search, groups Today, Yesterday, Earlier. Each row has the question, time, a tinted verdict pill and a one-line answer preview. Tapping reopens the answer.

## 12 Settings
- Only technical items: Connections (connected accounts, add an account), Reminders (bill reminders, weekly summary), Security (Face ID), a read only note, version, Sign out in #A8412C. No money rows.
