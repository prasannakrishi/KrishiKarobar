# Sites Module

**Status:** Owner-approved Stage 2.2 baseline — 2026-12-26.

## Main page
Default primary slot 2 is Sites. App bar: My Sites, Add and Notifications. Show active Sites with clear identity and useful summary; archived Sites are separate from the normal active list. Earlier design proposed total farms and total area summary; validate presentation against current approved UI.

## Site form
- Photo, farm name, farm type (Crop, Dairy, Fish, Poultry, Livestock, Orchard or Other/custom).
- **Farm Area Only:** total farm area and unit; do not require crop-wise or plot-wise area allocation.
- Ownership: Owner, Leased or Shared.
- Location: GPS capture or manually entered full address. GPS failure must not block manual address.
- Optional notes.
- Edit reuses the same form with existing values prefilled and updates the selected Site; it must not create a duplicate.

## Site details
Overview includes cover photo, total area/unit, crop/cycle count, record count and ownership. Tabs: Crops and Records. Crops are scoped to the current Site, with active cycles before completed/inactive cycles. Records tab shows the same underlying income/expense records scoped to this Site; it must not duplicate transactions. Site-scoped filters may include crop/cycle where applicable.

## Lifecycle
- **Active:** current active production cycle or ongoing preparation/operational activity exists.
- **Inactive:** no active cycle and no ongoing preparation/operation. It may be reused; history remains accessible.
- **Archived:** explicit closure by an authorized user with confirmation. Archived Site is read-only and cannot receive new cycles or operational/financial records.
- Active/Inactive should be derived from cycles and operations. Archived is explicit and takes precedence.
- Completing a cycle does not automatically archive a Site. Starting a new cycle/operation can reactivate an inactive Site.

## Data boundary
Site belongs to the active Book. A Site can contain multiple crops and concurrent production cycles. Farm Area Only means overall Site area is stored; do not infer crop area from it. Financial totals come from shared Book-scoped records.
