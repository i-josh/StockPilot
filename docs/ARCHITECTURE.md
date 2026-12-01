# Architecture

## Goals

- A working online-first retail app that is straightforward to read and extend.
- Clear seams (repositories, data sources, controllers) where the planned offline-first engine, conflict handling and resilience features can plug in without a rewrite.
- Business rules that protect data integrity, such as stock never going negative and sales being atomic, live in PostgreSQL, so every client gets the same guarantees.

## Layers

The code is organized feature-first. Each feature has up to three layers:

```text
features/<feature>/
  domain/        Entities (Freezed), pure domain logic, repository interfaces
  data/          Repository implementations, data sources (Supabase, Drift)
  presentation/  Riverpod providers and controllers, screens, widgets
```

| Layer | Depends on | Must not depend on |
|---|---|---|
| domain | `core/utils` (money), Freezed annotations | Flutter widgets, Supabase, Drift |
| data | domain, `core` (errors, database, constants), Supabase SDK, Drift | presentation |
| presentation | domain, data (only to construct repositories in providers), `core/widgets`, theme | Supabase SDK directly |

Shared building blocks are in `lib/core` (config, constants, Drift database, error mapping, Dio client, services, formatting utilities and shared widgets). `lib/app` holds the root widget, theme and router.

### Pure domain logic

Rules that do not need I/O are plain Dart and are unit tested:

- `Cart` (`features/sales/domain/entities/cart.dart`) handles quantity limits against known stock, discount validation and clamping, change calculation and building a `CheckoutRequest`.
- `ProductFilter` handles search and category/stock filtering of a loaded list.
- `Product.stockLevel`, `isSellable` and `stockValue`.
- `Money` and `CurrencyFormatter` handle exact decimal parsing and display formatting.
- `resolveRedirect` (`app/router/app_router.dart`) encodes the authentication and onboarding navigation rules.

Client-side checks are for user feedback only. The server recalculates prices and totals and validates stock again in `create_sale`.

## State management

Riverpod 3 is used without code generation:

- **Repository providers** (`Provider<XRepository>`) build implementations from `supabaseClientProvider` and `appDatabaseProvider`. Tests override these.
- **Query providers** (`FutureProvider`, `.family`, `.autoDispose`) expose reads, for example `productsProvider`, `productDetailProvider(id)`, `dashboardSummaryProvider` and `customerSalesProvider(id)`.
- **Session notifiers:** `currentUserIdProvider` (from the auth stream, and only notifies when the user changes), `currentBusinessProvider` (`AsyncNotifier`), `currentProfileProvider`, and `businessIdProvider` / `currencyCodeProvider` derived from them. Data providers watch `businessIdProvider`, so signing out or switching user rebuilds them.
- **Controllers** (`ProductsController`, `InventoryController`, `CheckoutController` and others) are small classes exposed through `Provider`. They call the repository and then invalidate the affected query providers. Screens call controllers and never call Supabase.
- **`CartNotifier`** holds the in-memory `Cart` and resets when the user changes.
- Riverpod's automatic retry is **disabled** in `main.dart` (`retry: (_, _) => null`). Errors reach the UI immediately with a manual "Try again", in line with the networking gaps in the backlog.

Form input and screen-local UI state (search text, selected filter, loading flags) stay in `StatefulWidget`s.

## Repository abstractions and data sources

Every feature talks to an interface in `domain/repositories`. Most implementations are thin Supabase wrappers that map PostgREST rows to Freezed entities and convert errors with `ErrorMapper`.

Products show the full pattern intended for future features:

```text
ProductRepository (interface)
   └─ ProductRepositoryImpl
        ├─ ProductRemoteDataSource  → SupabaseProductRemoteDataSource (PostgREST + Storage)
        └─ ProductLocalDataSource   → DriftProductLocalDataSource (SQLite cache)
```

`CategoryRepository` caches through Drift in the same way, inside `SupabaseCategoryRepository`.

## Data flow

### Reads (products)

1. `productsProvider` calls `ProductRepositoryImpl.getProducts(businessId)`.
2. The remote source fetches all non-archived products with joined category and supplier names, then batch-signs image URLs.
3. On success the list replaces the business's rows in `cached_products` inside one Drift transaction, and `cache_metadata.last_synced_at` is updated. Cache write failures are swallowed so they never hide fresh data.
4. On **any** remote failure the repository reads the cache. If cached rows exist it returns `CachedResult(isFromCache: true, lastSyncedAt)` and the UI shows `CachedDataBanner` and disables editing. If nothing is cached, the mapped error is shown.

