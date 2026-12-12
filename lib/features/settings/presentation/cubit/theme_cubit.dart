import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/settings/settings_store.dart';

/// The user's System / Light / Dark choice, saved on the device.
class ThemeCubit extends Cubit<ThemeMode> {
  ThemeCubit(this._store) : super(ThemeMode.system);

  static const storageKey = 'theme_mode';

  final SettingsStore _store;

  Future<void> load() async {
    try {
      final saved = await _store.read(storageKey);
      final mode = ThemeMode.values.where((m) => m.name == saved).firstOrNull;
      if (mode != null && !isClosed) emit(mode);
    } catch (_) {
      // Keep following the system if the preference can't be read.
    }
  }

  Future<void> setMode(ThemeMode mode) async {
    if (mode == state) return;
    emit(mode);
    try {
      await _store.write(storageKey, mode.name);
    } catch (_) {
      // The choice still applies for this session.
    }
  }
}
