# Common UI Design

**Project:** KrishiKarobar  
**Area:** Shared UI / Page Layout / Navigation  
**Status:** Planning specification  
**Branch:** stage-2/planning

---

## 1. Purpose

This document defines the common page layout rules for KrishiKarobar. The objective is to keep every feature visually consistent while allowing each feature to implement its own body content.

The application has two page presentation types:

1. **Main Page** — a destination registered in the configurable Main Bottom Navigation.
2. **Normal Page** — a destination that is not registered in the Main Bottom Navigation, usually opened as a secondary/detail/form route.

The feature page is responsible for its actual body only. A centralized page host supplies the correct AppBar, Scaffold/layout structure, and Bottom Navigation according to the active destination.

## 2. Core Architecture Rule

Separate these responsibilities:

| Responsibility | Owner |
|---|---|
| Actual feature content | Feature page/body widget |
| Main vs Normal presentation | Central page-layout/navigation host |
| AppBar title and optional actions | Page metadata/configuration |
| Main tab selection and Bottom Navigation | Main navigation manager |
| Back stack and route restoration | GetX navigation/routing layer |

Feature body widgets must not create their own Scaffold, standard AppBar, or Main Bottom Navigation. Avoid nested Scaffolds and duplicate navigation bars.

Conceptually:

~~~text
Active destination
       |
       v
Is it registered in Main Navigation?
       |
   +---+---+
  Yes     No
   |       |
   v       v
Main     Normal
Layout   Layout
   |       |
Main     Normal
AppBar   AppBar
   |       |
Body     Body
   |
Bottom
Navigation
~~~

## 3. Main Page

A Main Page is a destination currently registered in one of the application's Main Bottom Navigation slots.

### 3.1 Main Page structure

A Main Page consists of:

1. Main AppBar
2. Actual feature body
3. Main Bottom Navigation Bar

The Bottom Navigation remains visible while the user is on a Main Page.

### 3.2 Main AppBar layout

Required order:

~~~text
[Hamburger] [Page Title] [Additional Actions...] [Notification]
~~~

Rules:

- **Hamburger:** fixed at the far-left. Opens the existing navigation drawer.
- **Page title:** left-aligned after the hamburger. It reflects the active Main Navigation destination.
- **Additional actions:** optional actions appear to the left of the notification icon.
- **Notification:** mandatory and fixed at the far-right edge of every Main Page AppBar.
- The notification icon must remain the rightmost AppBar item regardless of how many additional actions are added.
- No action may appear after the notification icon.
- When no additional actions exist, do not reserve empty action slots.
- Maintain consistent icon sizing, touch targets, spacing, and tooltip/accessibility labels.
- Prevent the title from overlapping or colliding with actions on narrow screens.

Examples:

~~~text
No additional actions:
[Menu] [Records] [Notification]

Two additional actions:
[Menu] [Records] [Search] [Add] [Notification]

Four additional actions:
[Menu] [Records] [Search] [Filter] [Export] [Add] [Notification]
~~~

The notification control is a fixed system action, not part of the optional feature-action list.

### 3.3 Main Bottom Navigation

- Display the existing configurable five-slot navigation.
- Slot 1: Home (fixed).
- Slots 2–4: configurable feature destinations.
- Slot 5: More (fixed).
- The selected item determines the Main Page body and title.
- Switching tabs must not push duplicate Main Page roots onto the navigation stack.
- Preserve each tab's state where supported by the existing navigation architecture.
- Do not hardcode feature names as Main Pages; resolve from the current navigation configuration.

## 4. Normal Page

A Normal Page is a destination that is not registered in the active Main Bottom Navigation. Examples include record details, add/edit forms, crop details, and other secondary screens.

### 4.1 Normal Page structure

A Normal Page consists of:

1. Normal AppBar
2. Actual feature body

A Normal Page does not display the Main Bottom Navigation Bar.

### 4.2 Normal AppBar layout

Required order:

~~~text
[Back] [Page Title] [Optional Actions...]
~~~

Rules:

- **Back button:** fixed at the far-left and returns to the actual previous route.
- **Page title:** left-aligned immediately after the back button.
- **Optional actions:** right-aligned, with up to four visible action buttons.
- If more actions are needed, additional actions may be grouped in a More popup menu.
- If no actions are configured, the title uses the available space; do not reserve empty action slots.
- Optional title dropdown/custom title content may be supported when required by a feature.
- Maintain consistent icon sizing, spacing, touch targets, and accessibility.
- Support safe fallback navigation only when there is no previous route; do not silently send users to an unrelated destination.

Examples:

~~~text
Title only:
[Back] [Record Details]

Title with actions:
[Back] [Record Details] [Edit] [More]

Title with four actions:
[Back] [Crop Details] [Share] [Print] [Edit] [More]
~~~

## 5. Dynamic Page Type Resolution

The active Main Navigation configuration is the source of truth.

- If a destination is registered in a Main Navigation slot, opening/selecting it as a Main destination uses the **Main Page** layout.
- If a destination is not registered in Main Navigation, it uses the **Normal Page** layout.
- Do not classify an entire feature module permanently as Main or Normal.
- The same feature may have a Main list page and separate Normal detail/form pages.
- A configurable feature assigned to slots 2–4 must automatically receive Main Page presentation when selected as a Main tab.
- When a feature is not assigned to a Main slot, opening it from the drawer or another entry point must use Normal Page presentation.
- Main destinations opened from the drawer should activate/select their existing Main tab rather than creating a duplicate root route.

**Important:** Route identity and navigation context must distinguish a Main destination from its secondary routes. A feature's detail/add/edit routes remain Normal Pages even when its list page is registered in Main Navigation.

