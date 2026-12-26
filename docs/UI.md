# UI Design System, Common Components and Page Shell

## Brand and visual direction
KrishiKarobar is a modern agricultural-business platform with a nature-inspired green identity and selective iOS-inspired glassmorphism. Use the owner-selected KrishiKarobar logo; do not substitute another brand mark or generate competing artwork without approval. Tagline remains pending final approval.

Initial palette direction: primary green #2E9B55, deep green #174D35, leaf green #72BD55, warm accent #D4A64A and soft background #F0F8F1. Convert these into semantic theme roles and validate light/dark variants. Use frosted glass selectively for cards, floating navigation, sheets, dialogs and overlays. Keep forms, dense lists, financial values and critical status information on opaque/high-contrast surfaces. Avoid excessive blur/glow.

## Theme, typography and accessibility
- Light, dark and system appearance use semantic tokens; avoid hard-coded feature colors.
- Support configurable font family and font size through display preferences.
- Brand font direction: Noto Sans for Latin and Noto Sans Devanagari for Nepali. Bundle licensed font files locally for offline use.
- Maintain contrast, focus/selection states, accessible touch targets, readable numeric hierarchy and outdoor/sunlight legibility.
- Standardize spacing, radii, elevation, field heights, icon sizes, validation and disabled states.

## Common UI foundation
Provide reusable widgets/custom fields for text, multiline text, number, amount/rate, date/time, searchable dropdown, single/multi-select, checkbox/radio/switch, phone validation and image/camera-gallery selection. Standardize primary/secondary/text/destructive buttons, icon actions, loading/disabled states, cards, summary cards, list rows, section headers, status chips, filter chips, dividers, snackbar/inline feedback and loading/empty/error/retry/access-denied states.

Feature modules should import the approved public API from `package:krishikarobar/common/common.dart`. Export only stable public components; keep internal helpers/controllers private. Theme tokens remain owned by the theme layer unless intentionally exposed.

## Popup and modal system
Provide one reusable presentation API supporting:
1. Center dialog for confirmations/alerts/compact forms.
2. Modal bottom sheet for short forms, selectors and filters.
3. Expandable/full-height bottom sheet for longer workflows.

Support configurable title/subtitle/content/actions, rounded top corners/drag handle, initial and maximum height, scrollable body, keyboard-aware insets, SafeArea, responsive sizing, sticky action footer, cancel/save/loading/validation states and configurable dismissal. Important unsaved data must never be silently discarded.

## Page templates and navigation
- UPage provides shared Scaffold/page integration.
- UPageAppBar standardizes title, subtitle, leading and actions.
- UPageStateHandler handles loading, empty, error, access-denied and normal states.
- Templates own layout/state presentation, not feature data fetching or business rules.
- Main/root pages use the shared primary shell; secondary/detail/form pages use normal-page presentation with no duplicate bottom navigation.
- Page type is resolved from navigation registration/route metadata, not hard-coded per feature.
- Main app-bar order: hamburger, title, optional feature actions, notification fixed at far right. Normal page order: back, title, optional actions.
- Preserve route arguments, active Book/session context and back-stack behavior. Opening a registered main destination from the drawer selects its existing tab rather than stacking a duplicate root.

## Contact picker
Provide a reusable single-contact picker for Party/Worker/Supplier/Customer workflows:
- Request device contacts permission only when the user explicitly opens the picker/import action. Explain permission purpose and provide a useful denied/permanently-denied state.
- Search by contact name and phone; display available numbers and let the user choose when a contact has multiple numbers.
- Return selected contact + normalized phone to the caller; do not automatically save a Party.
- Selection and calling are separate actions. Call opens the native dialer using a valid `tel:` URI; never place a call silently. Disable Call when no valid number exists.
- Handle empty contacts, no results, cancellation and read errors.
- Read only fields needed for display/search/selection. Never upload the device address book automatically.
- Google Contacts is a separate optional integration with explicit OAuth scope consent and entitlement; Google sign-in alone is not permission.

## Implementation and quality
Audit existing widgets before adding duplicates. Build a component showcase for light/dark themes, keyboard, accessibility and responsive breakpoints. Add focused tests. Migrate feature modules incrementally and remove old local widgets only after each migration is verified.

## Known implementation review checks
A prior common-UI gap analysis flagged dynamic page-type resolution, More overflow grouping, SafeArea configurability and keyboard inset handling. Treat these as verification checkpoints, not proven current defects. Re-audit current code before marking resolved.
