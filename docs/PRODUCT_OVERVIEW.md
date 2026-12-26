# Product Overview

## 1. Vision

Make farm-business management organized, measurable, and data-driven. KrishiKarobar connects day-to-day field operations with labor, costs, production, sales, and financial records in one system.

## 2. Target users

- Individual agricultural operators and farm owners
- Organization owners and administrators
- Farm managers and field supervisors
- Accountants and read-only stakeholders

Workers are maintained as operational records. A worker does not need a KrishiKarobar login to be registered, assigned, or included in attendance.

## 3. Local account and Workspace model

- The device has one local KrishiKarobar account, identified by mobile number and protected by a 6-digit local PIN.
- Signup account type is Individual or Organization. Individual uses Account Name; Organization uses Organization Name and Organization Registration Number. Both capture mobile number and full address.
- The mobile number is a local identifier, not verified phone ownership. Local login does not require SMS, internet or a cloud identity provider.
- A device stores one local user only. Replacing it requires explicit destructive confirmation and should be preceded by a protected local backup export.
- A local account and a Workspace are separate concepts. A user may skip Workspace creation and enter the app without a Workspace.
- A Workspace is the top-level business/data container. A Workspace can later contain multiple Sites/Locations and multiple Seasons / Production Cycles.
- Preserve the canonical hierarchy: Workspace → Site (Farm/Land/Plot where applicable) → Season / Production Cycle.

## 4. Main workflows

1. Select app language on Welcome.
2. Log in with mobile number and 6-digit local PIN, or create a new Individual/Organization account.
3. Optionally create a Workspace immediately after Signup; users can also create one later.
4. Configure Sites and active Seasons / Production Cycles within a Workspace.
5. Register workers/Parties and assign them to relevant Sites and production cycles.
6. Plan operations, labor, inputs, budgets and expected production.
7. Record attendance, expenses, purchases, payments, production and sales.
8. Review operational and financial reports.
9. Use protected local Export / Import for backup and recovery in Stage 1. Paid cloud backup/sync is a separate capability.

## 5. Product principles

- Local-first and offline-capable operation.
- Local mobile/PIN authentication is not cloud authentication.
- A local account does not itself create a Workspace or grant a paid subscription.
- Cloud sync/backup and multi-device access remain separate subscription/cloud capabilities.
- Subscription and cloud entitlements belong to the Workspace. For an Organization Workspace, the Organization is the subscription owner; for an Individual Workspace, the Individual is the owner.
- Existing local and historical data must not be silently deleted when a plan expires or is downgraded.
- Organization data must never leak across workspaces.
- Historical records should remain auditable.

## 6. Platforms and language

Initial delivery target: Flutter Android. Keep architecture compatible with future web/desktop expansion where practical. The user interface supports English and Nepali localization. Welcome language selection is persisted locally and applies to the complete onboarding flow and app.

## 7. First-run experience

The approved journey is Welcome → Login → Signup (when no local account is found) → optional Workspace Setup → Main Screen / Dashboard. Existing users with an active session return to the next incomplete onboarding step or Dashboard. The session remains active across restarts until Logout.

The optional Workspace Setup is one screen with editable Workspace Name (prefilled from account display name), multi-select agricultural categories, optional area value/unit, optional crop/farm Start Date and optional Note. Save creates a Workspace; Skip enters Dashboard without creating a blank Workspace. See ONBOARDING_AND_LOCAL_ACCOUNT_SPEC.md and APP_SETUP_SPEC.md.

## 8. Main Screen navigation foundation

Main Screen has five navigation sections. Default configuration: Dashboard (Home), Attendance / Active Season, Entries, Parties and More. Dashboard is fixed and cannot be removed or replaced. Users can change the other four sections through Settings; preferences persist locally. Detailed navigation editor, screen composition, Dashboard layout and visual design are deliberately deferred to Stage 2.

## 9. Production cycles, operations, and Party management

A Workspace supports multiple production/operational cycle types, including crop, aquaculture, dairy, livestock, poultry, orchard and other configured activities. Shared financial workflows remain consistent across types. For crop production, a cycle starts with the first production operation and continues through harvest and bringing produce into farm custody; sales and income may continue after field production is complete.

Use Operations as the generic activity-area name rather than My Crop.

Maintain one shared Party master with multiple roles. Employee and Worker are distinct roles. Local users can import Android contacts; Pro/paid users may connect Google Contacts with explicit authorization. Party records remain local-first and are selectable/importable/creatable from Income and Expense entry forms. Party browsing uses All, Income and Expenses tabs with Role, Transaction, Status and Balance filters; there is no Season-wise Party filter.

See DASHBOARD_AND_SEASON_SPEC.md, PARTY_MANAGEMENT_SPEC.md and FINANCIAL_CATEGORIES_SPEC.md.
