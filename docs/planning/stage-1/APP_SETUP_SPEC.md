<!-- Migrated and adapted for KrishiKarobar Stage 1 planning. Source authority: approved planning baseline. -->
# KrishiKarobar App Setup Specification

**Status:** Approved / architecture locked  
**Decision date:** 2026-12-16  
**Scope:** Current local-first application setup after signup

## 1. Purpose

Provide a guided, resumable, offline-first onboarding flow that creates a configured KrishiKarobar workspace for either a Personal Farm or an Organization. Signup information is reused; the setup wizard must not ask users to enter the same profile information again.

## 2. Approved screen sequence

1. **Welcome** — explain setup and start the wizard.
2. **Workspace Type** — select Personal Farm or Organization.
3. **Agricultural Activity Selection** — show activity types grouped into categories; allow multi-select across categories. Signup-captured profile data is reused in the background and is not a separate setup screen.
4. **Farm Configuration** — render the relevant configuration fields based on the activities selected in the previous step.
5. **Financial Configuration** — currency, optional fiscal-year start/end, and accepted payment methods.
6. **Regional Preferences** — language and regional date/time preferences.
7. **Review & Confirmation** — review and edit each configured section.
8. **Setup Complete** — initialize/open the local workspace and navigate to Dashboard.

The screen sequence may use a shared stepper/layout, but the distinction between activity selection and activity-driven configuration must remain explicit.

## 3. Workspace types

- `personal_farm`
- `organization`

Both types use the same setup engine and shared widgets. Type-specific fields/sections are configuration-driven. The user may create additional workspaces later through the same reusable setup/configuration engine.

## 4. Signup data reuse

Do not repeat fields already collected by signup, including owner/user name, mobile number, organization name, organization registration number, and any address/profile fields already captured there. Reuse the canonical signup profile/workspace data. Do not create duplicate fields or competing copies in setup.

## 5. Nepal-only address configuration

- Country is always Nepal (`countryCode = NP`); do not show a country selector in the current local setup.
- Address hierarchy: Province → District → Municipality/Rural Municipality → Ward.
- Local address/tole/street and ward may be optional where appropriate.
- Use stable reference IDs/codes for administrative divisions where available.
- Address catalogues must be bundled/local and work offline.
- Do not add support for other countries to this local setup.

## 6. Agricultural activity selection

Present activity types in localized categories with multi-select support. Initial category catalogue:

- **Crop Production:** cereal crops, pulses/legumes, oilseeds, vegetables, fruits, spices/plantation, cash crops, seed production.
- **Livestock & Animal Husbandry:** cattle, buffalo, goat, sheep, pig, rabbit.
- **Dairy & Poultry:** dairy, milk collection, poultry, broiler, layer, duck.
- **Aquaculture:** fish, prawn, integrated aquaculture.
- **Horticulture & Nursery:** plant nursery, floriculture, mushroom, beekeeping, landscape/gardening.
- **Agricultural Services:** farm machinery services, land preparation, irrigation, harvesting, transportation, agro-processing, agricultural trading.
- **Other:** user-defined/other activity, with a description where selected.

Catalogue IDs must be stable and independent of translated display labels. The catalogue should be versioned and extensible without rewriting the wizard. At least one activity is required for a farm workspace; if product policy later allows non-farm organizations, that rule must be explicitly revised.

## 7. Activity-driven farm configuration

The next step dynamically displays the configuration sections relevant to selected activities. Keep activity definitions separate from form rendering. Shared farm configuration can include:

- Farm/site display name or label where needed (do not duplicate signup organization name).
- Nepal address/location details not already captured by signup.
- Total farm area as a numeric value plus a unit selected on that entry.
- Optional number of farm locations and fields/plots, if useful for local organization.
- Activity-specific fields, such as crop/variety context, livestock type, dairy operation, poultry type, aquaculture type, nursery type, or service type.

Do not assume every selected activity needs every field. Each activity schema defines its own required/optional fields and validation. Fields already captured in signup are excluded.

### Measurement rules

