# Stage 2.3 — Records Module Implementation

**Implementation branch:** `stage-2/record_implement`  
**Base:** latest `dev` at branch creation (`4d4db35ed887aabf3616c50e1ce528ebbcae65a4`)  
**Status:** In progress

## Scope locked for this implementation

- Records is a workspace-wide financial ledger; it is not scoped to the currently selected Site.
- Dashboard summary: Profit, Income, Expense, and Record Count, with a Reports navigation action.
- Ledger tabs: All, Income, Expense.
- Records are grouped by transaction month; month groups are collapsible.
- Create Income and Create Expense are separate entry flows.
- Filters include date range/date presets and payment status. There is no Season filter.
- Transactions may optionally reference a production Season only when genuinely related to it.
- Party is referenced by stable Party ID where a counterparty exists; Party selection supports existing, inline creation, and contact import where available.
- Original transaction value is immutable with respect to settlement activity. Partial payments are separate settlement rows, and outstanding balance is derived from the linked payments.
- Income categories are Sales, Subsidy, Other.
- Expense categories must use the existing approved 23-category catalogue without inventing, renaming, or silently consolidating labels.

## Architecture rules

- Feature-first Clean Architecture: domain entities/contracts/use cases, data sources/repositories, presentation controllers/pages/widgets.
- GetX controllers coordinate presentation state only; financial calculations and persistence belong in domain/data layers.
- Drift/SQLite is the primary local source of truth. Core records workflows must work offline.
- Monetary values are stored as integer minor units (paisa), never binary floating point.
- Record + settlement writes must be transactional.
- Keep Site, Party, Season, and Workspace references as stable IDs. Do not duplicate Party identity or create a second ledger per Site.
- Reuse existing common fields, buttons, date controls, empty states, theme, localization and app shell.
- Do not modify `dev`, `main`, or other feature branches. All implementation commits target this branch only.

## Important baseline dependency

This branch is intentionally created from latest `dev`. At branch creation, latest `dev` did not contain the Sites module implementation or a Party/Season database schema. The Records feature must therefore keep its domain boundaries independent and avoid importing code from the unmerged Sites implementation. Integrations must use stable IDs and be completed when their owning modules/schema are available; do not copy or merge another branch's code into this branch implicitly.

## Acceptance criteria

1. Dashboard totals are calculated from the full workspace ledger and the selected date context, not from a single Site.
2. Income and Expense tabs show only their respective record types; All shows both.
3. Month groups can expand/collapse and show transaction rows in date order.
4. Date and payment-status filters work together; no Season filter is present.
5. Income and Expense forms validate required values and preserve exact minor-unit amounts.
6. Payment entries support full and partial settlement without changing the original transaction amount.
7. Outstanding amount/status is derived from transaction total minus valid linked payments.
8. Records and payments persist locally and remain available offline.
9. Related record/payment writes are atomic; migration preserves existing database content.
10. UI uses shared app components and supports the existing app theme and localization conventions.
11. Tests cover calculations, validation, repository persistence, filtering, and migrations.
12. `flutter analyze` and relevant tests pass before this branch is considered ready for integration.
