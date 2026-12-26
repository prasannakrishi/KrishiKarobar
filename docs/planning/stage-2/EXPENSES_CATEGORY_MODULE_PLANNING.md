# Expenses Category Module Planning

**Project:** KrishiKarobar  
**Stage:** Stage 2  
**Status:** Planning Draft  
**Reference:** `CROP_MASTER_MODULE_PLANNING.md`

## 1. Purpose

The Expenses Category module manages the workspace-wide master catalogue of expense categories. Categories are shared across every Site/Farm in the Workspace. This is master data; an expense record is created only when the user completes and saves the Expense Entry form.

## 2. Scope

- One shared category catalogue for the Workspace; not Site-specific.
- Supports preloaded and user-created categories.
- Preloaded categories are editable; being preloaded is not a permission lock.
- Supports both predefined icons and optional custom images.
- Is a secondary/master-data page, not a new main navigation slot.
- No Parent Category/Subcategory hierarchy is defined.

## 3. Category Fields

| Field | Requirement |
|---|---|
| Category Name | Required; case-insensitive unique within Workspace |
| Description | Optional |
| Icon Identifier | Predefined/default icon |
| Image Path | Optional app-managed local image |
| Is Preloaded | Seed provenance only |
| Is Archived | Active/archive state |
| Created At / Updated At | Automatic |
| Sync Metadata | Reserved for future sync architecture |

Trim leading/trailing whitespace before validation. Names differing only by case are duplicates.

## 4. Preloaded Categories

Proposed initial seed catalogue (names and coverage remain reviewable):

| Planning area (not a data hierarchy) | Proposed categories |
|---|---|
| Crop & Field Inputs | Seeds, Seedlings, Fertilizer, Organic Manure, Pesticides, Herbicides, Fungicides, Plant Growth Regulators |
| Land & Preparation | Land Preparation, Ploughing, Tractor Rental, Land Rent |
| Crop Operations | Sowing/Planting, Weeding, Pruning, Crop Maintenance, Harvesting |
| Labour | Daily Wages, Staff Salary, Planting Labour, Harvesting Labour |
| Irrigation & Utilities | Irrigation, Water, Electricity, Fuel |
| Equipment & Machinery | Tools, Equipment Purchase, Machinery Rental, Repair & Maintenance |
| Transport & Handling | Transportation, Loading & Unloading, Packaging, Storage |
| Livestock | Animal Purchase, Animal Feed, Veterinary Services, Animal Medicines |
| Dairy & Poultry | Dairy Supplies, Poultry Feed, Poultry Medicines |
| Fishery | Fish Feed, Fishery Medicines, Pond Maintenance |
| Infrastructure | Farm Construction, Fencing, Shed Maintenance |
| Business & Administration | Office Expenses, Communication, Internet, Marketing, Insurance, Bank Charges |
| Other | Taxes & Fees, Miscellaneous Expenses |

The table's planning areas are only for reviewing seed coverage. They are not Parent Categories, database fields, or list groupings.

### Seed rules

- Seeding is idempotent and migration-safe.
- Reopening/upgrading must not duplicate categories, overwrite user edits, or restore user-deleted/archived seed records.
- Use a versioned seed marker or equivalent.
- `Is Preloaded` records provenance only; it does not prevent editing or permitted deletion.

## 5. Category List

### App bar
- Back arrow.
- Title: **Expenses Categories**.
- Add (+).

### Search
Search Category Name and Description, case-insensitively.

### Row
- Show Image when available; otherwise show the selected/default Icon.
- Category Name.
- Description when available.
- Three-dot menu.

Show active categories in the normal list. Archived categories are excluded from normal selection for new expenses.

Provide loading, empty, no-results, and populated states.

**Proposed presentation:** a single flat list. Do not add grouping because there is no separate parent category. Confirm flat-list presentation during planning review.

## 6. Three-dot Menu

Each category row has:
1. **Add Season**
2. **Edit Category**
3. **Archive Category**

### 6.1 Add Season — add an expense to an existing Season

1. User selects **Add Season** from a category's three-dot menu.
2. Show the user's available existing Seasons.
3. User selects the target Season.
4. Open the Expense Entry form in the context of that Season.
5. Automatically preselect the category from which the action was launched.
6. User enters the remaining expense details and saves.
7. Create an Expense Record linked to both the selected Season and the selected Expense Category.

Rules:
- **Add Season does not create a new Season.** It starts adding an expense record to an existing selected Season.
- Preserve selected Season and category context throughout the form.
- No record is created until the Expense Entry form is saved successfully.
- Cancelling creates no record.
- If there is no eligible Season, show an appropriate empty state; do not fabricate a Season or dummy record.
- This is an integration contract with the Season and Expense Entry modules. If those modules are not yet available, show a not-yet-connected state rather than fake data.

