<!-- Migrated and adapted for KrishiKarobar Stage 1 planning. Source authority: approved planning baseline. -->
# Brand and Asset Guidelines

## Brand name

**KrishiKarobar**

## Positioning

Complete farm business management: organized agricultural operations, records, and business visibility in one platform.

## Tagline

**Tagline: Pending final brand approval.**

## Approved logo direction

Use the logo artwork selected by the project owner as the official KrishiKarobar logo. Do not substitute a different concept or generate a competing mark without approval.

The selected direction is a modern agricultural-technology identity. The brand should communicate agriculture, structured records, connected technology, and growth. Avoid cartoon farmers, tractor clipart, crowded illustrations, and unnecessary effects.

## Visual identity

The approved app UI direction is **modern iOS-inspired glassmorphism with a nature-inspired green design**, consistently implemented across Android and iOS.

- Use frosted/translucent glass selectively for cards, floating navigation, sheets, dialogs, and overlays.
- Keep forms, dense lists, tables, financial values, and critical status information on opaque or nearly opaque high-contrast surfaces.
- Use restrained blur, subtle translucent borders, soft shadows, and rounded geometry. Avoid excessive glow, nested blur, or making the entire interface transparent.
- Provide coordinated light and dark themes, plus solid-surface fallbacks for performance and accessibility.
- Preserve a practical, data-first agricultural workflow; visual effects must never reduce readability or offline usability.

See [UI Design System](UI_DESIGN_SYSTEM.md) for implementation specifications and acceptance criteria.

## Working palette

Use these design tokens as the initial brand foundation:

- Primary green: `#2E9B55`
- Deep green: `#174D35`
- Leaf green: `#72BD55`
- Warm accent: `#D4A64A`
- Soft background: `#F0F8F1`

The app must define semantic theme tokens for text, surfaces, borders, status colors, and disabled states. Light and dark theme values should be tested independently.

## Typography

- Noto Sans for Latin text.
- Noto Sans Devanagari for Nepali/Devanagari text.
- Bundle font files locally and register them in Flutter so typography works offline.
- Keep numeric values, labels, and data hierarchy clear at phone sizes.

## Required asset exports

- Horizontal logo with wordmark
- Symbol-only square app icon
- Monochrome version
- Light-background and dark-background versions
- Favicon
- Vector master (prefer SVG) and high-resolution PNG exports

## Repository paths

```text
assets/
  branding/
    krishikarobar_logo.svg
    krishikarobar_icon.svg
  images/
    illustrations/
  fonts/
```

Keep source SVGs in version control. Generate platform-specific PNG/adaptive icon exports from the approved vector source when the Flutter app is added. Do not stretch the square app icon into a horizontal logo.

## Asset status

The approved KrishiKarobar logo and brand assets must be added after final brand approval. Do not reuse assets carrying another product identity. Font family selection and licensing guidance are documented; font binary files and Flutter asset registration remain pending until the application source is added.
