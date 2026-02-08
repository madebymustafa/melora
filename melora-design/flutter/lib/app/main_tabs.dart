import 'dart:ui';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../core/services.dart';
import '../design/kit_icon.dart';
import '../design/theme.dart';
import '../features/account/account_screen.dart';
import '../features/bookshelf/bookshelf_screen.dart';
import '../features/explore/explore_screen.dart';
import '../features/feed/feed_screen.dart';
import '../features/home/home_screen.dart';
import '../features/player/mini_player.dart';
import 'nav.dart';
import 'routes.dart';

enum AppTab {
  home('Home', 'icon-home', 'icon-home-fill'),
  feed('Feed', 'icon-feed', 'icon-feed'),
  explore('Explore', 'icon-explore', 'icon-explore'),
  bookshelf('Bookshelf', 'icon-bookshelf', 'icon-bookshelf'),
  account('Account', 'icon-account', 'icon-account');

  const AppTab(this.title, this.icon, this.selectedIcon);
  final String title;
  final String icon;
  final String selectedIcon;

  Widget get root => switch (this) {
    AppTab.home => const HomeScreen(),
    AppTab.feed => const FeedScreen(),
    AppTab.explore => const ExploreScreen(),
    AppTab.bookshelf => const BookshelfScreen(),
    AppTab.account => const AccountScreen(),
  };
}

/// Main navigation: one navigator (back stack) per tab, the platform tab bar
/// (Cupertino on iOS, Material 3 navigation bar on Android) on frosted glass,
/// and the floating mini player above it.
class MainTabs extends StatefulWidget {
  const MainTabs({super.key, this.initialTab = AppTab.home});
  final AppTab initialTab;

  @override
  State<MainTabs> createState() => _MainTabsState();
}

/// Switches the visible tab from anywhere: `MainTabs.select(AppTab.explore)`.
/// Returns false when the main tabs aren't on screen (e.g. in the screen gallery).
extension MainTabsSelect on MainTabs {
  static bool select(AppTab tab) {
    final state = _MainTabsState._current;
    if (state == null || !state.mounted) return false;
    state._select(tab);
    return true;
  }
}

class _MainTabsState extends State<MainTabs> {
  static _MainTabsState? _current;

  late AppTab _tab = widget.initialTab;
  final _keys = {for (final t in AppTab.values) t: GlobalKey<NavigatorState>()};
  final _visited = <AppTab>{};

  @override
  void initState() {
    super.initState();
    _current = this;
    _visited.add(_tab);
    _restoreLastBook();
  }

  /// Shows the most recently listened book in the mini player (mock).
  void _restoreLastBook() {
    final player = AppServices.player;
    final repo = AppServices.repo;
    if (player.book != null) return;
    final ids = (repo.user?.progress.keys.toList() ?? [])..sort();
    final book = ids.isEmpty ? null : repo.book(ids.first);
    if (book != null) player.prepare(book);
  }

  @override
  void dispose() {
    if (_current == this) _current = null;
    super.dispose();
  }

  void _select(AppTab tab) {
    if (tab == _tab) {
      _keys[tab]!.currentState?.popUntil((r) => r.isFirst);
      return;
    }
    setState(() {
      _tab = tab;
      _visited.add(tab);
    });
  }

  @override
  Widget build(BuildContext context) {
    final player = AppServices.player;
    final media = MediaQuery.of(context);
    final cupertino = context.isCupertino;
    final barHeight = (cupertino ? 50.0 : 80.0) + media.padding.bottom;

    return ListenableBuilder(
      listenable: player,
      builder: (context, _) {
        final showMini = player.book != null && !player.isMiniPlayerSuppressed;
        final inset = barHeight + (showMini ? 60 + 16.0 : Spacing.md);
        return NavigatorPopHandler(
          onPopWithResult: (_) => _keys[_tab]!.currentState?.maybePop(),
          child: Scaffold(
            backgroundColor: context.colors.background,
            body: Stack(
              children: [
                BottomBarsInset(
                  height: inset,
                  child: IndexedStack(
                    index: _tab.index,
                    children: [
                      for (final t in AppTab.values)
                        _visited.contains(t)
                            ? HeroControllerScope(
                                controller: MaterialApp.createMaterialHeroController(),
                                child: Navigator(
                                  key: _keys[t],
                                  onGenerateRoute: (_) => MaterialPageRoute(builder: (_) => t.root),
                                ),
                              )
                            : const SizedBox.shrink(),
                    ],
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 260),
                        transitionBuilder: (child, a) => FadeTransition(
                          opacity: a,
                          child: SlideTransition(
                            position: Tween(begin: const Offset(0, 0.4), end: Offset.zero).animate(a),
                            child: child,
                          ),
                        ),
                        child: showMini
                            ? Padding(
                                key: const ValueKey('mini'),
                                padding: const EdgeInsets.fromLTRB(Spacing.sm, 0, Spacing.sm, Spacing.xs),
                                child: MiniPlayer(onOpen: () => Routes.player(context)),
                              )
                            : const SizedBox.shrink(key: ValueKey('none')),
                      ),
                      _TabBar(tab: _tab, onSelect: _select),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _TabBar extends StatelessWidget {
  const _TabBar({required this.tab, required this.onSelect});
  final AppTab tab;
  final ValueChanged<AppTab> onSelect;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final Widget bar;
    if (context.isCupertino) {
      bar = CupertinoTabBar(
        currentIndex: tab.index,
        onTap: (i) => onSelect(AppTab.values[i]),
        backgroundColor: c.background.withValues(alpha: c.isDark ? 0.72 : 0.8),
        activeColor: c.foreground,
        inactiveColor: c.fg(0.45),
        border: Border(top: BorderSide(color: c.border, width: 0.5)),
        items: [
          for (final t in AppTab.values)
            BottomNavigationBarItem(
              icon: KitIcon(t.icon, size: 24, color: c.fg(0.45)),
              activeIcon: KitIcon(t.selectedIcon, size: 24, color: c.foreground),
              label: t.title,
            ),
        ],
      );
      return bar;
    }
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: c.background.withValues(alpha: c.isDark ? 0.75 : 0.82),
            border: Border(top: BorderSide(color: c.border, width: 0.5)),
          ),
          child: NavigationBar(
            selectedIndex: tab.index,
            onDestinationSelected: (i) => onSelect(AppTab.values[i]),
            destinations: [
              for (final t in AppTab.values)
                NavigationDestination(
                  icon: KitIcon(t.icon, size: 24, color: c.fg(0.6)),
                  selectedIcon: KitIcon(t.selectedIcon, size: 24, color: c.foreground),
                  label: t.title,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
