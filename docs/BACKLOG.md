# StockPilot engineering backlog

This backlog lists the engineering work that was **intentionally left out** of the initial version. None of these tickets are implemented. Each ticket describes a real gap in the current codebase, what done looks like, and how to test it.

**Total tickets:** 123 across 12 epics.

Complexity scale: **Low** (≤ 2 days), **Medium** (3–5 days), **High** (1–3 weeks, design review recommended).

## Epics

| Epic | Prefix | Tickets |
|---|---|---|
| [Offline synchronization](#offline-synchronization) | `SP-SYNC` | 15 |
| [Transaction reliability](#transaction-reliability) | `SP-TXN` | 8 |
| [Networking](#networking) | `SP-NET` | 9 |
| [Data persistence](#data-persistence) | `SP-PERS` | 10 |
| [Performance](#performance) | `SP-PERF` | 10 |
| [Inventory](#inventory) | `SP-INV` | 15 |
| [Reporting](#reporting) | `SP-REP` | 10 |
| [Architecture](#architecture) | `SP-ARCH` | 9 |
| [Security](#security) | `SP-SEC` | 9 |
| [Testing](#testing) | `SP-TEST` | 10 |
| [User experience](#user-experience) | `SP-UX` | 10 |
| [Production infrastructure](#production-infrastructure) | `SP-INFRA` | 8 |

## Offline synchronization

Turn the read-only product cache into an offline-first data layer where writes are queued locally and reconciled with Supabase.

### SP-SYNC-001 — Persistent offline mutation queue

**Business context:** Retail merchants need to keep recording inventory changes during internet outages.

**Technical problem:** The app supports cached reads only. Every write calls Supabase directly and fails when offline, so the operator must retry manually later.

**Expected behaviour:** Write operations are captured as durable mutation records in Drift and replayed when connectivity returns.

**Acceptance criteria:**

- Pending mutations survive application restarts.
- Every mutation has a unique identifier (UUIDv7).
- Mutations have explicit lifecycle states (pending, in_flight, succeeded, failed, cancelled).
- Failed operations retain error code, message and attempt count.
- Queue operations are transactionally consistent with local entity writes.
- Unit tests cover ordering, persistence and recovery.

**Modules:** `core/database`, `products`, `inventory`, `sales`  
**Depends on:** None  
**Complexity:** High

**Suggested tests:**

- Enqueue 100 mutations, kill the isolate, reopen and assert order and state.
- Concurrent enqueue from two providers preserves FIFO per entity.

### SP-SYNC-002 — Transactional outbox for local writes

**Business context:** Local state and the queue must never disagree, otherwise the UI shows changes that will never reach the server.

**Technical problem:** There is no mechanism that writes the local optimistic state and the outgoing mutation atomically.

**Expected behaviour:** A Drift transaction writes the entity change and the outbox record together; a dispatcher drains the outbox.

**Acceptance criteria:**

- Entity and outbox rows are committed in a single Drift transaction.
- A crash between commit and dispatch never loses the mutation.
- Dispatcher marks rows in_flight before sending and resolves them after the response.
- Outbox schema is versioned with a Drift migration.

**Modules:** `core/database`, `core/services`  
**Depends on:** SP-SYNC-001  
**Complexity:** High

**Suggested tests:**

- Inject a failure after the entity write and assert rollback of both rows.
- Dispatcher restart picks up rows left in_flight.

### SP-SYNC-003 — Offline product creation and editing

**Business context:** Shop owners often receive stock and register new products in basements or markets with poor signal.

**Technical problem:** ProductRepositoryImpl.createProduct/updateProduct call Supabase directly and throw on network failure.

**Expected behaviour:** Products can be created and edited offline with client-generated UUIDs; edits are applied locally and queued.

**Acceptance criteria:**

- Product ids are generated on the client so offline-created products can be referenced.
- Offline-created products show a 'pending sync' badge.
- SKU uniqueness is pre-validated against the local cache and re-validated by the server.
- Server rejection (e.g. duplicate SKU) is surfaced on the product with a fix action.

**Modules:** `products`, `categories`, `core/database`  
**Depends on:** SP-SYNC-001, SP-SYNC-002, SP-PERS-001  
**Complexity:** High

**Suggested tests:**

- Create a product offline, restart, reconnect, assert server row matches.
- Duplicate SKU created on two devices produces one failed mutation with a clear message.

### SP-SYNC-004 — Offline inventory adjustments

**Business context:** Stock counts and deliveries happen in storerooms with no connectivity.

**Technical problem:** adjust_stock is an online-only RPC; offline adjustments are impossible.

**Expected behaviour:** Adjustments are recorded locally as movement intents with a signed delta and replayed against adjust_stock.

**Acceptance criteria:**

- Local stock projection = last synced quantity + pending deltas.
- Replays that would drive stock negative are marked failed with the server message.
- Movement history merges pending (local) and confirmed (server) movements with clear labels.

**Modules:** `inventory`, `products`, `core/database`  
**Depends on:** SP-SYNC-001, SP-SYNC-002  
**Complexity:** High

**Suggested tests:**

- Queue +10 then -15 against stock 8 offline; on replay the second fails cleanly.
- Projection matches server after successful replay.

### SP-SYNC-005 — Offline sales processing

**Business context:** Checkout is the most business-critical flow; losing sales during outages loses revenue.

**Technical problem:** create_sale validates stock server-side and is unavailable offline; the Sell tab blocks checkout when data is cached.

**Expected behaviour:** Sales can be completed offline with local stock validation, a provisional receipt and later server reconciliation.

**Acceptance criteria:**

- Offline sales receive a provisional reference and idempotency key.
- Local stock projection prevents selling more than the known quantity.
- On replay, server rejections (insufficient stock) are routed to a reconciliation queue rather than silently dropped.
- Receipts clearly indicate 'pending confirmation' until synced.

**Modules:** `sales`, `inventory`, `core/database`  
**Depends on:** SP-SYNC-001, SP-TXN-001, SP-TXN-006  
**Complexity:** High

**Suggested tests:**

- Record 5 sales offline, reconnect, assert 5 server sales and stock deduction.
- Replay twice and assert no duplicate sales.

### SP-SYNC-006 — Automatic synchronization when connectivity returns

**Business context:** Merchants should not have to remember to press a sync button.

**Technical problem:** isOnlineProvider only drives a banner; nothing reacts to connectivity changes.

**Expected behaviour:** A sync coordinator listens to connectivity and app lifecycle and drains the outbox when the backend is reachable.

**Acceptance criteria:**

- Sync starts within 5 seconds of verified reachability.
- Only one sync run executes at a time.
- Sync pauses when the app is backgrounded on iOS unless a background task is granted.

**Modules:** `core/services`, `app`  
**Depends on:** SP-SYNC-001, SP-NET-007  
**Complexity:** Medium

**Suggested tests:**

- Toggle airplane mode in an integration test and assert drain.
- Rapid connectivity flapping does not start concurrent runs.

### SP-SYNC-007 — Incremental synchronization

**Business context:** Businesses with thousands of products cannot re-download the whole catalogue on every refresh.

**Technical problem:** getProducts fetches all products and replaces the cache each time.

**Expected behaviour:** Pull changes since the last cursor using updated_at plus id as a tiebreaker.

**Acceptance criteria:**

- Per-entity sync cursors are stored in cache_metadata.
- Only rows changed since the cursor are fetched.
- Archived rows are applied as local deletions.
- A full resync can be forced from settings.

**Modules:** `products`, `categories`, `core/database`  
**Depends on:** SP-SYNC-014, SP-PERF-001  
**Complexity:** High

**Suggested tests:**

- Change 3 of 1,000 products server-side; assert only 3 rows fetched.
- Rows sharing the same updated_at are not skipped.

### SP-SYNC-008 — Synchronization progress tracking

**Business context:** Users need confidence that their offline work has reached the server.

**Technical problem:** There is no notion of pending work or sync progress in the UI.

**Expected behaviour:** A sync status indicator shows pending count, active progress and last successful sync.

**Acceptance criteria:**

- Shell shows pending mutation count.
- Progress reports processed/total during a run.
- Last successful sync time is persisted.

**Modules:** `app`, `core/widgets`, `core/services`  
**Depends on:** SP-SYNC-006  
**Complexity:** Medium

**Suggested tests:**

- Widget test for each sync state.
- Progress reaches 100% only after all mutations resolve.

### SP-SYNC-009 — Synchronization recovery after process death

**Business context:** Android aggressively kills background apps on low-memory devices common in the target market.

**Technical problem:** There is no persisted sync state; an interrupted run would leave ambiguous in-flight work.

**Expected behaviour:** In-flight mutations are re-evaluated at startup using idempotency keys, never blindly re-sent.

**Acceptance criteria:**

- Mutations left in_flight at startup are checked against the server before replay.
- No duplicate server writes after forced termination mid-run.

**Modules:** `core/services`, `sales`, `inventory`  
**Depends on:** SP-SYNC-002, SP-TXN-001  
**Complexity:** High

**Suggested tests:**

- Kill the process after the request is sent but before the response is stored; assert single server write.

### SP-SYNC-010 — Dependency ordering between pending operations

**Business context:** A product created offline and then sold offline must be created on the server before the sale.

**Technical problem:** Mutations have no dependency metadata.

**Expected behaviour:** Mutations declare dependencies; the dispatcher topologically orders them and blocks dependents on failure.

**Acceptance criteria:**

- Dependent mutations are not sent until prerequisites succeed.
- A failed prerequisite marks dependents as blocked with a reason.
- Cycles are rejected at enqueue time.

**Modules:** `core/services`  
**Depends on:** SP-SYNC-001  
**Complexity:** High

**Suggested tests:**

- Create category → product → sale offline and assert server order.
- Fail the product create and assert the sale is blocked.

### SP-SYNC-011 — Synchronization cancellation

**Business context:** Users on metered data may need to stop a large sync.

**Technical problem:** There is no sync to cancel and no cancellation primitives.

**Expected behaviour:** A running sync can be cancelled safely between mutations without corrupting state.

**Acceptance criteria:**

- Cancellation stops after the current mutation completes.
- Cancelled runs leave remaining mutations pending.
- UI reflects the cancelled state.

**Modules:** `core/services`  
**Depends on:** SP-SYNC-006, SP-NET-006  
**Complexity:** Medium

**Suggested tests:**

- Cancel mid-run and assert no mutation is left in_flight.

### SP-SYNC-012 — Retry scheduling for failed operations

**Business context:** Transient failures should resolve without operator intervention.

**Technical problem:** Failed operations are not retried; Riverpod automatic retry is deliberately disabled.

**Expected behaviour:** Retryable failures are rescheduled with backoff; permanent failures are parked for review.

**Acceptance criteria:**

- Errors are classified as retryable or permanent.
- Retry attempts and next-attempt time are persisted.
- Max attempts is configurable.

**Modules:** `core/services`, `core/errors`  
**Depends on:** SP-SYNC-001, SP-NET-002  
**Complexity:** Medium

**Suggested tests:**

- Simulate 3 transient failures then success; assert 4 attempts.
- Permanent 4xx errors are never retried.

### SP-SYNC-013 — Failed-operation management

**Business context:** Merchants need to see and resolve changes that could not be applied.

**Technical problem:** There is no UI for failed or blocked operations.

**Expected behaviour:** A screen lists failed mutations with the reason and offers retry, edit-and-retry or discard.

**Acceptance criteria:**

- Each failed mutation shows entity, action, error and time.
- Discard requires confirmation and reverts the local projection.
- Bulk retry is available.

**Modules:** `settings`, `core/services`  
**Depends on:** SP-SYNC-012  
**Complexity:** Medium

**Suggested tests:**

- Discarding a failed stock-out restores the projected quantity.
- Golden test for the list.

### SP-SYNC-014 — Deleted-record synchronization

**Business context:** Archived products and deleted categories must disappear from every device.

**Technical problem:** The cache is replaced wholesale; with incremental sync deleted rows would linger.

**Expected behaviour:** Server exposes tombstones (archived_at / deleted log) and clients apply them.

**Acceptance criteria:**

- Category hard deletes are recorded in a tombstone table via trigger.
- Clients remove tombstoned rows from the cache.
- Tombstones are garbage-collected after a retention window.

**Modules:** `supabase`, `products`, `categories`  
**Depends on:** None  
**Complexity:** Medium

**Suggested tests:**

- Delete a category on device A; assert removal on device B after incremental sync.

### SP-SYNC-015 — Background synchronization scheduling

**Business context:** Pending sales should sync even if the app is closed after a busy day.

**Technical problem:** No background execution is configured.

**Expected behaviour:** Use WorkManager (Android) and BGTaskScheduler (iOS) to run constrained background syncs.

**Acceptance criteria:**

- Background sync runs only on unmetered network when configured.
- Background runs share the same coordinator and locking as foreground runs.
- Platform setup is documented.

**Modules:** `core/services`, `android`, `ios`  
**Depends on:** SP-SYNC-006, SP-SYNC-009  
**Complexity:** High

**Suggested tests:**

- Trigger background task via adb/Xcode and assert outbox drained.

## Transaction reliability

Harden the sales flow beyond the current atomic, online-only create_sale function.

### SP-TXN-001 — Client-generated idempotency keys for sales

**Business context:** A cashier double-tapping or a retry after a timeout must never record the same sale twice.

**Technical problem:** create_sale has no idempotency key; a retried request after an ambiguous failure creates a duplicate sale and double-deducts stock.

**Expected behaviour:** Each checkout generates a UUID idempotency key stored with the sale and enforced unique per business.

**Acceptance criteria:**

- sales.idempotency_key column with unique (business_id, idempotency_key).
- create_sale returns the existing sale id when the key already exists.
- The key is generated when checkout starts and reused for retries.

**Modules:** `sales`, `supabase`  
**Depends on:** None  
**Complexity:** Medium

**Suggested tests:**

- Call create_sale twice with the same key; assert one sale and one deduction.
- Different keys create separate sales.

### SP-TXN-002 — Duplicate request reconciliation

**Business context:** Historical duplicates may already exist from network retries.

**Technical problem:** There is no detection of likely duplicate sales.

**Expected behaviour:** A reconciliation job flags sales with identical items, totals and cashier within a short window.

**Acceptance criteria:**

- Suspected duplicates are listed for owner review.
- Resolving a duplicate uses the reversal workflow, never hard deletes.

**Modules:** `sales`, `reports`  
**Depends on:** SP-TXN-001, SP-TXN-007  
**Complexity:** Medium

**Suggested tests:**

- Seed two identical sales 5 seconds apart and assert they are flagged.

### SP-TXN-003 — Recovery after ambiguous network timeouts

**Business context:** On unstable networks the request may succeed on the server while the client times out.

**Technical problem:** CheckoutController shows an error on any failure, inviting a retry that could duplicate the sale.

**Expected behaviour:** Ambiguous failures transition checkout to an 'unknown outcome' state that queries the server by idempotency key.

**Acceptance criteria:**

- Timeouts and connection resets are classified as ambiguous.
- The app polls for the sale by idempotency key before allowing a retry.
- The user sees a clear 'confirming payment' state.

**Modules:** `sales`, `core/errors`  
**Depends on:** SP-TXN-001, SP-TXN-004  
**Complexity:** High

**Suggested tests:**

- Drop the response after server commit; assert the app resolves to success without a duplicate.

### SP-TXN-004 — Persistent checkout state machine

**Business context:** Checkout must survive app restarts during payment confirmation.

**Technical problem:** Checkout state lives in widget state and an in-memory cart.

**Expected behaviour:** Model checkout as an explicit state machine (draft → submitting → confirmed | failed | unknown) persisted in Drift.

**Acceptance criteria:**

- All transitions are explicit and unit tested.
- State is restored on app start.
- Illegal transitions throw in debug builds.

**Modules:** `sales`, `core/database`  
**Depends on:** SP-TXN-001  
**Complexity:** Medium

**Suggested tests:**

- Exhaustive transition table test.
- Restart in 'submitting' resumes confirmation.

### SP-TXN-005 — Suspended cart recovery

**Business context:** Cashiers need to park a sale while serving another customer and recover carts after crashes.

**Technical problem:** The cart is in memory only and is lost on restart.

**Expected behaviour:** Carts can be parked, listed and resumed; the active cart is persisted.

**Acceptance criteria:**

- Multiple parked carts per user.
- Resumed carts revalidate prices and stock.
- Parked carts expire after a configurable period.

**Modules:** `sales`, `core/database`  
**Depends on:** SP-TXN-004  
**Complexity:** Medium

**Suggested tests:**

- Park, restart, resume and assert contents.
- Price change while parked is surfaced on resume.

### SP-TXN-006 — Offline transaction reconciliation

**Business context:** Offline sales can conflict with stock sold on another device.

**Technical problem:** No reconciliation exists because offline sales are not supported.

**Expected behaviour:** Rejected offline sales enter a reconciliation queue with options: partial fulfilment, override with negative-stock approval, or void.

**Acceptance criteria:**

- Every rejected offline sale is visible until resolved.
- Resolution actions are audited.
- Totals in reports exclude unresolved sales.

**Modules:** `sales`, `inventory`, `reports`  
**Depends on:** SP-SYNC-005  
**Complexity:** High

**Suggested tests:**

- Two devices sell the last unit offline; one sale is reconciled.

### SP-TXN-007 — Sales reversal and refund workflow

**Business context:** Customers return goods; mistakes at the till must be corrected without deleting records.

**Technical problem:** Sales are append-only with no reversal; the sale screen states refunds are unsupported.

**Expected behaviour:** A refund creates a linked negative transaction and restores stock through inventory movements.

**Acceptance criteria:**

- Full and partial refunds per line item.
- Refunds cannot exceed sold quantities.
- Stock is restored atomically with a 'refund' movement type.
- Dashboard and history reflect net revenue.

**Modules:** `sales`, `inventory`, `dashboard`, `supabase`  
**Depends on:** SP-SEC-004  
**Complexity:** High

**Suggested tests:**

- Partial refund of 2 of 5 units restores 2 units and reduces revenue.
- Second refund beyond remaining quantity is rejected.

### SP-TXN-008 — Advanced concurrent checkout handling

**Business context:** Busy shops run several tills against the same stock.

**Technical problem:** create_sale locks rows and rejects oversells, but tills only learn about shortages at submit time.

**Expected behaviour:** Introduce short-lived stock reservations when items are added to a cart.

**Acceptance criteria:**

- Reservations expire automatically.
- Available stock = on hand − active reservations.
- Reservation release on cart removal and checkout.

**Modules:** `sales`, `inventory`, `supabase`  
**Depends on:** SP-TXN-005  
**Complexity:** High

**Suggested tests:**

- Two carts reserve the last unit; second add is rejected.
- Expired reservations are released by a scheduled job.

## Networking

Add resilience primitives around Supabase and Dio calls. Today requests fail fast and the user retries manually.

### SP-NET-001 — Centralised retry framework

**Business context:** Intermittent mobile networks cause many transient failures.

**Technical problem:** Each repository wraps calls in try/catch with no retry; Riverpod's automatic retry is disabled globally.

**Expected behaviour:** A shared RetryPolicy applies to idempotent reads and to writes carrying idempotency keys.

**Acceptance criteria:**

- Policies are declared per operation type.
- Non-idempotent writes are never retried without a key.
- Retries are observable in telemetry.

**Modules:** `core/networking`, `core/errors`  
**Depends on:** SP-TXN-001  
**Complexity:** Medium

**Suggested tests:**

- Read succeeds after 2 transient failures.
- Unkeyed write is attempted once.

### SP-NET-002 — Exponential backoff with jitter

**Business context:** Synchronised retries from many devices can overload the backend after an outage.

**Technical problem:** No backoff implementation exists.

**Expected behaviour:** Full-jitter exponential backoff with caps, used by the retry framework and sync scheduler.

**Acceptance criteria:**

- Delay = random(0, min(cap, base * 2^attempt)).
- Deterministic in tests through an injectable random source and clock.

**Modules:** `core/networking`  
**Depends on:** SP-NET-001  
**Complexity:** Low

**Suggested tests:**

- Property test that delays stay within bounds.

### SP-NET-003 — Request deduplication

**Business context:** Multiple widgets can trigger identical requests simultaneously.

**Technical problem:** Identical in-flight requests are executed separately.

**Expected behaviour:** Identical in-flight GETs share a single future keyed by request signature.

**Acceptance criteria:**

- Concurrent identical reads produce one network call.
- Errors propagate to all subscribers.

**Modules:** `core/networking`  
**Depends on:** None  
**Complexity:** Medium

**Suggested tests:**

- Fire 5 identical requests and assert one HTTP call.

### SP-NET-004 — Request prioritisation

**Business context:** Checkout calls must not queue behind image uploads or background sync.

**Technical problem:** All requests compete equally.

**Expected behaviour:** A request scheduler with priority lanes (critical, interactive, background).

**Acceptance criteria:**

- Checkout and auth are critical.
- Background sync yields to interactive requests.
- Concurrency limits per lane are configurable.

**Modules:** `core/networking`, `core/services`  
**Depends on:** SP-SYNC-006  
**Complexity:** High

**Suggested tests:**

- Under load, a critical request starts before queued background ones.

### SP-NET-005 — Circuit breaker

**Business context:** During a backend outage every screen keeps hammering the API and timing out slowly.

**Technical problem:** No circuit breaker exists.

**Expected behaviour:** A breaker opens after consecutive failures, short-circuits calls and probes with half-open requests.

**Acceptance criteria:**

- Thresholds are configurable.
- Open state is surfaced to the UI as degraded mode.
- Half-open probe closes the circuit on success.

**Modules:** `core/networking`  
**Depends on:** SP-NET-001  
**Complexity:** Medium

**Suggested tests:**

- State-transition unit tests with a fake clock.

### SP-NET-006 — Advanced request cancellation

**Business context:** Leaving a screen should cancel its in-flight requests to save data.

**Technical problem:** Requests continue after their consumer is disposed.

**Expected behaviour:** Cancellation tokens tied to provider lifecycles cancel Dio and Supabase requests where supported.

**Acceptance criteria:**

- autoDispose providers cancel their requests on dispose.
- Cancelled requests never surface as errors.

**Modules:** `core/networking`  
**Depends on:** None  
**Complexity:** Medium

**Suggested tests:**

- Dispose a provider mid-request; assert cancellation and no error state.

### SP-NET-007 — Network quality detection

**Business context:** Being connected to Wi-Fi does not mean the internet or Supabase is reachable.

**Technical problem:** isOnlineProvider only checks for a network interface.

**Expected behaviour:** Combine interface state with periodic lightweight reachability checks to Supabase and measure latency.

**Acceptance criteria:**

- States: offline, constrained, online.
- Checks back off while offline.
- Constrained mode can defer image uploads.

**Modules:** `core/services`, `core/networking`  
**Depends on:** None  
**Complexity:** Medium

**Suggested tests:**

- Captive portal simulation reports offline despite Wi-Fi.

### SP-NET-008 — Structured networking telemetry

**Business context:** Support needs to diagnose slow or failing requests from the field.

**Technical problem:** No request metrics are recorded.

**Expected behaviour:** Dio and Supabase calls emit structured events (operation, duration, status, retry count) without PII.

**Acceptance criteria:**

- Events are sampled and batched.
- No request bodies or personal data are logged.
- Events can be exported to the observability backend.

**Modules:** `core/networking`  
**Depends on:** SP-INFRA-005  
**Complexity:** Medium

**Suggested tests:**

- Assert redaction of emails and phone numbers in emitted events.

### SP-NET-009 — Advanced session recovery coordination

**Business context:** Several requests may fail simultaneously with expired tokens after the app resumes.

**Technical problem:** Supabase Auth refreshes tokens, but app-level requests do not coordinate around refresh or forced sign-out.

**Expected behaviour:** A single-flight session refresh gate queues requests during refresh and routes unrecoverable sessions to sign-in.

**Acceptance criteria:**

- Only one refresh runs at a time.
- Queued requests resume after refresh.
- Revoked sessions clear local caches and navigate to login.

**Modules:** `authentication`, `core/networking`  
**Depends on:** None  
**Complexity:** High

**Suggested tests:**

- Expire the token and fire 10 requests; assert one refresh.

## Data persistence

Conflict handling, versioning and broader local storage beyond the current product/category cache.

### SP-PERS-001 — Entity versioning

**Business context:** Concurrent edits from several devices need a reliable way to detect stale data.

**Technical problem:** Rows have updated_at only; there is no monotonic version.

**Expected behaviour:** Add an integer version column incremented by trigger on every update for mutable entities.

**Acceptance criteria:**

- products, categories, suppliers, customers have version columns.
- Version increments atomically on update.
- Version is included in all DTOs and the cache.

**Modules:** `supabase`, `products`, `categories`, `suppliers`, `customers`  
**Depends on:** None  
**Complexity:** Medium

**Suggested tests:**

- Migration test asserts increment on update.

### SP-PERS-002 — Optimistic concurrency control

**Business context:** Two staff editing the same product price must not silently overwrite each other.

**Technical problem:** updateProduct overwrites the row unconditionally.

**Expected behaviour:** Updates include the expected version and fail with a conflict error when stale.

**Acceptance criteria:**

- Stale writes return a typed ConflictException.
- No partial update on conflict.

**Modules:** `products`, `core/errors`  
**Depends on:** SP-PERS-001  
**Complexity:** Medium

**Suggested tests:**

- Two sequential updates with the same base version; second fails.

### SP-PERS-003 — Concurrent product modification detection

**Business context:** Users should know when the product they are editing changed elsewhere.

**Technical problem:** Forms load once and never compare against fresh server state.

**Expected behaviour:** The edit form detects newer versions (on save or via realtime) and offers to review changes.

**Acceptance criteria:**

- Banner appears when a newer version exists.
- User can reload or continue to the conflict screen.

**Modules:** `products`  
**Depends on:** SP-PERS-002  
**Complexity:** Medium

**Suggested tests:**

- Widget test for the stale banner.

### SP-PERS-004 — Field-level merge strategies

**Business context:** Most concurrent edits touch different fields and can merge automatically.

**Technical problem:** There is no merge logic.

**Expected behaviour:** Three-way merge per field using base, local and remote values with per-field policies.

**Acceptance criteria:**

- Non-overlapping changes merge automatically.
- Overlapping changes escalate to the conflict UI.
- Stock quantity is never merged (movement-based only).

**Modules:** `products`, `core/database`  
**Depends on:** SP-PERS-001, SP-SYNC-003  
**Complexity:** High

**Suggested tests:**

- Table-driven merge tests for every product field.

### SP-PERS-005 — Conflict resolution interface

**Business context:** Owners must decide how to resolve true conflicts.

**Technical problem:** No conflict UI exists.

**Expected behaviour:** Side-by-side comparison with keep mine / keep theirs / edit per field.

**Acceptance criteria:**

- Accessible from failed operations and edit forms.
- Resolution produces a new versioned write.

**Modules:** `products`, `settings`  
**Depends on:** SP-PERS-004  
**Complexity:** Medium

**Suggested tests:**

- Golden tests for conflict layouts.

### SP-PERS-006 — Multi-device reconciliation

**Business context:** Owners use a phone and a tablet; staff use shared devices.

**Technical problem:** Caches on different devices can diverge indefinitely.

**Expected behaviour:** Periodic checksum comparison per entity set triggers targeted resync.

**Acceptance criteria:**

- Server exposes per-business checksums.
- Mismatch triggers incremental resync of the affected entity.

**Modules:** `supabase`, `core/services`  
**Depends on:** SP-SYNC-007  
**Complexity:** High

**Suggested tests:**

- Corrupt a local row and assert repair after reconciliation.

### SP-PERS-007 — Stale-write prevention for pricing

**Business context:** Selling at an outdated price causes revenue loss.

**Technical problem:** Cart prices are previews from the last fetch; the server always uses current prices, so totals can differ from what the cashier saw.

**Expected behaviour:** Checkout compares cart prices with server prices and asks for confirmation on change.

**Acceptance criteria:**

- create_sale accepts expected unit prices and rejects mismatches with details.
- UI shows a price-change dialog before retrying.

**Modules:** `sales`, `supabase`  
**Depends on:** SP-PERS-001  
**Complexity:** Medium

**Suggested tests:**

- Change a price after adding to cart; assert confirmation is required.

### SP-PERS-008 — Local cache for customers, suppliers and sales history

**Business context:** Owners want to look up customers and recent sales while offline.

**Technical problem:** Only products and categories are cached.

**Expected behaviour:** Extend the Drift schema with read-only caches for customers, suppliers and recent sales.

**Acceptance criteria:**

- New tables with a schema migration from v1.
- Repositories fall back to cache like products.
- Cache cleared on sign-out.

**Modules:** `core/database`, `customers`, `suppliers`, `sales`  
**Depends on:** SP-PERS-009  
**Complexity:** Medium

**Suggested tests:**

- Offline customer list renders from cache.

### SP-PERS-009 — Drift schema migration strategy

**Business context:** Local schema changes must not wipe user data or crash on upgrade.

**Technical problem:** AppDatabase is at schemaVersion 1 without a migration plan or exported schemas.

**Expected behaviour:** Adopt drift_dev schema export and step-by-step migrations with generated tests.

**Acceptance criteria:**

- Schemas are exported per version into the repo.
- MigrationStrategy covers every version step.
- CI verifies migrations.

**Modules:** `core/database`  
**Depends on:** None  
**Complexity:** Medium

**Suggested tests:**

- Generated migration tests from v1 to latest.

### SP-PERS-010 — Encrypted local database

**Business context:** Cached business data on shared or lost devices is sensitive.

**Technical problem:** The SQLite cache is unencrypted.

**Expected behaviour:** Use SQLCipher with a key held in secure storage.

**Acceptance criteria:**

- Database is unreadable without the key.
- Key rotation on sign-out.
- Performance impact measured.

**Modules:** `core/database`, `core/services`  
**Depends on:** SP-PERS-009  
**Complexity:** Medium

**Suggested tests:**

- Open the database file without the key and assert failure.

## Performance

Scale the straightforward, full-list implementations to large catalogues and histories.

### SP-PERF-001 — Cursor-based pagination for products

**Business context:** Supermarkets can have 10,000+ SKUs.

**Technical problem:** getProducts loads every product in a single request.

**Expected behaviour:** Keyset pagination on (name, id) with infinite scrolling.

**Acceptance criteria:**

- Pages of 50 items.
- Stable ordering without duplicates or gaps during inserts.
- Cache stores pages consistently.

**Modules:** `products`, `inventory`, `sales`  
**Depends on:** None  
**Complexity:** Medium

**Suggested tests:**

- Insert rows between page loads and assert no duplicates.

### SP-PERF-002 — Server-side indexed search

**Business context:** Client-side filtering does not scale and requires the full list.

**Technical problem:** ProductFilter filters the in-memory list.

**Expected behaviour:** Use pg_trgm indexes and an RPC for name/SKU/barcode search with ranking.

**Acceptance criteria:**

- Search latency p95 < 300 ms on 50k products.
- Exact barcode/SKU matches rank first.

**Modules:** `products`, `supabase`  
**Depends on:** SP-PERF-001  
**Complexity:** Medium

**Suggested tests:**

- EXPLAIN shows index usage.
- Ranking tests.

### SP-PERF-003 — Search debouncing and query cancellation

**Business context:** Typing fires a filter on every keystroke.

**Technical problem:** Search runs synchronously on every change with no debounce.

**Expected behaviour:** Debounce input and cancel superseded remote queries.

**Acceptance criteria:**

- 300 ms debounce.
- Only the latest query result is rendered.

**Modules:** `products`, `sales`, `customers`, `suppliers`  
**Depends on:** SP-PERF-002, SP-NET-006  
**Complexity:** Low

**Suggested tests:**

- Fake-async test asserts a single query after rapid typing.

### SP-PERF-004 — Paginated sales history and movements

**Business context:** History screens load the latest 100 records only.

**Technical problem:** There is no way to see older history, and larger limits would be slow.

**Expected behaviour:** Keyset pagination by created_at desc with date grouping preserved.

**Acceptance criteria:**

- Infinite scroll loads older records.
- Group headers remain correct across page boundaries.

**Modules:** `sales`, `inventory`, `customers`  
**Depends on:** None  
**Complexity:** Medium

**Suggested tests:**

- Group header continuity test.

### SP-PERF-005 — Isolate-based data processing

**Business context:** Large JSON payloads and cache writes cause frame drops on low-end Android devices.

**Technical problem:** Parsing and caching run on the UI isolate.

**Expected behaviour:** Move heavy parsing and batch cache writes to background isolates.

**Acceptance criteria:**

- No frame > 16 ms during a 5k product sync on a reference device.
- Drift runs in a background isolate.

**Modules:** `core/database`, `products`  
**Depends on:** SP-PERF-010  
**Complexity:** Medium

**Suggested tests:**

- Benchmark before/after.

### SP-PERF-006 — Advanced image caching and thumbnails

**Business context:** Product images are downloaded at full size every time via signed URLs.

**Technical problem:** Image.network has no disk cache and signed URLs change hourly, defeating caching.

**Expected behaviour:** Use a disk cache keyed by storage path, request resized thumbnails via storage transforms and refresh URLs transparently.

**Acceptance criteria:**

- Cache key is independent of the signed URL token.
- Thumbnails ≤ 200px in lists.
- Images available offline once viewed.

**Modules:** `products`, `core/widgets`  
**Depends on:** None  
**Complexity:** Medium

**Suggested tests:**

- Offline list shows previously viewed thumbnails.

### SP-PERF-007 — Fine-grained state subscription optimization

**Business context:** Entire screens rebuild when unrelated product fields change.

**Technical problem:** Widgets watch full provider values.

**Expected behaviour:** Use select, family providers per item and const widgets to minimise rebuilds.

**Acceptance criteria:**

- Rebuild counts measured and reduced on key screens.

**Modules:** `products`, `sales`, `dashboard`  
**Depends on:** SP-PERF-010  
**Complexity:** Medium

**Suggested tests:**

- Rebuild counter tests.

### SP-PERF-008 — Dashboard aggregation caching

**Business context:** dashboard_summary scans sales and products on every load.

**Technical problem:** Aggregations are computed on demand.

**Expected behaviour:** Maintain daily summary tables updated by triggers or scheduled jobs.

**Acceptance criteria:**

- Summary query constant time regardless of history size.
- Figures match on-demand aggregation.

**Modules:** `dashboard`, `supabase`  
**Depends on:** None  
**Complexity:** Medium

**Suggested tests:**

- Consistency test between cached and live aggregates.

### SP-PERF-009 — Query optimization for large datasets

**Business context:** Indexes are basic and untested against realistic volumes.

**Technical problem:** No load data or query plans exist.

**Expected behaviour:** Generate 1M-row datasets, profile hot queries and add covering/partial indexes.

**Acceptance criteria:**

- Documented EXPLAIN ANALYZE for top 10 queries.
- RLS helper functions verified to be inlined or cached.

**Modules:** `supabase`  
**Depends on:** SP-TEST-010  
**Complexity:** Medium

**Suggested tests:**

- Load-test scripts in repo.

### SP-PERF-010 — Performance profiling infrastructure

**Business context:** Regressions cannot be detected without measurements.

**Technical problem:** No benchmarks or traces exist.

**Expected behaviour:** Integration-test-based performance traces for startup, product list scroll and checkout.

**Acceptance criteria:**

- Timeline summaries exported in CI.
- Budgets fail the build when exceeded.

**Modules:** `integration_test`, `infra`  
**Depends on:** SP-INFRA-001  
**Complexity:** Medium

**Suggested tests:**

- Trace scroll of 1,000 products.

## Inventory

Advanced inventory capabilities beyond single-location stock with manual adjustments.

### SP-INV-001 — Camera-based barcode scanning

**Business context:** Typing SKUs at the till is slow and error-prone.

**Technical problem:** Barcode is a text field only.

**Expected behaviour:** Scan EAN/UPC/QR with the camera to find products in sell, search and adjustment flows.

**Acceptance criteria:**

- Scan adds to cart in one step.
- Unknown barcodes offer to create a product.
- Works in low light with torch toggle.

**Modules:** `sales`, `products`, `inventory`  
**Depends on:** None  
**Complexity:** Medium

**Suggested tests:**

- Mock scanner stream adds the matching product.

### SP-INV-002 — Barcode generation and label printing

**Business context:** Many local products have no manufacturer barcode.

**Technical problem:** There is no barcode generation.

**Expected behaviour:** Generate internal EAN-13 codes and print shelf labels via PDF or Bluetooth printers.

**Acceptance criteria:**

- Generated codes are unique per business.
- Label PDF includes name, price and barcode.

**Modules:** `products`  
**Depends on:** SP-REP-003  
**Complexity:** Medium

**Suggested tests:**

- Checksum validation tests.

### SP-INV-003 — Bulk product import

**Business context:** Onboarding a shop with hundreds of products one by one is impractical.

**Technical problem:** Products can only be created individually.

**Expected behaviour:** CSV/XLSX import with column mapping, validation preview and atomic commit.

**Acceptance criteria:**

- Row-level validation errors shown before import.
- Import is all-or-nothing.
- Opening stock creates movements.

**Modules:** `products`, `supabase`  
**Depends on:** None  
**Complexity:** High

**Suggested tests:**

- Import 1,000 rows with 3 invalid rows and assert none committed.

### SP-INV-004 — CSV export

**Business context:** Accountants request stock lists in spreadsheets.

**Technical problem:** No export exists.

**Expected behaviour:** Export products and stock levels to CSV and share via the OS share sheet.

**Acceptance criteria:**

- Export respects current filters.
- Money exported as decimal strings.

**Modules:** `products`, `inventory`  
**Depends on:** None  
**Complexity:** Low

**Suggested tests:**

- CSV escaping tests.

### SP-INV-005 — Purchase orders

**Business context:** Restocking is planned with suppliers before goods arrive.

**Technical problem:** Stock-in is a manual adjustment with a reason.

**Expected behaviour:** Create, send and track purchase orders per supplier.

**Acceptance criteria:**

- PO statuses: draft, sent, partially received, received, cancelled.
- PO totals at cost price.

**Modules:** `suppliers`, `inventory`, `supabase`  
**Depends on:** None  
**Complexity:** High

**Suggested tests:**

- Status transition tests.

### SP-INV-006 — Goods received against purchase orders

**Business context:** Receiving should update stock from the PO without retyping.

**Technical problem:** No receiving workflow exists.

**Expected behaviour:** Receive full or partial PO lines, creating stock_in movements atomically.

**Acceptance criteria:**

- Over-receiving requires confirmation.
- Cost price optionally updated from PO.

**Modules:** `inventory`, `suppliers`  
**Depends on:** SP-INV-005  
**Complexity:** Medium

**Suggested tests:**

- Partial receipt updates PO status and stock.

### SP-INV-007 — Multiple warehouses and locations

**Business context:** Growing businesses have a shop floor and a storeroom or several branches.

**Technical problem:** Stock is a single quantity per product.

**Expected behaviour:** Introduce locations with per-location stock levels.

**Acceptance criteria:**

- Stock table keyed by product and location.
- Sales deduct from the till's location.
- Existing data migrates to a default location.

**Modules:** `inventory`, `sales`, `supabase`  
**Depends on:** None  
**Complexity:** High

**Suggested tests:**

- Migration preserves totals.

### SP-INV-008 — Stock transfers

**Business context:** Moving goods between locations must be tracked.

**Technical problem:** No locations exist to transfer between.

**Expected behaviour:** Transfers with dispatch and receipt steps and in-transit quantities.

**Acceptance criteria:**

- Transfers are atomic per step.
- In-transit stock excluded from available stock.

**Modules:** `inventory`  
**Depends on:** SP-INV-007  
**Complexity:** High

**Suggested tests:**

- Dispatch then receive keeps the global total constant.

### SP-INV-009 — Batch and lot tracking

**Business context:** Pharmacy and food retailers must trace batches for recalls.

**Technical problem:** Stock is not tracked by batch.

**Expected behaviour:** Track lots on receipt and consume them FIFO/FEFO on sale.

**Acceptance criteria:**

- Sale items reference consumed lots.
- Recall report lists customers per lot.

**Modules:** `inventory`, `sales`  
**Depends on:** SP-INV-006  
**Complexity:** High

**Suggested tests:**

- FEFO consumption order tests.

### SP-INV-010 — Expiration date tracking

**Business context:** Expired goods cause losses and regulatory risk.

**Technical problem:** No expiry data is captured.

**Expected behaviour:** Capture expiry per lot and alert ahead of expiry.

**Acceptance criteria:**

- Dashboard shows items expiring in 30 days.
- Expired lots blocked from sale.

**Modules:** `inventory`, `dashboard`  
**Depends on:** SP-INV-009  
**Complexity:** Medium

**Suggested tests:**

- Clock-controlled expiry alert tests.

### SP-INV-011 — Product variants

**Business context:** Clothing and phone accessories come in sizes and colours.

**Technical problem:** Each variant must be a separate product.

**Expected behaviour:** Parent products with variant attributes and per-variant SKU, price and stock.

**Acceptance criteria:**

- Variant matrix editor.
- Sales and stock operate on variants.

**Modules:** `products`, `sales`, `inventory`, `supabase`  
**Depends on:** None  
**Complexity:** High

**Suggested tests:**

- Variant SKU uniqueness tests.

### SP-INV-012 — Stock reconciliation

**Business context:** Periodic stock counts reveal shrinkage.

**Technical problem:** Only individual adjustments exist; there is no count session.

**Expected behaviour:** Count sessions capture counted quantities and post variances as one atomic batch.

**Acceptance criteria:**

- Counts can be saved and resumed.
- Variance report before posting.
- Posting creates adjustment movements.

**Modules:** `inventory`  
**Depends on:** None  
**Complexity:** Medium

**Suggested tests:**

- Concurrent sale during a count is handled.

### SP-INV-013 — Inventory forecasting

**Business context:** Owners want to know when items will run out.

**Technical problem:** No demand analysis exists.

**Expected behaviour:** Forecast days-of-cover from recent sales velocity.

**Acceptance criteria:**

- Days-of-cover shown per product.
- Forecast method documented.

**Modules:** `inventory`, `reports`  
**Depends on:** SP-REP-006  
**Complexity:** Medium

**Suggested tests:**

- Velocity calculation tests on fixtures.

### SP-INV-014 — Automated reorder suggestions

**Business context:** Reordering is reactive to low-stock alerts.

**Technical problem:** Thresholds are static and manual.

**Expected behaviour:** Suggest reorder quantities from forecast and lead time, convertible to purchase orders.

**Acceptance criteria:**

- Suggestions grouped by supplier.
- One-tap creation of draft POs.

**Modules:** `inventory`, `suppliers`  
**Depends on:** SP-INV-005, SP-INV-013  
**Complexity:** Medium

**Suggested tests:**

- Suggestion calculation tests.

### SP-INV-015 — Advanced inventory valuation

**Business context:** Inventory value uses current cost price × quantity, which misstates value when costs change.

**Technical problem:** No cost layers exist.

**Expected behaviour:** Support FIFO and weighted-average costing with cost layers.

**Acceptance criteria:**

- Valuation method selectable per business.
- COGS recorded per sale item.

**Modules:** `inventory`, `reports`, `supabase`  
**Depends on:** SP-INV-006  
**Complexity:** High

**Suggested tests:**

- Valuation tests against worked examples.

## Reporting

Reporting beyond the basic dashboard and sales history.

### SP-REP-001 — Custom date range reports

**Business context:** Owners review performance by week, month or custom periods.

**Technical problem:** Dashboard shows today and the last 7 days only.

**Expected behaviour:** Date range picker with sales totals, counts and average basket for any range.

**Acceptance criteria:**

- Ranges respect the business timezone.
- Presets for today, week, month, last month.

**Modules:** `reports`, `supabase`  
**Depends on:** None  
**Complexity:** Medium

**Suggested tests:**

- Timezone boundary tests for Africa/Lagos.

### SP-REP-002 — Profit and loss report

**Business context:** Owners need margins, not just revenue.

**Technical problem:** Cost price is stored on sale items but never reported.

**Expected behaviour:** Gross profit by period using sale_items.cost_price snapshots.

**Acceptance criteria:**

- Revenue, COGS, gross profit and margin %.
- Discounts handled correctly.

**Modules:** `reports`  
**Depends on:** SP-REP-001  
**Complexity:** Medium

**Suggested tests:**

- Fixture-based P&L assertions.

### SP-REP-003 — PDF report generation

**Business context:** Reports are shared with partners and banks.

**Technical problem:** No document generation exists.

**Expected behaviour:** Generate branded PDFs for sales summaries and receipts.

**Acceptance criteria:**

- PDFs render NGN correctly.
- Share via OS sheet.

**Modules:** `reports`, `sales`  
**Depends on:** SP-REP-001  
**Complexity:** Medium

**Suggested tests:**

- Golden PDF snapshot tests.

### SP-REP-004 — CSV report generation

**Business context:** Accountants import data into spreadsheets.

**Technical problem:** No exports exist.

**Expected behaviour:** Export any report table to CSV.

**Acceptance criteria:**

- Consistent column naming.
- Decimal money strings.

**Modules:** `reports`  
**Depends on:** SP-REP-001  
**Complexity:** Low

**Suggested tests:**

- CSV formatting tests.

### SP-REP-005 — Advanced financial charts

**Business context:** A 7-day bar chart is insufficient for trend analysis.

**Technical problem:** Only one basic chart exists.

**Expected behaviour:** Line, stacked bar and payment-method breakdown charts with interactive ranges.

**Acceptance criteria:**

- Charts readable on small screens.
- Accessible data table alternative.

**Modules:** `reports`, `dashboard`  
**Depends on:** SP-REP-001  
**Complexity:** Medium

**Suggested tests:**

- Golden tests for each chart.

### SP-REP-006 — Product performance analytics

**Business context:** Owners want to know best and worst sellers.

**Technical problem:** No per-product sales aggregation exists.

**Expected behaviour:** Top/bottom products by units, revenue and margin; slow movers report.

**Acceptance criteria:**

- Sortable rankings by period.
- Links to product detail.

**Modules:** `reports`, `products`  
**Depends on:** SP-REP-001  
**Complexity:** Medium

**Suggested tests:**

- Ranking query tests.

### SP-REP-007 — Customer segmentation

**Business context:** Loyal customers should be recognised and targeted.

**Technical problem:** Customer detail shows only raw purchase history.

**Expected behaviour:** RFM segmentation with segment lists.

**Acceptance criteria:**

- Segments recalculated nightly.
- Segment shown on customer profile.

**Modules:** `customers`, `reports`  
**Depends on:** SP-REP-001  
**Complexity:** Medium

**Suggested tests:**

- RFM scoring tests.

### SP-REP-008 — Supplier performance analytics

**Business context:** Choosing reliable suppliers needs data.

**Technical problem:** Suppliers are contact records only.

**Expected behaviour:** Lead time, fill rate and cost trends per supplier.

**Acceptance criteria:**

- Requires PO receiving data.
- Comparisons across suppliers of the same product.

**Modules:** `suppliers`, `reports`  
**Depends on:** SP-INV-006  
**Complexity:** Medium

**Suggested tests:**

- Lead time calculation tests.

### SP-REP-009 — Sales forecasting

**Business context:** Owners plan cash flow and staffing from expected sales.

**Technical problem:** No forecasting exists.

**Expected behaviour:** Seasonality-aware forecasts of daily revenue.

**Acceptance criteria:**

- Forecast with confidence band.
- Backtest error reported.

**Modules:** `reports`  
**Depends on:** SP-REP-001  
**Complexity:** High

**Suggested tests:**

- Backtesting harness.

### SP-REP-010 — Comparative period analysis

**Business context:** Owners compare this month with last month or last year.

**Technical problem:** No comparisons are available.

**Expected behaviour:** Show deltas versus previous period for all report metrics.

**Acceptance criteria:**

- Percentage and absolute change.
- Handles zero baselines.

**Modules:** `reports`, `dashboard`  
**Depends on:** SP-REP-001  
**Complexity:** Low

**Suggested tests:**

- Zero-baseline tests.

## Architecture

Architectural capabilities intentionally deferred to keep the initial codebase simple.

### SP-ARCH-001 — Centralised invalidation and dependency management

**Business context:** Controllers manually invalidate a hand-picked set of providers after each mutation.

**Technical problem:** Invalidation lists are duplicated across features and easy to miss (e.g. a new screen not refreshing after a sale).

**Expected behaviour:** Introduce a domain change notification layer that providers subscribe to by entity type.

**Acceptance criteria:**

- Mutations publish typed change notifications.
- Providers declare the entity types they depend on.
- Existing manual invalidations removed.

**Modules:** `core`, `all features`  
**Depends on:** None  
**Complexity:** Medium

**Suggested tests:**

- After a sale, every provider depending on products/sales refreshes.

### SP-ARCH-002 — Custom event bus for domain events

**Business context:** Cross-feature reactions (e.g. low stock after sale) need decoupled communication.

**Technical problem:** Features import each other's providers directly.

**Expected behaviour:** Typed in-process event bus with domain events (SaleCompleted, StockAdjusted).

**Acceptance criteria:**

- Events are immutable and typed.
- Subscriptions are lifecycle-bound.

**Modules:** `core`  
**Depends on:** SP-ARCH-001  
**Complexity:** Medium

**Suggested tests:**

- Subscription disposal tests.

### SP-ARCH-003 — Feature flag framework

**Business context:** New features must roll out gradually.

**Technical problem:** There is no flagging mechanism.

**Expected behaviour:** Flags with local defaults and remote overrides, readable through a provider.

**Acceptance criteria:**

- Flags are typed.
- Flags can be overridden in tests and debug menu.

**Modules:** `core`  
**Depends on:** SP-ARCH-004  
**Complexity:** Low

**Suggested tests:**

- Override tests.

### SP-ARCH-004 — Remote configuration

**Business context:** Operational parameters (thresholds, limits) should change without releases.

**Technical problem:** Constants are compiled into AppConstants.

**Expected behaviour:** Fetch remote config from Supabase with caching and safe defaults.

**Acceptance criteria:**

- Config versioned and validated.
- App works with defaults when offline.

**Modules:** `core/config`  
**Depends on:** None  
**Complexity:** Low

**Suggested tests:**

- Invalid config falls back to defaults.

### SP-ARCH-005 — Deep linking

**Business context:** Email links (password recovery, invitations) and shared receipts should open the app.

**Technical problem:** Deep links are disabled; password recovery uses an emailed one-time code instead.

**Expected behaviour:** Configure universal/app links and route them through GoRouter safely.

**Acceptance criteria:**

- Supabase recovery and invite links handled.
- Unauthenticated deep links resume after login.

**Modules:** `app/router`, `authentication`  
**Depends on:** None  
**Complexity:** Medium

**Suggested tests:**

- Route parsing tests for every link type.

### SP-ARCH-006 — Navigation state restoration

**Business context:** Android may restore the app into a fresh process.

**Technical problem:** Navigation stack and form drafts are lost on process death.

**Expected behaviour:** Enable restoration for routes and critical form state.

**Acceptance criteria:**

- Product form drafts restored.
- Cart route restored.

**Modules:** `app/router`, `products`, `sales`  
**Depends on:** SP-TXN-005  
**Complexity:** Medium

**Suggested tests:**

- Restoration integration tests.

### SP-ARCH-007 — Separate DTOs from domain entities

**Business context:** Domain entities currently double as JSON models for the API and the cache.

**Technical problem:** Schema changes in Supabase leak into the domain layer.

**Expected behaviour:** Introduce data-layer DTOs with explicit mappers.

**Acceptance criteria:**

- Domain entities have no JSON annotations.
- Mapper tests for every DTO.

**Modules:** `all features`  
**Depends on:** None  
**Complexity:** Medium

**Suggested tests:**

- Mapper round-trip tests.

### SP-ARCH-008 — Modular package extraction

**Business context:** Build times and ownership boundaries will grow with the team.

**Technical problem:** Everything lives in a single package.

**Expected behaviour:** Extract core, design system and features into workspace packages.

**Acceptance criteria:**

- Pub workspaces configured.
- No cyclic dependencies between packages.

**Modules:** `repository`  
**Depends on:** SP-ARCH-007  
**Complexity:** High

**Suggested tests:**

- CI builds each package independently.

### SP-ARCH-009 — Multi-business membership and switching

**Business context:** Accountants and multi-shop owners belong to several businesses.

**Technical problem:** Onboarding allows one business per user and the session picks the first membership.

**Expected behaviour:** Business switcher with per-business caches and scoped providers.

**Acceptance criteria:**

- create_business allows additional businesses.
- Switching clears or scopes caches.
- Last selected business remembered.

**Modules:** `authentication`, `core/database`, `supabase`  
**Depends on:** SP-SEC-004  
**Complexity:** Medium

**Suggested tests:**

- Switching never shows another business's cached data.

## Security

Security and permission features beyond authentication and RLS business isolation.

### SP-SEC-001 — Biometric application lock

**Business context:** Shared counters expose business data to anyone holding the phone.

**Technical problem:** The app opens straight into the dashboard when a session exists.

**Expected behaviour:** Optional biometric/PIN lock on launch and resume.

**Acceptance criteria:**

- Fallback to device credential.
- Lock state survives restarts.

**Modules:** `authentication`, `settings`  
**Depends on:** None  
**Complexity:** Medium

**Suggested tests:**

- Lock flow widget tests with a fake authenticator.

### SP-SEC-002 — Configurable inactivity timeout

**Business context:** Unattended devices should lock automatically.

**Technical problem:** Sessions remain open indefinitely.

**Expected behaviour:** Lock or sign out after configurable inactivity.

**Acceptance criteria:**

- Timer resets on interaction.
- Checkout in progress is not interrupted.

**Modules:** `authentication`, `app`  
**Depends on:** SP-SEC-001  
**Complexity:** Low

**Suggested tests:**

- Fake-clock timeout tests.

### SP-SEC-003 — Multi-factor authentication UI

**Business context:** Owners want stronger account protection.

**Technical problem:** Only email and password are supported.

**Expected behaviour:** TOTP enrolment and challenge using Supabase MFA.

**Acceptance criteria:**

- Enrol, verify and unenrol flows.
- AAL2 required for owner-only actions.

**Modules:** `authentication`, `settings`  
**Depends on:** None  
**Complexity:** Medium

**Suggested tests:**

- MFA challenge flow tests.

### SP-SEC-004 — Advanced role management

**Business context:** Cashiers should not edit prices or see profit.

**Technical problem:** business_members has owner/staff roles but all members have equal permissions.

**Expected behaviour:** Roles (owner, manager, cashier) enforced in RLS and the UI.

**Acceptance criteria:**

- RLS policies check roles for writes.
- UI hides disallowed actions.
- Role changes take effect without reinstall.

**Modules:** `supabase`, `all features`  
**Depends on:** None  
**Complexity:** High

**Suggested tests:**

- pgTAP tests per role and table.

### SP-SEC-005 — Staff invitation workflow

**Business context:** Owners need to add staff to their business.

**Technical problem:** Memberships can only be created by create_business for the owner.

**Expected behaviour:** Invite by email; invitee joins the business with a role.

**Acceptance criteria:**

- Invites expire.
- Only owners can invite.
- Accepted invites create memberships atomically.

**Modules:** `authentication`, `settings`, `supabase`  
**Depends on:** SP-SEC-004, SP-ARCH-005  
**Complexity:** Medium

**Suggested tests:**

- Expired invite rejection test.

### SP-SEC-006 — Granular feature permissions

**Business context:** Some businesses need custom permission sets.

**Technical problem:** Permissions are not configurable.

**Expected behaviour:** Permission matrix per role stored server-side and enforced in RLS and UI.

**Acceptance criteria:**

- Permission checks centralised.
- Defaults per role.

**Modules:** `supabase`, `core`  
**Depends on:** SP-SEC-004  
**Complexity:** High

**Suggested tests:**

- Matrix-driven policy tests.

### SP-SEC-007 — Device management

**Business context:** Owners must revoke access from lost devices.

**Technical problem:** Sessions are not visible or revocable.

**Expected behaviour:** List active sessions/devices and sign out remotely.

**Acceptance criteria:**

- Remote sign-out clears local cache on next launch.

**Modules:** `authentication`, `settings`  
**Depends on:** None  
**Complexity:** Medium

**Suggested tests:**

- Revoked session handling test.

### SP-SEC-008 — Security audit log and dashboard

**Business context:** Owners need to know who changed prices or adjusted stock.

**Technical problem:** Only inventory movements and sales record created_by.

**Expected behaviour:** Audit table populated by triggers for sensitive changes and a dashboard to browse it.

**Acceptance criteria:**

- Audit rows immutable.
- Filters by user, entity and date.

**Modules:** `supabase`, `settings`  
**Depends on:** SP-SEC-004  
**Complexity:** Medium

**Suggested tests:**

- Trigger tests for price changes.

### SP-SEC-009 — Sensitive screen privacy controls

**Business context:** Revenue figures appear in the app switcher and screenshots.

**Technical problem:** No privacy protections are applied.

**Expected behaviour:** Blur on backgrounding and optional screenshot blocking for financial screens.

**Acceptance criteria:**

- Android FLAG_SECURE on selected routes.
- iOS snapshot overlay.

**Modules:** `app`, `dashboard`, `reports`  
**Depends on:** None  
**Complexity:** Low

**Suggested tests:**

- Platform integration tests.

## Testing

Expand the small initial suite (domain, repository with mocks, widgets, router) into full coverage.

### SP-TEST-001 — Repository integration tests

**Business context:** Mocked tests cannot catch query or RLS mistakes.

**Technical problem:** Repositories are only tested with mocked data sources.

**Expected behaviour:** Run repositories against a local Supabase stack in CI.

**Acceptance criteria:**

- Fresh database per test run with migrations and seed.
- Covers every repository method.

**Modules:** `test`, `supabase`  
**Depends on:** SP-INFRA-001  
**Complexity:** Medium

**Suggested tests:**

- CRUD tests for products, customers, suppliers.

### SP-TEST-002 — Database migration and RLS tests

**Business context:** Security relies on RLS policies and SQL functions.

**Technical problem:** There are no automated database tests.

**Expected behaviour:** pgTAP tests for migrations, constraints, functions and cross-business isolation.

**Acceptance criteria:**

- User A cannot read or write business B data on any table.
- create_sale rejects negative stock and rolls back.
- Migrations apply cleanly from empty.

**Modules:** `supabase`  
**Depends on:** None  
**Complexity:** Medium

**Suggested tests:**

- pgTAP suite in supabase/tests.

### SP-TEST-003 — Concurrent operation tests

**Business context:** Row locking in create_sale and adjust_stock must hold under contention.

**Technical problem:** Concurrency is untested.

**Expected behaviour:** Parallel RPC tests selling the same stock from many connections.

**Acceptance criteria:**

- Stock never negative.
- No deadlocks with overlapping product sets.

**Modules:** `supabase`, `sales`, `inventory`  
**Depends on:** SP-TEST-002  
**Complexity:** Medium

**Suggested tests:**

- 50 parallel sales of the last 10 units.

### SP-TEST-004 — Golden tests

**Business context:** Visual regressions slip into the design system.

**Technical problem:** Only behavioural widget tests exist.

**Expected behaviour:** Golden tests for shared widgets and key screens.

**Acceptance criteria:**

- Deterministic fonts in tests.
- Goldens updated through a documented command.

**Modules:** `core/widgets`, `test`  
**Depends on:** None  
**Complexity:** Low

**Suggested tests:**

- Goldens for cards, badges, dashboard.

### SP-TEST-005 — End-to-end sales flow tests

**Business context:** The most important flow must be verified on devices.

**Technical problem:** integration_test contains a smoke test only.

**Expected behaviour:** E2E tests: login, add to cart, checkout, verify stock and history.

**Acceptance criteria:**

- Runs against a seeded test project.
- Runs on Android and iOS in CI.

**Modules:** `integration_test`  
**Depends on:** SP-INFRA-001, SP-INFRA-002  
**Complexity:** Medium

**Suggested tests:**

- Full checkout scenario.

### SP-TEST-006 — Synchronization engine tests

**Business context:** The future sync engine is the riskiest component.

**Technical problem:** No sync engine exists yet.

**Expected behaviour:** Deterministic simulation tests for the sync engine with fake network and clock.

**Acceptance criteria:**

- Randomised operation sequences converge to server state.

**Modules:** `core/services`  
**Depends on:** SP-SYNC-001  
**Complexity:** High

**Suggested tests:**

- Property-based convergence tests.

### SP-TEST-007 — Network failure simulation

**Business context:** Behaviour under packet loss and timeouts is unverified.

**Technical problem:** Tests only use thrown SocketExceptions.

**Expected behaviour:** Fault-injecting HTTP client for latency, drops and partial responses.

**Acceptance criteria:**

- Configurable failure profiles.
- Used by repository and sync tests.

**Modules:** `test`, `core/networking`  
**Depends on:** None  
**Complexity:** Medium

**Suggested tests:**

- Checkout under 30% packet loss.

### SP-TEST-008 — Process death recovery tests

**Business context:** Android process death can interrupt checkout and sync.

**Technical problem:** No tests cover restarts.

**Expected behaviour:** Integration tests that terminate and relaunch the app mid-flow.

**Acceptance criteria:**

- Covers checkout, sync and forms.

**Modules:** `integration_test`  
**Depends on:** SP-TXN-004, SP-SYNC-009  
**Complexity:** High

**Suggested tests:**

- Kill during checkout and assert a single sale.

### SP-TEST-009 — Provider and controller unit tests

**Business context:** Controllers coordinate repositories and invalidation.

**Technical problem:** Controllers are untested.

**Expected behaviour:** ProviderContainer tests with overridden repositories.

**Acceptance criteria:**

- Every controller method tested for success and failure.

**Modules:** `all features`  
**Depends on:** None  
**Complexity:** Low

**Suggested tests:**

- CheckoutController clears the cart only on success.

### SP-TEST-010 — Performance benchmarks

**Business context:** Performance budgets need automated enforcement.

**Technical problem:** No benchmarks exist.

**Expected behaviour:** Benchmarks for parsing, filtering, cache writes and frame times.

**Acceptance criteria:**

- Results tracked over time.
- Budget regressions fail CI.

**Modules:** `test`, `integration_test`  
**Depends on:** SP-PERF-010  
**Complexity:** Medium

**Suggested tests:**

- Benchmark harness.

## User experience

UI capabilities deferred from the initial light-theme phone layout.

### SP-UX-001 — Dark mode

**Business context:** Many shops have dim lighting at night.

**Technical problem:** Only a light theme exists and colours are partly hard-coded in widgets.

**Expected behaviour:** Dark theme with semantic colour tokens.

**Acceptance criteria:**

- Follows system setting with manual override.
- All screens meet contrast requirements.

**Modules:** `app/theme`, `core/widgets`  
**Depends on:** SP-UX-007  
**Complexity:** Medium

**Suggested tests:**

- Goldens in both themes.

### SP-UX-002 — Tablet-specific layouts

**Business context:** Tablets are popular as POS terminals.

**Technical problem:** Layouts are designed for phones only.

**Expected behaviour:** Adaptive layouts: navigation rail, split product/cart view on the sell screen.

**Acceptance criteria:**

- Breakpoints at 600 and 840 dp.
- Sell screen shows cart side by side on tablets.

**Modules:** `app`, `sales`, `products`  
**Depends on:** None  
**Complexity:** Medium

**Suggested tests:**

- Goldens at tablet sizes.

### SP-UX-003 — Localization

**Business context:** Users may prefer Yoruba, Hausa, Igbo or Nigerian Pidgin.

**Technical problem:** Strings are hard-coded in English.

**Expected behaviour:** Extract strings to ARB files with gen-l10n.

**Acceptance criteria:**

- No hard-coded user-facing strings.
- Pluralisation handled.

**Modules:** `all features`  
**Depends on:** None  
**Complexity:** Medium

**Suggested tests:**

- Lint rule against hard-coded strings.

### SP-UX-004 — Advanced accessibility support

**Business context:** Accessibility is required for broader adoption.

**Technical problem:** Basic Material semantics only; custom tiles lack labels.

**Expected behaviour:** Semantics audit, large-text support and screen reader flows.

**Acceptance criteria:**

- All interactive elements labelled.
- Layouts work at 200% text scale.

**Modules:** `all features`  
**Depends on:** None  
**Complexity:** Medium

**Suggested tests:**

- Accessibility guideline tests.

### SP-UX-005 — Skeleton loading system

**Business context:** Spinners make the app feel slower than it is.

**Technical problem:** Loading states use centred progress indicators.

**Expected behaviour:** Reusable skeleton placeholders matching each list and card.

**Acceptance criteria:**

- Shimmer respects reduced-motion settings.

**Modules:** `core/widgets`  
**Depends on:** None  
**Complexity:** Low

**Suggested tests:**

- Goldens for skeletons.

### SP-UX-006 — Complex micro-interactions

**Business context:** Feedback when adding to cart or completing a sale could be richer.

**Technical problem:** Interactions use default Material transitions.

**Expected behaviour:** Purposeful animations (add-to-cart, success, stock change) with haptics.

**Acceptance criteria:**

- Animations under 300 ms.
- Respect reduced motion.

**Modules:** `sales`, `core/widgets`  
**Depends on:** None  
**Complexity:** Low

**Suggested tests:**

- Animation smoke tests.

### SP-UX-007 — Comprehensive design token system

**Business context:** Consistency depends on developers picking the right constants.

**Technical problem:** Colours and spacing are simple constant classes; some widgets use literals.

**Expected behaviour:** Theme extensions for colours, typography, spacing, radii and elevation.

**Acceptance criteria:**

- No raw colour literals in feature code.
- Tokens documented.

**Modules:** `app/theme`, `core/widgets`  
**Depends on:** None  
**Complexity:** Medium

**Suggested tests:**

- Lint checks for literals.

### SP-UX-008 — Custom sliver-based layouts

**Business context:** Large headers waste space when scrolling long lists.

**Technical problem:** Screens use basic lists with static app bars.

**Expected behaviour:** Collapsing headers and pinned filters using slivers.

**Acceptance criteria:**

- Search pinned while scrolling.
- Hero cards collapse smoothly.

**Modules:** `inventory`, `products`, `dashboard`  
**Depends on:** None  
**Complexity:** Low

**Suggested tests:**

- Scroll behaviour widget tests.

### SP-UX-009 — Dynamic form rendering

**Business context:** Different business types need different product fields.

**Technical problem:** Forms are hand-written per entity.

**Expected behaviour:** Schema-driven form rendering for configurable custom fields.

**Acceptance criteria:**

- Custom fields stored as validated JSON.
- Validation rules declared in schema.

**Modules:** `products`, `core/widgets`, `supabase`  
**Depends on:** SP-ARCH-004  
**Complexity:** High

**Suggested tests:**

- Schema validation tests.

### SP-UX-010 — Custom chart rendering

**Business context:** Brand-specific visualisations are limited by fl_chart.

**Technical problem:** Charts use fl_chart defaults with light customisation.

**Expected behaviour:** Custom painters for sparklines and compact KPI charts.

**Acceptance criteria:**

- Performance parity with fl_chart.
- Accessible descriptions.

**Modules:** `dashboard`, `reports`  
**Depends on:** SP-REP-005  
**Complexity:** Medium

**Suggested tests:**

- Golden tests.

## Production infrastructure

Build, release and operations tooling for a production rollout.

### SP-INFRA-001 — CI pipeline

**Business context:** Changes must be verified automatically.

**Technical problem:** Analysis and tests are run manually.

**Expected behaviour:** CI runs format check, analyze, build_runner diff check, tests and builds on every PR.

**Acceptance criteria:**

- Pipeline fails on analyzer warnings.
- Generated code must be up to date.

**Modules:** `repository`  
**Depends on:** None  
**Complexity:** Low

**Suggested tests:**

- Pipeline runs on a sample PR.

### SP-INFRA-002 — Build flavors

**Business context:** Development, staging and production need separate backends and app ids.

**Technical problem:** A single flavor reads credentials from --dart-define-from-file.

**Expected behaviour:** dev, staging and prod flavors with distinct bundle ids, icons and env files.

**Acceptance criteria:**

- Flavors on Android and iOS.
- Env files never committed.

**Modules:** `android`, `ios`, `core/config`  
**Depends on:** None  
**Complexity:** Medium

**Suggested tests:**

- Build each flavor in CI.

### SP-INFRA-003 — Automated release management

**Business context:** Manual store releases are slow and error-prone.

**Technical problem:** No release tooling exists.

**Expected behaviour:** Fastlane lanes, semantic versioning and changelog generation.

**Acceptance criteria:**

- Tagged builds upload to TestFlight and Play internal track.
- Build numbers auto-incremented.

**Modules:** `repository`  
**Depends on:** SP-INFRA-001, SP-INFRA-002  
**Complexity:** Medium

**Suggested tests:**

- Dry-run lane in CI.

### SP-INFRA-004 — Crash reporting integration

**Business context:** Crashes in the field are invisible.

**Technical problem:** No crash reporting is configured.

**Expected behaviour:** Integrate a crash reporter with release symbol upload and PII scrubbing.

**Acceptance criteria:**

- Flutter and native crashes captured.
- No personal data in reports.

**Modules:** `app`, `core`  
**Depends on:** SP-INFRA-002  
**Complexity:** Low

**Suggested tests:**

- Forced test crash appears in the dashboard.

### SP-INFRA-005 — Structured application observability

**Business context:** Support needs context for user-reported problems.

**Technical problem:** Only debug prints would be available.

**Expected behaviour:** Structured logger with levels, correlation ids and remote sink.

**Acceptance criteria:**

- Logs correlate client actions with server requests.
- PII redaction enforced.

**Modules:** `core`  
**Depends on:** None  
**Complexity:** Medium

**Suggested tests:**

- Redaction tests.

### SP-INFRA-006 — Supabase environment promotion

**Business context:** Database changes must flow safely from staging to production.

**Technical problem:** Migrations are applied manually with the CLI.

**Expected behaviour:** CI applies migrations to staging, runs pgTAP, then promotes to production with approval.

**Acceptance criteria:**

- Drift detection between environments.
- Rollback plan documented per migration.

**Modules:** `supabase`, `repository`  
**Depends on:** SP-TEST-002  
**Complexity:** Medium

**Suggested tests:**

- Migration dry run in CI.

### SP-INFRA-007 — Secrets management for pipelines

**Business context:** Build pipelines need keys without exposing them.

**Technical problem:** Developers keep local .env files.

**Expected behaviour:** Store env values in the CI secret store and inject at build time.

**Acceptance criteria:**

- No secrets in logs or artifacts.
- Rotation procedure documented.

**Modules:** `repository`  
**Depends on:** SP-INFRA-001  
**Complexity:** Low

**Suggested tests:**

- Pipeline log scan for secrets.

### SP-INFRA-008 — Store compliance and privacy manifests

**Business context:** App stores require privacy disclosures.

**Technical problem:** Privacy manifests and data safety forms are not prepared.

**Expected behaviour:** iOS PrivacyInfo.xcprivacy and Play data safety documentation.

**Acceptance criteria:**

- All SDK data uses declared.
- Account deletion flow available.

**Modules:** `ios`, `android`, `settings`  
**Depends on:** None  
**Complexity:** Low

**Suggested tests:**

- Store review checklist.
