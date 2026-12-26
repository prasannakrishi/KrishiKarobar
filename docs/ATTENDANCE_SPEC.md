<!-- Migrated and adapted for KrishiKarobar Stage 1 planning. Source authority: approved planning baseline. -->
# Attendance & Labour Management Specification

**Status:** Approved design baseline — 2026-12-17  
**Scope:** Product and UI/functional design only. This is not an implementation-complete claim.

## 1. Purpose

Attendance manages who worked, what work was completed, how work quantity/time is measured, how wages become payable, and how payments settle those payables. It supports individual workers and contractor-led daily teams.

## 2. Main screens

1. **Attendance:** selected date navigation, marked-worker count, wage total, pending wage total, daily worker/work cards, History, and Add Worker.
2. **Choose Party:** select an existing Party, search, or create a new Party with the Worker role. Existing Party records must be reused.
3. **Worker Settings:** link to Party, select wage type, configure default rate/unit or standard hours where applicable, and add a note.
4. **Mark Attendance / Work Entry:** date, attendance status, additional participants where applicable, work details, quantity/unit/rate, optional crop/activity link, note, and save.
5. **History and wage/payment views:** browse past attendance/work and see payable, paid, partial, and outstanding balances.

There is no separate empty-state screen. When no workers are listed, show the normal Attendance page with an empty list and the Add Worker action.

## 3. Party and worker identity

- Party Master is the single source of identity.
- A Party can have multiple roles, including Worker and Contractor. Employee and Worker remain distinct roles.
- Adding a worker from Attendance creates or links a Party with the Worker role; never create a duplicate standalone worker identity.
- Existing Party details and role information are reused.
- Worker settings are role-specific configuration linked to the Party ID, not a second identity record.

## 4. Attendance statuses

Current statuses:
- **Present**
- **Absent**

Paid Leave and Unpaid Leave are excluded from the current design. Leave may be considered as a separate future feature if required.

## 5. Wage types

Exactly four wage configurations are in the current design:

1. **Daily Wage:** use the configured daily rate, adjusted by the applicable attendance fraction/rule.
2. **Enter Wage Each Day:** enter the amount for each attendance/work day.
3. **Attendance Only:** count attendance/work days without creating a wage amount from the attendance setting.
4. **Quantity × Rate:** calculate variable work from a quantity and a rate.

By Weight, Hourly, and Overtime are not separate wage types. They use Quantity × Rate.

Formula:

`Total = Quantity × Rate`

Examples:
- Weight: 500 Kg × NPR 2/Kg.
- Hourly work: 8 Hr × NPR 100/Hr.
- Overtime: 2 Hr × NPR 100/Hr.
- Contract work: 4 Trolley × NPR 800/Trolley.

## 6. Units

Initial units:
- Trolley
- Kg
- Hr
- Quintal
- Kattha
- Bigha
- Day
- Bora

Users can add and reuse custom units later. Store the unit label/code, quantity, rate, and calculated amount on each saved work record so future unit catalogue edits do not alter historical records.

## 7. Contractor and multiple-worker work

- A contractor/team leader is selected as the main Party and payable Party.
- For each day's work, select the actual people who participated. Do not assume a permanent fixed team; the contractor may bring a different number of people each day.
- Each participating person's attendance is recorded individually.
- Work details and the total contract amount are recorded once.
- The total wage/payable is added to the contractor's Party account only. Team members do not receive separate payables for that contract record.
- **Equally Divided** is an optional toggle. When ON, display the total divided by the number of participating people as an informational per-person share. It does not split the payable or create individual wage liabilities.
- When OFF, show the total contract amount without the equal-share calculation.

Example: Kamal brings three other workers (four participants total) to load manure. One trolley at NPR 800 per trolley creates a total contract amount of NPR 800 payable to Kamal. All four people's attendance is recorded. If Equally Divided is ON, show NPR 200 per person as an informational share; the payable remains NPR 800 to Kamal.

## 8. Check-in, check-out, and working time

- Check-in and Check-out are supported as part of the attendance record.
- Design for one check-in, one check-out, and one break entry per attendance record.
- Net working time may be calculated from check-in/check-out less the break.
- Multiple time entries are not required.
- A separate time-edit history is not required.
- Advanced check-in/out and automatic time-based calculation are planned as Pro capabilities. Keep the record design extensible without requiring a future schema replacement.
- Hourly wage and overtime amounts are entered/calculated through Quantity × Rate using Hr as the unit; they are not separate wage types.

## 9. Farm work context

A work record may link to:
- Farm
- Season / production cycle
- Crop or production activity
- Operational task / work description

This supports labour-cost reporting by Farm, Season, Crop, and activity.

## 10. Wage payable and payment

- Saving attendance/work may create a wage accrual/payable.
- Saving attendance does not mean the worker/contractor has been paid.
- Payment is recorded separately and linked to the payable Party and relevant outstanding amount.
- Support Pending, Partial Paid, and Paid balances.
- For contractor work, settle the contractor's payable; do not pay participating team members individually from that same contract record.
- Prevent duplicate expense/payment recognition in financial reports and Party Ledger.

## 11. Offline and subscription behaviour

- Attendance, work details, Party references, wage calculations, and payment records must be usable offline.
- Local data is the operational source for the offline-first app.
- Paid cloud sync/backup follows the approved subscription architecture.
- Pro gates the planned advanced check-in/check-out and automatic time-based capabilities. Do not make core manual attendance dependent on cloud access.

## 12. Attendance overview UI

The Attendance page includes:
- Date navigation (previous / selected / next date).
- Marked worker count.
- Wage total and pending wage total.
- Worker/work cards with attendance status, work summary, and wage/payment state.
- History action.
- Add Worker action.

The screen must not show a separate empty-state page. Use the same screen and keep Add Worker available when the list is empty.

## 13. Out of scope / explicitly excluded

- Paid Leave and Unpaid Leave statuses.
- Separate Empty State screen.
- Separate By Weight wage type.
- Separate Hourly wage type.
- Separate Overtime wage type.
- Multiple check-in/check-out time entries.
- Separate time-edit history.
- Automatic creation of individual team-member payables for a contractor's single contract amount.

## 14. Acceptance criteria

- Worker identities always resolve to Party Master records.
- A Party can be both Worker and Contractor without duplicate identity.
- Present and Absent are the only current attendance statuses.
- The normal Attendance screen remains usable with zero workers.
- The four wage configurations are available as specified.
- Weight, hours, and overtime all use Quantity × Rate.
- Predefined and custom units can be used, and historical records retain their saved unit/rate/quantity.
- Contractor team membership can vary by day; each participant's attendance is recorded.
- Contractor work amount is payable only to the main contractor Party.
- Equally Divided is informational and never creates separate member payables.
- Check-in/check-out supports one pair and one break entry; no multiple time entries or separate edit history.
- Wage accrual and payment remain separate and Party Ledger balances are consistent.
- Core attendance and wage workflows remain offline-capable.
