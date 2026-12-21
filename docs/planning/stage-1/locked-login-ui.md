# KrishiKarobar — Stage 1 Branch Structure & Locked Login UI

**Status:** Approved / Locked  
**Stage:** 1  
**Planning document:** `planning/stage-1/locked-login-ui.md`

## 1. Standard branch structure — mandatory for every stage

Every development stage has exactly three dedicated branches:

1. `planning-stage-N` — original planning, requirements, architecture, and approved designs for that stage.
2. `implementation-stage-N` — implementation code for that stage.
3. `bugfix-stage-N` — follow-up planning created only when implementation/testing reveals defects or required corrections.

Replace N with the stage number. For Stage 1, the three branches are:
- `planning-stage-1`
- `implementation-stage-1`
- `bugfix-stage-1`

### Branch responsibilities and workflow

- Planning is always planning/documentation; it is not an implementation-code branch.
- Initial requirements and approved designs are recorded in `planning-stage-N` before implementation.
- Code is implemented and committed in `implementation-stage-N`.
- If implementation or QA testing reveals errors, first document and analyze those findings in `bugfix-stage-N`. This is a second planning cycle, specifically for post-implementation corrections.
- Once bug-fix planning is approved, the actual code corrections are made in `implementation-stage-N`, based on the relevant implementation commit. Do not put implementation code on `bugfix-stage-N`.
- Update the planning record with the fix status, verification evidence, and relevant commit references.
- Do not create extra per-stage branches for individual features or bug fixes unless the user explicitly approves a change to this structure.
- Never merge a planning-only branch into an implementation branch as though it contains application code. Keep branch purposes clear.
- Before creating or changing branches, inspect remote refs and local worktrees; preserve existing work and never overwrite an active worktree.

## 2. Stage 1 — Approved Login UI design

**Status:** Approved / Locked  
**Implementation target:** `implementation-stage-1`  
**Post-implementation bug-fix planning:** `bugfix-stage-1`

Use the approved Krishi Karobar login-screen reference: a full-screen agriculture background with a translucent glassmorphism login panel. Keep the existing app branding and visual identity.

### Asset rules
- Reuse the existing app logo/app-icon asset already present in the Flutter project.
- Reuse the existing agriculture/background image asset already present in the Flutter project.
- Locate the actual asset paths and verify their declarations in `pubspec.yaml`.
- Do not generate, download, duplicate, or substitute new logo or background assets.
- Prefer the existing in-app brand logo where available; inspect assets rather than assuming the launcher icon is suitable.

### Login screen contents
1. Existing Krishi Karobar logo and app name/tagline above the login panel.
2. Full-screen agriculture background image, visible behind the panel.
3. Translucent glass-style panel with sufficient contrast for readable controls.
4. Mobile Number input (retain the app's existing country-code/phone validation behavior).
5. PIN input with show/hide visibility control.
6. Primary Login button.
7. Signup action.
8. Forgot PIN action, connected to the existing supported flow if present; do not invent or silently change recovery/authentication behavior.

### Layout and behavior
- Preserve the approved green-and-white agricultural brand styling.
- Keep the background visible through the panel; use a restrained overlay/blur only as needed for legibility.
- Support small Android screens, larger phones, landscape where practical, and Chrome/web layouts.
- The panel must remain scrollable or adapt to available height; no RenderFlex overflow.
- Maintain accessible contrast, sensible touch targets, keyboard behavior, and safe-area insets.

## 3. Functional constraints
- This is a UI implementation, not an authentication redesign.
- Preserve existing login, PIN validation, signup, navigation, session, and backend logic.
- Reuse existing controllers, routes, validators, and state management.
- Do not modify unrelated database, routing, onboarding, or application architecture.
- Keep changes focused on the login view and only the directly required supporting UI files.

## 4. Post-implementation defects identified

These defects were reported during Stage 1 implementation/testing and belong to the post-implementation bug-fix planning cycle:

- GetX improper-use exception from an `Obx` in `lib/app/modules/login/views/login_view.dart` (reported around line 59): ensure each `Obx` builder directly reads the Rx value(s) it observes and avoid unnecessary/non-reactive Obx wrappers.
- RenderFlex vertical overflow in the login view's main Column (reported around line 18): use responsive constraints and scrolling/adaptive layout rather than fixed oversized content.

Record the reproduction steps, root cause, proposed correction, and acceptance criteria in `bugfix-stage-1` before implementing the fixes.

## 5. Implementation and verification instructions

### Planning stage
- Keep this approved design and initial scope on `planning-stage-1`.
- Record implementation-discovered defects and their corrective plan on `bugfix-stage-1`.
- Do not write application implementation code on either planning branch.

### Implementation stage
- Implement the approved design and the approved bug fixes on `implementation-stage-1`.
- Inspect current branch, working tree, remote refs, and worktrees before switching branches.
- Preserve all existing implementation commits and uncommitted changes.
- Do not reset, force-push, overwrite, or delete another active worktree.
- Use existing assets and preserve existing authentication behavior.
- Run `dart format`, `flutter analyze`, and relevant Flutter tests.
- Commit and push code changes to `implementation-stage-1`.
- Report baseline commit, commit SHA, changed files, and verification results.

## 6. Android Studio Gemini verification

Verify on Android and Chrome:
- Background and existing logo assets load correctly.
- Mobile Number and PIN fields accept input; PIN visibility toggle works.
- Login, Signup, and Forgot PIN actions navigate through the existing flows.
- Keyboard opening does not hide essential controls; screen can scroll/adapt.
- No GetX improper-use exception or RenderFlex overflow.
- Existing authentication behavior remains unchanged.
