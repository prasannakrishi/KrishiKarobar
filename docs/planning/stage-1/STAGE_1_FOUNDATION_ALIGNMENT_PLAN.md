<!-- Migrated and adapted for KrishiKarobar Stage 1 planning. Source authority: approved planning baseline. -->
# Stage 1 Foundation Implementation Alignment Plan

**Status:** Approved architecture; implementation alignment work required  
**Audit date:** 2026-12-18  
**Applies to:** `planning-stage-1` (planning authority) and `implementation-stage-1` (implementation target)

## 1. Authority and scope

The latest approved domain authority is `DOMAIN_ARCHITECTURE.md` and revised ADR-020:

```text
Workspace (Organization OR Individual)
  └── Site (Farm / Land / Plot, where applicable)
        └── Season / Production Cycle (active Crop / Product / Batch)
              ├── Type-specific operations and logs
              ├── Shared financial records
              ├── Inputs / inventory
              ├── Production / output
              └── Sales and settlement
```

The implementation branch must follow the planning branch's approved specifications. Existing Flutter code is not to be overwritten wholesale. Preserve working offline-first behavior, local profile selection/PIN, repository boundaries, and existing Farm CRUD while aligning their domain meaning. Do not add cloud authentication or sync as a prerequisite for local use.

## 2. Audit findings from current implementation branch

This is a source inspection, not a runtime verification. No `flutter analyze`, `flutter test`, database migration execution, or Android build was run as part of this audit.

| Area | Current code evidence | Alignment gap |
|---|---|---|
| Workspace type | `Workspace` has `id`, `name`, `localOwnerId`, `createdAt`; `Workspaces` table has no type | Persist `individual` or `organization` as the Workspace type |
| Individual identity | `LocalProfile.id` and `Workspace.localOwnerId` are independently generated | Define one canonical Individual principal mapping; do not create duplicate owner identities. Keep profile/login identity distinct only where it represents an actual authenticated user or organization member |
| Organization membership | No membership/role model in the inspected local schema | Keep organization owner and authorized members conceptually distinct; add only the local foundation needed by approved Stage 1 scope |
| Site | Current domain/repository/UI use `Farm` and `FarmRepository` | Establish Site as the logical location boundary. Farm may remain a physical/display implementation name where useful, with explicit mapping; avoid a risky rename-only refactor |
| Land / Plot | Tables exist; comments describe them as schema-only; no inspected repository/UI | Treat as optional physical subdivisions, not mandatory for every Site |
| Season / Production Cycle | No Season/ProductionCycle table, entity, repository or feature found in inspected source tree | Add a generalized cycle model linked to Workspace and Site; allow multiple concurrent cycles per Site |
| Production type | Existing farm-oriented assumptions | Support crop, dairy, livestock, poultry, aquaculture, orchard, nursery and service workflows without crop-only required fields in the shared cycle |
| Transactions | No operational/financial transaction modules in current inspected implementation | Plan Workspace-, Site- and Season-scoped records; Season attribution is optional when business meaning is shared overhead |
| App Setup | Current setup route is a lightweight PIN/setup-completion flow; no guided activity-driven wizard was found | Implement the approved resumable offline wizard, reusing signup data |
| Setup terminology | `APP_SETUP_SPEC.md` uses `personal_farm` and farm-only wording | Reconcile to Workspace types `individual` / `organization`; distinguish Site configuration from Workspace identity |
| Documentation status | Implementation status and roadmap contain older terminology and historical verification statements | Update status to match current source evidence; do not claim tests/builds passed without fresh recorded output |

## 3. Required changes, in priority order

### P0 — Domain and local database foundation

1. Add Workspace type: `individual` or `organization`; validate and persist it.
2. Define canonical Individual principal/profile relationship. For a local-only Individual workspace, allow a local principal without mandatory login. Avoid generating a second owner identity for the same person.
3. For Organization workspaces, keep Organization as owner and model authorized app users through membership/role concepts when required; do not turn every member into a separate owner Workspace.
4. Introduce the logical Site boundary. Map the existing Farm implementation deliberately rather than performing a blind rename. Preserve existing Farm records and CRUD behavior.
5. Keep Land and Plot optional under Site/Farm; non-land sites (dairy shed, poultry unit, pond, barn, greenhouse, nursery, etc.) must work without them.
6. Add Season / ProductionCycle with stable ID, workspace ID, site ID, production type, product/crop/batch context, name, dates, status and type-specific configuration. Enforce same-Workspace/Site references and support multiple active cycles per Site.
7. Add schema version increment, migration path, indexes, constraints, generated Drift code and tests. Development/test database reset is allowed only after confirming the data is disposable; never silently reset real user/financial data.

