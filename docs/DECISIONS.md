<!-- Migrated and adapted for KrishiKarobar Stage 1 planning. Source authority: approved planning baseline. -->
# Architecture Decision Log

This document records confirmed product and architecture decisions. New decisions should include context, decision, consequences, and date.

## ADR-001 — One application for all plans
**Status:** Accepted

Free, Basic, Pro, Max, and Ultra use one Flutter application and one codebase. Feature availability is entitlement-driven.

## ADR-002 — Offline-first local database
**Status:** Superseded by ADR-011

The initial Sembast choice is replaced by Drift + SQLite. Local reads and writes remain the normal application path for all plans. The local database is not a cloud cache; it is the primary operational database on each device.

## ADR-003 — Free use without login
**Status:** Superseded by ADR-021 for the current onboarding flow

Free users can use the app locally without account login. Cloud backup/sync and multi-device access are paid-plan capabilities.

## ADR-004 — Organization-level subscription
**Status:** Accepted

A subscription belongs to an Organization, not to an individual staff member. Google authentication and paid entitlement are separate checks.

## ADR-005 — Organization and member identity
**Status:** Accepted with implementation details to validate

Each Organization has one designated owner Google identity. Multiple authorized app users may be members of that Organization using their own authenticated identities. Worker records do not require login accounts.

## ADR-006 — Worker records
**Status:** Accepted

Workers are Organization-scoped records and can be assigned to multiple Sites. Only active workers count against the active-worker plan limit.

## ADR-007 — Initial plan limits
**Status:** Superseded — historical proposal only (2026-12-16)

The following Free/Pro/Max quotas predate the approved four-tier roadmap and must not be implemented or marketed as current entitlements:

- Free: 1 local Organization, 1 Site, 1 active Crop Season, 10 active Workers.
- Pro: 1 Organization, 3 Sites, 5 active Crop Seasons, 100 active Workers.
- Max: 1 Organization, 10 Sites, 15 active Crop Seasons, 500 active Workers.

Current Basic/Pro/Max/Ultra quotas and counting rules remain open. Keep limits configurable and enforce only explicitly approved entitlements. Historical/archived data retention remains required.

## ADR-008 — Max unlimited planning interpretation
**Status:** Superseded — historical proposal only (2026-12-16)

The former interpretation of unlimited planning/schedule items within 15 active Crop Seasons is not a current approved entitlement. Do not hardcode the 15-season quota. Current plan quotas and counting rules remain open.

## ADR-009 — Backend-enforced tenant security
**Status:** Accepted; implementation target updated by ADR-011

Organization membership, role permissions, subscription entitlements, and plan limits must be enforced by PostgreSQL RLS, database constraints/functions, and trusted Supabase Edge Functions where required. Client-only checks are insufficient.

## ADR-010 — Worker notification channel
**Status:** Accepted constraint

FCM targets authorized app users. Workers without app accounts require a separately integrated external channel such as SMS; this may incur additional cost.

## ADR-011 — Drift + SQLite local database and Supabase cloud backend
**Status:** Accepted — 2026-12-15

**Context:** KrishiKarobar has relational farm, worker, crop-season, attendance, purchasing, payment, production, and sales data. It must work fully offline and support paid multi-device synchronization. The initial Sembast + Firebase proposal was reconsidered before application implementation.

**Decision:**
- Drift + SQLite is the only primary local business-data database for all plans.
- Supabase Auth provides Google OAuth authentication for paid cloud access.
- Supabase PostgreSQL is the shared cloud database.
- PostgreSQL RLS, constraints, transactions, and trusted functions/Edge Functions enforce tenant security and privileged business rules.
- Supabase Storage handles private files and attachments.
- FCM remains the push-notification provider for authorized app users only.
- Firebase Auth and Firestore are not part of the approved stack.

**Consequences:** Local and cloud schemas require separate migrations. Repository interfaces must isolate Drift and Supabase. Cloud writes must be safe to retry and tenant-scoped. RLS and database security tests are mandatory before production.

