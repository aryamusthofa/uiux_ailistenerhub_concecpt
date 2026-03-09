import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/device_utils.dart';
import '../../../domain/entities/mood_entry.dart';
import '../../providers/theme_provider.dart';

/// Mood selector with horizontal scrollable chips.
/// 
/// Design Specifications:
/// - Mobile-first horizontal selector (replaces masonry)
/// - Haptic feedback on select
/// - Immediate background color transition (200-350ms cross-fade)
/// - Large tap targets for accessibility
/// 
/// UX Justification:
/// - Horizontal scrolling is more natural on mobile
/// - Chips are easier to tap than masonry grid items
/// - Immediate visual feedback increases engagement
/// - Better accessibility (larger tap targets)
/// 
/// Performance Features:
/// - Uses ListView.builder for efficiency
/// - Minimal rebuild scope with Riverpod
/// - Cached chip widgets
/// 
/// Reference: TASK C - Mood Selector
class MoodSelector extends ConsumerStatefulWidget {
  /// Callback when a mood is selected.
  final ValueChanged<MoodType>? onMoodSelected;

  /// Currently selected mood.
  final MoodType? selectedMood;

  /// Whether to show mood descriptions.
  final bool showDescriptions;

  /// Padding around the selector.
  final EdgeInsetsGeometry? padding;

  const MoodSelector({
    super.key,
    this.onMoodSelected,
    this.selectedMood,
    this.showDescriptions = true,
    this.padding,
  });

  @override
  ConsumerState<MoodSelector> createState() => _MoodSelectorState();
}

class _MoodSelectorState extends ConsumerState<MoodSelector> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onMoodSelected(MoodType mood) {
    // Haptic feedback
    DeviceUtils.selectionHaptic();

    // Update theme with mood color (triggers background transition)
    ref.read(themeProvider.notifier).setVibe(mood);

    // Call the callback
    widget.onMoodSelected?.call(mood);

    // Scroll to center the selected mood
    _scrollToMood(mood);
  }

  void _scrollToMood(MoodType mood) {
    final index = MoodType.values.indexOf(mood);
    if (index < 0) return;

    // Calculate scroll position to center the item
    const itemWidth = 88.0; // Approximate width including padding
    final screenWidth = MediaQuery.of(context).size.width;
    final scrollOffset = (index * itemWidth) - (screenWidth / 2) + (itemWidth / 2);

    _scrollController.animateTo(
      scrollOffset.clamp(0, _scrollController.position.maxScrollExtent),
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final currentMood = widget.selectedMood ?? 
                        ref.watch(themeProvider).currentMood;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.showDescriptions)
          Padding(
            padding: const EdgeInsets.only(left: 16, bottom: 12),
            child: Text(
              'How are you feeling?',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        SizedBox(
          height: 80, // Fixed height for horizontal scrolling
          child: ListView.builder(
            controller: _scrollController,
            scrollDirection: Axis.horizontal,
            padding: widget.padding ?? 
              const EdgeInsets.symmetric(horizontal: 12),
            itemCount: MoodType.values.length,
            itemBuilder: (context, index) {
              final mood = MoodType.values[index];
              final isSelected = currentMood == mood;

              return _MoodChip(
                mood: mood,
                isSelected: isSelected,
                onTap: () => _onMoodSelected(mood),
              );
            },
          ),
        ),
      ],
    );
  }
}

/// Individual mood chip widget.
class _MoodChip extends StatelessWidget {
  final MoodType mood;
  final bool isSelected;
  final VoidCallback onTap;

  const _MoodChip({
    required this.mood,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Semantics(
        label: '${mood.label}: ${mood.description}',
        selected: isSelected,
        button: true,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(20),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOutCubic,
              padding: const EdgeInsets.symmetric(
                horizontal: 16, 
                vertical: 12,
              ),
              decoration: BoxDecoration(
                color: isSelected
                  ? mood.primaryColor.withValues(alpha: 0.2)
                  : theme.colorScheme.surface.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isSelected
                    ? mood.primaryColor
                    : theme.colorScheme.onSurface.withValues(alpha: 0.1),
                  width: isSelected ? 2 : 1,
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    mood.emoji,
                    style: const TextStyle(fontSize: 24),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    mood.label,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: isSelected
                        ? mood.primaryColor
                        : theme.colorScheme.onSurface,
                      fontWeight: isSelected 
                        ? FontWeight.w600 
                        : FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    )
    // Micro-animation on selection
    .animate(target: isSelected ? 1 : 0)
    .scaleXY(
      begin: 1.0,
      end: 1.05,
      duration: const Duration(milliseconds: 200),
    );
  }
}

/// Compact mood selector for use in app bars or small spaces.
class CompactMoodSelector extends ConsumerWidget {
  final ValueChanged<MoodType>? onMoodSelected;
  final MoodType? selectedMood;

  const CompactMoodSelector({
    super.key,
    this.onMoodSelected,
    this.selectedMood,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SizedBox(
      height: 48,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        itemCount: MoodType.values.length,
        itemBuilder: (context, index) {
          final mood = MoodType.values[index];
          final isSelected = selectedMood == mood;

          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: _CompactMoodChip(
              mood: mood,
              isSelected: isSelected,
              onTap: () {
                DeviceUtils.selectionHaptic();
                ref.read(themeProvider.notifier).setVibe(mood);
                onMoodSelected?.call(mood);
              },
            ),
          );
        },
      ),
    );
  }
}

class _CompactMoodChip extends StatelessWidget {
  final MoodType mood;
  final bool isSelected;
  final VoidCallback onTap;

  const _CompactMoodChip({
    required this.mood,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isSelected
        ? mood.primaryColor.withValues(alpha: 0.2)
        : Colors.transparent,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSelected
                ? mood.primaryColor
                : Colors.transparent,
              width: 1.5,
            ),
          ),
          child: Text(
            '${mood.emoji} ${mood.label}',
            style: TextStyle(
              fontSize: 14,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
              color: isSelected ? mood.primaryColor : null,
            ),
          ),
        ),
      ),
    );
  }
}

/// Mood display widget (non-interactive).
class MoodDisplay extends StatelessWidget {
  final MoodType mood;
  final bool showLabel;
  final double size;

  const MoodDisplay({
    super.key,
    required this.mood,
    this.showLabel = true,
    this.size = 48,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: mood.primaryColor.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: mood.primaryColor.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            mood.emoji,
            style: TextStyle(fontSize: size * 0.5),
          ),
          if (showLabel) ...[
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  mood.label,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: mood.primaryColor,
                  ),
                ),
                Text(
                  mood.description,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
