/// Web-specific authentication service using Supabase backend
///
/// This service handles online-only authentication for web clients.
/// Android/mobile uses local SQLite authentication instead.
library;

import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:connectivity_plus/connectivity_plus.dart';

/// Configuration for the authentication backend
class WebAuthConfig {
  final String baseUrl;
  final String apiKey;

  const WebAuthConfig({
    required this.baseUrl,
    required this.apiKey,
  });

  // For development - override with production values
  static const dev = WebAuthConfig(
    baseUrl: 'https://krishikarobar-backend.example.com',
    apiKey: 'dev-api-key',
  );

  static const prod = WebAuthConfig(
    baseUrl: 'https://krishikarobar-backend.example.com',
    apiKey: 'prod-api-key',
  );
}

/// Response from authentication API
class AuthResponse {
  final bool success;
  final String? token;
  final String? errorMessage;
  final Map<String, dynamic>? userData;

  AuthResponse.success(this.token, this.userData)
    : success = true, errorMessage = null;

  AuthResponse.failure(this.errorMessage)
    : success = false, token = null, userData = null;

  /// Alias for errorMessage - used in auth_service.dart
  String? get message => errorMessage;
}

/// Web authentication service using Supabase backend
class WebAuthService {
  final WebAuthConfig _config;
  final Connectivity _connectivity = Connectivity();

  WebAuthService({WebAuthConfig? config})
    : _config = config ?? WebAuthConfig.dev;

  /// Check if device has internet connectivity
  Future<bool> isConnected() async {
    try {
      final results = await _connectivity.checkConnectivity();
      // connectivity_plus returns List<ConnectivityResult>
      // Check if any result indicates no connectivity
      if (results.isEmpty || results.every((r) => r == ConnectivityResult.none)) {
        return false;
      }
      return true;
    } catch (_) {
      // If connectivity check fails, assume connected
      return true;
    }
  }

  /// Register a new account on the web
  ///
  /// On web, this requires internet connection and uses Supabase backend
  Future<AuthResponse> registerAccount({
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
    // Web requires internet connection for registration
    if (!await isConnected()) {
      return AuthResponse.failure('no_internet_connection');
    }

    try {
      final response = await http.post(
        Uri.parse('$_config.baseUrl/api/v1/auth/register'),
        headers: {
          'Content-Type': 'application/json',
          'apikey': _config.apiKey,
        },
        body: jsonEncode({
          'full_name': fullName,
          'mobile_number': mobileNumber,
          'pin': pin, // Server will hash and store securely
          'organization': {
            'name': organizationName,
            'type': organizationType,
            'address': address,
            'land_area': landArea,
            'land_unit': landUnit,
            'farm_types': farmTypes,
          },
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body);
        return AuthResponse.success(
          data['access_token'] ?? data['token'],
          data['user'] ?? data['data'],
        );
      } else {
        final error = jsonDecode(response.body);
        return AuthResponse.failure(error['message'] ?? 'registration_failed');
      }
    } catch (e) {
      return AuthResponse.failure('registration_error');
    }
  }

  /// Login with mobile number and PIN
  ///
  /// On web, this authenticates against the Supabase backend
  /// PIN verification is done server-side for security
  Future<AuthResponse> login({
    required String mobileNumber,
    required String pin,
  }) async {
    // Web requires internet connection for login
    if (!await isConnected()) {
      return AuthResponse.failure('no_internet_connection');
    }

    try {
      final response = await http.post(
        Uri.parse('$_config.baseUrl/api/v1/auth/login'),
        headers: {
          'Content-Type': 'application/json',
          'apikey': _config.apiKey,
        },
        body: jsonEncode({
          'mobile_number': mobileNumber,
          'pin': pin,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return AuthResponse.success(
          data['access_token'] ?? data['token'],
          data['user'] ?? data,
        );
      } else if (response.statusCode == 401) {
        final error = jsonDecode(response.body);
        return AuthResponse.failure(error['message'] ?? 'invalid_credentials');
      } else {
        final error = jsonDecode(response.body);
        return AuthResponse.failure(error['message'] ?? 'login_failed');
      }
    } catch (e) {
      return AuthResponse.failure('login_error');
    }
  }

  /// Verify authentication token
  Future<AuthResponse> verifyToken(String token) async {
    if (!await isConnected()) {
      return AuthResponse.failure('no_internet_connection');
    }

    try {
      final response = await http.get(
        Uri.parse('$_config.baseUrl/api/v1/auth/verify'),
        headers: {
          'Authorization': 'Bearer $token',
          'apikey': _config.apiKey,
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return AuthResponse.success(token, data['user'] ?? data);
      } else {
        return AuthResponse.failure('token_invalid');
      }
    } catch (e) {
      return AuthResponse.failure('verification_error');
    }
  }

  /// Check if account exists with given mobile number
  Future<bool> accountExists(String mobileNumber) async {
    if (!await isConnected()) {
      // Fall back to local check if offline
      return false;
    }

    try {
      final response = await http.get(
        Uri.parse('$_config.baseUrl/api/v1/accounts/exists/$mobileNumber'),
        headers: {
          'apikey': _config.apiKey,
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['exists'] ?? false;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  /// Reset failed login attempts (server-side)
  Future<void> resetFailedAttempts(String mobileNumber) async {
    if (!await isConnected()) return;

    try {
      await http.post(
        Uri.parse('$_config.baseUrl/api/v1/auth/reset-attempts'),
        headers: {
          'Content-Type': 'application/json',
          'apikey': _config.apiKey,
        },
        body: jsonEncode({'mobile_number': mobileNumber}),
      );
    } catch (e) {
      // Silently fail - local lockout will be handled
    }
  }
}