## ADR-012 — Lowest total operating cost is the primary technology priority
**Status:** Accepted — 2026-12-15

**Context:** The architecture should minimize recurring infrastructure and operational cost without compromising offline operation, tenant isolation, financial integrity, or reasonable production reliability.

**Decision:**
- Prefer local development with Supabase CLI and avoid always-on hosted environments until needed.
- Use the Supabase Free tier for development and controlled evaluation only, with its limits and inactivity-pause risk understood.
- Before public/paid cloud launch, choose a production tier with suitable availability and backups; do not rely on a pausable free project for customer-critical service.
- Avoid unnecessary services, duplicate environments, excessive polling, oversized uploads, and premature third-party integrations.
- Measure actual database, compute, storage, egress, backup, and messaging usage before selecting or changing paid infrastructure.
- Keep the backend provider behind repository/data-source boundaries to preserve future migration options.

**Consequences:** Lowest cost does not mean selecting the free tier regardless of reliability. Production budget and backup/restore objectives must be confirmed before launch.

## ADR-013 — Four-tier subscription development sequence
**Status:** Accepted for tier sequence; its no-login clause is superseded by ADR-021

**Context:** The product needs staged delivery so the core farm-management application is completed before advanced automation and enterprise capabilities are built.

**Decision:**
- Keep a Free local-only edition. Local mobile/PIN login is required by the current first-run flow; it does not require cloud authentication or internet.
- Deliver paid tiers in this order: Basic, Pro, Max, Ultra.
- Basic completes essential farm/business modules, subscription foundation, and authenticated cloud backup/sync.
- Pro adds advanced planning, analytics, inventory, productivity, schedules, and reporting.
- Max adds biometric/face-scan attendance, USB OTG signature-pad verification, digital payment verification, IoT, GPS, and supported operational automation.
- Ultra adds enterprise multi-organization management, AI/predictive analytics, APIs, marketplace, and supply-chain integration.
- Use one application and one codebase. Higher paid tiers include lower paid-tier capabilities.
- Implement subscription entitlements, feature flags, and configurable quotas in backend data. Do not hardcode unapproved prices or limits.
- Complete and verify each tier before starting the next tier's feature expansion.

**Consequences:**
- Subscription and entitlement schema must support all four paid tiers from the Basic stage.
- Basic must be independently useful and stable without speculative Pro/Max/Ultra implementation.
- Exact prices, quotas, payment provider, biometric policy, hardware support, AI provider, and enterprise details remain open until approved.
- Documentation and tests must be updated with each tier release.

## ADR-014 — Local domain hierarchy: Workspace → Farm → Land → Plot
**Status:** Accepted for the initial implementation — 2026-12-16 (instruction from the project owner). Terminology reconciliation with the Organization/Site documents is an open decision.

**Context:** The earlier documents describe `Organization → Site → Plot`, while the project owner's implementation instruction specifies the approved hierarchy `Farm → Land → Plot` and says not to introduce incompatible domain models or artificial Free-plan limits.

**Decision:**
- The local schema uses `Workspace → Farm → Land → Plot`. A Workspace is the local data scope and the local stand-in for the future Organization; it is created automatically on first launch without login.
- "Farm" is the term used for what other documents call a Site/Farm. The Land level sits between Farm and Plot.
- The implementation enforces no plan limits (no farm, season or worker caps) until quotas are approved (see ADR-013 and `SUBSCRIPTION_PLANS.md` section 4).

**Consequences:** `DATA_MODEL.md` and the Organization/Site wording in other documents still describe Site-based entities. They are not changed silently; see "Open decisions". Mapping Workspace to a cloud Organization is a cloud-sync design task.

## ADR-015 — Initial implementation engineering choices
**Status:** Accepted for the initial implementation — 2026-12-16

