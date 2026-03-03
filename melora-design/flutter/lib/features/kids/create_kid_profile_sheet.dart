import 'package:flutter/material.dart';

import '../../design/kit_icon.dart';
import '../../design/kit_widgets.dart';
import '../../design/motion.dart';
import '../../design/theme.dart';
import '../account/account_components.dart';
import 'kids_components.dart';

/// Sheet to create a child profile: picture, name and age range.
/// Pops with the new [KidProfile].
class CreateKidProfileSheet extends StatefulWidget {
  const CreateKidProfileSheet({super.key});

  @override
  State<CreateKidProfileSheet> createState() => _CreateKidProfileSheetState();
}

class _CreateKidProfileSheetState extends State<CreateKidProfileSheet> {
  final _name = TextEditingController();
  KidAgeRange? _age;

  bool get _canCreate => _name.text.trim().isNotEmpty && _age != null;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final field = ShapeDecoration(
      color: c.cardInner,
      shape: RoundedSuperellipseBorder(borderRadius: BorderRadius.circular(Radii.md)),
    );
    return Material(
      color: c.elevated,
      child: Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(Spacing.md, 0, Spacing.md, Spacing.md),
          child: SafeArea(
            top: false,
            child: Column(
              spacing: Spacing.lg,
              children: [
                GoalSheetHeader(title: 'Create Profile', onClose: () => Navigator.of(context).maybePop()),
                Column(
                  spacing: Spacing.xs,
                  children: [
                    const KidAvatar(size: 64),
                    Text('Add Profile Picture', style: AppType.xs.copyWith(color: c.fg(0.7))),
                  ],
                ),
                Column(
                  spacing: Spacing.md,
                  children: [
                    Container(
                      height: 40,
                      padding: const EdgeInsets.symmetric(horizontal: Spacing.md),
                      alignment: Alignment.centerLeft,
                      decoration: field,
                      child: TextField(
                        controller: _name,
                        textInputAction: TextInputAction.done,
                        textCapitalization: TextCapitalization.words,
                        cursorColor: c.foreground,
                        style: AppType.sm.copyWith(color: c.foreground),
                        onChanged: (_) => setState(() {}),
                        decoration: InputDecoration.collapsed(
                          hintText: 'Name',
                          hintStyle: AppType.sm.copyWith(color: c.fg(0.7)),
                        ),
                      ),
                    ),
                    AccountMenuValue<KidAgeRange>(
                      value: _age,
                      options: KidAgeRange.values,
                      label: (v) => v.label,
                      onChanged: (v) => setState(() => _age = v),
                      child: Container(
                        height: 40,
                        padding: const EdgeInsets.symmetric(horizontal: Spacing.md),
                        decoration: field,
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                _age?.label ?? 'Age',
                                style: AppType.sm.copyWith(color: _age == null ? c.fg(0.7) : c.foreground),
                              ),
                            ),
                            KitIcon('lucide-chevron-down', size: 16, color: c.fg(0.7)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                Column(
                  spacing: Spacing.sm,
                  children: [
                    Pressable(
                      onTap: _canCreate
                          ? () => Navigator.of(context).pop(KidProfile(name: _name.text.trim(), ageRange: _age!))
                          : null,
                      child: AnimatedOpacity(
                        opacity: _canCreate ? 1 : 0.5,
                        duration: const Duration(milliseconds: 200),
                        child: Container(
                          height: 48,
                          width: double.infinity,
                          alignment: Alignment.center,
                          decoration: ShapeDecoration(shape: const StadiumBorder(), color: c.primary),
                          child: Text('Create Profile', style: AppType.smMedium.copyWith(color: c.primaryForeground)),
                        ),
                      ),
                    ),
                    Pressable(
                      onTap: () => Navigator.of(context).maybePop(),
                      child: SizedBox(
                        height: 40,
                        child: Center(
                          child: Text('Cancel', style: AppType.smMedium.copyWith(color: c.foreground)),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
