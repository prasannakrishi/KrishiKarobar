<!-- Migrated and adapted for KrishiKarobar Stage 1 planning. Source authority: approved planning baseline. -->
# More Page — Product and UI Specification

**Status:** Approved navigation and UI prototype scope  
**Decision date:** 2026-12-17  
**Implementation stage:** Documentation + UI prototype; business functionality deferred.

## Purpose
The More tab is the central hub for profile, subscription discovery, data/sync, preferences, data management, device integrations, security, and help. It is not a replacement for the primary operational navigation.

## Approved More Hub structure

1. **Profile and subscription header**
   - Show Farm details and Owner details together in one combined Profile screen.
   - Keep the subscription summary and Explore Plans entry visible in the hub.
   - Profile and core local information remain accessible offline.
2. **Data & Sync**
   - Cloud Sync.
   - Backup & Restore in one combined screen.
   - Local backup and restore are available to all editions.
   - Authenticated cloud backup, sync, and cloud restore are paid-plan capabilities. Google authentication does not itself grant an entitlement.
3. **Preferences**
   - Notifications.
   - Language & Region in one combined screen: language, currency, date format (BS/AD), and number format.
   - Appearance: Light, Dark, System.
   - Display preferences must not mutate historical transaction values or stored dates.
4. **Notifications**
   - Notification preferences and Reminder Management are in the same section.
   - Cover season/activity, payment, party/labour, and backup/sync reminders and alerts.
   - Reminder management supports viewing, adding, editing, and deleting reminders.
5. **Data Management**
   - Export Data (formats and plan limits remain to be specified).
   - Storage Management.
   - Recycle Bin for deleted records.
   - Recycle Bin records are excluded from normal reports and totals. Restore must preserve relationships/references; permanent deletion requires confirmation.
6. **Devices & Integrations**
   - Always visible to every plan; individual actions/features are entitlement-gated and unavailable items explain the required plan.
   - Connected Devices, Biometric Devices, Signature Pad, and Hardware Connections.
   - Max includes face-scan attendance and USB OTG signature-pad verification as previously approved.
7. **Help & Information**
   - User Guide, FAQ, Contact Support, Report a Problem, About KrishiKarobar, Privacy Policy & Terms.
   - Provide both direct support contact and in-app problem reporting.
8. **Security & Access**
   - App Lock is available on paid subscriptions only (Pro, Max, Ultra); Basic does not include it.
   - PIN and supported device biometric methods may be offered within eligible plans.
   - App Lock is not a substitute for database encryption or OS-level device security.
   - Privacy & Permissions and Device Information.

## Cross-cutting rules
- The More hub must work offline for local information and local actions.
- Cloud operations require connectivity, paid entitlement, and the appropriate authenticated Google/Supabase identity flow already defined by the project architecture; do not infer entitlement from login alone.
- Subscription changes must not silently delete or invalidate existing local business data.
- Keep Workspace and active Season selection in the existing dashboard context; More must not change either.
- Settings are device/workspace-local as appropriate. Locale/currency/date/number settings are presentation preferences and must not rewrite historical records.
- All unavailable feature entries remain visible where approved, with a clear plan/upgrade explanation rather than a dead control.
- This stage is presentation/navigation only. Do not implement backup, sync, reminders, export, recycle-bin persistence, hardware, biometric, signature, app-lock, support submission, or settings persistence yet.

## UI prototype acceptance
- Add More to the primary bottom navigation and wide-screen NavigationRail.
- Provide the profile/subscription header and grouped menu cards.
- Menu taps show an explicit prototype-only notice; no business action is implied.
- Preserve existing navigation destinations and farm creation behavior.
- Use existing theme tokens and offline-bundled Flutter widgets.
- Verify Android layout at phone and wide breakpoints, scrolling, and overflow.
