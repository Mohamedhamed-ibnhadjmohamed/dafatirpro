/// Classe de base pour toutes les exceptions applicatives.
class AppException implements Exception {
  final String message;
  final String? code;
  final StackTrace? stackTrace;

  const AppException(this.message, {this.code, this.stackTrace});

  @override
  String toString() => '[$code] $message';
}

/// Exception liée à la base de données SQLite.
class DatabaseException extends AppException {
  const DatabaseException(super.message, {super.code = 'DB_ERROR', super.stackTrace});
}

/// Exception liée à la validation des données.
class ValidationException extends AppException {
  const ValidationException(super.message, {super.code = 'VALIDATION_ERROR', super.stackTrace});
}

/// Exception liée à l'authentification.
class AuthException extends AppException {
  const AuthException(super.message, {super.code = 'AUTH_ERROR', super.stackTrace});
}

/// Exception liée à l'export/import de données.
class ExportException extends AppException {
  const ExportException(super.message, {super.code = 'EXPORT_ERROR', super.stackTrace});
}

/// Exception liée à la sauvegarde/restauration.
class BackupException extends AppException {
  const BackupException(super.message, {super.code = 'BACKUP_ERROR', super.stackTrace});
}

/// Exception lorsqu'une ressource est introuvable.
class NotFoundException extends AppException {
  const NotFoundException(super.message, {super.code = 'NOT_FOUND', super.stackTrace});
}

/// Exception liée aux notifications.
class NotificationException extends AppException {
  const NotificationException(super.message, {super.code = 'NOTIFICATION_ERROR', super.stackTrace});
}
