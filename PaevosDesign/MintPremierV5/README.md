# Paevos app pack, Mint Premier v5

Every screen of the app (51) plus the motion spec (14 live loops). Built to hand to Codex (or any developer) with the instruction to reproduce it exactly.

Start with `START_HERE.md`, then `CODEX_PROMPT.md`, then `SPEC.md`.

| Folder or file | What it is |
|---|---|
| `START_HERE.md` | Step by step: run the design on its own in a fresh Xcode project first |
| `CODEX_PROMPT.md` | The prompt to paste into Codex, with the verify-by-screenshot rules |
| `SPEC.md` | The build spec: font, colors, layout rules, 46 components, every screen's order and copy, data logic, motion, checklist |
| `REFERENCES.md` | Where the design ideas came from and what was and was not borrowed |
| `tokens.json` | Every color, radius, shadow, spacing and motion value |
| `ICONS.md` | SVG paths for every icon |
| `swiftui/` | SwiftUI starter: theme, components, components 2 and 3 (screens 09 to 36), charts, Home, a few screens. Not compiled, see notes |
| `screenshots/` | 2x PNGs for all 51 screens plus the motion board. `_full-length` files show the whole scroll |
| `redlines/` | Per screen measurements of every text and box (.md and .json) |
| `mockups/` | Live HTML references (open in a browser; `52-Motion.dc.html` animates). Needs internet for the Outfit font |

| # | Screen | Tab bar |
|---|---|---|
| 01 | Home | Home |
| 02 | Balance history | Home |
| 03 | Payment details | Home |
| 04 | Edit payment | hidden |
| 05 | Daily guide sheet | hidden |
| 06 | Your numbers | hidden |
| 07 | This week | Home |
| 08 | Dining | Home |
| 09 | Activity, Insights (default view) | Activity |
| 10 | Transaction detail | Home |
| 11 | Activity, Insights with 6 months | Activity |
| 12 | Activity, Budgets | Activity |
| 13 | Activity, Budgets while adjusting | hidden |
| 14 | All transactions | Activity |
| 15 | Set a budget | hidden |
| 16 | Payday | hidden |
| 17 | Bills, coming up | Home |
| 18 | Ask, start | Ask |
| 19 | Ask, thread | Ask |
| 20 | Goals | Goals |
| 21 | Goal detail | Goals |
| 22 | Edit goal | hidden |
| 23 | New goal | hidden |
| 24 | Accounts | hidden |
| 25 | Account detail | hidden |
| 26 | Sign in again | hidden |
| 27 | Settings | hidden |
| 28 | Alerts | hidden |
| 29 | Privacy and security | hidden |
| 30 | Delete confirm | hidden |
| 31 | Category picker | hidden |
| 32 | Merchant history | hidden |
| 33 | Activity filters | hidden |
| 34 | Empty, no bank yet | Home |
| 35 | Loading, skeleton | Home |
| 36 | Offline | Home |
| 37 | Onb 1 Welcome | hidden |
| 38 | Onb 2 Create account | hidden |
| 39 | Onb 3 Connect | hidden |
| 40 | Onb 4 Choose bank | hidden |
| 41 | Onb 5 Accounts found | hidden |
| 42 | Onb 6 Your plan | hidden |
| 43 | Onb 7 Your goals | hidden |
| 44 | Onb 8 All set | hidden |
| 45 | Pro 1 Paywall | hidden |
| 46 | Pro 2 Free and Pro | hidden |
| 47 | Pro 3 Limit reached | hidden |
| 48 | Pro 4 You are on Pro | hidden |
| 49 | Pro 5 Plan in Settings | hidden |
| 50 | Pro 6 Where Pro shows up | hidden |
| 51 | Pro paywall alt | hidden |
| 52 | Motion board | n/a |

Notes
- All money, names, institutions and dates are sample data. Dates assume Thursday, Nov 12, 2026.
- Account access is read only. Paevos gives suggestions, not enforced limits. It never moves money.
- Activity is one tab with two views: Insights (09, 11) and Budgets (12, 13). Recent transactions live at the bottom of Insights, the full list is 14. Screens 45 and 51 are two paywalls: build 45 unless told otherwise.
- Screens 37 to 50 were drawn in the earlier Mint Premier pass. They use the same tokens but the redlines are the truth for their spacing.
- The SwiftUI files were written without a Swift compiler, so expect small compile fixes. Row and tab icons are SF Symbol stand-ins until the SVG paths in ICONS.md are swapped in.
- SwiftUI for screens 09 to 36 is components only (PaevosComponents2.swift and PaevosComponents3.swift). Compose each screen from SPEC.md.
- Final prices, the free tier limits and some Plaid fields (card due dates) are open decisions, not facts. See SPEC.md sections 6 and 8.
