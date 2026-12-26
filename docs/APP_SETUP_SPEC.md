# KrishiKarobar — Workspace Setup Specification

**Status:** Owner-approved Stage 1 specification — locked 2026-12-18  
**Canonical flow:** See ONBOARDING_AND_LOCAL_ACCOUNT_SPEC.md.

## 1. Purpose

This document defines only the optional Workspace Setup screen shown immediately after a new local account is created. Welcome, Login, Signup, PIN security, session, account replacement and backup/recovery are specified in the canonical onboarding document.

## 2. Screen behavior

- Signup success creates the local account and session, then opens Workspace Setup.
- Workspace Setup is one optional screen in Stage 1.
- Save Workspace creates the Workspace and routes to Main Screen / Dashboard.
- Cancel exits without creating a Workspace; it must not delete the newly created local account.
- Skip for now → routes to Main Screen / Dashboard without creating a blank Workspace.
- A skipped user can create a Workspace later.
- The screen works fully offline.

## 3. Fields

### Workspace Name
Required when saving. Auto-fill from the Signup Account Name (Individual) or Organization Name (Organization). Editable.

### Agricultural Categories
Multi-select options:
- Crop
- Fruits
- Vegetables
- Fishery / Aquaculture
- Livestock / Animal Husbandry
- Dairy
- Poultry
- Goat / Sheep
- Piggery
- Nursery / Plantation
- Beekeeping
- Other

At least one category is required when saving. Catalogue IDs must be stable and independent of translated display labels.

### Workspace Area
Optional numeric value and unit selector. Initial supported units: Bigha, Kattha, Dhur, Ropani, Aana, Paisa, Daam, Acre, Hectare and Square Meter. Store the original value and unit code. Do not silently convert the entered value. Unit conversion is deferred to a later stage.

### Start Date
Optional date representing when the crop/farm operation started. It is not the account creation date or a fiscal-year start date.

### Note
Optional free-text description.

## 4. Domain and persistence

- A local account may exist without any Workspace.
- Workspace is a separate business/data container linked to the local account.
- Do not create an empty Workspace when the user skips.
- Keep Workspace identity separate from Account Type (Individual / Organization).
- Preserve Workspace → Site → Season / Production Cycle.
- Save must be transactional and idempotent; retries must not create duplicate Workspaces.
- Store selected category IDs and area value/unit locally.
- No cloud authentication, internet or subscription activation is required.

## 5. Main Screen destination

After Save or Skip, navigate to Main Screen with Dashboard (Home) selected. The five-section navigation foundation and customization rules are specified in ONBOARDING_AND_LOCAL_ACCOUNT_SPEC.md. Detailed Main Screen visual design is deferred to Stage 2.

## 6. Acceptance criteria

- Account display name prefills Workspace Name and can be edited.
- All categories are selectable together.
- Workspace Area preserves the entered value and unit.
- Start Date represents crop/farm start.
- Note is optional.
- Save creates one Workspace and opens Dashboard.
- Cancel creates no Workspace and preserves the local account.
- Skip creates no placeholder Workspace and opens Dashboard.
- A user can create a Workspace later.
- All behavior works offline and is localized in English and Nepali.
