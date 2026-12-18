# KrishiKarobar — Welcome, Local Account & First-Run Flow

**Status:** Owner-approved Stage 1 specification — locked 2026-12-18  
**Scope:** First launch through entry to the Main Screen. This specification supersedes conflicting historical no-login and onboarding-flow statements.

## 1. User journey

~~~text
Welcome → Login
  ├─ Existing local mobile number → Verify 6-digit PIN
  │    ├─ Setup incomplete → Resume Workspace Setup
  │    └─ Setup complete → Main Screen (Dashboard)
  └─ No matching local user → "No user found. Please create a new account for this number."
       → Create New Account → Signup
       → Create local account/session → Workspace Setup (Save or Skip)
       → Main Screen (Dashboard)
~~~

The first screen after successful onboarding is the Main Screen with Dashboard selected. Skipping Workspace Setup must not create a placeholder Workspace.

## 2. Welcome

- Show KrishiKarobar branding and English/Nepali language selection.
- Persist the selected language locally and apply it to Login, Signup, Workspace Setup and the rest of the app.
- Get Started opens Login.
- Welcome and local authentication work without internet.

## 3. Local Login

- Login identifier: mobile number; Nepal country code +977 is the default.
- Credential: 6-digit local PIN.
- Only one local user account is allowed per device.
- If the number matches the local account, verify its PIN.
- If it does not match, show: "No user found. Please create a new account for this number."
- Provide a Create New Account link to Signup.
- No SMS OTP, Firebase Auth or Supabase Auth is required for this local login.
- The mobile number is a local identifier, not proof of phone ownership.

## 4. Signup

### Individual
- Account Name
- Mobile Number (+977 default)
- Full Address
- 6-digit PIN
- Confirm PIN
- Terms & Privacy acceptance

### Organization
- Organization Name
- Organization Registration Number
- Mobile Number (+977 default)
- Full Address
- 6-digit PIN
- Confirm PIN
- Terms & Privacy acceptance

Account Type is Individual or Organization. Do not add a separate Full Name field in this form unless a future approved requirement needs it. Account Name / Organization Name is the primary account display name.

### PIN security
- Never store or log plaintext PIN.
- Store a salted verifier using a vetted password/PIN hashing algorithm and a cryptographically secure unique salt.
- Apply retry throttling and temporary lockout after repeated failures.
- Keep PIN values out of analytics, crash reports and diagnostic logs.
- PIN hashing is not whole-database encryption; database encryption is a separate control and must not be claimed unless implemented.

## 5. One local user and account replacement

- A device stores one local user account only.
- If a different number is entered at Login, do not create a second user; offer Signup for that number.
- If Signup starts while an old local account exists, show an explicit destructive replacement warning before proceeding.
- The warning identifies the existing mobile number and explains that replacing the account permanently deletes the old local account and all its local data, including Workspaces and business records.
- Offer Export Backup before replacement. Do not delete or replace anything until explicit confirmation.
- Cancel preserves the existing account and all data.
- Backup completion and account replacement are separate actions. Never imply a backup exists unless export completed successfully.

## 6. Session

- Successful PIN verification or Signup creates a local authenticated session.
- Keep the user logged in across app restarts until explicit Logout.
- Logout invalidates the local session and returns to Login.
- On startup, an active session routes to the next incomplete onboarding step or Dashboard.
- Do not require daily PIN entry or PIN entry on every app launch.

## 7. Local backup and recovery

Stage 1 supports protected local-device Export / Import. Cloud backup and continuous cloud synchronization are outside this local recovery scope.

- Export a protected/encrypted backup file to a user-accessible local device location.
- Protect the backup with a user-controlled backup password or recovery key; the 6-digit PIN must not be the sole backup encryption secret.
- Import validates integrity and compatibility before changing current local data.
- Restore supports setting a new 6-digit PIN where needed.
- Explain that a backup kept only on the same device may be lost with that device; copy the exported file to a separate safe location.
- A mobile number alone cannot recover the account or its data.
- Backup versioning and safe restore behavior must be defined and tested before release.

## 8. Optional Workspace Setup after Signup

Workspace Setup is one separate, skippable screen immediately after Signup.

Fields:
1. Workspace Name — auto-filled from Individual Account Name or Organization Name; editable.
2. Agricultural Categories — multi-select: Crop, Fruits, Vegetables, Fishery / Aquaculture, Livestock / Animal Husbandry, Dairy, Poultry, Goat / Sheep, Piggery, Nursery / Plantation, Beekeeping, Other.
3. Workspace Area — numeric value plus unit selector. Initial units: Bigha, Kattha, Dhur, Ropani, Aana, Paisa, Daam, Acre, Hectare, Square Meter.
4. Start Date — date crop/farm operation started; not account creation date or fiscal-year date.
5. Note — optional free text.

Actions:
- Save Workspace validates values, creates the Workspace locally and continues to Main Screen.
- Cancel exits without creating a Workspace and must not delete the newly created local account.
- Skip for now → continues to Main Screen without creating a blank/placeholder Workspace.
- A skipped user can create a Workspace later.
- Preserve the original area value and unit. Unit conversion is a future capability; do not silently convert or overwrite the entered value in Stage 1.
- This screen works offline.

## 9. Account, Workspace and domain boundaries

- Local User Account is the device-level authentication identity.
- Account Type (Individual / Organization) describes the account profile; it is not the Workspace itself.
- Workspace is a separate business/data container linked to the local account.
- A local account may exist without a Workspace.
- A Workspace can later contain multiple Sites/Locations and multiple Seasons / Production Cycles.
- Preserve the approved Workspace → Site → Season / Production Cycle domain model.
- Do not force Site, Season, crop details, financial settings or regional preferences into this first Workspace Setup screen.

## 10. Main Screen entry and navigation foundation

- After Signup and Workspace Save or Skip, and after Login for an already onboarded account, open Main Screen with Dashboard (Home) selected.
- Main Screen has five navigation sections.
- Default sections: Dashboard (Home), Attendance / Active Season, Entries, Parties, More.
- Dashboard is fixed and cannot be removed or replaced.
- The other four sections are user-customizable through Settings; selections/preferences persist locally.
- Detailed navigation editor UI, responsive layout, screen composition and Dashboard design are deferred to Stage 2. Stage 1 requires only the routing/navigation configuration foundation and correct Dashboard entry.

## 11. Acceptance criteria

- Welcome language persists and applies to all onboarding screens.
- Login, Signup, PIN verification, session persistence and Workspace Setup work offline.
- Existing number + correct PIN logs in; unknown number shows the required message.
- Replacement requires an explicit warning; cancellation preserves old data.
- Export/Import validates protected backups and does not silently overwrite data.
- Signup creates one local account and does not duplicate it on retry.
- Workspace Save creates one Workspace; Skip creates none; both continue to Dashboard.
- Workspace Name is prefilled and editable; categories are multi-select; area stores value and unit; Start Date means crop/farm start; Note is optional.
- Dashboard is always the first Main Screen destination; the other four sections can be configured and persisted.
- The session remains active across restarts until Logout.
