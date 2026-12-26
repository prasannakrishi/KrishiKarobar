<!-- Migrated and adapted for KrishiKarobar Stage 1 planning. Source authority: approved planning baseline. -->
# Cloud Sync and Hybrid Storage Architecture

## 1. Overview
KrishiKarobar is built on an **offline-first, hybrid cloud architecture**. Local SQLite (via Drift) remains the primary source of truth for offline application operation, local farms, sites, records, and metadata. Cloud services are introduced progressively as part of the paid **Basic** subscription tier and above.

## 2. Storage Boundaries & Responsibilities

### Local Storage: Drift + SQLite
- **Role**: Primary source of truth for all local workspaces, farms, lands, plots, crop seasons, activities, expenses, income, purchases, sales, inventory, workers, attendance, and local sync queue metadata.
- **Offline Capability**: Fully operational without internet connectivity.
- **Attachments Cache**: Stores local file paths and sync status for attachments before upload.

### Relational Sync: Supabase PostgreSQL
- **Role**: Cloud persistence, multi-device synchronization, and Organization-scoped data backup.
- **Security**: Row Level Security (RLS) ensuring strict organization membership and role boundaries.
- **Sync Model**: Incremental queue-based synchronization. Client pushes local changes and pulls server changes using version numbers and timestamps.

### Binary Storage & Attachments: Google Drive (`drive.file` scope)
- **Role**: Storage for high-resolution photographs, payment proofs, QR code images, receipts, PDF reports, and encrypted database backup archives.
- **Authorization**: Google OAuth with the restricted `drive.file` scope (access only to files created or opened by the app).
- **Organization Ownership**: Associated with the organization's administrator Google account or shared enterprise storage.
- **Workflow**: Files are saved locally first, added to a retryable background upload queue, uploaded to Google Drive, and the resulting `driveFileId` along with metadata is recorded in Drift and Supabase. **Binary files are never stored in PostgreSQL.**

## 3. Workflow Separation
1. **Normal Data Sync**: Syncs structured relational tables (Farms, Lands, Plots, Expenses, Sales, etc.) between Drift and Supabase via incremental sync worker.
2. **Attachment Sync**: Background worker processes local media and documents, uploading them to Google Drive and reconciling `driveFileId`.
3. **Full Backup & Restore**: Exports encrypted SQLite snapshot and uploads/downloads as a zip archive via Google Drive or Supabase storage fallback.
