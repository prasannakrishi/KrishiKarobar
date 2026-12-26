# Records and Financial Ledger

**Status:** Stage 2.3 Records baseline — 2026-12-26.

## Records main page
Records are **Book-wide** and are not narrowed by selected Site or production cycle. Show summary profit, income, expense and record count, plus Reports link. Tabs: All, Income, Expense. Group rows by collapsible month. Provide Add Income and Add Expense. Filters include date/presets and payment status; do not add a Season filter.

## Shared financial model
- Income and Expense are transaction types in one shared ledger; other modules reference these records rather than maintaining parallel financial totals.
- Money is stored as integer minor units (or documented fixed precision), never floating point.
- Keep the original transaction amount separate from payments/settlements. Partial payment does not rewrite the original amount.
- Receivable/payable balance and payment history derive from linked settlement/payment records.
- Transactions reference stable Party IDs when a counterparty exists.
- Transactions may be Book-, Site- or production-cycle-scoped according to meaning. The main Records view aggregates all records in the active Book.
- Record and settlement changes are transactional, retry-safe and auditable. Preserve historical rate, quantity, unit and amount snapshots.

## Categories
Income top-level categories are exactly: **Sales, Subsidy, Other**. Keep the top level simple; detailed product/sale information belongs in transaction fields or future approved configurable subcategories.

Expense entry must use the approved **23-category catalogue** and preserve its exact labels/order. The earlier financial design explicitly names these examples: Fertiliser, Seeds, Land Preparation, Manure / Compost, Pesticide / Sprays, Irrigation — Water, Irrigation — Power, Labour — Daily Wage, Labour — Fixed job, Harvesting and Threshing. Do not invent replacements or silently consolidate entries. The complete approved 23-label source catalogue must be reconciled before implementation/seeding; see OPEN.md.

A later expense-category planning draft proposed broader coverage areas and names (not a confirmed 23-item replacement): Seeds, Seedlings, Fertilizer, Organic Manure, Pesticides, Herbicides, Fungicides, Plant Growth Regulators; Land Preparation, Ploughing, Tractor Rental, Land Rent; Sowing/Planting, Weeding, Pruning, Crop Maintenance, Harvesting; Daily Wages, Staff Salary, Planting Labour, Harvesting Labour; Irrigation, Water, Electricity, Fuel; Tools, Equipment Purchase, Machinery Rental, Repair & Maintenance; Transportation, Loading & Unloading, Packaging, Storage; Animal Purchase, Animal Feed, Veterinary Services, Animal Medicines; Dairy Supplies, Poultry Feed, Poultry Medicines; Fish Feed, Fishery Medicines, Pond Maintenance; Farm Construction, Fencing, Shed Maintenance; Office Expenses, Communication, Internet, Marketing, Insurance, Bank Charges; Taxes & Fees, Miscellaneous Expenses. These are a coverage proposal only, not an approved parent/child hierarchy or final seed list. Do not implement them as extra categories without approval.

Preloaded category seeding must be idempotent and must not overwrite user edits or restore deleted/archived categories. Archive/edit preserves historical record references. Referenced categories must not be hard-deleted.

## Site and Party views
Site detail may show records filtered to that Site, and Party tabs may show records involving that Party. These are views of the same ledger rows, not separate financial stores. Party browsing has no Season-wise filter.

## Category integration
Expense Categories is a secondary master-data page, not a main-navigation slot. It is a flat list unless a future decision approves grouping (there is no approved parent-category hierarchy). Add/Edit uses one form; name is required and case-insensitively unique; description is optional; icon is predefined/defaulted; optional images are stored in app-managed local storage. The empty image placeholder shows only a centered camera icon. Preloaded categories remain editable. Archive requires confirmation; archived categories are excluded from new expense selection while history remains visible. A category referenced by an Expense Record cannot be hard-deleted. An Add Season action from a category must select an existing eligible production cycle and open Expense Entry with that category preselected; it must never create a cycle or expense until the user saves the entry. If the connected module is unavailable, show a not-yet-connected state.

## Site and Party views
Site detail may show records filtered to that Site, and Party tabs may show records involving that Party. These are views of the same ledger rows, not separate financial stores. Party browsing has no Season-wise filter.

## Deferred details
Exact expense-category labels/order, permanent deletion rules for unused categories and report/filter details remain unresolved; see OPEN.md.
