import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/app_theme.dart';
import '../../core/exceptions.dart';
import '../../core/feedback_helper.dart';
import '../../core/responsive.dart';
import '../../core/session_provider.dart';
import '../../data/repositories/user_repository.dart';
import '../widgets/dashboard_widgets.dart';
import '../widgets/password_field.dart';
import '../../l10n/app_localizations.dart';

/// Écran de connexion avec formulaire email / mot de passe.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _loading = false;
  final _repo = UserRepository();

  @override
  void dispose() {
    _nameCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    final l10n = AppLocalizations.of(context);
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      final user = await _repo.login(
        _nameCtrl.text.trim(),
        _passwordCtrl.text.trim(),
      );
      if (!mounted) return;
      if (user != null) {
        await context.read<SessionProvider>().saveSession(user);
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.wrongCredentials),
          backgroundColor: AppColors.danger,
        ),
      );
    } catch (e) {
      if (mounted) {
        showError(context, e is AppException ? e.message : l10n.genericError(e.toString()));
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
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(isDesktop(context) ? 48 : 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    // Logo de l'application
                    ClipRRect(
                      borderRadius: BorderRadius.circular(22),
                      child: Image.asset(
                        'assets/logo_login.png',
                        width: 90,
                        height: 90,
                      ),
                    ),
                    const SizedBox(height: 20),
                    // Titre de connexion
                    Text(
                      l10n.login,
                      style: TextStyle(
                        color: cs.onSurface,
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      l10n.welcome,
                      style: TextStyle(color: cs.onSurface.withValues(alpha: 0.54), fontSize: 14),
                    ),
                    const SizedBox(height: 36),
                    // Champ identifiant (nom, téléphone ou email)
                    TextFormField(
                      controller: _nameCtrl,
                      textInputAction: TextInputAction.next,
                      decoration: InputDecoration(
                        labelText: l10n.identifier,
                        prefixIcon: const Icon(Icons.person_outline),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      validator: (v) => v == null || v.trim().isEmpty ? l10n.nameRequired : null,
                    ),
                    const SizedBox(height: 14),
                    // Champ mot de passe
                    PasswordField(
                      controller: _passwordCtrl,
                      label: l10n.password,
                      validator: (v) => v == null || v.length < 6 ? l10n.shortPassword : null,
                    ),
                    const SizedBox(height: 28),
                    // Bouton de connexion
                    PrimaryButton(
                      label: l10n.signIn,
                      onPressed: _login,
                      isLoading: _loading,
                    ),
                    const SizedBox(height: 16),
                    // Lien vers l'inscription
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(l10n.noAccount, style: TextStyle(color: cs.onSurface.withValues(alpha: 0.54))),
                        GestureDetector(
                          onTap: () => context.push('/register'),
                          child: Text(
                            l10n.signUp,
                            style: TextStyle(color: cs.secondary, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
