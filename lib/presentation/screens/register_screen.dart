import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/app_theme.dart';
import '../../core/exceptions.dart';
import '../../core/feedback_helper.dart';
import '../../core/session_provider.dart';
import '../../data/models/user.dart';
import '../../data/repositories/user_repository.dart';
import '../../l10n/app_localizations.dart';
import '../widgets/carnet_ui.dart';
import '../widgets/dashboard_widgets.dart';
import '../widgets/password_field.dart';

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
      final session = context.read<SessionProvider>();
      final guestId = session.isGuest ? session.currentUserId : null;
      final user = User(
        name: _nameCtrl.text.trim(),
        email: _emailCtrl.text.trim().isEmpty ? null : _emailCtrl.text.trim(),
        password: _passwordCtrl.text.trim(),
        createdAt: DateTime.now(),
      );
      final newUserId = await _repo.insertUser(user);
      // Si l'utilisateur utilisait l'application sans compte, ses données
      // locales sont automatiquement rattachées au nouveau compte.
      if (guestId != null) {
        await _repo.transferDataToUser(guestId, newUserId);
      }
      if (!mounted) return;
      await session.saveSession(user.copyWith(id: newUserId));
      if (!mounted) return;
      showSuccess(
        context,
        guestId != null ? l10n.localDataMoved : l10n.accountCreated,
      );
      context.go('/home');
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
    final palette = context.palette;
    final text = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: palette.paper,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        leading: IconButton(
          tooltip: l10n.back,
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: SafeArea(
        top: false,
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 4, 24, 30),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 430),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const BrandMark(size: 38),
                        const SizedBox(width: 10),
                        Text(
                          'Dafatir',
                          style: text.titleLarge?.copyWith(fontSize: 20),
                        ),
                        const SizedBox(width: 7),
                        const ProBadge(),
                      ],
                    ),
                    const SizedBox(height: 26),
                    Text(
                      l10n.register,
                      style: text.headlineLarge?.copyWith(fontSize: 32),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l10n.registerSubtitle,
                      style: text.bodyMedium?.copyWith(
                        color: palette.ink2,
                        fontSize: 12,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 22),
                    Divider(color: palette.rule, height: 1),
                    const SizedBox(height: 22),
                    AppTextField(
                      label: l10n.fullName,
                      controller: _nameCtrl,
                      prefixIcon: Icons.person_outline_rounded,
                      textInputAction: TextInputAction.next,
                      validator: (v) => v == null || v.trim().isEmpty
                          ? l10n.nameRequired
                          : null,
                    ),
                    const SizedBox(height: 13),
                    TextFormField(
                      controller: _emailCtrl,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      style: text.bodyLarge?.copyWith(
                        color: palette.ink,
                        fontSize: 14,
                      ),
                      decoration: InputDecoration(
                        labelText: l10n.email,
                        prefixIcon: const Icon(Icons.mail_outline_rounded, size: 19),
                      ),
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) return null;
                        if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                            .hasMatch(v.trim())) {
                          return l10n.emailInvalid;
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 13),
                    PasswordField(
                      controller: _passwordCtrl,
                      label: l10n.password,
                      textInputAction: TextInputAction.next,
                      validator: (v) => v == null || v.length < 6
                          ? l10n.shortPassword
                          : null,
                    ),
                    const SizedBox(height: 13),
                    PasswordField(
                      controller: _confirmCtrl,
                      label: l10n.confirmPassword,
                      textInputAction: TextInputAction.done,
                      validator: (v) => v != _passwordCtrl.text
                          ? l10n.passwordMismatch
                          : null,
                    ),
                    const SizedBox(height: 26),
                    PrimaryButton(
                      label: l10n.signUp,
                      onPressed: _register,
                      isLoading: _loading,
                      icon: Icons.check_rounded,
                    ),
                    const SizedBox(height: 20),
                    Center(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            l10n.alreadyAccount,
                            style: text.bodySmall?.copyWith(
                              color: palette.ink2,
                              fontSize: 12,
                            ),
                          ),
                          GestureDetector(
                            onTap: () => context.go('/login'),
                            child: Text(
                              l10n.signIn,
                              style: text.labelLarge?.copyWith(
                                color: palette.accent,
                                fontSize: 12,
                              ),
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
        ),
      ),
    );
  }
}
