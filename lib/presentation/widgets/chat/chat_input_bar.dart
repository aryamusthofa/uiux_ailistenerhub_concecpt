import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/device_utils.dart';
import '../fx/glass_container.dart';

/// Floating chat input bar with glass effect.
/// 
/// Design Specifications:
/// - Floating, slightly elevated
/// - Glass effect (blur) - appropriate use case
/// - Send button with micro-animation
/// - Haptic feedback on interactions
/// 
/// Performance Features:
/// - BackdropFilter is OK here (not in scroll list)
/// - Efficient text controller management
/// - Proper disposal of resources
/// 
/// Reference: TASK A - Input Bar
class ChatInputBar extends ConsumerStatefulWidget {
  /// Callback when a message is sent.
  final ValueChanged<String> onSend;

  /// Whether the input is enabled.
  final bool enabled;

  /// Placeholder text.
  final String hintText;

  /// Optional prefix widget (e.g., attachment button).
  final Widget? prefix;

  /// Optional suffix widget (e.g., voice button).
  final Widget? suffix;

  const ChatInputBar({
    super.key,
    required this.onSend,
    this.enabled = true,
    this.hintText = 'Type a message...',
    this.prefix,
    this.suffix,
  });

  @override
  ConsumerState<ChatInputBar> createState() => _ChatInputBarState();
}

class _ChatInputBarState extends ConsumerState<ChatInputBar> {
  late TextEditingController _controller;
  late FocusNode _focusNode;
  bool _hasText = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
    _focusNode = FocusNode();
    _controller.addListener(_onTextChanged);
  }

  @override
  void dispose() {
    _controller.removeListener(_onTextChanged);
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onTextChanged() {
    final hasText = _controller.text.trim().isNotEmpty;
    if (hasText != _hasText) {
      setState(() => _hasText = hasText);
    }
  }

  void _sendMessage() {
    final text = _controller.text.trim();
    if (text.isEmpty || !widget.enabled) return;

    // Haptic feedback
    DeviceUtils.mediumHaptic();

    widget.onSend(text);
    _controller.clear();
    
    // Keep focus for continuous typing
    _focusNode.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return GlassInputBar(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      child: Row(
        children: [
          if (widget.prefix != null) ...[
            widget.prefix!,
            const SizedBox(width: 8),
          ],
          Expanded(
            child: _buildTextField(theme),
          ),
          if (widget.suffix != null) ...[
            const SizedBox(width: 8),
            widget.suffix!,
          ],
          const SizedBox(width: 8),
          _buildSendButton(theme),
        ],
      ),
    );
  }

  Widget _buildTextField(ThemeData theme) {
    return TextField(
      controller: _controller,
      focusNode: _focusNode,
      enabled: widget.enabled,
      textInputAction: TextInputAction.send,
      keyboardType: TextInputType.multiline,
      maxLines: null,
      minLines: 1,
      maxLength: 2000,
      style: theme.textTheme.bodyMedium,
      decoration: InputDecoration(
        hintText: widget.hintText,
        hintStyle: theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
        ),
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: InputBorder.none,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12, 
          vertical: 10,
        ),
        counterText: '', // Hide character counter
      ),
      onSubmitted: (_) => _sendMessage(),
    );
  }

  Widget _buildSendButton(ThemeData theme) {
    final canSend = _hasText && widget.enabled;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOutCubic,
      child: Material(
        color: canSend 
          ? theme.colorScheme.primary 
          : theme.colorScheme.surface.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(24),
        child: InkWell(
          onTap: canSend ? _sendMessage : null,
          borderRadius: BorderRadius.circular(24),
          child: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
            ),
            child: Center(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: Icon(
                  Icons.send,
                  key: ValueKey(canSend),
                  color: canSend 
                    ? theme.colorScheme.onPrimary 
                    : theme.colorScheme.onSurface.withValues(alpha: 0.3),
                  size: 22,
                ),
              ),
            ),
          ),
        ),
      ),
    )
    // Micro-animation on send button
    .animate(target: canSend ? 1 : 0)
    .scaleXY(
      begin: 0.9,
      end: 1.0,
      duration: const Duration(milliseconds: 200),
    );
  }
}

/// Simplified input bar for low power mode.
class SimpleChatInputBar extends ConsumerStatefulWidget {
  final ValueChanged<String> onSend;
  final bool enabled;
  final String hintText;

  const SimpleChatInputBar({
    super.key,
    required this.onSend,
    this.enabled = true,
    this.hintText = 'Type a message...',
  });

  @override
  ConsumerState<SimpleChatInputBar> createState() => _SimpleChatInputBarState();
}

class _SimpleChatInputBarState extends ConsumerState<SimpleChatInputBar> {
  late TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _sendMessage() {
    final text = _controller.text.trim();
    if (text.isEmpty || !widget.enabled) return;

    DeviceUtils.mediumHaptic();
    widget.onSend(text);
    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: theme.colorScheme.onSurface.withValues(alpha: 0.1),
        width: 1,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _controller,
              enabled: widget.enabled,
              textInputAction: TextInputAction.send,
              maxLines: null,
              minLines: 1,
              decoration: InputDecoration(
                hintText: widget.hintText,
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 10),
              ),
              onSubmitted: (_) => _sendMessage(),
            ),
          ),
          IconButton(
            onPressed: widget.enabled ? _sendMessage : null,
            icon: Icon(
              Icons.send,
              color: widget.enabled 
                ? theme.colorScheme.primary 
                : theme.colorScheme.onSurface.withValues(alpha: 0.3),
            ),
          ),
        ],
      ),
    );
  }
}
