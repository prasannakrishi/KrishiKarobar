<!-- Migrated and adapted for KrishiKarobar Stage 1 planning. Source authority: approved planning baseline. -->
# Development Roadmap

KrishiKarobar will be delivered incrementally through four paid subscription releases: **Basic → Pro → Max → Ultra**. Each release builds on the previous release in the same application and codebase. The Free local edition remains available without login; Basic and higher paid plans add cloud capabilities.

Legend: `[x]` done and verified · `[~]` implemented in code but not yet verified by build/analyze/test · `[ ]` not started. Detailed per-feature status (Planned, Implemented, Tested, Verified, Blocked) is in [IMPLEMENTATION_STATUS.md](IMPLEMENTATION_STATUS.md).

## Delivery strategy
1. **Basic — Complete the core product:** reliable offline farm/business management, subscription foundation, and paid cloud synchronization.
2. **Pro — Advanced farm management:** deeper planning, analytics, reporting, productivity, and multi-farm capabilities.
3. **Max — Smart and automated operations:** biometric workflows, payment verification, IoT, GPS, and operational automation.
4. **Ultra — Enterprise agricultural ecosystem:** enterprise administration, AI insights, integrations, marketplace, and supply-chain capabilities.

All tier features are controlled through backend-managed entitlements. Prices, billing intervals, quotas, and exact commercial policies remain configurable/open until approved.

## Stage 0 — Product and repository baseline
- [x] Create project repository and product/architecture baseline.
- [x] Approve four-stage subscription development direction: Basic, Pro, Max, Ultra.
- [ ] Add approved logo assets and final brand exports.
- [ ] Confirm plan pricing, billing, quotas, privacy, and payment policies.

## Stage 1 — Basic subscription: complete core application
**Goal:** A customer can manage the essential farm/business lifecycle offline, subscribe, and securely enable cloud backup/synchronization.

### Application foundation
- [x] Create Flutter application and environment configuration.
- [x] Configure GetX routing, bindings, theme, and English/Nepali localization.
- [x] Establish Clean Architecture and feature-first conventions.
- [x] Configure Drift/SQLite, generated code, schema versioning, migrations, and workspace scope.
- [x] Add unit, widget, integration-test, and static-analysis baselines.
- [x] Run and record `flutter analyze`, `flutter test`, and build verification.

### Core farm and business modules
- [~] Local Organization creation, profile, and settings without mandatory login. (Local workspace auto-created; profile/settings screens not built.)
- [~] Sites/Farms and Plots management. (Farm create/list/detail/edit/delete written; Land and Plot not built.)
- [ ] Crop Seasons and basic crop/cultivation records.
- [ ] Worker records and Site assignments.
- [ ] Basic attendance and labor cost records.
- [ ] Basic work/activity records and reminders.
- [ ] Expenses and categories.
- [ ] Purchases, suppliers, payments, and outstanding balances.
- [ ] Customers, production records, and sales.
- [ ] Essential dashboard and operational/financial reports.
- [ ] Data export and local backup/restore.
- [ ] Complete offline create, read, update, delete, search, and reporting workflows.

### Subscription and cloud foundation
- [~] One entitlement engine for Free, Basic, Pro, Max, and Ultra. (Local engine written; tests not run; server source not built.)
- [ ] Organization-level subscription ownership and plan catalogue. (Offline default catalogue exists; backend catalogue not built.)
- [ ] Feature entitlements, configurable quotas, expiry, grace period, upgrade, downgrade, and renewal states.
- [ ] Basic subscription purchase/payment verification using the approved provider (provider undecided).
- [ ] Supabase Auth Google OAuth for paid cloud access.
- [ ] Supabase PostgreSQL schema, migrations, RLS, and tenant isolation.
- [ ] Basic cloud backup/sync and authorized multi-device access.
- [ ] Reliable local sync queue, retries, idempotency, conflict handling, and restore.
- [ ] Trusted backend enforcement for entitlements and quotas; client checks are UX only.
- [~] Expiry/downgrade never silently deletes local or cloud history. (Local data is never gated by the entitlement engine; cloud history is not implemented yet.)

### Basic release acceptance
- [ ] Core modules work without internet using Drift as the local source of truth.
- [ ] Free local-only use requires no account login.
- [ ] Basic activation is verified server-side.
- [ ] Paid cloud sync works across authorized devices and recovers after interruption.
- [ ] Organization isolation, role permissions, and entitlement bypass tests pass.
- [ ] Backup, restore, export, migration, and downgrade tests pass.
- [ ] No critical/high-severity defects remain; documentation matches implementation.

## Stage 2 — Pro subscription: advanced management
**Goal:** Improve planning quality, operational productivity, and management insight.
- [ ] Advanced crop planning, crop calendars, and season-level plans.
- [ ] Production/yield targets, actual-vs-target analysis, and profitability analysis.
- [ ] Advanced financial, crop, worker, and farm reports.
- [ ] Advanced inventory and input consumption tracking.
- [ ] Multiple farm/Site management with configurable Pro quotas.
- [ ] Worker productivity and labor-cost analysis.
- [ ] Advanced schedules, task assignment, reminders, and notifications.
- [ ] Enhanced dashboards, filters, comparisons, and report exports.
- [ ] Pro entitlement, usage-limit, upgrade/downgrade, and regression tests.
- [ ] Pro documentation and release acceptance.

