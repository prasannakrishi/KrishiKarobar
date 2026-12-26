# KrishiKarobar — Attendance Module Planning

**Status:** Active planning; owner-confirmed decisions recorded below.  
**Stage:** Stage 2  
**Document type:** Product, workflow and UI planning  
**Implementation status:** Not implemented by this document  
**Related baseline:** `../stage-1/ATTENDANCE_SPEC.md`

> This document records the Stage 2 Attendance decisions confirmed during planning. It supplements and explicitly revises selected Stage 1 design points where stated. The Stage 1 specification remains unchanged as the historical baseline. Any detail not confirmed here remains open and must not be silently assumed during implementation.

---

## 1. Purpose and navigation

Attendance is a standalone function in KrishiKarobar. It can be opened through:
- Main Navigation when Attendance is assigned to one of configurable Pages 2–4.
- The hamburger drawer.
- Home Quick Actions.

Attendance is not nested under Activities.

The Attendance page manages daily worker attendance and provides access to attendance history and adding workers.

## 2. Attendance main page

### 2.1 Worker list

The main page displays workers in a compact list rather than the large worker cards shown in the earlier reference design.

Each worker is represented by a compact row. The row presents:
- Worker name.
- Marked status for the currently selected attendance date.
- Attendance type / wage configuration information.
- Applicable rate information.
- A down-chevron control to expand or collapse the row details.

The expanded row reveals additional details for that worker. The exact fields and visual arrangement of the expanded details remain open.

### 2.2 Multi-selection

- Long-pressing any worker row enters multi-select mode.
- After selection mode starts, the user can select additional worker rows.
- Selected rows must have a clear selected state.
- A bulk **Mark Attendance** action is provided for the selected workers.
- The selected worker count is shown in the mark-attendance confirmation sheet.
- The selection interaction must not conflict with the row's expand/collapse action; exact gesture priority and selection-mode exit behavior remain to be specified.

### 2.3 Removed from the Attendance overview

- Do not show an Activities list inside the Attendance page.
- Activities are not displayed as worker cards or embedded activity feed items on this screen.
- Season / Activity (Crop) is instead an optional field in the Mark Attendance form.

### 2.4 Main page actions

The Attendance page retains:
- **History** — opens the dedicated Attendance History page.
- **Add Worker** — opens the flow to add or link a Party as a Worker.

The earlier Stage 1 overview elements (date navigation, marked-worker count, wage total and pending wage total) remain part of the inherited baseline unless revised by a later owner decision. Their exact placement in the compact-list layout remains open.

## 3. Mark Attendance confirmation form

### 3.1 Presentation and confirmation rule

- Tapping **Mark Attendance** opens a slide-up bottom sheet.
- The sheet is a review/edit/confirmation form for the selected worker or workers.
- Attendance must not be saved merely by opening or editing the form.
- Attendance is saved only after the user explicitly confirms using the final confirmation action.

### 3.2 Title and subtitle

- For a single selected worker, identify the worker by name in the form title together with the Mark Attendance action.
- For multiple selected workers, use **Mark Attendance** as the title.
- Show the selected worker count as the subtitle.

### 3.3 Form fields and order

The form body uses the following order:

1. **Attendance Date**
   - Defaults to today's date.
   - Show a calendar icon on the right.
   - Tapping the calendar icon allows the user to select another date.

2. **Attendance Type**
   - Options: **Present**, **Half Day**, **Absent**.

3. **Wage Rate This Day**
   - Shows the wage amount/rate applicable for the selected worker on this attendance date.
   - The value can be reviewed and edited in the form.
   - How the field behaves for each wage configuration, especially Attendance Only and Quantity × Rate, remains open.

4. **Season / Activity (Crop)**
   - Allows the user to associate the attendance/work record with an active crop/production activity.
   - Show the list of active crops for selection.
   - Exact optional/required validation and whether a no-selection option is displayed remain open; the earlier design baseline allows an optional crop/activity link.

5. **Note**
   - Optional note field.

### 3.4 Bulk form behavior

When multiple workers are selected:
- The common attendance date applies to all selected workers.
- The common attendance type applies to all selected workers.
- The selected Season / Activity (Crop) applies to all selected workers.
- The note applies to all selected workers.
- Wage rate is maintained per worker and can be reviewed/edited individually; do not assume one shared rate for all selected workers.

The exact UI for displaying and editing each selected worker's wage value within the same bottom sheet remains open.

## 4. Attendance types

The Stage 2 Attendance form supports exactly these three attendance types:
- Present
- Half Day
- Absent

This explicitly revises the Stage 1 baseline, which listed Present and Absent only. Stage 1's exclusion of leave statuses remains in effect: Paid Leave and Unpaid Leave are not introduced by this decision.

The wage calculation rule for Half Day is not yet locked. Do not assume an automatic 50% calculation until confirmed.

## 5. Wage configurations inherited from Stage 1

The four wage configurations from the Stage 1 baseline remain the planned configurations:
1. **Daily Wage**
2. **Enter Wage Each Day**
3. **Attendance Only**
4. **Quantity × Rate**

By Weight, Hourly and Overtime are not separate wage types; they use Quantity × Rate.

Stage 2 has not yet finalized how the Mark Attendance form's **Wage Rate This Day** field adapts to each of these four configurations. In particular:
- Attendance Only must not silently create a wage amount from attendance.
- Quantity × Rate may require quantity and rate inputs beyond the currently confirmed form fields.
- Daily Wage and Half Day calculation behavior require an explicit rule.

