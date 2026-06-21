import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app/app_flow.dart';
import 'app/demo_frame.dart';
import 'app/dev_menu.dart';
import 'core/services.dart';
import 'design/theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppServices.init();
  final launch = await LaunchArguments.read();
  if (launch.theme != null) AppServices.settings.appearance = launch.theme!;
  final app = AudiobookApp(launch: launch);
  // `--dart-define=DEMO=true` shows the app inside a device frame (web demo).
  runApp(kDemo ? DemoFrame(child: app) : app);
}

const kDemo = bool.fromEnvironment('DEMO');

class AudiobookApp extends StatelessWidget {
  const AudiobookApp({super.key, this.launch = const LaunchArguments()});
  final LaunchArguments launch;

  @override
  Widget build(BuildContext context) {
    final settings = AppServices.settings;
    return ListenableBuilder(
      listenable: Listenable.merge([settings, DemoFrame.platform]),
      builder: (context, _) => MaterialApp(
        title: 'Audiobook',
        debugShowCheckedModeBanner: false,
        theme: _demo(buildTheme(Brightness.light)),
        darkTheme: _demo(buildTheme(Brightness.dark)),
        scrollBehavior: kDemo ? const DemoScrollBehavior() : null,
        themeMode: settings.themeMode,
        builder: (context, child) {
          final mq = MediaQuery.of(context);
          return MediaQuery(
            // System text size × the in-app text size preference.
            data: mq.copyWith(
              textScaler: TextScaler.linear((mq.textScaler.scale(14) / 14 * settings.textScale).clamp(0.8, 1.8)),
            ),
            child: child!,
          );
        },
        home: kDebugMode && (launch.gallery || launch.screen != null)
            ? DevMenu(initialScreen: launch.screen)
            : const AppFlow(),
      ),
    );
  }
}

/// In the web demo the iPhone / Android switch picks the styling platform.
ThemeData _demo(ThemeData theme) => kDemo ? theme.copyWith(platform: DemoFrame.platform.value) : theme;

/// Debug launch options: open the screen gallery, one screen, or force a theme.
///
/// - Android: `adb shell am start -n com.example.audiobook/.MainActivity --es screen home --es theme dark`
/// - iOS Simulator: `xcrun simctl launch <device> com.example.audiobook -screen home -theme dark`
/// - Any platform: `flutter run --dart-define=SCREEN=home --dart-define=THEME=dark`
class LaunchArguments {
  const LaunchArguments({this.screen, this.gallery = false, this.theme});
  final String? screen;
  final bool gallery;
  final String? theme;

  static const _channel = MethodChannel('audiobook/launch');

  static Future<LaunchArguments> read() async {
    String? screen = const String.fromEnvironment('SCREEN');
    String? theme = const String.fromEnvironment('THEME');
    var gallery = const bool.fromEnvironment('GALLERY');
    try {
      final args = await _channel.invokeMapMethod<String, Object?>('arguments');
      if (args != null) {
        screen = (args['screen'] as String?) ?? screen;
        theme = (args['theme'] as String?) ?? theme;
        gallery = gallery || args['gallery'] == true;
      }
    } catch (_) {
      // Not available (tests, other platforms).
    }
    return LaunchArguments(
      screen: (screen?.isEmpty ?? true) ? null : screen,
      gallery: gallery,
      theme: (theme?.isEmpty ?? true) ? null : theme,
    );
  }
}
