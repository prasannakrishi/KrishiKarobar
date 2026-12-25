# KrishiKarobar — Stage 2 Planning

**Status:** Active planning; core navigation structure and Home Dashboard requirements are owner-confirmed.  
**Branch:** planning-stage-2  
**Base:** latest dev merged before this planning update  
**Purpose:** Specify and lock the Main Screen and core navigation experience before implementation.

Stage 2 is a planning-only branch. Owner-confirmed decisions are recorded in their relevant specifications. Remaining items stay explicitly open until confirmed; no UI implementation is authorized by planning documents alone.

## Stage 2 planning areas

1. Main Screen overall structure and responsive behavior.
2. Dashboard (Home) information hierarchy, widgets and empty states.
3. Five-slot navigation behavior and Settings-based customization.
4. Activities function and production-session experience.
5. Attendance function.
6. Entries function.
7. Parties function.
8. Reporting function.
9. Sites / Farms function.
10. More page and module discovery.
11. Hamburger drawer and Quick Links.
12. Shared UI foundation: design system, reusable fields, popup/dialog/bottom-sheet forms, page templates, navigation components and a single `common.dart` public import.
13. Common Select Contact page with device contacts permission, search, phone-number selection and native dialer handoff.
14. Custom fields and configurable field behavior.
15. Typography: font family, size scale and text hierarchy.
16. Theme and appearance customization.
17. Field, icon and component layout customization.
18. Localization, accessibility and responsive layouts.
19. Navigation state persistence and migration/default behavior.

## Current owner-confirmed specifications

- `HOME_DASHBOARD_SPEC.md`: shared five-page shell, Home Dashboard information hierarchy, independently configurable Quick Actions, Active Crops, Farms and subscription limits.
- `HAMBURGER_DRAWER_AND_APP_BAR_SPEC.md`: five-slot Main Navigation, fixed Home and More, default Activities / Entries / Parties assignments, Settings-based function assignment for Pages 2–4, shared app bar, Home Site / Active Season selector and drawer Quick Links.
- `COMMON_UI_FOUNDATION_SPEC.md`: shared design system, common fields/widgets, center dialogs, bottom-to-top and expandable bottom sheets, reusable page templates, shared navigation, Select Contact page with native dialer action, and the `common.dart` public export barrel.

## Locked Main Navigation defaults

| Slot | Default | Rule |
|---|---|---|
| Page 1 | Home | Always fixed |
| Page 2 | Activities | Changeable through Settings |
| Page 3 | Entries | Changeable through Settings |
| Page 4 | Parties | Changeable through Settings |
| Page 5 | More | Always fixed |

Confirmed configurable functions: Activities, Attendance, Reporting, Entries, Sites / Farms and Parties.

## Customization separation

- Main Navigation assignment is configured in Settings and affects only Pages 2–4.
- Home Quick Actions are edited separately from Home using Add, Remove, long-press Drag & Drop reorder, Save and Reset.
- The same function may appear in both Main Navigation and Quick Actions.
- Editing one system does not change the other.

## Stage 2 governance

- Stage 1 owner-approved decisions remain the baseline unless explicitly revised.
- Home remains fixed at Page 1; More remains fixed at Page 5.
- Pages 2–4 default to Activities, Entries and Parties and can be changed through Settings.
- Owner-confirmed Stage 2 decisions must be recorded in the relevant specification.
- Unresolved questions must remain visibly open; do not infer or silently finalize them.
- Keep planning and implementation on separate branches; implementation begins only after the relevant Stage 2 specifications are locked.
- Do not modify main as part of Stage 2 planning.
