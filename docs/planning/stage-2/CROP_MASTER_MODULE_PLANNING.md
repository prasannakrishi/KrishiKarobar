# Crop Master Module — Planning

**Project:** KrishiKarobar  
**Stage:** Stage 2  
**Module:** Crop Master / Crop List  
**Status:** Planning baseline  
**Branch:** `stage-2/planning`

---

## 1. Purpose and scope

Crop Master is the central catalogue of crop types available in KrishiKarobar. It lets the workspace administrator browse, search, create, edit, categorize, and archive crop definitions.

Crop Master is a **master-data management module only**. It is not a farm activity page and must not be used as the list of crops currently being cultivated.

### Crop Master vs. My Crops

| Crop Master (this module) | My Crops (separate module) |
| --- | --- |
| Contains all available crop definitions. | Contains crops added to a farm/site as a crop season or crop cycle. |
| Used to manage crop name, category, description, and image/icon. | Used to manage actual farm crop cycles, varieties, dates, and crop-specific activity. |
| A crop can exist here without being cultivated. | A crop appears after it is added to a farm/site. |
| Does not show farm production or season summaries. | Shows the user's active and historical farm crop cycles. |

The Crop List module must **not** be added as a fifth main navigation destination or replace My Crops. It is opened as a master-data management page from the relevant navigation/drawer entry.

---

## 2. Crop Master data

Each crop record contains only these core fields:

| Field | Required | Description |
| --- | --- | --- |
| Crop Name | Yes | Display name of the crop. Must be unique, case-insensitively. |
| Category | Yes | Selected from the Crop Category choice field. |
| Description | No | Short explanatory description. |
| Image | No | Crop image selected from camera or gallery. |
| Icon | Yes / defaulted | A visual crop icon used when no crop image is available. |

Variety is **not** a Crop Master field. Variety belongs to the relevant farm crop season/cycle in My Crops.

Crop master data is workspace-wide/local master data, not tied to an individual farm/site.

---

## 3. Initial base crop data

The database must be seeded with **50 base crops** on initial setup. These records must be available immediately when the user opens Crop List for the first time.

Every base crop must have:
- A crop name.
- A category.
- A short description where appropriate.
- A default crop icon/visual.
- An optional crop image asset where an approved image asset is available.

Seed operation must be idempotent: reopening the app or running a later migration must not recreate deleted records, overwrite administrator edits, or reset archived status. Use a versioned seed marker or equivalent migration-safe mechanism.

### Initial categories and base crop distribution

| Category | Number of base crops |
| --- | ---: |
| Cereals | 7 |
| Vegetables | 15 |
| Fruits | 12 |
| Pulses | 5 |
| Oilseeds | 3 |
| Cash Crops | 3 |
| Spices | 3 |
| Flowers | 2 |
| **Total** | **50** |

### Base crop list

**Cereals**
1. Rice (धान)
2. Wheat (गहुँ)
3. Maize (मकै)
4. Finger Millet (कोदो)
5. Barley (जौ)
6. Buckwheat (फापर)
7. Foxtail Millet (कागुनो)

**Vegetables**
1. Tomato (गोलभेँडा)
2. Potato (आलु)
3. Cauliflower (काउली)
4. Cabbage (बन्दा)
5. Onion (प्याज)
6. Chilli (खुर्सानी)
7. Brinjal (भण्टा)
8. Cucumber (काँक्रो)
9. Pumpkin (फर्सी)
10. Bitter Gourd (करेला)
11. Okra (भिण्डी)
12. Radish (मूला)
13. Carrot (गाजर)
14. Spinach (पालुङ्गो)
15. Bottle Gourd (लौका)

**Fruits**
1. Mango (आँप)
2. Banana (केरा)
3. Papaya (मेवा)
4. Litchi (लिची)
5. Orange (सुन्तला)
6. Lemon (कागती)
7. Guava (अम्बा)
8. Apple (स्याउ)
9. Dragon Fruit (ड्रागन फ्रुट)
10. Avocado (एभोकाडो)
11. Jackfruit (कटहर)
12. Pomegranate (अनार)

