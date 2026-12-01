# Paevos: Ask page and new nav bar

Images only, built for Codex. Implement these two things. Ignore any other Paevos mockups.

## Images (2x, 780 x 1688 unless noted)
- 01-Ask-landing.png: the Ask tab with the "Can I afford it?" card on top
- 02-Ask-answer-yes.png: chat answer, verdict "Yes, easily"
- 03-Ask-not-this-month.png: verdict "Not this month" with "Make it fit" options
- 04-Ask-why-question.png: a "why" answer with an inline chart
- 05-Nav-states-and-redlines.png: the new nav bar, every state, with measurements

## The new nav bar
Four destinations: Home, Activity, Goals, Ask.
- Home, Activity and Goals live in one floating glass pill, 284 x 64, corner 32, 18 from the left and 18 above the bottom safe area.
- Ask is its own round button, 64 x 64, forest gradient, gold coin mark, 6 to the right of the pill.
- The active tab sits on a lighter glass capsule, 52 tall, corner 26. Labels are always visible.
- When Ask is the current screen, no tab is lit and the Ask button gets a 2.5pt gold ring with a soft halo.
- On scroll down the pill collapses to the current tab only (icon and label). Scroll up expands it.
- Prefer native: TabView on iOS 26 with .tabBarMinimizeBehavior(.onScrollDown). Try Tab("Ask", role: .search) for the detached button. If the search semantics or icon get in the way, build it custom with glassEffect inside one GlassEffectContainer.

## Ask page behavior
Ask is where "Can I afford it?" now lives. Home only links into it.

Landing
- Forest card: "What are you buying?", an amount field, a Check button, quick amounts $25 $50 $90 $150 Other.
- "Or just ask": three suggested questions.
- Message bar docked above the nav.

Answer card (chat reply)
- Verdict row (icon, short headline), one sentence, two number tiles (before and after), a source line, then follow-up chips.
- Verdict logic (starting rules, tune later):
  - amount up to about three days of pace: "Yes, easily"
  - amount up to what is left this month: "Yes, but it shifts things"
  - above what is left: "Not this month", plus "Make it fit"
- Left after = left this month minus amount. Safe a day = left after divided by days remaining.
- "Make it fit" options: split over several months, take from Goals and buffer, wait for payday. Each opens a confirm step. Nothing changes until the user confirms.
- Insight answers (for example "Why was Nov 8 so high?") use the same card with a small chart and the transactions behind the number.

Data and safety
- Plaid is read only. Paevos never moves real money. Say so in copy where it matters.
- Every number in an answer comes from the connected accounts. Show a source line.
- No fake or invented data. If it cannot answer, say so.

## Tokens
Forest #0E3B33 | hero gradient 160deg #15493E, #0B3029, #08251F | gold #C9A25D | text #0F2F2A | text2 #6C8079 | lime #B7DE8A | alert #A8412C
Page gradient 170deg #F1F7EE, #E4EFE2, #D6E5D6 | card white 74% with 0.5pt hairline | font Outfit
