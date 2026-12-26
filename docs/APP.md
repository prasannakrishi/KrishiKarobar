# Main App, Navigation, Home and More

**Status:** Owner-locked Stage 2 baseline — 2026-12-26.

## Five-slot primary navigation
Exactly five slots:
1. Home — fixed.
2. Sites — default, configurable.
3. Records — default, configurable.
4. Parties — default, configurable.
5. More — fixed.

Slots 2–4 can independently be assigned available functions: Attendance, Reporting, Sites/Farms, Activities, Entries and Parties. These are independent destinations; Attendance is not nested under Sites/Activities. Duplicate assignment policy remains open. Quick Actions are a separate Home shortcut system and support add/remove/reorder/save/reset; editing one never changes the other.

## Shared shell
All five primary pages use the same shell. Hamburger is at the left. Notification appears on every primary page and remains the rightmost shared app-bar action. Page-specific actions may differ. Home shows selected Site/Farm as title and active production cycle as subtitle/dropdown. Other primary pages show their own title. Secondary/detail/add/edit pages use normal-page presentation without duplicate bottom navigation.

## Home information hierarchy
1. All-seasons fiscal-year summary.
2. Configurable Quick Actions.
3. Active production cycles.
4. Sites/Farms.

Summary figures: Total Profit, Income, Expense and Wages to Pay (outstanding wage payable, not total wages already paid). Aggregate all relevant cycles/records in the active Book from fiscal-year start through today. The selected Site/cycle in the app bar must not narrow this summary. Avoid double-counting records represented in both cycle and shared ledger views.

Active cycle rows show crop/product name, start date, Site, status, age, sales and expense. Age is calculated from start date, not stored as a manually maintained value. Sales/expense derive from shared records linked to that cycle. Selecting a row opens cycle detail.

Site rows show Site name, type/ownership (Owned/Contract where appropriate), area, income and expense. Selecting a Site opens its editable Site form/detail, not a separate summary-only destination.

## Session and Book context
Drawer Change Session changes selected Site/production-cycle context within the current Book; it does not change login account or Book. Book switching is a separate action/context change and must switch all Book-scoped data. The selected Site's cycle selector lists only cycles belonging to that Site. If none are active, show an explicit no-active-cycle state; never retain a cycle from another Site.

## Drawer
Required links: Change Session; Entries; Reports; My Crops; Farms; Farm Work (PRO); Attendance; Parties; Crop List; Categories. Show dynamic active Book/Workspace name and KrishiKarobar branding. The drawer is a quick-links surface, not a replacement for the five primary slots.

Groupings from earlier design: Money (Entries, Reports); Crops & Land (My Crops, Farms, Farm Work); People (Attendance, Parties); Setup (Crop List, Categories). PRO is an entitlement section marker, but its exact interaction/content is open. Farm Work vs Operations needs definition. “Offline Ready” must reflect actual app/local availability and sync state, not a misleading static connectivity claim.

## Records page lock
Records are Book-wide and not narrowed by selected Site or production cycle. Summary: profit, income, expense and record count, with Reports link. Tabs: All, Income, Expense. Rows grouped by collapsible month. Provide Add Income and Add Expense. Filters include date/presets and payment status; there is no Season filter.

## More hub
More is fixed in slot 5 and is a hub, not a replacement for primary operations. Group the following:
- **Profile & Subscription:** combined Profile for business/farm and owner details; subscription summary and Explore Plans.
- **Data & Sync:** Cloud Sync; combined Backup & Restore. Local backup/restore is for all editions; authenticated cloud backup/sync/restore is paid and entitlement-gated.
- **Preferences:** Notifications; Language & Region (language, currency, BS/AD date and number formats); Appearance (Light, Dark, System). Presentation preferences must not rewrite historical transaction values/dates.
- **Notifications & Reminders:** view/add/edit/delete reminders for cycles/activities, payments, parties/labour and backup/sync.
- **Data Management:** Export Data, Storage Management, Recycle Bin. Recycle Bin items are excluded from normal reports/totals; restore preserves references; permanent deletion requires confirmation. Export formats/limits remain open.
- **Devices & Integrations:** section visible to all plans, with each action entitlement-gated and explaining required plan. Includes connected/biometric devices, signature pad and hardware connections.
- **Help & Information:** user guide, FAQ, contact support, report a problem, About, Privacy and Terms.
- **Security & Access:** App Lock is for Pro/Max/Ultra (not Basic); PIN/device biometrics are subject to supported capability. App Lock is not database encryption. Include Privacy & Permissions and Device Information.

Local/profile/preferences actions must remain useful offline. Deferred actions must not be presented as implemented; earlier More work was a presentation/navigation prototype, not authorization to implement backup, sync, reminders, export, recycle-bin persistence, hardware, biometrics, app lock or support submission.

## Production operations and schedules
The shared Production Cycle model supports crop, aquaculture, dairy, livestock, poultry, orchard, nursery and other activities. Production planning may include crop/variety, Site/Plot, planting/transplanting date, expected harvest, input/irrigation/crop-protection/labour plan, budget, target and expected yield. A schedule item may include planned date/time, Site/Plot/cycle, task category/description, responsible app user, worker list/count, quantity/unit, status (planned, assigned, in progress, completed, rescheduled, cancelled) and actual completion details. Link attendance, expenses and input usage to a schedule/cycle where relevant. These detailed planning/reminder capabilities remain future scope; do not treat them as implemented or invent tier quotas.

## Subscription direction and locked limits
- Free: local/offline core workflows; maximum 2 Sites/Farms and 5 active production cycles. Completed/historical cycles are unlimited.
- Basic: essential modules plus authenticated cloud backup/sync and multi-device foundation.
- Pro: advanced planning, analytics, inventory, productivity and reporting.
- Max: biometric/face-scan attendance, USB OTG signature-pad verification, digital payment verification and supported automation.
- Ultra: enterprise multi-organization management, AI/predictive analytics, APIs, marketplace and supply-chain integration.
One app/codebase; higher tiers include lower paid-tier capabilities. Paid plans have no numerical active-cycle limit. The Free two-Site allowance does not resolve whether switching between two Sites is paid-only; see OPEN.md. Prices and unapproved quotas remain open.
