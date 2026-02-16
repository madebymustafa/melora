import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/nav.dart';
import '../../core/services.dart';
import '../../design/controls.dart';
import '../../design/kit_icon.dart';
import '../../design/motion.dart';
import '../../design/theme.dart';
import 'account_components.dart';

/// Appearance, accent, brightness, text size, playback skip, language and
/// download preferences. Values persist in the app settings; the theme and
/// text size apply to the whole app immediately.
class PreferencesScreen extends StatelessWidget {
  const PreferencesScreen({super.key});

  static const _skips = [10, 15, 30, 45, 60];
  static const _languages = ['English', 'Español', 'Deutsch', 'Français', 'Türkçe'];

  /// Accent swatches (Tailwind 500 hues), two rows of eight.
  static const _accents = [
    Color(0xFFF43F5E),
    Color(0xFFF97316),
    Color(0xFFF59E0B),
    Color(0xFFEAB308),
    Color(0xFF84CC16),
    Color(0xFF22C55E),
    Color(0xFF10B981),
    Color(0xFF14B8A6),
    Color(0xFF06B6D4),
    Color(0xFF0EA5E9),
    Color(0xFF3B82F6),
    Color(0xFF8B5CF6),
    Color(0xFFA855F7),
    Color(0xFFD946EF),
    Color(0xFFEC4899),
    Color(0xFFEF4444),
  ];

