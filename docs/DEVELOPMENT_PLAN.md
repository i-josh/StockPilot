# Development plan

The initial version was built in the stages below. Each stage was checked before moving on.

| # | Stage | Scope | Verification |
|---|---|---|---|
| 1 | Project setup and architecture | Flutter project, dependencies, lint rules, `build.yaml`, feature-first folders, env config through `--dart-define-from-file` | `flutter pub get`, `build_runner`, `flutter analyze` |
| 2 | Supabase schema, security, seed | Tables, constraints, indexes, RLS, `create_business`, `adjust_stock`, `create_sale`, `dashboard_summary`, storage bucket and policies, synthetic seed | Migration and seed run on PostgreSQL 17 with Supabase stubs. RLS and function behaviour checked as two different `authenticated` users |
| 3 | Authentication and onboarding | Sign-up/in/out, code-based password reset, secure session storage, business creation, router guards | Router redirect unit tests |
| 4 | Design system and navigation | Theme (navy/emerald, off-white), shared widgets, five-tab shell, loading/empty/error states | Widget tests |
| 5 | Products and inventory | Product CRUD with image upload, categories, stock adjustments, movement history | Analyzer, product parsing/filter tests |
| 6 | Sales | Cart domain, checkout through `create_sale`, success screen, history, receipt | Cart unit tests, database oversell test |
| 7 | Suppliers and customers | CRUD, search, supplier products, customer purchase history | Analyzer |
| 8 | Dashboard and settings | Summary RPC, 7-day chart, low stock, recent sales, business/user profile, about | Analyzer, iOS simulator build |
| 9 | Basic local caching | Drift tables for products, categories and cache metadata; fallback with indicator | Repository tests with Mocktail |
| 10 | Testing and documentation | Tests, README, architecture, database, limitations, 123-ticket backlog | `flutter test`, `flutter analyze` |

Out of scope on purpose: everything in [BACKLOG.md](BACKLOG.md).
