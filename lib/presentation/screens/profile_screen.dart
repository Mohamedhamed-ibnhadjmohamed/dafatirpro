import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/app_theme.dart';
import '../../core/session_provider.dart';
import '../../core/session_manager.dart';
import '../../core/feedback_helper.dart';
import '../../data/repositories/user_repository.dart';
import '../../data/services/notification_service.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/menu_tile.dart';
import '../widgets/section_header.dart';
import '../widgets/password_field.dart';
import '../widgets/dashboard_widgets.dart';
import '../../l10n/app_localizations.dart';

/// Écran du profil utilisateur.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);
    final user = SessionManager.instance.user;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(title: Text(l10n.profile)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(color: cs.surface, borderRadius: BorderRadius.circular(20)),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 32,
                  backgroundColor: cs.primary.withValues(alpha: 0.2),
                  child: Icon(Icons.person, size: 36, color: cs.primary),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(user?.name ?? l10n.welcomeUser,
                                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: cs.onSurface)),
                          ),
                        ],
                      ),
                      if (user?.phone != null)
                        Text(user!.phone!, style: TextStyle(fontSize: 13, color: cs.onSurface.withValues(alpha: 0.5))),
                      if (user?.email != null)
                        Text(user!.email!, style: TextStyle(fontSize: 13, color: cs.onSurface.withValues(alpha: 0.38))),
                    ],
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.edit_outlined, color: cs.secondary),
                  onPressed: () => _showEditProfileDialog(context),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),
          MenuTile(
            icon: Icons.settings_outlined, label: l10n.settings,
            onTap: () => context.push('/settings'), cs: cs,
          ),
          const SizedBox(height: 28),
          SectionHeader(label: l10n.account, color: cs.onSurface),
          const SizedBox(height: 10),
          MenuTile(
            icon: Icons.repeat, label: l10n.recurringEntries,
            onTap: () => context.push('/recurring-entries'), cs: cs,
          ),
          const SizedBox(height: 8),
          MenuTile(
            icon: Icons.lock_outline, label: l10n.changePassword,
            onTap: () => _showChangePasswordDialog(context), cs: cs,
          ),
          const SizedBox(height: 8),
          MenuTile(
            icon: Icons.delete_outline, label: l10n.deleteAccount,
            iconColor: AppColors.danger, labelColor: AppColors.danger,
            onTap: () => _confirmDeleteAccount(context), cs: cs,
          ),
          const SizedBox(height: 8),
          MenuTile(
            icon: Icons.logout, label: l10n.logout,
            iconColor: AppColors.danger, labelColor: AppColors.danger,
            onTap: () => _confirmLogout(context), cs: cs,
          ),
        ],
      ),
    );
  }

  void _showEditProfileDialog(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cs = Theme.of(context).colorScheme;
    final user = SessionManager.instance.user;
    final nameCtrl = TextEditingController(text: user?.name ?? '');
    final emailCtrl = TextEditingController(text: user?.email ?? '');
    final formKey = GlobalKey<FormState>();
    final repo = UserRepository();
    var loading = false;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: cs.surface,
          title: Text(l10n.editProfile, style: TextStyle(color: cs.onSurface)),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AppTextField(
                  label: l10n.fullName,
                  controller: nameCtrl,
                  prefixIcon: Icons.person_outline,
                  validator: (v) => v == null || v.isEmpty ? l10n.nameRequired : null,
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(
                    labelText: l10n.email,
                    prefixIcon: const Icon(Icons.email_outlined),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: loading ? null : () => Navigator.pop(ctx),
              child: Text(l10n.cancel, style: TextStyle(color: cs.onSurface.withValues(alpha: 0.6))),
            ),
            ElevatedButton(
              onPressed: loading ? null : () async {
                if (!formKey.currentState!.validate()) return;
                final session = context.read<SessionProvider>();
                final userId = session.currentUserId;
                if (userId == null) return;
                setDialogState(() => loading = true);
                try {
                  final newName = nameCtrl.text.trim();
                  final newEmail = emailCtrl.text.trim();
                  final emailValue = newEmail.isEmpty ? null : newEmail;
                  if (newName == user?.name && newEmail == (user?.email ?? '')) {
                    Navigator.pop(ctx);
                    return;
                  }
                  await repo.updateUser(userId, name: newName, email: emailValue);
                  await session.updateUserInfo(name: newName, email: emailValue);
                  if (ctx.mounted) {
                    Navigator.pop(ctx);
                    showSuccess(ctx, l10n.profileUpdated);
                  }
                } catch (e) {
                  setDialogState(() => loading = false);
                  if (ctx.mounted) showError(ctx, l10n.genericError(e));
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: cs.secondary, foregroundColor: Colors.white),
              child: loading
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : Text(l10n.save),
            ),
          ],
        ),
      ),
    );
  }

  void _showChangePasswordDialog(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cs = Theme.of(context).colorScheme;
    final currentCtrl = TextEditingController();
    final newCtrl = TextEditingController();
    final confirmCtrl = TextEditingController();
    final formKey = GlobalKey<FormState>();
    final repo = UserRepository();
    var loading = false;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: cs.surface,
          title: Text(l10n.changePassword, style: TextStyle(color: cs.onSurface)),
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  PasswordField(
                    controller: currentCtrl,
                    label: l10n.currentPassword,
                    validator: (v) => v == null || v.isEmpty ? l10n.passwordRequired : null,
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
              onPressed: loading ? null : () => Navigator.pop(ctx),
              child: Text(l10n.cancel, style: TextStyle(color: cs.onSurface.withValues(alpha: 0.6))),
            ),
            ElevatedButton(
              onPressed: loading ? null : () async {
                if (!formKey.currentState!.validate()) return;
                final session = ctx.read<SessionProvider>();
                final userId = session.currentUserId;
                if (userId == null) return;
                setDialogState(() => loading = true);
                try {
                  final loginResult = await repo.login(
                    SessionManager.instance.user?.name ?? '',
                    currentCtrl.text,
                  );
                  if (loginResult == null) {
                    if (ctx.mounted) showError(ctx, l10n.wrongCredentials);
                    setDialogState(() => loading = false);
                    return;
                  }
                  await repo.updateUserPassword(userId, newCtrl.text);
                  if (ctx.mounted) {
                    Navigator.pop(ctx);
                    showSuccess(ctx, l10n.passwordChanged);
                  }
                } catch (e) {
                  if (ctx.mounted) showError(ctx, l10n.genericError(e));
                  setDialogState(() => loading = false);
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: cs.secondary, foregroundColor: Colors.white),
              child: loading
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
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
    final confirmed = await showConfirmDialog(
      context,
      title: l10n.logoutTitle,
      message: l10n.logoutConfirm,
      confirmLabel: l10n.logoutLabel,
      cancelLabel: l10n.cancel,
    );
    if (confirmed == true) {
      await NotificationService.instance.cancelAll();
      await session.clearSession();
    }
  }
}
