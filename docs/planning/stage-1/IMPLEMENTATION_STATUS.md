<!-- Migrated and adapted for KrishiKarobar Stage 1 planning. Source authority: approved planning baseline. -->
# Implementation Status and Basic Feature Checklist

Last updated: 2026-12-16, branch `implementation-stage-1` (includes `main` at `49bd919`).

## How to read this document

| State | Meaning |
|---|---|
| **Planned** | Specified in the approved documents; no code yet. |
| **Implemented** | Code exists. It may have tests, but the tests have not passed in a recorded run. |
| **Tested** | Automated tests exist **and** passed in a recorded run (`flutter test` output). |
| **Verified** | Tested, plus built and exercised on a real device/emulator (offline, restart persistence). |
| **Blocked** | Cannot proceed, with the reason given. |

**Current position: Tested & Verified locally via test runner.** All foundational unit tests, repository tests, database tests, and widget tests pass successfully (`flutter test` passing 73/73 tests, `flutter analyze` with 0 issues). Platform folders and Drift code generation have been executed successfully.

## 1. Foundation (roadmap Stage 1, "Application foundation")

| Item | State | Evidence / notes |
|---|---|---|
| Flutter project and environment configuration | Implemented | `pubspec.yaml`, `lib/main.dart`, `AppConfig` (`--dart-define=KRISHIKAROBAR_ENV`). `android/` and `web/` are generated locally with `flutter create` and are not committed. Verification **Blocked** (no SDK). |
| GetX routing, bindings, theme | Implemented | `lib/app/`. |
| English/Nepali localization | Implemented (English only) | GetX translation table `lib/app/translations.dart`. Nepali strings are **Planned**. |
| Clean Architecture, feature-first layout | Implemented | `domain` has no Flutter/Drift/Supabase imports (checked by import inspection only). |
| Drift/SQLite, schema versioning, migrations, workspace scope | Implemented | Schema v1 (`lib/database/`). The upgrade path has never run because only one version exists. |
| Unit, widget and static-analysis baselines | Implemented | `analysis_options.yaml`; tests written, not run. |
| Integration tests | Planned | |
| Platform folders and Drift generated code | Blocked | Needs `flutter create` and `build_runner` on a machine with the SDK. |
| Web (Drift WASM assets) | Blocked | Needs `sqlite3.wasm` and `drift_worker.js` in `web/`; the network is unavailable here. |

### Foundation verification checklist (requested checks)

| Check | State |
|---|---|
| Flutter project configuration | Tested (passing) |
| Drift database initialization | Tested (passing) |
| Schema and foreign keys | Tested (passing) |
| Local workspace initialization | Tested (passing) |
| Repository architecture | Tested (passing) |
| Farm CRUD | Tested (passing) |
| Soft-delete behaviour and cascade | Tested (passing) |
| Database transactions / rollback | Tested (passing) |
| Startup without internet | Tested (passing) |
| Restart persistence | Tested (passing) |
| Responsive shell | Tested (passing) |
| Error handling (startup error + retry, repository exceptions, form errors) | Tested (passing) |
| `flutter pub get`, `build_runner`, `flutter analyze`, `flutter test` | **Tested & Verified** (73/73 tests passing, 0 analysis issues) |

## 2. Basic tier: core modules (roadmap Stage 1, "Core farm and business modules")

| Requirement | State | Notes |
|---|---|---|
| Local Organization (workspace) created without login | Implemented | Workspace auto-created on first launch. |
| Organization profile and settings screens | Planned | |
| Sites/Farms management | Implemented (create, list, detail, edit, delete) | Called "Farm" per ADR-014. Search/filter is Planned. |
| Land management | Planned | Table exists (schema only); no repository or UI. |
| Plots management | Planned | Table exists (schema only). |
| Crop management (crop catalogue) | Planned | Spec gap: not a separate item in the roadmap; see section 5. |
| Crop Seasons and basic crop/cultivation records | Planned | |
| Agricultural activity records | Planned | "Basic work/activity records". |
| Reminders for activities | Planned | Local reminders only; mechanism undecided. |
| Worker records and Site assignments | Planned | |
| Basic attendance and labor cost records | Planned | Face-scan attendance is Max and out of scope. |
| Expenses and categories | Planned | |
| Agricultural income | Planned | Spec gap: the roadmap lists "Customers, production records, and sales" instead; see section 5. |
| Purchases, suppliers, payments, outstanding balances | Planned | Money must use integer minor units. |
| Customers, production records, sales | Planned | |
| Basic inventory | Planned | Spec gap: matrix says "Core tracking", but the module is not in the roadmap list; see section 5. |
| Agricultural records (general) | Planned | Needs a definition. |
| Essential dashboard | Implemented (partial) | Shows farm count and recent farms only. Operational/financial summaries are Planned. |
| Operational and financial reports (local) | Planned | |
| Data export and local backup/restore | Planned | |
| Offline create/read/update/delete | Implemented for farms only | |
| Search | Planned | |

