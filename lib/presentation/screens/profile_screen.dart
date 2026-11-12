import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/app_theme.dart';
import '../../core/currency_provider.dart';
import '../../core/feedback_helper.dart';
import '../../core/session_manager.dart';
import '../../core/session_provider.dart';
import '../../data/repositories/user_repository.dart';
import '../../data/services/notification_service.dart';
import '../../l10n/app_localizations.dart';
import '../widgets/carnet_ui.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/dashboard_widgets.dart';
import '../widgets/password_field.dart';

/// Écran du profil utilisateur.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final l10n = AppLocalizations.of(context);
    final session = context.watch<SessionProvider>();
    final isGuest = session.isGuest;
    final user = SessionManager.instance.user;
    final name = (user?.name.trim().isNotEmpty ?? false)
        ? user!.name.trim()
        : l10n.localUser;
    final currency = context.watch<CurrencyProvider>();
    final locale = Localizations.localeOf(context);

    return Scaffold(
      backgroundColor: palette.paper,
      body: SafeArea(
        bottom: false,
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 860),
            child: ListView(
              padding: const EdgeInsets.only(bottom: 28),
              children: [
                PageHeader(
                  eyebrow: l10n.yourSpace,
                  title: l10n.profile,
                  actions: [
                    HeaderIconButton(
                      icon: Icons.settings_outlined,
                      tooltip: l10n.settings,
                      onTap: () => context.push('/settings'),
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: _ProfileCard(
                    name: name,
                    isGuest: isGuest,
                    email: user?.email,
                    phone: user?.phone,
                    onEdit: isGuest
                        ? null
                        : () => _showEditProfileDialog(context),
                  ),
                ),
                if (isGuest) ...[
                  const SizedBox(height: 12),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: _LocalModeBanner(
                      onCreateAccount: () => context.push('/register'),
                      onSignIn: () => context.push('/login'),
                    ),
                  ),
                ],
                _SectionCaption(label: l10n.preferences),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: CarnetGroup(
                    children: [
                      CarnetMenuRow(
                        icon: Icons.settings_outlined,
                        iconColor: palette.ochre,
                        label: l10n.settings,
                        onTap: () => context.push('/settings'),
                      ),
                      CarnetMenuRow(
                        icon: Icons.repeat_rounded,
                        iconColor: palette.accent,
                        label: l10n.recurringEntries,
                        onTap: () => context.push('/recurring-entries'),
                      ),
                      CarnetMenuRow(
                        icon: Icons.account_balance_wallet_outlined,
                        iconColor: palette.forest,
                        label: l10n.currency,
                        value: currency.label,
                        onTap: () => context.push('/currency-picker'),
                      ),
                      CarnetMenuRow(
                        icon: Icons.language_rounded,
                        label: l10n.language,
                        value: AppLocalizations.localeName(locale.languageCode),
                        onTap: () => context.push('/settings'),
                      ),
                    ],
                  ),
                ),
                _SectionCaption(label: l10n.account),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: CarnetGroup(
                    children: [
                      if (isGuest) ...[
                        CarnetMenuRow(
                          icon: Icons.login_rounded,
                          label: l10n.signInToAccount,
                          onTap: () => context.push('/login'),
                        ),
                        CarnetMenuRow(
                          icon: Icons.person_add_alt_1_outlined,
                          label: l10n.createAccount,
                          onTap: () => context.push('/register'),
                        ),
                        CarnetMenuRow(
                          icon: Icons.logout_rounded,
                          label: l10n.exitLocalMode,
                          destructive: true,
                          onTap: () => _confirmLogout(context),
                        ),
                      ] else ...[
                        CarnetMenuRow(
                          icon: Icons.lock_outline_rounded,
                          label: l10n.changePassword,
                          onTap: () => _showChangePasswordDialog(context),
                        ),
                        CarnetMenuRow(
                          icon: Icons.delete_outline_rounded,
                          label: l10n.deleteAccount,
                          destructive: true,
                          onTap: () => _confirmDeleteAccount(context),
                        ),
                        CarnetMenuRow(
                          icon: Icons.logout_rounded,
                          label: l10n.logout,
                          destructive: true,
                          onTap: () => _confirmLogout(context),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Center(
                  child: Text(
                    'Dafatir Pro',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: palette.ink3,
                          fontSize: 10,
                          letterSpacing: 0.4,
                        ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showEditProfileDialog(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final user = SessionManager.instance.user;
    final nameCtrl = TextEditingController(text: user?.name ?? '');
    final emailCtrl = TextEditingController(text: user?.email ?? '');
    final formKey = GlobalKey<FormState>();
    final repo = UserRepository();
    var loading = false;

    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          title: Text(l10n.editProfile),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AppTextField(
                  label: l10n.fullName,
                  controller: nameCtrl,
                  prefixIcon: Icons.person_outline_rounded,
                  validator: (v) =>
                      v == null || v.trim().isEmpty ? l10n.nameRequired : null,
                ),
                const SizedBox(height: 12),
                AppTextField(
                  label: l10n.email,
                  controller: emailCtrl,
                  prefixIcon: Icons.mail_outline_rounded,
                  keyboardType: TextInputType.emailAddress,
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return null;
                    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                        .hasMatch(v.trim())) {
                      return l10n.emailInvalid;
                    }
                    return null;
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: loading ? null : () => Navigator.pop(dialogContext),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              onPressed: loading
                  ? null
                  : () async {
                      if (!formKey.currentState!.validate()) return;
                      final session = dialogContext.read<SessionProvider>();
                      final userId = session.currentUserId;
                      if (userId == null) return;
                      setDialogState(() => loading = true);
                      try {
                        final newName = nameCtrl.text.trim();
                        final newEmail = emailCtrl.text.trim();
                        final emailValue =
                            newEmail.isEmpty ? null : newEmail;
                        if (newName == user?.name &&
                            newEmail == (user?.email ?? '')) {
                          Navigator.pop(dialogContext);
                          return;
                        }
                        await repo.updateUser(
                          userId,
                          name: newName,
                          email: emailValue,
                        );
                        await session.updateUserInfo(
                          name: newName,
                          email: emailValue,
                        );
                        if (!dialogContext.mounted) return;
                        Navigator.pop(dialogContext);
                        if (context.mounted) {
                          showSuccess(context, l10n.profileUpdated);
                        }
                      } catch (e) {
                        setDialogState(() => loading = false);
                        if (dialogContext.mounted) {
                          showError(dialogContext, l10n.genericError(e));
                        }
                      }
                    },
              child: loading
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(l10n.save),
            ),
          ],
        ),
      ),
    );
  }

  void _showChangePasswordDialog(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final currentCtrl = TextEditingController();
    final newCtrl = TextEditingController();
    final confirmCtrl = TextEditingController();
    final formKey = GlobalKey<FormState>();
    final repo = UserRepository();
    var loading = false;

    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          title: Text(l10n.changePassword),
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  PasswordField(
                    controller: currentCtrl,
                    label: l10n.currentPassword,
                    validator: (v) => v == null || v.isEmpty
                        ? l10n.passwordRequired
                        : null,
                  ),
                  const SizedBox(height: 12),
                  PasswordField(
                    controller: newCtrl,
                    label: l10n.newPassword,
                    validator: (v) {
                      if (v == null || v.isEmpty) return l10n.passwordRequired;
                      if (v.length < 6) return l10n.minPasswordLength;
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  PasswordField(
                    controller: confirmCtrl,
                    label: l10n.confirmPassword,
                    validator: (v) {
                      if (v != newCtrl.text) return l10n.passwordMismatch;
                      return null;
                    },
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: loading ? null : () => Navigator.pop(dialogContext),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              onPressed: loading
                  ? null
                  : () async {
                      if (!formKey.currentState!.validate()) return;
                      final session = dialogContext.read<SessionProvider>();
                      final userId = session.currentUserId;
                      if (userId == null) return;
                      setDialogState(() => loading = true);
                      try {
                        final loginResult = await repo.login(
                          SessionManager.instance.user?.name ?? '',
                          currentCtrl.text,
                        );
                        if (loginResult == null) {
                          if (dialogContext.mounted) {
                            showError(dialogContext, l10n.wrongCredentials);
                            setDialogState(() => loading = false);
                          }
                          return;
                        }
                        await repo.updateUserPassword(userId, newCtrl.text);
                        if (!dialogContext.mounted) return;
                        Navigator.pop(dialogContext);
                        if (context.mounted) {
                          showSuccess(context, l10n.passwordChanged);
                        }
                      } catch (e) {
                        if (dialogContext.mounted) {
                          showError(dialogContext, l10n.genericError(e));
                          setDialogState(() => loading = false);
                        }
                      }
                    },
              child: loading
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(l10n.confirm),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDeleteAccount(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showConfirmDialog(
      context,
      title: l10n.deleteAccount,
      message: l10n.confirmDeleteAccount,
      confirmLabel: l10n.delete,
      confirmColor: context.palette.brick,
      cancelLabel: l10n.cancel,
    );
    if (confirmed == true) {
      if (!context.mounted) return;
      try {
        final repo = UserRepository();
        final userId = context.read<SessionProvider>().currentUserId;
        if (userId == null) return;
        await repo.deleteAccount(userId);
        if (!context.mounted) return;
        await NotificationService.instance.cancelAll();
        if (!context.mounted) return;
        await context.read<SessionProvider>().clearSession();
      } catch (e) {
        if (!context.mounted) return;
        showError(context, l10n.genericError(e));
      }
    }
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final session = context.read<SessionProvider>();
    final isGuest = session.isGuest;
    final confirmed = await showConfirmDialog(
      context,
      title: isGuest ? l10n.exitLocalMode : l10n.logoutTitle,
      message: isGuest ? l10n.exitLocalModeConfirm : l10n.logoutConfirm,
      confirmLabel: isGuest ? l10n.exitLocalMode : l10n.logoutLabel,
      cancelLabel: l10n.cancel,
      confirmColor: context.palette.brick,
    );
    if (confirmed == true) {
      await NotificationService.instance.cancelAll();
      await session.clearSession();
    }
  }
}

/// Carte d'identité du carnet, façon ex-libris.
class _ProfileCard extends StatelessWidget {
  final String name;
  final bool isGuest;
  final String? email;
  final String? phone;
  final VoidCallback? onEdit;

  const _ProfileCard({
    required this.name,
    required this.isGuest,
    this.email,
    this.phone,
    this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final text = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context);
    final subtitle = (email?.trim().isNotEmpty ?? false)
        ? email!
        : ((phone?.trim().isNotEmpty ?? false) ? phone! : null);

    return CarnetCard(
      padding: const EdgeInsets.fromLTRB(16, 16, 12, 16),
      child: Row(
        children: [
          InitialsAvatar(name: name, size: 54),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.titleMedium?.copyWith(fontSize: 16),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.bodySmall?.copyWith(
                      color: palette.ink3,
                      fontSize: 11,
                    ),
                  ),
                ],
                const SizedBox(height: 8),
                StatusPill(
                  label: isGuest ? l10n.localMode : l10n.account,
                  icon: isGuest
                      ? Icons.shield_outlined
                      : Icons.verified_user_outlined,
                  color: isGuest ? palette.ochre : palette.forest,
                ),
              ],
            ),
          ),
          if (onEdit != null)
            IconButton(
              tooltip: l10n.editProfile,
              onPressed: onEdit,
              icon: const Icon(Icons.edit_outlined, size: 19),
            ),
        ],
      ),
    );
  }
}

/// Invitation discrète à créer un compte depuis le mode local.
class _LocalModeBanner extends StatelessWidget {
  final VoidCallback onCreateAccount;
  final VoidCallback onSignIn;

  const _LocalModeBanner({
    required this.onCreateAccount,
    required this.onSignIn,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final text = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context);

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 13, 14, 12),
      decoration: BoxDecoration(
        color: palette.ochreSoft,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: palette.ochre.withValues(alpha: 0.24)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.auto_awesome_outlined, size: 19, color: palette.ochre),
              const SizedBox(width: 9),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.createAccount,
                      style: text.titleSmall?.copyWith(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      l10n.localModeHint,
                      style: text.bodySmall?.copyWith(
                        color: palette.ink2,
                        fontSize: 10.5,
                        height: 1.45,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: FilledButton(
                  onPressed: onCreateAccount,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, 44),
                  ),
                  child: Text(l10n.createAccount),
                ),
              ),
              const SizedBox(width: 8),
              TextButton(
                onPressed: onSignIn,
                style: TextButton.styleFrom(
                  foregroundColor: palette.ink2,
                  minimumSize: const Size(0, 44),
                ),
                child: Text(l10n.signIn),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SectionCaption extends StatelessWidget {
  final String label;

  const _SectionCaption({required this.label});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 22, 22, 8),
      child: Text(
        label.toUpperCase(),
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: context.palette.ink3,
              fontSize: 10,
              letterSpacing: 1.3,
            ),
      ),
    );
  }
}
