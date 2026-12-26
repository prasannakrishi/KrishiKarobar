# Parties, Workforce and Attendance

**Status:** Party and Stage 2 Attendance baseline — 2026-12-26.

## Shared Party master
Use one Party master for people and businesses. Roles may include Customer, Supplier, Employee, Worker, Contractor, Service Provider, Landowner and Other. A Party may have multiple roles; do not create duplicate records for the same counterparty. Employee (regular staff) and Worker (daily/hourly/job-based labour) remain distinct classifications.

All Party identities, roles, balances, attendance and transaction history are scoped to the active Book. Switching Books must not leak or combine Party data. Financial/attendance records reference stable Party IDs.

## Contacts
- Device contacts are optional local import; request permission only after the user chooses Import from Contacts.
- Google Contacts is a separate paid/entitlement-gated integration requiring explicit OAuth scope consent. Google sign-in alone does not grant contact access.
- Imported contacts become local Party records and remain usable offline.
- Match existing Parties before creating a new one. Never overwrite manually maintained fields without confirmation.
- Denying/revoking contact permission must not block manual Party creation or delete Party/history.
- Party screen tabs: All, Income, Expenses. A Party appears in transaction tabs only if matching transactions exist; no-transaction Parties remain in All.
- Filters: Role, Transaction type, Status and Balance. No Season-wise Party filter. Add action offers Create New Party and Import from Contacts.

## Attendance navigation and overview
Attendance is standalone, accessible from Home Quick Actions and the hamburger drawer, and may be assigned to a configurable primary slot. It is not nested under Sites/Activities. Worker list is compact; show name, selected-date status, wage configuration/rate and expand/collapse affordance. Long-press enters multi-select; further taps select workers. Bulk Mark Attendance shows selected count. Gesture priority between long-press selection and row expand/collapse, and selection exit behavior, remain open.
Keep Add Worker available even when no workers exist. Opening/editing a form does not save attendance. Date defaults to today and is changeable. Current statuses: Present and Absent; Paid Leave and Unpaid Leave are excluded from the current baseline.

## Wage configurations
- Daily Wage.
- Enter Wage Each Day.
- Attendance Only.
- Quantity × Rate (weight, hours, overtime, measured or job work).
Overtime is recorded as hours under Quantity × Rate, not as a separate wage type. Snapshot quantity, rate, unit and calculated amount on saved work records. Attendance Only must not silently create a wage amount. Half Day calculation remains open.

## Contractor/team work
Record the main contractor Party and actual participating worker Parties for each daily work record. Record attendance individually. Contract amount is payable only to the main contractor. Optional Equally Divided display is informational and does not create individual worker payables.

## Payment and offline
Attendance/work creates wage payable/accrual according to configured wage rules; payment is separate and settles the Party payable. Both payment entry points use the same underlying Payment Record. Attendance, labour, Party references, wage calculations and payments work offline.
