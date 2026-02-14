import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../design/controls.dart';
import '../../design/kit_icon.dart';
import '../../design/motion.dart';
import '../../design/theme.dart';

// Shared building blocks for the Account screens.

/// Rounded themed container that groups rows.
class AccountCard extends StatelessWidget {
  const AccountCard({super.key, required this.child, this.padding = EdgeInsets.zero});
  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: ShapeDecoration(
        color: c.card,
        shape: RoundedSuperellipseBorder(
          borderRadius: BorderRadius.circular(Radii.lg),
          side: BorderSide(color: c.border, width: 0.5),
        ),
      ),
      child: child,
    );
  }
}

/// Full-width hairline between rows inside an [AccountCard].
class AccountHairline extends StatelessWidget {
  const AccountHairline({super.key});
  @override
  Widget build(BuildContext context) => Container(height: 0.5, color: context.colors.border);
}

/// Inset hairline separator between rows inside an [AccountCard].
class AccountDivider extends StatelessWidget {
  const AccountDivider({super.key});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: Spacing.md),
    child: Container(height: 0.5, color: context.colors.border.withValues(alpha: 0.6)),
  );
}

/// Standard row content: optional icon, title, trailing value, badge and chevron.
class AccountRowLabel extends StatelessWidget {
  const AccountRowLabel({super.key, this.icon, required this.title, this.value, this.badge, this.showsChevron = true});

  /// Lucide icon name (without the `lucide-` prefix).
  final String? icon;
  final String title;
  final String? value;
  final int? badge;
  final bool showsChevron;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final badgeColor = c.isDark ? p3(0.98, 0.44, 0.52) : p3(0.86, 0.15, 0.15);
    return ColoredBox(
      color: Colors.transparent,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: Spacing.sm),
        child: Row(
          children: [
            if (icon != null) ...[
              KitIcon('lucide-$icon', size: 20, color: c.fg(0.7)),
              const SizedBox(width: Spacing.md),
            ],
            Expanded(
              child: Text(
                title,
                style: AppType.base.copyWith(color: c.fg(0.7)),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: Spacing.xs),
            if (value != null) ...[
              Flexible(
                child: Text(
                  value!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppType.base.copyWith(color: c.foregroundMuted),
                ),
              ),
            ],
            if (badge != null && badge! > 0) ...[
              if (value != null) const SizedBox(width: Spacing.md),
              Container(
                constraints: const BoxConstraints(minWidth: 20, minHeight: 20),
                padding: const EdgeInsets.symmetric(horizontal: Spacing.xxs),
                alignment: Alignment.center,
                decoration: ShapeDecoration(shape: const StadiumBorder(), color: badgeColor),
                child: Text('$badge', style: AppType.xsMedium.copyWith(color: Colors.white)),
              ),
            ],
            if (showsChevron) ...[
              const SizedBox(width: Spacing.md),
              KitIcon('lucide-chevron-right', size: 20, color: c.fg(0.7)),
            ],
          ],
        ),
      ),
    );
  }
}

/// Tappable [AccountRowLabel].
class AccountRow extends StatelessWidget {
  const AccountRow({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
    this.badge,
    this.showsChevron = true,
  });
  final String icon;
  final String title;
  final VoidCallback onTap;
  final int? badge;
  final bool showsChevron;

  @override
  Widget build(BuildContext context) => Pressable(
    onTap: onTap,
    scale: 0.98,
    semanticLabel: title,
    child: AccountRowLabel(icon: icon, title: title, badge: badge, showsChevron: showsChevron),
  );
}

/// Row with a native switch and an optional caption.
class AccountToggleRow extends StatelessWidget {
  const AccountToggleRow({super.key, required this.title, this.subtitle, required this.value, required this.onChanged});
  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Spacing.sm),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppType.base.copyWith(color: c.fg(0.7))),
                if (subtitle != null) ...[
                  const SizedBox(height: Spacing.xxs),
                  Text(subtitle!, style: AppType.xs.copyWith(color: c.foregroundMuted)),
                ],
              ],
            ),
          ),
          const SizedBox(width: Spacing.sm),
          AppSwitch(
            value: value,
            onChanged: (v) {
              HapticFeedback.selectionClick();
              onChanged(v);
            },
          ),
        ],
      ),
    );
  }
}

/// Footnote shown below a card.
class AccountFootnote extends StatelessWidget {
  const AccountFootnote(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: Spacing.xs),
    child: Text(text, style: AppType.xs.copyWith(color: context.colors.foregroundMuted)),
  );
}

/// Small "Get 35%" capsule: flat rose pill with a gift icon.
class PremiumBadge extends StatelessWidget {
  const PremiumBadge({super.key, required this.title, required this.onPressed});
  final String title;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final fg = c.isDark ? p3(1, 1, 1) : p3(0.62, 0.07, 0.22);
    final bg = c.isDark ? p3(0.89, 0.11, 0.27) : p3(0.98, 0.44, 0.52);
    return Pressable(
      onTap: onPressed,
      semanticLabel: title,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: Spacing.xxs),
        decoration: ShapeDecoration(shape: const StadiumBorder(), color: bg),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            KitIcon('icon-gift', size: 14, color: fg),
            const SizedBox(width: Spacing.xxs),
            Text(title, style: AppType.xs.copyWith(color: fg)),
          ],
        ),
      ),
    );
  }
}

/// Trailing value with a native pop-up menu of options.
class AccountMenuValue<T> extends StatelessWidget {
  const AccountMenuValue({
    super.key,
    required this.value,
    required this.options,
    required this.label,
    required this.onChanged,
    this.chevron = false,
    this.child,
  });

  /// Current value; `null` when nothing is chosen yet (requires [child]).
  final T? value;
  final List<T> options;
  final String Function(T) label;
  final ValueChanged<T> onChanged;
  final bool chevron;

  /// Custom label; defaults to the muted value text.
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return PopupMenuButton<T>(
      initialValue: value,
      tooltip: '',
      color: c.elevated,
      position: PopupMenuPosition.under,
      shape: RoundedSuperellipseBorder(borderRadius: BorderRadius.circular(Radii.md)),
      onSelected: (v) {
        HapticFeedback.selectionClick();
        onChanged(v);
      },
      itemBuilder: (_) => [
        for (final o in options)
          CheckedPopupMenuItem<T>(
            value: o,
            checked: o == value,
            child: Text(label(o), style: AppType.base.copyWith(color: c.foreground)),
          ),
      ],
      child:
          child ??
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(value == null ? '' : label(value as T), style: AppType.base.copyWith(color: c.foregroundMuted)),
              if (chevron) ...[
                const SizedBox(width: Spacing.xs),
                KitIcon('lucide-chevron-right', size: 20, color: c.fg(0.7)),
              ],
            ],
          ),
    );
  }
}
