/// Platform-agnostic authentication service
///
/// Handles authentication for both web (online via Supabase) and
/// Android/mobile (offline via local SQLite)
library;

import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:get/get.dart';

import 'web_auth_service.dart';

import 'package:krishikarobar/app/core/services/pin_service.dart';
import 'package:krishikarobar/database/app_database.dart';
import 'package:drift/drift.dart' as drift;

/// Authentication mode for different platforms
enum AuthMode {
  webOnline, // Web requires internet connection and server-side auth
  mobileLocal, // Android uses local SQLite with offline auth
}

/// Unified authentication result
class AuthResult {
  final bool success;
  final String? errorMessage;
  final String? accountId;

  AuthResult.success(this.accountId) : success = true, errorMessage = null;
  AuthResult.failure(this.errorMessage) : success = false, accountId = null;

  /// Alias for errorMessage - used in controllers
  String? get message => errorMessage;
}

/// Main authentication service that handles platform-specific behavior
class AuthService {
  final PinService _pinService = PinService();
  final WebAuthService _webAuthService;
  final AuthMode _mode;

  AuthService({WebAuthConfig? webConfig, AuthMode? mode})
    : _webAuthService = WebAuthService(config: webConfig),
      _mode = mode ?? (kIsWeb ? AuthMode.webOnline : AuthMode.mobileLocal);

  /// Get current authentication mode
  AuthMode get mode => _mode;

  /// Check if authentication requires internet connection
  bool get requiresInternet => kIsWeb;

  /// Check connectivity for web
  Future<bool> isConnected() async {
    if (!kIsWeb) return true;
    return _webAuthService.isConnected();
  }

  /// Register a new account
  ///
  /// On web: Uses Supabase backend (online-only)
  /// On Android: Uses local SQLite (offline)
  Future<AuthResult> registerAccount({
    required String fullName,
    required String mobileNumber,
    required String pin,
    required String organizationName,
    required String organizationType,
    required String address,
    required double landArea,
    required String landUnit,
    required List<String> farmTypes,
  }) async {
    final normalizedMobile = _normalizeMobileNumber(mobileNumber);

    if (kIsWeb) {
      // Web: Online registration via Supabase
      if (!await isConnected()) {
        return AuthResult.failure('no_internet_connection');
      }

      final result = await _webAuthService.registerAccount(
        fullName: fullName,
        mobileNumber: normalizedMobile,
        pin: pin,
        organizationName: organizationName,
        organizationType: organizationType,
        address: address,
        landArea: landArea,
        landUnit: landUnit,
        farmTypes: farmTypes,
      );

      if (result.success) {
        return AuthResult.success(null);
      } else {
        return AuthResult.failure(result.errorMessage ?? 'registration_failed');
      }
    } else {
      // Android: Local offline registration
      final db = Get.find<AppDatabase>();

      // Check for existing account
      final existing =
          await (db.select(db.accounts)
                ..where((t) => t.mobileNumber.equals(normalizedMobile))
                ..limit(1))
              .getSingleOrNull();

      if (existing != null) {
        return AuthResult.failure('account_exists');
      }

      // Generate salted hash for PIN
      final salt = _pinService.generateSalt();
      final pinHash = _pinService.hashPin(pin, salt);

      // Insert into local database
      try {
        await db
            .into(db.accounts)
            .insert(
              AccountsCompanion(
                mobileNumber: drift.Value(normalizedMobile),
                accountName: drift.Value(fullName),
                accountType: drift.Value(organizationType.toLowerCase()),
                address: drift.Value(address),
                isDefaultOrganization: drift.Value(true),
                pinHash: drift.Value(pinHash),
                pinSalt: drift.Value(salt),
              ),
            );

        return AuthResult.success(null);
      } catch (e) {
        if (e.toString().contains('duplicate') ||
            e.toString().contains('UNIQUE')) {
          return AuthResult.failure('account_exists');
        }
        return AuthResult.failure('signup_error');
      }
    }
  }

  /// Authenticate user
  ///
  /// On web: Server-side PIN verification (online-only)
  /// On Android: Local PIN verification (offline)
  Future<AuthResult> login({
    required String mobileNumber,
    required String pin,
  }) async {
    final normalizedMobile = _normalizeMobileNumber(mobileNumber);

    if (kIsWeb) {
      // Web: Online login via Supabase with server-side PIN verification
      if (!await isConnected()) {
        return AuthResult.failure('no_internet_connection');
      }

      // Check for account lockout locally (temporary measure)
      // Web version should have server-side lockout
      if (_pinService.isLockedOut) {
        return AuthResult.failure('account_locked');
      }

      final result = await _webAuthService.login(
        mobileNumber: normalizedMobile,
        pin: pin,
      );

      if (result.success) {
        _pinService.resetFailedAttempts();
        // Store token securely for web
        return AuthResult.success(null);
      } else {
        // Handle server-side lockout
        if (result.message == 'account_locked') {
          _pinService.recordFailedAttempt(); // Track locally for UI
          return AuthResult.failure('account_locked');
        }
        _pinService.recordFailedAttempt();

        if (_pinService.isLockedOut) {
          return AuthResult.failure('account_locked');
        }

        return AuthResult.failure('login_number_pin_incorrect');
      }
    } else {
      // Android: Local offline login
      final db = Get.find<AppDatabase>();

      final account =
          await (db.select(db.accounts)
                ..where((t) => t.mobileNumber.equals(normalizedMobile))
                ..limit(1))
              .getSingleOrNull();

      if (account == null) {
        return AuthResult.failure('no_account_found_navigate_signup');
      }

      // Check for lockout
      if (_pinService.isLockedOut) {
        return AuthResult.failure('account_locked');
      }

      // Verify PIN locally
      final isPinValid = _pinService.verifyPin(
        pin,
        account.pinHash,
        account.pinSalt,
      );

      if (isPinValid) {
        _pinService.resetFailedAttempts();
        return AuthResult.success(account.id);
      } else {
        _pinService.recordFailedAttempt();
        if (_pinService.isLockedOut) {
          return AuthResult.failure('account_locked');
        }
        return AuthResult.failure('login_number_pin_incorrect');
      }
    }
  }

  /// Check if any account exists
  Future<bool> hasAnyAccount() async {
    if (kIsWeb) {
      // For web, we can't check local DB - authentication requires login
      return false;
    }

    final db = Get.find<AppDatabase>();
    final count = await (db.select(db.accounts))
        .get()
        .then((rows) => rows.length);
    return count > 0;
  }

  /// Get all accounts count (for warning messages)
  Future<int> getAccountCount() async {
    if (kIsWeb) {
      // For web, always show login screen (not account check)
      return 0;
    }

    final db = Get.find<AppDatabase>();
    return await (db.select(db.accounts)).get().then((rows) => rows.length);
  }

  /// Show warning if no account exists
  Future<void> checkAndShowAccountWarning() async {
    final count = await getAccountCount();
    if (count == 0 && !kIsWeb) {
      Get.snackbar(
        'warning'.tr,
        'no_login_details_found'.tr,
        backgroundColor: const Color(0xFFF59E0B).withValues(alpha: 0.9),
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 4),
        margin: const EdgeInsets.only(bottom: 20),
      );
    }
  }

  /// Reset failed attempts
  void resetFailedAttempts() {
    _pinService.resetFailedAttempts();
  }

  String _normalizeMobileNumber(String input) {
    final digits = input.replaceAll(RegExp(r'\D'), '');
    if (digits.length == 10) {
      return '977$digits';
    }
    if (digits.startsWith('977') && digits.length == 13) {
      return digits;
    }
    return digits;
  }
}
