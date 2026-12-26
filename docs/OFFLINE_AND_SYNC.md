<!-- Migrated and adapted for KrishiKarobar Stage 1 planning. Source authority: approved planning baseline. -->
# Offline-First and Cloud Synchronization

## 1. Source of truth

Drift + SQLite is the primary local application database for Free, Basic, Pro, Max, and Ultra. Screens read from local repositories. All user changes are persisted locally first; paid cloud synchronization runs as a background process.

Free users remain fully local and do not need to sign in. Supabase/PostgreSQL is the shared cloud source for paid Organizations, but it must not replace the local-first application workflow.

## 2. Local write transaction

For each operation:
1. Validate the operation locally.
2. In one SQLite transaction, persist the business record and its sync-queue operation (plus any required local projection changes).
3. Commit the transaction before attempting network work.
4. Update the UI from the local repository stream/query.
5. For an entitled paid workspace, enqueue or wake the background sync worker.
6. Mark the operation synced only after the server confirms acceptance.

A crash must not leave a saved record without its corresponding sync operation, or a sync operation without its intended local record.

## 3. Sync operation metadata

Each queued operation should have a stable operation ID, entity type, entity ID, Organization ID, operation type, payload or payload reference, local version, creation time, retry count, and sync state.

Recommended states: `Pending`, `Syncing`, `Synced`, `Failed`, `Conflict`.

Operations must be idempotent. Replaying the same operation ID must not create duplicate financial or operational records. Use stable client-generated UUIDs as cloud primary keys wherever possible.

## 4. Remote synchronization

- Use Supabase Auth access tokens for authenticated cloud requests.
- Use the Supabase Data API with RLS for ordinary authorized data access, or Edge Functions/RPC for operations requiring trusted multi-step logic.
- Do not expose service-role credentials in the client.
- Batch operations where practical while respecting transaction and payload limits.
- Use server-side transactions for related multi-row operations.
- Store server acknowledgements/version information locally so retries can be safely resumed.

## 5. Conflict handling

Define conflict behavior per entity and field. Do not apply a blanket last-write-wins policy to financial records. Preserve the server version, local version, and enough metadata for a user-visible resolution path when automatic merging is unsafe.

Use record versions and server-authoritative timestamps for cloud concurrency. Device time may be used for local operational dates but must not determine subscription validity.

## 6. Delete behavior

Use soft deletion or explicit tombstone operations for synchronized records. Local pending/failed deletes must remove or mark the local record consistently and must not reappear through stale projections. Financial records should use reversal/adjustment workflows where appropriate.

## 7. Workspace isolation

Separate local workspaces by environment, authenticated user/local owner, and Organization. Account or Organization switching must never expose another workspace's cached data. Logging out locks cloud access but must not automatically erase local records.

## 8. Subscription interaction

- Free: local operations only; no cloud queue processing.
- Basic, Pro, Max and Ultra active: local-first writes plus cloud sync.
- Expired/downgraded: retain local data; stop disallowed cloud writes and preserve queued operations for a clearly defined later recovery policy.
- A plan upgrade should resume eligible synchronization without duplicating records.

## 9. Operational safeguards

Provide visible sync state, last successful sync time, pending/failed/conflict counts, retry controls, and diagnostic logs that avoid exposing secrets or unnecessary personal data.

Test SQLite transaction rollback, offline startup, airplane mode, reconnect, duplicate replay, partial server failure, app restart during sync, account switching, Organization switching, subscription expiry, and schema migration. Verify both local Drift migrations and PostgreSQL migrations independently.

## 10. App setup persistence
The guided first-run setup is fully local and must work without internet, cloud authentication, or a network connection.

- Persist the draft and progress after each step, including current step, completed step IDs, workspace type, draft values, and setup schema version.
- Resume the last incomplete step after app restart.
- Finalize workspace creation and setup completion transactionally and idempotently; retrying must not create duplicate workspaces.
- Free/local-only users do not enqueue cloud sync. Paid cloud sync may later synchronize eligible workspace configuration through the established repository/sync pipeline.
- Keep deferred Google Maps/GPS and employee configuration out of the current local setup.

See [APP_SETUP_SPEC.md](APP_SETUP_SPEC.md).
