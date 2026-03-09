import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../domain/entities/chat_message.dart';
import '../fx/glass_container.dart';

/// Chat bubble widget with performance optimization.
/// 
/// Design Specifications:
/// - Rounded radius: 18-22dp
/// - User bubble: Right side
/// - AI bubble: Left side
/// - Semi-matte surface (NO blur on list items)
/// - Micro-animation: slide + fade (150-240ms)
/// 
/// Performance Features:
/// - Wrapped in RepaintBoundary for item-level caching
/// - No BackdropFilter (blur) - uses solid colors
/// - Efficient animation with flutter_animate
/// - Minimal rebuild scope
/// 
/// Reference: TASK A - Chat Screen
class ChatBubble extends ConsumerWidget {
  /// The chat message to display.
  final ChatMessage message;

  /// Whether this is the first message in a group.
  final bool isFirstInGroup;

  /// Whether this is the last message in a group.
  final bool isLastInGroup;

  /// Animation delay for staggered appearance.
  final Duration animationDelay;

  const ChatBubble({
    super.key,
    required this.message,
    this.isFirstInGroup = true,
    this.isLastInGroup = true,
    this.animationDelay = Duration.zero,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isUser = message.sender.isUser;

    // Use RepaintBoundary for item-level caching
    // This prevents unnecessary repaints when other items change
    return RepaintBoundary(
      child: Padding(
        padding: EdgeInsets.only(
          left: isUser ? 64 : 16,
          right: isUser ? 16 : 64,
          top: isFirstInGroup ? 8 : 2,
          bottom: isLastInGroup ? 8 : 2,
        ),
        child: Row(
          mainAxisAlignment: isUser 
            ? MainAxisAlignment.end 
            : MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            if (!isUser && isFirstInGroup) ...[
              _buildAvatar(theme, isUser),
              const SizedBox(width: 8),
            ],
            Flexible(
              child: _buildBubble(theme, isUser),
            ),
            if (isUser && isFirstInGroup) ...[
              const SizedBox(width: 8),
              _buildAvatar(theme, isUser),
            ],
          ],
        ),
      ),
    )
    // Micro-animation: slide + fade (150-240ms)
    .animate()
    .fadeIn(
      duration: const Duration(milliseconds: 200),
      delay: animationDelay,
    )
    .slideX(
      begin: isUser ? 0.3 : -0.3,
      end: 0,
      duration: const Duration(milliseconds: 240),
      delay: animationDelay,
      curve: Curves.easeOutCubic,
    );
  }

  /// Build the avatar widget.
  Widget _buildAvatar(ThemeData theme, bool isUser) {
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        color: isUser 
          ? theme.bubbleUserColor 
          : theme.colorScheme.primary.withValues(alpha: 0.2),
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Icon(
          isUser ? Icons.person : Icons.smart_toy,
          size: 18,
          color: isUser 
            ? Colors.white 
            : theme.colorScheme.primary,
        ),
      ),
    );
  }

  /// Build the bubble container.
  Widget _buildBubble(ThemeData theme, bool isUser) {
    final borderRadius = BorderRadius.only(
      topLeft: Radius.circular(isUser || !isFirstInGroup ? 18 : 4),
      topRight: Radius.circular(isUser && isFirstInGroup ? 4 : 18),
      bottomLeft: const Radius.circular(18),
      bottomRight: const Radius.circular(18),
    );

    return GlassChip(
      backgroundColor: isUser 
        ? theme.bubbleUserColor.withValues(alpha: 0.9)
        : theme.bubbleAiColor.withValues(alpha: 0.8),
      borderRadius: borderRadius,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildMessageText(theme, isUser),
          if (message.modelName != null && !isUser) ...[
            const SizedBox(height: 4),
            _buildModelAttribution(theme),
          ],
          const SizedBox(height: 4),
          _buildTimestamp(theme, isUser),
        ],
      ),
    );
  }

  /// Build the message text.
  Widget _buildMessageText(ThemeData theme, bool isUser) {
    return Text(
      message.content,
      style: theme.textTheme.bodyMedium?.copyWith(
        color: isUser 
          ? Colors.white 
          : theme.colorScheme.onSurface,
        height: 1.4,
      ),
    );
  }

  /// Build the AI model attribution.
  Widget _buildModelAttribution(ThemeData theme) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Icons.auto_awesome,
          size: 10,
          color: theme.colorScheme.primary,
        ),
        const SizedBox(width: 4),
        Text(
          'Answered by ${message.modelName}',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.primary,
            fontSize: 10,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  /// Build the timestamp.
  Widget _buildTimestamp(ThemeData theme, bool isUser) {
    final timeString = _formatTime(message.timestamp);
    
    return Text(
      timeString,
      style: theme.textTheme.bodySmall?.copyWith(
        color: isUser 
          ? Colors.white.withValues(alpha: 0.7)
          : theme.colorScheme.onSurface.withValues(alpha: 0.5),
        fontSize: 10,
      ),
    );
  }

  /// Format timestamp to readable time.
  String _formatTime(DateTime timestamp) {
    final hour = timestamp.hour.toString().padLeft(2, '0');
    final minute = timestamp.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }
}

