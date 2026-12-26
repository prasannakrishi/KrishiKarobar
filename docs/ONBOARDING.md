# Welcome, Local Account and Workspace Setup

**Status:** Owner-approved Stage 1 baseline — locked 2026-12-18.

## First-run flow
Welcome (language selector; persist selected language) → Get Started → Login. Login verifies the local account. If the mobile number is not registered on this device, offer Signup. Successful login/signup keeps the session active across app restarts until explicit Logout.

## Login UI
Use the approved KrishiKarobar logo and existing agriculture/background asset already in the Flutter project. Verify real asset paths and pubspec declarations; do not generate/download/substitute another logo or background. Use a full-screen agricultural background with a restrained translucent green/white glass panel, readable controls and the existing brand identity. Include Mobile Number, PIN with show/hide, Login, Signup and Forgot PIN actions. Forgot PIN must connect only to an approved recovery flow; do not invent insecure recovery behavior. Layout must adapt/scroll on small screens, landscape and web, with keyboard-safe insets, SafeArea, accessible contrast and touch targets.

## Login
- Mobile number with Nepal +977 default and six-digit PIN.
- A number without SMS/other verification is a local identifier only; do not treat it as proof of ownership.
- Mobile local auth is separate from Supabase/cloud authentication and requires no network.

## Signup
- Account type: Individual or Organization.
- Individual: Account Name, mobile, full address, PIN and confirmation.
- Organization: Organization Name, registration number, mobile, full address, PIN and confirmation.
- Terms and Privacy acceptance required.
- PIN is salted/hashed. It is not whole-database or backup encryption.
- One local login account per device. Replacing it requires a clear warning identifying the old account and explaining permanent local-data deletion; offer export first. Cancel preserves existing data.

## Optional Workspace Setup
One optional screen after signup. Workspace name is prefilled from Account Name/Organization Name and editable. Agricultural categories are multi-select. Area stores entered value and unit without silent conversion. Start Date means farm/business operation start, not account creation or fiscal-year start. Note is optional. Save creates Workspace transactionally/idempotently. Skip creates no placeholder Workspace and proceeds to Home; the user may create one later. Cancel exits setup without deleting the account.

## Backup and web
- Local Export/Import is the Stage 1 recovery path. Protect backups with a user-controlled password/recovery key; six-digit PIN alone is insufficient.
- Web login/signup is online-only and separate from mobile offline authentication. Web account creation must not silently alter mobile local-account behavior. A previous web-auth implementation report described local web auth/Drift WASM compilation, but it is a historical claim, not current verification; see ROADMAP.md.

## Superseded setup material
The older multi-step Nepal-first wizard (province cascade, activity-driven farm configuration, payment methods, etc.) was superseded for the Stage 1 first-run flow by ADR-021. Do not reintroduce those fields into the optional Workspace Setup unless separately approved.
