# KrishiKarobar — Common UI Foundation Specification

**Status:** Planning baseline — owner-requested requirements captured; detailed component APIs and visual tokens remain subject to review.
**Target:** Stage 2 shared foundation
**Scope:** Planning only. This document does not authorize Flutter implementation.

## 1. Purpose

Create one consistent, reusable UI foundation for all KrishiKarobar modules. Feature modules should compose shared widgets and provide their own business data and behavior instead of rebuilding common UI patterns.

The foundation is split into:
- `lib/core/theme/`: design tokens, typography, themes and appearance configuration.
- `lib/common/`: reusable widgets, page templates, navigation surfaces and common utilities.
- Feature-specific business logic remains inside `lib/app/modules/<feature>/`.

## 2. Public Import API

The preferred public entry point is:

```dart
import 'package:krishikarobar/common/common.dart';
```

Feature modules should be able to import the supported common UI API from this barrel file rather than importing many individual widget files.

Proposed barrel layout:

```text
lib/common/
  common.dart
  widgets/
  templates/
  navigation/
  contact/
```

Rules:
- `common.dart` exports approved public common widgets, templates, navigation components and contact-picker APIs.
- Keep implementation details, private helpers and internal controllers unexported.
- Avoid circular imports and duplicate exports.
- Keep theme tokens and theme configuration owned by `core/theme`; export them from `common.dart` only if they are intentionally part of the public UI API.
- Add new exports as components are reviewed and stabilized.

## 3. Design System

Create shared design tokens before feature-specific UI work:
- Color roles and semantic colors.
- Typography: family, size scale, weight and hierarchy.
- Spacing scale, component heights, border widths and corner radii.
- Elevation, shadow, surface and glass-effect treatments.
- Light, dark and system theme behavior.
- Shared input, button, card and list density.
- Accessibility contrast, text scaling and touch-target rules.

Use the app's approved background and brand assets consistently. Widgets must read colors and text styles from the active theme rather than hardcoding feature-specific colors.

## 4. Common UI Components

### 4.1 Fields and selectors
Plan reusable components for:
- Text, multiline text and numeric input.
- Currency/amount and rate input.
- Search input.
- Dropdown and searchable dropdown.
- Single-select and multi-select.
- Date and time selection.
- Checkbox, radio and switch.
- Image picker / camera-gallery selector.
- Phone number input and validation presentation.

Common fields should support labels, hints, helper text, required/optional state, validation errors, enabled/read-only state and consistent spacing.

### 4.2 Buttons and feedback
- Primary, secondary, text and destructive buttons.
- Icon buttons and compact action buttons.
- Loading/disabled button states.
- Snackbar/toast, inline message and error presentation.
- Empty, loading, error and retry states.

### 4.3 Cards, lists and sections
- Standard card and summary card.
- Reusable list row with leading/trailing slots.
- Section header and subtitle.
- Status badge/chip.
- Filter chips and filter summary.
- Consistent separators and dividers.

## 5. Popup and Modal Presentation System

Provide one reusable popup API with configurable presentation modes:

1. **Center dialog** — confirmations, alerts and compact forms.
2. **Modal bottom sheet** — slides from bottom to top for short forms, selectors and filters.
3. **Expandable / full-height bottom sheet** — starts from the bottom and can expand toward full screen for longer forms and workflows.

Common behavior:
- Configurable title, subtitle, content and actions.
- Rounded top corners and drag handle for bottom sheets.
- Configurable initial and maximum height.
- Scrollable body and keyboard-aware insets.
- Safe-area handling and responsive behavior.
- Sticky action footer where appropriate.
- Consistent Cancel, Save, loading and validation states.
- Back-button and dismissal behavior must not silently discard important unsaved data.
- Dismissibility and drag-to-dismiss can be configured per workflow.

Suggested conceptual API (final names and signatures to be decided during implementation):

```dart
AppPopupForm.show(
  context,
  title: 'Add Worker',
  subtitle: 'Enter worker information',
  presentation: PopupPresentation.bottomSheet,
  isScrollable: true,
  child: const WorkerForm(),
);
```

## 6. Page Templates and Navigation

Reusable page templates:
- Standard page template.
- List/search page template.
- Form page template.
- Detail page template.
- Dashboard/summary page template.

Shared navigation components:
- App bar with configurable title, leading action and trailing actions.
- Shared notification action.
- Drawer and navigation shell.
- Bottom navigation integration.
- Standard back-navigation behavior.

Templates provide layout consistency; they must not own feature-specific data fetching or business rules.

## 7. Common Contact Picker Page

