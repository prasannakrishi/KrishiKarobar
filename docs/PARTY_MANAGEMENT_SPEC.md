<!-- Migrated and adapted for KrishiKarobar Stage 1 planning. Source authority: approved planning baseline. -->
# Party Management Specification

**Status:** Approved design baseline — 2026-12-16  
**Scope:** Local-first Party master, contact import, transaction selection, and Party browsing. This document records product/design decisions; it does not claim implementation is complete.

## 1. Purpose

Maintain one reusable Party record for every person or business involved in farm operations or financial transactions. Party is a shared master record, not a synonym for Customer or Supplier.

## 2. Party roles

A Party may have multiple roles simultaneously. The initial role catalogue is:

- Customer
- Supplier
- Employee
- Worker
- Contractor
- Service Provider
- Landowner
- Other

Employee and Worker are distinct roles:
- **Employee:** regular staff, commonly paid by salary or another agreed employment arrangement.
- **Worker:** labour paid by daily wage, hourly wage, or job/work basis.

Role-specific details are stored separately from common Party identity data and are shown only when relevant. A Party can be both Customer and Supplier without creating duplicate master records.

## 3. Shared Party record

Common fields:

- Stable local Party ID
- Display name
- Phone number(s), where supported
- Address
- One or more roles
- Notes
- Active/inactive status
- Created/updated timestamps
- Optional external contact reference metadata

Do not put transaction-specific or season-specific values in the Party master. Role-specific profiles hold only the additional fields required by that role.

## 4. Contact integration

### Local / Free
- Import/select from Android device contacts.
- Contact permission is requested only when the user chooses the contact-import action.
- Party records are copied into the local KrishiKarobar database; the app must not depend on live phone-contact availability after import.
- Store a source contact reference where the platform provides a stable identifier.
- Contact access is optional; manual Party creation remains available.

### Pro / paid Google Contacts capability
- Provide Google Contacts integration only when the relevant paid entitlement is active and the user explicitly connects/authorizes the Google account.
- Do not assume that the app's Google sign-in automatically grants Google Contacts access.
- Imported data is still saved as a local Party record and remains usable offline.
- Define consent, scopes, refresh, revocation, and conflict behavior before implementing Google Contacts synchronization.

### Duplicate handling
- Before creating a Party from a contact, match existing records using available stable contact reference and normalized phone number; use name as a secondary review hint, not as the sole automatic identity key.
- If a match exists, offer/select the existing Party and allow adding a missing role.
- Never silently create a duplicate when a confident match exists.
- Contact import must not overwrite manually maintained Party fields without user confirmation.

## 5. Party selection in entries

Income and Expense entry forms must allow:
1. Search/select an existing Party.
2. Select/import a contact.
3. Create a new Party without abandoning the entry flow.

After selection, the transaction references the Party's stable ID. Do not copy a second independent Party record into each transaction. A Party selected from Contacts becomes a local Party record before the transaction is saved.

## 6. Party screen and navigation

- Page title: **Parties**.
- Top-right actions: notification icon and an Add (+) icon adjacent to it.
- Add (+) opens two actions: **Create New Party** and **Import from Contacts**.
- Search parties by name/phone.
- Main tabs: **All**, **Income**, **Expenses**.
- Provide a filter control on the Party screen.

### Tab inclusion rules
- **All:** every active or inactive Party according to the selected Status filter, including Parties with no transactions.
- **Income:** distinct Parties referenced by at least one Income transaction.
- **Expenses:** distinct Parties referenced by at least one Expense transaction.
- A Party used in both transaction types appears in both tabs.
- A Party with no transactions appears only in All until it is used in an entry.

### Filters
- Role: All roles or a selected role.
- Transaction: Income, Expense, Both, No transactions.
- Status: Active, Inactive.
- Balance: Receivable, Payable, Settled, where ledger data exists.

**There is no Season-wise Party filter.** Do not add one to the Party screen.

## 7. Party profile and financial history

A Party profile is the shared place to view its common details, assigned roles, and transaction/ledger history. Customer and Supplier are roles, not separate duplicate master records. Where a Party is both, show both receivable and payable positions distinctly; do not net them into one ambiguous balance.

The detailed ledger interaction and settlement rules should follow the common financial ledger specification.

## 8. Offline and sync rules

- Local Party data is stored in the approved local database and is available offline.
- Contact providers are import sources, not the source of truth for saved KrishiKarobar transactions.
- Cloud sync, where enabled by subscription, synchronizes Party records using stable IDs and the existing sync/conflict architecture.
- A missing/revoked phone or Google contact must not delete the corresponding Party or historical transactions.
- Contact permission denial must not block manual Party creation or normal income/expense entry.

## 9. Acceptance criteria

- One person/business can have multiple roles without duplicate Party records.
- Employee and Worker remain distinct roles.
- Party can be created manually or imported from permitted contacts.
- Existing Party matching is performed before import creates a new record.
- Entry forms can select an existing Party, import a contact, or create a Party inline.
- All / Income / Expenses tabs follow the rules above.
- Role, Transaction, Status, and Balance filters are available.
- No Season-wise Party filter exists.
- All core Party functions work offline after data is imported/saved.


## 10. Attendance and workforce linkage

Attendance and Worker Settings reuse this Party master. Adding a worker from Attendance must either select an existing Party or create a Party with the Worker role; it must not create an independent duplicate worker identity. Contractor is also a Party role and may coexist with Worker or other roles.

For contractor-led daily work, the attendance/work record references the contractor as the payable Party and separately references each participating worker Party. Each person's attendance is recorded, but the contract amount is payable to the contractor only. The optional Equally Divided setting is an informational per-person share calculation; it does not create individual payables.

See [ATTENDANCE_SPEC.md](ATTENDANCE_SPEC.md) for the full attendance and wage rules.