- **GetX is kept** for routing, bindings and state, as the README already approves it. No second state-management library is added.
- **No use-case layer yet.** Controllers call domain repository contracts directly while a workflow does not span several repositories. Use cases are introduced when a workflow needs them (for example sync or financial operations). This is a deliberate, documented deviation from the "controllers call use cases" guideline.
- **Soft delete.** Records are marked with `deletedAt` instead of being removed, consistent with the sync and audit direction in `OFFLINE_AND_SYNC.md`. The app offers no restore yet.
- **Localization** uses the GetX translation table (English only so far) so no code generation is required.
- **Web persistence** uses Drift's WASM/web-worker support through `drift_flutter`; it needs `sqlite3.wasm` and `drift_worker.js` in `web/` (see `DEVELOPMENT.md`). Android is the primary platform.
- **Generated artifacts are not committed:** `*.g.dart` (Drift) and the `android/`/`web/` platform folders are generated locally (`build_runner`, `flutter create`).
- **No cloud code** (no Supabase, Firebase or networking dependency) until the cloud foundation is built and its open decisions are approved.

## ADR-016 — Entitlement engine design (local foundation)
**Status:** Proposed — 2026-12-16. Needs owner review of the points marked (review).

**Context:** ADR-013 and `SUBSCRIPTION_PLANS.md` require one entitlement engine for Free, Basic, Pro, Max and Ultra, backend-managed catalogues, server authority, no hardcoded prices or quotas, and no device-time decisions about validity.

**Decision:**
- A pure-Dart `Entitlements` object is the single place the app asks whether a paid feature is available or whether another record may be added. Widgets do not compare tiers.
- Only paid capabilities are `FeatureKey`s. Core local farm management has no key, so it can never be disabled by a plan, expiry or downgrade.
- The built-in catalogue contains only approved facts (Basic: cloud backup/sync and multi-device access) and **no numeric quotas**. The authoritative catalogue and per-organization limits will come from backend data; a snapshot may carry server limits.
- Paid features apply only for statuses `active`, `trial` and `gracePeriod`; every other status resolves to Free. (review: the treatment of `pastDue` and `trial` is an assumption.)
- Device time is not used. The bounded offline entitlement-cache policy is undefined and left as an open decision.
- Quotas block only creation of new records (`canAdd`); they never hide or remove existing data.
- Today the only source is `LocalEntitlementRepository` (always Free). A cloud stage adds a server-backed repository behind the same interface.

**Consequences:** No local persistence of entitlements and no schema change yet. Quota checks are not wired into any module until quotas are approved.


## ADR-017 — Guided Nepal-first offline App Setup
**Status:** Superseded by ADR-021 for the Stage 1 first-run sequence and Workspace Setup screen

**Context:** The first-run experience must be simple for individual farmers and agricultural organizations, work fully offline, avoid repeating signup information, and collect only configuration required by the current local application.

**Decision:**
- Historical decision: use a guided multi-step setup wizard after signup. This sequence is superseded by ADR-021; retain the remaining activity-driven configuration concepts only where separately approved for later Workspace configuration.
- Reuse all information already captured by signup. Do not ask for the same owner, mobile, organization registration, or profile fields again.
- Country is fixed to Nepal (NP) in the current local setup. Address selection follows Province → District → Municipality/Rural Municipality → Ward.
- Agricultural activity types are grouped into categories and support multi-select. Selected activities drive the fields shown in the following farm-configuration step.
- Current local setup includes relevant farm/location address, total area, activity-specific farm/field configuration, and per-entry measurement units.
- Do not include Google Maps, GPS coordinates, polygon field marking, employee count, or employee category/headcount breakdown in the current local setup. Defer these to a future online/subscription-enabled organization setup.
- Currency is selectable, with NPR as the default. Fiscal-year start/end is optional. Payment methods support multi-select.
- Do not include financial-tracking-mode or tax-tracking setup fields.
- Nepali date/time formats are initial defaults. Number formatting follows the selected language; no separate number-format field is shown.
- Land, weight, and volume units are selected with each measurement entry, not as a single global preference.
- Setup drafts and completion state are persisted locally. The wizard resumes after app restart and does not require network access or cloud authentication.

