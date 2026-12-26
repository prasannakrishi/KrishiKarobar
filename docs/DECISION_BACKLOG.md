# Stage 2 — Main Screen and Experience Decision Backlog

**Status:** Active planning; core navigation structure and Home Dashboard decisions are owner-confirmed.  
**Source baseline:** Stage 1 ADR-021 and ONBOARDING_AND_LOCAL_ACCOUNT_SPEC.md.

## 1. Confirmed constraints inherited from Stage 1

- The first destination after successful onboarding is Main Screen with Dashboard (Home) selected.
- Main Navigation contains five slots.
- Home / Dashboard is fixed in Page 1.
- More is fixed in Page 5.
- Pages 2, 3 and 4 are configurable by the user through Settings.
- Navigation preferences are persisted locally.
- Stage 1 domain model remains Workspace → Site → Season / Production Cycle.

## 2. Owner-confirmed Stage 2 decisions

Detailed requirements are recorded in:
- [HOME_DASHBOARD_SPEC.md](HOME_DASHBOARD_SPEC.md)
- [HAMBURGER_DRAWER_AND_APP_BAR_SPEC.md](HAMBURGER_DRAWER_AND_APP_BAR_SPEC.md)

### Shared shell and app bar
- All five primary pages use the same shared app shell.
- Hamburger access and the same notification icon appear on all five pages.
- Other right-side app-bar action icons may differ by page.
- Home app bar shows selected Site / Farm Location as title and its Active Season / Production Cycle as subtitle, with a Site-scoped Season dropdown.
- Pages 2–5 show their own page name instead of the Home Site / Season selector.

### Main Navigation
- Exactly five slots: Page 1 = fixed Home; Page 5 = fixed More.
- Default Page 2 = Activities.
- Default Page 3 = Entries.
- Default Page 4 = Parties.
- Settings allows the user to change the functions assigned to Pages 2, 3 and 4.
- Confirmed independent function choices: Activities, Attendance, Reporting, Entries, Sites / Farms and Parties.
- Attendance and Reporting are standalone functions, not nested inside Activities.
- Home and More cannot be replaced.
- Duplicate-assignment policy and exact navigation editor interaction remain open.

### Home Dashboard
- Dashboard order: All Seasons Summary, configurable Quick Actions, Active Crops, Your Farms.
- All Seasons Summary covers the current Fiscal Year from its start through the current date, across all Seasons.
- Quick Actions are independent from Main Navigation. Users can add, remove and drag-reorder shortcuts, then Save or Reset the arrangement.
- A function may appear both in Main Navigation and Quick Actions.
- Active Crop rows show crop name, start date, Site name, status, age, sales and expense; selecting a row opens its Season / Production Cycle detail.
- Farm rows show name, Owned / Contract type, area, income and expense. Selecting a Farm opens its editable Farm Form.
- Farm Form contains separate Crops and Expenses tabs.
- Free Plan allows up to 2 Farms / Sites and up to 5 Active Seasons.
- Completed / historical Seasons are unlimited and do not count against the Free active-season limit.
- Paid subscriptions have no numerical Active Season limit.

## 3. Remaining Home Dashboard decisions

- First-use empty states for summary, Quick Actions, Active Crops and Your Farms.
- Exact financial calculation rules and presentation for profit and wages payable.
- Quick Action full catalogue, default shortcut list and maximum visible count.
- Active Crop filtering and treatment of paused or temporarily inactive production cycles.
- Farm Form field specification, validation, and exact summary placement.
- Loading, offline, error and responsive states.

## 4. Navigation decisions still required

Confirmed:
- Home fixed at Page 1.
- More fixed at Page 5.
- Pages 2–4 are configurable through Settings.
- Defaults: Activities, Entries, Parties.
- Available confirmed function choices: Activities, Attendance, Reporting, Entries, Sites / Farms, Parties.
- Quick Actions are separately configurable and do not alter Main Navigation.

