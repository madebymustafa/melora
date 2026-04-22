import 'package:flutter/material.dart';

import '../core/services.dart';

/// Navigation helpers.
///
/// Every tab has its own `Navigator`, so `AppNav.push` keeps the tab bar and
/// mini player visible. Full-height screens (chats, flows) pass
/// `hideBars: true` to cover them, and `present` shows a full-screen modal
/// (player, paywall, Wrapped) that slides up from the bottom.
class AppNav {
  static Future<T?> push<T>(BuildContext context, Widget page, {bool hideBars = false}) =>
      Navigator.of(context, rootNavigator: hideBars).push<T>(MaterialPageRoute(builder: (_) => page));

  static Future<T?> present<T>(BuildContext context, Widget page) => Navigator.of(
    context,
    rootNavigator: true,
  ).push<T>(MaterialPageRoute(builder: (_) => page, fullscreenDialog: true));

  /// Replaces the current screen (e.g. step flows).
  static Future<T?> replace<T>(BuildContext context, Widget page) =>
      Navigator.of(context).pushReplacement<T, void>(MaterialPageRoute(builder: (_) => page));

  static void pop<T>(BuildContext context, [T? result]) => Navigator.of(context).maybePop<T>(result);

  /// Bottom space scrolling content should leave for the floating tab bar
  /// and mini player (0 outside the main tabs).
  static double bottomInset(BuildContext context) => BottomBarsInset.of(context);
}

/// Provides the height covered by the floating bottom bars.
class BottomBarsInset extends InheritedWidget {
  const BottomBarsInset({super.key, required this.height, required super.child});
  final double height;

  static double of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<BottomBarsInset>()?.height ?? MediaQuery.paddingOf(context).bottom;

  @override
  bool updateShouldNotify(BottomBarsInset old) => old.height != height;
}

/// Hides the mini player while [child] is on screen (for screens pushed
/// inside a tab that need the full height).
class HidesMiniPlayer extends StatefulWidget {
  const HidesMiniPlayer({super.key, required this.child});
  final Widget child;
  @override
  State<HidesMiniPlayer> createState() => _HidesMiniPlayerState();
}

class _HidesMiniPlayerState extends State<HidesMiniPlayer> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => AppServices.player.suppressMiniPlayer());
  }

  @override
  void dispose() {
    AppServices.player.releaseMiniPlayer();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
