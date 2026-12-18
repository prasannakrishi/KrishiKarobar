# KrishiKarobar — Main App Bar and Hamburger Quick Links

**Status:** Proposed by project owner — 2026-12-18  
**Stage:** Stage 2 Planning  
**Scope:** Main Screen app bar and hamburger navigation drawer. This document records the proposed information architecture; it does not authorize implementation.

## 1. Main App Bar

The Main Screen app bar uses this structure:

1. Hamburger icon (three horizontal lines) at the top-left corner.
2. Selected Site / Farm Location name as the primary title.
3. A dropdown arrow beside the Site name. This opens the Season / Production Cycle list belonging to the currently selected Site.
4. The currently active Season / Production Cycle name appears directly below the Site name as a subtitle.

The selector must show the available Seasons / Production Cycles for the selected Site only. Selecting a different Season updates the active production context. The active Season is displayed as the subtitle; it is not the primary app bar title.

The hamburger icon opens the Quick Links drawer.

The app bar must keep Site context and Season context distinct. Do not replace the Site selector with a Workspace selector. Workspace, Site and Season / Production Cycle remain separate domain concepts.

## 2. Site Switching

“Change Session” in the drawer header means switching to another Site / Farm Location within the current Workspace.

- It opens the available Site / Farm Location choices for the current Workspace.
- Selecting another Site changes the selected Site context.
- After a Site is selected, the app bar's Season dropdown must show only that Site's Seasons / Production Cycles.
- The active Season subtitle must reflect the active Season for the newly selected Site. If no Season is active for that Site, show an appropriate no-active-season state; do not silently retain a Season belonging to the previous Site.
- This action does not log out the user, switch user accounts, or change the Workspace.
- Site switching must not reassign or rewrite historical records. Existing records retain their original Site and Season references.

## 3. Hamburger Drawer — Proposed Information Architecture

The drawer starts with the current Workspace identity and a Site-switching action.

### Header
- Current Workspace name (example shown by owner: “Bihani Agro”; this is dynamic data, not a hard-coded brand).
- Workspace type/descriptor: “Farm Workspace”.
- “Change Session” action — switches Site / Farm Location as defined in Section 2.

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

The supplied reference labels “Bihani Agro” and “AgroLedger” are examples from the source layout. In KrishiKarobar, the Workspace name must be dynamic and the product brand must read “KrishiKarobar”.

## 4. Navigation and Domain Constraints

- The drawer is a Quick Links/navigation surface, not a replacement for the Stage 1 Workspace → Site → Season / Production Cycle model.
- The app bar displays the selected Site as its title and the active Season for that Site as its subtitle.
- The Season dropdown is scoped to the selected Site only.
- “My Crops” is a crop-specific destination; use “Operations” as the generic operational label where the destination must cover crop, dairy, fishery, livestock, poultry, orchard and other production types, consistent with the approved Stage 1 dashboard/season specification.
- “Farm Work” must be defined distinctly from the generic Operations destination before implementation, to avoid duplicate or ambiguous navigation.
- Attendance and Parties must reuse the approved Stage 1 Party and Attendance domain specifications.
- Entries and Reports must use the shared financial/ledger foundation; avoid creating parallel financial records.
- Offline Ready is a product capability/status statement. If displayed as a live status indicator, its visual state and wording must reflect actual local availability/sync state rather than being a permanently misleading connectivity indicator.
- The Stage 1 approved rule that Dashboard is a fixed Main Screen navigation section and the other four primary sections are customizable remains in force. The relationship between that five-section navigation and this drawer's Quick Links must be specified before implementation; do not silently treat every drawer link as a primary navigation slot.

## 5. Open Decisions Before Locking

1. **PRO section:** Confirm whether it is a heading, subscription-gated group, upgrade entry point, or module category; identify its destinations and entitlement rules.
2. **Primary navigation relationship:** Define how Dashboard and the four configurable primary navigation slots coexist with drawer Quick Links.
3. **Farm Work vs Operations:** Define whether Farm Work is a specific task/work-log feature or an alias/subset of Operations.
4. **Reports scope:** Confirm whether Reports includes financial reports only or all workspace/production reports.
5. **Drawer behavior:** Define width, modal/rail behavior, close gestures, selection highlighting, and responsive behavior for phone, tablet and web.
6. **Site-switching presentation:** Confirm the exact Site selection UI and the behavior when a Site has no active Season. The context-switching meaning itself is confirmed: Change Session switches Site / Farm Location, not Workspace or user account.

## 6. Acceptance Criteria (after decisions are locked)

- Hamburger icon is at the top-left of the Main Screen app bar.
- Selected Site / Farm Location name appears as the app bar's primary title.
- A dropdown arrow beside the Site name opens the Seasons / Production Cycles belonging only to the selected Site.
- The active Season / Production Cycle appears directly below the Site name as a subtitle.
- Selecting a Season updates the active production context without changing historical record ownership.
- “Change Session” switches Site / Farm Location within the current Workspace, not the Workspace or user account.
- After switching Site, the Season list and active Season subtitle reflect the newly selected Site.
- Drawer displays the dynamic Workspace name and “Farm Workspace” descriptor.
- Drawer groups and labels match the approved final information architecture.
- Product footer says “KrishiKarobar”; no AgroLedger branding remains.
- Offline status presentation is accurate and consistent with actual local availability.
- Drawer Quick Links do not violate the approved five-section primary navigation model.
- Phone, tablet and web drawer behavior is specified and testable.
