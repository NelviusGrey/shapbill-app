import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/widgets/section_header.dart';
import '../../shared/widgets/template_card.dart';
import '../app/app_providers.dart';

class TemplateGalleryScreen extends ConsumerWidget {
  const TemplateGalleryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final templates = ref.watch(availableTemplatesProvider);
    final settings = ref.watch(settingsControllerProvider);

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const SectionHeader(
          title: 'Template Gallery',
          subtitle:
              'Choose from elegant invoice and receipt styles built for different business moods.',
        ),
        const SizedBox(height: 18),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: MediaQuery.sizeOf(context).width > 1080
                ? 3
                : MediaQuery.sizeOf(context).width > 680
                    ? 2
                    : 1,
            crossAxisSpacing: 14,
            mainAxisSpacing: 14,
            childAspectRatio:
                MediaQuery.sizeOf(context).width > 680 ? 0.94 : 1.02,
          ),
          itemCount: templates.length,
          itemBuilder: (context, index) {
            final template = templates[index];
            return TemplateCard(
              template: template,
              selected: settings.selectedTemplateId == template.id,
              onTap: () async {
                await ref
                    .read(settingsControllerProvider.notifier)
                    .selectTemplate(template.id);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('${template.name} selected.')),
                  );
                }
              },
            );
          },
        ),
      ],
    );
  }
}
