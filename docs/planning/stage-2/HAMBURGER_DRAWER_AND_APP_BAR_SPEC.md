# KrishiKarobar — Main App Bar and Hamburger Quick Links

**Status:** Proposed by project owner — 2026-12-18  
**Stage:** Stage 2 Planning  
**Scope:** Main Screen app bar and hamburger navigation drawer. This document records the proposed information architecture; it does not authorize implementation.

## 1. Main App Bar

The Main Screen app bar uses this left-to-right structure:

1. Hamburger icon (three horizontal lines) at the top-left corner.
2. The currently selected Active Season / Production Cycle name.
3. A downward dropdown arrow immediately after the season name.

The season name and dropdown arrow form one selector. Tapping it opens the list of available Seasons / Production Cycles for the current Site and allows the user to change the active production context.

The hamburger icon opens the Quick Links drawer.

Do not replace the Active Season selector with a Workspace selector. Workspace/Site context and Active Season context remain distinct domain concepts.

## 2. Hamburger Drawer — Proposed Information Architecture

The drawer starts with the current Workspace identity and a session/context action.

### Header
- Current Workspace name (example shown by owner: “Bihani Agro”; this is dynamic data, not a hard-coded brand).
- Workspace type/descriptor: “Farm Workspace”.
- “Change Session” action.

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

## 3. Navigation and Domain Constraints

- The drawer is a Quick Links/navigation surface, not a replacement for the Stage 1 Workspace → Site → Season / Production Cycle model.
- The Active Season selector remains visible in the app bar independently of the drawer.
- “My Crops” is a crop-specific destination; use “Operations” as the generic operational label where the destination must cover crop, dairy, fishery, livestock, poultry, orchard and other production types, consistent with the approved Stage 1 dashboard/season specification.
- “Farm Work” must be defined distinctly from the generic Operations destination before implementation, to avoid duplicate or ambiguous navigation.
- Attendance and Parties must reuse the approved Stage 1 Party and Attendance domain specifications.
- Entries and Reports must use the shared financial/ledger foundation; avoid creating parallel financial records.
- Offline Ready is a product capability/status statement. If displayed as a live status indicator, its visual state and wording must reflect actual local availability/sync state rather than being a permanently misleading connectivity indicator.
- The Stage 1 approved rule that Dashboard is a fixed Main Screen navigation section and the other four primary sections are customizable remains in force. The relationship between that five-section navigation and this drawer's Quick Links must be specified before implementation; do not silently treat every drawer link as a primary navigation slot.

## 4. Open Decisions Before Locking

1. **Change Session meaning:** Confirm whether this switches Workspace, Site, user session, or another operational context. Do not infer that it means logout or Active Season change.
2. **PRO section:** Confirm whether it is a heading, subscription-gated group, upgrade entry point, or module category; identify its destinations and entitlement rules.
3. **Primary navigation relationship:** Define how Dashboard and the four configurable primary navigation slots coexist with drawer Quick Links.
4. **Farm Work vs Operations:** Define whether Farm Work is a specific task/work-log feature or an alias/subset of Operations.
5. **Reports scope:** Confirm whether Reports includes financial reports only or all workspace/production reports.
6. **Drawer behavior:** Define width, modal/rail behavior, close gestures, selection highlighting, and responsive behavior for phone, tablet and web.

## 5. Acceptance Criteria (after decisions are locked)

- Hamburger icon is at the top-left of the Main Screen app bar.
- Active Season / Production Cycle name and dropdown arrow appear immediately after the hamburger icon.
- Selecting the season opens the current Site's available production cycles and updates active context without changing historical record ownership.
- Drawer displays the dynamic Workspace name and “Farm Workspace” descriptor.
- Drawer groups and labels match the approved final information architecture.
- Product footer says “KrishiKarobar”; no AgroLedger branding remains.
- Offline status presentation is accurate and consistent with actual local availability.
- Drawer Quick Links do not violate the approved five-section primary navigation model.
- Phone, tablet and web drawer behavior is specified and testable.
