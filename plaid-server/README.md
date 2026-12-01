# Paevos Plaid Sandbox

This local server creates short-lived Link tokens and exchanges public tokens. It is deliberately the only place where the Plaid secret is used.

## Start it

1. In the Plaid Dashboard, create Sandbox API keys.
2. Copy `.env.example` to `.env` and fill in `PLAID_CLIENT_ID` and `PLAID_SECRET`.
3. Run `npm start` from this directory.

The iOS client should only call the link-token and exchange endpoints. It must never contain the Plaid secret or an access token.

For a real device, deploy this service to an HTTPS URL before connecting the app. `127.0.0.1` is for Simulator-only Sandbox development.
