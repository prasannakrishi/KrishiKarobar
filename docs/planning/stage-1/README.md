# KrishiKarobar — Stage 1 Planning

**Status:** Owner-approved Stage 1 onboarding and Main Screen entry scope locked on 2026-12-18. Other product/domain specifications retain their recorded decision status.  
**Target branch:** planning-stage-1  
**Scope:** Product, domain, application, business, subscription, security, offline, cloud and development planning.

## Purpose

This directory contains the Stage 1 planning and specification baseline for KrishiKarobar. It is the reference for planning review and subsequent implementation. It does not represent completed application implementation.

## Document inventory

### Product and domain foundation
- PRODUCT_OVERVIEW.md
- DOMAIN_ARCHITECTURE.md
- ARCHITECTURE.md
- DATA_MODEL.md
- DATABASE.md
- DECISIONS.md
- STAGE_1_FOUNDATION_ALIGNMENT_PLAN.md

### Application and UI/UX
- ONBOARDING_AND_LOCAL_ACCOUNT_SPEC.md
- APP_SETUP_SPEC.md
- UI_DESIGN_SYSTEM.md
- DASHBOARD_AND_SEASON_SPEC.md
- MORE_PAGE_SPEC.md
- BRANDING.md

### Business modules
- PARTY_MANAGEMENT_SPEC.md
- ATTENDANCE_SPEC.md
- CROP_PLANNING_AND_SCHEDULES.md
- FINANCIAL_CATEGORIES_SPEC.md

### Subscription, security and cloud
- SUBSCRIPTION_PLANS.md
- SECURITY_AND_ACCESS.md
- OFFLINE_AND_SYNC.md
- CLOUD_SYNC_ARCHITECTURE.md

### Development and project management
- ROADMAP.md
- DEVELOPMENT.md
- DEVELOPMENT_GUIDELINES.md
- IMPLEMENTATION_STATUS.md
- OPEN_DECISIONS.md

**Total: 26 planning documents.**

## Canonical product model

~~~text
Local User Account (one per device)
  └── Workspace (Individual OR Organization; optional at first signup)
        └── Site (Farm / Land / Plot where applicable)
              └── Season / Production Cycle
                    ├── Type-specific operations and logs
                    ├── Shared financial records
                    ├── Inputs / inventory where applicable
                    ├── Production / output
                    └── Sales and settlement
~~~

- A local user account provides device-level login; it is not the Workspace itself.
- A Workspace is the business/data boundary and may be created during signup or later.
- A Site represents a farm or production location.
- A Site can have multiple concurrent production cycles.
- Production types include crop, dairy, livestock, poultry, aquaculture, orchard, nursery and other approved activities.
- Shared accounting and Party master capabilities are reusable across production types.
- One Party can have multiple roles; Employee and Worker remain distinct.

## Subscription roadmap

The planned delivery sequence is Free local-only foundation, then Basic, Pro, Max and Ultra. Higher tiers progressively add advanced capabilities. Face-scan attendance and USB OTG signature-pad payment verification are approved Max direction. Prices, quotas, payment provider and other unresolved commercial rules remain open until approved.

## Architecture baseline

- Local-first and offline-capable operation.
- Drift + SQLite is the planned primary local business-data store.
- Supabase is the planned cloud relational backend for future authenticated cloud capabilities.
- Local mobile/PIN login is not Supabase Auth and does not require internet.
- Protected local-device Export / Import is the Stage 1 backup/recovery path.
- Cloud sync/backup is entitlement-gated and separate from local login.
- Firebase Cloud Messaging is limited to app-user notifications.
- No application source code is included in this planning migration.

## Authority and document status

Use this order when specifications conflict:

1. Latest owner-approved decisions in DECISIONS.md.
2. Canonical domain rules in DOMAIN_ARCHITECTURE.md.
3. Detailed feature specifications in this directory.
4. Architecture and development guidance.
5. Open proposals and historical implementation notes.

Each document must distinguish Approved, Proposed, Pending and Superseded content. Historical implementation notes are context only and must not be interpreted as proof that KrishiKarobar code exists or has been verified.

## Implementation readiness

- [x] Owner-approved Welcome → local account → optional Workspace Setup → Main Screen flow documented.
- [x] Main Screen five-section navigation foundation and customization boundary documented.
- [ ] Reconcile remaining database, architecture, security and subscription specifications with ADR-021.
- [ ] Convert approved onboarding requirements into implementation tasks.
- [ ] Keep implementation work on the agreed implementation branch; do not push implementation changes to main.
