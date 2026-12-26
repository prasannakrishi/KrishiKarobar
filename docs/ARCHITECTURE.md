<!-- Migrated and adapted for KrishiKarobar Stage 1 planning. Source authority: approved planning baseline. -->
# System Architecture

## 1. Architecture summary

KrishiKarobar is a Flutter, feature-first application using Clean Architecture boundaries. **Drift + SQLite** is the primary local database for every plan. **Supabase** provides optional cloud identity, PostgreSQL data, storage, and trusted backend operations for paid plans. Firebase Cloud Messaging (FCM) is retained for app-user push notifications only.

**Local database remains the primary application data source even when online.** Core screens must not depend on live network reads. Free users must be able to use the application without authentication or an internet connection.

The architecture is provider-aware but not provider-coupled: domain contracts must not depend on Drift, Supabase, or Firebase SDK types.

## 1A. Authoritative domain hierarchy

The canonical model is **Workspace (Organization OR Individual) → Site (Farm → Land → Plot where applicable) → Season / Production Cycle (active Crop / Product)**. An Individual is the workspace owner and login user when authenticated; an Organization is the workspace owner with authorized login users linked through membership. A Site may contain multiple concurrent production cycles. Land/Plot are optional physical subdivisions, and Season is the shared active crop/product/production-cycle concept with type-specific workflows. Shared accounting is reusable across production types. See [DOMAIN_ARCHITECTURE.md](DOMAIN_ARCHITECTURE.md) and revised ADR-020 in [DECISIONS.md](DECISIONS.md).
## 2. Application layers

- **Presentation:** Flutter screens/widgets and GetX controllers. Controllers coordinate UI state only.
- **Domain:** entities, repository contracts, use cases, validation, and business rules. No Flutter/database/backend SDK dependencies.
- **Data:** Drift local data sources, Supabase remote data sources, DTOs/mappers, repository implementations, and sync adapters.
- **Core services:** workspace selection, authentication, permissions, subscription entitlements, database/migrations, sync queue, notifications, localization, and diagnostics.

Avoid Supabase queries, Drift SQL, Firebase calls, or substantial business calculations inside GetX controllers.

## 3. Proposed Flutter structure

```text
lib/
  app/
    routes/
    bindings/
    theme/
    translations/
  core/
    auth/
    database/
    organization/
    permissions/
    subscription/
    sync/
    notifications/
    utils/
  data/
    local/
    remote/
    repositories/
    models/
  features/
    dashboard/
    organization/
    sites/
    plots/
    crop_seasons/
    workers/
    attendance/
    schedules/
    expenses/
    purchases/
    payments/
    suppliers/
    customers/
    production/
    sales/
    reports/
    notifications/
    subscription/
    settings/
```

## 4. Local storage — Drift + SQLite

- Use Drift as the typed persistence/query layer over SQLite.
- Drift is the sole primary local business-data database; do not add Sembast or a second competing local database.
- Use explicit schema versions and tested migrations.
- Use SQLite transactions for related local writes, especially business record + sync queue + local projection changes.
- Add indexes for frequent filters such as organization, site, crop season, date, status, and sync state.
- Use generated Drift code and keep SQL/table definitions in the local data layer.
- Store monetary values as integer minor units or a documented fixed-precision representation; never use binary floating-point for financial totals.
- Database name: `krishikarobar_<environment>.sqlite` (platform-specific database directory).

Workspace isolation:
- Every local business record belongs to a stable `workspaceId`.
- Individual workspace: the local owner identity represents the Individual principal; when authenticated, it maps to that same user's identity. Do not create a second Individual owner record.
- Organization workspace: the Organization ID is the workspace boundary; authorized users are linked through organization membership and roles.
- Site and Season / Production Cycle IDs scope records below the Workspace where their business meaning requires it.
- Switching between workspaces must switch data scope. Logging out must not delete local business data.
- Free Individual use remains local-only/offline-capable without mandatory authentication. Local workspace identity must be generated and persisted safely.

## 5. Supabase cloud services

