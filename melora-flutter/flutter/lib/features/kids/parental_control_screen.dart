import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/nav.dart';
import '../../design/controls.dart';
import '../../design/motion.dart';
import '../../design/theme.dart';

/// Parental controls: set a four-digit PIN and a daily listening limit.
class ParentalControlScreen extends StatefulWidget {
  const ParentalControlScreen({super.key});

  @override
  State<ParentalControlScreen> createState() => _ParentalControlScreenState();
}

class _ParentalControlScreenState extends State<ParentalControlScreen> {
  final _pin = TextEditingController();
  final _pinFocus = FocusNode();
  double _minutes = 20;

  @override
  void dispose() {
    _pin.dispose();
    _pinFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final pin = _pin.text;
    return Scaffold(
      appBar: AppBar(title: const Text('Parental Controls')),
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(Spacing.md, Spacing.md, Spacing.md, Spacing.md + AppNav.bottomInset(context)),
        child: Column(
          spacing: Spacing.lg,
          children: [
            Column(
              spacing: Spacing.md,
              children: [
                Text('Set PIN', style: AppType.sm.copyWith(color: c.fg(0.7))),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: _pinFocus.requestFocus,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        spacing: Spacing.sm,
                        children: [
                          for (var i = 0; i < 4; i++)
                            Container(
                              width: 48,
                              height: 48,
                              alignment: Alignment.center,
                              decoration: ShapeDecoration(
                                color: c.cardInner,
                                shape: RoundedSuperellipseBorder(borderRadius: BorderRadius.circular(Radii.md)),
                              ),
                              child: Text(
                                i < pin.length ? pin[i] : '',
                                style: AppType.lgMedium.copyWith(color: c.foreground),
                              ),
                            ),
                        ],
                      ),
                      Positioned.fill(
                        child: Opacity(
                          opacity: 0.02,
                          child: TextField(
                            controller: _pin,
                            focusNode: _pinFocus,
                            keyboardType: TextInputType.number,
                            showCursor: false,
                            enableInteractiveSelection: false,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(4),
                            ],
                            onChanged: (_) => setState(() {}),
                            decoration: const InputDecoration.collapsed(hintText: ''),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            Container(height: 0.5, color: c.border),
            Column(
              spacing: Spacing.xs,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text('Minutes per Day', style: AppType.sm.copyWith(color: c.fg(0.9))),
                    ),
                    Text('${_minutes.round()}min', style: AppType.sm.copyWith(color: c.fg(0.9))),
                  ],
                ),
                AppSlider(
                  value: _minutes,
                  min: 5,
                  max: 180,
                  divisions: 35,
                  onChanged: (v) {
                    if (v.round() != _minutes.round()) HapticFeedback.selectionClick();
                    setState(() => _minutes = v);
                  },
                ),
                const Row(
                  children: [
                    Text('\u{1F40C}', style: TextStyle(fontSize: 14)),
                    Spacer(),
                    Text('\u{1F9E0}', style: TextStyle(fontSize: 14)),
                  ],
                ),
              ],
            ),
            Column(
              spacing: Spacing.sm,
              children: [
                Pressable(
                  onTap: () => Navigator.of(context).maybePop(),
                  child: Container(
                    height: 48,
                    width: double.infinity,
                    alignment: Alignment.center,
                    decoration: ShapeDecoration(shape: const StadiumBorder(), color: c.primary),
                    child: Text('Done', style: AppType.smMedium.copyWith(color: c.primaryForeground)),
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
    );
  }
}
