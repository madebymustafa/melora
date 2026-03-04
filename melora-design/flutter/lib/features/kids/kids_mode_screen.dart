import 'package:flutter/material.dart';

import '../../app/nav.dart';
import '../../design/components.dart';
import '../../design/controls.dart';
import '../../design/kit_icon.dart';
import '../../design/motion.dart';
import '../../design/theme.dart';
import 'create_kid_profile_sheet.dart';
import 'kids_components.dart';
import 'parental_control_screen.dart';

/// Kids Mode entry: an empty state that leads to profile creation, then a
/// list of profiles with access to parental controls.
class KidsModeScreen extends StatefulWidget {
  const KidsModeScreen({super.key});

  @override
  State<KidsModeScreen> createState() => _KidsModeScreenState();
}

class _KidsModeScreenState extends State<KidsModeScreen> {
  final _profiles = <KidProfile>[];

  Future<void> _create() async {
    final profile = await showAppSheet<KidProfile>(context, builder: (_) => const CreateKidProfileSheet());
    if (profile != null && mounted) setState(() => _profiles.add(profile));
  }

  @override
  Widget build(BuildContext context) {
    final bottom = Spacing.xs + AppNav.bottomInset(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Kids Mode')),
      body: AnimatedSwitcher(
        duration: Motion.springDuration,
        child: _profiles.isEmpty ? _emptyState(context, bottom) : _profileList(context, bottom),
      ),
    );
  }

  // MARK: Empty

  Widget _emptyState(BuildContext context, double bottom) {
    final c = context.colors;
    return Padding(
      key: const ValueKey('empty'),
      padding: EdgeInsets.fromLTRB(Spacing.lg, 0, Spacing.lg, bottom),
      child: Column(
        children: [
          const Spacer(),
          Appear(child: SizedBox(height: 170, child: _stackedCards(context))),
          const SizedBox(height: Spacing.lg),
          Appear(
            delay: const Duration(milliseconds: 100),
            child: Column(
              spacing: Spacing.xs,
              children: [
                Text('No profiles yet', style: AppType.baseMedium.copyWith(color: c.foreground)),
                Text(
                  "Set a PIN and create your child's profile to use Kids Mode.",
                  textAlign: TextAlign.center,
                  style: AppType.xs.copyWith(color: c.foregroundMuted),
                ),
              ],
            ),
          ),
          const Spacer(),
          Appear(
            delay: const Duration(milliseconds: 200),
            child: PrimaryButton('Add Profile', onPressed: _create),
          ),
        ],
      ),
    );
  }

  Widget _stackedCards(BuildContext context) {
    final c = context.colors;
    ShapeDecoration card(Color fill) => ShapeDecoration(
      color: fill,
      shape: RoundedSuperellipseBorder(
        borderRadius: BorderRadius.circular(Radii.lg),
        side: BorderSide(color: c.border, width: 0.5),
      ),
    );
    return Stack(
      alignment: Alignment.center,
      clipBehavior: Clip.none,
      children: [
        for (var i = 0; i < 3; i++)
          Transform.translate(
            offset: Offset(0, (i - 2) * 30.0 + 30),
            child: Opacity(
              opacity: 1 - i * 0.25,
              child: Container(width: 260 - i * 30.0, height: 64, decoration: card(c.card)),
            ),
          ),
        Container(
          width: 280,
          height: 72,
          padding: const EdgeInsets.symmetric(horizontal: Spacing.md),
          decoration: card(c.elevated),
          child: Row(
            spacing: Spacing.sm,
            children: [
              KitIcon('lucide-baby', size: 20, color: c.fg(0.7)),
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: Spacing.xs,
                children: [
                  Container(
                    width: 90,
                    height: 6,
                    decoration: ShapeDecoration(shape: const StadiumBorder(), color: c.fg(0.4)),
                  ),
                  Container(
                    width: 140,
                    height: 6,
                    decoration: ShapeDecoration(shape: const StadiumBorder(), color: c.fg(0.2)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  // MARK: Profiles

  Widget _profileList(BuildContext context, double bottom) {
    final c = context.colors;
    return Padding(
      key: const ValueKey('list'),
      padding: EdgeInsets.fromLTRB(Spacing.lg, 0, Spacing.lg, bottom),
      child: Column(
        spacing: Spacing.md,
        children: [
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.only(top: Spacing.md),
              itemCount: _profiles.length,
              separatorBuilder: (_, _) => const SizedBox(height: Spacing.sm),
              itemBuilder: (context, i) {
                final profile = _profiles[i];
                return Appear(
                  key: ValueKey(profile.id),
                  delay: Motion.stagger * i,
                  child: Container(
                    padding: const EdgeInsets.all(Spacing.md),
                    decoration: ShapeDecoration(
                      color: c.card,
                      shape: RoundedSuperellipseBorder(borderRadius: BorderRadius.circular(Radii.lg)),
                    ),
                    child: Row(
                      spacing: Spacing.md,
                      children: [
                        const KidAvatar(size: 56),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: 2,
                            children: [
                              Text(profile.name, style: AppType.lgMedium.copyWith(color: c.foreground)),
                              Text(
                                'Ages ${profile.ageRange.label}',
                                style: AppType.sm.copyWith(color: c.foregroundMuted),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          GlassButton('Parental Controls', onPressed: () => AppNav.push(context, const ParentalControlScreen())),
          PrimaryButton('Add Profile', onPressed: _create),
        ],
      ),
    );
  }
}
