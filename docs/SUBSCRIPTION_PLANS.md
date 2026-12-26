<!-- Migrated and adapted for KrishiKarobar Stage 1 planning. Source authority: approved planning baseline. -->
# Subscription Plans and Entitlements

## 1. Commercial and product model
KrishiKarobar uses one Flutter application and one codebase. The Free local edition and all paid tiers share the same architecture; features are enabled through backend-managed Organization entitlements.

- **Free:** local-only edition. No mandatory login; essential local workflows remain available offline. Cloud backup/sync and multi-device access are excluded.
- **Basic:** first paid subscription. Completes the essential farm/business management product and enables authenticated cloud backup/sync and authorized multi-device access.
- **Pro:** includes Basic and adds advanced farm management, planning, productivity, and analytics.
- **Max:** includes Pro and adds smart operations, biometric/verification workflows, IoT, GPS, and automation.
- **Ultra:** includes Max and adds enterprise administration, AI/predictive analytics, integrations, marketplace, and supply-chain capabilities.
- Subscription belongs to the Organization, not an individual staff user.
- Google authentication, Organization membership, and subscription validation are separate checks. Google sign-in alone does not grant paid entitlements.
- Supabase Auth authenticates cloud users; PostgreSQL subscription/entitlement records are authoritative.

## 2. Tier capability matrix

| Capability | Free | Basic | Pro | Max | Ultra |
|---|---|---|---|---|---|
| Essential farm records | Local/basic | Complete core suite | Included | Included | Included |
| Offline operation and Drift DB | Yes | Yes | Yes | Yes | Yes |
| Cloud backup and sync | — | Yes | Yes | Yes | Yes |
| Authorized multi-device access | — | Yes | Yes | Yes | Yes |
| Organization/Site management | Local/basic limits | Core limits | Expanded limits | Expanded limits | Enterprise scale |
| Crop planning | Basic records | Core planning | Advanced calendars/planning | Pro + smart data | AI-assisted |
| Finance and reports | Essential | Core reports | Advanced analysis | Operational analytics | Consolidated enterprise analytics |
| Worker management | Basic records | Core records/attendance | Productivity analysis | Biometric workflows | Enterprise workforce controls |
| Schedules and reminders | Basic/local | Core | Advanced | Automated alerts | Enterprise workflows |
| Inventory and inputs | Basic records | Core tracking | Advanced consumption/control | IoT-assisted monitoring | Supply-chain integration |
| Face/biometric attendance | — | — | — | Yes, privacy controls required | Included |
| USB OTG signature-pad verification | — | — | — | Yes | Included |
| Digital payment verification | Manual records | Core records | Advanced reconciliation | Enhanced verification | Enterprise integrations |
| IoT and GPS integration | — | — | — | Yes | Advanced/enterprise |
| Automated activity monitoring | — | — | — | Supported-device automation | Advanced automation |
| AI recommendations/predictive analytics | — | — | — | — | Yes |
| External APIs and webhooks | — | — | Selected if approved | Expanded if approved | Advanced |
| Marketplace and supply chain | — | — | — | — | Yes |
| Enterprise multi-organization controls | — | — | — | — | Yes |

This matrix is product direction, not a claim that every integration is available at launch. Advanced capabilities require implementation, security review, provider/hardware validation, and release acceptance.

## 3. Tier development order
1. **Basic:** complete core application, subscription engine, paid activation, Supabase cloud foundation, and reliable sync.
2. **Pro:** advanced planning, financial/crop/worker analytics, inventory controls, productivity, schedules, and reports.
3. **Max:** biometric attendance, OTG signature pad, digital payment verification, IoT, GPS, and automated operations.
4. **Ultra:** enterprise multi-organization management, AI, predictive analytics, APIs, marketplace, and supply chain.

Higher paid tiers include lower paid-tier capabilities. Free remains a separate local-only entry edition.

## 4. Limits and counting rules
Exact numeric quotas are **not yet approved** for the four paid tiers. Do not carry forward former Free/Pro/Max numeric limits as final Basic/Pro/Max/Ultra limits without explicit approval.

