import 'package:flutter/material.dart';

import '../../design/components.dart';

/// A child profile created in Kids Mode (local only).
class KidProfile {
  KidProfile({required this.name, required this.ageRange}) : id = '${DateTime.now().microsecondsSinceEpoch}';
  final String id;
  final String name;
  final KidAgeRange ageRange;
}

enum KidAgeRange {
  toddler('3–5'),
  kid('6–8'),
  preteen('9–12');

  const KidAgeRange(this.label);
  final String label;
}

/// Round kid avatar (the kit's 3D ghost picture).
class KidAvatar extends StatelessWidget {
  const KidAvatar({super.key, this.size = 64});
  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: KitImage('kid-avatar-ghost', width: size, height: size, fit: BoxFit.contain),
  );
}
