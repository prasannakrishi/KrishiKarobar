# Architecture and Data Model

**Status:** Current owner-locked baseline — 2026-12-26.

## 1. Domain and tenancy

### Book boundary (ADR-022)
A **Book** is one independent organization or individual business/farm ledger. One owner may keep multiple Books for separate operations; a manager may access multiple Books belonging to different organizations. Every Book independently owns Sites, production cycles, Parties, Records, Attendance, Reports, settings and financial summaries. Switching Books switches the complete data scope. Enforce isolation in repositories, database constraints and cloud authorization—not only UI filters.

The exact persistence relationship between Book and Workspace, plus owner/member relationships, remains open. Do not assume they are interchangeable in schema design. Stage 1 still permits one local login account per device; this does not mean one Book per owner.

### Core entities
- **Local Account:** device-local identity used for mobile-number + PIN login.
- **Workspace:** Individual or Organization setup context. A local account can exist without a Workspace.
- **Book:** independent ledger/data boundary as above.
- **Site:** farm or production location within a Book.
- **Land / Plot:** optional physical subdivisions; do not require them for ponds, dairy sheds, poultry units, barns, greenhouses or other non-land facilities.
- **Production Cycle:** active crop, product, batch or other production operation. A Site may have multiple concurrent cycles. Crop variety belongs to a cycle, not Crop Master.
- **Party:** shared person/business identity with multiple roles.
- **Records/Payments:** shared financial ledger and settlement records; modules reference stable IDs rather than creating parallel ledgers.

## 2. Approved technology
- Flutter Android-first, one application/codebase.
- GetX for routing, bindings and presentation state.
- Modular feature folders with Clean Architecture boundaries.
- Drift + SQLite is the sole primary local business-data database for every plan.
- Supabase Auth, PostgreSQL and Storage are the approved cloud direction.
- Firebase Auth and Firestore are not approved. FCM is retained only as an isolated push-notification provider for authorized app users.
- Domain contracts must not depend on Flutter, Drift, Supabase or Firebase SDK types.

## 3. Architecture boundaries
Presentation (Flutter/GetX) → domain entities/repository contracts/workflows → data repositories and local/remote sources. Drift owns local persistence and migrations; Supabase adapters own remote persistence/auth/storage. Keep business rules and calculations out of widgets/controllers. Use application use cases when a workflow spans repositories or enforces a complex business operation; trivial repository calls need not gain ceremonial use-case classes.

## 4. Local database and integrity
- Version Drift schema and test migrations. Never silently reset customer data.
- Use stable IDs, foreign keys, indexes, uniqueness/check constraints and soft-delete/audit metadata where approved.
- Store money as integer minor units (or documented fixed precision), never binary floating point.
- Record + payment/settlement updates must be transactional.
- Preserve historical amount, rate, unit, quantity and calculation snapshots.
- Keep local-only sync metadata out of domain semantics.
- Book scoping must be part of repository contracts and data integrity constraints.
- Use restrictive deletion for referenced master data; archive rather than destructive deletion where history depends on it.

## 5. Offline-first behavior
Drift is the operational source of truth on device even when online. Core account, Site, Crop Master, Party, Records and Attendance workflows must work without network access. Persist local changes before any sync attempt. Local data must not be deleted on logout, subscription expiry or downgrade. Free local use does not require cloud authentication. Local PIN auth is separate from Supabase auth.

## 6. Cloud and synchronization
- Supabase PostgreSQL is the shared cloud database; RLS, constraints, transactions and trusted functions enforce tenant/membership rules.
- Supabase Storage is for private attachments, with Book/Workspace authorization in object paths and policies.
- Cloud backup, sync and multi-device access are paid capabilities; cloud login alone does not grant entitlement.
- Use retry-safe, idempotent sync operations, stable operation IDs, version/conflict handling and observable sync diagnostics. Realtime is optional and never replaces durable sync.
- Local Drift and PostgreSQL migrations are separate and independently tested.
- Production needs a non-pausing service tier, backups and approved recovery objectives. Supabase Free is for development/evaluation, not a production reliability promise.
- Google Drive was an earlier attachment-storage proposal; current approved direction is Supabase Storage. Do not silently add Drive without a new decision.

## 7. Security and identity
- A mobile number without a verification channel is a local identifier, not proof of phone ownership.
- PIN hashing/salting is not whole-database or backup encryption. Backup export needs a user-controlled password/recovery key.
- Never ship service-role/database-owner secrets in Flutter.
- Every tenant-owned cloud table needs RLS; policies validate verified identity, active membership, Book scope, role/capability and entitlement. Client-supplied IDs are selectors, not authorization.
- Test cross-Book and cross-Organization access, revoked membership, role escalation, Storage access, replay and unauthorized direct API calls.
- Workers without app accounts cannot receive FCM; other channels require a separately approved integration and consent.

## 8. Financial and operational relationships
A Site may have multiple cycles. A cycle can be crop, aquaculture, dairy, livestock, poultry, orchard or another production type. Production completion does not automatically close later sales, receivables or settlement. Transactions may be Book-, Site- or cycle-scoped according to meaning; Book-wide Records views aggregate them without rewriting ownership. Shared Party IDs and shared payment records are used throughout.

## 9. Deferred/open schema matters
Book↔Workspace persistence, membership model, final relational schema, complete RLS matrix, conflict policy, retention/recovery objectives, tier quotas and entitlement-cache policy remain open. See OPEN.md.
