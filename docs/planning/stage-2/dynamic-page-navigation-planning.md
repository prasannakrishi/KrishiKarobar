# Dynamic Page Navigation — Planning

**Project:** KrishiKarobar  
**Stage:** Stage 2  
**Status:** Planning  
**Related specification:** `docs/planning/stage-2/common-ui-design.md`  
**Related implementation guide:** `docs/development/page_template_guide.md`  
**Related audit:** `docs/planning/stage-2/common-ui-gap-analysis.md`

---

## 1. Purpose

Plan the remaining architecture work required to bring the reusable Common Page Template into full compliance with the locked Common UI Design.

The Page Template foundation is conditionally accepted. Normal Page presentations can be adopted by feature developers. Full approval remains pending until dynamic Main/Normal presentation resolution and the related navigation behavior are implemented and verified.

This document is a planning artifact only. It does not authorize implementation, source-code changes, commits, pushes, or merges.

## 2. Current verified position

The latest verification report records:

- Overall result: **PASS WITH GAPS**.
- The reusable page widgets, common exports, and developer guide are present.
- The report states that Main Page and Normal Page presentation requirements were verified, but also identifies the dynamic page-type resolution layer as the critical remaining gap.
- A More-popup facilitator for overflow actions is missing.
- The report records `flutter analyze` with zero errors and `dart format` successful.
- `flutter test` was not explicitly run as part of the audit; test status must not be represented as passed.

The audit report contains differing counts (approximately 82% overall and 24 of 27 / 89% in a later summary). Treat the qualitative verdict, **PASS WITH GAPS**, as authoritative until the requirement matrix is reconciled. Do not use either percentage as a release gate.

## 3. Locked behavior to preserve

### 3.1 Main Page

A destination registered in the active Main Bottom Navigation is presented as a Main Page when selected as a main destination.

Expected structure:

`Main AppBar + Feature Body + Main Bottom Navigation`

- Hamburger remains fixed at the far left and opens the existing drawer.
- The active destination title is left-aligned after the hamburger.
- Optional feature actions appear before the fixed notification action.
- Notification remains visible at the far right and cannot be displaced or removed by feature metadata.
- Main Page does not show a back arrow.
- Five navigation slots remain: Home fixed at slot 1, More fixed at slot 5, and slots 2–4 configurable.
- The title reflects the active main destination.

### 3.2 Normal Page

A destination that is not being presented as an active Main Navigation destination uses Normal Page presentation.

Expected structure:

`Normal AppBar + Feature Body`

- No Main Bottom Navigation.
- Back action remains fixed at the far left and returns to the actual previous route.
- Title follows the back action.
- Optional actions appear on the right.
- No empty action placeholders.
- Additional actions may be grouped into a More popup.
- Detail, add, and edit routes remain Normal Pages, even when their parent feature is assigned to a Main Navigation slot.

### 3.3 Dynamic classification

Main/Normal classification must be determined from active Main Navigation registration and the current destination context. It must not be permanently hardcoded at feature-module level.

The same feature may therefore have:
- A Main Page list/root destination when selected from an assigned main slot.
- A Normal Page presentation when opened as a secondary destination.
- Normal Page detail, add, and edit routes.

## 4. Planning objectives

### Objective A — Audit the existing navigation architecture

Inspect the actual implementation before proposing changes:

- GetX route definitions, route names, bindings, and middleware.
- Main navigation controller and active slot configuration.
- Five-slot bottom navigation implementation.
- Drawer navigation and destination selection behavior.
- Current `MainScreenView` and `PageContainer` responsibilities.
- Existing Scaffold/AppBar composition and page-host boundaries.
- Book/session context ownership and propagation.
- Existing tab state preservation or nested navigation behavior.

Record exact file paths, class names, and relevant methods. Distinguish existing behavior from assumptions.

### Objective B — Design centralized page-type resolution

Plan a single, explicit resolution responsibility in the existing navigation/page-host architecture.

The design must answer:

1. How is the active destination identified?
2. How is its registration in slots 1–5 determined?
3. How is a main-root destination distinguished from a secondary route belonging to the same feature?
4. How are detail/add/edit routes forced to Normal Page presentation?
5. What happens when a configurable slot assignment changes?
6. How does the drawer activate an already registered main destination?
7. How are duplicate root routes prevented?
8. How are tab state and active Book/session context preserved?

Prefer extending the existing GetX architecture. Do not introduce a parallel routing system or duplicate navigation state.

### Objective C — Define PageContainer and MainScreenView responsibilities

Inspect whether the current `MainScreenView` and `PageContainer` can own the centralized presentation decision.

The plan should define clear responsibilities, for example:

- Navigation controller: owns active main destination and slot registration.
- Page host/container: resolves the presentation for the current destination context.
- Main shell: composes Main AppBar, feature body, and bottom navigation.
- Normal shell: composes Normal AppBar and feature body.
- Feature page: supplies body content and page metadata; it does not create its own Scaffold, AppBar, or main Bottom Navigation.

These are planning targets, not permission to create these exact classes if equivalent responsibilities already exist.

### Objective D — Plan overflow action grouping

Define how Normal Page actions beyond the visible action capacity are grouped into a More popup.

Requirements:
- Notification remains the final fixed Main AppBar action on Main Pages.
- Normal Page back action remains fixed at the far left.
- Overflow grouping must not reorder or hide required fixed system actions.
- The API should be simple for feature developers.
- Avoid adding a More popup abstraction if the existing common action/menu pattern already provides the required behavior.

