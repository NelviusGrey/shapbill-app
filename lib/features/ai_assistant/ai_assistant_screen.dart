import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_enums.dart';
import '../../core/theme/app_colors.dart';
import '../../shared/components/chat_bubble.dart';
import '../../shared/widgets/app_text_field.dart';
import '../../shared/widgets/glass_card.dart';
import '../../shared/widgets/section_header.dart';
import '../../shared/widgets/shapbill_loader.dart';
import '../app/app_providers.dart';

class AiAssistantScreen extends ConsumerStatefulWidget {
  const AiAssistantScreen({super.key});

  @override
  ConsumerState<AiAssistantScreen> createState() => _AiAssistantScreenState();
}

class _AiAssistantScreenState extends ConsumerState<AiAssistantScreen> {
  final _controller = TextEditingController();
  bool _typing = false;

  final _prompts = const [
    'Create an invoice for logo design, NGN 150,000, client is Emeka, due next Friday.',
    'Suggest the best invoice layout for a consulting business.',
    'Write a polite payment reminder for an unpaid invoice.',
    'Summarize my monthly transactions.',
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final messages = ref.watch(aiChatControllerProvider);
    final aiService = ref.watch(openAIServiceProvider);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
          child: GlassCard(
            borderRadius: 28,
            child: const SectionHeader(
              title: 'AI Assistant',
              subtitle: 'Smart invoice guidance now, with secure AI architecture ready for a future live connection.',
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
          child: GlassCard(
            borderRadius: 24,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  aiService.usesOfflineSuggestions ? Icons.offline_bolt_rounded : Icons.auto_awesome_rounded,
                  color: AppColors.deepEmerald,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(aiService.statusLabel, style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 4),
                      Text(aiService.statusDescription, style: Theme.of(context).textTheme.bodySmall),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 52,
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            scrollDirection: Axis.horizontal,
            children: _prompts
                .map(
                  (prompt) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ActionChip(
                      label: Text(prompt, overflow: TextOverflow.ellipsis),
                      onPressed: () => setState(() => _controller.text = prompt),
                    ),
                  ),
                )
                .toList(),
          ),
        ),
        const SizedBox(height: 14),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            children: [
              if (messages.isEmpty)
                const GlassCard(
                  child: Text(
                    'Ask ShapBill for invoice structure, note polish, layout ideas, receipt guidance, or payment reminder wording.',
                  ),
                ),
              ...messages.map((message) => ChatBubble(role: message.role, message: message.content)),
              if (_typing)
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Padding(
                    padding: EdgeInsets.only(bottom: 10),
                    child: _TypingBubble(),
                  ),
                ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(20),
          child: GlassCard(
            borderRadius: 26,
            child: Row(
              children: [
                Expanded(
                  child: AppTextField(
                    label: 'Ask for guidance',
                    controller: _controller,
                    maxLines: 2,
                  ),
                ),
                const SizedBox(width: 10),
                IconButton.filled(
                  onPressed: _typing ? null : _send,
                  style: IconButton.styleFrom(
                    backgroundColor: AppColors.deepEmerald,
                  ),
                  icon: const Icon(Icons.send_rounded),
                ),
              ],
            ),
          ),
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
    await ref.read(aiChatControllerProvider.notifier).addMessage(ChatRole.user, text);
    setState(() => _typing = true);
    final history = ref.read(aiChatControllerProvider);
    final reply = await ref.read(openAIServiceProvider).sendPrompt(prompt: text, history: history);
    if (!mounted) {
      return;
    }
    await ref.read(aiChatControllerProvider.notifier).addMessage(ChatRole.assistant, reply);
    setState(() => _typing = false);
  }
}

class _TypingBubble extends StatelessWidget {
  const _TypingBubble();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.82),
        borderRadius: BorderRadius.circular(20),
      ),
      child: const SizedBox(
        height: 28,
        width: 28,
        child: ShapBillLoader(width: 28, height: 28),
      ),
    );
  }
}
