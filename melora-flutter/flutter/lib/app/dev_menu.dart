import 'package:flutter/material.dart';

import '../core/services.dart';
import '../design/controls.dart';
import '../design/theme.dart';
import '../features/account/account_detail_screen.dart';
import '../features/account/account_screen.dart';
import '../features/account/feedback_screen.dart';
import '../features/account/notification_settings_screen.dart';
import '../features/account/preferences_screen.dart';
import '../features/ai_chat/ask_author_screen.dart';
import '../features/ai_chat/meet_characters_screen.dart';
import '../features/auth/auth_flow_screen.dart';
import '../features/book_detail/book_detail_screen.dart';
import '../features/bookshelf/bookshelf_screen.dart';
import '../features/categories/categories_screen.dart';
import '../features/explore/explore_screen.dart';
import '../features/feed/feed_screen.dart';
import '../features/gift/gift_screen.dart';
import '../features/goals/listening_goals_screen.dart';
import '../features/home/home_screen.dart';
import '../features/kids/kids_mode_screen.dart';
import '../features/listen_together/listen_together_screen.dart';
import '../features/messages/messages_screen.dart';
import '../features/narrators/choose_narrator_screen.dart';
import '../features/notifications/notifications_screen.dart';
import '../features/offline/offline_screen.dart';
import '../features/onboarding/splash_screen.dart';
import '../features/onboarding/walkthrough_screen.dart';
import '../features/people/author_profile_screen.dart';
import '../features/people/narrator_profile_screen.dart';
import '../features/personalization/personalization_flow_screen.dart';
import '../features/player/player_screen.dart';
import '../features/player_extras/book_detail_menu_sheet.dart';
import '../features/player_extras/bookmarks_sheet.dart';
import '../features/player_extras/finished_listening_screen.dart';
import '../features/player_extras/share_book_sheet.dart';
import '../features/premium/get_premium_screen.dart';
import '../features/premium/purchase_success_screen.dart';
import '../features/profile/add_note_screen.dart';
import '../features/profile/badge_unlocked_screen.dart';
import '../features/profile/leaderboards_screen.dart';
import '../features/profile/profile_reviews_screen.dart';
import '../features/profile/profile_screen.dart';
import '../features/reviews/app_rating_screen.dart';
import '../features/reviews/rating_reviews_screen.dart';
import '../features/reviews/write_review_flow_screen.dart';
import '../features/series/series_detail_screen.dart';
import '../features/wrapped/wrapped_screen.dart';
import 'app_flow.dart';
import 'main_tabs.dart';

enum DevMode { page, sheet }

class DevEntry {
  const DevEntry(this.id, this.title, this.group, this.builder, {this.mode = DevMode.page, this.prepare});
  final String id;
  final String title;
  final String group;
  final WidgetBuilder builder;
  final DevMode mode;

  /// Runs before the screen opens (e.g. loads a book into the player).
  final Future<void> Function()? prepare;
}

/// Debug screen gallery. Jump straight to any screen while developing or
/// customizing the kit, without walking through the whole app flow.
///
/// Open it with the `gallery` launch argument, or open one screen with
/// `screen <id>` (see README). Ids match the other platform versions.
class DevMenu extends StatefulWidget {
  const DevMenu({super.key, this.initialScreen});
  final String? initialScreen;

  static final _repo = AppServices.repo;
  static Future<void> _loadPlayer({bool play = false}) async {
    final p = AppServices.player;
    final book = _repo.book('book-oblomov')!;
    if (p.book == null) {
      play ? await p.play(book) : await p.prepare(book);
    } else if (play) {
      await p.resume();
    }
  }

