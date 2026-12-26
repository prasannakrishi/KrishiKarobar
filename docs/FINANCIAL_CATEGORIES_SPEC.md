<!-- Migrated and adapted for KrishiKarobar Stage 1 planning. Source authority: approved planning baseline. -->
# Financial Categories and Entry Design Specification

**Status:** Approved design baseline — 2026-12-16  
**Scope:** Income and Expense entry categorization and shared Party references.

## 1. Income categories

The approved top-level Income categories are:
- Sales
- Subsidy
- Other

Keep this list simple at the top level. More detailed sale/product information belongs in the transaction's relevant fields or future configurable subcategories, not in an unapproved expansion of the top-level Income category list.

## 2. Expense categories

Expense entry uses the approved 23-category catalogue already defined for the application. Preserve the catalogue's existing labels and order; do not invent replacement categories or silently consolidate them. Confirmed examples from the approved catalogue include:
- Fertiliser
- Seeds
- Land Preparation
- Manure / Compost
- Pesticide / Sprays
- Irrigation — Water
- Irrigation — Power
- Labour — Daily Wage
- Labour — Fixed job
- Harvesting
- Threshing

The remaining catalogue entries must be retained from the existing approved application/source catalogue when updating implementation. This document intentionally does not guess missing labels.

## 3. Shared transaction fields

Income and Expense records should reference a Party by stable Party ID where a counterparty is involved. Party selection is optional only for transaction types where no external counterparty exists. The entry flow must support searching existing Parties, selecting/importing a device/Google contact according to entitlement, and creating a new Party inline.

## 4. Accounting separation

Keep the original Income/Expense transaction distinct from its settlement/payment records. A partial payment must not rewrite the original transaction amount. Outstanding receivable/payable and payment history should be derived from linked financial records under the common ledger rules.

## 5. Season relationship

Season association is applied to the transaction only when the transaction is genuinely related to a production cycle. Sales and income can continue after production operations are marked complete. Do not impose a Party-level Season filter.

## 6. Acceptance criteria

- Income top-level categories are Sales, Subsidy, Other.
- Expense uses the existing approved 23-category catalogue without label drift.
- Transactions reference a Party ID rather than duplicate Party details.
- Party selection/import/inline creation is available in applicable Income and Expense forms.
- Payment settlement is recorded separately from the original transaction.
