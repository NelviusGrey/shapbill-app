import 'package:hive_flutter/hive_flutter.dart';

import '../models/app_settings.dart';
import '../models/editor_preset.dart';

class SettingsRepository {
  const SettingsRepository(this._box);

  final Box<dynamic> _box;

  static const _settingsKey = 'app_settings';

  AppSettings load() {
    final raw = _box.get(_settingsKey);
    if (raw is Map) {
      return AppSettings.fromJson(Map<dynamic, dynamic>.from(raw));
    }

    const defaultPreset = EditorPreset(
      id: 'emerald-studio',
      name: 'Emerald Studio',
      accentColorHex: '#0F9B6F',
      backgroundColorHex: '#F9FBFA',
    );

    return const AppSettings(
      activePreset: defaultPreset,
      savedPresets: [defaultPreset],
    );
  }

  Future<void> save(AppSettings settings) async {
    await _box.put(_settingsKey, settings.toJson());
  }
}
