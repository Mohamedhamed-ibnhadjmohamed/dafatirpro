import 'dart:developer' as developer;
import 'exceptions.dart';

/// Niveaux de日志.
enum LogLevel { debug, info, warning, error }

/// Service centralisé de journalisation.
/// Écrit dans la console Dart via `developer.log` pour une intégration IDE.
class LoggerService {
  static final LoggerService instance = LoggerService._();
  LoggerService._();

  bool _enabled = true;
  LogLevel _minLevel = LogLevel.debug;

  /// Configure le logger.
  void configure({bool? enabled, LogLevel? minLevel}) {
    if (enabled != null) _enabled = enabled;
    if (minLevel != null) _minLevel = minLevel;
  }

  bool get isEnabled => _enabled;

  void debug(String message, {String? tag}) => _log(LogLevel.debug, message, tag: tag);
  void info(String message, {String? tag}) => _log(LogLevel.info, message, tag: tag);
  void warning(String message, {String? tag}) => _log(LogLevel.warning, message, tag: tag);

  void error(String message, {String? tag, Object? error, StackTrace? stackTrace}) {
    _log(LogLevel.error, message, tag: tag, error: error, stackTrace: stackTrace);
  }

  void exception(AppException e, {String? tag}) {
    _log(LogLevel.error, e.toString(), tag: tag ?? e.code, error: e, stackTrace: e.stackTrace);
  }

  void _log(LogLevel level, String message, {String? tag, Object? error, StackTrace? stackTrace}) {
    if (!_enabled || level.index < _minLevel.index) return;
    final prefix = '[${level.name.toUpperCase()}]${tag != null ? '[$tag]' : ''}';
    developer.log('$prefix $message', error: error, stackTrace: stackTrace);
  }
}