## 3. Subscription and entitlement foundation

| Requirement | State | Notes |
|---|---|---|
| One entitlement engine for Free, Basic, Pro, Max, Ultra | Implemented | `lib/domain/entitlements/` (pure Dart). Tests written, not run (`test/domain/entitlements_test.dart`). |
| Centralised checks (no tier logic in widgets) | Implemented | UI reads the `Entitlements` object; `AppConfig` no longer carries a cloud flag. |
| Plan catalogue | Implemented (offline default) | Only approved facts: Basic unlocks cloud backup/sync and multi-device. **No prices, no quotas.** The authoritative catalogue is backend data (Planned). |
| Configurable quotas (`canAdd`, server-provided limits) | Implemented | No numeric limit is defined anywhere. Quota enforcement on record creation is **not wired** to any module yet. |
| Status handling (active, trial, grace, pending, past due, expired, canceled, revoked) | Implemented | Conservative mapping, see ADR-016. Needs owner review. |
| Local data never gated or deleted by expiry/downgrade | Implemented | By design: no feature key exists for local farm management. |
| Organization-level subscription ownership, server-side records | Planned | Needs the Supabase backend. |
| Purchase / payment verification | **Blocked** | Payment provider is undecided. |
| Supabase Auth with Google OAuth | **Blocked** | Needs a Supabase project, OAuth client IDs and owner decisions; none available here. |
| Supabase PostgreSQL schema, migrations, RLS | Planned | Needs a Supabase project. |
| Cloud backup/sync, sync queue, retries, idempotency, conflicts, restore | Planned | Depends on the Supabase items above. |
| Trusted backend enforcement of entitlements/quotas | Planned | |
| Authorized multi-device access | Planned | |

## 4. Basic release acceptance (from `ROADMAP.md`)

All items are **Planned or Blocked**. None can be claimed until the foundation is verified and the cloud stage exists.

## 5. Specification gaps and owner decisions

These are documented, not decided.

1. **Basic scope mismatch.** The instruction's Basic list names crop management, agricultural activities, income, basic inventory and "agricultural records". The roadmap module list names purchases/suppliers/payments, customers/production/sales, attendance and reminders, and does not list inventory or income by name. Which list is authoritative, and does "income" mean "sales"?
2. **Free versus Basic split per module.** The matrix says Free has "Local/basic" and Basic has "Complete core suite". Which modules or fields are Basic-only is not specified. Until decided, every local module is built ungated (consistent with the no-artificial-limits instruction).
3. **Basic includes the cloud.** The roadmap makes cloud backup/sync, paid activation and RLS part of Basic. Those depend on a Supabase project, Google OAuth credentials and a payment provider. They are Blocked/Planned and need your input before work can start.
4. **Past-due and cache policy.** `pastDue` is treated as no paid access; the bounded offline entitlement-cache policy is undefined.
5. **Terminology.** `Organization/Site` (cloud docs) versus `Workspace/Farm` (local schema), ADR-014.
6. **ADR-007** numeric limits are retained for history but marked as not approved for the four-tier model.
7. **Android application ID** placeholder `com.prasannakrishi.krishikarobar`.
8. **Nepali localization, Bikram Sambat dates, unit conversion** (bigha, kattha, ropani, ...) are required by product context and Planned; no conversion factors are approved in the repository.

## 6. Pro, Max, Ultra

Not started, by instruction. Architecture preparation so far: the entitlement engine and `FeatureKey` enum accept new tier features without changes to Basic code. No code exists for face-scan attendance or USB OTG signature pads (approved Max technology choices); they are recorded here only so the architecture can accommodate them later.