  @override
  Widget build(BuildContext context) {
    final s = AppServices.settings;
    return Scaffold(
      appBar: AppBar(title: const Text('Preferences')),
      body: ListenableBuilder(
        listenable: s,
        builder: (context, _) => SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(Spacing.md, Spacing.sm, Spacing.md, Spacing.sm + AppNav.bottomInset(context)),
          child: Column(
            spacing: Spacing.md,
            children: [
              Appear(
                child: AccountCard(
                  padding: const EdgeInsets.symmetric(horizontal: Spacing.md),
                  child: Column(
                    children: [
                      _themeRow(context),
                      const AccountHairline(),
                      _accentRow(context),
                      const AccountHairline(),
                      _brightnessRow(context),
                      const AccountHairline(),
                      _textSizeRow(context),
                    ],
                  ),
                ),
              ),
              Appear(
                delay: Motion.stagger,
                child: AccountCard(
                  padding: const EdgeInsets.symmetric(horizontal: Spacing.md),
                  child: Column(
                    children: [
                      _skipRow(context, 'Skip Forward', 'playback.skipForward'),
                      const AccountHairline(),
                      _skipRow(context, 'Skip Backward', 'playback.skipBackward'),
                    ],
                  ),
                ),
              ),
              Appear(
                delay: Motion.stagger * 2,
                child: AccountCard(
                  padding: const EdgeInsets.symmetric(horizontal: Spacing.md),
                  child: Column(
                    children: [
                      _menuRow<String>(
                        context,
                        'Language',
                        value: s.getString('preferences.language', 'English'),
                        options: _languages,
                        label: (v) => v,
                        chevron: true,
                        onChanged: (v) => s.setString('preferences.language', v),
                      ),
                      const AccountHairline(),
                      AccountToggleRow(
                        title: 'Use Mobile Data for Downloads',
                        subtitle: 'Allow downloads when not connected to Wi-Fi. May use mobile data and incur charges.',
                        value: s.getBool('downloads.mobileData'),
                        onChanged: (v) => s.setBool('downloads.mobileData', v),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Text _label(BuildContext context, String text) =>
      Text(text, style: AppType.base.copyWith(color: context.colors.fg(0.7)));

  Widget _themeRow(BuildContext context) {
    final s = AppServices.settings;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 60),
      child: Row(
        children: [
          _label(context, 'Theme'),
          const Spacer(),
          SizedBox(
            width: 190,
            child: AppSegmented<String>(
              segments: const {'dark': 'Dark', 'light': 'Light', 'system': 'System'},
              value: s.appearance,
              onChanged: (v) {
                HapticFeedback.selectionClick();
                s.appearance = v;
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _accentRow(BuildContext context) {
    final s = AppServices.settings;
    final enabled = s.getBool('preferences.accentEnabled', true);
    final selected = s.getInt('preferences.accentIndex');
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Spacing.sm),
      child: Column(
        spacing: Spacing.sm,
        children: [
          Row(
            children: [
              Expanded(child: _label(context, 'Accent')),
              AppSwitch(
                value: enabled,
                onChanged: (v) {
                  HapticFeedback.selectionClick();
                  s.setBool('preferences.accentEnabled', v);
                },
              ),
            ],
          ),
          IgnorePointer(
            ignoring: !enabled,
            child: AnimatedOpacity(
              opacity: enabled ? 1 : 0.4,
              duration: const Duration(milliseconds: 200),
              child: Column(
                spacing: Spacing.sm,
                children: [
                  for (var row = 0; row < 2; row++)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        for (var col = 0; col < 8; col++)
                          _Swatch(
                            color: _accents[row * 8 + col],
                            selected: selected == row * 8 + col,
                            onTap: () {
                              HapticFeedback.selectionClick();
                              s.setInt('preferences.accentIndex', row * 8 + col);
                            },
                          ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _brightnessRow(BuildContext context) {
    final c = context.colors;
    final s = AppServices.settings;
    final auto = s.getBool('preferences.brightnessAuto', true);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Spacing.sm),
      child: Column(
        spacing: Spacing.xs,
        children: [
          Row(
            children: [
              Expanded(child: _label(context, 'Brightness')),
              Text('Auto', style: AppType.xs.copyWith(color: c.fg(0.7))),
              const SizedBox(width: Spacing.xs),
              Semantics(
                label: 'Auto brightness',
                child: AppSwitch(value: auto, onChanged: (v) => s.setBool('preferences.brightnessAuto', v)),
              ),
            ],
          ),
          Row(
            spacing: Spacing.sm,
            children: [
              KitIcon('lucide-sun-dim', size: 16, color: c.fg(0.7)),
              Expanded(
                child: Opacity(
                  opacity: auto ? 0.6 : 1,
                  child: AppSlider(
                    value: s.getDouble('preferences.brightness', 0.5),
                    onChanged: auto ? null : (v) => s.setDouble('preferences.brightness', v),
                  ),
                ),
              ),
              KitIcon('lucide-sun', size: 16, color: c.fg(0.7)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _textSizeRow(BuildContext context) {
    final c = context.colors;
    final s = AppServices.settings;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Spacing.sm),
      child: Column(
        spacing: Spacing.xs,
        children: [
          Align(alignment: Alignment.centerLeft, child: _label(context, 'Text Size')),
          Row(
            spacing: Spacing.sm,
            children: [
              KitIcon('lucide-a-arrow-down', size: 16, color: c.fg(0.7)),
              Expanded(
                child: AppSlider(value: s.textSize, onChanged: (v) => s.textSize = v),
              ),
              KitIcon('lucide-a-arrow-up', size: 16, color: c.fg(0.7)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _skipRow(BuildContext context, String title, String key) {
    final s = AppServices.settings;
    return _menuRow<int>(
      context,
      title,
      value: s.getInt(key, 15),
      options: _skips,
      label: (v) => '$v Seconds',
      onChanged: (v) => s.setInt(key, v),
    );
  }

  Widget _menuRow<T>(
    BuildContext context,
    String title, {
    required T value,
    required List<T> options,
    required String Function(T) label,
    required ValueChanged<T> onChanged,
    bool chevron = false,
  }) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48),
      child: Row(
        children: [
          Expanded(child: _label(context, title)),
          AccountMenuValue<T>(value: value, options: options, label: label, onChanged: onChanged, chevron: chevron),
        ],
      ),
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch({required this.color, required this.selected, required this.onTap});
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Pressable(
    onTap: onTap,
    child: SizedBox.square(
      dimension: 34,
      child: AnimatedContainer(
        duration: Motion.springDuration,
        curve: Motion.spring,
        padding: const EdgeInsets.all(1.5),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: selected ? Colors.white.withValues(alpha: 0.8) : Colors.transparent, width: 1.5),
        ),
        child: Container(
          decoration: BoxDecoration(shape: BoxShape.circle, color: color),
          alignment: Alignment.center,
          child: selected ? const KitIcon('lucide-check', size: 16, color: Colors.white) : null,
        ),
      ),
    ),
  );
}
