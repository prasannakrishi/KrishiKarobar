<!-- Migrated and adapted for KrishiKarobar Stage 1 planning. Source authority: approved planning baseline. -->
# Product Overview

## 1. Vision

Make farm-business management organized, measurable, and data-driven. KrishiKarobar connects day-to-day field operations with labor, costs, production, sales, and financial records in one system.

## 2. Target users

- Agricultural business owners and organization owners
- Farm administrators and managers
- Field supervisors
- Accountants
- Read-only stakeholders

Workers are maintained as operational records. A worker does not need an KrishiKarobar login to be registered, assigned, or included in attendance.

## 3. Workspace and Site structure

`Workspace (Organization OR Individual) → Site (Farm → Land → Plot, where applicable) → Season / Production Cycle (active Crop / Product)`

- A Workspace is the top-level owner and data boundary. Its type is Organization or Individual.
- For an Individual workspace, the Individual is the owner and login user when authenticated; do not create a duplicate owner identity. Free local use can start without login.
- For an Organization workspace, the Organization owns the workspace; authenticated users access it through membership and role permissions.
- A Site is a farm/location. Farm, Land and Plot describe its physical subdivisions where relevant; Land/Plot are optional for facilities and non-land-based production.
- Each Site can have multiple concurrent Seasons / Production Cycles. A Season represents an active crop, product, batch or other production cycle.
- Shared financial workflows serve every production type; type-specific operations remain modular.
- Workers/Parties are workspace-scoped and may be assigned to relevant Sites and production cycles.

## 4. Main workflows

1. Create or open a local Workspace as an Individual or Organization.
2. Configure its profile, Sites (Farm/Land/Plot where applicable), and active Seasons / Production Cycles.
3. Register workers and assign them to Sites.
4. Plan crop operations, labor, inputs, budgets, and expected production.
5. Schedule work and assign responsible app users.
6. Record attendance, expenses, purchases, payments, production, and sales.
7. Review operational and financial reports.
8. Free users keep data locally; Basic and higher paid plans can enable authenticated cloud backup/sync and access their workspace on authorized devices.

## 5. Product principles

- Local-first reads and writes.
- No login requirement for Free local use.
- Google authentication is for cloud identity/access; it does not itself grant a paid subscription.
- Basic is the first paid tier; Pro, Max, and Ultra progressively add advanced, smart, and enterprise capabilities.
- Subscription and cloud entitlements belong to the Workspace. For an Organization workspace, the Organization is the subscription owner; for an Individual workspace, the Individual is the owner.
- Existing local and historical data must not be silently deleted when a plan expires or is downgraded.
- Organization data must never leak across workspaces.
- Historical records should remain auditable.

## 6. Platforms and language

Initial delivery target: Flutter Android. Keep architecture compatible with future web/desktop expansion where practical. The user interface should support English and Nepali localization; language preference is stored per app user/device profile as appropriate.

## 7. First-run workspace setup
After signup, users complete a guided setup for either a Personal Farm or Organization. Signup-captured details are reused, not requested again. The current local wizard is Nepal-only and includes categorized multi-select agricultural activities, activity-dependent farm configuration, Nepal address fields, total area and entry-specific units, selectable currency (NPR default), optional fiscal-year dates, multi-select payment methods, and regional preferences. It works offline and saves progress locally.

Google Maps/GPS field marking and employee/headcount configuration are excluded from the current local setup and deferred to a future online/subscription-enabled organization setup. See [APP_SETUP_SPEC.md](APP_SETUP_SPEC.md).


## 8. Production cycles, operations, and Party management

A workspace supports multiple production/operational cycle types, including crop, aquaculture, dairy, livestock, poultry, orchard, and other configured activities. Shared financial workflows remain consistent across types. For crop production, a cycle starts with the first production operation and continues through harvest and bringing produce into farm custody; sales and income may continue after field production is complete.

Use **Operations** as the generic activity-area name rather than **My Crop**.

Maintain one shared Party master with multiple roles. Employee and Worker are distinct roles. Local users can import Android contacts; Pro/paid users may connect Google Contacts with explicit authorization. Party records remain local-first and are selectable/importable/creatable from Income and Expense entry forms. Party browsing uses All, Income, and Expenses tabs with Role, Transaction, Status, and Balance filters; there is no Season-wise Party filter.

See [DASHBOARD_AND_SEASON_SPEC.md](DASHBOARD_AND_SEASON_SPEC.md), [PARTY_MANAGEMENT_SPEC.md](PARTY_MANAGEMENT_SPEC.md), and [FINANCIAL_CATEGORIES_SPEC.md](FINANCIAL_CATEGORIES_SPEC.md).
