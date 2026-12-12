import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hesba/core/db/app_database.dart';
import 'package:hesba/core/settings/settings_store.dart';
import 'package:hesba/features/settings/presentation/cubit/theme_cubit.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('defaults to following the system', () async {
    final cubit = ThemeCubit(InMemorySettingsStore());
    await cubit.load();
    expect(cubit.state, ThemeMode.system);
    await cubit.close();
  });

  test('a chosen mode is saved and restored', () async {
    final store = InMemorySettingsStore();
    final first = ThemeCubit(store);
    await first.setMode(ThemeMode.dark);
    expect(first.state, ThemeMode.dark);
    await first.close();

    final second = ThemeCubit(store);
    await second.load();
    expect(second.state, ThemeMode.dark);
    await second.close();
  });

  test('ignores an unknown saved value', () async {
    final store = InMemorySettingsStore();
    await store.write(ThemeCubit.storageKey, 'purple');
    final cubit = ThemeCubit(store);
    await cubit.load();
    expect(cubit.state, ThemeMode.system);
    await cubit.close();
  });

  test('drift store reads, writes and overwrites values', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final store = DriftSettingsStore(db);
    expect(await store.read('theme_mode'), isNull);
    await store.write('theme_mode', 'light');
    await store.write('theme_mode', 'dark');
    expect(await store.read('theme_mode'), 'dark');
  });
}
