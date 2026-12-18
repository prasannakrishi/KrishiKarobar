<!-- Migrated and adapted for KrishiKarobar Stage 1 planning. Source authority: approved planning baseline. -->
# Security, Authentication, and Access Control

## 1. Authentication model

- Free local-only use must not require account login.
- Basic and higher paid cloud features require Google authentication through Supabase Auth OAuth.
- A designated Google Account is linked as the Organization's owner identity.
- Multiple authorized app users may be members of the same Organization using their own authenticated identities.
- A worker is a record only and does not receive an app login by default.
- Authentication does not replace membership authorization or subscription validation.
- Supabase Auth user UUID is the canonical cloud identity. Google provider identity is linked metadata, not the Organization membership record itself.

## 2. Roles

| Role | Intended access |
|---|---|
| Organization Owner | Full Organization control |
| Admin | Organization administration and broad operational access |
| Manager | Assigned Site operations and management |
| Supervisor | Assigned work, attendance, and schedules |
| Accountant | Financial records, payments, and reports |
| Viewer | Read-only access |
| Worker | Record only; no login |

Implement permissions as explicit capabilities rather than scattered role-name checks. Site assignments must constrain access where required.

## 3. Mandatory cloud authorization checks

Every cloud operation must validate:
1. Authenticated Supabase Auth identity.
2. Active Organization membership.
3. Role/capability permission.
4. Organization ownership/tenant boundary.
5. Site scope where applicable.
6. Current subscription entitlement and relevant plan limit.
7. Valid record ownership and operation semantics.

UI-only restrictions are not security controls. Enforce tenant isolation with PostgreSQL Row Level Security (RLS), grants, constraints, and trusted database/Edge Function operations.

## 4. Tenant isolation and RLS

- Every tenant-owned table exposed to the client API must have RLS enabled.
- Policies must derive the current user from the verified Supabase Auth JWT and validate active membership in the requested Organization.
- A client-supplied `organization_id` is never sufficient authorization.
- Use tenant-aware foreign keys/constraints to prevent cross-Organization references.
- Restrict each role to the required table operations and rows.
- Review views, RPC functions, triggers, Storage policies, and any `SECURITY DEFINER` function for RLS bypass risks.
- Keep service-role credentials and database owner credentials server-side only.
- Test RLS using separate user identities and Organizations, including unauthorized direct API requests.

One designated owner identity is mapped to each Organization. Member authorization remains a separate membership lookup. A Google account must not gain access to an Organization merely because it authenticated successfully.

## 5. Data protection

- Never commit service-role keys, database passwords, private keys, access tokens, signing secrets, or production credentials.
- Use the Supabase publishable/anon key only with authenticated sessions and correctly configured RLS.
- Apply least-privilege grants and private Storage buckets.
- Validate uploaded file types, sizes, and Organization ownership.
- Avoid logging authentication tokens, sensitive personal data, or full financial payloads.
- Provide secure account switching and workspace locking.
- Define backup retention, export, deletion, and privacy policies before production.
- Define local device database protection and key management before storing sensitive production data.

## 6. Notifications

FCM can target authorized app users with valid app installations. Keep FCM token registration and sending isolated from the core data/auth architecture. Workers without accounts cannot receive FCM directly. Worker notifications require SMS, WhatsApp, or another external channel, with separate integration, consent, and cost considerations.

## 7. Security verification

Before production, test cross-Organization reads/writes, revoked membership, role escalation, site-scope violations, expired subscriptions, plan-limit bypass, malformed IDs, replayed operations, Storage access, RLS bypass paths, unauthenticated requests, and privileged Edge Function authorization.