**Consequences:**
- Implement setup as a reusable feature module with modular form widgets, category-driven activity configuration, local progress persistence, and versioned configuration data.
- Keep deferred map and employee setup extensible but hidden from the current local wizard.
- This deferral does not remove separately planned worker records, attendance, or workforce-management modules.
- Update this ADR and APP_SETUP_SPEC.md if approved setup requirements change.

## ADR-018 — Unified Party, contact integration, and production-cycle UI design
**Status:** Accepted — 2026-12-16

**Context:** Party records are used across income, expenses, workforce, suppliers, customers, and other operational relationships. The app must remain local-first, support non-crop production activities, and avoid duplicate contact/account records.

**Decision:**
- Use one shared Party master record with multiple roles. Initial roles: Customer, Supplier, Employee, Worker, Contractor, Service Provider, Landowner, Other.
- Employee and Worker are separate roles/classifications. Employee represents regular staff; Worker represents daily/hourly/job-based labour.
- A Party may hold multiple roles simultaneously; do not create separate Customer and Supplier records for the same person/business.
- Local/Free contact import uses Android device contacts. Pro/paid Google Contacts integration is entitlement-gated and requires explicit Google Contacts authorization; Google sign-in alone does not grant contact access.
- Imported contacts become local Party records and remain usable offline. Match existing Parties before creating a new one; do not overwrite manually maintained fields silently.
- Income/Expense forms support selecting an existing Party, importing a contact, or creating a Party inline.
- Party screen has All, Income, and Expenses tabs. A Party appears in each transaction tab where it has at least one matching transaction; no-transaction Parties remain in All.
- Party filters cover Role, Transaction type, Status, and Balance. There is no Season-wise Party filter.
- Party screen has an Add (+) action in the top-right app bar near Notifications, offering Create New Party and Import from Contacts.
- Dashboard header shows the Farm name and selected active Season with a dropdown. Selecting a season changes the season context.
- Use Operations, not My Crop, as the generic operations-area label so the app supports crop, aquaculture, dairy, livestock, poultry, orchard, and other activity types.
- Model a Season as a production/operational cycle. Crop production begins with the first production operation (such as land preparation or nursery/seed sowing) and continues through harvest and bringing produce into farm custody. Sales and income may continue after production work is complete and remain associated with that cycle.
- Shared financial capabilities (income, expenses, payments, receivables, payables, inventory where applicable, production, sales, reports) are reusable across production types.
- Income top-level categories are Sales, Subsidy, and Other.
- Expense continues to use the existing approved 23-category catalogue; do not invent or rename missing entries during documentation updates.
- No Season-wise filter is added to Party Management.

**Consequences:**
- Party identity and role-specific details must be modeled separately; transactions reference stable Party IDs.
- Existing separate supplier/customer concepts must be reconciled to Party + role without losing transaction history.
- Contact permissions and Google scopes are optional integrations, never prerequisites for local operation.
- See `PARTY_MANAGEMENT_SPEC.md`, `DASHBOARD_AND_SEASON_SPEC.md`, and `FINANCIAL_CATEGORIES_SPEC.md` for the detailed specifications.

## Open decisions

- Reconcile ADR-007 (former Free/Pro/Max numeric limits) with the four-tier model: `SUBSCRIPTION_PLANS.md` states those numbers are not approved for Basic/Pro/Max/Ultra, and the owner has asked for no artificial Free-plan limitations.
- Reconcile Site-based wording in `DATA_MODEL.md` and elsewhere with the Farm → Land → Plot hierarchy of ADR-014.
- Final Android application ID / organisation prefix (documentation uses `com.prasannakrishi.krishikarobar` as a placeholder).
- Relationship between the Free local edition and the Basic subscription for each module (which essential workflows are Free versus Basic).
- Subscription prices, billing interval, payment provider, taxes, refunds, trial and grace period.
- Numeric quotas per tier (Organizations, Sites/Farms, Plots, active Crop Seasons, Workers, members, storage, devices).
- Final meaning and detailed scope of Pro basic reminders.
- Storage quotas and retention policy.
- Organization invitation and account recovery flows.
- Whether one authenticated member may belong to multiple Organizations.
- Detailed PostgreSQL schema, indexes, RLS policies, conflict policy per entity, and data export/deletion policy.
- Production hosting tier, backup retention, recovery objectives, and cost budget.
- Whether a separate hosted staging environment is justified.
- Web/desktop platform delivery timing.
- Entitlement semantics for `pastDue`/`trial` and the bounded offline entitlement-cache policy (ADR-016).
- Biometric consent/legal basis, supported signature-pad/IoT/GPS hardware, AI provider (Max/Ultra, later).


