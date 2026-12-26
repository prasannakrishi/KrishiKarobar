<!-- Migrated and adapted for KrishiKarobar Stage 1 planning. Source authority: approved planning baseline. -->
# Dashboard, Season, and Operations Design Specification

**Status:** Approved design baseline — 2026-12-16  
**Scope:** Local workspace dashboard, season selection, and production-cycle operations.

## 1. Workspace and Site context

The application opens the selected Workspace, whose type is Organization or Individual. An Individual is the owner/login user when authenticated; an Organization is the owner with authorized app users. The dashboard operates within a selected Site (Farm/location). Farm → Land → Plot may be used to describe physical subdivisions where applicable; Land/Plot are optional for non-land-based production.
## 2. Dashboard header

- Display the current Workspace/Site context clearly, including the Site/Farm name.
- Display the currently selected active Season / Production Cycle name in the workspace header.
- Place a downward chevron beside the Season name.
- Tapping the selector opens the available Seasons / Production Cycles for the current Site.
- Selecting another cycle changes the active production context used by cycle-scoped dashboard summaries, operations and relevant records.
- Do not confuse changing the selected cycle with creating, editing or completing a cycle.

## 3. Season / Production Cycle model

A Site may run multiple concurrent Seasons / Production Cycles. A Season represents an active crop, product, batch or other production cycle and is the primary operational context and attributable cost/output unit. Each production type has its own lifecycle and operational fields.

### 3A. Production-cycle types

The shared Season / Production Cycle concept supports (but is not limited to):
- Crop production (for example rice, wheat, maize or vegetables)
- Fish / aquaculture
- Dairy
- Goat / livestock
- Poultry
- Orchard / perennial production
- Nursery and other configurable production activities

Do not force every type into crop-only fields. For crop production, the cycle begins with the first production operation (such as land preparation or nursery/seed sowing), continues through harvest and bringing produce into farm custody. Sales and income collection may continue after production work is complete. Production completion must not automatically close the cycle's later sales and financial activity.

## 4. Shared and type-specific modules

All season types share common capabilities:
- Operations/activity records
- Income and expenses
- Payments
- Receivables and payables
- Inventory / inputs where applicable
- Production/output records
- Sales where applicable
- Reports and summaries

Each production type may add its own specific workflows and fields. Keep the shared financial/accounting foundation independent from crop-specific operation screens.

## 5. Operations naming

Do not use **My Crop** as the generic dashboard/module label. Use **Operations** for the shared activity/operational area because the same workspace may manage non-crop activities such as dairy, fish, poultry, livestock, orchard, and services.

The operations list and detail forms may present type-specific labels and fields based on the selected production activity.

## 6. Season selection behavior

- The selector lists the Seasons / Production Cycles belonging to the current Site.
- The selected Season / Production Cycle is the active operational context within the current Site and Workspace.
- Changing the selected season must not rewrite historical transaction ownership.
- Records that are intentionally workspace-wide or not season-scoped remain visible according to their own scope.
- Do not add Season-wise filtering to Party Management; Party browsing is based on All / Income / Expenses and its own filters.

## 7. Acceptance criteria

- Farm name is visible in the dashboard header.
- Active/selected season is visible with a dropdown affordance.
- The dropdown lists available seasons and selecting one updates season context.
- Season/Production Cycle supports crop, aquaculture, dairy, livestock, poultry, orchard, and extensible activity types.
- Crop production completion does not prevent later sales/income from being recorded against the same season.
- Generic activity navigation is labelled Operations, not My Crop.
- Shared financial capabilities are available across production types.
