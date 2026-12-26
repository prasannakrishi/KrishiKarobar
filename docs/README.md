# KrishiKarobar Documentation

Digital Farm Management & Agriculture Business Platform

This folder is the single documentation entry point for KrishiKarobar. Product requirements, architecture decisions, feature specifications, implementation notes, and development guidance are maintained here so every child branch created from `dev` can use the same current reference.

## Project foundation

- [Product Overview](PRODUCT_OVERVIEW.md)
- [Architecture](ARCHITECTURE.md)
- [Domain Architecture](DOMAIN_ARCHITECTURE.md)
- [Data Model](DATA_MODEL.md)
- [Database](DATABASE.md)
- [Application Setup](APP_SETUP_SPEC.md)
- [Onboarding and Local Account](ONBOARDING_AND_LOCAL_ACCOUNT_SPEC.md)
- [UI Design System](UI_DESIGN_SYSTEM.md)
- [Branding](BRANDING.md)

## Main application and navigation

- [Dashboard and Season](DASHBOARD_AND_SEASON_SPEC.md)
- [Home Dashboard](HOME_DASHBOARD_SPEC.md)
- [Hamburger Drawer and App Bar](HAMBURGER_DRAWER_AND_APP_BAR_SPEC.md)
- [More Page](MORE_PAGE_SPEC.md)
- [Dynamic Page Navigation](dynamic-page-navigation-planning.md)
- [Common UI Foundation](COMMON_UI_FOUNDATION_SPEC.md)
- [Common UI Design](common-ui-design.md)
- [Common UI Gap Analysis](common-ui-gap-analysis.md)
- [Page Template Guide](development/page_template_guide.md)

## Business modules

- [Sites / Farms](SITES_MODULE_PLANNING.md)
- [Crop Master](CROP_MASTER_MODULE_PLANNING.md)
- [Crop Planning and Schedules](CROP_PLANNING_AND_SCHEDULES.md)
- [Attendance](ATTENDANCE_MODULE_PLANNING.md)
- [Attendance Foundation](ATTENDANCE_SPEC.md)
- [Party Management](PARTY_MANAGEMENT_SPEC.md)
- [Expenses Categories](EXPENSES_CATEGORY_MODULE_PLANNING.md)
- [Financial Categories](FINANCIAL_CATEGORIES_SPEC.md)

## Records, finance and reporting

- [Records Implementation Notes](implementation/stage-2.3-records-implementation.md)

## Platform, security and subscriptions

- [Offline and Sync](OFFLINE_AND_SYNC.md)
- [Cloud Sync Architecture](CLOUD_SYNC_ARCHITECTURE.md)
- [Security and Access](SECURITY_AND_ACCESS.md)
- [Subscription Plans](SUBSCRIPTION_PLANS.md)
- [Web Authentication Implementation Report](WEB_AUTHENTICATION_IMPLEMENTATION_REPORT.md)

## Decisions and project governance

- [Decision Log](DECISIONS.md)
- [Decision Backlog](DECISION_BACKLOG.md)
- [Open Decisions](OPEN_DECISIONS.md)
- [Foundation Alignment Plan](FOUNDATION_ALIGNMENT_PLAN.md)
- [Roadmap](ROADMAP.md)
- [Implementation Status](IMPLEMENTATION_STATUS.md)
- [Development Guide](DEVELOPMENT.md)
- [Development Guidelines](DEVELOPMENT_GUIDELINES.md)
- [Git Branching Strategy](development/GIT_BRANCHING_STRATEGY.md)

## Documentation rules

1. Keep all planning and product specifications directly in this `docs/` folder; do not create stage-specific planning directories or planning branches.
2. Update the relevant existing document when a decision changes. Avoid duplicate specifications for the same feature.
3. Treat the latest owner-approved decision as authoritative. Mark unresolved items as open; do not invent decisions.
4. Keep implementation reports separate under `docs/implementation/` and development process guides under `docs/development/`.
5. Commit documentation updates directly to `dev`. Keep `main` production-only.
6. Implementation branches must be created from the latest `dev` so they inherit the current documentation baseline.

## Document status

A planning document describes requirements and decisions; it does not prove that a feature has been implemented or tested. Implementation status must be reported separately with actual verification results.
