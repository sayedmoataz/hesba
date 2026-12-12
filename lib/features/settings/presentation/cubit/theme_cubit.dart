import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/settings/settings_store.dart';

/// The user's System / Light / Dark choice, saved on the device.
class ThemeCubit extends Cubit<ThemeMode> {
  ThemeCubit(this._store) : super(ThemeMode.system);

  static const storageKey = 'theme_mode';

  final SettingsStore _store;

  /// Set once the user picks a mode, so a slow [load] can't undo it.
  bool _chosen = false;

  Future<void> load() async {
    try {
      final saved = await _store.read(storageKey);
      final mode = ThemeMode.values.where((m) => m.name == saved).firstOrNull;
      if (mode != null && !_chosen && !isClosed) emit(mode);
    } catch (_) {
      // Keep following the system if the preference can't be read.
    }
  }

  /// Applies the saved mode again, e.g. after a restore.
  Future<void> reload() async {
    _chosen = false;
    if (!isClosed) emit(ThemeMode.system);
    await load();
  }

  Future<void> setMode(ThemeMode mode) async {
    _chosen = true;
    if (mode == state) return;
    emit(mode);
    try {
      await _store.write(storageKey, mode.name);
    } catch (_) {
      // The choice still applies for this session.
    }
  }
}