### 6.2 Edit Category
Open the shared Add/Edit form with existing values prefilled. Saving must preserve the stable category ID so existing expense records remain linked.

### 6.3 Archive Category
Ask for confirmation. Archived categories are excluded from new expense selection, while historical expense records retain their category reference and display. Archiving must not delete historical records.

## 7. Add/Edit Form

Use one form for Add and Edit.

### Image selector
- At the top, centered.
- When empty, show **only a camera icon**.
- Tapping opens Camera/Gallery choices.
- Show preview after selection.
- Cancelling the picker leaves the current value unchanged.
- Edit mode displays the existing image, if any.

### Icon
- Allow selection from predefined icons.
- If an image exists, display the image.
- If no image exists, display the selected/default icon.

### Fields and actions
- Category Name — required.
- Description — optional multiline.
- Icon selector.
- Optional Image.
- Cancel and Save Category.

Validate required name and case-insensitive uniqueness. Confirm before discarding unsaved changes. On successful local save, refresh the list and return to it. Show clear validation errors; do not close before persistence succeeds.

## 8. Image Storage

- Capture from Camera or select from Gallery.
- Copy the selected image to app-managed local storage.
- Persist a stable local path/reference, never a temporary picker-cache path.
- Handle image replacement/removal and clean up unreferenced files safely.
- Keep an abstraction that can support future remote storage; remote storage is out of scope now.

## 9. Archive and Delete Rules

- Preloaded and user-created categories follow the same lifecycle rules.
- A category referenced by an Expense Record must not be hard-deleted.
- Archive is the normal way to stop using a category while preserving history.
- A category with no Expense Record references may be eligible for permanent deletion after confirmation (proposed; confirm during planning review).
- Do not silently reassign historical expense records.
- Seed reruns must respect user deletion and archive decisions.

## 10. Database and Architecture

Use Drift/SQLite as the local source of truth. Suggested table: `expense_categories`.

Suggested columns:
- `id` — stable primary key.
- `name` — required.
- `normalized_name` or equivalent case-insensitive unique constraint.
- `description` — nullable.
- `icon_identifier` — nullable/defaulted.
- `image_path` — nullable.
- `is_preloaded`.
- `is_archived`.
- `created_at`, `updated_at`.
- Common synchronization metadata required by the application architecture.

Rules:
- Enforce category-name uniqueness within the Workspace, case-insensitively.
- Expense Records reference category by stable ID.
- Use restrictive delete behaviour for referenced categories.
- Never cascade-delete Expense Records when deleting a category.
- Keep migrations safe for existing local data.

## 11. Offline-first

- List, search, add, edit, archive, and permitted deletion work offline.
- Drift/SQLite is the local source of truth.
- Images are stored locally.
- Keep the model compatible with future Supabase synchronization.
- No Firebase dependency.
- Implementing cloud sync or remote image storage is out of scope.

## 12. Navigation and Integration

- Expenses Categories is a secondary master-data page, not one of the five main navigation slots.
- Expense Entry uses active categories.
- **Add Season** integrates with existing Season selection and Expense Entry.
- The action must pass the selected category and Season context into Expense Entry.
- Historical records must continue to display archived category information.

## 13. Acceptance Criteria

- [ ] Categories are shared across all Sites/Farms in the Workspace.
- [ ] Preloaded categories seed without duplication.
- [ ] Preloaded and user-created categories can be edited.
- [ ] Category names are case-insensitively unique.
- [ ] Search matches name and description.
- [ ] Rows show image when available, otherwise icon.
- [ ] Loading, empty, and no-results states are handled.
- [ ] Add and Edit use the same form.
- [ ] Empty image placeholder shows only a camera icon.
- [ ] Camera/Gallery images are copied to app-managed storage.
- [ ] Unsaved changes require confirmation before discard.
- [ ] Three-dot menu includes Add Season, Edit Category, Archive Category.
- [ ] Add Season lists existing eligible Seasons and does not create a Season.
- [ ] Selecting a Season opens Expense Entry with the originating category preselected.
- [ ] Saving creates an Expense Record linked to the selected Season and category.
- [ ] Cancelling creates no record.
- [ ] Archiving prevents new use but preserves historical references.
- [ ] Referenced categories cannot be hard-deleted.
- [ ] Seed reruns do not overwrite edits or restore user-deleted/archived categories.
- [ ] Category management works offline.

## 14. Out of Scope

- Income Category management.
- Expense Entry implementation beyond the integration contract above.
- Season creation/management.
- Expense reports and analytics.
- Parent Category/Subcategory hierarchy.
- Site-specific category catalogues.
- Supabase sync implementation.
- Remote image storage implementation.

## 15. Open Planning Decisions

1. Confirm flat-list presentation (no category grouping).
2. Review and finalize the proposed preloaded category names and coverage.
3. Confirm permanent deletion for unused categories; referenced categories remain protected and should be archived.