- **Supabase Auth:** Google OAuth for paid cloud access and authorized members. Supabase Auth user ID is the canonical authenticated identity in the application backend.
- **PostgreSQL:** relational Workspace-scoped cloud records, constraints, indexes, transactions, reporting queries, and audit data.
- **Row Level Security (RLS):** mandatory tenant and membership boundary on every client-accessible tenant table.
- **Database functions/RPC:** transactional operations and invariants that must execute atomically in PostgreSQL.
- **Edge Functions:** privileged orchestration, subscription/payment webhooks, invitation workflows, and integrations that require server-side secrets. Do not move every CRUD operation into a function unnecessarily.
- **Supabase Storage:** private buckets for workspace logos, receipts, and attachments; object paths and policies must enforce Workspace authorization.
- **Realtime:** optional enhancement for live updates; it must not replace local-first reads or the durable sync protocol.

Do not put Supabase service-role keys or other privileged secrets in the Flutter application. The app may use the project URL and publishable/anon key with authenticated sessions and correctly configured RLS.

## 6. Relational data model direction

Use normalized PostgreSQL tables with UUID primary keys and tenant-aware foreign keys. Core tables include:

- `profiles` (linked to Supabase Auth users)
- `organizations`
- `organization_members`
- `organization_owner_identities` (one designated owner identity per Organization)
- `workspaces`, `sites`, optional `lands`/`plots`, `seasons` / `production_cycles`
- `workers`, `worker_site_assignments`
- `attendance`, `schedules`
- `expense_categories`, `expenses`, `parties`, `party_roles`, `purchases`, `payments`
- `production_records`, `sales`
- `notifications`, `audit_logs`, `sync_operations`
- `subscription_plans`, `workspace_subscriptions`, `subscription_payments`

Use explicit foreign keys, uniqueness constraints, check constraints, and indexes. Each Workspace-owned table must include `workspace_id`; Organization membership tables may also include `organization_id`. Add `site_id` and `season_id` where applicable. Avoid duplicating the Organization hierarchy as deeply nested JSON documents.

The detailed entity conventions are in [DATA_MODEL.md](DATA_MODEL.md).

## 7. Authentication and Workspace ownership

Workspace ownership and login authorization follow ADR-020:
- For an Individual workspace, the Individual is the owner/principal and the login user when authentication is enabled. Avoid a duplicate Individual owner record.
- For an Organization workspace, the Organization is the owner/principal. Supabase Auth authenticates each app user; `organization_members` authorizes that user in the Organization.
- A designated Organization owner identity may be represented separately from membership when required for ownership transfer and subscription administration.
- Subscription entitlement belongs to the Workspace: the Organization for an Organization workspace or the Individual for an Individual workspace.
- Google provider identity is an authentication mechanism, not a substitute for workspace membership or authorization.

## 8. Notifications

Use FCM for push notifications to authorized app users. Keep Firebase configuration and FCM token registration isolated behind a notification provider interface. Do not introduce Firebase Authentication or Firestore solely to send notifications.

Workers without app accounts cannot receive FCM directly. Worker messaging requires a separate SMS/WhatsApp/provider integration and cost assessment.

## 9. Environments and cost control

- Use local Supabase CLI for local development and repeatable database migrations when practical.
- Keep production data and credentials separate from local development.
- Avoid a separate always-on hosted staging project until the team needs it.
- Supabase Free can support development and controlled evaluation, but free projects may pause after a week of low activity and do not include automatic backups. Do not promise production availability or recovery based on the Free tier.
- Before public/paid launch, budget for a production plan that avoids inactivity pausing and provides appropriate backups. Confirm current plan limits, compute, storage, egress, and backup requirements at that time.
- Keep FCM as a narrowly scoped notification dependency.

## 10. Reliability

Use stable record IDs, idempotent sync operation IDs, record versions, retry/backoff, conflict states, server timestamps for authoritative cloud events, and observable sync diagnostics. See [OFFLINE_AND_SYNC.md](OFFLINE_AND_SYNC.md).

