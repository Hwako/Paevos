# Paevos — SwiftUI design handoff

This package is the visual and interaction reference for the Paevos iPhone app. The user approved the **forest surfaces** variation of the connected app, the open **At a glance** Ask screen, the smaller Ask navigation button, and the onboarding flow in the included reference files.

## What is in this package

- `screenshots/app/`: the actual app demo, including tabs, lower portions of scrollable pages, and detail/edit sheets. The numbered images are individual device-sized captures; multiple captures of a tab show different scroll positions, not separate screens.
- `screenshots/onboarding/`: the onboarding flow in sequence. These are captured from the onboarding preview with illustrative values.
- `SWIFTUI_BUILD_GUIDE.md`: the screen-by-screen implementation and behavior checklist.
- `reference-source/paevos-connected/green-directions/`: the authoritative interactive app preview, with `?direction=forest&dark=accent&theme=dark&idea=glance`.
- `reference-source/revolut-onboarding/`: the authoritative onboarding source. The `premium` and `mint/logos` folders under `paevos-connected` are dependencies of the previews.

## How to view the interactive references

From `reference-source`, run `python3 -m http.server 8080` and visit:

- `http://localhost:8080/paevos-connected/green-directions/index.html?direction=forest&dark=accent&theme=dark&idea=glance`
- `http://localhost:8080/revolut-onboarding/preview.html`
- `http://localhost:8080/revolut-onboarding/pricing-preview.html`
- `http://localhost:8080/revolut-onboarding/review-preview.html`

The HTML is an **interactive design reference**, not the backend or the finished iOS app. Screenshots show synthetic data and an example date. Do not treat any screenshot balance, transaction, account, price claim or AI response as a real user's data.

The Paevos native project at the time of this handoff is `/Users/hamzawako/Paevos`. Its current SwiftUI implementation is partial and does not yet match these references. Preserve existing work and local data when implementing this handoff.
