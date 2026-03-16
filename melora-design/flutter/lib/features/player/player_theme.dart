import 'package:flutter/material.dart';

import '../../design/theme.dart';

/// The player always sits on a dark, cover-tinted backdrop, so it and the
/// sheets it opens use the dark theme regardless of the app appearance.
final ThemeData playerDarkTheme = buildTheme(Brightness.dark);

/// Wraps [child] in the dark player theme.
class PlayerDark extends StatelessWidget {
  const PlayerDark({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => Theme(data: playerDarkTheme, child: child);
}
