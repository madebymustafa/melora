import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'kit_icon.dart';
import 'theme.dart';

// Native platform controls
//
// Each helper picks the platform's own control: Cupertino on iOS, Material 3
// on Android. Use these instead of drawing custom toggles, sliders,
// segmented controls or sheets.

/// On/off switch (CupertinoSwitch on iOS, Material Switch on Android).
class AppSwitch extends StatelessWidget {
  const AppSwitch({super.key, required this.value, required this.onChanged});
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    if (context.isCupertino) {
      return CupertinoSwitch(value: value, onChanged: onChanged, activeTrackColor: c.successBright);
    }
    return Switch(value: value, onChanged: onChanged);
  }
}

/// Slider (CupertinoSlider on iOS, Material Slider on Android).
class AppSlider extends StatelessWidget {
  const AppSlider({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 1,
    this.divisions,
    this.onChangeEnd,
    this.onChangeStart,
    this.color,
  });
  final double value;
  final ValueChanged<double>? onChanged;
  final ValueChanged<double>? onChangeEnd;
  final ValueChanged<double>? onChangeStart;
  final double min, max;
  final int? divisions;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final v = value.clamp(min, max).toDouble();
    if (context.isCupertino) {
      return SizedBox(
        width: double.infinity,
        child: CupertinoSlider(
          value: v,
          min: min,
          max: max,
          divisions: divisions,
          onChanged: onChanged,
          onChangeEnd: onChangeEnd,
          onChangeStart: onChangeStart,
          activeColor: color ?? c.foreground,
        ),
      );
    }
    return SliderTheme(
      data: SliderTheme.of(context).copyWith(
        activeTrackColor: color ?? c.foreground,
        thumbColor: color ?? c.foreground,
        inactiveTrackColor: (color ?? c.foreground).withValues(alpha: 0.2),
        showValueIndicator: ShowValueIndicator.never,
        tickMarkShape: SliderTickMarkShape.noTickMark,
      ),
      child: Slider(
        value: v,
        min: min,
        max: max,
        divisions: divisions,
        onChanged: onChanged,
        onChangeEnd: onChangeEnd,
        onChangeStart: onChangeStart,
      ),
    );
  }
}

/// Linear progress (native LinearProgressIndicator, rounded thin track).
class AppProgressBar extends StatelessWidget {
  const AppProgressBar({super.key, required this.value, this.color, this.trackColor, this.height = 4, this.width});
  final double value;
  final Color? color;
  final Color? trackColor;
  final double height;
  final double? width;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final bar = LinearProgressIndicator(
      value: value.clamp(0, 1),
      minHeight: height,
      color: color ?? c.primary,
      backgroundColor: trackColor ?? (color ?? c.foreground).withValues(alpha: 0.15),
      borderRadius: BorderRadius.circular(height),
    );
    return width == null ? bar : SizedBox(width: width, child: bar);
  }
}

/// Activity spinner (CupertinoActivityIndicator / CircularProgressIndicator).
class AppSpinner extends StatelessWidget {
  const AppSpinner({super.key, this.size = 20, this.color});
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    if (context.isCupertino) return CupertinoActivityIndicator(radius: size / 2, color: color);
    return SizedBox(
      width: size,
      height: size,
      child: CircularProgressIndicator(strokeWidth: 2, color: color ?? context.colors.foreground),
    );
  }
}

/// Segmented control (CupertinoSlidingSegmentedControl / Material SegmentedButton).
class AppSegmented<T extends Object> extends StatelessWidget {
  const AppSegmented({super.key, required this.segments, required this.value, required this.onChanged});
  final Map<T, String> segments;
  final T value;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    if (context.isCupertino) {
      return SizedBox(
        width: double.infinity,
        child: CupertinoSlidingSegmentedControl<T>(
          groupValue: value,
          thumbColor: c.isDark ? const Color(0xFF5A5B60) : Colors.white,
          backgroundColor: c.isDark ? const Color(0x3D767680) : const Color(0x1F767680),
          onValueChanged: (v) {
            if (v != null) onChanged(v);
          },
          children: {
            for (final e in segments.entries)
              e.key: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Text(e.value, style: AppType.smMedium.copyWith(color: c.foreground)),
              ),
          },
        ),
      );
    }
    return SizedBox(
      width: double.infinity,
      child: SegmentedButton<T>(
        showSelectedIcon: false,
        style: const ButtonStyle(
          padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 6)),
          visualDensity: VisualDensity.compact,
        ),
        segments: [
          for (final e in segments.entries)
            ButtonSegment(
              value: e.key,
              // Long labels scale down instead of wrapping onto two lines.
              label: FittedBox(fit: BoxFit.scaleDown, child: Text(e.value, maxLines: 1, softWrap: false)),
            ),
        ],
        selected: {value},
        onSelectionChanged: (s) => onChanged(s.first),
      ),
    );
  }
}