**Pulses**
1. Lentil (मुसुरो)
2. Chickpea (चना)
3. Pea (केराउ)
4. Soybean (भटमास)
5. Black Gram (मास)

**Oilseeds**
1. Mustard (तोरी)
2. Groundnut (बदाम)
3. Sesame (तिल)

**Cash Crops**
1. Sugarcane (उखु)
2. Jute (पटुवा)
3. Tea (चिया)

**Spices**
1. Ginger (अदुवा)
2. Turmeric (बेसार)
3. Garlic (लसुन)

**Flowers**
1. Marigold (सयपत्री)
2. Rose (गुलाब)

The list is a starting catalogue, not a restriction. Administrators can add more crops and categories.

---

## 4. Crop Category management

Category is a choice/dropdown field in the crop form. Categories are managed by the administrator.

Required capabilities:
- Show available categories in the crop form choice field.
- Add a category.
- Delete a category when it is not referenced by any crop.
- Prevent deletion of a category that is currently used by one or more crop records; show a clear explanation and require the administrator to reassign those crops first.
- Prevent duplicate category names, ignoring letter case.
- Refresh the category choice list after category management.

Preloaded categories are editable/deletable under the same unused-category rule as administrator-created categories. Do not hard-lock seed categories merely because they were preloaded.

If a category has crops assigned, deleting it must not cascade-delete or orphan those crop records.

---

## 5. Crop List page

### App bar

- Top-left: Back arrow.
- Title: **Crops**.
- Top-right: Add Crop (+) button.

### Search row

- First row of the page body.
- Search input with a search icon on the right.
- Search across crop name, category name, and description.
- Search results should keep the category grouping structure and reveal matching categories while a query is active.

### Category groups

- Group all active crops by category.
- Each category is an expandable/collapsible section.
- Categories are expanded by default on first opening.
- User can collapse or expand each category independently.
- Show the category name and number of matching crops in its header.
- When searching, matching crop rows should remain visible even if their category was previously collapsed.

### Crop row

Each crop row contains:
- Left: crop image if present; otherwise the default crop icon.
- Middle: crop name as the primary line.
- Middle subtitle: crop category and/or short description.
- Right: vertical three-dot more-actions button.

Rows are vertically scrollable. Do not add farm area, season, production, income, or expense data to this master list.

### Empty and loading states

- Show a loading indicator while crop master data is loading.
- If no active crops exist, show a clear empty state and an Add Crop action.
- If search returns no match, show a no-results message.

---

## 6. Three-dot action popup

Tapping the three-dot button on a crop row opens a popup/bottom-sheet action surface. It must not navigate immediately just by tapping the row.

Actions:

1. **Add Season**
   - Starts the flow to add this master crop to a farm/site as a new crop season/cycle.
   - This action is the connection point to My Crops.
   - It must not create a season record inside Crop Master.
   - Until My Crops / Crop Cycle is implemented, show a clear not-yet-connected state rather than creating dummy data.

2. **Edit Crop**
   - Opens the crop create/edit form in edit mode with existing values prefilled.

3. **Archive**
   - Requests confirmation before archiving.
   - Removes the crop from the default active Crop List.
   - Preserves its master record and any historical references. Do not hard-delete the crop or its related history.
   - Archived crops should not be offered for new crop seasons by default.
   - A future archived-items management/recovery flow can be added separately; it is not required in this initial page scope.

---

## 7. Add / Edit Crop form

The same form is used for both create and edit.

### Image selector

- Place the image selector at the top of the form, horizontally centered.
- When no image is selected, show **only a camera icon** in the image placeholder.
- Tapping the placeholder opens a source chooser with:
  - Camera
  - Gallery
