# KrishiKarobar Git Branching Strategy

## 1. Executive Summary

This document defines the official Git branching strategy for **KrishiKarobar**. To maintain clean architectural boundaries and facilitate parallel workstreams between planning and implementation, KrishiKarobar uses a strict **four-branch permanent architecture** augmented by temporary **stage-wise working branches**.

---

## 2. Permanent Branch Architecture

The repository maintains exactly four primary permanent branches. No additional permanent integration branches (e.g., `develop`, `phase-1`, `release`) shall be created.

| Branch Name | Primary Purpose | Development Directives |
| :--- | :--- | :--- |
| `main` | Production-ready source code | Contains only approved and verified release builds. **No direct commits.** |
| `dev` | Primary integration branch | Receives completed and tested stage implementations. Used for regression & integration testing. |
| `planning` | Architecture & planning workstream | Base branch for stage-wise requirements, specifications, and architecture decisions. |
| `implementation` | Application development workstream | Base branch for stage-wise application code development. |

---

## 3. Stage-Wise Working Branches

For each stage of development, temporary working branches are created under the respective workstream namespaces:

### Planning Branches
- `planning/stage-1`
- `planning/stage-2`
- `planning/stage-3`
- ... (continue sequentially per stage)

### Implementation Branches
- `implementation/stage-1`
- `implementation/stage-2`
- `implementation/stage-3`
- ... (continue sequentially per stage)

---

## 4. Development Lifecycle & Stage Progression

```
  [ planning/stage-N ]
           │
           ▼ (Approve Planning)
  [ implementation/stage-N ]
           │
           ▼ (Testing & Verification)
        [ dev ]
           │
           ▼ (Release Build Verification)
       [ main ]
```

### Stage Execution Workflow
1. **Planning Phase**:
   - Create branch `planning/stage-N` from `planning`.
   - Formulate requirements, architecture, data schemas, API contracts, and specifications.
   - Review and formally approve the Stage N specification.
   - Merge `planning/stage-N` into `planning`.

2. **Implementation Phase**:
   - Create branch `implementation/stage-N` from `implementation` (or latest `dev` baseline).
   - Implement features adhering strictly to the approved Stage N specification.
   - Run unit, widget, and integration tests.

3. **Integration Phase**:
   - Synchronize `implementation/stage-N` with the latest `dev` branch.
   - Submit a pull request to merge `implementation/stage-N` into `dev`.
   - Run regression and integration tests on `dev`.

### Parallel Stage Workflow Rules
- Planning for Stage $(N+1)$ (`planning/stage-2`) may proceed on its dedicated branch while Stage $N$ (`implementation/stage-1`) is being implemented or tested on `dev`.
- Stage $(N+1)$ implementation (`implementation/stage-2`) may begin once `planning/stage-2` is approved.
- **Merge Order Guardrail**: Stage $(N+1)$ implementation **must not** be merged into `dev` until Stage $N$ integration testing on `dev` is complete and approved.
- Before merging into `dev`, implementation branches must pull/rebase against the latest `dev` baseline to resolve potential conflicts.

---

## 5. Branch Governance & Rules

- **Planning Approval Prerequisite**: Implementation for any stage must not start until its stage planning is approved.
- **Specification Compliance**: Code implementation must adhere strictly to the approved stage specification.
- **Stage Isolation**: Never mix unrelated stages in a single implementation branch.
- **Clean History**: Use atomic, descriptive commit messages. Do not force-push shared branches.
- **No Direct Commits**: Direct commits to `main` and `dev` are strictly prohibited. All changes enter via reviewed pull requests.

---

## 6. Release Workflow

Release builds are prepared directly from `dev` for publication to `main`.

### Pre-Release Checklist
1. All target stage implementations merged and verified on `dev`.
2. Regression test suite passes 100%.
3. Static code analysis (`flutter analyze`) returns 0 errors/warnings.
4. Release notes and documentation are updated.
5. Create version tag (e.g., `v1.0.0`) on `main` upon release merge.

---

## 7. Recommended Branch Protection Rules (GitHub)

- **`main`**:
  - Require pull request before merging.
  - Require status checks to pass before merging.
  - Restrict who can push to matching branches.
- **`dev`**:
  - Require pull request review.
  - Require passing CI/CD status checks (analyzer & automated test suite).
