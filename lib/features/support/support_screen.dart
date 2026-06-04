import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_enums.dart';
import '../../core/theme/app_colors.dart';
import '../../shared/components/chat_bubble.dart';
import '../../shared/components/quick_action_tile.dart';
import '../../shared/widgets/section_header.dart';
import '../app/app_providers.dart';

class SupportScreen extends ConsumerStatefulWidget {
  const SupportScreen({super.key});

  @override
  ConsumerState<SupportScreen> createState() => _SupportScreenState();
}

class _SupportScreenState extends ConsumerState<SupportScreen> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final messages = ref.watch(supportChatControllerProvider);

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const SectionHeader(
          title: 'Support',
          subtitle:
              'A calm local support center for FAQs, issue notes, and future live support channels.',
        ),
        const SizedBox(height: 16),
        QuickActionTile(
          icon: Icons.quiz_rounded,
          title: 'FAQs',
          subtitle:
              'Get quick answers about exports, templates, and payment links.',
          onTap: () => _seedAnswer(
              'FAQs: Exports live in the preview screen, watermark controls are in customization, and templates can be changed globally from the gallery. Payment links are optional fields for customer payments.'),
        ),
        const SizedBox(height: 10),
        QuickActionTile(
          icon: Icons.contact_support_rounded,
          title: 'Contact support',
          subtitle: 'Start a support thread for help with your workflow.',
          onTap: () => _seedAnswer(
              'Use this thread to capture the help context you need. Before release, wire these messages into your support inbox or CRM so the flow stays familiar.'),
        ),
        const SizedBox(height: 10),
        QuickActionTile(
          icon: Icons.report_problem_rounded,
          title: 'Report issue',
          subtitle: 'Capture bugs, failures, or strange export behavior.',
          onTap: () => _seedAnswer(
              'Issue note created. Keep the device, action, and expected result in the message so it is ready for your issue tracker later.'),
        ),
        const SizedBox(height: 10),
        QuickActionTile(
          icon: Icons.feedback_rounded,
          title: 'Send feedback',
          subtitle: 'Share feature requests and product suggestions.',
          onTap: () => _seedAnswer(
              'Feedback saved locally in this support thread. It is a good place to collect launch-day product ideas before you connect a live support backend.'),
        ),
        const SizedBox(height: 18),
        if (messages.isEmpty)
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.7),
              borderRadius: BorderRadius.circular(24),
            ),
            child: const Text(
                'Your support chat is empty. Tap any option above or ask a question below.'),
          ),
        ...messages.map((message) =>
            ChatBubble(role: message.role, message: message.content)),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _controller,
                minLines: 1,
                maxLines: 2,
                decoration:
                    const InputDecoration(labelText: 'Send a support message'),
              ),
            ),
            const SizedBox(width: 10),
            IconButton.filled(
              onPressed: _send,
              style:
                  IconButton.styleFrom(backgroundColor: AppColors.deepEmerald),
              icon: const Icon(Icons.send_rounded),
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _send() async {
    final text = _controller.text.trim();
    if (text.isEmpty) {
      return;
    }
    _controller.clear();
    await ref
        .read(supportChatControllerProvider.notifier)
        .addMessage(ChatRole.user, text);
    await ref.read(supportChatControllerProvider.notifier).addMessage(
          ChatRole.assistant,
          'Thanks — your support note is stored in this local thread. Before launch, connect this same flow to your live support inbox so the experience stays consistent.',
        );
  }

  Future<void> _seedAnswer(String answer) async {
    await ref
        .read(supportChatControllerProvider.notifier)
        .addMessage(ChatRole.assistant, answer);
  }
}
