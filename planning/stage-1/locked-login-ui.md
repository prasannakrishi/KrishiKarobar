# Stage 1 — Locked Login UI Design

**Status:** Approved / Locked  
**Scope:** Stage 1 login screen UI and the associated login-layout bug fix  
**Implementation branch:** `bugfix/stage-1-login-ui`  
**Planning branch:** `planning-stage-1`

## Approved visual direction

Use the approved Krishi Karobar login-screen reference: a full-screen agriculture background with a translucent glassmorphism login panel. Keep the existing app branding and visual identity.

### Asset rules
- Reuse the existing app logo/app-icon asset already present in the Flutter project.
- Reuse the existing agriculture/background image asset already present in the Flutter project.
- Locate the actual asset paths and verify their declarations in `pubspec.yaml`.
- Do not generate, download, duplicate, or substitute new logo or background assets.
- Do not use the launcher icon if a suitable in-app logo asset already exists; inspect the available assets and select the correct existing brand asset.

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

## Functional constraints
- This is a UI implementation, not an authentication redesign.
- Preserve existing login, PIN validation, signup, navigation, session, and backend logic.
- Reuse existing controllers, routes, validators, and state management.
- Do not modify unrelated database, routing, onboarding, or application architecture.
- Keep changes focused on the login view and only the directly required supporting UI files.

## Reported Stage 1 defects to fix
- GetX improper-use exception from an `Obx` in `lib/app/modules/login/views/login_view.dart` (reported around line 59): ensure each `Obx` builder directly reads the Rx value(s) it observes and avoid unnecessary/non-reactive Obx wrappers.
- RenderFlex vertical overflow in the login view's main Column (reported around line 18): use responsive constraints and scrolling/adaptive layout rather than fixed oversized content.

## Implementation and verification
- Create a dedicated bug-fix branch from the latest `implementation-stage-1` HEAD: `bugfix/stage-1-login-ui`.
- Do not base the branch on `main` if that would omit Stage 1 implementation.
- Inspect the working tree and existing branch first. Preserve uncommitted work; do not overwrite or discard it. If the correct baseline cannot be established safely, stop and report the blocker.
- Implement the locked design using existing assets.
- Run `dart format`, `flutter analyze`, and relevant Flutter tests.
- Commit and push the bug-fix branch. Do not merge it into `implementation-stage-1` or `main`.
- Report the baseline commit, branch, commit SHA, changed files, and test/analyzer results.

## Android Studio Gemini verification
Verify on Android and Chrome:
- Background and existing logo assets load correctly.
- Mobile Number and PIN fields accept input; PIN visibility toggle works.
- Login, Signup, and Forgot PIN actions navigate through the existing flows.
- Keyboard opening does not hide essential controls; screen can scroll/adapt.
- No GetX improper-use exception or RenderFlex overflow.
- Existing authentication behavior remains unchanged.
