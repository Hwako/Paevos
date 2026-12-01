# Project brief: Paevos

## What this is

Paevos is a SwiftUI personal-finance app that helps people understand what is
safe to do with their money. It connects accounts, makes spending visible,
keeps goals on track, and gives calm, useful guidance before surprises happen.

## Product direction

Paevos should feel like a financial advisor in a pocket, not a harsh budgeting
tool. It explains what is coming up and gives people context for their choices.
The user stays in control.

## Stack

- Client: Swift / SwiftUI, iOS only
- Backend: Firebase
- Bank data: Plaid Sandbox during development
- Financial calculations: deterministic app and backend logic

## App structure

The app has four tabs:

1. **Home**: "Am I okay right now?" Safe to spend, upcoming bills, account
   overview, and the next useful action.
2. **Spending**: "Where is my money going?" Spending trends, categories, and
   transactions with clear explanations.
3. **Goals**: "Where am I headed?" Savings goals, debt payoff, known future
   costs, and what-if planning.
4. **Paevos AI Advisor**: "What should I do about this?" Contextual questions,
   affordability help, and follow-through across the other tabs.

## Product principles

- Show one consistent financial picture across every screen.
- Use calm, plain language. Explain rather than judge.
- Show what is coming so users are not surprised.
- Every important number should be understandable and tappable for context.
- Advice is optional. Paevos recommends; the user decides.
- Keep the interface personal, useful, and grounded in real account data.

## Security principles

- Bank credentials and secrets stay on the server, never in the Swift client.
- Account access is read-only.
- No money movement, ACH, or identity verification in the app.
- Users can access only their own Firebase data.

## Working style

Explain commands in plain language before running them. Work in small,
verifiable steps. Build and run the relevant screen after each meaningful
change. Do not spend money, touch billing, or make an external production
change without explicit approval.
