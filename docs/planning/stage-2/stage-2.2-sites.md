# Stage 2.2 – Sites Planning

**Status:** Planning decisions approved  
**Parent:** Stage 2  
**Planning branch:** `planning-stage-2`  
**Commit message:** `Stage 2.2 Planning`  
**Scope:** Planning/documentation only. No application code changes.

## 1. Purpose

The Sites page is the farmer's farm/site management area. A Site (Farm) represents a farm or production unit managed by the farmer, such as a Tomato Farm, Cow Farm, Dragon Fruit Farm, Fish Farm, Poultry Farm, or another custom farm type.

A Site is the long-lived farm record. Crops and their production cycles/seasons belong to a Site. Activities are the work/operations carried out within a Site or its crop cycle. Financial and other operational records remain records linked to the relevant Site and, where applicable, Crop/Season.

Core relationship:

`Farm Workspace → Sites/Farms → Crops → Seasons/Production Cycles → Activities and Records`

One Site can contain multiple Crops, and one Crop can have multiple Seasons/Production Cycles. Completing a cycle does not close or delete the Site.

## 2. Main Navigation

The approved five-slot default navigation is:

| Position | Page | Rule |
|---|---|---|
| 1 | Home | Fixed |
| 2 | Sites | User-customizable |
| 3 | Record | User-customizable |
| 4 | Parties | User-customizable |
| 5 | More | Fixed |

The existing Stage 2 navigation rule remains: Home is always slot 1 and More is always slot 5. Slots 2–4 can be reassigned through Settings from the available independent functions. The defaults are Sites, Record, and Parties.

## 3. Sites Main Page

### App bar
- Left: **My Sites**
- Right: **Add** action and **Notifications** action.

### Summary
Show read-only summary values:
- Total Land: sum of the registered farm areas, displayed with an appropriate unit.
- Total Farms: number of registered farms.

These summary values are not directly editable from the summary section.

### Farm list
Show the farmer's active farms as image-background cards/rows. Each farm item should show:
- Farm photo as the card background.
- Farm name.
- Farm type.
- Number of crops.
- Total farm area and its unit.
- Income summary.
- Expense summary.
- Farm status where appropriate.

Selecting a farm opens that farm's Farm Details page. The list should distinguish active, inactive, and archived farms; archived farms should not appear as ordinary active farms.

## 4. Add Farm

The Add action opens a dedicated Create Farm route.

### App bar
- Left: back arrow, returning to My Sites.
- Title: **Add Farm**.
- Right: blank.

### Form fields
1. **Farm Photo** – add a photo from the device camera/gallery; use it as the farm cover/background image.
2. **Farm Name** – required text.
3. **Farm Type** – required selection.
4. **Area** – required numeric total farm area.
5. **Area Unit** – required selection.
6. **Land Ownership** – select one:
   - Owner
   - Leased
   - Shared
7. **Location**:
   - GPS icon to capture the device's current location.
   - Text input to enter the full address manually.
   - GPS capture must not prevent manual address entry.
8. **Notes** – optional text.

### Farm type options
- Crop Farm
- Dairy Farm
- Fish Farm
- Poultry Farm
- Livestock Farm
- Orchard
- Other / Custom

Custom farm type should allow the user to provide a type name.

### Area units
- Bigha
- Kattha
- Dhur
- Ropani
- Aana
- Paisa
- Daam
- Hectare
- Acre
- Square Meter

### Actions
- **Save** creates a new farm and returns to My Sites.
- **Cancel** discards unsaved form changes and returns to My Sites.
- Do not create a partial farm when the user cancels.

## 5. Farm Area Rule

Approved decision: **Farm Area Only**.

- Store/show the total area at Farm level.
- Do not require or capture a separate area allocation for each Crop or Season in this Sites planning scope.
- A Farm can contain multiple Crops even though only the Farm's total area is recorded.
- The Sites summary and Farm Details overview use the Farm's total area.
- Do not calculate or imply crop-wise area from the Farm's total area.

## 6. Farm Details

Selecting a farm opens its Farm Details page.

### App bar
- Back arrow.
- Farm name.
- Edit icon.
- The edit icon opens the same Farm form in edit mode. The title/action changes from **Add Farm / Save** to **Edit Farm / Update** (or the established project wording for saving an edit).
- Existing farm values and photo are prefilled. Updating must modify the selected farm, not create a duplicate.

### Farm overview card
Show the farm cover photo as the background, with an information overlay containing:
- Total farm area and unit.
- Number of crops.
- Number of records.
- Land ownership type.

### Main tabs
Two tabs:
1. **Crops**
2. **Records**

The selected tab displays the corresponding content for the currently opened Farm.

## 7. Crops Tab