- Selecting an image displays it in the same centered area.
- Cancelling the source chooser or image picker leaves the form unchanged.
- Store the selected image in app-managed local storage and persist its path/reference in Drift. Do not rely on a temporary picker cache path.

### Form fields

1. Crop Name — required text field.
2. Category — required choice/dropdown field, populated from Crop Category management.
3. Description — optional multiline text field.
4. Crop icon — default visual/icon selection, used when no image is present.

### Form actions

At the bottom of the form:
- **Cancel** button.
- **Save Crop** button.

Cancel returns to the previous page. If the form has unsaved changes, ask for confirmation before discarding them.

Save validates required fields, persists the crop locally, refreshes the Crop List, and returns to the list after a successful save. Prevent duplicate crop names with a clear validation/error message.

---

## 8. Offline-first and database requirements

- Drift / SQLite is the source of truth for local Crop Master operations.
- Crop List, search, category management, create, edit, and archive must work offline.
- Use stable IDs for categories and crops.
- Crop name uniqueness must be case-insensitive.
- Category deletion must use restrictive reference behavior, not cascade deletion.
- Keep timestamps and sync metadata consistent with the project's shared offline-first data conventions.
- Image files are stored in app-managed local storage; the database stores the file reference/path.
- Initial base crop seeding must be safe across fresh install and database upgrades.
- Do not introduce Firebase.

Suggested local entities:

### crop_categories
- id
- name
- description (optional)
- seed/system marker (for provenance only, not a deletion lock)
- archived/deleted state if required by the common data conventions
- created_at
- updated_at

### crops
- id
- name
- category_id (restrict on category deletion)
- description (optional)
- icon identifier/emoji
- image path/reference (optional)
- seed/system marker
- archived state
- created_at
- updated_at

Use the project's established common sync fields and soft-delete conventions where applicable.

---

## 9. Navigation and boundaries

- Crop List is a secondary master-data page, opened from the drawer/appropriate management entry.
- Do not add Crop Master to the five configurable main navigation slots.
- Do not merge Crop Master with My Crops.
- Do not show Crop Master as a farm-specific crop list.
- Crop Master must not own crop varieties, season dates, farm/site assignment, crop work, harvest, yield, or crop financial records.

---

## 10. Acceptance criteria

The module is ready for acceptance when all of the following are true:

- [ ] A fresh database contains exactly 50 initial base crops.
- [ ] Base crop records are categorized and have a default visual/icon.
- [ ] Reopening/upgrading the database does not overwrite user edits or recreate deleted seed records.
- [ ] Crop List displays all active crops grouped by category.
- [ ] Category groups expand and collapse independently.
- [ ] Search filters by crop name, category, and description.
- [ ] Crop rows show image/icon, name, subtitle, and three-dot action.
- [ ] Add Crop opens the shared create form.
- [ ] Edit Crop opens the same form with existing data.
- [ ] Empty image placeholder displays only a centered camera icon.
- [ ] Camera and Gallery image selection work; cancelling does not lose form state.
- [ ] Cancel and Save Crop actions work as specified.
- [ ] Crop Category can be added and unused categories can be deleted.
- [ ] A category in use cannot be deleted.
- [ ] Preloaded categories are not protected from deletion solely because they are seeded.
- [ ] Archive requires confirmation and preserves historical references.
- [ ] Add Season is kept separate from Crop Master and routes to My Crops when available.
- [ ] All core operations work offline using Drift.
- [ ] Crop Master does not appear as a main navigation slot and remains distinct from My Crops.

---

## 11. Out of scope for this module

- My Crops dashboard and farm crop-cycle management.
- Crop variety master or variety selection.
- Farm/site assignment and crop season creation logic.
- Crop calendar, crop tasks, treatment, harvest, yield, and production records.
- Crop profitability and income/expense reporting.
- Cloud synchronization implementation beyond keeping the local schema compatible with the project's sync conventions.
