import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../design/components.dart';
import '../../design/kit_icon.dart';
import '../../design/motion.dart';
import '../../design/theme.dart';
import 'purchase_success_screen.dart';

/// Subscription options shown on the Get Premium screen. Mock data only.
enum PremiumPlan {
  yearly('Yearly', ['Share with friends & family'], r'$29.99 / year', r'$59.99 / year'),
  monthly('Monthly', ['Individual plan only'], r'$4.99 / month', null),
  lifetime('Lifetime', ['One-time payment', 'Share with friends & family', 'Pay once, use forever'], r'$199', null);

  const PremiumPlan(this.title, this.details, this.price, this.originalPrice);
  final String title;
  final List<String> details;
  final String price;
  final String? originalPrice;
}

/// The design shows this screen on a fixed dark surface in both appearances.
class PremiumPalette {
  static const background = Color(0xFF0C0C0C);
  static const page = Color(0xFF121316);
  static const elevated = Color(0xFF1C1D20);
  static const border = Color(0xFF373942);
  static const muted = Color(0xFF26292D);
  static const primary = Color(0xFFF3F3F3);
  static const text = Color(0xFFFAFAFA);
  static const discountFill = Color(0xFFFECDD3);
  static const discountText = Color(0xFFBE123C);
}

/// Plan picker. The pay button calls [onPurchase]; connect it to your
/// store's billing API in a real app. Without [onPurchase] it shows the
/// purchase confirmation; without [onClose] the close button pops the screen.
class GetPremiumScreen extends StatefulWidget {
  const GetPremiumScreen({super.key, this.onPurchase, this.onClose});
  final VoidCallback? onPurchase;
  final VoidCallback? onClose;

  @override
  State<GetPremiumScreen> createState() => _GetPremiumScreenState();
}

class _GetPremiumScreenState extends State<GetPremiumScreen> {
  PremiumPlan _selected = PremiumPlan.yearly;

  void _close() {
    final f = widget.onClose;
    f != null ? f() : Navigator.of(context).maybePop();
  }

