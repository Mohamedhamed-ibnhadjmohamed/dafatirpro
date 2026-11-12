import 'package:flutter/material.dart';

import 'exceptions.dart';
import 'logger_service.dart';

/// Affiche un SnackBar de succès avec un message donné.
void showSuccess(BuildContext context, String message) {
  final scheme = Theme.of(context).colorScheme;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message, style: TextStyle(color: scheme.onSecondary)),
        backgroundColor: scheme.secondary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        margin: const EdgeInsets.all(12),
        duration: const Duration(seconds: 2),
      ),
    );
}

/// Affiche un SnackBar d'erreur avec un message donné.
void showError(BuildContext context, String message) {
  final scheme = Theme.of(context).colorScheme;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message, style: TextStyle(color: scheme.onError)),
        backgroundColor: scheme.error,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        margin: const EdgeInsets.all(12),
        duration: const Duration(seconds: 3),
      ),
    );
}

/// Affiche un SnackBar adapté au type d'exception.
/// Enregistre l'erreur dans le logger avant affichage.
void showException(BuildContext context, AppException e) {
  LoggerService.instance.exception(e);
  showError(context, e.message);
}
