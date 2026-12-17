import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

/// Salted, stretched SHA-256 password hashing backed by `package:crypto`
/// so passwords are never stored in plain text in SQLite (`users.password_hash`).
class PasswordHasher {
  const PasswordHasher._();

  static String generateSalt({int length = 16}) {
    final random = Random.secure();
    const chars = 'abcdefghijklmnopqrstuvwxyz0123456789';
    return List.generate(length, (_) => chars[random.nextInt(chars.length)])
        .join();
  }

  static String hashPassword(String password, String salt) {
    var current = '$salt:$password';
    for (var i = 0; i < 1000; i++) {
      current = sha256.convert(utf8.encode('$current:$salt')).toString();
    }
    return current;
  }

  /// Creates a self-contained salted hash string (`<salt>$<sha256_hex>`)
  /// suitable for storage in a single `password_hash` SQLite column.
  static String createSaltedHash(String password) {
    final salt = generateSalt();
    final digest = hashPassword(password, salt);
    return '$salt\$$digest';
  }

  /// Verifies a plaintext [password] against a stored `<salt>$<sha256_hex>` string.
  static bool verifySaltedHash({
    required String password,
    required String storedHash,
  }) {
    final parts = storedHash.split('\$');
    if (parts.length != 2) return false;
    return verifyPassword(
      password: password,
      salt: parts[0],
      expectedHash: parts[1],
    );
  }

  static bool verifyPassword({
    required String password,
    required String salt,
    required String expectedHash,
  }) {
    return hashPassword(password, salt) == expectedHash;
  }
}