### Objective E — Reconcile reusable state-handler API gaps

Review the reported inconsistencies in `UPageStateHandler`:

- Fixed `SafeArea(top: true, bottom: false)` behavior compared with `UPage.safeArea`.
- Keyboard inset behavior compared with `UPage.keyboardPadding`.

Determine whether configurability is genuinely required by the locked design and whether the state handler should share implementation with `UPage`. Propose the smallest consistent change. Do not expand the public API without a demonstrated use case.

### Objective F — Documentation improvements

Plan updates to the existing developer guide:
- Add a Main Page usage example.
- Explain that Main/Normal presentation is resolved centrally from active navigation registration.
- Explain that feature body widgets must not create their own Scaffold, AppBar, or Bottom Navigation.
- Document how to declare optional page metadata and actions.
- Document how overflow actions are grouped once the final API is decided.

Do not copy speculative API examples into documentation before implementation is approved and signatures are confirmed.

## 5. Required navigation scenarios

The implementation plan must cover each scenario below.

| ID | Scenario | Expected behavior |
|---|---|---|
| NAV-01 | Select Home | Show Main Page shell with Home active |
| NAV-02 | Select a feature assigned to slot 2, 3, or 4 | Show that feature as Main Page |
| NAV-03 | Open an unassigned feature from drawer | Show Normal Page |
| NAV-04 | Open a drawer destination already assigned to a main slot | Activate its existing main tab; do not push a duplicate root |
| NAV-05 | Open a detail page from a Main Page list | Show Normal Page without main bottom navigation |
| NAV-06 | Open Add/Edit from a feature list | Show Normal Page |
| NAV-07 | Back from Edit to Details | Restore Details and its route arguments |
| NAV-08 | Back from Details to list | Restore the originating list and context |
| NAV-09 | Reassign one of slots 2–4 | Update registration and presentation consistently |
| NAV-10 | Switch between main tabs | Do not create duplicate root routes |
| NAV-11 | Return to a previously selected tab | Preserve tab state where practical |
| NAV-12 | Switch active Book/session | Keep navigation and displayed data aligned with the active context |
| NAV-13 | Open a secondary route for a feature that is also a main tab | Keep it as Normal Page |
| NAV-14 | Use a Normal Page with many actions | Group overflow actions without affecting fixed back behavior |

## 6. Testing strategy

The implementation plan must include:

### Unit tests
- Destination registration lookup.
- Main vs Normal resolution.
- Main-slot reassignment.
- Secondary-route classification.
- Detail/add/edit route classification.

### Widget tests
- Main shell AppBar ordering.
- Fixed notification position.
- Normal shell back/title/action ordering.
- Main bottom navigation visibility only for Main Page.
- Overflow menu behavior.
- Light/dark theme and small-screen title overflow.

### Navigation/integration tests
- Drawer selection activates an existing main tab.
- No duplicate main root route is created.
- Detail → Edit → Back restores expected route sequence.
- Tab switching preserves state where practical.
- Book/session context is preserved.
- Reassignment of slots 2–4 updates the active destination correctly.

### Static checks
Run and record:
```bash
flutter analyze
dart format --output=none --set-exit-if-changed <changed Dart paths>
flutter test
```

Report actual command results. Do not infer that tests passed from analyzer output.

## 7. Risks and safeguards

| Risk | Safeguard |
|---|---|
| Duplicate navigation state between controller and page host | Keep one source of truth for active main destination registration |
| Feature-name hardcoding | Resolve by destination identity/registration, not feature labels |
| Main and secondary routes confused | Carry explicit route/destination context |
| Drawer creates duplicate roots | Activate registered tab rather than pushing another root |
| Book/session leakage across tabs | Preserve and test active context boundaries |
| Broad refactor of working widgets | Make the smallest change at the correct architecture layer |
| Public API complexity | Add only configuration required by locked behavior |
| Incomplete verification | Test runtime navigation scenarios, not only static widget structure |

## 8. Proposed implementation sequence

1. Complete navigation architecture inventory and record current behavior.
2. Map current classes to the responsibilities in this plan.
3. Approve the dynamic page-resolution design.
4. Implement centralized destination classification and PageContainer integration.
5. Implement drawer-to-main-tab activation and duplicate-root prevention.
6. Verify back-stack, tab-state, and Book/session behavior.
7. Add overflow action grouping in the correct shared UI layer.
8. Harmonize state-handler SafeArea/keyboard behavior if confirmed necessary.
9. Update the developer guide with verified API examples.
10. Run unit, widget, integration, analyzer, and formatting checks.
11. Produce a final requirement-by-requirement compliance report.

Each step must be verified before moving to the next stage.

## 9. Git and approval constraints

- Keep `main` as production and `dev` as integration.
- Perform planning and implementation on the appropriate Stage 2 branches derived from the latest approved `dev`.
- Do not push to shared `dev` or merge into it without explicit user approval.
- Do not merge into `main` unless explicitly requested.
- Do not modify the existing locked Common UI Design specification as part of this follow-up.
- This document records a follow-up plan; it does not authorize implementation or merging.

## 10. Approval gate

Before implementation begins, present:
- Navigation architecture inventory.
- Confirmed versus unverified gaps.
- Proposed resolution design.
- Files/classes expected to change.
- Test plan and regression risks.

Wait for explicit approval before implementing the navigation integration.
