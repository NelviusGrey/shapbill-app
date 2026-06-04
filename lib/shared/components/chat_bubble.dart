import 'package:flutter/material.dart';

import '../../core/constants/app_enums.dart';
import '../../core/theme/app_colors.dart';

class ChatBubble extends StatelessWidget {
  const ChatBubble({
    super.key,
    required this.role,
    required this.message,
  });

  final ChatRole role;
  final String message;

  @override
  Widget build(BuildContext context) {
    final isUser = role == ChatRole.user;
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        constraints: const BoxConstraints(maxWidth: 320),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: isUser
              ? const LinearGradient(colors: [AppColors.emerald, AppColors.deepEmerald])
              : null,
          color: isUser ? null : Colors.white.withValues(alpha: 0.82),
          border: isUser ? null : Border.all(color: Colors.white.withValues(alpha: 0.8)),
        ),
        child: Text(
          message,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: isUser ? Colors.white : AppColors.ink,
              ),
        ),
      ),
    );
  }
}
