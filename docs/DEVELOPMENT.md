# Development and Git Workflow

## Branch policy
- `main` is production only; `dev` is the integration branch.
- Planning, implementation, test and bug-fix branches are normally children of latest `dev`; follow the owner's explicit instruction when they request direct work on an existing branch.
- Do not create parallel branches for a task when the owner explicitly asks to work directly on the current branch.
- Keep planning and implementation separate unless explicitly directed otherwise. Implementation starts after planning approval.
- Isolate parallel work; do not let multiple agents edit the same branch concurrently.
- Do not push to remote `dev` until the local work is verified. Do not force-push shared branches without explicit approval.
- Complete and approve a stage before moving to the next stage.

## Engineering standards
- Flutter + GetX; do not add a second state-management library.
- Use modular feature folders, Clean Architecture boundaries and repository contracts.
- Common UI/utilities must remain feature-agnostic.
- Add use cases for cross-repository or complex workflows; avoid unnecessary wrapper classes for trivial flows.
- Drift migrations are explicit, versioned and tested. Never reset real customer/financial data.
- Preserve stable IDs, historical transactions and audit context.
- Keep secrets, machine-specific files and generated artifacts out of commits unless explicitly required by project conventions.

## Page implementation rules
- Primary/root pages use the centralized main-page host and shared navigation shell.
- Secondary/detail/add/edit routes use normal-page presentation and must not render duplicate bottom navigation.
- Main-page presentation is resolved from navigation registration/route metadata, not permanently hard-coded in a feature.
- Reuse UPage, UPageAppBar and UPageStateHandler. Feature body widgets must not create nested Scaffold/AppBar/bottom navigation.
- Templates own layout/state presentation, not feature data fetching or business rules.

## Verification gate
Before merging implementation to `dev`, run and record:
1. `dart format` on changed Dart files.
2. `flutter analyze` (prefer full project; at minimum changed modules).
3. Relevant unit/widget/database tests (`flutter test`).
4. Android debug build where available.
5. Device/emulator UI checks for affected flows.
6. Offline behavior and data persistence checks for local-first features.

ROADMAP.md must state branch/commit, exact command, date and pass/fail result. A code inspection, successful commit or generated report is not verification.