Configure these limits by plan in backend data:
- Organizations, Sites/Farms, and Plots
- Active Crop Seasons, Workers, and authorized app members
- Storage and attachment usage
- Devices, IoT telemetry volume, and API requests
- Historical retention and report/export limits where commercially necessary

Active Worker means a Worker record with active status. Active Crop Season means a season in an active lifecycle state. Archived/inactive records retain history and should not consume active allowances unless policy explicitly says otherwise. Enforce limits in trusted backend operations; client validation is UX only.

## 5. Subscription lifecycle and downgrade
Support pending, trial (if enabled), active, grace period, past due, expired, canceled, and refunded/revoked states as applicable to the payment provider.

- Never delete local or cloud historical data on expiry/downgrade.
- Continue local access to existing data, subject to device security and ownership.
- Cloud writes/sync and tier-specific features follow authoritative entitlement and grace-period policy.
- If an Organization exceeds a lower plan's limits, retain records but block new activations/additions exceeding those limits; explain the restriction and upgrade path.
- Preserve pending local operations during expiry; define safe renewal replay and conflict handling.
- Activate upgrades only after trusted payment confirmation or authorized administrative grant.
- Downgrades must not alter historical financial records.

## 6. Entitlement architecture and enforcement
Store plan definitions, feature flags, configurable limits, Organization subscriptions, payment events, and entitlement state in PostgreSQL.

Suggested conceptual records: subscription_plans, plan_features/plan_limits, organization_subscriptions, subscription_payments/payment_events, and organization_entitlements or a server-computed entitlement view.

The client may cache entitlements for display and offline UX, but the server is authoritative for cloud operations and paid access. Define a bounded offline entitlement-cache policy. Never let a client-supplied plan name, price, payment status, or quota authorize a privileged cloud operation.

Use RLS for tenant membership and row-level access. Use database constraints/functions and/or Supabase Edge Functions for atomic limit enforcement, payment webhooks, subscription transitions, and privileged workflows. Keep payment-provider secrets server-side.

## 7. Cost and usage controls
- Keep entitlements configurable in backend data rather than hardcoded in UI.
- Track database, storage, egress, compute, Edge Function, IoT telemetry, AI/API, and notification costs.
- Compress/resize images, batch sync, index queries, and avoid unnecessary polling.
- Set usage alerts and budgets where supported.
- Use Supabase Free for development/controlled evaluation only; projects may pause after inactivity and do not include automatic backups.
- Before customer-critical paid cloud launch, select production hosting with appropriate availability, backups, and recovery objectives.
- Treat AI inference, messaging, payment gateway, map/GPS, biometric hardware, and IoT connectivity as cost-bearing dependencies; validate unit economics before promising unlimited use.

## 8. Still to decide
- Basic/Pro/Max/Ultra prices and billing intervals.
- Payment gateway, reconciliation, taxes, refunds, trials, and grace period.
- Exact numeric quotas and add-on policy per tier.
- Storage quotas, backup retention, and historical data policy.
- Biometric consent, privacy, retention, and applicable legal requirements.
- Supported signature-pad, IoT, and GPS hardware/protocols.
- AI provider, usage allowance, API limits, marketplace and supply-chain model.
- Production hosting tier and backup/restore objectives.

Do not hardcode unapproved prices, quotas, or provider details.

## 9. Setup capabilities and deferred subscription configuration
The current local first-run setup is available without a subscription and supports Personal Farm and Organization workspaces, Nepal-only address configuration, categorized activity multi-select, activity-dependent farm configuration, selectable currency (NPR default), optional fiscal year, and multi-select payment methods.

Google Maps/GPS location and polygon field marking, and setup-time employee/headcount configuration, are deferred to a future online/subscription-enabled organization setup. Their eventual tier entitlement and commercial availability are not approved and must not be assumed or hardcoded. This deferral applies only to onboarding configuration; it does not remove separately planned worker records, attendance, or workforce-management features.