## ADR-019 — Attendance, contractor labour, and unified wage calculation
**Status:** Accepted — 2026-12-17

**Context:** Attendance must support individual daily labour and contractor-led teams, while keeping worker identity in the shared Party master and avoiding separate wage engines for weight, hours, and overtime.

**Decision:**
- Attendance uses the shared Party master as the identity source. A Party can have Worker and/or Contractor roles; adding a worker through Attendance must create or link a Party, not a duplicate worker identity.
- Attendance statuses are Present and Absent. Paid Leave and Unpaid Leave are not included in the current design. No separate empty-state screen is required; the normal Attendance screen remains usable with an empty list and an Add Worker action.
- Worker wage configurations are Daily Wage, Enter Wage Each Day, Attendance Only, and Quantity × Rate.
- Quantity × Rate is the single variable-work calculation mechanism. It covers weight-based work, hourly work, overtime, and measured/job work. Formula: quantity × rate. Units include Trolley, Kg, Hr, Quintal, Kattha, Bigha, Day, and Bora. Users can add reusable custom units. Historical entries retain the unit/rate/value used at the time.
- Check-in and Check-out are part of the attendance record. The design supports one check-in, one check-out, and a single break entry; net working time can be calculated. Multiple time entries and a separate time-edit history are excluded. Advanced check-in/out and automatic time-based capabilities are subscription-gated Pro features; the underlying record structure should be extensible.
- Overtime is not a separate wage type. Record overtime quantity in Hr and calculate it through Quantity × Rate.
- Daily contractor/team work records the main contractor Party and the actual participating worker Parties for that day. Team membership is selected per daily attendance/work record; no permanent fixed team is assumed.
- Each participating person's attendance is recorded individually. The contract/work amount is payable only to the main contractor Party. An optional Equally Divided toggle displays the equal per-person share, but does not create separate worker payables or split the contractor's payable.
- Work details may link to Farm, Season, Crop, and operational activity. Attendance creates wage payable/accrual; payment is recorded separately and settles the Party payable. Avoid duplicate expense/payment accounting entries.
- Attendance, work, and wage data must work offline. Paid cloud sync/backup follows the platform's subscription architecture.

**Consequences:**
- Attendance and wage records reference stable Party IDs.
- Quantity/rate/unit values and calculated totals must be snapshotted on saved work records.
- Contractor work requires a distinction between participating workers and the payable Party.
- See `ATTENDANCE_SPEC.md`, `PARTY_MANAGEMENT_SPEC.md`, and `DATA_MODEL.md`.


## ADR-020 — Workspace → Site → Season / Production Cycle
**Status:** Accepted and LOCKED — revised by project owner, 2026-12-18

**Context:** The initial ADR-020 separated Login User from the owner/workspace and treated Sites and Activities as separate logical levels. The project owner clarified the intended product model: Workspace itself is Organization or Individual (the Individual is the login user when authenticated); Farm/Land/Plot describe the Site structure; Season represents the active crop/product or other production cycle. KrishiKarobar is still in early development, so disposable development data may be reset rather than requiring unnecessary legacy migration work.

