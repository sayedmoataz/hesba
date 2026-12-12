import 'package:flutter/services.dart';

/// Schedules the end-of-day reminder on the device. The device checks at
/// reminder time whether the day was logged, so the app only has to keep
/// it told.
abstract interface class ReminderScheduler {
  /// Turns the daily reminder on at [minuteOfDay] (local time) or off.
  /// [title] and [body] are shown in the notification, in the app's
  /// language.
  Future<void> configure({
    required bool enabled,
    required int minuteOfDay,
    required String title,
    required String body,
  });

  /// Whether [day] (today) has an expense or card purchase.
  Future<void> setLogged(DateTime day, bool logged);

  /// Replaces the category reminders. Each goes off at its time on its
  /// weekdays unless its category was logged that day.
  Future<void> configureCategories(List<CategoryAlarm> alarms);

  /// The categories logged on [day] (today).
  Future<void> setLoggedCategories(DateTime day, Set<int> categoryIds);

  /// Asks for permission to show notifications; true when allowed.
  Future<bool> requestPermission();
}

/// One category reminder as the device shows it, in the app's language.
class CategoryAlarm {
  const CategoryAlarm({
    required this.id,
    required this.categoryId,
    required this.minuteOfDay,
    required this.weekdays,
    required this.title,
    required this.body,
  });

  final int id;
  final int categoryId;

  /// Local time, minutes after midnight.
  final int minuteOfDay;

  /// Bit 0 Monday to bit 6 Sunday.
  final int weekdays;
  final String title;
  final String body;

  Map<String, Object> toMap() => {
    'id': id,
    'categoryId': categoryId,
    'minuteOfDay': minuteOfDay,
    'weekdays': weekdays,
    'title': title,
    'body': body,
  };

  @override
  bool operator ==(Object other) =>
      other is CategoryAlarm &&
      other.id == id &&
      other.categoryId == categoryId &&
      other.minuteOfDay == minuteOfDay &&
      other.weekdays == weekdays &&
      other.title == title &&
      other.body == body;

  @override
  int get hashCode =>
      Object.hash(id, categoryId, minuteOfDay, weekdays, title, body);
}

/// [ReminderScheduler] backed by the Android code in MainActivity
/// (AlarmManager with inexact alarms, re-armed after reboot, updates and
/// time changes).
class PlatformReminderScheduler implements ReminderScheduler {
  static const _channel = MethodChannel('hesba/reminder');

  static String _day(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  Future<T?> _call<T>(String method, [Object? args]) async {
    try {
      return await _channel.invokeMethod<T>(method, args);
    } on MissingPluginException {
      return null; // Not Android.
    } on PlatformException {
      return null;
    }
  }

  @override
  Future<void> configure({
    required bool enabled,
    required int minuteOfDay,
    required String title,
    required String body,
  }) => _call<void>('configure', {
    'enabled': enabled,
    'minuteOfDay': minuteOfDay,
    'title': title,
    'body': body,
  });

  @override
  Future<void> setLogged(DateTime day, bool logged) =>
      _call<void>('setLogged', {'day': _day(day), 'logged': logged});

  @override
  Future<void> configureCategories(List<CategoryAlarm> alarms) =>
      _call<void>('configureCategories', {
        'alarms': [for (final a in alarms) a.toMap()],
      });

  @override
  Future<void> setLoggedCategories(DateTime day, Set<int> categoryIds) =>
      _call<void>('setLoggedCategories', {
        'day': _day(day),
        'categoryIds': categoryIds.toList()..sort(),
      });

  @override
  Future<bool> requestPermission() async =>
      await _call<bool>('requestPermission') ?? false;
}
