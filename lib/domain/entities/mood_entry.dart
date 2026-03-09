import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

/// Entity representing a mood entry in the domain layer.
/// 
/// Reference: 02_STEP_DOMAIN_LAYER.md - MoodEntry entity
class MoodEntry extends Equatable {
  final String id;
  final DateTime timestamp;
  final MoodType moodType;
  final String? note;

  const MoodEntry({
    required this.id,
    required this.timestamp,
    required this.moodType,
    this.note,
  });

  @override
  List<Object?> get props => [id, timestamp, moodType, note];
}

/// Enum representing different mood types with associated colors.
/// 
/// Each mood has a primary color that drives the aurora background.
enum MoodType {
  calm(
    label: 'Calm',
    emoji: '😌',
    primaryColor: Color(0xFF7FB069), // Sage Green
    secondaryColor: Color(0xFFA8D5BA),
    description: 'Feeling peaceful and relaxed',
  ),
  happy(
    label: 'Happy',
    emoji: '😊',
    primaryColor: Color(0xFFFFD93D), // Warm Yellow
    secondaryColor: Color(0xFFFFF4B8),
    description: 'Feeling joyful and content',
  ),
  sad(
    label: 'Sad',
    emoji: '😢',
    primaryColor: Color(0xFF6B7AA1), // Muted Blue
    secondaryColor: Color(0xFFB8C5D6),
    description: 'Feeling down or melancholic',
  ),
  anxious(
    label: 'Anxious',
    emoji: '😰',
    primaryColor: Color(0xFF9B7EDE), // Soft Lavender
    secondaryColor: Color(0xFFD4C5F9),
    description: 'Feeling worried or stressed',
  ),
  angry(
    label: 'Angry',
    emoji: '😠',
    primaryColor: Color(0xFFE07A5F), // Soft Coral
    secondaryColor: Color(0xFFF4C2C2),
    description: 'Feeling frustrated or upset',
  ),
  tired(
    label: 'Tired',
    emoji: '😴',
    primaryColor: Color(0xFF8B8B8B), // Warm Grey
    secondaryColor: Color(0xFFD4D4D4),
    description: 'Feeling exhausted or drained',
  ),
  excited(
    label: 'Excited',
    emoji: '🤩',
    primaryColor: Color(0xFFF2CC8F), // Soft Peach
    secondaryColor: Color(0xFFFFE4C4),
    description: 'Feeling enthusiastic and energized',
  ),
  confused(
    label: 'Confused',
    emoji: '😕',
    primaryColor: Color(0xFF81B29A), // Seafoam
    secondaryColor: Color(0xFFB8E0D2),
    description: 'Feeling uncertain or puzzled',
  );

  final String label;
  final String emoji;
  final Color primaryColor;
  final Color secondaryColor;
  final String description;

  const MoodType({
    required this.label,
    required this.emoji,
    required this.primaryColor,
    required this.secondaryColor,
    required this.description,
  });

  /// Get all mood types as a list.
  static List<MoodType> get all => MoodType.values;

  /// Get mood by index safely.
  static MoodType? fromIndex(int index) {
    if (index >= 0 && index < MoodType.values.length) {
      return MoodType.values[index];
    }
    return null;
  }
}