These behaviors remain open for follow-up planning.

## 6. Attendance History

Tapping **History** opens a separate Attendance History page.

### 6.1 Summary area

The top of the History page contains an attendance/wage summary. Confirmed summary measures:
- Total Workers
- Total Work Days
- Total Wages
- Paid
- Pending

The date range/filter used to calculate these summary values has not yet been specified.

### 6.2 History tabs

Below the summary, provide two tabs:

#### By Day
- Presents attendance history grouped by day/date.
- Each day can show a summary of workers and wage/payment information.
- Selecting a day opens that day's attendance details.

#### By Worker
- Presents attendance history grouped by worker.
- Worker history can show work days and wage/payment information.
- Selecting a worker opens that worker's attendance history details.

The exact row/card design, filters, sorting, date range controls and detail-page fields for both tabs remain open.

## 7. Add Worker and Party integration

- Party Master remains the single source of identity.
- Attendance must allow the user to add an existing Party as a Worker.
- The user can search/select an existing Party.
- If the selected Party does not yet have the Worker role, the Worker role can be added.
- The user can create a new Party from the Add Worker flow and assign the Worker role.
- Never create a duplicate standalone worker identity.
- Worker-specific wage configuration remains linked to the Party identity, not stored as a second identity record.

The exact Add Worker screen layout and the placement/sequence of Worker Wage Settings remain open.

## 8. Payment workflow inherited from Stage 1 and confirmed entry points

- Attendance/work saving and wage payment remain separate actions.
- Saving attendance does not mean that the worker has been paid.
- Support Pending, Partial Paid and Paid balances.
- Payment can be initiated from Attendance.
- Payment can also be initiated from Party Ledger.
- Both entry points must create/use the same underlying Payment Record; they must not create duplicate payments.
- Payment is linked to the payable Party and relevant outstanding amount.

Contractor/team payable rules from Stage 1 remain in force unless explicitly revised:
- The contractor/team leader is the payable Party for a contractor-led contract record.
- Participating team members' attendance is recorded individually.
- The contract amount is payable to the contractor only; do not create duplicate individual payables for the same contract work.
- Equally Divided, if used, is informational only and does not split the payable.

## 9. Inherited operational constraints

The following Stage 1 constraints remain the baseline unless a later Stage 2 decision explicitly changes them:
- Party Master is the single source of identity.
- Worker and Contractor are Party roles; Employee and Worker remain distinct roles.
- Worker settings are role-specific configuration linked to Party ID.
- Initial work units: Trolley, Kg, Hr, Quintal, Kattha, Bigha, Day and Bora; custom units may be added later.
- Historical work records retain snapshots of unit label/code, quantity, rate and amount.
- Contractor team membership can vary by day.
- Attendance, work details, Party references, wage calculations and payment records must work offline.
- Local data remains the operational source for the offline-first app.
- Core manual attendance must not depend on cloud access.
- Advanced check-in/check-out and automatic time-based calculation remain planned Pro capabilities in the Stage 1 baseline.

---

## 10. Decisions confirmed in Stage 2

| Area | Confirmed decision |
|---|---|
| Attendance overview | Compact worker row/list instead of large worker cards |
| Worker row | Name, marked status, attendance/wage type, rate and expand chevron |
| Row details | Expand/collapse additional worker details; exact contents still open |
| Multi-select | Long-press a row to enter selection mode; select multiple workers |
| Bulk action | Mark Attendance for selected workers |
| Activities list | Remove Activities list from Attendance overview |
| Confirmation UI | Slide-up bottom sheet; explicit confirmation required before saving |
| Form title | Worker name for single worker; Mark Attendance for multiple workers |
| Form subtitle | Selected worker count |
| Form fields | Date, Attendance Type, Wage Rate This Day, Season / Activity (Crop), Note |
| Date | Defaults to today; calendar icon opens date selection |
| Attendance types | Present, Half Day, Absent |
| Crop/activity | Select from active crop list |
| Note | Optional |
| Bulk shared values | Date, attendance type, crop/activity and note apply to all selected workers |
| Bulk wage values | Wage rate remains worker-specific |
| History | Separate page with top summary and By Day / By Worker tabs |
| Add Worker | Add existing Party as Worker or create a new Party with Worker role |
| Payment entry points | Attendance and Party Ledger; both use the same Payment Record |

## 11. Open decisions — do not assume

The following details still require owner confirmation:

1. Exact contents of the expanded worker row.
2. How date navigation and the marked/wage/pending summaries are arranged on the compact Attendance page.
3. Long-press selection gesture priority, selected-row interaction and how selection mode exits.
4. Exact per-worker wage editor layout inside the bulk confirmation sheet.
5. Wage Rate This Day behavior for Daily Wage, Enter Wage Each Day, Attendance Only and Quantity × Rate.
6. Half Day wage calculation rule.
7. Whether Season / Activity (Crop) is optional in all cases and the exact no-selection behavior.
8. Attendance History summary date range and filters.
9. Exact By Day and By Worker list/detail layouts, sorting and filters.
10. Add Worker screen layout and exact Worker Wage Settings placement.
11. How Absent attendance affects wage accrual/payable creation.
12. Whether the History summary's Total Workers means workers in the selected period or all registered workers.

Do not treat this document as implementation authorization. Implementation begins only after the relevant Attendance planning decisions are completed and the specification is explicitly locked.