  static final entries = <DevEntry>[
    DevEntry('app', 'Full App Flow', '1 · App', (_) => const AppFlow()),
    DevEntry('main', 'Main Tabs', '1 · App', (_) => const MainTabs()),
    DevEntry('splash', 'Splash', '2 · Onboarding', (_) => const SplashScreen(duration: Duration(seconds: 3600))),
    DevEntry('walkthrough', 'Walkthrough', '2 · Onboarding', (_) => const WalkthroughScreen()),
    DevEntry(
      'auth',
      'Sign In → Email → Forgot → Code → New Password',
      '2 · Onboarding',
      (_) => AuthFlowScreen(onFinish: () {}),
    ),
    DevEntry(
      'personalization',
      'Onboarding Steps 1–4',
      '2 · Onboarding',
      (_) => PersonalizationFlowScreen(onFinish: () {}),
    ),
    DevEntry('get-premium', 'Get Premium', '3 · Premium', (_) => const GetPremiumScreen()),
    DevEntry('purchase-success', 'Purchase Successful (All Set!)', '3 · Premium', (_) => const PurchaseSuccessScreen()),
    DevEntry('home', 'Home', '4 · Home', (_) => const HomeScreen()),
    DevEntry('detail', 'Book Detail (Dune)', '4 · Home', (_) => BookDetailScreen(book: _repo.sampleBook)),
    DevEntry(
      'detail-menu',
      'Detail → Menu',
      '4 · Home',
      (_) => BookDetailMenuSheet(book: _repo.sampleBook),
      mode: DevMode.sheet,
    ),
    DevEntry('categories', 'Categories → Detail', '4 · Home', (_) => const CategoriesScreen()),
    DevEntry('notifications', 'Notifications', '4 · Home', (_) => const NotificationsScreen()),
    DevEntry(
      'player',
      'Player (Listening) + Chapters / Sleep / Speed',
      '5 · Player',
      (_) => const PlayerScreen(),
      prepare: () => _loadPlayer(play: true),
    ),
    DevEntry(
      'bookmarks',
      'Bookmarks (+Add)',
      '5 · Player',
      (_) => const BookmarksSheet(),
      mode: DevMode.sheet,
      prepare: _loadPlayer,
    ),
    DevEntry(
      'bookmarks-empty',
      'Bookmarks → Empty State',
      '5 · Player',
      (_) => const BookmarksSheet(startEmpty: true),
      mode: DevMode.sheet,
      prepare: _loadPlayer,
    ),
    DevEntry(
      'finished',
      'Finished Listening',
      '5 · Player',
      (_) => FinishedListeningScreen(book: _repo.book('book-oblomov')!),
    ),
    DevEntry('share', 'Share', '5 · Player', (_) => ShareBookSheet(book: _repo.sampleBook), mode: DevMode.sheet),
    DevEntry('explore', 'Explore → Search / Filter / Sort', '6 · Explore & Library', (_) => const ExploreScreen()),
    DevEntry('bookshelf', 'Bookshelf (+Series, Downloads)', '6 · Explore & Library', (_) => const BookshelfScreen()),
    DevEntry(
      'bookshelf-empty',
      'Bookshelf → Empty State',
      '6 · Explore & Library',
      (_) => const BookshelfScreen(forceEmpty: true),
    ),
    DevEntry(
      'author',
      'Author Profile',
      '6 · Explore & Library',
      (_) => AuthorProfileScreen(author: _repo.authors.first),
    ),
    DevEntry(
      'narrator',
      'Narrator Profile',
      '6 · Explore & Library',
      (_) => NarratorProfileScreen(narrator: _repo.narrators.first),
    ),
    DevEntry('series', 'Series Detail', '6 · Explore & Library', (_) => SeriesDetailScreen(series: _repo.series.first)),
    DevEntry('reviews', 'Rating & Reviews', '7 · Reviews', (_) => RatingReviewsScreen(book: _repo.sampleBook)),
    DevEntry(
      'write-review',
      'Write Review (Step 1–2)',
      '7 · Reviews',
      (_) => WriteReviewFlowScreen(book: _repo.sampleBook, onFinish: () {}),
    ),
    DevEntry('choose-narrator', 'Choose Narrator', '7 · Reviews', (_) => ChooseNarratorScreen(book: _repo.sampleBook)),
    DevEntry('app-rating', 'App Rating', '7 · Reviews', (_) => const AppRatingScreen()),
    DevEntry('my-reviews', 'My Reviews', '8 · Account', (_) => const ProfileReviewsScreen()),
    DevEntry('account', 'Account', '8 · Account', (_) => const AccountScreen()),
    DevEntry('profile', 'Profile (+Bookshelf, Notes, Reviews)', '8 · Account', (_) => const ProfileScreen()),
    DevEntry('add-note', 'Profile → Add Note', '8 · Account', (_) => const AddNoteScreen()),
    DevEntry('leaderboards', 'Leaderboards', '8 · Account', (_) => const LeaderboardsScreen()),
    DevEntry('badge', 'Badge Unlocked', '8 · Account', (_) => const BadgeUnlockedScreen()),
    DevEntry('goals', 'Listening Goals (Daily / Period + Set)', '8 · Account', (_) => const ListeningGoalsScreen()),
    DevEntry('kids', 'Kids Mode (Empty → Create → Parental)', '8 · Account', (_) => const KidsModeScreen()),
    DevEntry('offline', 'Offline', '8 · Account', (_) => const OfflineScreen()),
    DevEntry('gift', 'Gift', '8 · Account', (_) => GiftScreen(book: _repo.sampleBook), mode: DevMode.sheet),
    DevEntry('account-detail', 'Account Detail', '8 · Account', (_) => const AccountDetailScreen()),
    DevEntry('preferences', 'Preferences', '8 · Account', (_) => const PreferencesScreen()),
    DevEntry(
      'notification-settings',
      'Notification Settings',
      '8 · Account',
      (_) => const NotificationSettingsScreen(),
    ),
    DevEntry('feedback', 'Feedback', '8 · Account', (_) => const FeedbackScreen()),
    DevEntry(
      'feed',
      'Feed (+Post Detail, New Post, Add Book, Public Profile)',
      '9 · Social & AI',
      (_) => const FeedScreen(),
    ),
    DevEntry('feed-empty', 'Feed → Empty', '9 · Social & AI', (_) => const FeedScreen(startEmpty: true)),
    DevEntry('wrapped', 'Wrapped (Year in Listening, 6 slides)', '9 · Social & AI', (_) => const WrappedScreen()),
    DevEntry(
      'listen-together',
      'Listen Together (+Choose Book, Invite, Listeners)',
      '9 · Social & AI',
      (_) => const ListenTogetherScreen(),
    ),
    DevEntry('messages', 'Messages → Chat', '9 · Social & AI', (_) => const MessagesScreen()),
    DevEntry(
      'characters',
      'Meet / Ask / Talk to a Character (AI)',
      '9 · Social & AI',
      (_) => MeetCharactersScreen(book: _repo.sampleBook),
    ),
    DevEntry('ask-author', 'Ask the Author (AI)', '9 · Social & AI', (_) => AskAuthorScreen(book: _repo.sampleBook)),
  ];