**Decision:**
- The top-level data boundary is **Workspace**, whose type is either **Organization** or **Individual**.
- For an Individual workspace, the Individual owner is the workspace principal. The device-level local account authenticates the person with mobile number + 6-digit PIN; it remains distinct from Workspace. Local use requires no internet or cloud identity provider.
- For an Organization workspace, the Organization is the workspace owner; authenticated users are its authorized owner/admin/member identities and are associated through membership/role records.
- **Site** is the farm/location boundary. Farm → Land → Plot may describe its physical subdivisions where applicable. Land and Plot are optional for non-land-based facilities and production.
- Each Site supports multiple concurrent **Seasons / Production Cycles**. A Season represents an active crop, product, batch, or other production cycle, not only a crop/calendar season.
- Season / Production Cycle is the primary operational and attributable cost/output accounting unit. Type-specific workflows, lifecycle, fields and logs remain modular.
- Shared income, expenses, purchases, payments, receivables, payables, inventory, production, sales and reporting capabilities are reusable across production types.
- Transactions may be Workspace-, Site-, or Season-scoped according to business meaning. Genuine shared overheads need not be forced onto a Season.
- Completing production does not automatically close later sales, income collection, inventory or financial settlement.
- Preserve offline-first/local data behavior. Site entitlements remain configurable; do not hardcode unapproved quotas.
- Since development is at an early stage, local development/test/demo data may be cleared when required by schema changes. Do not create complex migration work to preserve disposable test data. Never reset real customer or production/financial data; if such data exists, migrate it explicitly and test preservation.

**Consequences:**
- `docs/DOMAIN_ARCHITECTURE.md` is the canonical detailed domain architecture.
- This revised ADR-020 supersedes the earlier ADR-020 interpretation and conflicting hierarchy statements in older documents.
- Existing schema and code names may be mapped to Workspace → Site → Season / Production Cycle. Update implementation deliberately; do not silently retain contradictory ownership semantics.
- Development database reset is acceptable only after confirming the target contains disposable development/test data.



## ADR-021 — Single local account, PIN login and optional Workspace onboarding
**Status:** Accepted and LOCKED — project owner, 2026-12-18

**Context:** The project owner approved a first-run journey from Welcome through local account creation and into the Main Screen. The previous planning baseline described login-free local use and a longer multi-step setup wizard. The current product direction requires a local mobile-number/PIN account while keeping the application and business data offline-first.

**Decision:**
- Welcome language selection is persisted locally and applies to all subsequent screens. Get Started opens Login.
- Local login uses mobile number (+977 default) plus a 6-digit PIN. Without SMS or another verification channel, the mobile number is a local identifier only and does not prove phone ownership.
- Signup supports Individual and Organization account profiles. Individual fields: Account Name, mobile number, full address, 6-digit PIN and confirmation. Organization fields: Organization Name, organization registration number, mobile number, full address, 6-digit PIN and confirmation. Terms & Privacy acceptance is required.
- One local user account is allowed per device. Replacing an existing account requires an explicit warning identifying the old mobile number and describing permanent deletion of its local account/data. Preserve data if the user cancels and offer local export backup before replacement.
- The session remains active across app restarts until explicit Logout.
- Stage 1 backup/recovery is protected local-device Export / Import. Cloud backup and sync are separate capabilities.
- Signup opens one optional Workspace Setup screen. Workspace Name is prefilled from the account display name; categories are multi-select; area stores value plus unit; Start Date means crop/farm operation start; Note is optional. Save creates a Workspace; Skip creates none and proceeds.
- Main Screen has five navigation sections: Dashboard (Home), Attendance / Active Season, Entries, Parties and More. Dashboard is fixed; the other four sections are configurable in Settings and persisted locally. Detailed Main Screen UI is deferred to Stage 2.
- Workspace is distinct from the local login account and Account Type. A local account can exist without a Workspace. Preserve Workspace → Site → Season / Production Cycle.

