import type { ReactNode } from 'react';

import { player } from '@/core/player';
import { repo } from '@/core/repository';
import { AddNoteScreen } from '@/features/profile/AddNoteScreen';
import { AuthFlow } from '@/features/onboarding/AuthFlow';
import { PersonalizationFlow } from '@/features/onboarding/PersonalizationFlow';
import { SplashScreen } from '@/features/onboarding/SplashScreen';
import { WalkthroughScreen } from '@/features/onboarding/WalkthroughScreen';
import { BookDetailMenuSheet } from '@/features/player/BookDetailMenuSheet';
import { BookmarksSheet } from '@/features/player/BookmarksSheet';
import { ShareBookSheet } from '@/features/player/ShareBookSheet';
import { nav } from '@/navigation/nav';

import { DevSheetHost } from './DevSheetHost';

/**
 * Debug-only screen gallery entries. Ids match the other platform versions of
 * the kit, so `audiobook://dev/<id>` opens the same screen everywhere.
 *
 * - `href`: a real route (the screen opens with full navigation around it).
 * - `render`: drawn directly inside the gallery's sheet (flows and sheets).
 */
export type DevEntry = {
  id: string;
  title: string;
  group: string;
  href?: string;
  render?: () => ReactNode;
  /** Runs before opening (e.g. loads a book into the player). */
  prepare?: () => void;
};

const tab = (group: string, path: string) => `/(tabs)/(${group})/${path}`;
const oblomov = () => {
  const book = repo.book('book-oblomov');
  if (book && !player.isLoaded()) player.prepare(book);
};

