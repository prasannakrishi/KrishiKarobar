# KrishiKarobar — Home Dashboard Specification

**Status:** Owner-confirmed planning decisions — 2026-12-19  
**Stage:** Stage 2 Planning  
**Scope:** Shared five-page app shell and Home Dashboard information architecture. This specification records confirmed requirements and clearly identifies unresolved entitlement details. It does not authorize implementation.

## 1. Shared App Shell Across Five Main Pages

All five primary navigation pages use the same app layout and shared shell:

- Shared app bar structure and styling.
- Shared hamburger drawer / Quick Links access.
- Shared notification icon on every one of the five pages.
- Shared primary navigation component and design system.
- Page-specific right-side app-bar actions are allowed; those actions may differ by page.

### Home app bar

- Hamburger icon at the far left.
- Selected Site / Farm Location name as the primary title.
- Dropdown arrow beside the Site name.
- Active Season / Production Cycle displayed as the subtitle below the Site name.
- The dropdown lists only Seasons / Production Cycles belonging to the selected Site.
- Shared notification icon on the right, followed by any Home-specific actions.

### Other four page app bars

- Same shared shell and hamburger access.
- Display the current page name as the title instead of the Site / Active Season selector.
- Show the shared notification icon.
- Other right-side action icons are selected according to the current page's workflows.

The five-slot Main Navigation is owner-confirmed as follows: Page 1 = fixed Home; Page 2 = Activities by default; Page 3 = Entries by default; Page 4 = Parties by default; Page 5 = fixed More. Only Pages 2–4 can be reassigned through Settings. Confirmed independent function choices are Activities, Attendance, Reporting, Entries, Sites / Farms and Parties.

## 2. Home Dashboard — Information Hierarchy

The Home body uses the following top-to-bottom order:

1. All Seasons Summary
2. Configurable Quick Actions
3. Active Crops
4. Your Farms

## 3. All Seasons Summary

Show a consolidated financial summary for the current Fiscal Year, from the Fiscal Year's start date through the current date.

Required figures:
- Total Profit
- Income
- Expense
- Wages to Pay

### Scope and calculation rules

- Aggregate all relevant Seasons / Production Cycles in the current Workspace for the current Fiscal Year, not only the currently selected or active Season.
- Respect each record's actual date and fiscal-year reporting period.
- Avoid double counting transactions that are linked to a Season and also represented in the shared ledger.
- Wages to Pay represents outstanding wage payable as of the current date; it must not be treated as total wages already paid.
- The currently selected Site / Active Season in the app bar must not narrow this all-seasons fiscal-year summary.

## 4. Configurable Quick Actions

- Quick Actions are user-configurable.
- Users can add and remove available action shortcuts.
- Users can long-press and drag to reorder shortcuts.
- The Edit Quick Actions screen provides Save and Reset actions.
- Each action navigates to its corresponding function/page or workflow.
- A function may appear in both Main Navigation and Quick Actions.
- Quick Actions are independently configured from Main Navigation: editing one does not change the other.
- The complete action catalogue, default shortcut list and maximum visible count remain to be specified.

## 5. Active Crops

Show a list of currently active crop production cycles.

Each crop row displays:
- Crop name
- Start date
- Site name
- Status
- Age
- Sales
- Expense

Interaction:
- Selecting a crop row or its trailing arrow opens that crop's corresponding Season / Production Cycle detail page.
- Crop age is calculated from its start date using the current date and must not be stored as a manually maintained value.
- Sales and Expense must be derived from the shared financial records linked to the crop's production cycle.

## 6. Your Farms

Show the user's Farms / Sites as rows or cards. Each row displays:
- Farm / Site name
- Farm type: Owned or Contract
- Area
- Income
- Expense

Interaction:
- Selecting a Farm / Site opens its Farm Form, not a separate summary-only destination.
- The Farm Form supports viewing and editing Farm / Site details.
- The form includes separate tabs:
  - Crops — list of crop records / production cycles associated with that Farm / Site.
  - Expenses — list of expense entries associated with that Farm / Site.
- The Farm Form may present the Farm's financial summary and relevant details alongside the editable fields.
- Adding a Farm / Site is available through an Add Farm / Site action.
- Farm / Site and Site / Farm Location refer to the same location-level concept in this Farm Workspace context; they must not create duplicate domain entities.

## 7. Subscription Limits — Confirmed Owner Requirements

| Capability | Free Plan | Paid Subscription |
|---|---:|---:|
| Farm / Site count | Maximum 2 | No universal limit specified; subject to plan |
| Active Seasons / Production Cycles | Maximum 5 | No numerical limit |
| Completed / historical Seasons | Unlimited | Unlimited |
| Quick Actions | Configurable | Configurable |

Additional rules:
- On the Free Plan, attempting to create an Active Season beyond the five-active-season limit must present the Subscription Plan / upgrade screen.
- Paid subscriptions do not impose a numerical Active Season limit.
- Completed / historical Seasons do not count toward the Active Season limit.
- When a Season is completed, it no longer consumes one of the five Free Plan active-season slots.
- Attempting to add a Farm / Site after reaching the Free Plan maximum of two must present the Subscription Plan / upgrade screen.

### Entitlement clarification still required

A previous owner requirement stated that Multi-Site functionality is paid-only and that attempting to use it should show the Subscription Plan screen. The subsequently confirmed Free Plan limit allows up to two Farms / Sites. Before implementation, clarify whether Free users may switch between their two allowed Farms / Sites, or whether the second Farm / Site can be created/stored but switching/access to multiple Sites remains paid-only. Do not silently choose one interpretation.

## 8. Data Integrity and Reporting Constraints

- Workspace → Site → Season / Production Cycle hierarchy remains the Stage 1 domain baseline.
- A Farm / Site belongs to the current Workspace.
- Each Season / Production Cycle remains associated with its owning Site.
- Switching the selected Site must not rewrite historical record ownership.
- Financial summaries must use the shared ledger / financial records and avoid duplicate parallel totals.
- Historical Seasons remain accessible after completion and do not disappear when a new fiscal year begins.

## 9. Acceptance Criteria

- All five primary pages render within the same shared app shell.
- All five pages show the same notification icon.
- Home shows selected Site as title and Active Season as subtitle.
- The other four pages show their own page title instead of the Site / Season selector.
- Right-side action icons can differ by page.
- Home summary aggregates all Seasons for the current Fiscal Year through today.
- Quick Actions support adding, removing, drag-reordering, Save and Reset, and navigate to the intended destination.
- Quick Actions customization remains independent from Main Navigation assignment.
- Active Crops rows show all seven specified data points and open the corresponding crop Season detail.
- Farm rows show all five specified data points and open the editable Farm Form.
- Farm Form has separate Crops and Expenses tabs.
- Free Plan limits are enforced at two Farms / Sites and five Active Seasons; completed Seasons are unlimited.
- Paid plans have no numerical Active Season limit.
- Multi-Site switching entitlement is not implemented until the clarification in Section 7 is resolved.
