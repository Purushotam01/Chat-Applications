import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:chat_app/features/chat/data/models/message_model.dart';
import 'package:chat_app/features/chat/domain/entities/message_entity.dart';
import 'package:chat_app/core/theme/app_theme.dart';
import 'package:chat_app/core/theme/app_text_styles.dart';

class ChatBubble extends StatelessWidget {
  final MessageModel message;
  final bool isMe;
  final VoidCallback? onTapMedia;

  const ChatBubble({
    super.key,
    required this.message,
    required this.isMe,
    this.onTapMedia,
  });

  Widget _buildStatusIcon() {
    switch (message.status) {
      case MessageStatus.sent:
        return const Icon(Icons.done, size: 14, color: Colors.white60);
      case MessageStatus.delivered:
        return const Icon(Icons.done_all, size: 14, color: Colors.white60);
      case MessageStatus.read:
        return const Icon(Icons.done_all, size: 14, color: Colors.cyanAccent);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isMe
              ? AppTheme.primary
              : (isDark ? AppTheme.darkSurface : Colors.grey.shade200),
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: isMe ? const Radius.circular(16) : Radius.zero,
            bottomRight: isMe ? Radius.zero : const Radius.circular(16),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (message.type == MessageType.image && message.mediaUrl != null)
              GestureDetector(
                onTap: onTapMedia,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 6.0),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Hero(
                      tag: message.id,
                      child: message.mediaUrl!.startsWith('http')
                          ? Image.network(
                              message.mediaUrl!,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) => Container(
                                height: 150,
                                color: Colors.black26,
                                alignment: Alignment.center,
                                child: const Icon(Icons.image_not_supported_rounded, color: Colors.white54),
                              ),
                            )
                          : Image.file(
                              File(message.mediaUrl!),
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) => Container(
                                height: 150,
                                color: Colors.black26,
                                alignment: Alignment.center,
                                child: const Icon(Icons.image_not_supported_rounded, color: Colors.white54),
                              ),
                            ),
                    ),
                  ),
                ),
              ),
            if (message.content.isNotEmpty)
              Text(
                message.content,
                style: AppTextStyles.bodyLarge.copyWith(
                  color: isMe ? Colors.white : (isDark ? Colors.white : Colors.black87),
                  fontSize: 15,
                ),
              ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  DateFormat('jm').format(message.timestamp),
                  style: AppTextStyles.caption.copyWith(
                    fontSize: 10,
                    color: isMe ? Colors.white70 : (isDark ? AppTheme.darkTextSecondary : AppTheme.lightTextSecondary),
                  ),
                ),
                if (isMe) ...[
                  const SizedBox(width: 4),
                  _buildStatusIcon(),
                ]
              ],
            ),
          ],
        ),
      ),
    );
  }
}