  static DevEntry? entry(String id) {
    for (final e in entries) {
      if (e.id == id) return e;
    }
    return null;
  }

  static Future<void> open(BuildContext context, DevEntry e) async {
    await e.prepare?.call();
    if (!context.mounted) return;
    if (e.mode == DevMode.sheet) {
      await showAppSheet(context, expand: true, builder: e.builder);
    } else {
      await Navigator.of(context).push(MaterialPageRoute(builder: e.builder));
    }
  }

  @override
  State<DevMenu> createState() => _DevMenuState();
}

class _DevMenuState extends State<DevMenu> {
  @override
  void initState() {
    super.initState();
    final id = widget.initialScreen;
    if (id != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final e = DevMenu.entry(id);
        if (e != null && mounted) DevMenu.open(context, e);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = AppServices.settings;
    final groups = <String, List<DevEntry>>{};
    for (final e in DevMenu.entries) {
      groups.putIfAbsent(e.group, () => []).add(e);
    }
    final keys = groups.keys.toList()..sort();
    final c = context.colors;
    return Scaffold(
      appBar: AppBar(title: const Text('Screens')),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 40),
        children: [
          Padding(
            padding: const EdgeInsets.all(Spacing.md),
            child: ListenableBuilder(
              listenable: settings,
              builder: (context, _) => AppSegmented<String>(
                segments: const {'system': 'System', 'dark': 'Dark', 'light': 'Light'},
                value: settings.appearance,
                onChanged: (v) => settings.appearance = v,
              ),
            ),
          ),
          for (final g in keys) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(Spacing.md, Spacing.md, Spacing.md, Spacing.xs),
              child: Text(g.toUpperCase(), style: AppType.xsMedium.copyWith(color: c.foregroundMuted)),
            ),
            for (final e in groups[g]!)
              ListTile(
                title: Text(e.title, style: AppType.base.copyWith(color: c.foreground)),
                subtitle: Text(e.id, style: AppType.xs.copyWith(color: c.foregroundMuted)),
                onTap: () => DevMenu.open(context, e),
              ),
          ],
        ],
      ),
    );
  }
}
