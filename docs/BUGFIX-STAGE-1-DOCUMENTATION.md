# Bugfix Stage 1 Documentation

## Bug Report

**Location:** `lib/app/modules/login/views/login_view.dart` (line 71)

**Issue:** GetX improper Obx usage with `onChanged: (_) => controller.errorMessage`

### Reported Bug

The PIN TextField's `onChanged` callback was defined as:

```dart
onChanged: (_) => controller.errorMessage,
```

This callback **does not actually set or modify anything**. It merely returns the value of `controller.errorMessage` without side effects. When the user types in the PIN field, the error message from a previous failed attempt was not being cleared, causing confusing UX where error messages persisted even after the user started correcting their input.

### Root Cause

The `onChanged` callback in Flutter TextFields is designed to notify listeners of changes. The original implementation incorrectly used the arrow function syntax `(_) => controller.errorMessage` which:

1. Takes the changed value `_` as input (unused)
2. Returns `controller.errorMessage` (just reads the value, doesn't modify it)
3. Has no side effects

The correct pattern should call a setter method that updates the controller's state.

### Correction

**Step 1:** Added `setPin()` method to `LoginController`:

```dart
// lib/app/modules/login/controllers/login_controller.dart
void setPin(String value) {
  if (value.isEmpty) {
    _errorMessage.value = 'enter_valid_pin'.tr;
  } else {
    _errorMessage.value = '';
  }
}
```

**Step 2:** Updated `login_view.dart` to call the setter:

```dart
// lib/app/modules/login/views/login_view.dart
TextField(
  controller: controller.pinController,
  obscureText: true,
  keyboardType: TextInputType.number,
  maxLength: 6,
  decoration: InputDecoration(
    hintText: 'pin_hint'.tr,
    prefixIcon: const Icon(Icons.lock),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
    ),
  ),
  onChanged: controller.setPin,
),
```

**Step 3:** Removed unnecessary `Obx` wrapper around the PIN TextField since it doesn't need to reactively update:

Before:
```dart
Obx(() => TextField(
  onChanged: (_) => controller.errorMessage,
  ...
))
```

After:
```dart
TextField(
  onChanged: controller.setPin,
  ...
)
```

### Additional Fixes

1. **Added missing dependencies to `pubspec.yaml`:**
   - `drift: ^2.12.0` - For SQLite database operations
   - `drift_flutter: ^0.3.1` - Flutter integration for Drift
   - `uuid: ^4.4.0` - UUID generation
   - `crypto: ^3.0.3` - Cryptographic hashing for PIN storage

2. **Added forgot PIN translations:**
   - English: `forgot_pin`, `reset_pin`, `enter_email`, `email_hint`, `reset_pin_btn`, `send_reset_link`, `reset_sent`
   - Nepali: Corresponding Nepali translations

3. **Created missing module bindings:**
   - `login/bindings/login_binding.dart`
   - `signup/bindings/signup_binding.dart`
   - `workspace_setup/bindings/workspace_setup_binding.dart`
   - `main_screen/bindings/main_screen_binding.dart`

### Verification Results

```
flutter analyze: No issues found!
flutter test: All tests passed! (2 tests)
```

### Files Modified

| File | Change Type |
|------|-------------|
| `lib/app/modules/login/controllers/login_controller.dart` | Added `setPin()` method |
| `lib/app/modules/login/views/login_view.dart` | Fixed `onChanged` callback, removed unnecessary `Obx` |
| `pubspec.yaml` | Added drift, drift_flutter, uuid, crypto dependencies |
| `lib/app/core/translations/app_translations.dart` | Added forgot PIN translations |
| `lib/app/modules/login/bindings/login_binding.dart` | Created (new file) |
| `lib/app/modules/main_screen/bindings/main_screen_binding.dart` | Created (new file) |
| `lib/app/modules/signup/bindings/signup_binding.dart` | Created (new file) |
| `lib/app/modules/workspace_setup/bindings/workspace_setup_binding.dart` | Created (new file) |
| `lib/app/modules/main_screen/controllers/main_screen_controller.dart` | Created (new file) |
| `lib/app/modules/signup/controllers/signup_controller.dart` | Created (new file) |
| `lib/app/modules/workspace_setup/controllers/workspace_setup_controller.dart` | Created (new file) |
| `lib/app/modules/main_screen/views/main_screen_view.dart` | Created (new file) |
| `lib/app/modules/signup/views/signup_view.dart` | Created (new file) |
| `lib/app/modules/workspace_setup/views/workspace_setup_view.dart` | Created (new file) |
| `lib/app/core/services/pin_service.dart` | Created (new file) |
| `lib/database/app_database.dart` | Created (new file) |
| `lib/database/app_database.g.dart` | Created (new file) |
| `lib/database/tables.dart` | Created (new file) |

### Branch Information

- **Branch Name:** `bugfix-stage-1`
- **Created From:** `claude/pensive-goldstine-39851e`
- **Base Commit:** `e35ec5c` (initial commit - KrishiKarobar project foundation)