import 'package:flutter/material.dart';
import '../../core/app_theme.dart';

/// Champ de saisie de mot de passe avec bascule d'affichage/masquage du texte.
class PasswordField extends StatefulWidget {
  final TextEditingController controller;
  final String label;
  final String? Function(String?)? validator;

  const PasswordField({
    super.key,
    required this.controller,
    this.label = '',
    this.validator,
  });

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

/// État du champ mot de passe, gère l'affichage ou le masquage du texte saisi.
class _PasswordFieldState extends State<PasswordField> {
  bool _obscure = true;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return TextFormField(
      controller: widget.controller,
      obscureText: _obscure,
      style: TextStyle(color: cs.onSurface),
      validator: widget.validator,
      decoration: InputDecoration(
        labelText: widget.label,
        labelStyle: TextStyle(color: cs.onSurface.withValues(alpha: 0.6)),
        // Icône de cadenas en préfixe
        prefixIcon: Icon(Icons.lock_outline, color: cs.onSurface.withValues(alpha: 0.54)),
        // Bouton pour afficher/masquer le mot de passe
        suffixIcon: IconButton(
          icon: Icon(
            _obscure ? Icons.visibility_off : Icons.visibility,
            color: cs.onSurface.withValues(alpha: 0.38),
          ),
          onPressed: () => setState(() => _obscure = !_obscure),
        ),
        filled: true,
        fillColor: cs.surface,
        // Bordure par défaut invisible
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide.none,
        ),
        // Bordure au focus
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(color: cs.secondary),
        ),
        // Bordure en cas d'erreur
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: Colors.redAccent),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: Colors.redAccent),
        ),
      ),
    );
  }
}