**Consequences:**
- This ADR supersedes ADR-003's login-free local entry statement and the no-login statement in ADR-013 for the current first-run flow. Offline local operation remains required; local login does not imply cloud authentication.
- This ADR supersedes the older Welcome/setup sequence and Personal Farm terminology in APP_SETUP_SPEC.md.
- Local user/session/account replacement and backup/restore need dedicated data models, security controls and tests.
- Do not treat a mobile number as verified identity or implement insecure PIN reset from the number alone.
- Detailed navigation layout and Dashboard design remain Stage 2 decisions.


## ADR-021 — Single local account, PIN login and optional Workspace onboarding
**Status:** Accepted and LOCKED — project owner, 2026-12-18

**Context:** The project owner approved a first-run journey from Welcome through local account creation and into the Main Screen. The previous planning baseline described login-free local use and a longer multi-step setup wizard. The current product direction requires a local mobile-number/PIN account while keeping the application and business data offline-first.

**Decision:**
- Welcome language selection is persisted locally and applies to all subsequent screens. Get Started opens Login.
- Local login uses mobile number (+977 default) plus a 6-digit PIN. Without SMS or another verification channel, the mobile number is a local identifier only and does not prove phone ownership.
- Signup supports Individual and Organization account profiles. Individual fields: Account Name, mobile number, full address, 6-digit PIN and confirmation. Organization fields: Organization Name, organization registration number, mobile number, full address, 6-digit PIN and confirmation. Terms & Privacy acceptance is required.
- One local user account is allowed per device. Replacing an existing account requires an explicit warning identifying the old mobile number and describing permanent deletion of its local account/data. Preserve data if the user cancels and offer local export backup before replacement.
- The session remains active across app restarts until explicit Logout.
- Stage 1 backup/recovery is protected local-device Export / Import. Cloud backup and sync are separate capabilities.
- Signup opens one optional Workspace Setup screen. Workspace Name is prefilled from the account display name; categories are multi-select; area stores value plus unit; Start Date means crop/farm operation start; Note is optional. Save creates a Workspace; Skip creates none and proceeds.
- Main Screen has five navigation sections: Dashboard (Home), Attendance / Active Season, Entries, Parties and More. Dashboard is fixed; the other four sections are configurable in Settings and persisted locally. Detailed Main Screen UI is deferred to Stage 2.
- Workspace is distinct from the local login account and Account Type. A local account can exist without a Workspace. Preserve Workspace → Site → Season / Production Cycle.

**Consequences:**
- This ADR supersedes ADR-003's login-free local entry statement and the no-login clause in ADR-013 for the current first-run flow. Offline local operation remains required; local login does not imply cloud authentication.
- This ADR supersedes the old Welcome/setup sequence and Personal Farm terminology in APP_SETUP_SPEC.md.
- Local user/session/account replacement and backup/restore need dedicated data models, security controls and tests.
- Do not treat a mobile number as verified identity or implement insecure PIN reset from the number alone.
- Detailed navigation layout and Dashboard design remain Stage 2 decisions.


## ADR-022 — Book is the independent business data boundary
**Status:** Accepted and LOCKED — project owner, December 2026

**Context:** The product must support an owner maintaining separate ledgers for separate businesses/farms and a manager working across organizations without mixing operational or financial data.

**Decision:**
- A **Book** is a fully independent organization or individual business/farm ledger and data boundary.
- One Book represents one organization or one individual business/farm operation.
- One owner may maintain multiple Books for separate farms/businesses. A manager may access multiple Books belonging to different organizations.
- Each Book independently owns Sites, production cycles, Parties, Records, Attendance, Reports, settings and financial summaries.
- Switching the active Book changes the entire data scope. All reads, writes, queries, reports, totals, navigation context and permissions must use the selected Book.
- Enforce Book isolation in repositories, database constraints and cloud authorization—not only UI filters.
- The exact persistence relationship between Book and Workspace, plus owner/member/membership relationships, remains open. Do not assume they are interchangeable in schema design.
- This does not change the Stage 1 one-local-login-account-per-device rule; one local login may manage more than one Book.

**Consequences:** Update architecture, data model, navigation, records, party, attendance and security specifications to use Book scoping. Preserve historical records when switching Books. Test cross-Book data isolation.
