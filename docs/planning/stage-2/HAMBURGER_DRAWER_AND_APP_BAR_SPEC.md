# KrishiKarobar — Shared App Bar and Hamburger Quick Links

**Status:** Owner-confirmed planning decisions — 2026-12-19  
**Stage:** Stage 2 Planning  
**Scope:** Shared app bar behavior and hamburger navigation drawer. This specification records confirmed requirements and unresolved details; it does not authorize implementation.

## 1. Shared App Shell

All five primary navigation pages use the same app shell, including shared layout, hamburger access, notification access, navigation component and design system.

- The hamburger icon is consistently placed at the top-left and opens the Quick Links drawer.
- A notification icon is present on all five primary pages in the same app-bar position.
- Right-side action icons other than Notifications are page-specific and may differ according to each page's workflows.
- Dashboard / Home remains the fixed primary navigation section. The other four primary navigation slots remain configurable through Settings, as approved in Stage 1.

## 2. Home App Bar

On Home only, the app bar displays:

1. Hamburger icon at the far left.
2. Selected Site / Farm Location name as the primary title.
3. Dropdown arrow beside the Site name.
4. Active Season / Production Cycle name directly below the Site name as a subtitle.
5. Shared notification icon and any Home-specific right-side actions.

The Site dropdown opens the Seasons / Production Cycles belonging only to the currently selected Site. Selecting a Season updates the active production context for that Site.

If the selected Site has no active Season, show a clear empty/no-active-season state. Never retain or display an active Season belonging to another Site.

## 3. Other Four Primary Pages

The other four primary pages use the same shared app shell, but their app bar title is the current page name. They do not show the Home Site / Active Season selector in the app bar.

- Keep the hamburger icon and shared notification icon in the same positions.
- Page-specific actions may appear on the right.
- Do not show the Site / Active Season selector as the title/subtitle on these four pages.

## 4. Site Switching

“Change Session” in the drawer header means switching the selected Site / Farm Location within the current Workspace. It does not mean changing the user account, logging out, changing Workspace, or changing the active Season directly.

- The action opens the available Site / Farm Location choices, subject to subscription entitlement.
- Selecting a permitted Site updates the selected Site context.
- The Home app bar then shows that Site's name and its own active Season subtitle.
- The Home Season dropdown then lists only Seasons / Production Cycles for that selected Site.
- If no Season is active at the selected Site, show the no-active-season state.
- Site switching must not reassign or rewrite historical records. Existing records retain their original Site and Season references.

### Subscription interaction

The owner confirmed that Multi-Site functionality is a paid feature and that attempting to use a paid-locked feature must show the Subscription Plan screen. The owner also confirmed a Free Plan maximum of two Farms / Sites. The exact relationship between these two requirements remains unresolved: clarify whether Free users can switch between two allowed Sites, or whether access/switching across multiple Sites remains paid-only. Do not implement an inferred entitlement rule.

## 5. Hamburger Drawer — Proposed Information Architecture

### Header
- Current Workspace name (example: “Bihani Agro”; dynamic data, not hard-coded).
- Workspace type/descriptor: “Farm Workspace”.
- “Change Session” action — switches Site / Farm Location as defined in Section 4.

### MONEY
- Entries
- Reports

### CROPS & LAND
- My Crops
- Farms
- Farm Work

### PRO
- PRO is a subscription/entitlement section marker. Its exact interaction and contents remain to be defined; do not invent destinations.

### PEOPLE
- Attendance
- Parties

### SETUP
- Crop List
- Categories

### Footer
- Product brand: “KrishiKarobar”.
- Status text: “Offline Ready”.

The reference labels “Bihani Agro” and “AgroLedger” are examples from the source layout. In KrishiKarobar, the Workspace name is dynamic and the product brand must read “KrishiKarobar”.

## 6. Navigation and Domain Constraints

- The drawer is a Quick Links/navigation surface, not a replacement for the Stage 1 Workspace → Site → Season / Production Cycle model.
- The Home app bar displays the selected Site as its title and its active Season as its subtitle.
- The Home Season dropdown is scoped to the selected Site only.
- “My Crops” is crop-specific. Use “Operations” as the generic operational label where a destination must cover crop, dairy, fishery, livestock, poultry, orchard and other production types, consistent with Stage 1.
- “Farm Work” must be defined distinctly from generic Operations before implementation to avoid duplicate or ambiguous navigation.
- Attendance and Parties must reuse the approved Stage 1 Party and Attendance domain specifications.
- Entries and Reports must use the shared financial / ledger foundation; do not create parallel financial records.
- “Offline Ready” is a product capability/status statement. If displayed as a live status indicator, its visual state and wording must reflect actual local availability/sync state rather than being a permanently misleading connectivity indicator.
- Drawer Quick Links must coexist with the approved five-section primary navigation; do not silently treat every drawer link as a primary navigation slot.

## 7. Open Decisions Before Locking

1. **Multi-Site entitlement boundary:** Resolve the Free Plan two-Site allowance against the paid-only Multi-Site functionality rule.
2. **PRO section:** Confirm whether it is a heading, subscription-gated group, upgrade entry point, or module category; identify destinations and entitlement rules.
3. **Primary navigation relationship:** Define how Dashboard and the four configurable primary navigation slots coexist with drawer Quick Links.
4. **Farm Work vs Operations:** Define whether Farm Work is a specific task/work-log feature or an alias/subset of Operations.
5. **Reports scope:** Confirm whether Reports includes financial reports only or all workspace/production reports.
6. **Drawer behavior:** Define width, modal/rail behavior, close gestures, selection highlighting, and responsive behavior for phone, tablet and web.
7. **Site-switching presentation:** Define the exact Site selection UI and the no-active-season state.

## 8. Acceptance Criteria

- All five primary pages use the same app shell.
- Hamburger icon is at the top-left on all five pages.
- The same notification icon appears on all five pages.
- Right-side actions other than Notifications can differ by page.
- Home displays selected Site as title and active Season as subtitle.
- The other four pages display their page name instead of the Site / Season selector.
- Home's Site dropdown lists only Seasons / Production Cycles belonging to the selected Site.
- “Change Session” switches Site / Farm Location within the current Workspace, subject to entitlement.
- Site switching does not change user account, Workspace or historical record ownership.
- Drawer displays dynamic Workspace name and “Farm Workspace”.
- Product footer says “KrishiKarobar”; no AgroLedger branding remains.
- Offline status presentation is accurate.
- Drawer Quick Links do not violate the five-section primary navigation model.
- Phone, tablet and web drawer behavior is specified and testable.
