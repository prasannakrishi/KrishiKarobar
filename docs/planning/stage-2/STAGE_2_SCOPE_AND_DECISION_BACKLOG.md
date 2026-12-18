# Stage 2 — Main Screen and Experience Decision Backlog

**Status:** Partially confirmed; remaining decisions are open for owner discussion.  
**Source baseline:** Stage 1 ADR-021 and ONBOARDING_AND_LOCAL_ACCOUNT_SPEC.md.

## 1. Confirmed constraints inherited from Stage 1

- The first destination after successful onboarding is Main Screen with Dashboard (Home) selected.
- Main Screen has five navigation sections.
- Default sections: Dashboard (Home), Attendance / Active Season, Entries, Parties, More.
- Dashboard is fixed and cannot be removed or replaced.
- The other four sections can be changed by the user through Settings.
- Navigation preferences are persisted locally.
- Stage 1 domain model remains Workspace → Site → Season / Production Cycle.

## 2. Owner-confirmed Stage 2 decisions

Detailed requirements are recorded in:
- [HOME_DASHBOARD_SPEC.md](HOME_DASHBOARD_SPEC.md)
- [HAMBURGER_DRAWER_AND_APP_BAR_SPEC.md](HAMBURGER_DRAWER_AND_APP_BAR_SPEC.md)

Confirmed:
- All five primary pages use the same shared app shell.
- Hamburger access and the same notification icon appear on all five pages.
- Other right-side app-bar action icons may differ by page.
- Home app bar shows selected Site / Farm Location as title and its Active Season / Production Cycle as subtitle, with a Site-scoped Season dropdown.
- The other four pages show their own page name instead of the Home Site / Season selector.
- Home dashboard order: All Seasons Summary, configurable Quick Actions, Active Crops, Your Farms.
- All Seasons Summary covers the current Fiscal Year from its start through the current date, across all Seasons.
- Quick Actions support adding and removing shortcuts.
- Active Crop rows show crop name, start date, Site name, status, age, sales and expense; selecting a row opens its Season / Production Cycle detail.
- Farm rows show name, Owned / Contract type, area, income and expense. Selecting a Farm opens its editable Farm Form.
- Farm Form contains separate Crops and Expenses tabs.
- Free Plan allows up to 2 Farms / Sites and up to 5 Active Seasons.
- Completed / historical Seasons are unlimited and do not count against the Free active-season limit.
- Paid subscriptions have no numerical Active Season limit.

## 3. Remaining Main Screen and Dashboard decisions

- First-use empty states for summary, Quick Actions, Active Crops and Your Farms.
- Exact financial calculation rules and presentation for profit and wages payable.
- Quick Action catalogue, maximum visible count, ordering and persistence.
- Active Crop filtering and treatment of paused or temporarily inactive production cycles.
- Farm Form field specification, validation, and exact summary placement.
- Loading, offline, error and responsive states.

## 4. Five-section navigation

Discuss and lock:
- Navigation placement and responsive behavior across phone, tablet and web.
- How users select or replace the four configurable sections.
- Available section catalogue and rules for duplicate selections.
- Whether section ordering is configurable.
- Behavior when a selected section becomes unavailable or is not yet implemented.
- More section's role as access to remaining modules.
- Persistence, reset-to-default and migration behavior.

The Dashboard fixed-section rule is already approved and is not an open decision.

## 5. Core section screens

Plan each screen separately:
- Attendance / Active Season
- Entries
- Parties
- More

For each, define purpose, key workflows, information architecture, filters, actions, empty states and navigation relationships before visual polish.

## 6. Shared design system and customization

Discuss and lock:
- Shared widgets and component library.
- Reusable form fields, validation, selectors and multi-select controls.
- Custom fields: supported field types, scope, validation, visibility and data compatibility.
- Typography: font family, size scale, weights and text hierarchy.
- Theme: light/dark/system modes, color palettes and user theme controls.
- Layout customization for fields, icons, cards and widgets.
- Accessibility, localization and responsive rules.

Avoid implementing a generic drag-and-drop/customization engine until the actual supported customization requirements are approved.

## 7. Subscription and entitlement clarification

Owner-confirmed limits:
- Free Plan: maximum 2 Farms / Sites.
- Free Plan: maximum 5 Active Seasons.
- Completed / historical Seasons: unlimited.
- Paid subscriptions: no numerical Active Season limit.

Still unresolved:
- Multi-Site functionality was also specified as paid-only, while Free Plan allows up to two Farms / Sites. Clarify whether Free users may switch between both allowed Sites or whether multi-Site access/switching remains paid-only.
- Paid Site limits, if any, depend on subscription tier and have not yet been specified.
- Exact upgrade-screen triggers and messaging for each entitlement boundary.

## 8. Stage 2 outputs

Expected planning artifacts:
- Main Screen and navigation specification.
- Dashboard specification and widget catalogue.
- Attendance / Active Season screen specification.
- Entries screen specification.
- Parties screen specification.
- More screen/module catalogue specification.
- Shared widgets and form component specification.
- Custom fields and customization architecture decision.
- Typography, theme and layout customization specification.
- Updated decision log and Stage 2 implementation sequence.

## 9. Explicit non-goals

- No Stage 2 UI implementation during planning.
- No assumed final navigation editor design.
- No assumed list of all available navigation destinations beyond confirmed requirements.
- No assumed drag-and-drop behavior or arbitrary custom widget engine.
- No changes to Stage 1 authentication, Workspace Setup or data ownership decisions without a new owner-approved ADR.
