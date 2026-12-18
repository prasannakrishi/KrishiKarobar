# KrishiKarobar — Stage 1 Planning

**Status:** Migrated planning baseline; requires owner review before implementation approval.  
**Target branch:** `planning-stage-1`  
**Scope:** Product, domain, application, business, subscription, security, offline, cloud, and development planning.

## Purpose

This directory contains the Stage 1 planning and specification baseline for KrishiKarobar. It is the reference for planning review and subsequent implementation. It does not represent completed application implementation.

## Document inventory

### Product and domain foundation
- [PRODUCT_OVERVIEW.md](PRODUCT_OVERVIEW.md)
- [DOMAIN_ARCHITECTURE.md](DOMAIN_ARCHITECTURE.md)
- [ARCHITECTURE.md](ARCHITECTURE.md)
- [DATA_MODEL.md](DATA_MODEL.md)
- [DATABASE.md](DATABASE.md)
- [DECISIONS.md](DECISIONS.md)
- [STAGE_1_FOUNDATION_ALIGNMENT_PLAN.md](STAGE_1_FOUNDATION_ALIGNMENT_PLAN.md)

### Application and UI/UX
- [APP_SETUP_SPEC.md](APP_SETUP_SPEC.md)
- [UI_DESIGN_SYSTEM.md](UI_DESIGN_SYSTEM.md)
- [DASHBOARD_AND_SEASON_SPEC.md](DASHBOARD_AND_SEASON_SPEC.md)
- [MORE_PAGE_SPEC.md](MORE_PAGE_SPEC.md)
- [BRANDING.md](BRANDING.md)

### Business modules
- [PARTY_MANAGEMENT_SPEC.md](PARTY_MANAGEMENT_SPEC.md)
- [ATTENDANCE_SPEC.md](ATTENDANCE_SPEC.md)
- [CROP_PLANNING_AND_SCHEDULES.md](CROP_PLANNING_AND_SCHEDULES.md)
- [FINANCIAL_CATEGORIES_SPEC.md](FINANCIAL_CATEGORIES_SPEC.md)

### Subscription, security and cloud
- [SUBSCRIPTION_PLANS.md](SUBSCRIPTION_PLANS.md)
- [SECURITY_AND_ACCESS.md](SECURITY_AND_ACCESS.md)
- [OFFLINE_AND_SYNC.md](OFFLINE_AND_SYNC.md)
- [CLOUD_SYNC_ARCHITECTURE.md](CLOUD_SYNC_ARCHITECTURE.md)

### Development and project management
- [ROADMAP.md](ROADMAP.md)
- [DEVELOPMENT.md](DEVELOPMENT.md)
- [DEVELOPMENT_GUIDELINES.md](DEVELOPMENT_GUIDELINES.md)
- [IMPLEMENTATION_STATUS.md](IMPLEMENTATION_STATUS.md)
- [OPEN_DECISIONS.md](OPEN_DECISIONS.md)

**Total: 25 planning documents.**

## Canonical product model

```text
Workspace (Individual OR Organization)
  └── Site (Farm / Land / Plot where applicable)
        └── Season / Production Cycle
              ├── Type-specific operations and logs
              ├── Shared financial records
              ├── Inputs / inventory where applicable
              ├── Production / output
              └── Sales and settlement
```

- A Workspace is the ownership and data boundary.
- A Site represents a farm or production location.
- A Site can have multiple concurrent production cycles.
- Production types include crop, dairy, livestock, poultry, aquaculture, orchard, nursery, and other approved activities.
- Shared accounting and Party master capabilities are reusable across production types.
- One Party can have multiple roles; Employee and Worker remain distinct.

## Subscription roadmap

The planned delivery sequence is Free local-only foundation, then Basic, Pro, Max, and Ultra. The Basic tier establishes the essential application and paid cloud foundation. Higher tiers progressively add advanced capabilities. Face-scan attendance and USB OTG signature-pad payment verification are approved Max direction. Prices, quotas, payment provider, and other unresolved commercial rules remain open until approved.

## Architecture baseline

- Local-first and offline-capable operation.
- Drift + SQLite is the planned primary local business-data store.
- Supabase is the planned cloud identity and relational backend, subject to the detailed security and sync specifications.
- Cloud sync/backup is entitlement-gated; login alone does not grant subscription access.
- Firebase Cloud Messaging is limited to app-user notifications.
- No application source code is included in this planning migration.

## Authority and document status

Use this order when specifications conflict:

1. Latest owner-approved decisions in `DECISIONS.md`.
2. Canonical domain rules in `DOMAIN_ARCHITECTURE.md`.
3. Detailed feature specifications in this directory.
4. Architecture and development guidance.
5. Open proposals and historical implementation notes.

Each document must distinguish **Approved**, **Proposed**, **Pending**, and **Superseded** content. Historical implementation notes are context only and must not be interpreted as proof that KrishiKarobar code exists or has been verified.

## Migration and review notes

- The 25 planning documents were brought into this directory and adapted to the KrishiKarobar product identity.
- Product-name, database-name, environment-variable, package-name placeholder, and branch-reference occurrences were adapted where found.
- Existing approved product decisions were retained; unresolved items were not converted into approved requirements.
- Review cross-document consistency, especially local database naming, cloud attachment storage provider, Workspace/Site terminology, and any old implementation-status claims.
- The selected KrishiKarobar logo, final tagline, Android application ID, prices, quotas, and payment provider must only be marked final after owner approval.
- This migration does not migrate Flutter source code, generated files, build output, or old brand assets.

## Implementation readiness

Before Stage 1 implementation begins:

- [ ] Review and approve the complete document set.
- [ ] Resolve contradictions between architecture and feature specifications.
- [ ] Confirm the local database and cloud attachment-storage decisions.
- [ ] Confirm the Stage 1 feature boundary and Free vs Basic capability split.
- [ ] Confirm app identity, brand assets, and package identifier.
- [ ] Convert approved specifications into implementation tasks.
- [ ] Create the implementation branch from the agreed clean baseline.
