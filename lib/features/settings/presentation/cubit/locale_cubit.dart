import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/settings/settings_store.dart';

/// The UI language (Arabic or English), saved on the device.
class LocaleCubit extends Cubit<Locale> {
  LocaleCubit(this._store, {Locale initial = defaultLocale}) : super(initial);

  static const storageKey = 'locale';
  static const defaultLocale = Locale('ar');
  static const supported = [Locale('ar'), Locale('en')];

  final SettingsStore _store;

  /// The saved language, or Arabic when nothing valid is saved. Read once
  /// before the first frame so the app never flashes the wrong language.
  static Future<Locale> readSaved(SettingsStore store) async {
    try {
      final code = await store.read(storageKey);
      return supported.firstWhere(
        (l) => l.languageCode == code,
        orElse: () => defaultLocale,
      );
    } catch (_) {
      return defaultLocale;
    }
  }

  /// Applies the saved language again, e.g. after a restore.
  Future<void> reload() async {
    final saved = await readSaved(_store);
    if (!isClosed) emit(saved);
  }

  Future<void> setLocale(Locale locale) async {
    if (locale == state) return;
    emit(locale);
    try {
      await _store.write(storageKey, locale.languageCode);
    } catch (_) {
      // The choice still applies for this session.
    }
  }
}
