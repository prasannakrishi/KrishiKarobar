# Open Decisions

**Purpose:** unresolved decisions only. Accepted behavior is recorded in DECISIONS.md and the relevant module document. Updated 2026-12-26.

## Product and navigation
1. **Free multi-Site switching:** Free permits up to two Sites, but older wording describes multi-Site switching as paid-only. Confirm whether a Free user may switch between both permitted Sites.
2. **Navigation assignments:** Can the same function be assigned to multiple configurable slots 2–4? Define editor UX, persistence and reset behavior.
3. **Quick Actions:** Final catalogue, defaults and maximum visible count.
4. **Farm Work vs Operations:** Define whether Farm Work is a distinct work-log feature or subset/alias of Operations; define the PRO drawer section.
5. **Reports:** Confirm financial-only versus full operational/production reporting scope and remaining filters.
6. **Book/Workspace persistence:** Define whether Book is a separate entity, child of Workspace or persisted equivalent; specify owner, manager, memberships and permissions. ADR-022 locks Book as the independent data boundary.
7. **Crop catalogue:** Earlier Crop Master planning defines 50 base crops across 8 categories. Confirm this exact count/list and approve seed catalogue, category taxonomy, image licensing and update policy.
8. **Expense category catalogue:** Reconcile the approved 23-category catalogue (only examples are explicitly listed in the financial spec) with the later expanded proposed category coverage. Confirm exact labels and order before seeding; do not infer a replacement list.
9. **Attendance:** Define Half Day wage calculation, long-press/expand gesture priority and selection-mode exit behavior.
10. **Account recovery:** Define PIN recovery and device replacement. An unverified mobile number is not identity proof.

## Platform, cloud and commercial
11. Final Android application ID/package name.
12. Subscription prices, billing interval/provider (including Nepal payment options), taxes, refunds, trial and grace-period behavior.
13. Remaining tier quotas: members, storage, devices, worker limits and other feature limits. Do not revive superseded historical quotas.
14. Supabase production tier, backups, retention, RPO/RTO, export/deletion and complete PostgreSQL RLS policy matrix.
15. Offline entitlement-cache validity and treatment of trial/past-due/grace states.
16. Web/desktop delivery scope, timing and supported offline behavior.
17. Contact-import matching policy and Google Contacts consent/permission UX.
18. Reminder delivery channels, storage quotas, biometric consent/legal basis, supported hardware, AI provider and enterprise integrations.

Do not implement these by inference. When approved, add/update an ADR and the relevant module spec.
