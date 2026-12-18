# KrishiKarobar — Stage 2 Planning

**Status:** Planning branch initialized from the updated Stage 1 planning baseline.  
**Branch:** planning-stage-2  
**Base:** planning-stage-1  
**Purpose:** Discuss, specify and lock Main Screen and core navigation experience before implementation.

Stage 2 is a planning-only branch at initialization. No Stage 2 UI design or implementation decisions are considered approved merely by creating this branch.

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

## Stage 2 governance

- Stage 1 owner-approved decisions remain the baseline unless explicitly revised.
- Dashboard (Home) remains the fixed navigation section.
- The other four navigation sections remain user-customizable through Settings.
- Default navigation sections are Dashboard (Home), Attendance / Active Season, Entries, Parties and More.
- Do not assume a detailed layout, widget list, theme editor, custom-field schema or navigation-editor interaction until discussed and approved.
- Record each approved decision in the relevant specification and DECISIONS.md.
- Keep planning and implementation on separate branches; implementation begins only after the relevant Stage 2 specifications are locked.
- Do not modify main as part of Stage 2 planning.
