import 'dart:async';

import 'package:flutter/services.dart' as fg show PlatformException;

/// Base class for every classified application error.
///
/// [message] is the user-facing text and is always safe to show in a
/// snackbar/dialog. [code] and [details] hold the technical reason and are
/// meant for debug logs only.
abstract class AppException implements Exception {
  const AppException(this.message, {this.code, this.details});

  final String message;
  final String? code;
  final Object? details;

  static const String genericMessage =
      'Unable to complete the request. Please try again.';

  /// User-facing message for any error object.
  static String messageOf(Object? error) {
    if (error == null) return genericMessage;
    if (error is AppException) return error.message;
    return from(error).message;
  }

  /// Classifies a raw error into the matching [AppException] category.
  static AppException from(Object error, {String? operation, String? path}) {
    if (error is AppException) return error;

    final details = _details(error, operation, path);

    // Check for Dart's FormatException (from async parsing) and TypeError
    // Note: We use a different approach to avoid conflict with DataFormatException
    if (error is TypeError) {
      return DataValidationException(code: 'invalid-data', details: details);
    }
    if (error.toString().startsWith('FormatException') ||
        error.toString().contains('format exception')) {
      return DataValidationException(code: 'invalid-data', details: details);
    }

    // Check for Flutter platform exceptions
    if (error is fg.PlatformException) {
      final code = error.code.trim().toLowerCase();

      if (code.contains('permission')) {
        return AuthorizationException.dataAccess(code: code, details: details);
      }

      if (code.contains('network')) {
        return NetworkException(code: code, details: details);
      }

      return OperationException(code: code, details: details);
    }

    final text = error.toString().toLowerCase();

    if (error is TimeoutException ||
        text.contains('socketexception') ||
        text.contains('failed host lookup') ||
        text.contains('network is unreachable')) {
      return NetworkException(code: 'network-unreachable', details: details);
    }

    return OperationException(code: 'unknown', details: details);
  }

  static String _details(Object error, String? operation, String? path) {
    final buffer = StringBuffer();

    if (operation != null) buffer.write('$operation ');
    if (path != null) buffer.write('[$path] ');

    buffer.write(error.toString());

    return buffer.toString();
  }

  @override
  String toString() {
    final reason = details == null ? '' : ' | $details';
    return '$runtimeType(${code ?? '-'}): $message$reason';
  }
}

/// Not signed in, session expired, or the account cannot be used.
class AuthenticationException extends AppException {
  const AuthenticationException(super.message, {super.code, super.details});

  const AuthenticationException.required({String? code, Object? details})
    : this(
        'Authentication required. Please sign in again.',
        code: code ?? 'unauthenticated',
        details: details,
      );

  const AuthenticationException.inactiveAccount({Object? details})
    : this(
        'Your account is inactive. Please contact the administrator.',
        code: 'account-inactive',
        details: details,
      );

  const AuthenticationException.suspendedAccount({Object? details})
    : this(
        'Your account has been suspended. Please contact the administrator.',
        code: 'account-suspended',
        details: details,
      );

  const AuthenticationException.profileNotLinked({Object? details})
    : this(
        'Your account is not linked to a user profile. '
        'Please contact the administrator.',
        code: 'profile-not-linked',
        details: details,
      );
}

/// The signed-in user lacks the privilege for this operation, or Firebase
/// refused the read/write.
class AuthorizationException extends AppException {
  const AuthorizationException(super.message, {super.code, super.details});

  const AuthorizationException.permission({String? code, Object? details})
    : this(
        "You don't have permission to perform this action.",
        code: code ?? 'permission-required',
        details: details,
      );

  const AuthorizationException.dataAccess({String? code, Object? details})
    : this(
        "Access denied. You don't have permission to access this data.",
        code: code ?? 'permission-denied',
        details: details,
      );
}

/// The user holds the privilege but not for this particular record.
class RecordAccessException extends AppException {
  const RecordAccessException({String? code, Object? details})
    : super(
        "You don't have access to this record.",
        code: code ?? 'record-access-denied',
        details: details,
      );
}

