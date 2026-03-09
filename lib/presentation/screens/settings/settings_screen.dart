import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_theme_mode.dart';
import '../../../core/utils/device_utils.dart';
import '../../providers/premium_provider.dart';
import '../../providers/theme_provider.dart';
import '../../widgets/fx/aurora_background.dart';
import '../../widgets/fx/glass_container.dart';
import '../../widgets/premium/premium_upsell_modal.dart';

/// Settings screen with theme switching and preferences.
/// 
/// Features:
/// - Theme selector with 5 curated themes
/// - Low power mode toggle
/// - Blur strength adjustment
/// - Accessibility options
/// 
/// Reference: 05_STEP_UI_IMPLEMENTATION_V2.md - SettingsScreen
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final themeState = ref.watch(themeProvider);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(
          'Settings',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: AuroraBackground(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Appearance section
              _buildSectionHeader(theme, 'Appearance'),
              _buildThemeSelector(context, ref, themeState),
              
              const SizedBox(height: 24),
              
              // Performance section
              _buildSectionHeader(theme, 'Performance'),
              _buildLowPowerToggle(context, ref, themeState),
              _buildBlurStrengthSlider(context, ref, themeState),
              
              const SizedBox(height: 24),
              
              // Accessibility section
              _buildSectionHeader(theme, 'Accessibility'),
              _buildAccessibilityOptions(context, ref),
              
              const SizedBox(height: 24),
              
              // About section
              _buildSectionHeader(theme, 'About'),
              _buildAboutCard(theme),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(ThemeData theme, String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 8, bottom: 12),
      child: Text(
        title.toUpperCase(),
        style: theme.textTheme.labelMedium?.copyWith(
          color: theme.colorScheme.primary,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildThemeSelector(
    BuildContext context, 
    WidgetRef ref, 
    AppThemeState themeState,
  ) {
    final theme = Theme.of(context);
    final premiumState = ref.watch(premiumProvider);
    final hasPremiumAccess = premiumState.isPremium || premiumState.isTrialActive;

    // All available themes including new premium ones
    final allThemes = [
      AppThemeMode.light,           // Calm Light (free)
      AppThemeMode.dark,            // Deep Dark (free)
      AppThemeMode.midnightEmotion, // Midnight Emotion (premium)
      AppThemeMode.premiumGrey,     // Premium Grey (premium)
      AppThemeMode.ocean,           // Ocean (premium)
      AppThemeMode.oceanPremium,    // Ocean Premium (premium - enhanced)
      AppThemeMode.auroraLuxe,      // Aurora Luxe (premium - enhanced)
    ];

    return GlassContainer(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Select Theme',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (!hasPremiumAccess)
                _buildPremiumBadge(theme),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: allThemes.map((mode) {
              final isSelected = themeState.mode == mode;
              final isLocked = mode.isPremium && !hasPremiumAccess;
              
              return _ThemeChip(
                mode: mode,
                isSelected: isSelected,
                isLocked: isLocked,
                onTap: () {
                  if (isLocked) {
                    _showPremiumUpsell(context, ref, mode);
                  } else {
                    DeviceUtils.lightHaptic();
                    ref.read(themeProvider.notifier).setThemeMode(mode);
                  }
                },
              );
            }).toList(),
          ),
          if (themeState.mode.isPremium) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 12, 
                vertical: 8,
              ),
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.star,
                    size: 16,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Premium Theme Active',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPremiumBadge(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: theme.colorScheme.primary.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.lock_outline,
            size: 12,
            color: theme.colorScheme.primary,
          ),
          const SizedBox(width: 4),
          Text(
            'Unlock Premium',
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  void _showPremiumUpsell(BuildContext context, WidgetRef ref, AppThemeMode mode) {
    DeviceUtils.mediumHaptic();
    PremiumUpsellModal.show(
      context,
      title: 'Unlock ${mode.displayName}',
      subtitle: 'Get access to all premium themes and exclusive features',
      onStartTrial: () async {
        await ref.read(premiumProvider.notifier).startTrial();
        if (context.mounted) {
          Navigator.pop(context);
          // Apply the selected theme
          ref.read(themeProvider.notifier).setThemeMode(mode);
        }
      },
    );
  }

  Widget _buildLowPowerToggle(
    BuildContext context, 
    WidgetRef ref, 
    AppThemeState themeState,
  ) {
    final theme = Theme.of(context);

    return GlassContainer(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(
          'Low Power Mode',
          style: theme.textTheme.bodyLarge?.copyWith(
            fontWeight: FontWeight.w500,
          ),
        ),
        subtitle: Text(
          'Reduces animations and visual effects to save battery',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
          ),
        ),
        value: themeState.isLowPowerMode,
        onChanged: (value) {
          DeviceUtils.lightHaptic();
          ref.read(themeProvider.notifier).setLowPowerMode(value);
        },
      ),
    );
  }

  Widget _buildBlurStrengthSlider(
    BuildContext context, 
    WidgetRef ref, 
    AppThemeState themeState,
  ) {
    final theme = Theme.of(context);

    return GlassContainer(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Glass Effect Intensity',
            style: theme.textTheme.bodyLarge?.copyWith(
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(
                Icons.blur_off,
                size: 20,
                color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
              ),
              Expanded(
                child: Slider(
                  value: themeState.blurStrength,
                  min: 0,
                  max: 20,
                  divisions: 20,
                  label: themeState.blurStrength.toStringAsFixed(0),
                  onChanged: (value) {
                    ref.read(themeProvider.notifier).setBlurStrength(value);
                  },
                ),
              ),
              Icon(
                Icons.blur_on,
                size: 20,
                color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAccessibilityOptions(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    return GlassContainer(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(
              Icons.text_fields,
              color: theme.colorScheme.primary,
            ),
            title: const Text('Large Text'),
            subtitle: const Text('Increase text size throughout the app'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              // Navigate to text size settings
            },
          ),
          const Divider(),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(
              Icons.contrast,
              color: theme.colorScheme.primary,
            ),
            title: const Text('High Contrast'),
            subtitle: const Text('Increase contrast for better visibility'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              // Toggle high contrast
            },
          ),
        ],
      ),
    );
  }

  Widget _buildAboutCard(ThemeData theme) {
    return GlassContainer(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(
              Icons.info_outline,
              color: theme.colorScheme.primary,
            ),
            title: const Text('About AI Listener Hub'),
            subtitle: const Text('Version 1.0.0'),
            onTap: () {
              // Show about dialog
            },
          ),
          const Divider(),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(
              Icons.privacy_tip_outlined,
              color: theme.colorScheme.primary,
            ),
            title: const Text('Privacy Policy'),
            onTap: () {
              // Show privacy policy
            },
          ),
          const Divider(),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(
              Icons.help_outline,
              color: theme.colorScheme.primary,
            ),
            title: const Text('Help & Support'),
            onTap: () {
              // Show help
            },
          ),
        ],
      ),
    );
  }
}

