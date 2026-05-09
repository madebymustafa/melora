import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/services.dart';
import '../../design/controls.dart';
import '../../design/kit_icon.dart';
import '../../design/kit_widgets.dart';
import '../../design/motion.dart';
import '../../design/theme.dart';
import 'explore_models.dart';

/// Round close button used in the sheet headers.
class _SheetCloseButton extends StatelessWidget {
  const _SheetCloseButton();

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Pressable(
      onTap: () => Navigator.of(context).maybePop(),
      semanticLabel: 'Close',
      child: Container(
        width: 40,
        height: 40,
        alignment: Alignment.center,
        decoration: BoxDecoration(shape: BoxShape.circle, color: c.muted),
        child: KitIcon('icon-close', size: 16, color: c.foreground),
      ),
    );
  }
}

/// Centered title with a trailing close button.
class _SheetHeader extends StatelessWidget {
  const _SheetHeader(this.title);
  final String title;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 40,
    child: Stack(
      alignment: Alignment.center,
      children: [
        Text(title, style: AppType.baseMedium.copyWith(color: context.colors.foreground)),
        const Align(alignment: Alignment.centerRight, child: _SheetCloseButton()),
      ],
    ),
  );
}

/// Presents the filter sheet; [onApply] receives the confirmed filter.
Future<void> showExploreFilterSheet(
  BuildContext context, {
  required ExploreFilter filter,
  required ValueChanged<ExploreFilter> onApply,
}) => showAppSheet<void>(
  context,
  expand: true,
  builder: (_) => ExploreFilterSheet(filter: filter, onApply: onApply),
);

/// Presents the sort sheet; [onChanged] receives the picked order.
Future<void> showExploreSortSheet(
  BuildContext context, {
  required ExploreSort sort,
  required ValueChanged<ExploreSort> onChanged,
}) => showAppSheet<void>(
  context,
  builder: (_) => ExploreSortSheet(sort: sort, onChanged: onChanged),
);

/// Filter sheet for book results. Edits a draft and applies it on confirm.
class ExploreFilterSheet extends StatefulWidget {
  const ExploreFilterSheet({super.key, required this.filter, required this.onApply});
  final ExploreFilter filter;
  final ValueChanged<ExploreFilter> onApply;

  @override
  State<ExploreFilterSheet> createState() => _ExploreFilterSheetState();
}

class _ExploreFilterSheetState extends State<ExploreFilterSheet> {
  late ExploreFilter _draft = widget.filter;
  final _repo = AppServices.repo;

  List<String> get _languages => (_repo.books.map((b) => b.language).toSet().toList())..sort();

