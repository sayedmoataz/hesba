import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/reminder/reminder_scheduler.dart';
import '../../../../core/settings/settings_store.dart';

class ReminderSettings extends Equatable {
  const ReminderSettings({
    this.enabled = false,
    this.minuteOfDay = ReminderCubit.defaultMinute,
    this.permissionDenied = false,
  });

  final bool enabled;

  /// Local time of day, in minutes after midnight.
  final int minuteOfDay;

  /// The last attempt to turn it on was refused by the system.
  final bool permissionDenied;

  @override
  List<Object?> get props => [enabled, minuteOfDay, permissionDenied];
}

/// The end-of-day reminder switch and time, saved on the device. Off until
/// the user turns it on; 9:00 PM by default.
class ReminderCubit extends Cubit<ReminderSettings> {
  ReminderCubit(this._store, this._scheduler) : super(const ReminderSettings());

  static const enabledKey = 'reminder_enabled';
  static const minuteKey = 'reminder_minute';
  static const defaultMinute = 21 * 60;

  final SettingsStore _store;
  final ReminderScheduler? _scheduler;

  bool get available => _scheduler != null;

  Future<void> load() async {
    try {
      final enabled = await _store.read(enabledKey) == '1';
      final minute = int.tryParse(await _store.read(minuteKey) ?? '');
      if (isClosed) return;
      emit(
        ReminderSettings(
          enabled: enabled,
          minuteOfDay: minute != null && minute >= 0 && minute < 24 * 60
              ? minute
              : defaultMinute,
        ),
      );
    } catch (_) {
      // Keep the defaults.
    }
  }

  Future<void> setEnabled(bool enabled) async {
    if (enabled) {
      final allowed = await _scheduler?.requestPermission() ?? false;
      if (!allowed) {
        emit(
          ReminderSettings(
            minuteOfDay: state.minuteOfDay,
            permissionDenied: true,
          ),
        );
        return;
      }
    }
    emit(ReminderSettings(enabled: enabled, minuteOfDay: state.minuteOfDay));
    await _save();
  }

  Future<void> setMinuteOfDay(int minute) async {
    emit(ReminderSettings(enabled: state.enabled, minuteOfDay: minute));
    await _save();
  }

  Future<void> _save() async {
    try {
      await _store.write(enabledKey, state.enabled ? '1' : '0');
      await _store.write(minuteKey, '${state.minuteOfDay}');
    } catch (_) {
      // The choice still applies for this session.
    }
  }
}
