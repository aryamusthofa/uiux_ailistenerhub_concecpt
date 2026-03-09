import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/utils/device_utils.dart';
import '../../../domain/entities/mood_entry.dart';
import '../../providers/theme_provider.dart';
import '../../widgets/fx/aurora_background.dart';
import '../../widgets/fx/glass_container.dart';
import '../../widgets/mood/mood_selector.dart';

/// Home screen with mood-first UX.
/// 
/// Features:
/// - Aurora background that responds to mood selection
/// - Glass card with mood selector
/// - Quick actions for chat and settings
/// - Smooth transitions
/// 
/// Reference: 05_STEP_UI_IMPLEMENTATION_V2.md - HomeScreen
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final currentMood = ref.watch(themeProvider).currentMood;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(
          'AI Listener Hub',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () => context.push('/settings'),
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: AuroraBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Spacer(flex: 1),
                
                // Welcome text
                _buildWelcomeText(theme, currentMood),
                
                const SizedBox(height: 32),
                
                // Mood selector card
                _buildMoodCard(theme, ref),
                
                const SizedBox(height: 24),
                
                // Selected mood display
                if (currentMood != null)
                  _buildSelectedMood(theme, currentMood),
                
                const Spacer(flex: 2),
                
                // Start chat button
                _buildStartChatButton(context, theme),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildWelcomeText(ThemeData theme, MoodType? currentMood) {
    final greeting = _getGreeting();
    final subtitle = currentMood != null
      ? 'I see you\'re feeling ${currentMood.label.toLowerCase()}. '
        'I\'m here to listen.'
      : 'How are you feeling today?';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          greeting,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        )
        .animate()
        .fadeIn(duration: const Duration(milliseconds: 400))
        .slideY(begin: 0.2, end: 0),
        
        const SizedBox(height: 8),
        
        Text(
          subtitle,
          style: theme.textTheme.bodyLarge?.copyWith(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
          ),
        )
        .animate()
        .fadeIn(
          duration: const Duration(milliseconds: 400),
          delay: const Duration(milliseconds: 100),
        )
        .slideY(begin: 0.2, end: 0),
      ],
    );
  }

  Widget _buildMoodCard(ThemeData theme, WidgetRef ref) {
    return GlassContainer(
      padding: const EdgeInsets.all(20),
      borderRadius: BorderRadius.circular(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Select your mood',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          MoodSelector(
            onMoodSelected: (mood) {
              DeviceUtils.lightHaptic();
              // Mood is handled by the provider
            },
          ),
        ],
      ),
    )
    .animate()
    .fadeIn(
      duration: const Duration(milliseconds: 500),
      delay: const Duration(milliseconds: 200),
    )
    .slideY(begin: 0.3, end: 0);
  }

  Widget _buildSelectedMood(ThemeData theme, MoodType mood) {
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
            style: const TextStyle(fontSize: 24),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Feeling ${mood.label}',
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
          ),
        ],
      ),
    )
    .animate()
    .fadeIn(duration: const Duration(milliseconds: 300))
    .scaleXY(begin: 0.9, end: 1.0);
  }

  Widget _buildStartChatButton(BuildContext context, ThemeData theme) {
    return ElevatedButton.icon(
      onPressed: () {
        DeviceUtils.mediumHaptic();
        context.push('/chat');
      },
      icon: const Icon(Icons.chat_bubble_outline),
      label: const Text('Start Chatting'),
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 16),
        textStyle: theme.textTheme.labelLarge?.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
    )
    .animate()
    .fadeIn(
      duration: const Duration(milliseconds: 400),
      delay: const Duration(milliseconds: 300),
    )
    .slideY(begin: 0.3, end: 0);
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }
}
