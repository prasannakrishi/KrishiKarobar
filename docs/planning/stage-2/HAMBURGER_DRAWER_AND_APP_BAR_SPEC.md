# KrishiKarobar — Shared App Bar, Main Navigation and Hamburger Quick Links

**Status:** Owner-confirmed planning decisions — 2026-12-19  
**Stage:** Stage 2 Planning  
**Scope:** Shared app bar, five-slot primary navigation, Settings-based page assignment, Home Quick Actions and hamburger drawer. This specification records confirmed requirements and unresolved details; it does not authorize implementation.

## 1. Shared App Shell

All five primary navigation pages use the same app shell, including shared layout, hamburger access, notification access, navigation component and design system.

- The hamburger icon is consistently placed at the top-left and opens the Quick Links drawer.
- A notification icon is present on all five primary pages in the same app-bar position.
- Right-side action icons other than Notifications are page-specific and may differ according to each page's workflows.
- Main Navigation contains exactly five slots.

## 2. Main Navigation — Confirmed Structure

The five navigation slots are:

| Slot | Default destination | Changeable? |
|---|---|---|
| Page 1 | Home | No — always fixed |
| Page 2 | Activities | Yes — through Settings |
| Page 3 | Entries | Yes — through Settings |
| Page 4 | Parties | Yes — through Settings |
| Page 5 | More | No — always fixed |

### Configurable function catalogue

The owner-confirmed independent functions available for assignment to Pages 2, 3 and 4 are:

- Activities
- Attendance
- Reporting
- Entries
- Sites / Farms
- Parties

Rules:

- Home always remains in Page 1 and cannot be replaced.
- More always remains in Page 5 and cannot be replaced.
- Page 2, Page 3 and Page 4 can each be assigned a function through Settings.
- Default assignments are Activities, Entries and Parties respectively.
- Users may change those assignments when needed.
- These are independent functions; Attendance and Reporting are not nested under Activities or another function.
- Navigation assignment changes which functions appear in the primary navigation. They do not remove or disable the other available functions; those remain accessible through their relevant Quick Links / shortcuts where provided.
- The duplicate-assignment policy, exact Settings editor interaction and persistence/migration behavior remain open unless separately confirmed.

## 3. Home App Bar

On Home only, the app bar displays:

1. Hamburger icon at the far left.
2. Selected Site / Farm Location name as the primary title.
3. Dropdown arrow beside the Site name.
4. Active Season / Production Cycle name directly below the Site name as a subtitle.
5. Shared notification icon and any Home-specific right-side actions.

The Site dropdown opens the Seasons / Production Cycles belonging only to the currently selected Site. Selecting a Season updates the active production context for that Site.

If the selected Site has no active Season, show a clear empty/no-active-season state. Never retain or display an active Season belonging to another Site.

## 4. Other Main Pages

Pages 2, 3, 4 and 5 use the same shared app shell, but their app bar title is the current page name. They do not show the Home Site / Active Season selector in the app bar.

- Keep the hamburger icon and shared notification icon in the same positions.
- Page-specific actions may appear on the right.
- Do not show the Site / Active Season selector as the title/subtitle on these pages.

## 5. Home Quick Actions — Separate Customization

Quick Actions are a separate Home Dashboard shortcut system. They do not control or change the five Main Navigation assignments.

The owner-confirmed Edit Quick Actions behavior is:

- **Add:** add an available function/action to Home Quick Actions.
- **Remove:** remove an existing shortcut from Home Quick Actions.
- **Reorder:** long-press and drag to change shortcut order.
- **Save:** save the edited Quick Actions arrangement.
- **Reset:** restore the default Quick Actions arrangement.

Additional rules:

- A function may be available both in Main Navigation and in Home Quick Actions.
- Changing Quick Actions must not change Main Navigation assignments.
- Changing Main Navigation assignments must not automatically add or remove Quick Actions.
- The exact full action catalogue, maximum visible count and default action list remain to be specified.

## 6. Site Switching

“Change Session” in the drawer header means switching the selected Site / Farm Location within the current Workspace. It does not mean changing the user account, logging out, changing Workspace, or changing the active Season directly.