- Do not require a global land, weight, or volume unit preference.
- Each measurement entry includes its own value and unit selector.
- Preserve the original entered value and unit code. A normalized conversion value may be stored for calculations, but must not replace the original.
- Unit catalogues should support Nepal-relevant units (for example Bigha, Kattha, Ropani, Aana, Paisa, Daam, Dhur, Acre, Hectare, square metre) and be extensible. Do not assume all units apply to every measurement dimension.

## 8. Financial configuration

- **Currency:** selectable; default is Nepalese Rupee (`NPR`). Nepal-only country configuration does not mean currency must be locked.
- **Fiscal year:** optional. If enabled, collect both start and end dates and validate the range. Do not force a fiscal year when the user does not need one.
- **Payment methods:** multi-select. Initial choices may include Cash, Bank Transfer, Cheque, Mobile Banking, Digital Wallet, QR Payment, and Other.
- Do not include a financial-tracking-mode field.
- Do not include tax-tracking configuration.
- Store currency as an ISO currency code. Do not silently convert historical transactions if the workspace currency is later changed.

## 9. Regional preferences

- Language is selectable from supported app languages.
- Initial date and time presentation defaults to Nepali conventions.
- Time zone defaults to `Asia/Kathmandu`.
- Number formatting follows the selected language automatically. Do not show a separate number-format field.
- Date/time and number formatting are presentation preferences; preserve canonical timestamps and numeric values in storage.

## 10. Explicitly excluded from current local setup

Do not implement or display these in the current local onboarding:

- Google Maps integration.
- GPS location capture.
- Polygon field/plot marking or map-based area calculation.
- Employee count or employee-category/headcount breakdown.

These are deferred to a future online/subscription-enabled Organization setup. This deferral does **not** remove separately planned worker records, attendance, or workforce-management modules from the product. Future availability and subscription tier are not yet approved; do not hardcode entitlement assumptions.

## 11. Offline persistence and completion

- Setup must work without internet or cloud authentication.
- Save draft/progress locally after each step.
- Store current step, completed step IDs, selected workspace type, draft values, and setup schema version.
- Resume the last incomplete step after app restart.
- Final workspace creation and setup completion must be transactional and idempotent.
- Do not create duplicate workspaces if the completion operation is retried.
- Keep local data as the source of truth. Paid cloud sync may later synchronize eligible configuration through the existing sync architecture.

## 12. Architecture and reusable components

Use feature-first Clean Architecture and existing project-approved Flutter/GetX/Drift boundaries:

- `app_setup/presentation`: screens, controllers, stepper, reusable form composition.
- `app_setup/domain`: setup entities, validation rules, repository contracts, use cases.
- `app_setup/data`: local data source, DTOs, mappers, repository implementations, versioned activity/address/unit catalogues.
- Shared widget library: text/number field, searchable select, multi-select, cascading Nepal address selector, measurement-with-unit field, optional date-range control, review card, and wizard navigation.

Controllers orchestrate UI state and use cases only. Widgets do not contain business rules or database access. Activity-driven forms must be schema/configuration-driven rather than a large set of hardcoded conditional branches.

## 13. Acceptance criteria

- Personal Farm and Organization setup both complete successfully.
- Signup-captured fields are not duplicated.
- Country is fixed to Nepal and Nepal address selection works offline.
- Activity categories support multi-select.
- The following farm-configuration step changes according to selected activities.
- Total area and every other measurement retain their own unit.
- Currency is selectable and defaults to NPR.
- Fiscal-year dates are optional and validated when enabled.
- Payment methods support multi-select.
- Financial tracking mode and tax tracking are absent.
- Date/time defaults are Nepali; number format follows selected language without a separate field.
- Google Maps/GPS/polygon marking and employee/headcount configuration are absent from the current local wizard.
- Setup progress survives app restart and can be resumed offline.
- Completion is idempotent and opens the existing workspace without duplication.
- Android and Web layouts remain responsive and localized.

## 14. Change control

This document is the authoritative source for current local App Setup. Update it together with `docs/DECISIONS.md` whenever an approved setup decision changes. Other documents should link here rather than copy a conflicting alternative specification.