- Show crops belonging to the current Farm only.
- Show Active crops first.
- Show Inactive/completed crops below the active list.
- Selecting a Crop opens its crop details/history, including its Seasons/Production Cycles.
- A Crop may have multiple Seasons/Production Cycles.
- Active and inactive status of a Crop/Season must not be confused with the status of the parent Farm.
- Crop-wise area is not required under the approved Farm Area Only decision.

The Crop/Season lifecycle and crop-specific operational workflow can be specified in the relevant detailed planning stage. This Sites scope establishes the relationship and list behavior only.

## 8. Records Tab

- Show records linked to the current Farm.
- Include Income and Expense records with clear type, description/party where available, date, and amount.
- Show income and expense summaries for the current Farm.
- Support filtering records by Crop and/or Season where those relationships exist.
- Selecting a record should open its record details.
- The Records tab is a farm-scoped view; the main Record module remains the central place for managing records.
- Do not duplicate financial records when displaying them in Sites. Use the same underlying records and filter by the current Farm.

## 9. Farm Status Lifecycle

Farm status has three states: **Active**, **Inactive**, and **Archived**.

### Active
A Farm is Active when it has a current active Crop/Production Cycle or an ongoing operational/preparation activity/record. For example, after one crop cycle is completed, land preparation for the next cycle has started; the Farm remains Active.

### Inactive
A Farm is Inactive when it has no current active Crop/Production Cycle and no ongoing operational/preparation activity/record. For example, a crop cycle is complete and no new cycle or farm operation has started.

- Inactive does not mean permanently closed.
- An Inactive Farm can be reused by creating a new Crop/Production Cycle or starting a new operation.
- Previous Crops, Seasons, and Records remain available as history.
- A completed crop cycle alone does not make the Farm permanently closed.

### Archived
Archived means the Farm has been permanently closed by an explicit authorized user action.
- Do not archive automatically when a crop cycle ends.
- Do not allow new Crop/Season/Production Cycle creation or new operational/financial records for an Archived Farm.
- Preserve existing farm, crop, season, activity, and financial history as read-only.
- Keep Archived farms separate from the normal active farm list.
- Archiving must require an explicit confirmation.

### Status behavior
- Active/Inactive should be derived from the existence of active crop cycles and ongoing operations/preparation records, rather than being an arbitrary manual toggle.
- Archived is an explicit closure state and takes precedence over Active/Inactive.
- When a new cycle or operation starts on an Inactive Farm, it becomes Active again.
- The exact event/status mapping should be aligned with the Crop/Season and Records implementations during detailed implementation planning.

## 10. Notifications

The Sites app bar includes a Notifications action. It opens the app's shared notification experience; this Sites planning document does not define a separate notification system.

## 11. Approved Decisions Register

| ID | Decision | Approved outcome |
|---|---|---|
| S2.2-01 | Navigation label | Page 2 default is **Sites** |
| S2.2-02 | Sites app bar | My Sites on left; Add and Notifications on right |
| S2.2-03 | Farm creation | Dedicated Add Farm route and form |
| S2.2-04 | Farm fields | Photo, name, type, total area/unit, ownership, location, notes |
| S2.2-05 | Ownership options | Owner, Leased, Shared |
| S2.2-06 | Location | GPS capture or manually entered full address |
| S2.2-07 | Sites summary | Read-only Total Land and Total Farms |
| S2.2-08 | Farm list | Image-background farm card/row with crops, area, type, income, expenses |
| S2.2-09 | Farm details | Cover overview, Crops tab, Records tab |
| S2.2-10 | Edit flow | Reuse Add Farm form in edit mode |
| S2.2-11 | Crop ordering | Active crops first; inactive/completed crops below |
| S2.2-12 | Records | Farm-linked Income and Expense list, with Crop/Season filters |
| S2.2-13 | Farm area | Farm Area Only; no crop-wise area allocation |
| S2.2-14 | Farm status | Active, Inactive, Archived with lifecycle rules above |
| S2.2-15 | History | Inactive/Archived farms retain historical records; Archived is read-only |

## 12. Out of Scope for This Planning Commit

- Flutter/Dart implementation.
- Database migration or schema changes.
- Detailed Crop creation/edit screens.
- Detailed Season/Production Cycle forms and lifecycle.
- Detailed Activity operation forms.
- Detailed Record creation/edit workflows.
- Notification implementation.
- Permission and role matrix beyond requiring an authorized user for archive actions.

These topics should be planned in their respective Stage 2 sub-stages without contradicting the approved Sites decisions.

---

**Planning completion:** Stage 2.2 – Sites planning decisions captured.  
**Next:** Continue with the next Stage 2 planning sub-stage on the same `planning-stage-2` branch.
