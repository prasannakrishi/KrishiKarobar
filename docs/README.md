# KrishiKarobar Documentation

This is the single documentation directory. All Markdown files stay directly in `docs/`; do not create documentation subfolders.

## Canonical documents
| File | Scope |
|---|---|
| [DECISIONS.md](DECISIONS.md) | Accepted and superseded architecture/product decisions; authoritative decision history |
| [OPEN.md](OPEN.md) | Unresolved decisions only |
| [ARCHITECTURE.md](ARCHITECTURE.md) | Domain model, Book boundary, data model, offline/cloud/security architecture |
| [DEVELOPMENT.md](DEVELOPMENT.md) | Engineering standards, Git workflow and verification gates |
| [UI.md](UI.md) | Common UI, design system, navigation/page-template implementation rules |
| [ONBOARDING.md](ONBOARDING.md) | Welcome, local account, PIN, signup and optional Workspace setup |
| [APP.md](APP.md) | Main shell, navigation, Home, drawer, More and production-cycle context |
| [SITES.md](SITES.md) | Site/Farm list, form, details and lifecycle |
| [CROPS.md](CROPS.md) | Crop Master, seed catalogue and production-cycle boundary |
| [RECORDS.md](RECORDS.md) | Shared financial ledger, records, categories and settlement rules |
| [PEOPLE.md](PEOPLE.md) | Party master, contact import, attendance, labour and wages |
| [ROADMAP.md](ROADMAP.md) | Delivery status, evidence and implementation verification |

## Documentation policy
1. DECISIONS.md is authoritative for accepted decisions. A newer locked ADR supersedes older conflicting text.
2. OPEN.md contains only unresolved items. Never implement an unresolved assumption as if approved.
3. Module documents describe approved behavior; implementation status belongs in ROADMAP.md.
4. Planning text is not proof that code exists or works. Record exact verification commands and outcomes.
5. Merge overlapping planning, architecture, fix-summary and implementation-report documents into the canonical files above.
6. Keep all Markdown files directly in docs/. No documentation subfolders.
