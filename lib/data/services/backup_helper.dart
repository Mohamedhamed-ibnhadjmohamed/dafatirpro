import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import '../../core/feedback_helper.dart';
import '../../core/exceptions.dart';
import '../../core/logger_service.dart';
import '../../l10n/app_localizations.dart';
import 'backup_service.dart';

class BackupHelper {
  static const _tag = 'BackupHelper';

  static Future<void> backup(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    try {
      await BackupService.exportBackup();
    } on AppException catch (e) {
      if (!context.mounted) return;
      showException(context, e);
    } catch (e, st) {
      LoggerService.instance.error('backup failed', tag: _tag, error: e, stackTrace: st);
      if (!context.mounted) return;
      showError(context, l10n.backupError);
    }
  }

  static Future<void> restore(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    try {
      final backups = await BackupService.listBackups();
      if (!context.mounted) return;
      if (backups.isEmpty) {
        showError(context, l10n.noBackup);
        return;
      }
      final names = backups.map((f) => p.basename(f.path).replaceAll('.db', '')).toList();
      final selected = await showDialog<int>(
        context: context,
        builder: (_) => AlertDialog(
          backgroundColor: Theme.of(context).colorScheme.surface,
          title: Text(l10n.restore, style: TextStyle(color: Theme.of(context).colorScheme.onSurface)),
          content: SizedBox(
            width: double.maxFinite,
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: names.length,
              itemBuilder: (_, i) => ListTile(
                title: Text(names[i], style: TextStyle(color: Theme.of(context).colorScheme.onSurface)),
                onTap: () => Navigator.pop(context, i),
              ),
            ),
          ),
        ),
      );
      if (selected != null) {
        await BackupService.importBackup(backups[selected].path);
        if (!context.mounted) return;
        showSuccess(context, l10n.dbRestored);
      }
    } on AppException catch (e) {
      if (!context.mounted) return;
      showException(context, e);
    } catch (e, st) {
      LoggerService.instance.error('restore failed', tag: _tag, error: e, stackTrace: st);
      if (!context.mounted) return;
      showError(context, l10n.backupError);
    }
  }
}
