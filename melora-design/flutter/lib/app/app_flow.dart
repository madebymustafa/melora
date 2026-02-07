import 'package:flutter/material.dart';

import '../core/services.dart';
import '../features/auth/auth_flow_screen.dart';
import '../features/onboarding/splash_screen.dart';
import '../features/onboarding/walkthrough_screen.dart';
import '../features/personalization/personalization_flow_screen.dart';
import 'main_tabs.dart';

enum _Stage { splash, walkthrough, auth, personalization, main }

/// Top-level flow: splash → walkthrough → sign in → personalization → main tabs.
///
/// Walkthrough, sign-in and personalization are shown until completed once
/// (stored in `AppSettings`). Clear the app's data to see them again.
class AppFlow extends StatefulWidget {
  const AppFlow({super.key});

  @override
  State<AppFlow> createState() => _AppFlowState();
}

class _AppFlowState extends State<AppFlow> {
  _Stage _stage = _Stage.splash;
  final _settings = AppServices.settings;

  _Stage _next(_Stage after) {
    for (final s in _Stage.values.skip(after.index + 1)) {
      switch (s) {
        case _Stage.walkthrough when !_settings.hasSeenWalkthrough:
        case _Stage.auth when !_settings.isSignedIn:
        case _Stage.personalization when !_settings.hasPersonalized:
        case _Stage.main:
          return s;
        default:
          continue;
      }
    }
    return _Stage.main;
  }

  void _go(_Stage s) => setState(() => _stage = s);

  @override
  Widget build(BuildContext context) {
    final Widget child = switch (_stage) {
      _Stage.splash => SplashScreen(onFinish: () => _go(_next(_Stage.splash))),
      _Stage.walkthrough => WalkthroughScreen(
        onFinish: () {
          _settings.hasSeenWalkthrough = true;
          _go(_next(_Stage.walkthrough));
        },
      ),
      _Stage.auth => AuthFlowScreen(
        onFinish: () {
          _settings.isSignedIn = true;
          _go(_next(_Stage.auth));
        },
      ),
      _Stage.personalization => PersonalizationFlowScreen(
        onFinish: () {
          _settings.hasPersonalized = true;
          _go(_Stage.main);
        },
      ),
      _Stage.main => const MainTabs(),
    };
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 500),
      switchInCurve: Curves.easeInOut,
      switchOutCurve: Curves.easeInOut,
      transitionBuilder: (child, a) => FadeTransition(
        opacity: a,
        child: ScaleTransition(scale: Tween(begin: 0.98, end: 1.0).animate(a), child: child),
      ),
      child: KeyedSubtree(key: ValueKey(_stage), child: child),
    );
  }
}