## 11. Implementation status (Basic tier, in progress)

The branch `implementation-stage-1` implements the foundation of the Basic tier (roadmap Stage 1), a subset of the layers above. Detailed per-feature status is in [IMPLEMENTATION_STATUS.md](IMPLEMENTATION_STATUS.md). It is **written but not yet verified** by build, analyzer or tests; see [DEVELOPMENT.md](DEVELOPMENT.md).

Actual structure (differs from the proposal in section 3 where noted):

- `lib/app/` — app widget, routes, theme, translations, bindings, startup (`LocalBootstrap`). Replaces the proposed `app/routes|bindings|theme|translations` split with flat files.
- `lib/config/` — `AppConfig`; deliberately contains no cloud settings.
- `lib/core/` — errors and UUID/clock helpers only. `auth`, `permissions`, `subscription`, `sync`, `notifications` are not created yet.
- `lib/database/` — Drift tables, `AppDatabase`, platform connection. See [DATABASE.md](DATABASE.md).
- `lib/domain/` — `Workspace`, `Farm`, `FarmDraft`, repository contracts and `entitlements/` (tiers, statuses, plan catalogue, `Entitlements`, `EntitlementService`; ADR-016). No Flutter, Drift or Supabase imports.
- `lib/data/repositories/` — Drift implementations. Remote data sources do not exist yet.
- `lib/features/` — `startup`, `dashboard`, `farms`, `about`.

Not implemented yet: use-case layer (ADR-015), Supabase/auth, sync queue, server-backed entitlements and quota enforcement, permissions, notifications, Land/Plot UI.

Offline behaviour: every screen reads from the local repository. No code path in the app uses the network, and no networking package is a dependency. Cloud features will be added behind repository/data-source interfaces so the Free path never depends on Supabase.

## 12. Guided App Setup architecture (approved 2026-12-16)
The first-run experience is a dedicated, feature-first app_setup flow that creates and configures a local workspace without requiring internet or cloud authentication. Use the existing Drift + SQLite database and repository boundaries; persist setup progress and completion locally.

- Support Personal Farm and Organization workspace types.
- Reuse signup-captured profile and organization data. Do not duplicate signup fields.
- Country is fixed to Nepal (NP) in the current local product. Use Province → District → Municipality/Rural Municipality → Ward address selection.
- Agricultural activity categories support multi-select. The selected activities determine the farm configuration fields shown in the following step.
- Include farm/field configuration and total area with per-entry units. Do not include Google Maps, GPS/polygon marking, or employee/headcount configuration in the current local setup.
- Currency is selectable with NPR as the default. Fiscal-year start/end is optional. Payment methods are multi-select. Do not add financial-tracking-mode or tax-tracking setup fields.
- Nepali date/time presentation is the initial default. Number formatting follows the selected UI language automatically.
- Keep future online/subscription setup extensible for Google Maps/GPS field marking and employee configuration without exposing these controls in the current local wizard.

The detailed screen sequence, field rules, validation, and persistence requirements are authoritative in [APP_SETUP_SPEC.md](APP_SETUP_SPEC.md).


## 13. Party and contact integration boundaries

The Party feature owns the shared Party master and role-specific profiles. Income, Expense, workforce, purchasing, and sales features reference Party IDs rather than maintaining duplicate customer/supplier contact masters.

Keep contact providers behind interfaces:
- Android device contacts are an optional local import provider.
- Google Contacts is an optional Pro/paid provider requiring explicit account authorization and entitlement checks.
- Provider adapters map contact data into Party import candidates; repositories perform duplicate matching and local persistence.
- Core Party reads/writes and transaction entry must work without contact permissions, Google account access, or network connectivity.

Do not request contacts permission at startup. Request it only after the user chooses Import from Contacts. Google sign-in and Google Contacts scopes are separate grants. Revoking a provider link must not delete the local Party or historical transaction data.

See [PARTY_MANAGEMENT_SPEC.md](PARTY_MANAGEMENT_SPEC.md) for behavior and acceptance criteria.
