import 'dart:typed_data';
import 'dart:convert';

import 'package:crypto/crypto.dart';

class PinService {
  final int lockoutThreshold = 5;
  final Duration lockoutDuration = const Duration(minutes: 15);
  int _failedAttempts = 0;
  DateTime _lockoutStartTime = DateTime.fromMillisecondsSinceEpoch(0);
  bool _isLockedOut = false;

  bool get isLockedOut => _isLockedOut;
  int get failedAttempts => _failedAttempts;

  String generateSalt([int length = 32]) {
    final random = Uint8List(length);
    final now = DateTime.now();
    for (int i = 0; i < length; i++) {
      random[i] = (now.microsecondsSinceEpoch >> (i * 5)) & 0xff;
    }
    final hash = sha256.convert(random);
    return base64Encode(hash.bytes);
  }

  String hashPin(String pin, String salt) {
    final saltBytes = base64Decode(salt);
    final pinBytes = pin.codeUnits;

    final combined = Uint8List(saltBytes.length + pinBytes.length);
    combined.setAll(0, saltBytes);
    combined.setAll(saltBytes.length, pinBytes);

    final digest = sha256.convert(combined);
    return digest.toString();
  }

  bool verifyPin(String enteredPin, String storedHash, String salt) {
    if (_isLockedOut) {
      if (DateTime.now().difference(_lockoutStartTime) > lockoutDuration) {
        _resetLockout();
      } else {
        return false;
      }
    }

    final computedHash = hashPin(enteredPin, salt);
    return _constantTimeCompare(computedHash, storedHash);
  }

  void recordFailedAttempt() {
    _failedAttempts++;
    if (_failedAttempts >= lockoutThreshold) {
      _lockoutStartTime = DateTime.now();
      _isLockedOut = true;
    }
  }

  void resetFailedAttempts() {
    _failedAttempts = 0;
    _isLockedOut = false;
  }

  void _resetLockout() {
    _isLockedOut = false;
    _failedAttempts = 0;
    _lockoutStartTime = DateTime.fromMillisecondsSinceEpoch(0);
  }

  bool _constantTimeCompare(String a, String b) {
    if (a.length != b.length) return false;
    int result = 0;
    for (int i = 0; i < a.length; i++) {
      result |= a.codeUnitAt(i) ^ b.codeUnitAt(i);
    }
    return result == 0;
  }
}
