import 'package:flutter/material.dart';

import '../../core/app_theme.dart';

/// Affiche une boîte de dialogue de confirmation personnalisée.
///
/// [context] Le contexte de build.
/// [title] Titre de la boîte de dialogue.
/// [message] Message explicatif.
/// [confirmLabel] Texte du bouton de confirmation.
/// [confirmColor] Couleur de l'action de confirmation (brique par défaut).
/// [cancelLabel] Texte du bouton d'annulation.
/// Retourne `true` si l'utilisateur a confirmé, `null` ou `false` sinon.
Future<bool?> showConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  Color? confirmColor,
  required String cancelLabel,
}) {
  final palette = context.palette;
  return showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          style: TextButton.styleFrom(foregroundColor: palette.ink2),
          child: Text(cancelLabel),
        ),
        TextButton(
          onPressed: () => Navigator.pop(ctx, true),
          style: TextButton.styleFrom(
            foregroundColor: confirmColor ?? palette.brick,
          ),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
}
