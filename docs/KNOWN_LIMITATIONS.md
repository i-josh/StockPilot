# Known limitations

This page separates what StockPilot does today from what it deliberately does not do yet. Ticket ids refer to [BACKLOG.md](BACKLOG.md).

## Supported functionality

| Area | Supported (online) |
|---|---|
| Authentication | Email/password sign-up and sign-in, sign-out, password reset with an emailed one-time code, session persistence in secure storage, profile editing |
| Onboarding | One business per user, created during onboarding |
| Dashboard | Today's sales, total revenue, product count, inventory value at cost, low/out-of-stock count, 7-day sales chart, low-stock list, recent transactions, quick actions |
| Products | List, client-side search, category filter, create, edit, details, archive, SKU (unique per business), optional barcode, cost/selling price, opening stock, low-stock threshold, active/inactive status, image upload |
| Categories | Create, rename, delete (products become uncategorised) |
| Inventory | Stock overview with value, low/out filters, stock-in, stock-out and signed adjustments with reasons and notes, per-product and global movement history (latest 100) |
| Sales | Product grid, cart, quantity changes, removal, discount, subtotal/total, cash or bank-transfer label, change due, atomic checkout with server-side stock validation, sales history (latest 100), receipt view |
| Suppliers | List, search, create, edit, archive, details, products supplied |
| Customers | List, search, create, edit, details, purchase history and total spent |
| Settings | Business profile, user profile, display currency (NGN), app info with network and server status, sign out |
| Offline | Products and categories previously loaded are shown read-only when the server can't be reached, with a "showing saved data" banner and last-updated time. An offline banner appears when the device has no network |

## Intentional feature omissions

These are by design for this version and are **not** partially implemented:

- **Offline writes and sync:** no offline product edits, sales or stock adjustments, no mutation queue or outbox, no automatic, incremental or background sync, no progress, retry, cancellation or failed-operation management (SP-SYNC-*). The Sell tab refuses checkout when only cached data is available.
- **Conflict handling:** no versioning, optimistic concurrency, merge strategies or conflict UI. The last product edit wins (SP-PERS-001…006).
- **Transaction reliability:** no idempotency keys, timeout recovery, persisted checkout state, parked carts, refunds or reversals, or stock reservations (SP-TXN-*). The receipt screen states that refunds are not supported.
- **Networking resilience:** no retry framework, backoff, deduplication, prioritisation, circuit breaker, request cancellation, reachability-based quality detection or telemetry (SP-NET-*). Riverpod's auto-retry is disabled on purpose.
- **Performance work:** no pagination (full product list, latest 100 history rows), no server-side search, no debouncing, no isolates, no image disk cache, no aggregate caching (SP-PERF-*).
- **Advanced inventory:** no barcode scanning or generation, import/export, purchase orders, multiple locations, transfers, batches, expiry, variants, stock counts, forecasting, reorder suggestions or valuation methods (SP-INV-*).
- **Reporting:** only the dashboard and sales history. No custom ranges, P&L, PDF/CSV, product/customer/supplier analytics, forecasting or period comparison (SP-REP-*).
- **Security extras:** no biometric lock, inactivity timeout, MFA, role-based permissions (all members have the same rights), staff invitations, device management, audit dashboard or screen privacy (SP-SEC-*).
- **UX extras:** no dark mode, tablet layouts, localization (English only), advanced accessibility, skeletons, micro-interactions, design-token system, sliver layouts, dynamic forms or custom charts (SP-UX-*).
- **Architecture extras:** no event bus, feature flags, remote config, deep links, state restoration, modular packages or multi-business switching (SP-ARCH-*).

## Current architectural limitations

- Entities serve as both domain models and JSON DTOs (SP-ARCH-007).
- Controllers invalidate dependent providers manually. A missed invalidation would show stale data until pull-to-refresh (SP-ARCH-001).
- The product list is fully loaded into memory and filtered client-side. This is fine for hundreds of products but will slow down with thousands (SP-PERF-001/002).
- The cart lives in memory and is lost on app restart.
- If a checkout request succeeds on the server but the response is lost, the app shows an error. Retrying may record a second sale (SP-TXN-001/003).
- Cart prices are previews. If a price changes between adding to cart and checkout, the server charges the current price and the receipt shows it (SP-PERS-007).
- Product images use one-hour signed URLs and are not cached on disk, so images don't display offline (SP-PERF-006).
- Connectivity status reflects network interfaces, not real internet reachability (SP-NET-007).
- The Drift cache is unencrypted and at schema version 1 with no migration history (SP-PERS-009/010). It is cleared on sign-out.
- Category cache fallback is implemented inside the Supabase repository rather than through separate data sources like products.
- Test coverage is intentionally small: domain logic, the product repository with mocks, router rules and shared widgets. A smoke integration test only (SP-TEST-*).
- No CI, flavors, crash reporting or release automation (SP-INFRA-*).

## Future improvements

Suggested order, based on dependencies in the backlog:

1. CI, build flavors, and database/RLS tests (SP-INFRA-001/002, SP-TEST-001/002).
2. Idempotent checkout and a persisted checkout state machine (SP-TXN-001/003/004).
3. Entity versioning and optimistic concurrency (SP-PERS-001/002).
4. Mutation queue, outbox and sync coordinator (SP-SYNC-001/002/006), then offline products, adjustments and sales.
5. Pagination, server-side search and image caching (SP-PERF-001/002/006).
6. Roles, invitations and audit log (SP-SEC-004/005/008).
7. Reporting and advanced inventory epics.
