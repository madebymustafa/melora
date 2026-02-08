import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../core/services.dart';

/// Web demo shell: shows the app inside a phone frame with iPhone / Android and
/// light / dark switches. Enabled with `--dart-define=DEMO=true`; see README.
class DemoFrame extends StatelessWidget {
  const DemoFrame({super.key, required this.child});
  final Widget child;

  /// Styling platform used by the app while the demo runs.
  static final platform = ValueNotifier<TargetPlatform>(TargetPlatform.iOS);

  @override
  Widget build(BuildContext context) {
    return MediaQuery.fromView(
      view: View.of(context),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: ListenableBuilder(
          listenable: Listenable.merge([platform, AppServices.settings]),
          builder: (context, _) => _DemoPage(child: child),
        ),
      ),
    );
  }
}

/// Lets a mouse drag scroll lists the way a finger does.
class DemoScrollBehavior extends MaterialScrollBehavior {
  const DemoScrollBehavior();
  @override
  Set<PointerDeviceKind> get dragDevices => PointerDeviceKind.values.toSet();
}

class _Device {
  const _Device(this.size, this.top, this.bottom, this.radius, this.bezel);
  final Size size;
  final double top, bottom, radius, bezel;
}

const _iPhone = _Device(Size(393, 852), 59, 34, 55, 12);
const _pixel = _Device(Size(412, 915), 40, 24, 38, 10);

class _DemoPage extends StatelessWidget {
  const _DemoPage({required this.child});
  final Widget child;

  bool get _isIOS => DemoFrame.platform.value == TargetPlatform.iOS;

  @override
  Widget build(BuildContext context) {
    final host = MediaQuery.of(context);
    final device = _isIOS ? _iPhone : _pixel;
    final settings = AppServices.settings;
    final dark = switch (settings.themeMode) {
      ThemeMode.dark => true,
      ThemeMode.light => false,
      ThemeMode.system => host.platformBrightness == Brightness.dark,
    };
    final outer = Size(device.size.width + device.bezel * 2, device.size.height + device.bezel * 2);

    final screen = MediaQuery(
      data: host.copyWith(
        size: device.size,
        padding: EdgeInsets.only(top: device.top, bottom: device.bottom),
        viewPadding: EdgeInsets.only(top: device.top, bottom: device.bottom),
        viewInsets: EdgeInsets.zero,
      ),
      child: Stack(
        children: [
          Positioned.fill(child: child),
          Positioned(left: 0, right: 0, top: 0, height: device.top, child: IgnorePointer(child: _StatusBar(ios: _isIOS, dark: dark, height: device.top))),
          Positioned(
            left: 0,
            right: 0,
            bottom: 8,
            child: IgnorePointer(
              child: Center(
                child: Container(
                  width: _isIOS ? 140 : 108,
                  height: 5,
                  decoration: BoxDecoration(
                    color: (dark ? Colors.white : Colors.black).withValues(alpha: 0.85),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );

    final phone = Container(
      width: outer.width,
      height: outer.height,
      padding: EdgeInsets.all(device.bezel),
      decoration: BoxDecoration(
        color: const Color(0xFF0B0B0D),
        borderRadius: BorderRadius.circular(device.radius + device.bezel),
        border: Border.all(color: const Color(0xFF3A3A40), width: 2),
        boxShadow: const [BoxShadow(color: Color(0x80000000), blurRadius: 60, offset: Offset(0, 30))],
      ),
      child: ClipRRect(borderRadius: BorderRadius.circular(device.radius), child: screen),
    );

    return ColoredBox(
      color: const Color(0xFF16161A),
      child: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 24, 16, 12),
                child: Center(child: FittedBox(child: phone)),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 20),
              child: Wrap(
                spacing: 12,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: [
                  _Toggle(
                    labels: const ['iPhone', 'Android'],
                    selected: _isIOS ? 0 : 1,
                    onSelect: (i) => DemoFrame.platform.value = i == 0 ? TargetPlatform.iOS : TargetPlatform.android,
                  ),
                  _Toggle(
                    labels: const ['Dark', 'Light'],
                    selected: dark ? 0 : 1,
                    onSelect: (i) => settings.appearance = i == 0 ? 'dark' : 'light',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusBar extends StatelessWidget {
  const _StatusBar({required this.ios, required this.dark, required this.height});
  final bool ios, dark;
  final double height;

  @override
  Widget build(BuildContext context) {
    final color = dark ? Colors.white : Colors.black;
    final style = TextStyle(color: color, fontSize: ios ? 17 : 14, fontWeight: FontWeight.w600, decoration: TextDecoration.none);
    final icons = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.signal_cellular_alt_rounded, size: 17, color: color),
        const SizedBox(width: 5),
        Icon(Icons.wifi_rounded, size: 17, color: color),
        const SizedBox(width: 5),
        Icon(ios ? Icons.battery_full_rounded : Icons.battery_full, size: 19, color: color),
      ],
    );
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: ios ? 34 : 22),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Align(alignment: Alignment.centerLeft, child: Text('9:41', style: style)),
          // Dynamic Island / punch-hole camera.
          ios
              ? Container(width: 124, height: 36, decoration: BoxDecoration(color: Colors.black, borderRadius: BorderRadius.circular(20)))
              : Container(width: 14, height: 14, decoration: const BoxDecoration(color: Colors.black, shape: BoxShape.circle)),
          Align(alignment: Alignment.centerRight, child: icons),
        ],
      ),
    );
  }
}

class _Toggle extends StatelessWidget {
  const _Toggle({required this.labels, required this.selected, required this.onSelect});
  final List<String> labels;
  final int selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: const Color(0xFF26262C), borderRadius: BorderRadius.circular(22)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < labels.length; i++)
            GestureDetector(
              onTap: () => onSelect(i),
              child: MouseRegion(
                cursor: SystemMouseCursors.click,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
                  decoration: BoxDecoration(
                    color: i == selected ? Colors.white : Colors.transparent,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Text(
                    labels[i],
                    style: TextStyle(
                      color: i == selected ? Colors.black : Colors.white70,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      decoration: TextDecoration.none,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