### P1 — Setup foundation

1. Replace the incomplete setup path with the approved guided, offline, resumable App Setup.
2. Use Workspace type values `individual` and `organization`; do not use `personal_farm` as a Workspace type.
3. Reuse signup/profile fields; do not ask for owner/contact/organization details again.
4. Include activity category multi-select and configuration-driven activity forms.
5. Include Nepal address hierarchy, per-measurement units, currency (NPR default but selectable), optional fiscal-year range, payment-method multi-select and regional preferences.
6. Persist draft/current step/schema version locally; resume after restart; make final initialization transactional and idempotent.
7. Do not force Land/Plot on non-land production or add excluded Maps/GPS/polygon/headcount setup fields.

### P2 — Core domain module readiness

After P0 and P1 are stable, implement the shared Party master with multiple roles, Season-linked operations, attendance/labour, and shared financial capabilities according to their dedicated specifications. Employee and Worker remain distinct roles; one Party may have multiple roles. Party lists have no Season-wise filter. Shared overhead transactions may be Workspace- or Site-scoped rather than forced onto a Season.

## 4. Implementation sequence and acceptance gates

| Order | Work package | Acceptance gate |
|---|---|---|
| 1 | Workspace type and principal identity | Individual and Organization workspaces persist correctly offline; no duplicate Individual owner identity |
| 2 | Site mapping and optional Land/Plot | Existing Farm CRUD/data remains usable; non-land Site can be created without Land/Plot |
| 3 | Season / Production Cycle | Multiple concurrent cycles per Site; crop and non-crop types supported; referential integrity tested |
| 4 | Drift migration and repository tests | Fresh install and upgrade paths pass; constraints/indexes verified; no data loss in preservation tests |
| 5 | Guided App Setup | All approved steps work offline, resume after restart and complete idempotently |
| 6 | Documentation/status reconciliation | Planning and implementation docs agree with actual code; no stale hierarchy or false verification claims |
| 7 | Regression verification | `flutter pub get`, code generation, `flutter analyze`, `flutter test`, Android build and manual offline/restart checks recorded |

## 5. Documentation reconciliation required

Update these documents in both branches when their relevant sections are changed:

- `DOMAIN_ARCHITECTURE.md`: canonical model; no conflicting hierarchy.
- `DATA_MODEL.md`: Workspace type, principal identity, Site/Farm mapping, optional Land/Plot, Season and scoped records.
- `DECISIONS.md`: revised ADR-020 remains authoritative; mark ADR-014's old hierarchy as superseded/historical, not an active competing decision.
- `APP_SETUP_SPEC.md`: replace `personal_farm` Workspace type with `individual`; align setup language to Workspace and Site.
- `ROADMAP.md`: Stage 1 ordering and checkboxes reflect actual implementation, not planned intent.
- `IMPLEMENTATION_STATUS.md`: accurately distinguish source implemented, tests written, tests run, and device verified. Do not retain old 73/73 or other pass claims unless reproduced on the current commit.

## 6. Non-goals and safety constraints

- Do not rewrite the app or replace Drift/GetX/Clean Architecture without an approved reason.
- Do not delete existing Farm code merely to rename it Site.
- Do not introduce mandatory login, internet, cloud sync, or subscription checks into Free local workflows.
- Do not hardcode unapproved plan quotas.
- Do not implement all future Party/Finance/IoT/Cloud modules as part of P0.
- Do not clear any database without confirming it contains only disposable development/test data.
- Keep changes focused, incremental, tested and committed to `implementation-stage-1`. Do not push implementation changes to `main`.

## 7. Audit limitation

The findings above are based on repository source/document inspection on 2026-12-18. They are not a claim that every file or runtime path has been exhaustively tested. The implementation agent must inspect the latest checked-out branch before editing and update this plan/status with any evidence that changes the findings.