/// Stored/incoming data could not be validated or parsed into a model.
class DataValidationException extends AppException {
  const DataValidationException({
    String? message,
    String? code,
    Object? details,
  }) : super(
         message ??
             'The data format is invalid. '
                 'Please check the information and try again.',
         code: code ?? 'invalid-data',
         details: details,
       );
}

/// The requested record does not exist.
class RecordNotFoundException extends AppException {
  const RecordNotFoundException({String? code, Object? details})
    : super(
        'The requested record was not found.',
        code: code ?? 'not-found',
        details: details,
      );
}

/// Connectivity failure.
class NetworkException extends AppException {
  const NetworkException({String? code, Object? details})
    : super(
        'Network error. Please check your internet connection and try again.',
        code: code ?? 'network-error',
        details: details,
      );
}

/// GPS/Location services exception.
class LocationException extends AppException {
  const LocationException(super.message, {super.code, super.details});

  const LocationException.permissionDenied({Object? details})
    : this(
        'Location permission denied. Please grant location permission to proceed.',
        code: 'permission-denied',
        details: details,
      );

  const LocationException.permissionPermanentlyDenied({Object? details})
    : this(
        'Location permission permanently denied. Please enable location permissions in device settings.',
        code: 'permission-permanently-denied',
        details: details,
      );

  const LocationException.serviceDisabled({Object? details})
    : this(
        'Location service is disabled. Please enable GPS/location on your device.',
        code: 'service-disabled',
        details: details,
      );

  const LocationException.acquisitionFailed({String? message, Object? details})
    : this(
        message ?? 'Failed to acquire GPS location. Please try again.',
        code: 'acquisition-failed',
        details: details,
      );

  LocationException.poorAccuracy({double? accuracy, Object? details})
    : super(
        'Location accuracy is too poor${accuracy != null ? ' (${accuracy.toStringAsFixed(1)}m)' : ''}. Please move to an open area with clear sky view.',
        code: 'poor-accuracy',
        details: details,
      );
}

/// Any other operation failure.
class OperationException extends AppException {
  const OperationException({String? code, Object? details})
    : super(
        AppException.genericMessage,
        code: code ?? 'operation-failed',
        details: details,
      );
}

/// Stored/incoming data format validation errors.
class DataFormatException extends AppException {
  const DataFormatException({
    String? message,
    String? code,
    Object? details,
  }) : super(
         message ?? 'Invalid format. Please check your input.',
         code: code ?? 'invalid-format',
         details: details,
       );
}

/// Platform-specific operation failure.
class AppPlatformException extends AppException {
  final String code;

  AppPlatformException(this.code, {Object? details})
    : super(
        _platformMessage(code),
        code: code,
        details: details,
      );

  static String _platformMessage(String code) {
    switch (code) {
      case 'INVALID_LOGIN_CREDENTIALS':
        return 'Invalid login credentials. Please check your information.';
      case 'too-many-requests':
        return 'Too many requests. Please try again later.';
      case 'invalid-argument':
        return 'Invalid argument provided.';
      case 'invalid-password':
        return 'Incorrect password. Please try again.';
      case 'invalid-phone-number':
        return 'The provided phone number is invalid.';
      case 'operation-not-allowed':
        return 'This operation is not allowed.';
      case 'session-cookie-expired':
        return 'Session expired. Please sign in again.';
      case 'uid-already-exists':
        return 'The provided ID is already in use.';
      case 'sign_in_failed':
        return 'Sign-in failed. Please try again.';
      case 'network-request-failed':
        return 'Network request failed. Please check your internet connection.';
      case 'internal-error':
        return 'Internal error. Please try again later.';
      case 'invalid-verification-code':
        return 'Invalid verification code. Please enter a valid code.';
      case 'invalid-verification-id':
        return 'Invalid verification ID. Please request a new verification code.';
      case 'quota-exceeded':
        return 'Quota exceeded. Please try again later.';
      default:
        return 'An unexpected error occurred. Please try again.';
    }
  }
}

/// Generic operation error with code for classification.
class OperationError implements Exception {
  final String code;
  final String message;

  OperationError(this.code, [this.message = 'An error occurred']);

  @override
  String toString() => 'OperationError($code): $message';
}