  void _update(ExploreFilter next) {
    if (next == _draft) return;
    HapticFeedback.selectionClick();
    setState(() => _draft = next);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return ColoredBox(
      color: c.elevated,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(Spacing.md, 0, Spacing.md, Spacing.md),
          child: Column(
            children: [
              const _SheetHeader('Filter'),
              const SizedBox(height: Spacing.lg),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      _MenuField(
                        title: 'Category',
                        value: _repo.category(_draft.categoryId ?? '')?.name,
                        options: {for (final cat in _repo.categories) cat.id: cat.name},
                        onSelected: (id) => _update(_draft.copyWith(categoryId: () => id)),
                      ),
                      const SizedBox(height: Spacing.lg),
                      _MenuField(
                        title: 'Language',
                        value: _draft.language,
                        options: {for (final l in _languages) l: l},
                        onSelected: (l) => _update(_draft.copyWith(language: () => l)),
                      ),
                      const SizedBox(height: Spacing.lg),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: SizedBox(
                          width: 237,
                          child: AppSegmented<ExploreFormat>(
                            segments: {for (final f in ExploreFormat.values) f: f.title},
                            value: _draft.format,
                            onChanged: (f) => _update(_draft.copyWith(format: f)),
                          ),
                        ),
                      ),
                      const SizedBox(height: Spacing.lg),
                      _lengthSection(),
                      const SizedBox(height: Spacing.lg),
                      _toggleRow(
                        'Friends are Reading',
                        _draft.friendsReading,
                        (v) => _update(_draft.copyWith(friendsReading: v)),
                      ),
                      const SizedBox(height: Spacing.xs),
                      _toggleRow(
                        'Most Listened',
                        _draft.mostListened,
                        (v) => _update(_draft.copyWith(mostListened: v)),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: Spacing.lg),
              ExplorePillButton(
                'Filter',
                height: 48,
                fillsWidth: true,
                onPressed: () {
                  widget.onApply(_draft);
                  Navigator.of(context).maybePop();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _lengthSection() {
    final c = context.colors;
    final bounds = ExploreFilter.lengthBounds;
    final upper = _draft.lengthHours.end;
    final top = upper >= bounds.end ? '${upper.toInt()}+' : '${upper.toInt()}';
    return Column(
      children: [
        Row(
          children: [
            Text('Length', style: AppType.sm.copyWith(color: c.foreground)),
            const Spacer(),
            Text('${_draft.lengthHours.start.toInt()} - $top hour', style: AppType.sm.copyWith(color: c.foreground)),
          ],
        ),
        const SizedBox(height: Spacing.lg),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            trackHeight: 4,
            activeTrackColor: c.primary,
            inactiveTrackColor: c.muted,
            thumbColor: c.primary,
            overlayColor: c.primary.withValues(alpha: 0.08),
            rangeThumbShape: const RoundRangeSliderThumbShape(
              enabledThumbRadius: 12,
              elevation: 2,
              pressedElevation: 4,
            ),
            rangeTickMarkShape: const RoundRangeSliderTickMarkShape(tickMarkRadius: 0),
            showValueIndicator: ShowValueIndicator.never,
          ),
          child: RangeSlider(
            values: _draft.lengthHours,
            min: bounds.start,
            max: bounds.end,
            divisions: (bounds.end - bounds.start).toInt(),
            onChanged: (v) {
              if (v.end - v.start < 1) return;
              _update(_draft.copyWith(lengthHours: v));
            },
          ),
        ),
      ],
    );
  }

  Widget _toggleRow(String title, bool value, ValueChanged<bool> onChanged) => SizedBox(
    height: 36,
    child: Row(
      children: [
        Expanded(
          child: Text(title, style: AppType.sm.copyWith(color: context.colors.foreground)),
        ),
        AppSwitch(value: value, onChanged: onChanged),
      ],
    ),
  );
}

/// Pull-down field listing "Any" plus [options] (id → label).
class _MenuField extends StatelessWidget {
  const _MenuField({required this.title, required this.value, required this.options, required this.onSelected});
  final String title;
  final String? value;
  final Map<String, String> options;
  final ValueChanged<String?> onSelected;

  static const _any = '\u0000any';

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return LayoutBuilder(
      builder: (context, constraints) => PopupMenuButton<String>(
        tooltip: title,
        position: PopupMenuPosition.under,
        color: c.elevated,
        constraints: BoxConstraints(minWidth: constraints.maxWidth / 2, maxHeight: 360),
        onSelected: (v) => onSelected(v == _any ? null : v),
        itemBuilder: (_) => [
          const PopupMenuItem(value: _any, child: Text('Any')),
          for (final e in options.entries) PopupMenuItem(value: e.key, child: Text(e.value)),
        ],
        child: Container(
          height: 40,
          padding: const EdgeInsets.symmetric(horizontal: Spacing.sm),
          decoration: ShapeDecoration(
            color: c.background,
            shape: RoundedSuperellipseBorder(borderRadius: BorderRadius.circular(Radii.lg - 4)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  value ?? title,
                  style: AppType.base.copyWith(color: value == null ? c.foregroundMuted : c.foreground),
                ),
              ),
              KitIcon('icon-chevron-down', size: 16, color: c.foregroundMuted),
            ],
          ),
        ),
      ),
    );
  }
}

/// Sort sheet with a single-selection radio list.
class ExploreSortSheet extends StatefulWidget {
  const ExploreSortSheet({super.key, required this.sort, required this.onChanged});
  final ExploreSort sort;
  final ValueChanged<ExploreSort> onChanged;

  @override
  State<ExploreSortSheet> createState() => _ExploreSortSheetState();
}

class _ExploreSortSheetState extends State<ExploreSortSheet> {
  late ExploreSort _sort = widget.sort;

  Future<void> _select(ExploreSort option) async {
    HapticFeedback.selectionClick();
    setState(() => _sort = option);
    widget.onChanged(option);
    await Future<void>.delayed(const Duration(milliseconds: 250));
    if (mounted) Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(Spacing.md, 0, Spacing.md, Spacing.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const _SheetHeader('Sort by'),
            const SizedBox(height: Spacing.lg),
            for (final option in ExploreSort.values)
              Pressable(
                onTap: () => _select(option),
                child: SizedBox(
                  height: 48,
                  child: Row(
                    children: [
                      _Radio(selected: option == _sort),
                      const SizedBox(width: Spacing.sm),
                      Expanded(
                        child: Text(option.title, style: AppType.sm.copyWith(color: c.foreground)),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Radio extends StatelessWidget {
  const _Radio({required this.selected});
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return AnimatedContainer(
      duration: Motion.reduced(context) ? Duration.zero : const Duration(milliseconds: 250),
      curve: Curves.easeOut,
      width: 24,
      height: 24,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: selected ? c.primary : c.background,
        border: selected ? null : Border.all(color: c.border, width: 0.5),
      ),
      child: selected ? KitIcon('icon-check', size: 14, color: c.primaryForeground) : null,
    );
  }
}
