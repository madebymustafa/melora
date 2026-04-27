import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/nav.dart';
import '../../app/routes.dart';
import '../../core/models.dart';
import '../../core/services.dart';
import '../../design/components.dart';
import '../../design/controls.dart';
import '../../design/kit_icon.dart';
import '../../design/motion.dart';
import '../../design/theme.dart';
import '../goals/listening_goals_screen.dart';
import '../kids/kids_mode_screen.dart';
import '../profile/leaderboards_screen.dart';
import '../profile/profile_reviews_screen.dart';
import '../profile/profile_screen.dart';
import 'account_components.dart';
import 'account_detail_screen.dart';
import 'feedback_screen.dart';
import 'notification_settings_screen.dart';
import 'preferences_screen.dart';

/// Account tab root: profile header, premium banner and grouped navigation rows.
class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  /// Premium banner gradient (P3): magenta in dark mode, soft pink in light mode.
  static Color _pinkTop(AppColors c) => c.isDark ? p3(0.78, 0.1, 0.42) : p3(0.97, 0.66, 0.84);
  static Color _pinkBottom(AppColors c) => c.isDark ? p3(0.72, 0.08, 0.4) : p3(0.96, 0.55, 0.77);

  Future<void> _confirmSignOut(BuildContext context) async {
    final confirmed = await showAppActionSheet<bool>(
      context,
      title: 'Sign out of your account?',
      actions: const [AppAlertAction('Sign Out', value: true, destructive: true)],
    );
    if (confirmed != true || !context.mounted) return;
    HapticFeedback.heavyImpact();
    showToast(context, 'Signed out');
  }

  void _openFeedback(BuildContext context) =>
      showAppSheet(context, expand: true, builder: (_) => const FeedbackScreen());

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Account'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: Spacing.md),
            child: Center(
              child: PremiumBadge(title: 'Get 35%', onPressed: () => Routes.gift(context)),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(Spacing.md, Spacing.sm, Spacing.md, Spacing.sm + AppNav.bottomInset(context)),
        child: Column(
          children: [
            AccountCard(
              padding: const EdgeInsets.all(Spacing.md),
              child: Column(
                children: [
                  Appear(child: _header(context)),
                  const SizedBox(height: Spacing.lg),
                  Appear(delay: Motion.stagger, child: _premiumBanner(context)),
                  const SizedBox(height: Spacing.lg),
                  Appear(delay: Motion.stagger * 2, child: _group1(context)),
                  const SizedBox(height: Spacing.xxs),
                  Appear(delay: Motion.stagger * 3, child: _group2(context)),
                ],
              ),
            ),
            const SizedBox(height: Spacing.md),
            Appear(
              delay: Motion.stagger * 4,
              child: Pressable(
                onTap: () => _confirmSignOut(context),
                child: Opacity(
                  opacity: 0.45,
                  child: SizedBox(
                    height: 40,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: Spacing.lg),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          KitIcon('lucide-log-out', size: 14, color: c.foreground),
                          const SizedBox(width: Spacing.xs),
                          Text('Log out', style: AppType.smMedium.copyWith(color: c.foreground)),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // MARK: Header

  Widget _header(BuildContext context) {
    final c = context.colors;
    final user = AppServices.repo.user;
    return Semantics(
      container: true,
      child: Column(
        children: [
          Avatar(image: user?.avatarImage, symbol: user?.avatarSymbol ?? 'person.fill', size: 44),
          const SizedBox(height: Spacing.xs),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(user?.name ?? 'Guest', style: AppType.lgMedium.copyWith(color: c.foreground)),
              const SizedBox(width: Spacing.xxs),
              const VerifiedBadge(),
            ],
          ),
          const SizedBox(height: Spacing.xxs),
          Text('Dostoevsky for depth, Gogol for grin.', style: AppType.xs.copyWith(color: c.fg(0.9))),
        ],
      ),
    );
  }

  // MARK: Premium banner

  Widget _premiumBanner(BuildContext context) {
    final c = context.colors;
    final repo = AppServices.repo;
    final isPremium = repo.user?.isPremium == true;
    final covers = [
      for (final id in ['book-ikigai', 'book-dune', 'book-the-lord-of-the-rings', 'book-1984']) ?repo.book(id),
    ];
    return ClipRSuperellipse(
      borderRadius: BorderRadius.circular(Radii.md),
      child: SizedBox(
        height: 142,
        width: double.infinity,
        child: Stack(
          children: [
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [_pinkTop(c), _pinkBottom(c)],
                  ),
                ),
              ),
            ),
            _coverGrid(covers),
            // Frosted lower band (from y = 74): a blurred copy of the covers under a light wash.
            Positioned(
              left: 0,
              right: 0,
              top: 74,
              bottom: 0,
              child: ClipRect(
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned.fill(child: ColoredBox(color: _pinkBottom(c))),
                    Positioned(
                      left: 0,
                      right: 0,
                      top: -74,
                      height: 142,
                      child: ImageFiltered(
                        imageFilter: ImageFilter.blur(sigmaX: 4.5, sigmaY: 4.5),
                        child: Stack(children: [_coverGrid(covers)]),
                      ),
                    ),
                    Positioned.fill(child: ColoredBox(color: Colors.white.withValues(alpha: 0.1))),
                  ],
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              top: 74,
              child: Container(height: 0.5, color: Colors.white.withValues(alpha: 0.5)),
            ),
            Positioned(
              left: Spacing.md,
              top: Spacing.md,
              right: Spacing.md,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isPremium ? 'Premium Active' : 'Get Premium Access',
                    style: AppType.base.copyWith(color: c.foreground),
                  ),
                  const SizedBox(height: Spacing.xxs),
                  Text(
                    isPremium ? 'Thanks for supporting us.' : 'Listen without limits, anytime.',
                    style: AppType.xs.copyWith(color: c.fg(0.7)),
                  ),
                ],
              ),
            ),
            Positioned(
              left: Spacing.md,
              top: 92,
              child: Pressable(
                onTap: () => Routes.premium(context),
                child: Container(
                  height: 34,
                  padding: const EdgeInsets.symmetric(horizontal: Spacing.md),
                  decoration: ShapeDecoration(shape: const StadiumBorder(), color: c.primary),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      KitIcon(isPremium ? 'lucide-settings' : 'lucide-lock-open', size: 14, color: c.primaryForeground),
                      const SizedBox(width: Spacing.xs),
                      Text(
                        isPremium ? 'Manage' : 'Unlock',
                        style: AppType.smMedium.copyWith(color: c.primaryForeground),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Four covers in two rows, tilted -30 degrees and peeking in from the top right.
  Widget _coverGrid(List<Book> covers) {
    const widths = [54.0, 60.0, 54.0, 60.0];
    const gridWidth = 123.6, gridHeight = 72.0 * 2 + 8;
    Widget cover(int i) => i < covers.length
        ? ClipRSuperellipse(
            borderRadius: BorderRadius.circular(3.6),
            child: KitImage(covers[i].coverImage, width: widths[i], height: 72),
          )
        : const SizedBox.shrink();
    return Positioned(
      left: 306 - gridWidth / 2,
      top: 67 - gridHeight / 2,
      width: gridWidth,
      height: gridHeight,
      child: Transform.rotate(
        angle: -30 * math.pi / 180,
        child: Column(
          children: [
            for (var row = 0; row < 2; row++) ...[
              if (row > 0) const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [cover(row * 2), const SizedBox(width: 4.8), cover(row * 2 + 1)],
              ),
            ],
          ],
        ),
      ),
    );
  }

  // MARK: Row groups

  Widget _group1(BuildContext context) {
    void push(Widget page) => AppNav.push(context, page);
    return Column(
      spacing: Spacing.xxs,
      children: [
        AccountRow(icon: 'user-round', title: 'Profile', onTap: () => push(const ProfileScreen())),
        AccountRow(icon: 'settings', title: 'Account', onTap: () => push(const AccountDetailScreen())),
        AccountRow(icon: 'goal', title: 'Listening Goals', onTap: () => push(const ListeningGoalsScreen())),
        AccountRow(icon: 'trophy', title: 'Leaderboards', onTap: () => push(const LeaderboardsScreen())),
        AccountRow(icon: 'star', title: 'My Reviews', onTap: () => push(const ProfileReviewsScreen())),
        AccountRow(icon: 'baby', title: 'Kids Mode', onTap: () => push(const KidsModeScreen())),
        AccountRow(icon: 'mail', title: 'Messages', badge: 3, onTap: () => Routes.messages(context)),
        AccountRow(icon: 'settings-2', title: 'Preferences', onTap: () => push(const PreferencesScreen())),
        AccountRow(icon: 'bell-ring', title: 'Notifications', onTap: () => push(const NotificationSettingsScreen())),
      ],
    );
  }

  Widget _group2(BuildContext context) {
    return Column(
      spacing: Spacing.xxs,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 36, top: Spacing.sm, bottom: Spacing.sm),
          child: Container(height: 0.5, color: context.colors.border),
        ),
        AccountRow(icon: 'shield', title: 'Privacy', onTap: () => showToast(context, 'Privacy Policy')),
        AccountRow(icon: 'life-buoy', title: 'Support', onTap: () => showToast(context, 'Support is available 24/7')),
        AccountRow(
          icon: 'message-square-quote',
          title: 'Send Feedback',
          showsChevron: false,
          onTap: () => _openFeedback(context),
        ),
        AccountRow(icon: 'scroll-text', title: 'Terms of Use', onTap: () => showToast(context, 'Terms of Use')),
      ],
    );
  }
}
