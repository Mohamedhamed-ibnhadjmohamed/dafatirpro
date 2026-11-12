import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/app_theme.dart';
import '../../core/exceptions.dart';
import '../../core/feedback_helper.dart';
import '../../core/responsive.dart';
import '../../core/session_provider.dart';
import '../../data/repositories/user_repository.dart';
import '../../l10n/app_localizations.dart';
import '../widgets/carnet_ui.dart';
import '../widgets/dashboard_widgets.dart';
import '../widgets/password_field.dart';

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
        if (mounted) context.go('/home');
        return;
      }
      showError(context, l10n.wrongCredentials);
    } catch (e) {
      if (mounted) {
        showError(
          context,
          e is AppException ? e.message : l10n.genericError(e.toString()),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  /// Démarre l'application sans compte, avec un profil stocké localement.
  Future<void> _continueWithoutAccount() async {
    final l10n = AppLocalizations.of(context);
    setState(() => _loading = true);
    try {
      final userId = await _repo.ensureLocalUser();
      if (!mounted) return;
      await context.read<SessionProvider>().startGuestSession(userId);
      if (mounted) context.go('/home');
    } catch (e) {
      if (mounted) {
        showError(
          context,
          e is AppException ? e.message : l10n.genericError(e.toString()),
        );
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
      appBar: context.canPop()
          ? AppBar(
              backgroundColor: Colors.transparent,
              leading: IconButton(
                tooltip: l10n.back,
                icon: const Icon(Icons.arrow_back_rounded),
                onPressed: () => context.pop(),
              ),
            )
          : null,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              isDesktop(context) ? 32 : 24,
              8,
              isDesktop(context) ? 32 : 24,
              30,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 410),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const BrandMark(size: 42),
                        const SizedBox(width: 11),
                        Text(
                          'Dafatir',
                          style: text.titleLarge?.copyWith(fontSize: 21),
                        ),
                        const SizedBox(width: 7),
                        const ProBadge(),
                      ],
                    ),
                    const SizedBox(height: 34),
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: '${l10n.authTitleLead}\n',
                            style: text.headlineLarge?.copyWith(
                              fontSize: 36,
                              height: 1.04,
                              letterSpacing: -1.4,
                            ),
                          ),
                          TextSpan(
                            text: l10n.authTitleAccent,
                            style: text.headlineLarge?.copyWith(
                              fontSize: 36,
                              height: 1.04,
                              letterSpacing: -1.4,
                              fontStyle: FontStyle.italic,
                              color: palette.accent,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      l10n.authSubtitle,
                      style: text.bodyMedium?.copyWith(
                        color: palette.ink2,
                        fontSize: 12,
                        height: 1.55,
                      ),
                    ),
                    const SizedBox(height: 22),
                    Divider(color: palette.rule, height: 1),
                    const SizedBox(height: 22),
                    TextFormField(
                      controller: _nameCtrl,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.username],
                      style: text.bodyLarge?.copyWith(
                        color: palette.ink,
                        fontSize: 14,
                      ),
                      decoration: InputDecoration(
                        labelText: l10n.identifier,
                        hintText: l10n.identifierHint,
                        prefixIcon: const Icon(Icons.person_outline_rounded, size: 19),
                      ),
                      validator: (v) => v == null || v.trim().isEmpty
                          ? l10n.nameRequired
                          : null,
                    ),
                    const SizedBox(height: 13),
                    PasswordField(
                      controller: _passwordCtrl,
                      label: l10n.password,
                      textInputAction: TextInputAction.done,
                      validator: (v) => v == null || v.length < 6
                          ? l10n.shortPassword
                          : null,
                    ),
                    const SizedBox(height: 24),
                    PrimaryButton(
                      label: l10n.signIn,
                      onPressed: _login,
                      isLoading: _loading,
                      icon: Icons.arrow_forward_rounded,
                    ),
                    const SizedBox(height: 22),
                    Row(
                      children: [
                        Expanded(child: Divider(color: palette.rule)),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Text(
                            l10n.orLabel,
                            style: text.bodySmall?.copyWith(
                              color: palette.ink3,
                              fontSize: 10.5,
                            ),
                          ),
                        ),
                        Expanded(child: Divider(color: palette.rule)),
                      ],
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: OutlinedButton.icon(
                        onPressed:
                            _loading ? null : _continueWithoutAccount,
                        icon: const Icon(Icons.person_outline_rounded, size: 19),
                        label: Text(l10n.continueWithoutAccount),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 11,
                      ),
                      decoration: BoxDecoration(
                        color: palette.ochreSoft,
                        borderRadius: BorderRadius.circular(13),
                        border: Border.all(color: palette.ochre.withValues(alpha: 0.22)),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.shield_outlined,
                            size: 16,
                            color: palette.ochre,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              l10n.localDataNote,
                              style: text.bodySmall?.copyWith(
                                color: palette.ink2,
                                fontSize: 10.5,
                                height: 1.45,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 22),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          l10n.noAccount,
                          style: text.bodySmall?.copyWith(
                            color: palette.ink2,
                            fontSize: 12,
                          ),
                        ),
                        GestureDetector(
                          onTap: () => context.push('/register'),
                          child: Text(
                            l10n.signUp,
                            style: text.labelLarge?.copyWith(
                              color: palette.accent,
                              fontSize: 12,
                            ),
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
