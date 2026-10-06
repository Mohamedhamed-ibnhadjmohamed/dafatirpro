import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/feedback_helper.dart';
import '../../core/exceptions.dart';
import '../../data/models/user.dart';
import '../../data/repositories/user_repository.dart';
import '../widgets/dashboard_widgets.dart';
import '../widgets/password_field.dart';
import '../../l10n/app_localizations.dart';

/// Écran d'inscription avec formulaire nom, email, mot de passe et confirmation.
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  bool _loading = false;
  final _repo = UserRepository();

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    final l10n = AppLocalizations.of(context);
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      final user = User(
        name: _nameCtrl.text.trim(),
        email: _emailCtrl.text.trim().isEmpty ? null : _emailCtrl.text.trim(),
        password: _passwordCtrl.text.trim(),
        createdAt: DateTime.now(),
      );
      await _repo.insertUser(user);
      if (!mounted) return;
      showSuccess(context, l10n.accountCreated);
      context.go('/login');
    } catch (e) {
      if (!mounted) return;
      if (e is AppException) {
        showError(context, e.message);
      } else {
        showError(context, l10n.genericError(e.toString()));
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(l10n.register),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Logo
                Center(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(22),
                    child: Image.asset(
                      'assets/logo_register.png',
                      width: 80,
                      height: 80,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                // Titre de l'écran
                Text(
                  l10n.register,
                  style: TextStyle(color: cs.onSurface, fontSize: 26, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 6),
                Text(
                  l10n.welcome,
                  style: TextStyle(color: cs.onSurface.withValues(alpha: 0.54), fontSize: 14),
                ),
                const SizedBox(height: 30),
                // Champ nom complet
                AppTextField(
                  label: l10n.fullName,
                  controller: _nameCtrl,
                  prefixIcon: Icons.person_outline,
                  validator: (v) => v == null || v.isEmpty ? l10n.nameRequired : null,
                ),
                const SizedBox(height: 14),
                // Champ email (optionnel)
                TextFormField(
                  controller: _emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(
                    labelText: l10n.email,
                    prefixIcon: const Icon(Icons.email_outlined),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return null;
                    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v.trim())) {
                      return l10n.emailInvalid;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),
                // Champ mot de passe
                PasswordField(
                  controller: _passwordCtrl,
                  label: l10n.password,
                  validator: (v) => v == null || v.length < 6 ? l10n.shortPassword : null,
                ),
                const SizedBox(height: 14),
                // Champ confirmation mot de passe
                PasswordField(
                  controller: _confirmCtrl,
                  label: l10n.confirmPassword,
                  validator: (v) => v != _passwordCtrl.text ? l10n.passwordMismatch : null,
                ),
                const SizedBox(height: 32),
                // Bouton d'inscription
                PrimaryButton(
                  label: l10n.signUp,
                  onPressed: _register,
                  isLoading: _loading,
                ),
                const SizedBox(height: 16),
                // Lien vers la connexion
                Center(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(l10n.alreadyAccount, style: TextStyle(color: cs.onSurface.withValues(alpha: 0.54))),
                      GestureDetector(
                        onTap: () => context.go('/login'),
                        child: Text(
                          l10n.signIn,
                          style: TextStyle(color: cs.secondary, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
