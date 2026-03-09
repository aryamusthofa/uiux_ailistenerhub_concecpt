import 'package:equatable/equatable.dart';

/// Entity representing a chat message in the domain layer.
/// 
/// This is a pure Dart class with no Flutter dependencies.
/// Used for Clean Architecture separation.
/// 
/// Reference: 02_STEP_DOMAIN_LAYER.md - ChatMessage entity
class ChatMessage extends Equatable {
  final String id;
  final String content;
  final MessageSender sender;
  final DateTime timestamp;
  final bool isEncrypted;
  final String? modelName; // AI provider name (e.g., "Gemini", "Groq")
  final String? conversationId;

  const ChatMessage({
    required this.id,
    required this.content,
    required this.sender,
    required this.timestamp,
    this.isEncrypted = true,
    this.modelName,
    this.conversationId,
  });

  /// Creates a copy of this message with optional field updates.
  ChatMessage copyWith({
    String? id,
    String? content,
    MessageSender? sender,
    DateTime? timestamp,
    bool? isEncrypted,
    String? modelName,
    String? conversationId,
  }) {
    return ChatMessage(
      id: id ?? this.id,
      content: content ?? this.content,
      sender: sender ?? this.sender,
      timestamp: timestamp ?? this.timestamp,
      isEncrypted: isEncrypted ?? this.isEncrypted,
      modelName: modelName ?? this.modelName,
      conversationId: conversationId ?? this.conversationId,
    );
  }

  @override
  List<Object?> get props => [
    id, 
    content, 
    sender, 
    timestamp, 
    isEncrypted, 
    modelName,
    conversationId,
  ];
}

/// Enum representing who sent the message.
enum MessageSender {
  user,
  ai,
}

/// Extension for MessageSender to get display properties.
extension MessageSenderExtension on MessageSender {
  bool get isUser => this == MessageSender.user;
  bool get isAi => this == MessageSender.ai;
}
