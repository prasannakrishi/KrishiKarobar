<!-- Migrated and adapted for KrishiKarobar Stage 1 planning. Source authority: approved planning baseline. -->
# Authoritative Domain Architecture

**Status:** LOCKED — revised by project owner, 2026-12-18  
**Supersedes:** Earlier ADR-020 interpretation that separated Login User from the owner/workspace. This document defines the canonical logical model.

## 1. Canonical hierarchy

```text
Workspace (Organization OR Individual)
  └── Site (Farm → Land → Plot, as applicable)
        └── Season / Production Cycle (active Crop / Product / Production)
              ├── Type-specific operational records and logs
              ├── Shared financial records
              ├── Inputs / inventory consumption where applicable
              ├── Production / output records
              └── Sales and settlement records
```

- A **Workspace** is the top-level data and ownership boundary. Its type is either **Organization** or **Individual**; these are alternatives, not parent-child levels.
- For an Individual workspace, the individual owner is the workspace principal and, when authentication is enabled, is the login user. Do not create a separate Individual owner record that duplicates that same person. A local-only Free individual workspace may use a locally generated owner identity without requiring account login or internet.
- For an Organization workspace, the Organization itself is the workspace owner. Authorized login users act as its owner/admin/member identities; they are not separate owner workspaces unless they independently create an Individual workspace.
- A **Site** represents a farm/location. Its land structure may be represented as **Farm → Land → Plot** where those subdivisions are meaningful. Land and Plot are optional physical subdivisions, not mandatory for every Site or production type. Non-land facilities such as dairy sheds, poultry units, ponds, barns, greenhouses and nurseries must be supported.
- A Site may have multiple concurrent **Seasons / Production Cycles**. A Season represents an active crop, product, or other production cycle; it is not limited to a calendar season or crop-only workflow.
- Examples include rice crop production, wheat crop production, dairy production, goat/livestock batches, poultry batches, aquaculture/fishery cycles, orchard production, and nursery production.
- A Season / Production Cycle is the primary operational and attributable cost/output accounting unit. Each type owns its type-specific lifecycle, logs, inputs, labour allocation, output and production records.
- Different production types may use different lifecycle labels and fields under the shared Season / Production Cycle concept. Do not force crop-only fields onto non-crop types.

## 2. Operational and financial model

- Every Season / Production Cycle has its own operational history and attributable cost/output calculation.
- Shared capabilities are available across production types: income, expenses, purchases, payments, receivables, payables, inventory/input movements, production/output, sales and reports.
- Type-specific modules define their own forms, measurements, units, validation and lifecycle.
- Transactions may be linked to a Season / Production Cycle, Site, or Workspace according to their actual business meaning. Genuine shared overheads need not be forced onto a production cycle.
- Preserve original transaction amounts and settlement history. Completing production does not automatically close financial settlement, inventory, or later sales.
- Labour/attendance and shared Party records can be allocated to the relevant Site and Season without duplicating Party identity or financial records.
- Workspace-level reports consolidate Sites; Site-level reports consolidate Seasons / Production Cycles; production-cycle reports show detailed operational and financial results.

## 3. Workspace identity, authentication and subscriptions

- Workspace type is either `organization` or `individual`.
- For an Individual workspace, the Individual is the owner/principal and the authenticated login identity when login is used. Avoid a duplicate owner entity for the same person.
- For an Organization workspace, the Organization is the owner/principal; login users are authorized identities associated with that workspace through membership/role records.
- Free Individual use remains local-first and does not require login or internet. The local owner identity is the workspace principal until the user chooses an authenticated cloud capability.
- Paid cloud identity, membership, permissions and subscription entitlements map to the Workspace boundary. Site limits and paid capabilities remain configurable; do not hardcode unapproved quotas.
- The local database remains the primary source of truth for app reads and writes, including while online. Cloud sync is an optional paid capability and must not be required for local operations.

## 4. Domain entity guidance

Recommended logical concepts (names may map to existing local schema):
- `Workspace`: stable ID, type (`individual` or `organization`), owner/profile reference and preferences.
- `Site`: workspace ID, name, location/profile and status.
- `Land` / `Plot`: optional physical subdivisions under a Site/Farm where applicable.
- `Season` / `ProductionCycle`: workspace ID, site ID, production type, product/crop, name, start/end dates, lifecycle status and type-specific configuration.
- `ActivityLog`: production-cycle ID, operation type, business date/time, quantities, units, notes, attachments and actor.
- Shared `Party`, attendance/work records, financial transactions, inventory, production and sales entities retain stable IDs and reference relevant workspace/site/season scopes.

This is the logical domain model. Existing local names may be retained temporarily, but their mapping must follow this model.

## 5. Non-negotiable design rules

1. A Workspace is either Organization or Individual; do not add a separate duplicate owner layer for an Individual login user.
2. For Organization workspaces, distinguish the Organization owner from its authorized login users and members.
3. Model Site as the farm/location boundary; Farm → Land → Plot may describe its physical subdivisions where relevant.
4. Do not require Land or Plot for dairy, poultry, fishery, livestock, orchard, nursery or other non-land-based production.
5. One Site must support multiple concurrent Seasons / Production Cycles.
6. Season / Production Cycle is a shared concept for active crop/product production, with type-specific lifecycle and fields.
7. Keep shared accounting independent from production-type workflows.
8. Preserve offline-first behavior and local data ownership.

## 6. Development data policy

The application is in early development. Existing local development/test/demo records may be cleared and the development database reset when the schema or ownership model changes. Do not build unnecessary legacy-data migration complexity solely to preserve disposable development data.

Before clearing data, confirm it is only local development/test data. Never apply a blanket reset to real customer, production, or financial data. If non-disposable data exists, provide an explicit mapping and tested migration that preserves records and relationships.
