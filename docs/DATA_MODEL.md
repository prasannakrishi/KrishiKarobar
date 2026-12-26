<!-- Migrated and adapted for KrishiKarobar Stage 1 planning. Source authority: approved planning baseline. -->
# Data Model and Record Conventions

## 1. Workspace, Site and Production hierarchy

The canonical hierarchy is:

```text
Workspace (Organization OR Individual)
  └── Site (Farm → Land → Plot, where applicable)
        └── Season / Production Cycle (active Crop / Product)
```

- Workspace is the top-level ownership and data boundary. Its type is `organization` or `individual`.
- In an Individual workspace, the Individual is the owner/principal and the login user when authenticated. Do not duplicate the same person in a separate owner table. A Free local workspace may use a locally generated principal without login.
- In an Organization workspace, the Organization is the owner/principal; app users are authorized through organization membership and roles.
- Site is the farm/location boundary. Farm, Land and Plot may represent physical subdivisions; Land/Plot are optional and must not be required by non-land-based production.
- A Site may have multiple concurrent Seasons / Production Cycles. Season represents an active crop, product, batch or other production cycle with type-specific details.
- Workers and Parties are Workspace-scoped; they may be assigned to Sites and linked to Seasons / Production Cycles where relevant.
- The local Drift/SQLite schema and PostgreSQL cloud model must preserve the same business meaning while allowing platform-specific storage details.

## 2. PostgreSQL table conventions

- Use UUID primary keys for cloud entities. Generate stable client-side UUIDs before local save so the same ID is retained during synchronization.
- Every Workspace-owned table must carry a non-null `workspace_id`. Organization-specific membership tables may additionally carry `organization_id`.
- Use Workspace-aware foreign keys and constraints so related records cannot accidentally cross Workspaces.
- Add nullable `site_id`, `land_id`, `plot_id`, and `season_id` only where the entity's scope requires them.
- Use `timestamptz` for persisted instants and retain local business date/time/timezone where farm operations require calendar semantics.
- Use `numeric(p,s)` or integer minor units for money; define currency and rounding rules. Never use floating-point for financial amounts.
- Use explicit indexes for common filters and joins; validate indexes against actual query plans and usage.
- Enable RLS on all tenant tables exposed to the client API.

## 3. Common record metadata

Business records should use these fields where applicable:

| Field | Purpose |
|---|---|
| `id` | Stable UUID primary key |
| `workspace_id` | Owning Workspace; required for workspace-owned records |
| `site_id` | Related Site; nullable for organization-wide records |
| `plot_id` | Related Plot; nullable where not relevant |
| `season_id` | Related Season / Production Cycle; nullable where not relevant |
| `created_at` | Creation timestamp |
| `updated_at` | Last modification timestamp |
| `created_by` | Creating app user or local actor reference |
| `updated_by` | Last modifying actor |
| `version` | Monotonic or otherwise well-defined record version |
| `deleted_at` | Nullable soft-delete timestamp for synchronized records |

Local Drift tables may use Dart-style field names if mapping is explicit and consistent. Keep server-generated audit timestamps authoritative for cloud operations.

## 4. Core relational entities

- **profiles:** authenticated app-user profiles. An Individual workspace may map its principal to the same authenticated user; an Organization workspace has multiple authorized member profiles.
- **workspaces:** stable owner boundary with type `individual` or `organization`, owner/profile reference, settings and subscription relationship.
- **organization_members:** user-to-Organization membership, role, capabilities, status and assigned scope; only relevant to Organization workspaces.
- **sites / farms / lands / plots:** physical and operational location structure. Farm/Land/Plot subdivisions are optional according to the Site's actual structure.
- **seasons / production_cycles:** active crop/product/batch or other production cycle linked to Workspace and Site, with type-specific configuration and lifecycle.
- **workers:** Workspace-owned worker records, active/archive status, and contact details.
- **worker_site_assignments:** many-to-many assignment of workers to Sites.
- **attendance:** worker, work date, attendance status, shift/work details, and wage calculation references.
- **schedules:** planned operation, date/time, Site/Plot, assigned app user, worker assignments, status, and actual completion.
- **expenses:** category, amount, date, payee/reference, attachments, and accounting status.
- **purchases:** supplier, items, quantities, gross/paid/outstanding amounts.
- **payments:** cash/bank/payment transaction and the payable/receivable it settles.
- **parties:** one Workspace-owned shared contact master with multiple roles (Customer, Supplier, Employee, Worker, Contractor, Service Provider, Landowner, Other); role-specific details are modeled separately. Transactions reference the stable Party ID. Do not maintain duplicate customer and supplier masters for the same party.
- **production_records:** crop/season, quantity, quality, unit, date, and storage/location.
- **sales:** customer, product/production reference, quantity, rate, total, and settlement status.
- **audit_logs:** sensitive changes and financial actions.
- **sync_operations:** optional server-side idempotency records for operations that require deduplication.

Workers are records, not authentication users. Do not create Supabase Auth accounts for workers by default.

## 5. Financial integrity

Keep purchases/expenses distinct from payments. Example: a purchase of NPR 50,000 with NPR 30,000 paid leaves NPR 20,000 outstanding. A payment reduces the relevant payable; it does not rewrite the original purchase amount.

