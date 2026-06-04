import 'editor_preset.dart';

class AppSettings {
  const AppSettings({
    this.hasSeenOnboarding = false,
    this.isAuthenticated = false,
    this.selectedTemplateId = 'minimal-pro',
    this.themeModeName = 'system',
    required this.activePreset,
    required this.savedPresets,
  });

  final bool hasSeenOnboarding;
  final bool isAuthenticated;
  final String selectedTemplateId;
  final String themeModeName;
  final EditorPreset activePreset;
  final List<EditorPreset> savedPresets;

  AppSettings copyWith({
    bool? hasSeenOnboarding,
    bool? isAuthenticated,
    String? selectedTemplateId,
    String? themeModeName,
    EditorPreset? activePreset,
    List<EditorPreset>? savedPresets,
  }) {
    return AppSettings(
      hasSeenOnboarding: hasSeenOnboarding ?? this.hasSeenOnboarding,
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      selectedTemplateId: selectedTemplateId ?? this.selectedTemplateId,
      themeModeName: themeModeName ?? this.themeModeName,
      activePreset: activePreset ?? this.activePreset,
      savedPresets: savedPresets ?? this.savedPresets,
    );
  }

  Map<String, dynamic> toJson() => {
        'hasSeenOnboarding': hasSeenOnboarding,
        'isAuthenticated': isAuthenticated,
        'selectedTemplateId': selectedTemplateId,
        'themeModeName': themeModeName,
        'activePreset': activePreset.toJson(),
        'savedPresets': savedPresets.map((preset) => preset.toJson()).toList(),
      };

  factory AppSettings.fromJson(Map<dynamic, dynamic> json) => AppSettings(
        hasSeenOnboarding: json['hasSeenOnboarding'] as bool? ?? false,
        isAuthenticated: json['isAuthenticated'] as bool? ?? false,
        selectedTemplateId: json['selectedTemplateId'] as String? ?? 'minimal-pro',
        themeModeName: json['themeModeName'] as String? ?? 'system',
        activePreset: EditorPreset.fromJson(
          (json['activePreset'] as Map<dynamic, dynamic>?) ?? const {},
        ),
        savedPresets: ((json['savedPresets'] as List<dynamic>?) ?? const [])
            .map((item) => EditorPreset.fromJson(item as Map<dynamic, dynamic>))
            .toList(),
      );
}
