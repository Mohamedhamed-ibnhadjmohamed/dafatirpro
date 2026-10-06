import 'package:flutter/material.dart';
import '../../core/app_theme.dart';

/// Affiche une boîte de dialogue de confirmation personnalisée.
///
/// [context] Le contexte de build.
/// [title] Titre de la boîte de dialogue.
/// [message] Message explicatif.
/// [confirmLabel] Texte du bouton de confirmation.
/// [confirmColor] Couleur du texte de confirmation (défaut : [AppColors.danger]).
/// [cancelLabel] Texte du bouton d'annulation.
/// Retourne `true` si l'utilisateur a confirmé, `null` ou `false` sinon.
Future<bool?> showConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  Color confirmColor = AppColors.danger,
  required String cancelLabel,
}) {
  final cs = Theme.of(context).colorScheme;
  return showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: cs.surface,
      elevation: 8,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
      title: Text(title, style: TextStyle(color: cs.onSurface)),
      content: Text(message, style: TextStyle(color: cs.onSurface.withValues(alpha: 0.7))),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: Text(cancelLabel, style: TextStyle(color: cs.onSurface.withValues(alpha: 0.54))),
        ),
        TextButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(confirmLabel, style: TextStyle(color: confirmColor)),
        ),
      ],
    ),
  );
}