export const devEntries: DevEntry[] = [
  { id: 'app', title: 'Full App Flow', group: '1 · App', href: '/' },
  { id: 'main', title: 'Main Tabs', group: '1 · App', href: tab('home', 'home') },
  { id: 'splash', title: 'Splash', group: '2 · Onboarding', render: () => <SplashScreen duration={3600_000} /> },
  { id: 'walkthrough', title: 'Walkthrough', group: '2 · Onboarding', render: () => <WalkthroughScreen onFinish={nav.back} /> },
  { id: 'auth', title: 'Sign In → Email → Forgot → Code → New Password', group: '2 · Onboarding', render: () => <AuthFlow onFinish={nav.back} /> },
  { id: 'personalization', title: 'Onboarding Steps 1–4', group: '2 · Onboarding', render: () => <PersonalizationFlow onFinish={nav.back} /> },
  { id: 'get-premium', title: 'Get Premium', group: '3 · Premium', href: '/premium' },
  { id: 'purchase-success', title: 'Purchase Successful (All Set!)', group: '3 · Premium', href: '/purchase-success' },
  { id: 'home', title: 'Home', group: '4 · Home', href: tab('home', 'home') },
  { id: 'detail', title: 'Book Detail (Dune)', group: '4 · Home', href: tab('home', 'book-detail/book-dune') },
  { id: 'detail-menu', title: 'Detail → Menu', group: '4 · Home', render: () => <DevSheetHost render={(close) => <BookDetailMenuSheet bookId="book-dune" onClose={close} />} /> },
  { id: 'categories', title: 'Categories → Detail', group: '4 · Home', href: tab('home', 'categories') },
  { id: 'notifications', title: 'Notifications', group: '4 · Home', href: '/notifications' },
  {
    id: 'player',
    title: 'Player (Listening) + Chapters / Sleep / Speed',
    group: '5 · Player',
    href: '/player',
    prepare: () => {
      const book = repo.book('book-oblomov');
      if (book) player.play(book);
    },
  },
  { id: 'bookmarks', title: 'Bookmarks (+Add)', group: '5 · Player', prepare: oblomov, render: () => <DevSheetHost detents={['medium', 'large']} render={(close) => <BookmarksSheet onClose={close} />} /> },
  { id: 'bookmarks-empty', title: 'Bookmarks → Empty State', group: '5 · Player', prepare: oblomov, render: () => <DevSheetHost detents={['medium', 'large']} render={(close) => <BookmarksSheet startEmpty onClose={close} />} /> },
  { id: 'finished', title: 'Finished Listening', group: '5 · Player', href: '/finished/book-oblomov' },
  { id: 'share', title: 'Share', group: '5 · Player', render: () => <DevSheetHost render={(close) => <ShareBookSheet bookId="book-dune" onClose={close} />} /> },
  { id: 'explore', title: 'Explore → Search / Filter / Sort', group: '6 · Explore & Library', href: tab('explore', 'explore') },
  { id: 'bookshelf', title: 'Bookshelf (+Series, Downloads)', group: '6 · Explore & Library', href: tab('bookshelf', 'bookshelf') },
  { id: 'bookshelf-empty', title: 'Bookshelf → Empty State', group: '6 · Explore & Library', href: tab('bookshelf', 'bookshelf?empty=1') },
  { id: 'author', title: 'Author Profile', group: '6 · Explore & Library', href: tab('explore', `author/${repo.authors[0]?.id}`) },
  { id: 'narrator', title: 'Narrator Profile', group: '6 · Explore & Library', href: tab('explore', `narrator/${repo.narrators[0]?.id}`) },
  { id: 'series', title: 'Series Detail', group: '6 · Explore & Library', href: tab('explore', `series/${repo.series[0]?.id}`) },
  { id: 'reviews', title: 'Rating & Reviews', group: '7 · Reviews', href: tab('home', 'reviews/book-dune') },
  { id: 'write-review', title: 'Write Review (Step 1–2)', group: '7 · Reviews', href: '/write-review/book-dune' },
  { id: 'choose-narrator', title: 'Choose Narrator', group: '7 · Reviews', href: '/choose-narrator/book-dune' },
  { id: 'app-rating', title: 'App Rating', group: '7 · Reviews', href: '/app-rating' },
  { id: 'account', title: 'Account', group: '8 · Account', href: tab('account', 'account') },
  { id: 'my-reviews', title: 'My Reviews', group: '8 · Account', href: tab('account', 'my-reviews') },
  { id: 'profile', title: 'Profile (+Bookshelf, Notes, Reviews)', group: '8 · Account', href: tab('account', 'profile') },
  { id: 'add-note', title: 'Profile → Add Note', group: '8 · Account', render: () => <AddNoteScreen onClose={nav.back} /> },
  { id: 'leaderboards', title: 'Leaderboards', group: '8 · Account', href: tab('account', 'leaderboards') },
  { id: 'badge', title: 'Badge Unlocked', group: '8 · Account', href: '/badge' },
  { id: 'goals', title: 'Listening Goals (Daily / Period + Set)', group: '8 · Account', href: tab('account', 'goals') },
  { id: 'kids', title: 'Kids Mode (Empty → Create → Parental)', group: '8 · Account', href: tab('account', 'kids') },
  { id: 'offline', title: 'Offline', group: '8 · Account', href: tab('account', 'offline') },
  { id: 'gift', title: 'Gift', group: '8 · Account', href: '/gift?bookId=book-dune' },
  { id: 'account-detail', title: 'Account Detail', group: '8 · Account', href: tab('account', 'account-detail') },
  { id: 'preferences', title: 'Preferences', group: '8 · Account', href: tab('account', 'preferences') },
  { id: 'notification-settings', title: 'Notification Settings', group: '8 · Account', href: tab('account', 'notification-settings') },
  { id: 'feedback', title: 'Feedback', group: '8 · Account', href: '/feedback' },
  { id: 'feed', title: 'Feed (+Post Detail, New Post, Add Book, Public Profile)', group: '9 · Social & AI', href: tab('feed', 'feed') },
  { id: 'feed-empty', title: 'Feed → Empty', group: '9 · Social & AI', href: tab('feed', 'feed?empty=1') },
  { id: 'wrapped', title: 'Wrapped (Year in Listening, 6 slides)', group: '9 · Social & AI', href: '/wrapped' },
  { id: 'listen-together', title: 'Listen Together (+Choose Book, Invite, Listeners)', group: '9 · Social & AI', href: tab('feed', 'listen-together') },
  { id: 'messages', title: 'Messages → Chat', group: '9 · Social & AI', href: tab('home', 'messages') },
  { id: 'characters', title: 'Meet / Ask / Talk to a Character (AI)', group: '9 · Social & AI', href: tab('home', 'characters/book-dune') },
  { id: 'ask-author', title: 'Ask the Author (AI)', group: '9 · Social & AI', href: tab('home', 'ask-author/book-dune') },
];