## 6. Navigation and Back Behavior

Expected behavior:

| User action | Expected presentation/behavior |
|---|---|
| Select a registered Main tab | Show that destination with Main AppBar and Bottom Navigation |
| Open a registered Main destination from drawer | Select its existing Main tab |
| Open a non-registered destination from drawer | Open as Normal Page |
| Open a record from Records list | Open Record Details as Normal Page |
| Open Add/Edit from Records | Open Add/Edit as Normal Page |
| Back from Edit | Restore Record Details |
| Back from Details | Restore the previous Records destination |
| Switch Main tabs | Switch Main destination without stacking duplicate roots |

Additional requirements:

- Preserve route arguments and entity identifiers.
- Preserve active Book/session context.
- Back navigation must restore the correct prior screen and state where practical.
- Secondary pages must not display a duplicate Bottom Navigation.
- Main tab switching and secondary route navigation must be handled consistently by the existing GetX architecture.
- Inspect the current navigation implementation before changing it; do not introduce a parallel navigation system.

## 7. Feature Body Guidelines

Feature pages implement only actual content.

Example:

~~~dart
class RecordsPage extends StatelessWidget {
  const RecordsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const RecordsSummary(),
        const RecordsTabs(),
        const Expanded(
          child: RecordsList(),
        ),
      ],
    );
  }
}
~~~

This widget must not create a Scaffold, AppBar, or Bottom Navigation. The centralized host provides those elements.

Feature-specific content may use appropriate scrollables, forms, lists, and shared common widgets. Avoid nested scroll views unless intentionally coordinated.

## 8. AppBar Metadata

Keep AppBar configuration separate from feature body widgets.

The centralized layout should receive page metadata/configuration such as:

- Page title
- Optional subtitle
- Optional custom/selectable title
- Normal-page action definitions
- Main-page additional action definitions
- Optional leading behavior where permitted by the page type

Main AppBar system controls (hamburger and notification) remain fixed and are not removed by feature metadata.

Normal AppBar back control remains fixed. Feature metadata may configure its behavior only where justified.

The page type determines which AppBar implementation is rendered; feature body widgets should not decide their own page type.

## 9. Records as Reference Example

Use the Records feature to validate both page types:

| Destination | Page type | AppBar |
|---|---|---|
| Records list, when assigned to a Main slot | Main | Hamburger + Records + optional actions + fixed Notification |
| Records list, when not assigned to a Main slot and opened as a secondary destination | Normal | Back + Records + optional actions |
| Record Details | Normal | Back + Record Details + optional actions |
| Add Record | Normal | Back + Add Record + optional actions |
| Edit Record | Normal | Back + Edit Record + optional actions |

The Records body widgets remain independent of these layout decisions.

## 10. Proposed Shared UI Organization

Suggested organization; inspect the existing common folder and reuse existing components before creating files.

~~~text
lib/common/widgets/page/
  u_page_layout.dart
  u_main_app_bar.dart
  u_normal_app_bar.dart
  u_page_action.dart

lib/app/navigation/
  app_navigation.dart
  navigation_controller.dart
  navigation_config.dart
  page_metadata.dart
~~~

Do not create duplicate AppBar, navigation, or layout abstractions if equivalent project components already exist. Adapt filenames and placement to the existing architecture.

## 11. Design System Requirements

- Follow the existing KrishiKarobar Material 3 theme.
- Support light and dark themes.
- Use existing theme colors, typography, spacing, dimensions, and shape tokens.
- Maintain consistent AppBar height and icon touch targets.
- Support SafeArea and keyboard insets.
- Keep the interface modern, professional, and agriculture-focused.
- Avoid hardcoded colors and duplicate design tokens.
- Keep Main and Normal AppBars visually related while preserving their different navigation responsibilities.

## 12. Implementation and Verification Checklist

Before implementation:

- [ ] Inspect existing common UI components and barrel exports.
- [ ] Inspect current GetX routes and navigation controller.
- [ ] Inspect configurable five-slot Bottom Navigation.
- [ ] Inspect drawer navigation behavior.
- [ ] Identify existing Scaffold/AppBar ownership to avoid nested layouts.

During implementation:

- [ ] Implement/reuse centralized Main and Normal page layouts.
- [ ] Keep feature pages body-only.
- [ ] Keep Main hamburger fixed at far-left.
- [ ] Keep Main notification fixed at far-right.
- [ ] Place Main additional actions immediately left of notification.
- [ ] Keep Normal back button fixed at far-left.
- [ ] Keep Normal title left-aligned.
- [ ] Make Normal actions optional.
- [ ] Resolve page type dynamically from Main Navigation registration.
- [ ] Preserve navigation stack, tab state, route arguments, and Book/session context.

Verification:

- [ ] Main Page displays AppBar, body, and Bottom Navigation.
- [ ] Normal Page displays back AppBar and body only.
- [ ] Notification remains the rightmost Main AppBar icon with zero, one, or multiple additional actions.
- [ ] Unconfigured optional actions do not leave blank space.
- [ ] Main tab switching does not create duplicate root routes.
- [ ] Detail and form pages hide Bottom Navigation.
- [ ] Back navigation restores the expected previous page.
- [ ] Run dart format.
- [ ] Run flutter analyze.
- [ ] Run relevant tests and report actual results.

## 13. Git and Workflow Rules

- Inspect the current branch and working tree before editing.
- For this planning document, work on the existing stage-2/planning branch.
- Do not overwrite unrelated changes.
- This document records the approved design; it does not authorize implementation.
- Do not merge into dev or main without explicit approval.
