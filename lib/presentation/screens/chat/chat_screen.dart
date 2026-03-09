import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/device_utils.dart';
import '../../../domain/entities/chat_message.dart';
import '../../providers/theme_provider.dart';
import '../../widgets/chat/chat_bubble.dart';
import '../../widgets/chat/chat_input_bar.dart';
import '../../widgets/chat/typing_indicator.dart';
import '../../widgets/fx/aurora_background.dart';
import '../../widgets/mood/mood_selector.dart';

/// Chat screen with optimized performance.
/// 
/// Performance Features:
/// - ListView.builder for efficient list rendering
/// - RepaintBoundary on chat bubbles
/// - itemExtent for fixed-size items (if applicable)
/// - No setState inside item builder
/// - Adaptive aurora background (static when scrolling)
/// 
/// UX Features:
/// - Smooth micro-animations on message appearance
/// - Floating glass input bar
/// - Mood selector integration
/// - Typing indicator with AI attribution
/// 
/// Reference: TASK A - Chat Screen
class ChatScreen extends ConsumerStatefulWidget {
  const ChatScreen({super.key});

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final ScrollController _scrollController = ScrollController();
  final List<ChatMessage> _messages = [];
  bool _isTyping = false;
  String? _typingProvider;

  @override
  void initState() {
    super.initState();
    _loadMockMessages();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  /// Load mock messages for demonstration.
  void _loadMockMessages() {
    // This would normally come from a repository
    _messages.addAll([
      ChatMessage(
        id: '1',
        content: 'Hello! How are you feeling today?',
        sender: MessageSender.ai,
        timestamp: DateTime.now().subtract(const Duration(minutes: 5)),
        modelName: 'Gemini',
      ),
      ChatMessage(
        id: '2',
        content: 'I\'ve been feeling a bit anxious lately.',
        sender: MessageSender.user,
        timestamp: DateTime.now().subtract(const Duration(minutes: 4)),
      ),
      ChatMessage(
        id: '3',
        content: 'I understand. Anxiety can be challenging. '
            'Would you like to talk about what\'s been on your mind?',
        sender: MessageSender.ai,
        timestamp: DateTime.now().subtract(const Duration(minutes: 3)),
        modelName: 'Gemini',
      ),
    ]);
  }

  void _sendMessage(String text) {
    setState(() {
      // Add user message
      _messages.add(ChatMessage(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        content: text,
        sender: MessageSender.user,
        timestamp: DateTime.now(),
      ));
      
      // Show typing indicator
      _isTyping = true;
      _typingProvider = 'Gemini';
    });

    // Scroll to bottom
    _scrollToBottom();

    // Simulate AI response
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          _isTyping = false;
          _typingProvider = null;
          _messages.add(ChatMessage(
            id: DateTime.now().millisecondsSinceEpoch.toString(),
            content: 'Thank you for sharing that with me. '
                'It sounds like you\'re going through a difficult time. '
                'Remember, it\'s okay to feel anxious sometimes. '
                'Would you like to explore some coping strategies together?',
            sender: MessageSender.ai,
            timestamp: DateTime.now(),
            modelName: 'Gemini',
          ));
        });
        _scrollToBottom();
      }
    });
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isLowPowerMode = ref.watch(lowPowerModeProvider);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: _buildAppBar(theme),
      body: AdaptiveAuroraBackground(
        scrollController: _scrollController,
        child: SafeArea(
          child: Column(
            children: [
              // Mood selector at top
              _buildMoodSelector(),
              const Divider(height: 1),
              
              // Chat messages list
              Expanded(
                child: _buildMessageList(isLowPowerMode),
              ),
              
              // Typing indicator
              if (_isTyping)
                TypingIndicatorWithAttribution(
                  providerName: _typingProvider,
                ),
              
              // Input bar
              _buildInputBar(isLowPowerMode),
            ],
          ),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(ThemeData theme) {
    return AppBar(
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'AI Listener',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(
            'Always here to listen',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
            ),
          ),
        ],
      ),
      actions: [
        IconButton(
          onPressed: () {
            // Show settings or options
          },
          icon: const Icon(Icons.more_vert),
        ),
      ],
    );
  }

  Widget _buildMoodSelector() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: MoodSelector(
        onMoodSelected: (mood) {
          DeviceUtils.lightHaptic();
          // Mood is already handled by the selector
        },
      ),
    );
  }

  Widget _buildMessageList(bool isLowPowerMode) {
    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: _messages.length,
      // Add itemExtent for fixed-size items to improve performance
      // This allows Flutter to calculate scroll position more efficiently
      cacheExtent: 200, // Preload items outside viewport
      itemBuilder: (context, index) {
        final message = _messages[index];
        
        // Use optimized bubble for better performance
        return OptimizedChatBubble(
          key: ValueKey(message.id),
          id: message.id,
          content: message.content,
          isUser: message.sender.isUser,
          timestamp: message.timestamp,
          modelName: message.modelName,
          showAvatar: _shouldShowAvatar(index),
          animationDelay: Duration(milliseconds: index * 30),
        );
      },
    );
  }

  /// Determine if avatar should be shown based on message grouping.
  bool _shouldShowAvatar(int index) {
    if (index == 0) return true;
    
    final currentMessage = _messages[index];
    final previousMessage = _messages[index - 1];
    
    // Show avatar if sender changed
    return currentMessage.sender != previousMessage.sender;
  }

  Widget _buildInputBar(bool isLowPowerMode) {
    if (isLowPowerMode) {
      return SimpleChatInputBar(
        onSend: _sendMessage,
        hintText: 'Type a message...',
      );
    }

    return ChatInputBar(
      onSend: _sendMessage,
      hintText: 'Type a message...',
    );
  }
}

/// Provider for chat messages (mock implementation).
/// 
/// In production, this would be connected to the repository.
final chatMessagesProvider = StateProvider<List<ChatMessage>>((ref) {
  return [];
});

/// Provider for typing state.
final isTypingProvider = StateProvider<bool>((ref) => false);

/// Provider for current AI provider name.
final currentProviderNameProvider = StateProvider<String?>((ref) => null);
