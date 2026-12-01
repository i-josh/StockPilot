# StockPilot

StockPilot is a Flutter inventory and retail management app for small and medium-sized retailers. It covers products, stock, point-of-sale checkout, suppliers, customers and a business dashboard. Supabase provides authentication, the PostgreSQL database and file storage.

This is an **initial, partially developed version**. It runs online-first with a read-only product cache for offline viewing. Advanced work such as offline writes, sync, refunds, reporting and role management is intentionally left out and tracked in [docs/BACKLOG.md](docs/BACKLOG.md).

| Document | Contents |
|---|---|
| [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) | Layers, state management, data flow, decisions |
| [docs/DATABASE.md](docs/DATABASE.md) | Schema, RLS, functions, storage, consistency guarantees |
| [docs/KNOWN_LIMITATIONS.md](docs/KNOWN_LIMITATIONS.md) | What works, what is intentionally missing |
| [docs/BACKLOG.md](docs/BACKLOG.md) | 123 engineering tickets across 12 epics |
| [docs/DEVELOPMENT_PLAN.md](docs/DEVELOPMENT_PLAN.md) | Implementation stages and verification |

## Features in this version

- **Authentication:** email/password sign-up, sign-in, sign-out, password reset with an emailed code, persistent session (stored in the keychain/keystore), business creation during onboarding.
- **Dashboard:** today's sales, total revenue, product count, inventory value, low-stock count, seven-day sales chart, low-stock list, recent transactions and quick actions. All figures come from Supabase.
- **Products:** list, search, category filter, create, edit, details, archive, SKU, optional barcode, cost/selling price, opening stock, low-stock threshold, status (active/inactive) and image upload to Supabase Storage.
- **Categories:** create, rename, delete.
- **Inventory:** stock overview, low/out-of-stock filters, stock-in, stock-out and signed adjustments with reasons, per-product and global movement history.
- **Sales:** product grid, cart with quantity changes and removal, discount, subtotal/total, cash or bank transfer (recorded only), change calculation, atomic checkout with server-side stock validation, sales history and receipts.
- **Suppliers and customers:** list, search, create, edit, details, contact information; supplier product list; customer purchase history.
- **Settings:** business profile, user profile, display currency (NGN), app information with connectivity and server status, sign out.
- **Offline viewing:** products and categories load from a local Drift/SQLite cache when the server can't be reached, with a "showing saved data" indicator.

## Screenshots

No screenshots are committed yet. The UI follows the reference images in `reference_images/` (emerald stock summary card, product cards with status strips, checkout total card and success screen).

## Requirements

- Flutter 3.50 or later (Dart 3.14). This project uses `package:material_ui`, which is the Material library in current Flutter.
- Xcode (iOS) and/or Android SDK.
- A Supabase project (hosted), or the [Supabase CLI](https://supabase.com/docs/guides/cli) with Docker for a local stack.

## 1. Supabase setup

### Hosted project

1. Create a project at [supabase.com](https://supabase.com).
2. Open **SQL Editor** and run each file in `supabase/migrations/` in name order:
   - `20261201000000_initial_schema.sql` creates the tables, constraints, indexes, RLS policies, database functions and the private `product-images` storage bucket.
   - `20261201000100_explicit_table_grants.sql` grants the signed-in role access to those tables. Newer Supabase projects don't grant this by default; without it the app shows "permission denied" after sign-in.
3. Under **Authentication → Providers → Email**, keep email/password enabled. For quick testing you can turn off **Confirm email**.
4. Under **Authentication → Email Templates → Reset Password**, include the one-time code so the in-app reset works without deep links, for example:

   ```html
   <h2>Reset your StockPilot password</h2>
   <p>Your reset code is: <strong>{{ .Token }}</strong></p>
   ```

### Local stack (Supabase CLI)

```bash
supabase start
```

```bash
supabase db reset
```

`db reset` applies the migrations and runs `supabase/seed.sql`. Local email (including reset codes) is visible in the Inbucket/Mailpit UI printed by `supabase start`.

## 2. Environment configuration

Copy the example file and fill in the values from **Project Settings → API**:

```bash
cp .env.example .env
```

```dotenv
SUPABASE_URL=https://your-project-ref.supabase.co
SUPABASE_PUBLISHABLE_KEY=your-publishable-or-anon-key
```

Only the project URL and the publishable (anon) key go in the app. **Never** put the service role key in `.env` or the Flutter app. `.env` is git-ignored.

The values are compiled in with `--dart-define-from-file`. If they are missing, the app shows a setup screen instead of crashing.

## 3. Demo data

`supabase/seed.sql` creates a synthetic Lagos mini-mart ("Ada's Mart") with 114 products in 10 categories, 12 suppliers, 32 customers, 150 historical sales over about 45 days, inventory movements, and products at low and zero stock. All names, phone numbers and emails are fictional (`example.com`).

The seed attaches the data to an existing user with the email `demo@stockpilot.test`.

1. Create the demo user, using either:
   - **Dashboard:** Authentication → Users → Add user → `demo@stockpilot.test` with a password of your choice, with **Auto confirm** ticked.
   - **The app:** register with `demo@stockpilot.test`, then stop at the "Set up your business" screen. Don't create a business.
2. Run the seed:
   - **Hosted:** paste `supabase/seed.sql` into the SQL Editor and run it.
   - **Local:** `supabase db reset` runs it automatically, but the user won't exist yet on a fresh database. After creating the user, run this in the SQL editor (Studio):

     ```sql
     select private.seed_demo_business('demo@stockpilot.test');
     ```

3. Sign in as the demo user. If you were already signed in, restart the app.

The seed function skips users who already belong to a business. It is not callable through the API.

## 4. Install dependencies and generate code

```bash
flutter pub get
```

```bash
dart run build_runner build --delete-conflicting-outputs
```

Generated files (`*.freezed.dart`, `*.g.dart`) come from Freezed, json_serializable and Drift. Re-run the command after changing annotated classes or Drift tables.

## 5. Run the app

```bash
flutter run --dart-define-from-file=.env
```

Pick a device with `-d <device-id>` if needed (`flutter devices` lists them).

## 6. Tests and analysis

```bash
flutter analyze
```

```bash
flutter test
```

```bash
flutter test integration_test --dart-define-from-file=.env
```

The unit and widget suite covers money handling and currency formatting, cart rules, product parsing and filtering, the product repository's cache fallback (with Mocktail), router redirects and shared widgets. The integration test is a smoke test only. Wider coverage is listed in the backlog's Testing epic.

## Project structure

```text
lib/
  app/            App widget, GoRouter config and shell, theme
  core/           Config, constants, Drift database, errors, networking,
                  services (secure session storage, connectivity), utils, widgets
  features/
    authentication/  Sign-in, registration, reset, onboarding, session state
    dashboard/       Summary RPC, chart, low stock, recent sales
    products/        Remote + local data sources, cached repository, screens
    categories/      Category CRUD with cache
    inventory/       Movements, stock adjustment RPC
    sales/           Cart domain, checkout RPC, history, receipts
    suppliers/       Supplier CRUD
    customers/       Customer CRUD, purchase history
    settings/        More menu, business and user profile, about
supabase/
  migrations/     Schema, RLS, functions, storage policies
  seed.sql        Demo data
docs/             Architecture, database, limitations, backlog, plan
test/             Unit and widget tests
integration_test/ Device smoke test
```

## Currency

NGN is the default. All amounts are stored as `numeric(14,2)` in PostgreSQL and handled as integer kobo in Dart. Formatting is centralized in `lib/core/utils/currency_formatter.dart`, so supporting another currency means adding one entry to `CurrencyFormatter.supported`.
