# KrishiKarobar — Stage 2 Planning

**Status:** Active planning; selected Main Screen and Home Dashboard requirements are owner-confirmed.  
**Branch:** planning-stage-2  
**Base:** planning-stage-1  
**Purpose:** Specify and lock the Main Screen and core navigation experience before implementation.

Stage 2 is a planning-only branch. Owner-confirmed decisions are recorded in their relevant specifications. Remaining items stay explicitly open until confirmed; no UI implementation is authorized by planning documents alone.

## Stage 2 planning areas

1. Main Screen overall structure and responsive behavior.
2. Dashboard (Home) information hierarchy, widgets and empty states.
3. Five-section navigation behavior and Settings-based customization.
4. Attendance / Active Season screen.
5. Entries screen.
6. Parties screen.
7. More screen and module discovery.
8. Shared widgets and reusable form components.
9. Custom fields and configurable field behavior.
10. Typography: font family, size scale and text hierarchy.
11. Theme and appearance customization.
12. Field, icon and component layout customization.
13. Localization, accessibility and responsive layouts.
14. Navigation state persistence and migration/default behavior.

## Current owner-confirmed specifications

- `HOME_DASHBOARD_SPEC.md`: shared five-page shell, Home Dashboard information hierarchy, Quick Actions, Active Crops, Farms, and subscription limits.
- `HAMBURGER_DRAWER_AND_APP_BAR_SPEC.md`: shared app bar, Home Site / Active Season selector, page titles on the other four pages, notification icon and drawer Quick Links.

## Stage 2 governance

- Stage 1 owner-approved decisions remain the baseline unless explicitly revised.
- Dashboard (Home) remains the fixed navigation section.
- The other four navigation sections remain user-customizable through Settings.
- Default navigation sections are Dashboard (Home), Attendance / Active Season, Entries, Parties and More.
- Owner-confirmed Stage 2 decisions must be recorded in the relevant specification.
- Unresolved questions must remain visibly open; do not infer or silently finalize them.
- Keep planning and implementation on separate branches; implementation begins only after the relevant Stage 2 specifications are locked.
- Do not modify main as part of Stage 2 planning.
