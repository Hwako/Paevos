# Supabase foundation

The migration in `migrations/` is a draft for user-owned savings goals and budget categories. Amounts are integer cents and authenticated users are restricted to their own rows with RLS. Applied to the Paevos project. Unauthenticated API reads were denied for both tables; cross-user RLS and write access still need testing with authenticated test users.

Do not store Plaid access tokens, Supabase secret/service-role keys, or subscription entitlements in the iOS app. The existing `plaid-server` is a local sandbox prototype and is not suitable for deployment: it has no user authentication and keeps bank credentials in memory.

Before enabling live access: verify cross-user access is denied and perform authenticated write tests; add Supabase Auth and session management to the app; wire and test goal and budget persistence without overwriting existing local data; build authenticated server-side Plaid and RevenueCat integrations.
