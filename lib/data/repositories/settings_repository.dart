import 'package:hive_flutter/hive_flutter.dart';

import '../../core/constants/app_enums.dart';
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
    const defaultPresets = [
      defaultPreset,
      EditorPreset(
        id: 'noir-mint',
        name: 'Noir Mint',
        accentColorHex: '#062F24',
        backgroundColorHex: '#F1FFF8',
        borderRadius: 24,
      ),
      EditorPreset(
        id: 'royal-indigo',
        name: 'Royal Indigo',
        accentColorHex: '#4338CA',
        backgroundColorHex: '#F1F2FF',
        headerStyle: 'Executive Band',
      ),
      EditorPreset(
        id: 'solar-gold',
        name: 'Solar Gold',
        accentColorHex: '#B7791F',
        backgroundColorHex: '#FFF7E6',
        logoPlacement: 'Top Right',
      ),
      EditorPreset(
        id: 'lagos-neon',
        name: 'Lagos Neon',
        accentColorHex: '#00A86B',
        backgroundColorHex: '#E8FFF4',
        watermarkLayout: WatermarkLayout.repeated,
      ),
      EditorPreset(
        id: 'coral-glass',
        name: 'Coral Glass',
        accentColorHex: '#E11D48',
        backgroundColorHex: '#FFF1F4',
      ),
      EditorPreset(
        id: 'tech-slate',
        name: 'Tech Slate',
        accentColorHex: '#334155',
        backgroundColorHex: '#F3F7FA',
        borderRadius: 22,
      ),
      EditorPreset(
        id: 'paper-luxe',
        name: 'Paper Luxe',
        accentColorHex: '#5B4636',
        backgroundColorHex: '#FFFDF7',
        signaturePlacement: 'Centered',
      ),
    ];

    return const AppSettings(
      activePreset: defaultPreset,
      savedPresets: defaultPresets,
    );
  }

  Future<void> save(AppSettings settings) async {
    await _box.put(_settingsKey, settings.toJson());
  }
}
