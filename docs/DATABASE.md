<!-- Migrated and adapted for KrishiKarobar Stage 1 planning. Source authority: approved planning baseline. -->
# Local Database (Drift + SQLite)

Status: **implemented in code, not yet verified** (no build, analyzer or test run has been performed; see [DEVELOPMENT.md](DEVELOPMENT.md)).

## Technology

- Drift over SQLite is the only primary local business-data database (ADR-011).
- Database file base name: `krishikarobar_<environment>` (`krishikarobar_dev`, `krishikarobar_prod`), selected with `--dart-define=KRISHIKAROBAR_ENV=prod`.
- Android: native SQLite via `drift_flutter`. Web: SQLite WASM with a web worker, persisted in the browser.
- The database has no dependency on Supabase, authentication or the network.

## Schema version

**Current schema version: 1** (`AppDatabase.currentSchemaVersion` in `lib/database/app_database.dart`). The version is stored in SQLite `PRAGMA user_version`.

## Tables (version 1)

Hierarchy: `workspaces → farms → lands → plots`.

| Table | Purpose | Key columns |
|---|---|---|
| `workspaces` | Local data scope, created on first launch without login | `id` (UUID), `name`, `local_owner_id` (local, not a cloud UID), `created_at`, `updated_at`, `version` |
| `app_meta` | Local key/value metadata | `meta_key`, `meta_value` (holds `active_workspace_id`) |
| `farms` | Farms of a workspace | `id`, `workspace_id` → workspaces, `name` (1–120), `location` (≤200), `description` (≤1000), `created_at`, `updated_at`, `version`, `deleted_at` |
| `lands` | Land holdings of a farm (schema only so far) | `id`, `workspace_id`, `farm_id` → farms, `name`, `area_square_meters`, `notes`, audit columns, `deleted_at` |
| `plots` | Plots within land (schema only so far) | `id`, `workspace_id`, `land_id` → lands, `name`, `area_square_meters`, `notes`, audit columns, `deleted_at` |

Indexes: `idx_farms_workspace_deleted (workspace_id, deleted_at)`, `idx_lands_farm_deleted (farm_id, deleted_at)`, `idx_plots_land_deleted (land_id, deleted_at)`.

Conventions:

- Primary keys are client-generated UUID v4 strings, so the same ID can be used in the cloud later.
- Timestamps are stored as instants (Drift stores `DateTime` as unix time), never as formatted strings.
- `version` increases on every update. `deleted_at` marks soft deletion; rows are not physically removed.
- Area is stored canonically in square metres. Nepali units (bigha, kattha, dhur, ropani, aana, paisa) are a future display/conversion concern.
- Foreign keys are enforced: `PRAGMA foreign_keys = ON` runs in `beforeOpen`.
- No money columns exist yet. When added they must use integer minor units (ADR/ARCHITECTURE rule).

## Initialization sequence

1. `main()` starts the app on the splash route. `AppBinding` registers `AppConfig` and a `DatabaseService` that wraps `AppDatabase(openAppConnection(config))`. The connection opens lazily; nothing touches the network.
2. `BootstrapController` runs `LocalBootstrap`:
   1. First query opens SQLite. If the file is new, Drift runs `onCreate` (`createAll`) and sets `user_version = 1`. If the stored version is lower than the app's, `onUpgrade` runs the registered steps in order. `beforeOpen` enables foreign keys.
   2. `DriftWorkspaceRepository.getOrCreateActiveWorkspace()` runs in one transaction: use the workspace named by `app_meta.active_workspace_id`; if the pointer is missing or stale, use the oldest existing workspace (so data is never orphaned); otherwise create the workspace. The pointer is written in the same transaction.
3. The workspace and a workspace-scoped `FarmRepository` are registered, then the app navigates to the dashboard.
4. If any step fails, the splash screen shows the error with a **Retry** button instead of crashing.

## Lifecycle

`DatabaseService.onClose()` closes the database. SQLite commits are durable once a transaction completes, so an abrupt process kill does not lose committed data.

## Migrations

Migration infrastructure: `AppDatabase.migrationSteps` maps a target version to a step `(Migrator) → Future<void>`; `onUpgrade` applies steps `from+1 … to` and throws a `StateError` if one is missing, so an upgrade can never silently skip a step.

There is only one schema version, so **no upgrade has been executed or tested yet**. To change the schema:

1. Edit `lib/database/tables.dart`.
2. Bump `currentSchemaVersion` and add a step for the new version to `migrationSteps`.
3. Dump the new schema: `dart run drift_dev schema dump lib/database/app_database.dart drift_schemas/` (run it for the old version before changing the tables, too, so both snapshots are committed).
4. Replace the "no upgrade steps registered" test with real upgrade tests using Drift's schema verifier (`drift_dev schema generate`), including data preserved across the upgrade.
5. Run `dart run build_runner build --delete-conflicting-outputs`.

Downgrade handling (opening a database created by a newer app) is not implemented or tested.

## Deletion behaviour

`FarmRepository.deleteFarm` sets `deleted_at` on the farm and on its lands and plots in one transaction. Reads filter `deleted_at IS NULL`. A deleted farm's name can be reused. There is no restore UI yet.

## Not yet implemented

- Sync queue and sync metadata tables (Basic cloud foundation).
- Local database encryption and key management (must be designed before storing sensitive production data).
- Backup/export and restore of local data (Basic data-management requirement).
- Multiple workspaces and workspace switching (only if the owner approves it; the roadmap currently describes a single local Organization).