The cache is **read-only**: nothing is written locally except copies of successful server reads, and there are no pending changes or queue.

### Writes

```text
Screen → Controller → Repository → Supabase (PostgREST or RPC)
                    ↘ invalidate affected providers → screens refetch
```

- Simple entities (products, categories, suppliers, customers, profiles) use PostgREST inserts and updates, protected by RLS and column privileges.
- Stock changes go through `adjust_stock` and sales go through `create_sale`. Both are `security definer` functions that check membership, lock product rows and write everything in one transaction.
- Product images upload to `product-images/<business_id>/<product_id>/<timestamp>.<ext>` and then `image_path` is updated.

### Authentication and navigation

`Supabase.initialize` restores the session from `SecureSessionStorage` (flutter_secure_storage). GoRouter's `refreshListenable` is driven by `currentUserIdProvider`, `currentBusinessProvider` and `passwordRecoveryInProgressProvider`. `resolveRedirect` sends:

- signed-out users to `/login` (auth routes allowed),
- signed-in users without a resolved business to `/splash`, or to `/onboarding` if they have none,
- everyone else away from auth/onboarding to `/dashboard`.

Password reset uses an emailed one-time code with `verifyOTP(type: recovery)`, because deep linking is out of scope. While the code is verified and the new password saved, a flag keeps the router on the reset screen.

The five tab roots (Home, Products, Sell, Stock, More) are a `StatefulShellRoute.indexedStack`. Detail and form screens are root-level routes pushed over the shell.

## Dependency management

| Concern | Package |
|---|---|
| State and DI | flutter_riverpod 3 |
| Backend | supabase_flutter (auth, PostgREST, storage) |
| REST (non-SDK endpoints) | dio. Used for the Supabase Auth health check on the About screen |
| Local persistence | drift + drift_flutter (SQLite) |
| Navigation | go_router |
| Models | freezed, json_serializable |
| Secure storage | flutter_secure_storage. Holds the Supabase session |
| Connectivity | connectivity_plus. Offline banner and About screen |
| Formatting | intl |
| Charts | fl_chart |
| Images | image_picker |
| Tests | flutter_test, mocktail, integration_test |

`http` is a direct dependency only so `ErrorMapper` can recognize `ClientException` as a network error.

## Key decisions

1. **Money as integer minor units.** The database uses `numeric(14,2)`. Dart uses `int` kobo, parsed exactly from decimal strings and sent back as decimal strings. This avoids float rounding.
2. **Business rules in PostgreSQL.** Stock deduction, sale creation and stock adjustments are database functions with row locks. Clients cannot update `stock_quantity` or insert sales/movements directly (column and table privileges), so consistency holds even for a misbehaving client.
3. **Server-authoritative prices.** `create_sale` reads selling and cost prices from `products` and snapshots them on `sale_items`. Client totals are only previews.
4. **One business per user in v1.** `create_business` rejects users who already have a membership. The schema (`business_members`) already supports many-to-many.
5. **Entities double as JSON models.** To keep the first version small, Freezed entities carry `fromJson`/`toJson`. Splitting DTOs from entities is ticket SP-ARCH-007.
6. **Manual provider invalidation.** Controllers invalidate known providers after writes. It is explicit and easy to follow, but must be kept in sync by hand (SP-ARCH-001).
7. **Signed URLs for a private bucket.** Images are private to the business, and lists batch-sign URLs for one hour. There is no disk image cache (SP-PERF-006).

## Current limitations

- Online-only writes. Reads fall back to the cache for products and categories only.
- Full-list loading with no pagination. Search and filtering are client-side.
- No retry, backoff, deduplication or cancellation beyond what the SDKs do.
- Checkout has no idempotency key. The button is disabled while submitting, but an ambiguous network failure could still lead a user to retry a sale that succeeded.
- Light theme, phone layouts and English only.

See [KNOWN_LIMITATIONS.md](KNOWN_LIMITATIONS.md) for the full list.

## Future direction

- **Offline-first core:** add an outbox table and mutation queue in Drift (SP-SYNC-001/002), move repositories to "write locally, then sync", and introduce a sync coordinator driven by connectivity and lifecycle (SP-SYNC-006). `ProductRepositoryImpl`'s split between remote and local sources is the template.
- **Transaction safety:** idempotency keys and a persisted checkout state machine (SP-TXN-001/004) before offline sales.
- **Change propagation:** replace manual invalidation with typed change notifications (SP-ARCH-001).
- **Roles and permissions:** role-aware RLS on the existing `business_members.role` column (SP-SEC-004).
- **Packages:** extract `core` and the design system into workspace packages once the team grows (SP-ARCH-008).