- The action opens the available Site / Farm Location choices, subject to subscription entitlement.
- Selecting a permitted Site updates the selected Site context.
- The Home app bar then shows that Site's name and its own active Season subtitle.
- The Home Season dropdown then lists only Seasons / Production Cycles for that selected Site.
- If no Season is active at the selected Site, show the no-active-season state.
- Site switching must not reassign or rewrite historical records. Existing records retain their original Site and Season references.

### Subscription interaction

The owner confirmed a Free Plan maximum of two Farms / Sites. A previous requirement also described Multi-Site functionality as paid-only. The exact relationship between these two requirements remains unresolved: clarify whether Free users can switch between two allowed Sites, or whether access/switching across multiple Sites remains paid-only. Do not implement an inferred entitlement rule.

## 7. Hamburger Drawer — Proposed Information Architecture

### Header
- Current Workspace name (example: “Bihani Agro”; dynamic data, not hard-coded).
- Workspace type/descriptor: “Farm Workspace”.
- “Change Session” action — switches Site / Farm Location as defined in Section 6.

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

## 8. Navigation and Domain Constraints

- The drawer is a Quick Links/navigation surface, not a replacement for the five-slot primary navigation.
- Home displays the selected Site as its title and its active Season as its subtitle.
- The Home Season dropdown is scoped to the selected Site only.
- “My Crops” is crop-specific. Use “Operations” as the generic operational label where a destination must cover crop, dairy, fishery, livestock, poultry, orchard and other production types, consistent with Stage 1.
- “Farm Work” must be defined distinctly from generic Operations before implementation to avoid duplicate or ambiguous navigation.
- Attendance and Parties must reuse the approved Stage 1 Party and Attendance domain specifications.
- Entries and Reports must use the shared financial / ledger foundation; do not create parallel financial records.
- “Offline Ready” is a product capability/status statement. If displayed as a live status indicator, its visual state and wording must reflect actual local availability/sync state rather than being a permanently misleading connectivity indicator.
- A function's presence or absence in Main Navigation must not be treated as its availability or subscription entitlement.

## 9. Open Decisions Before Locking

1. **Main Navigation duplicate assignments:** Confirm whether the same function may be assigned to more than one of Pages 2–4.
2. **Navigation editor:** Define the exact Settings interaction for changing Page 2, 3 and 4 assignments, including persistence and reset-to-default behavior.
3. **Quick Actions catalogue:** Confirm the full available action catalogue, default shortcuts and maximum visible count.
4. **Multi-Site entitlement boundary:** Resolve the Free Plan two-Site allowance against the paid-only Multi-Site functionality rule.
5. **PRO section:** Confirm whether it is a heading, subscription-gated group, upgrade entry point, or module category; identify destinations and entitlement rules.
6. **Farm Work vs Operations:** Define whether Farm Work is a specific task/work-log feature or an alias/subset of Operations.
7. **Reports scope:** Confirm whether Reports includes financial reports only or all workspace/production reports.
8. **Drawer behavior:** Define width, modal/rail behavior, close gestures, selection highlighting, and responsive behavior for phone, tablet and web.
9. **Site-switching presentation:** Define the exact Site selection UI and the no-active-season state.

## 10. Acceptance Criteria

- All five primary pages use the same app shell.
- Main Navigation has exactly five slots: fixed Home, configurable Pages 2–4, fixed More.
- Default Page 2, 3 and 4 assignments are Activities, Entries and Parties.
- Settings can change the function assigned to each of Pages 2–4.
- The available confirmed assignment functions include Activities, Attendance, Reporting, Entries, Sites / Farms and Parties.
- Home Quick Actions independently support add, remove, drag-reorder, Save and Reset.
- Editing Quick Actions does not change Main Navigation assignments, and vice versa.
- Hamburger icon is at the top-left on all five pages.
- The same notification icon appears on all five pages.
- Right-side actions other than Notifications can differ by page.
- Home displays selected Site as title and active Season as subtitle.
- Pages 2–5 display their page name instead of the Site / Season selector.
- Home's Site dropdown lists only Seasons / Production Cycles belonging to the selected Site.
- “Change Session” switches Site / Farm Location within the current Workspace, subject to entitlement.
- Site switching does not change user account, Workspace or historical record ownership.
- Drawer displays dynamic Workspace name and “Farm Workspace”.
- Product footer says “KrishiKarobar”; no AgroLedger branding remains.
- Offline status presentation is accurate.
- Drawer Quick Links coexist with the five-slot primary navigation.
