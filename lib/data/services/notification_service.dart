import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../../core/exceptions.dart';
import '../../core/logger_service.dart';
import '../../core/session_manager.dart';
import '../models/entry.dart';
import '../repositories/entry_repository.dart';

/// Service de notifications locales pour les écritures récurrentes.
class NotificationService {
  static final NotificationService instance = NotificationService._();
  NotificationService._();

  static const _tag = 'NotificationService';
  final _plugin = FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;
    try {
      const android = AndroidInitializationSettings('@mipmap/ic_launcher');
      const ios = DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      );
      const settings = InitializationSettings(android: android, iOS: ios);
      await _plugin.initialize(settings);
      _initialized = true;
    } catch (e, st) {
      LoggerService.instance.error('init failed', tag: _tag, error: e, stackTrace: st);
      throw NotificationException("Erreur d'initialisation des notifications", stackTrace: st);
    }
  }

  Future<void> scheduleRecurring({
    required int entryId,
    required String title,
    required String body,
    required RecurrenceFrequency frequency,
  }) async {
    try {
      final androidDetails = AndroidNotificationDetails(
        'recurring_entries',
        // TODO: i18n
        'Écritures récurrentes',
        channelDescription: 'Rappels pour les écritures récurrentes',
        importance: Importance.high,
        priority: Priority.high,
      );
      final interval = _frequencyToInterval(frequency);
      await _plugin.periodicallyShow(
        entryId,
        title,
        body,
        interval,
        NotificationDetails(android: androidDetails),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    } catch (e, st) {
      LoggerService.instance.error('scheduleRecurring failed', tag: _tag, error: e, stackTrace: st);
    }
  }

  RepeatInterval _frequencyToInterval(RecurrenceFrequency frequency) {
    switch (frequency) {
      case RecurrenceFrequency.daily:
        return RepeatInterval.daily;
      case RecurrenceFrequency.weekly:
        return RepeatInterval.weekly;
      case RecurrenceFrequency.monthly:
        // TODO: RepeatInterval.monthly not available in flutter_local_notifications 18.0.1
        return RepeatInterval.weekly;
      case RecurrenceFrequency.yearly:
        // TODO: RepeatInterval.yearly not available in flutter_local_notifications 18.0.1
        return RepeatInterval.weekly;
    }
  }

  Future<void> cancel(int entryId) async {
    try {
      await _plugin.cancel(entryId);
    } catch (e, st) {
      LoggerService.instance.error('cancel failed', tag: _tag, error: e, stackTrace: st);
    }
  }

  Future<void> cancelAll() async {
    try {
      await _plugin.cancelAll();
    } catch (e, st) {
      LoggerService.instance.error('cancelAll failed', tag: _tag, error: e, stackTrace: st);
    }
  }

  Future<void> syncRecurringEntries() async {
    try {
      final uid = SessionManager.instance.currentUserId;
      if (uid == null) return; // pas de session : rien à synchroniser
      final repo = EntryRepository();
      final entries = await repo.getRecurringEntries(uid);
      final currency = SessionManager.instance.currencyCode ?? 'DT';
      for (final e in entries) {
        if (e.id == null) continue;
        await scheduleRecurring(
          entryId: e.id!,
          // TODO: i18n
          title: 'Écriture récurrente',
          body: '${e.type == EntryType.income ? 'Revenu' : 'Dépense'} de ${e.amount.toStringAsFixed(2)} $currency${e.description != null ? ' - ${e.description}' : ''}',
          frequency: e.frequency ?? RecurrenceFrequency.monthly,

        );
      }
    } catch (e, st) {
      LoggerService.instance.error('syncRecurringEntries failed', tag: _tag, error: e, stackTrace: st);
    }
  }
}
