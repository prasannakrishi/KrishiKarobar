# Stage 2 — Main Screen and Experience Decision Backlog

**Status:** Open for owner discussion. No detailed UI decisions are locked yet.  
**Source baseline:** Stage 1 ADR-021 and ONBOARDING_AND_LOCAL_ACCOUNT_SPEC.md.

## 1. Confirmed constraints inherited from Stage 1

- The first destination after successful onboarding is Main Screen with Dashboard (Home) selected.
- Main Screen has five navigation sections.
- Default sections: Dashboard (Home), Attendance / Active Season, Entries, Parties, More.
- Dashboard is fixed and cannot be removed or replaced.
- The other four sections can be changed by the user through Settings.
- Navigation preferences are persisted locally.
- The detailed Main Screen design is intentionally deferred to Stage 2.

## 2. Main Screen and Dashboard

Discuss and lock:
- Overall screen composition and app-bar/header responsibilities.
- Dashboard information hierarchy and first-use empty state.
- Workspace and active Season context presentation.
- Dashboard widgets, summaries, quick actions and their ordering.
- Widget visibility, arrangement and responsive behavior.
- Loading, empty, offline and error states.

Do not assume a final widget list before owner review.

## 3. Five-section navigation

Discuss and lock:
- Navigation placement and responsive behavior across phone, tablet and web.
- How users select or replace the four configurable sections.
- Available section catalogue and rules for duplicate selections.
- Whether section ordering is configurable.
- Behavior when a selected section becomes unavailable or is not yet implemented.
- More section's role as access to remaining modules.
- Persistence, reset-to-default and migration behavior.

The Dashboard fixed-section rule is already approved and is not an open decision.

## 4. Core section screens

Plan each screen separately:
- Attendance / Active Season
- Entries
- Parties
- More

For each, define purpose, key workflows, information architecture, filters, actions, empty states and navigation relationships before visual polish.

## 5. Shared design system and customization

Discuss and lock:
- Shared widgets and component library.
- Reusable form fields, validation, selectors and multi-select controls.
- Custom fields: supported field types, scope, validation, visibility and data compatibility.
- Typography: font family, size scale, weights and text hierarchy.
- Theme: light/dark/system modes, color palettes and user theme controls.
- Layout customization for fields, icons, cards and widgets.
- Accessibility, localization and responsive rules.

Avoid implementing a generic drag-and-drop/customization engine until the actual supported customization requirements are approved.

## 6. Stage 2 outputs

Expected planning artifacts (final filenames may be adjusted during planning):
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

## 7. Explicit non-goals at branch initialization

- No Stage 2 UI implementation.
- No assumed Dashboard widget layout.
- No final navigation editor design.
- No assumed list of all available navigation destinations.
- No assumed drag-and-drop behavior or arbitrary custom widget engine.
- No changes to Stage 1 authentication, Workspace Setup or data ownership decisions without a new owner-approved ADR.
