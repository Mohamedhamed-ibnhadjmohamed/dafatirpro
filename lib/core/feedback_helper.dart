import 'package:flutter/material.dart';
import 'app_theme.dart';
import 'exceptions.dart';
import 'logger_service.dart';

/// Affiche un SnackBar de succès (fond vert) avec un message donné.
void showSuccess(BuildContext context, String message) {
  final cs = Theme.of(context).colorScheme;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message, style: TextStyle(color: cs.surface)),
        backgroundColor: AppColors.success,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.sm)),
        margin: const EdgeInsets.all(12),
        duration: const Duration(seconds: 2),
      ),
    );
}

/// Affiche un SnackBar d'erreur (fond rouge) avec un message donné.
void showError(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(color: Colors.white)),
        backgroundColor: AppColors.danger,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.sm)),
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