  void _purchase() {
    HapticFeedback.mediumImpact();
    final f = widget.onPurchase;
    if (f != null) return f();
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (ctx) => PurchaseSuccessScreen(onStart: () => Navigator.of(ctx).maybePop())),
    );
  }

  void _select(PremiumPlan plan) {
    if (plan != _selected) HapticFeedback.selectionClick();
    setState(() => _selected = plan);
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: PremiumPalette.background,
        body: Stack(
          children: [
            SafeArea(
              bottom: false,
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(Spacing.md, 56, Spacing.md, 48 + Spacing.md * 2 + bottom),
                child: Column(
                  children: [
                    Appear(child: _header()),
                    const SizedBox(height: 28),
                    Appear(delay: const Duration(milliseconds: 50), scale: 0.8, child: _logo()),
                    const SizedBox(height: 28),
                    Appear(
                      delay: const Duration(milliseconds: 120),
                      child: SizedBox(
                        width: double.infinity,
                        child: Column(
                          children: [
                            Text(
                              'Choose the plan that fits you best',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                height: 26 / 18,
                                color: PremiumPalette.text.withValues(alpha: 0.9),
                              ),
                            ),
                            const SizedBox(height: Spacing.xs),
                            Text(
                              'Switch or cancel anytime, no commitment',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 14,
                                height: 20 / 14,
                                color: PremiumPalette.text.withValues(alpha: 0.7),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 28),
                    _plans(),
                  ],
                ),
              ),
            ),
            Positioned(
              left: Spacing.md,
              right: Spacing.md,
              bottom: Spacing.md,
              child: Appear(delay: const Duration(milliseconds: 500), scale: 0.96, offset: 30, child: _payButton()),
            ),
          ],
        ),
      ),
    );
  }

  Widget _header() => SizedBox(
    height: 40,
    child: Align(
      alignment: Alignment.centerRight,
      child: Pressable(
        onTap: _close,
        semanticLabel: 'Close',
        child: Container(
          width: 40,
          height: 40,
          decoration: const BoxDecoration(shape: BoxShape.circle, color: PremiumPalette.muted),
          child: const Center(child: KitIcon('xmark', size: 14, color: PremiumPalette.text)),
        ),
      ),
    ),
  );

  /// 100 pt glass logo disc (the bitmap includes its soft drop shadow, 24 pt on each side).
  Widget _logo() => const SizedBox(
    width: 100,
    height: 120,
    child: Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          top: 0,
          left: -24,
          width: 148,
          height: 148,
          child: KitImage('premium-logo', width: 148, height: 148, fit: BoxFit.fill),
        ),
      ],
    ),
  );

  Widget _plans() {
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.topCenter,
      children: [
        Column(
          children: [
            for (final (i, plan) in PremiumPlan.values.indexed) ...[
              if (i > 0) const SizedBox(height: Spacing.md),
              Appear(
                delay: Duration(milliseconds: 200) + Motion.stagger * i,
                child: _PlanCard(plan: plan, isSelected: plan == _selected, onTap: () => _select(plan)),
              ),
            ],
          ],
        ),
        Positioned(
          top: -12,
          child: Appear(delay: const Duration(milliseconds: 400), curve: Motion.pop, child: _discountTag()),
        ),
      ],
    );
  }

  Widget _discountTag() => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: const ShapeDecoration(shape: StadiumBorder(), color: PremiumPalette.discountFill),
    child: const Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        KitIcon('gift', size: 14, color: PremiumPalette.discountText),
        SizedBox(width: 4),
        Text(
          'For you 50% OFF',
          style: TextStyle(fontSize: 12, height: 16 / 12, color: PremiumPalette.discountText),
        ),
      ],
    ),
  );

  Widget _payButton() => Pressable(
    onTap: _purchase,
    child: Container(
      height: 48,
      width: double.infinity,
      decoration: const ShapeDecoration(shape: StadiumBorder(), color: PremiumPalette.primary),
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          KitIcon('apple.logo', size: 16, color: Colors.black),
          SizedBox(width: Spacing.xs),
          Text(
            'Pay',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.black),
          ),
        ],
      ),
    ),
  );
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({required this.plan, required this.isSelected, required this.onTap});
  final PremiumPlan plan;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = PremiumPalette.text;
    return Semantics(
      selected: isSelected,
      child: Pressable(
        onTap: onTap,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(20, Spacing.md, Spacing.md, Spacing.md),
          decoration: ShapeDecoration(
            color: PremiumPalette.elevated,
            shape: RoundedSuperellipseBorder(
              borderRadius: BorderRadius.circular(28),
              side: const BorderSide(color: PremiumPalette.border, width: 0.5),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      height: 24,
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          plan.title,
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: text),
                        ),
                      ),
                    ),
                    for (final line in plan.details) ...[
                      const SizedBox(height: Spacing.xs),
                      SizedBox(
                        height: 16,
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text(line, style: TextStyle(fontSize: 13, color: text.withValues(alpha: 0.8))),
                        ),
                      ),
                    ],
                    const SizedBox(height: Spacing.xs),
                    SizedBox(
                      height: 20,
                      child: Row(
                        children: [
                          Text(
                            plan.price,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: text.withValues(alpha: 0.9),
                            ),
                          ),
                          if (plan.originalPrice != null) ...[
                            const SizedBox(width: Spacing.xs),
                            Text(
                              plan.originalPrice!,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: text.withValues(alpha: 0.5),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: Spacing.md),
              _checkable(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _checkable() => AnimatedContainer(
    duration: Motion.springDuration,
    curve: Curves.easeOut,
    width: 24,
    height: 24,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: isSelected ? PremiumPalette.primary : PremiumPalette.page,
      border: Border.all(color: isSelected ? PremiumPalette.primary : PremiumPalette.border, width: 1),
    ),
    child: AnimatedScale(
      scale: isSelected ? 1 : 0.2,
      duration: Motion.springDuration,
      curve: Motion.spring,
      child: AnimatedOpacity(
        opacity: isSelected ? 1 : 0,
        duration: const Duration(milliseconds: 200),
        child: const Center(child: KitIcon('checkmark', size: 14, color: Colors.black)),
      ),
    ),
  );
}