Create a reusable **Select Contact** page that can be opened from any feature needing a phone contact, such as Add Worker, Add Party, Supplier or Customer forms.

### Core behavior
- Request contacts permission only when the user opens the contact picker or explicitly invokes the contact-import action.
- Explain why access is needed and provide a useful denied-permission state with a route to device settings when permission is permanently denied.
- Read contacts from the device address book using the approved Flutter contacts integration.
- Display contact name and available phone number(s).
- Search contacts by name and phone number.
- Handle contacts with multiple phone numbers by letting the user choose the intended number.
- Return the selected contact and normalized phone number to the calling feature; do not save a Party/Worker automatically.
- Support cancellation without changing the calling form.
- Avoid duplicate entries in the visible result when a contact has multiple matching phone fields; show number choice in the contact detail/selection step.
- Handle empty contacts, no search results, unavailable permission and read errors.

### Calling behavior
- Provide a Call action for a selected phone number.
- The Call action should open the device's native phone dialer using the selected number (for example, a `tel:` URI) and let the user confirm/place the call in the phone app.
- Do not silently place calls, record calls or implement VoIP calling as part of this contact-picker scope.
- If no valid phone number exists, disable the Call action and explain why.
- Contact selection and calling are separate actions: selecting a contact returns data; tapping Call launches the dialer.

### Integration and privacy
- Reuse the project's approved `flutter_contacts` and `permission_handler` dependencies where compatible with the current Flutter version and platform configuration.
- Verify Android/iOS permission declarations and runtime behavior during implementation.
- Request only the contacts permission needed for this feature; do not request call-log, SMS or unrelated permissions.
- Read only the fields needed for display, search and selection.
- Do not upload the device address book to Supabase or another service as part of this feature.
- The feature module remains responsible for deciding whether and how the selected contact is saved in its own local/domain model.

## 8. Suggested Folder Structure

```text
lib/
  core/
    theme/
      app_colors.dart
      app_text_styles.dart
      app_spacing.dart
      app_radius.dart
      app_theme.dart
  common/
    common.dart
    widgets/
      buttons/
      fields/
      dialogs/
      cards/
      lists/
      feedback/
      empty_states/
      loading/
    templates/
      app_page_template.dart
      app_list_page_template.dart
      app_form_page_template.dart
      app_detail_page_template.dart
    navigation/
      app_app_bar.dart
      app_drawer.dart
      app_bottom_navigation.dart
    contact/
      select_contact_page.dart
      contact_picker_controller.dart
      contact_picker_models.dart
  app/
    modules/
      ...
```

This is a target organization, not a mandate to create every file before feature development. Keep the actual structure aligned with the repository's existing architecture and avoid empty placeholder files.

## 9. Implementation and Quality Sequence

1. Audit existing shared widgets, theme files and utilities; reuse or refactor rather than duplicate.
2. Lock design tokens and theme integration.
3. Implement and test common fields, buttons and feedback states.
4. Implement dialog, bottom-sheet and expandable bottom-sheet presentation.
5. Implement page templates and shared app bar/navigation components.
6. Implement the Select Contact page, permission states, search, number selection and native dialer handoff.
7. Add and maintain the `common.dart` public export barrel.
8. Build a Common UI showcase/sandbox page to verify components in light/dark themes, with keyboard and accessibility checks.
9. Migrate feature modules incrementally and remove duplicated local widgets only after each migration is verified.

## 10. Acceptance Criteria

- Feature modules can import approved shared UI from one `common.dart` entry point.
- Shared widgets follow active theme tokens and support light/dark appearance.
- Popup system supports center dialog, bottom-to-top modal sheet and expandable/full-height sheet.
- Forms remain usable with the keyboard visible and on small screens.
- Select Contact supports permission handling, contact search, multiple phone numbers and returning a selected contact.
- Call opens the native dialer for the selected valid number; it does not silently place a call.
- Contact data stays on-device unless a feature explicitly saves selected details through its own approved workflow.
- Shared components have focused tests and a showcase page before broad module migration.

## 11. Open Decisions

- Final visual tokens, component dimensions and glass-effect intensity.
- Whether the contact picker returns one contact only or supports multi-select in a later extension. Initial scope is single-contact selection.
- Whether the common contact picker should expose a separate contact preview/details step or show phone-number choices inline.
- Final API names and exact exports in `common.dart`.
- Platform-specific permission copy and behavior after denial.

---

**Planning note:** Build a stable reusable foundation first, but do not block all feature work waiting for every possible widget. Implement the approved foundation in increments and add shared components when repeated patterns are identified.