/// Grouped chat bubbles for consecutive messages from same sender.
/// 
/// This reduces the number of widgets and improves performance.
class ChatBubbleGroup extends StatelessWidget {
  final List<ChatMessage> messages;
  final Duration baseAnimationDelay;

  const ChatBubbleGroup({
    super.key,
    required this.messages,
    this.baseAnimationDelay = Duration.zero,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(messages.length, (index) {
        return ChatBubble(
          key: ValueKey(messages[index].id),
          message: messages[index],
          isFirstInGroup: index == 0,
          isLastInGroup: index == messages.length - 1,
          animationDelay: baseAnimationDelay + 
            Duration(milliseconds: index * 50),
        );
      }),
    );
  }
}

/// Optimized chat bubble for use in ListView.builder.
/// 
/// This variant includes additional performance optimizations:
/// - const constructor where possible
/// - memoized timestamp formatting
/// - reduced widget nesting
class OptimizedChatBubble extends ConsumerWidget {
  final String id;
  final String content;
  final bool isUser;
  final DateTime timestamp;
  final String? modelName;
  final bool showAvatar;
  final Duration animationDelay;

  const OptimizedChatBubble({
    super.key,
    required this.id,
    required this.content,
    required this.isUser,
    required this.timestamp,
    this.modelName,
    this.showAvatar = true,
    this.animationDelay = Duration.zero,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    return RepaintBoundary(
      child: Padding(
        padding: EdgeInsets.only(
          left: isUser ? 64 : 16,
          right: isUser ? 16 : 64,
          top: 8,
          bottom: 8,
        ),
        child: Row(
          mainAxisAlignment: isUser 
            ? MainAxisAlignment.end 
            : MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            if (!isUser && showAvatar) ...[
              _buildAvatar(theme),
              const SizedBox(width: 8),
            ],
            Flexible(
              child: _buildBubbleContent(theme),
            ),
            if (isUser && showAvatar) ...[
              const SizedBox(width: 8),
              _buildAvatar(theme),
            ],
          ],
        ),
      ),
    )
    .animate()
    .fadeIn(duration: const Duration(milliseconds: 180))
    .slideX(
      begin: isUser ? 0.2 : -0.2,
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
    );
  }

  Widget _buildAvatar(ThemeData theme) {
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        color: isUser 
          ? theme.bubbleUserColor 
          : theme.colorScheme.primary.withValues(alpha: 0.2),
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Icon(
          isUser ? Icons.person : Icons.smart_toy,
          size: 18,
          color: isUser 
            ? Colors.white 
            : theme.colorScheme.primary,
        ),
      ),
    );
  }

  Widget _buildBubbleContent(ThemeData theme) {
    final borderRadius = BorderRadius.only(
      topLeft: Radius.circular(isUser ? 18 : (showAvatar ? 4 : 18)),
      topRight: Radius.circular(isUser ? (showAvatar ? 4 : 18) : 18),
      bottomLeft: const Radius.circular(18),
      bottomRight: const Radius.circular(18),
    );

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: isUser 
          ? theme.bubbleUserColor.withValues(alpha: 0.9)
          : theme.bubbleAiColor.withValues(alpha: 0.8),
        borderRadius: borderRadius,
        border: Border.all(
          color: theme.colorScheme.onSurface.withValues(alpha: 0.08),
          width: 0.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            content,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: isUser 
                ? Colors.white 
                : theme.colorScheme.onSurface,
              height: 1.4,
            ),
          ),
          if (modelName != null && !isUser) ...[
            const SizedBox(height: 4),
            _buildAttribution(theme),
          ],
        ],
      ),
    );
  }

  Widget _buildAttribution(ThemeData theme) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Icons.auto_awesome,
          size: 10,
          color: theme.colorScheme.primary,
        ),
        const SizedBox(width: 4),
        Text(
          'Answered by $modelName',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.primary,
            fontSize: 10,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
