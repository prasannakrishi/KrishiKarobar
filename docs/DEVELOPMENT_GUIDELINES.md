<!-- Migrated and adapted for KrishiKarobar Stage 1 planning. Source authority: approved planning baseline. -->
# Development Guidelines

## 1. General rules

- Keep the application offline-first.
- Use Drift + SQLite as the only primary local business-data database.
- Use Supabase as the cloud backend; do not introduce Firebase Auth or Firestore without a new accepted architecture decision.
- Keep Firebase Cloud Messaging isolated as the approved push-notification provider.
- Keep one Flutter app and one codebase for Free, Basic, Pro, Max, and Ultra.
- Preserve Organization and workspace isolation from the first implementation.
- Prefer small, reviewable, file-by-file changes.
- Do not perform unrelated refactors while implementing a feature or bug fix.
- Do not claim a feature is complete without verification evidence.

## 2. Architecture boundaries

- GetX controllers manage presentation state and call use cases.
- Use cases contain application workflows.
- Domain entities and repository contracts must not depend on Flutter, Drift, SQLite, Supabase, or Firebase.
- Local data sources encapsulate Drift queries and SQLite migrations.
- Remote data sources encapsulate Supabase Auth, PostgreSQL Data API/RPC, Edge Functions, and Storage.
- FCM is accessed through a notification abstraction.
- Business rules and calculations must not be embedded in widgets.
- Keep plan entitlements and permission checks centralized.

## 3. Local-first behavior

- Read application data from local Drift repositories.
- Persist local changes and sync-queue operations in the same SQLite transaction.
- Persist local changes before attempting network synchronization.
- Keep Free users independent of authentication and network access.
- Do not delete local data on logout, expiry, or downgrade.
- Make Drift schema migrations explicit, versioned, and tested.
- Maintain separate migration scripts for PostgreSQL; do not assume SQLite migrations can be reused unchanged.

## 4. Supabase and security

- Enable and test RLS on every tenant-owned table exposed to the client.
- Never put service-role or database-owner secrets in the Flutter app.
- Treat the client-provided Organization ID as a selector, not proof of authorization.
- Use PostgreSQL constraints/transactions for data integrity and Edge Functions only for trusted workflows that need server-side orchestration or secrets.
- Keep SQL migrations, RLS policies, indexes, and database functions under version control.
- Test authorization with multiple Organizations and user roles.

## 5. Cost discipline

- Prefer local Supabase CLI development to always-on hosted development environments where practical.
- Avoid unnecessary hosted projects, polling, duplicate uploads, oversized images, and unindexed queries.
- Measure database, storage, egress, and function usage before selecting a paid tier.
- Do not use Supabase Free as a production availability guarantee; review current pause, backup, and quota behavior before launch.
- Keep optional integrations (SMS, WhatsApp, advanced analytics) out of the critical path until their business value and recurring cost are approved.

## 6. Code quality

- Use null safety and clear, consistent naming.
- Keep functions focused and avoid duplicated business logic.
- Add tests for calculations, validation, repositories, Drift migrations, PostgreSQL migrations/RLS, and sync behavior.
- Run formatter, analyzer, and relevant tests for changed code.
- Never commit generated secrets or machine-specific configuration.

## 7. Git workflow

- Use descriptive feature branches for substantial work.
- Keep commits focused and use imperative commit messages.
- Do not force-push shared branches without explicit approval.
- Review the diff before committing.
- Keep `main` releasable; use pull requests for risky or cross-cutting changes.

## 8. Documentation

Update the relevant document whenever a confirmed architecture, schema, entitlement, or workflow decision changes. Mark unresolved decisions as open; do not turn assumptions into approved requirements.

## 9. App setup and reusable form components
- Implement the wizard as a feature module with separate presentation, domain, and data responsibilities, using the existing GetX and Drift/SQLite architecture.
- Build reusable configurable widgets for text/number input, searchable select, multi-select, Nepal address cascade, measurement-with-unit, optional date range, review sections, and wizard navigation.
- Drive agricultural activity categories and activity-specific fields from versioned configuration/schema definitions, not large hardcoded conditional widgets.
- Reuse signup-owned profile fields; do not duplicate them in setup.
- Bundle/maintain Nepal address data locally so cascading selection works offline.
- Preserve each measurement's entered value and unit code.
- Persist progress and test app-restart resume, validation, migration, and idempotent completion.
- Do not add Google Maps/GPS or employee/headcount setup fields to the current local wizard.
