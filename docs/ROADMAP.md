# Delivery Roadmap and Verification

## Status vocabulary
- **Planned:** approved scope, no implementation claim.
- **Implemented (unverified):** code is reported/observed but required checks have not passed.
- **Tested:** specified tests/commands passed; scope and evidence recorded.
- **Verified:** implementation, tests, build and relevant device/offline checks passed and reviewed.
- **Blocked:** dependency or unresolved decision prevents completion.

Never infer implementation status from a planning document or commit existence alone.

## Known repository milestones (historical reports; re-audit before relying)
- Stage 1 Drift/local account/onboarding work was reported on implementation branches; current branch must be re-audited before asserting verification.
- Common UI Material 3 foundation was merged into dev (reported commit 1e1f3ecef7bdab118057f06f87a409c6ec00e17e).
- UPage, UPageAppBar and UPageStateHandler were added on dev (reported commit 60e56801d3e1043ed834b4e26b2397287e49e203).
- Stage 2 planning specifications were synchronized to dev (reported commit b333a03b3669f2c9fedc0134178455fcf83bbb08).
- Documentation was previously moved under docs/ (commit 00994bef8858a5c0aec86034d21d61d617cd855e).
- Prior common UI review flagged dynamic page-type resolution, More overflow grouping, SafeArea configurability and keyboard insets. These are audit checkpoints, not confirmed current defects.
- Stage 2 Sites, Records, Parties, Attendance and Crop Master work must be verified independently before marked complete.

## Required stage gate
1. Approve planning/locked requirements.
2. Implement the approved scope.
3. Run formatter, flutter analyze, relevant unit/widget/database tests and Android build where available.
4. Review affected UI on device/emulator and test offline persistence for local-first workflows.
5. Record exact branch, commit, command, date and outcome here.
6. Merge to dev only after local verification and approval; complete integration checks before the next stage.

## Current verification register
No fresh full-project analyzer, test suite, Android build or device verification was executed as part of this documentation-only consolidation. Do not mark code features newly verified from this commit.

## Re-audit checklist
- Dynamic main-page vs normal-page resolution from navigation registration.
- Notification action ordering and More overflow grouping.
- UPageStateHandler SafeArea and keyboard inset behavior.
- Crop form centered camera-only empty image placeholder and Crop Master boundaries.
- Book scoping across repositories, navigation, Party, Attendance and financial summaries.
- Records Book-wide summary, tabs, month grouping and absence of Season filter.
- Offline persistence, Drift migration integrity and backup recovery.
