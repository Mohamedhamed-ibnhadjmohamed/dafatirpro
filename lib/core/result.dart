import 'exceptions.dart';

// TODO: Result<T> est défini mais non utilisé dans le projet.
// Migrer les repositories vers ce pattern ou supprimer ce fichier.

/// Représente le résultat typé d'une opération qui peut échouer.
/// - [Success] : l'opération a réussi avec une valeur de type [T].
/// - [Failure] : l'opération a échoué avec une [AppException].
sealed class Result<T> {
  const Result();

  bool get isSuccess => this is Success<T>;
  bool get isFailure => this is Failure<T>;

  T? get valueOrNull => switch (this) { Success(:final value) => value, _ => null };
  AppException? get exceptionOrNull => switch (this) { Failure(:final exception) => exception, _ => null };

  R fold<R>(R Function(T value) onSuccess, R Function(AppException exception) onFailure);
}

/// Succès contenant la valeur de retour.
class Success<T> extends Result<T> {
  final T value;
  const Success(this.value);

  @override
  R fold<R>(R Function(T value) onSuccess, R Function(AppException exception) onFailure) => onSuccess(value);
}

/// Échec contenant l'exception.
class Failure<T> extends Result<T> {
  final AppException exception;
  const Failure(this.exception);

  @override
  R fold<R>(R Function(T value) onSuccess, R Function(AppException exception) onFailure) => onFailure(exception);
}

/// Extension pour créer facilement un [Success] ou [Failure].
extension ResultExtensions<T> on T {
  Result<T> get asSuccess => Success(this);
}

extension FutureResultExtensions<T> on Future<T> {
  /// Exécute l'opération et capture les exceptions en [Result].
  /// Convertit toute [Exception] en [AppException] appropriée.
  Future<Result<T>> toResult({String? fallbackMessage}) async {
    try {
      return Success(await this);
    } on AppException {
      rethrow;
    } catch (e, st) {
      return Failure(
        AppException(fallbackMessage ?? 'Une erreur est survenue', stackTrace: st),
      );
    }
  }
}

/// Capture une opération synchrone en [Result].
Result<T> captureSync<T>(T Function() fn, {String? fallbackMessage}) {
  try {
    return Success(fn());
  } on AppException {
    rethrow;
  } catch (e, st) {
    return Failure(AppException(fallbackMessage ?? 'Une erreur est survenue', stackTrace: st));
  }
}