Attendance may generate labor payable according to wage settings. Payment entries settle liabilities and must preserve the original attendance and wage calculation history.

For synchronized financial records, prefer reversal/adjustment entries or auditable soft deletion over destructive hard deletion. Use database transactions for multi-row financial operations.

## 6. Identity and Workspace ownership

A Workspace is either an Organization or an Individual. For an Individual workspace, the Individual is the owner/principal and, when authentication is enabled, the same person is the login user; do not create a duplicate owner identity. For an Organization workspace, the Organization owns the data and authenticated users are linked through membership and role records. A worker Party is not an authentication identity. Use stable IDs for Workspace, Site, Season / Production Cycle and Party records; never rely on display sequences as primary keys.

## 7. Local versus cloud schema

Drift/SQLite is optimized for local queries, offline transactions, and sync metadata. PostgreSQL is the authoritative shared cloud store for paid Workspaces. Keep entity meaning and stable IDs consistent, but local-only columns (sync state, retry counters, local workspace key) do not need to exist in cloud business tables.

Do not assume SQLite and PostgreSQL have identical SQL types or migration behavior. Maintain separate, tested migration paths.

## 8. Validation

Before implementation, define required fields, units, decimal precision, currency behavior, date semantics, referential integrity, deletion behavior, and offline conflict policy for each entity. Enforce critical invariants with PostgreSQL constraints, RLS, and trusted backend functions where appropriate.

## 9. App setup and workspace configuration
The setup model supports the approved guided local wizard without duplicating signup data.

- Signup-owned user/profile fields remain canonical; setup must not create duplicate owner name, mobile, organization name, registration number, or other already-captured profile fields.
- A Workspace has type `individual` or `organization` and a stable local UUID. If the current implementation uses `personal_farm` as a legacy enum, map it to `individual` deliberately. Store the fixed current country code NP.
- Store Nepal address components using stable codes/IDs where available: province, district, municipality/rural municipality, ward, and optional local address.
- Store selected activity category IDs and activity IDs as normalized workspace configuration. Catalogue entries are configuration-driven, localized, versioned, and extensible.
- Store activity-specific farm configuration separately so the next step can render fields from selected activity definitions.
- Store each area/measurement as numeric value plus its own unit code. Preserve the original value and unit; an optional normalized value may support calculations. Do not impose a global land/weight/volume unit.
- Store currency code per workspace, default NPR but selectable. Fiscal-year start/end are optional and validated as a coherent range.
- Store accepted payment method codes as a collection.
- Regional preferences store selected language and Nepali date/time defaults. Number formatting is derived from selected language, not a separate field.
- Do not add current-local-setup fields for map coordinates/polygons or employee/headcount breakdown. These are future online/subscription setup extensions.

Setup progress is local and resumable. Workspace creation and completion must be idempotent. See [APP_SETUP_SPEC.md](APP_SETUP_SPEC.md).


## 10. Party master and contact references

Use a single `parties` entity for people and businesses that participate in operations or financial transactions. A Party may have multiple roles; role assignments must not create duplicate Party identities.

Suggested logical structure:
- `parties`: stable ID, display name, phone/contact details, address, notes, active status, timestamps, and optional source-contact metadata.
- `party_roles` (or an equivalent normalized role collection): Party ID, role code, and role-specific status/metadata.
- Role-specific detail records only where needed (for example Employee details and Worker wage classification). Employee and Worker are distinct roles.
- Optional `party_contact_links`: Party ID, contact provider, provider account/reference ID, and last imported/linked metadata. Never make a provider contact ID the Party primary key.
- Income/Expense and other relevant transactions reference `party_id`; they must not duplicate Party identity fields as their canonical counterparty record.

Android device contacts are an optional local import source for Free/local use. Google Contacts is an optional Pro/paid integration requiring explicit OAuth scopes/consent. Imported contact data is copied into the local Party master and remains usable offline. Contact deletion/revocation must not delete Party records or historical transactions.

Do not use a Party-level `crop_season_id`. Season association belongs on the operational/financial transaction only when that transaction is related to a production cycle. Party browsing has no Season-wise filter.

Detailed behavior is specified in [PARTY_MANAGEMENT_SPEC.md](PARTY_MANAGEMENT_SPEC.md).


## 11. Attendance and labour records

Attendance uses Party IDs from the shared Party master; do not create a second worker identity store. A Party may have Worker and Contractor roles. Employee and Worker remain distinct roles.

The logical attendance/work model must distinguish:
- **Attendance record:** work date, participating Party, Present/Absent status, optional check-in/check-out and one break entry.
- **Work record:** work description, main/payable Party (for contractor work), participating worker Party IDs, optional Farm/Season/Crop/activity references, quantity, unit, rate, total, and optional equal-share display setting.
- **Wage accrual/payable:** amount owed to the payable Party, kept separate from payment settlement.
- **Payment:** references and settles the relevant payable; do not duplicate expense recognition.

Wage modes are Daily Wage, Enter Wage Each Day, Attendance Only, and Quantity × Rate. Quantity × Rate is shared by weight, hours, overtime, and other measured work. Save the unit, quantity, rate, and calculated amount as a historical snapshot. See [ATTENDANCE_SPEC.md](ATTENDANCE_SPEC.md) for the approved product rules.
