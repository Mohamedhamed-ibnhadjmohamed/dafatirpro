import 'package:flutter_test/flutter_test.dart';
import 'package:dafatirpro/core/password_hasher.dart';

void main() {
  group('PasswordHasher', () {
    test('hash produces a non-empty string', () {
      final hash = PasswordHasher.hash('mypassword');
      expect(hash, isNotEmpty);
      expect(hash.length, greaterThan(10));
    });

    test('same password produce same hash (deterministic)', () {
      final hash1 = PasswordHasher.hash('secret');
      final hash2 = PasswordHasher.hash('secret');
      expect(hash1, equals(hash2));
    });

    test('different password produces different hash', () {
      final hash1 = PasswordHasher.hash('pass1');
      final hash2 = PasswordHasher.hash('pass2');
      expect(hash1, isNot(equals(hash2)));
    });

    test('verify returns true for correct password', () {
      final hash = PasswordHasher.hash('correct');
      expect(PasswordHasher.verify('correct', hash), isTrue);
    });

    test('verify returns false for wrong password', () {
      final hash = PasswordHasher.hash('correct');
      expect(PasswordHasher.verify('wrong', hash), isFalse);
    });

    test('isHashed returns true for SHA-256 hash', () {
      final hash = PasswordHasher.hash('test');
      expect(PasswordHasher.isHashed(hash), isTrue);
    });

    test('isHashed returns false for plaintext', () {
      expect(PasswordHasher.isHashed('plaintext'), isFalse);
    });

    test('verify returns false for plaintext password', () {
      expect(PasswordHasher.verify('pwd', 'plaintext'), isFalse);
    });
  });
}