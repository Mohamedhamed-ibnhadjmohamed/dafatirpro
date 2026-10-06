import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'logger_service.dart';

/// Hachage SHA-256 des mots de passe avec un sel applicatif fixe.
/// Le sel fixe garantit que la connexion reste valide même si l'identifiant
/// (nom) est modifié.
class PasswordHasher {
  static const _tag = 'PasswordHasher';
  static const _salt = 'dafatir_salt_2024';

  static String hash(String password) {
    final key = utf8.encode('$_salt:$password');
    return sha256.convert(key).toString();
  }

  static bool verify(String password, String storedHash) {
    if (isHashed(storedHash)) {
      return hash(password) == storedHash;
    }
    LoggerService.instance.error('Invalid hash format', tag: _tag);
    return false;
  }

  static bool isHashed(String stored) {
    return stored.length == 64 && RegExp(r'^[a-f0-9]+$').hasMatch(stored);
  }
}