/// Presents a native modal sheet with a drag handle.
///
/// [expand] opens a near-full-height sheet (iOS page sheet / Material
/// full-height bottom sheet); otherwise the sheet sizes to its content.
Future<T?> showAppSheet<T>(BuildContext context, {required WidgetBuilder builder, bool expand = false}) {
  if (context.isCupertino && expand) {
    return showCupertinoSheet<T>(
      context: context,
      enableDrag: true,
      showDragHandle: true,
      // Scrollables inside the sheet (primary: true) drive drag-to-dismiss.
      scrollableBuilder: (ctx, controller) => PrimaryScrollController(
        controller: controller,
        child: Material(
          color: ctx.colors.elevated,
          child: SafeArea(
            bottom: false,
            child: Padding(padding: const EdgeInsets.only(top: 12), child: builder(ctx)),
          ),
        ),
      ),
    );
  }
  return showModalBottomSheet<T>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    backgroundColor: context.colors.elevated,
    constraints: expand ? BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.94) : null,
    builder: (ctx) =>
        expand ? SizedBox(height: MediaQuery.sizeOf(ctx).height * 0.94, child: builder(ctx)) : builder(ctx),
  );
}

/// Header + body layout for sheets: a centered title and a close button,
/// like a navigation bar inside an iOS sheet.
class SheetScaffold extends StatelessWidget {
  const SheetScaffold({
    super.key,
    required this.title,
    required this.child,
    this.leading,
    this.trailing,
    this.showClose = true,
    this.scrollable = false,
    this.padding = const EdgeInsets.fromLTRB(Spacing.md, 0, Spacing.md, Spacing.md),
  });

  final String title;
  final Widget child;
  final Widget? leading;
  final Widget? trailing;
  final bool showClose;
  final bool scrollable;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final header = SizedBox(
      height: 52,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Text(
            title,
            style: AppType.lgMedium.copyWith(color: c.foreground, fontWeight: FontWeight.w600),
          ),
          if (leading != null) Align(alignment: Alignment.centerLeft, child: leading),
          Align(
            alignment: Alignment.centerRight,
            child:
                trailing ??
                (showClose
                    ? IconButton(
                        tooltip: 'Close',
                        onPressed: () => Navigator.of(context).maybePop(),
                        icon: KitIcon('xmark', size: 18, color: c.fg(0.8)),
                      )
                    : const SizedBox.shrink()),
          ),
        ],
      ),
    );
    final body = Padding(padding: padding, child: child);
    return SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Spacing.xs),
            child: header,
          ),
          if (scrollable) Flexible(child: SingleChildScrollView(child: body)) else Flexible(child: body),
        ],
      ),
    );
  }
}

/// Native alert dialog with actions.
Future<T?> showAppAlert<T>(
  BuildContext context, {
  required String title,
  String? message,
  required List<AppAlertAction<T>> actions,
}) {
  return showAdaptiveDialog<T>(
    context: context,
    builder: (ctx) => AlertDialog.adaptive(
      title: Text(title),
      content: message == null ? null : Text(message),
      actions: [
        for (final a in actions)
          ctx.isCupertino
              ? CupertinoDialogAction(
                  isDestructiveAction: a.destructive,
                  isDefaultAction: a.isDefault,
                  onPressed: () => Navigator.of(ctx).pop(a.value),
                  child: Text(a.label),
                )
              : TextButton(
                  onPressed: () => Navigator.of(ctx).pop(a.value),
                  child: Text(a.label, style: TextStyle(color: a.destructive ? ctx.colors.destructive : null)),
                ),
      ],
    ),
  );
}

class AppAlertAction<T> {
  const AppAlertAction(this.label, {this.value, this.destructive = false, this.isDefault = false});
  final String label;
  final T? value;
  final bool destructive;
  final bool isDefault;
}

/// Short confirmation message at the bottom of the screen.
void showToast(BuildContext context, String message) {
  final messenger = ScaffoldMessenger.maybeOf(context);
  messenger?.hideCurrentSnackBar();
  messenger?.showSnackBar(SnackBar(content: Text(message), duration: const Duration(seconds: 2)));
}

/// Action sheet (CupertinoActionSheet on iOS, a bottom sheet list on Android).
Future<T?> showAppActionSheet<T>(BuildContext context, {String? title, required List<AppAlertAction<T>> actions}) {
  if (context.isCupertino) {
    return showCupertinoModalPopup<T>(
      context: context,
      builder: (ctx) => CupertinoActionSheet(
        title: title == null ? null : Text(title),
        actions: [
          for (final a in actions)
            CupertinoActionSheetAction(
              isDestructiveAction: a.destructive,
              onPressed: () => Navigator.of(ctx).pop(a.value),
              child: Text(a.label),
            ),
        ],
        cancelButton: CupertinoActionSheetAction(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancel')),
      ),
    );
  }
  return showModalBottomSheet<T>(
    context: context,
    useRootNavigator: true,
    showDragHandle: true,
    builder: (ctx) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (title != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(title, style: AppType.baseMedium),
            ),
          for (final a in actions)
            ListTile(
              title: Text(a.label, style: TextStyle(color: a.destructive ? ctx.colors.destructive : null)),
              onTap: () => Navigator.of(ctx).pop(a.value),
            ),
        ],
      ),
    ),
  );
}