class _ThemeChip extends StatelessWidget {
  final AppThemeMode mode;
  final bool isSelected;
  final bool isLocked;
  final VoidCallback onTap;

  const _ThemeChip({
    required this.mode,
    required this.isSelected,
    this.isLocked = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Material(
      color: isSelected && !isLocked
        ? theme.colorScheme.primary.withValues(alpha: 0.2)
        : theme.colorScheme.surface.withValues(alpha: 0.6),
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isSelected && !isLocked
                ? theme.colorScheme.primary
                : isLocked
                  ? theme.colorScheme.onSurface.withValues(alpha: 0.15)
                  : theme.colorScheme.onSurface.withValues(alpha: 0.1),
              width: isSelected && !isLocked ? 2 : 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildThemePreview(),
              const SizedBox(width: 8),
              Text(
                mode.displayName,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: isSelected && !isLocked 
                    ? FontWeight.w600 
                    : FontWeight.w400,
                  color: isLocked
                    ? theme.colorScheme.onSurface.withValues(alpha: 0.5)
                    : isSelected 
                      ? theme.colorScheme.primary 
                      : null,
                ),
              ),
              if (isLocked) ...[
                const SizedBox(width: 4),
                Icon(
                  Icons.lock,
                  size: 14,
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.4),
                ),
              ] else if (mode.isPremium) ...[
                const SizedBox(width: 4),
                Icon(
                  Icons.star,
                  size: 14,
                  color: theme.colorScheme.primary,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildThemePreview() {
    // Return a small color preview based on theme
    Color previewColor;
    switch (mode) {
      case AppThemeMode.light:
        previewColor = const Color(0xFF7FB069);
      case AppThemeMode.dark:
        previewColor = const Color(0xFF81C784);
      case AppThemeMode.midnightEmotion:
        previewColor = const Color(0xFF9B7EDE);
      case AppThemeMode.premiumGrey:
        previewColor = const Color(0xFF607D8B);
      case AppThemeMode.ocean:
        previewColor = const Color(0xFF4DD0E1);
      default:
        previewColor = Colors.grey;
    }

    return Container(
      width: 20,
      height: 20,
      decoration: BoxDecoration(
        color: previewColor,
        shape: BoxShape.circle,
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
    );
  }
}
