import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../design/controls.dart';
import '../../design/kit_icon.dart';
import '../../design/motion.dart';
import '../../design/theme.dart';
import 'profile_shared.dart';

/// Colorful sticky notes (content of the profile's Notes tab).
/// Tap a note to edit it; long-press for star and delete.
class ProfileNotesList extends StatelessWidget {
  const ProfileNotesList({
    super.key,
    required this.notes,
    required this.onEdit,
    required this.onToggleStar,
    required this.onDelete,
  });
  final List<ProfileNote> notes;
  final ValueChanged<ProfileNote> onEdit;
  final ValueChanged<ProfileNote> onToggleStar;
  final ValueChanged<ProfileNote> onDelete;

  Future<void> _showMenu(BuildContext context, ProfileNote note) async {
    HapticFeedback.mediumImpact();
    final action = await showAppActionSheet<String>(
      context,
      actions: [
        AppAlertAction(note.isStarred ? 'Unstar' : 'Star', value: 'star'),
        const AppAlertAction('Delete', value: 'delete', destructive: true),
      ],
    );
    if (action == 'star') onToggleStar(note);
    if (action == 'delete') onDelete(note);
  }

  @override
  Widget build(BuildContext context) {
    if (notes.isEmpty) {
      return const ProfileEmptyState(
        icon: 'note.text',
        title: 'No notes yet',
        message: 'Jot down a thought while you listen.',
      );
    }
    return Column(
      spacing: Spacing.md,
      children: [
        for (final note in notes)
          Pressable(
            key: ValueKey(note.id),
            scale: 0.98,
            onTap: () => onEdit(note),
            onLongPress: () => _showMenu(context, note),
            child: _NoteCard(note: note, onToggleStar: () => onToggleStar(note)),
          ),
      ],
    );
  }
}

class _NoteCard extends StatelessWidget {
  const _NoteCard({required this.note, required this.onToggleStar});
  final ProfileNote note;
  final VoidCallback onToggleStar;

  @override
  Widget build(BuildContext context) {
    final ink = note.swatch.ink;
    return Stack(
      children: [
        AnimatedContainer(
          duration: Motion.smoothDuration,
          width: double.infinity,
          padding: const EdgeInsets.all(Spacing.md),
          decoration: ShapeDecoration(
            color: note.swatch.fill,
            shape: RoundedSuperellipseBorder(borderRadius: BorderRadius.circular(Radii.lg)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: Spacing.sm,
            children: [
              Padding(
                padding: EdgeInsets.only(right: note.isStarred ? Spacing.lg : 0),
                child: Text(
                  note.text,
                  maxLines: 5,
                  overflow: TextOverflow.ellipsis,
                  style: AppType.sm.copyWith(color: ink),
                ),
              ),
              Text(shortMonthDay(note.date), style: AppType.xs.copyWith(color: ink.withValues(alpha: 0.7))),
            ],
          ),
        ),
        Positioned(
          top: Spacing.xs,
          right: Spacing.xs,
          child: AnimatedScale(
            scale: note.isStarred ? 1 : 0,
            duration: Motion.springDuration,
            curve: Motion.spring,
            child: Pressable(
              onTap: note.isStarred ? onToggleStar : null,
              semanticLabel: 'Starred',
              child: Container(
                width: 28,
                height: 28,
                alignment: Alignment.center,
                decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFFFCD34D)),
                child: const KitIcon('star.fill', size: 12, color: Color(0xFFB45309)),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