## Stage 3 — Max subscription: smart farm and automation
**Goal:** Connect physical operations and verification workflows to KrishiKarobar.
- [ ] Face-scan attendance, subject to consent, privacy, and secure template handling.
- [ ] Biometric attendance management and verification.
- [ ] USB OTG signature-pad integration for payment-received acknowledgement/verification.
- [ ] Digital payment reference and receipt verification workflows.
- [ ] IoT device registration, provisioning, telemetry, and device health.
- [ ] GPS-based field, asset, and activity tracking.
- [ ] Automated activity/operation monitoring from supported devices.
- [ ] Smart operational alerts and automation rules.
- [ ] Max dashboards for live/near-real-time operational status.
- [ ] Device offline buffering, secure reconnect, telemetry retention, and recovery.
- [ ] Max entitlement, device-security, privacy, and regression tests.
- [ ] Max documentation and release acceptance.

## Stage 4 — Ultra subscription: enterprise ecosystem
**Goal:** Support complex agricultural organizations and connected commerce/supply chains.
- [ ] Enterprise multi-organization and centralized administration.
- [ ] Advanced organization hierarchy, consolidated reporting, and delegated administration.
- [ ] Enterprise-grade roles, permissions, audit trails, and policy controls.
- [ ] AI-powered farming recommendations and decision support.
- [ ] Predictive analytics for yield, costs, demand, and operational risks.
- [ ] Advanced API, webhook, and third-party system integrations.
- [ ] Agricultural marketplace integration for farmer-to-customer commerce.
- [ ] Supply-chain, procurement, traceability, and distribution workflows.
- [ ] Enterprise data export, reporting, and analytics.
- [ ] Ultra entitlement, isolation, scalability, and regression tests.
- [ ] Ultra documentation and release acceptance.

## Cross-stage technical requirements
- Keep one application/codebase; unlock features through backend-managed entitlements.
- Drift/SQLite remains the primary local business-data database for every tier.
- Supabase/PostgreSQL remains the cloud backend; do not introduce a competing cloud database.
- Preserve offline-first behavior for core workflows. Cloud-dependent features must show connectivity requirements.
- Keep domain logic independent of Flutter, GetX, Drift, Supabase, and device SDKs.
- Enforce tenant security, roles, plan limits, and paid access on trusted backend operations.
- Never delete historical data when plans expire or downgrade.
- Every stage includes tests, security review proportional to risk, updated documentation, and release acceptance.

## Release governance
Complete and verify Basic before Pro feature development; Pro before Max; Max before Ultra. Shared foundations may be designed early, but avoid speculative higher-tier implementation in Basic. Do not mark tasks complete without implementation evidence and tests.

## Still to decide
- Plan prices, billing intervals, taxes, refunds, trials, grace periods, and payment provider.
- Per-tier Organization, Site, Plot, Crop Season, Worker, storage, device, and user quotas.
- Biometric legal basis, consent, retention, and data protection policy.
- Supported IoT hardware/protocols and GPS hardware requirements.
- Ultra AI provider, API limits, marketplace operating model, and supply-chain scope.
- Production hosting tier, backup retention, recovery objectives, and support commitments.

### Stage 1 — Welcome to Main Screen (owner-approved scope, 2026-12-18)
The approved first-run flow and acceptance criteria are defined in ONBOARDING_AND_LOCAL_ACCOUNT_SPEC.md:
- [ ] Welcome branding and persisted English/Nepali language selection.
- [ ] Local mobile-number login with 6-digit PIN; no SMS/cloud authentication prerequisite.
- [ ] Individual / Organization signup with the approved account-specific fields.
- [ ] One local account per device; explicit destructive replacement warning and backup opportunity.
- [ ] Persistent local session until explicit Logout.
- [ ] Protected local-device Export / Import backup and recovery.
- [ ] Optional single-screen Workspace Setup after Signup, with Save / Cancel / Skip.
- [ ] Workspace Name auto-filled from account display name; agricultural categories multi-select.
- [ ] Workspace area value + selected Nepal-relevant unit; preserve original value/unit; conversion deferred.
- [ ] Optional crop/farm Start Date and Note.
- [ ] Main Screen entry with Dashboard selected and five navigation sections.
- [ ] Dashboard fixed; other four navigation sections configurable in Settings and persisted locally.
- [ ] Detailed Main Screen visual design and navigation-editor UI deferred to Stage 2.

Do not implement the historical multi-step wizard described in ADR-017 as the first-run sequence. Other later Workspace configuration capabilities remain separate product work and require their own approval.


## Stage 1 architecture alignment work

The revised Workspace → Site → Season / Production Cycle model is authoritative. The implementation branch has a documented source audit and ordered remediation plan in [STAGE_1_FOUNDATION_ALIGNMENT_PLAN.md](STAGE_1_FOUNDATION_ALIGNMENT_PLAN.md). Implementation must complete P0 domain/database alignment before expanding App Setup and shared business modules. Do not mark roadmap items complete until the implementation branch has evidence and current verification results.
