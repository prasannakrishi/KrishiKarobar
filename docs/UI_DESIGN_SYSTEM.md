<!-- Migrated and adapted for KrishiKarobar Stage 1 planning. Source authority: approved planning baseline. -->
# KrishiKarobar UI Design System

## Approved visual direction

**Modern iOS-inspired glassmorphism with a nature-inspired agricultural technology identity.** The same design language must work consistently on Android and iOS. This is a visual direction, not a requirement to imitate Apple's proprietary interface or use platform-specific APIs.

The interface should feel modern, calm, lightweight, premium, and trustworthy while remaining practical for daily farm work.

## Core principles

1. **Glassy, not unreadable:** use translucent/frosted surfaces for selected containers, navigation, dialogs, and overlays. Keep essential content and controls high-contrast.
2. **Agriculture-led identity:** use the approved KrishiKarobar green palette, subtle natural gradients, and restrained agricultural imagery.
3. **Data-first usability:** farm records, quantities, dates, financial values, status labels, and form controls must remain easy to scan in sunlight and on small screens.
4. **Consistent across platforms:** Android and iOS share components, spacing, typography, colors, and interaction patterns.
5. **Offline-first:** all core screens and design assets must work without network access.
6. **Performance-aware:** blur and transparency are progressive visual enhancements, never dependencies for core usability.

## Glass surface specification

Use glass effects selectively for:
- Dashboard summary cards and high-level overview panels.
- Floating bottom navigation and compact app bars where suitable.
- Modal sheets, dialogs, menus, and contextual overlays.
- Secondary information panels and premium feature highlights.

Suggested starting values (tune after testing on real devices):
- Surface opacity: approximately 70–85% depending on background and theme.
- Backdrop blur: approximately 16–24 logical pixels for prominent glass surfaces.
- Corner radius: approximately 18–28 logical pixels for major cards and sheets.
- Border: subtle 1 px translucent edge.
- Shadow: soft and restrained; avoid heavy glow or excessive elevation.

These values are design starting points, not rigid requirements. Do not stack multiple expensive blur layers. Avoid blur behind dense tables, long forms, or large scrolling lists.

## Solid-surface rules

Use opaque or nearly opaque surfaces for:
- Text input fields and keyboards' associated form areas.
- Tables, lists with dense records, and data-entry screens.
- Financial totals, payment status, and safety/confirmation messages.
- Any surface where a translucent background reduces contrast.
- Low-performance rendering fallback.

Never make all controls or all page backgrounds transparent. The content must remain legible over every supported wallpaper, image, or gradient.

## Color and theme

Use the approved KrishiKarobar brand palette as the foundation:
- Primary green: `#2E9B55`
- Deep green: `#174D35`
- Leaf green: `#72BD55`
- Warm accent: `#D4A64A`
- Soft background: `#F0F8F1`

Provide both light and dark themes. Define semantic tokens (primary, surface, glass surface, text, muted text, border, success, warning, error, and disabled) rather than hardcoding colors in widgets. Dark mode must use its own tested translucent surface values; do not simply invert the light theme.

## Typography and iconography

- Use Noto Sans for Latin text and Noto Sans Devanagari for Nepali/Devanagari text.
- Keep typography hierarchy clear: page title, section title, body, label, helper text, and numeric emphasis.
- Use consistent vector icons with a restrained stroke style.
- Do not rely on color alone to communicate status.

Font binaries and Flutter registration must be committed with the application implementation; the asset README tracks the current availability.

## Layout and interaction

- Use responsive layouts for phone, tablet, and wider screens.
- Prefer comfortable touch targets, clear spacing, and rounded but consistent geometry.
- Use floating navigation only when it does not obstruct content or keyboard interactions.
- Provide clear pressed, focused, selected, disabled, loading, and error states.
- Keep transitions short and purposeful; respect reduced-motion/accessibility preferences where supported.
- Forms and record-entry flows should prioritize speed, clarity, and error prevention over decorative effects.

## Accessibility and field conditions

- Maintain readable text contrast and scalable text.
- Test in bright outdoor conditions, on low- and mid-range Android devices, and with Nepali text.
- Ensure focus order, screen-reader labels, and touch targets are usable.
- Provide non-glass fallback surfaces when blur is unsupported, disabled, or too expensive.
- Never communicate critical information through transparency, blur, animation, or color alone.

## Flutter implementation guidance

- Build reusable theme tokens and shared components (for example, `GlassCard`, `GlassPanel`, and a floating navigation component) rather than implementing visual effects separately in every screen.
- Use `BackdropFilter` with clipped bounds and controlled blur only where it provides clear value.
- Keep blur areas small and avoid nested or full-screen blur effects.
- Offer a solid-surface fallback based on theme/performance settings.
- Keep widgets presentation-only; do not place business logic or database access in design components.
- All visual assets and fonts must be bundled locally so the UI remains available offline.

## Acceptance criteria

A UI implementation is acceptable when:
- Light and dark themes are coherent and readable.
- Glass effects are visible but restrained, with solid fallbacks.
- Text, numbers, forms, tables, and financial records remain legible.
- Layout adapts to supported screen sizes and Nepali/English content.
- No core workflow depends on internet access or remote visual assets.
- Blur does not cause noticeable scrolling/input lag on target Android devices.
- The visual system is implemented through reusable tokens and components.

## Status

The visual direction and design principles are approved product requirements. Exact token values and component behavior may be refined during implementation and device testing without changing the overall direction.


## Approved dashboard and Party interaction patterns

### Dashboard context
- Show the Farm name and currently selected Season in the dashboard header.
- The Season name has a dropdown affordance that opens the available season list; selecting an item changes the active season context.
- Use **Operations** as the generic operations-area label instead of **My Crop**, since a workspace may manage non-crop activities.
- Keep the visual treatment consistent with the existing glass/solid-surface rules; the season selector must remain clear and usable over the dashboard background.

### Party screen
- Page title: **Parties**.
- Place the Add (+) action at the top-right of the app bar, adjacent to the Notifications icon.
- Add (+) opens **Create New Party** and **Import from Contacts**.
- Provide search, All / Income / Expenses tabs, and a filter control.
- Use compact, readable Party rows with a clear display name, role labels, and navigation affordance.
- Use solid or nearly opaque surfaces for the Party list, filters, contact picker, and financial values; do not place dense contact lists on blurred glass.
- Filter options: Role, Transaction type, Status, and Balance. Do not show a Season filter.
- In entry forms, Party selection should support existing Party search, contact selection/import, and inline Party creation without disrupting the current entry.

Detailed screen and behavior specifications: [PARTY_MANAGEMENT_SPEC.md](PARTY_MANAGEMENT_SPEC.md) and [DASHBOARD_AND_SEASON_SPEC.md](DASHBOARD_AND_SEASON_SPEC.md).
