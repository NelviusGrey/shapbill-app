import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../core/constants/app_enums.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/color_utils.dart';
import '../../data/models/editor_preset.dart';
import '../../shared/widgets/glass_card.dart';
import '../../shared/widgets/primary_button.dart';
import '../../shared/widgets/section_header.dart';
import '../app/app_providers.dart';

class CustomizationStudioScreen extends ConsumerStatefulWidget {
  const CustomizationStudioScreen({super.key});

  @override
  ConsumerState<CustomizationStudioScreen> createState() =>
      _CustomizationStudioScreenState();
}

class _CustomizationStudioScreenState
    extends ConsumerState<CustomizationStudioScreen> {
  static const _uuid = Uuid();

  late EditorPreset _preset;

  @override
  void initState() {
    super.initState();
    _preset = ref.read(settingsControllerProvider).activePreset;
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsControllerProvider);
    final profile = ref.watch(profileControllerProvider);

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const SectionHeader(
          title: 'Customization Studio',
          subtitle:
              'Shape layout, spacing, watermark behavior, visibility, and branded document personality.',
        ),
        const SizedBox(height: 16),
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  color: AppColors.deepEmerald.withValues(alpha: 0.08),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.visibility_off_rounded,
                        color: AppColors.deepEmerald),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Zero ads, cleaner focus. Build the exact invoice or receipt personality you want without noise.',
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(color: AppColors.deepEmerald),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Text('Accent color',
                  style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 12),
              Wrap(
                spacing: 10,
                children: [
                  '#0F9B6F',
                  '#04614D',
                  '#B9893F',
                  '#1F414E',
                  '#7B7A22',
                  '#0E7490',
                  '#D97706',
                  '#374151',
                ].map(
                  (hex) {
                    final color = colorFromHex(hex);
                    final selected = _preset.accentColorHex == hex;
                    return GestureDetector(
                      onTap: () => setState(() =>
                          _preset = _preset.copyWith(accentColorHex: hex)),
                      child: Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: selected ? Colors.black : Colors.white,
                            width: selected ? 2.5 : 1,
                          ),
                        ),
                      ),
                    );
                  },
                ).toList(),
              ),
              const SizedBox(height: 18),
              Text('Spacing scale',
                  style: Theme.of(context).textTheme.titleMedium),
              Slider(
                value: _preset.spacingScale,
                min: 0.8,
                max: 1.5,
                divisions: 7,
                onChanged: (value) => setState(
                    () => _preset = _preset.copyWith(spacingScale: value)),
              ),
              Text('Border radius',
                  style: Theme.of(context).textTheme.titleMedium),
              Slider(
                value: _preset.borderRadius,
                min: 18,
                max: 38,
                divisions: 10,
                onChanged: (value) => setState(
                    () => _preset = _preset.copyWith(borderRadius: value)),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _preset.headerStyle,
                decoration: const InputDecoration(labelText: 'Header style'),
                items: const ['Split Banner', 'Executive Band', 'Modern Strip']
                    .map((value) =>
                        DropdownMenuItem(value: value, child: Text(value)))
                    .toList(),
                onChanged: (value) => setState(
                    () => _preset = _preset.copyWith(headerStyle: value)),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _preset.footerStyle,
                decoration: const InputDecoration(labelText: 'Footer style'),
                items: const [
                  'Balanced Footer',
                  'Compact Footer',
                  'Signature Focus'
                ]
                    .map((value) =>
                        DropdownMenuItem(value: value, child: Text(value)))
                    .toList(),
                onChanged: (value) => setState(
                    () => _preset = _preset.copyWith(footerStyle: value)),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _preset.logoPlacement,
                decoration: const InputDecoration(labelText: 'Logo placement'),
                items: const ['Top Left', 'Top Right', 'Centered']
                    .map((value) =>
                        DropdownMenuItem(value: value, child: Text(value)))
                    .toList(),
                onChanged: (value) => setState(
                    () => _preset = _preset.copyWith(logoPlacement: value)),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _preset.signaturePlacement,
                decoration:
                    const InputDecoration(labelText: 'Signature placement'),
                items: const ['Bottom Right', 'Bottom Left', 'Centered']
                    .map((value) =>
                        DropdownMenuItem(value: value, child: Text(value)))
                    .toList(),
                onChanged: (value) => setState(() =>
                    _preset = _preset.copyWith(signaturePlacement: value)),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<WatermarkPlacement>(
                value: _preset.watermarkPlacement,
                decoration:
                    const InputDecoration(labelText: 'Watermark placement'),
                items: WatermarkPlacement.values
                    .map((value) => DropdownMenuItem(
                        value: value, child: Text(value.label)))
                    .toList(),
                onChanged: (value) => setState(() =>
                    _preset = _preset.copyWith(watermarkPlacement: value)),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<WatermarkLayout>(
                value: _preset.watermarkLayout,
                decoration: const InputDecoration(labelText: 'Watermark style'),
                items: WatermarkLayout.values
                    .map((value) => DropdownMenuItem(
                        value: value, child: Text(value.label)))
                    .toList(),
                onChanged: (value) => setState(
                    () => _preset = _preset.copyWith(watermarkLayout: value)),
              ),
              SwitchListTile(
                value: _preset.showWatermark,
                title: const Text('Show watermark'),
                subtitle: const Text('Turn the document watermark on or off.'),
                onChanged: (value) => setState(
                    () => _preset = _preset.copyWith(showWatermark: value)),
              ),
              SwitchListTile(
                value: _preset.useUploadedLogoWatermark,
                title: const Text('Use uploaded logo as watermark'),
                subtitle: Text(
                  profile.businessLogoPath.isEmpty
                      ? 'Upload a logo in Profile or the editor to replace the default watermark.'
                      : 'Your uploaded business logo will drive the watermark treatment.',
                ),
                onChanged: (value) => setState(() => _preset =
                    _preset.copyWith(useUploadedLogoWatermark: value)),
              ),
              SwitchListTile(
                value: _preset.showNotes,
                title: const Text('Show notes'),
                onChanged: (value) => setState(
                    () => _preset = _preset.copyWith(showNotes: value)),
              ),
              SwitchListTile(
                value: _preset.showTerms,
                title: const Text('Show terms and conditions'),
                onChanged: (value) => setState(
                    () => _preset = _preset.copyWith(showTerms: value)),
              ),
              SwitchListTile(
                value: _preset.showBankDetails,
                title: const Text('Show payment details'),
                onChanged: (value) => setState(
                    () => _preset = _preset.copyWith(showBankDetails: value)),
              ),
              const SizedBox(height: 6),
              Text('Watermark opacity',
                  style: Theme.of(context).textTheme.titleMedium),
              Slider(
                value: _preset.watermarkOpacity,
                min: 0.06,
                max: 0.35,
                divisions: 29,
                label: '${(_preset.watermarkOpacity * 100).round()}%',
                onChanged: (value) => setState(
                    () => _preset = _preset.copyWith(watermarkOpacity: value)),
              ),
              Text('Watermark size',
                  style: Theme.of(context).textTheme.titleMedium),
              Slider(
                value: _preset.watermarkScale,
                min: 0.14,
                max: 0.52,
                divisions: 19,
                label: '${(_preset.watermarkScale * 100).round()}%',
                onChanged: (value) => setState(
                    () => _preset = _preset.copyWith(watermarkScale: value)),
              ),
              const SizedBox(height: 16),
              PrimaryButton(
                label: 'Save preset',
                onPressed: () async {
                  final namedPreset = _preset.copyWith(
                    id: _preset.id.isEmpty ? _uuid.v4() : _preset.id,
                    name:
                        '${settings.activePreset.name.split(' ').first} Custom',
                  );
                  await ref
                      .read(settingsControllerProvider.notifier)
                      .applyPreset(namedPreset);
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Preset saved.')));
                },
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                children: settings.savedPresets.map(
                  (preset) {
                    final active = settings.activePreset.id == preset.id;
                    return ChoiceChip(
                      label: Text(preset.name),
                      selected: active,
                      onSelected: (_) {
                        ref
                            .read(settingsControllerProvider.notifier)
                            .setActivePreset(preset);
                        setState(() => _preset = preset);
                      },
                    );
                  },
                ).toList(),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
