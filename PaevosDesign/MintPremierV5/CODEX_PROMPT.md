# Prompt to give Codex (paste this, then attach the pack)

You are matching an existing design, not designing. Read README.md, SPEC.md, tokens.json, ICONS.md, REFERENCES.md, the redlines and the screenshots before writing code.

Rules
1. Start from the Swift files in `swiftui/`. They implement the theme, page background, tab bar, rows, headers, hero card, charts and the extra components for screens 09 to 36 (PaevosComponents2 and 3) with the exact values from SPEC.md. Add them to the app target as they are. Do not rewrite the styling. If something does not compile, fix the compile error only.
2. Bundle the Outfit font (ExtraLight, Light, Regular, Medium, SemiBold .ttf) and list them under UIAppFonts. All text goes through `.pFont(size, weight, tracking:, color:)`. Never `.font(.title)`, `.system`, or SF Pro for text.
3. Build the screens in the order of SPEC.md section 5. Use the same components and the numbers in SPEC.md and the redlines. Do not add cards, shadows, gradients, icons, sections or buttons that are not in the screenshots.
4. Build the motion in SPEC.md section 7 exactly: same durations, curves and springs. Respect Reduce Motion.
5. Do not touch the existing navigation, data layer or Plaid code unless the screen needs a new route. Feed real data into the views, keep copy and layout identical.
6. Verify, do not assume. For every screen:
   - Run it in an iPhone 16 Pro simulator (390 x 844 pt).
   - `xcrun simctl io booted screenshot out.png`.
   - Put it next to `screenshots/NN-Name.png` and compare text size, weight, spacing, colors and chart shapes.
   - Fix every difference larger than 1 pt. List what still differs at the end.
7. Do not say it matches until you have compared screenshots. Do not say "pixel perfect".
8. The Activity tab is Insights plus Budgets. The budget rows are interactive (drag and step), follow SPEC.md section 6 for the rules and motions 11 and 12 for the feel.
9. Never invent a number. Every figure must come from the user's data. If the data is missing, drop the sentence.

Known stand-ins in the Swift files: row glyphs and tab icons use SF Symbols. Replace them with the SVG paths in ICONS.md.
Not designed, do not invent: see SPEC.md section 8.
Open decisions, do not decide silently: final Pro prices, free tier limits, whether to show card due dates.