Still open:
- Whether duplicate function assignments are allowed across Pages 2–4.
- Exact Settings editor interaction, save behavior and reset-to-default behavior.
- Whether users can reorder the three configurable slots, or only replace the function assigned to each fixed slot.
- Behavior when a selected function is unavailable or not yet implemented.
- More page's role as access to remaining modules.
- Responsive navigation behavior across phone, tablet and web.

## 5. Core function screens

Plan each function separately:
- Activities
- Attendance
- Entries
- Parties
- Reporting
- Sites / Farms
- More

For each, define purpose, key workflows, information architecture, filters, actions, empty states and navigation relationships before visual polish.

## 6. Hamburger Drawer and Quick Links

- Drawer remains a shared Quick Links surface available from all five pages.
- It does not replace the five-slot Main Navigation.
- Drawer grouping and destinations are specified in [HAMBURGER_DRAWER_AND_APP_BAR_SPEC.md](HAMBURGER_DRAWER_AND_APP_BAR_SPEC.md).
- Confirm exact relationship between drawer destinations and subscription entitlements.
- Define responsive drawer behavior and selection highlighting.

## 7. Shared design system and customization

Discuss and lock:
- Shared widgets and component library; see [COMMON_UI_FOUNDATION_SPEC.md](COMMON_UI_FOUNDATION_SPEC.md).
- Reusable form fields, validation, selectors and multi-select controls.
- Common popup presentation modes: center dialog, bottom-to-top modal bottom sheet and expandable/full-height bottom sheet.
- Shared page templates, app bar/navigation components and a single `lib/common/common.dart` public import barrel.
- Common Select Contact page: device contacts permission, searchable contacts, phone-number choice, selected-contact return to the calling form, and Call action that opens the native dialer.
- Custom fields: supported field types, scope, validation, visibility and data compatibility.
- Typography: font family, size scale, weights and text hierarchy.
- Theme: light/dark/system modes, color palettes and user theme controls.
- Layout customization for fields, icons, cards and widgets.
- Accessibility, localization and responsive rules.

Avoid implementing a generic drag-and-drop/customization engine until the actual supported customization requirements are approved. Quick Actions drag-reordering is specifically approved; this does not authorize arbitrary drag-and-drop customization elsewhere.

## 8. Subscription and entitlement clarification

Owner-confirmed limits:
- Free Plan: maximum 2 Farms / Sites.
- Free Plan: maximum 5 Active Seasons.
- Completed / historical Seasons: unlimited.
- Paid subscriptions: no numerical Active Season limit.

Still unresolved:
- Multi-Site functionality was also specified as paid-only, while Free Plan allows up to two Farms / Sites. Clarify whether Free users may switch between both allowed Sites or whether multi-Site access/switching remains paid-only.
- Paid Site limits, if any, depend on subscription tier and have not yet been specified.
- Exact upgrade-screen triggers and messaging for each entitlement boundary.

## 9. Stage 2 outputs

Expected planning artifacts:
- Main Screen and navigation specification.
- Dashboard specification and widget catalogue.
- Activities screen specification.
- Attendance screen specification.
- Entries screen specification.
- Parties screen specification.
- Reporting screen specification.
- Sites / Farms screen specification.
- More screen/module catalogue specification.
- Shared widgets and form component specification, including the common Select Contact page and `common.dart` barrel.
- Custom fields and customization architecture decision.
- Typography, theme and layout customization specification.
- Updated decision log and Stage 2 implementation sequence.

## 10. Explicit non-goals

- No Stage 2 UI implementation during planning.
- No assumed final navigation editor visual design beyond the confirmed Settings-based function assignment.
- No assumed list of all available navigation destinations beyond confirmed requirements.
- No generic drag-and-drop/customization engine beyond the specifically approved Quick Actions reorder behavior.
- No changes to Stage 1 authentication, Workspace Setup or data ownership decisions without a new owner-approved ADR.
