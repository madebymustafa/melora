/** Mock notifications for the notification center. */

export type NotificationFilter = 'all' | 'activity' | 'books' | 'community';

export const notificationFilters: { id: NotificationFilter; title: string }[] = [
  { id: 'all', title: 'All' },
  { id: 'activity', title: 'Activity' },
  { id: 'books', title: 'Books' },
  { id: 'community', title: 'Community' },
];

export type AppNotificationKind = 'release' | 'goal' | 'friendRequest' | 'like' | 'follow' | 'download' | 'resume' | 'noteLike';

export type AppNotification = {
  id: string;
  kind: AppNotificationKind;
  group: Exclude<NotificationFilter, 'all'>;
  /** Person (or group) the notification is about, shown before the arrow. */
  actor?: string;
  title: string;
  /** Supports inline **bold**. */
  subtitle?: string;
  bookId?: string;
  /** Photo of the person or book behind the notification, if any. */
  avatarImage?: string;
  time: string;
  isUnread: boolean;
};

export const sampleNotifications: AppNotification[] = [
  { id: 'n1', kind: 'release', group: 'books', title: 'New Release', subtitle: 'Oblomov - Ivan Goncharov', bookId: 'book-oblomov', time: '1d ago', isUnread: false },
  { id: 'n2', kind: 'goal', group: 'activity', title: 'Reading Goal', subtitle: 'You finished **3 books** this month \u{1F389}', time: '1d ago', isUnread: true },
  { id: 'n3', kind: 'friendRequest', group: 'community', actor: 'Anna', title: 'sent you a friend request', avatarImage: 'notif-avatar-anna', time: '1d ago', isUnread: true },
  { id: 'n4', kind: 'like', group: 'community', actor: '5 people', title: 'liked your review on “Crime and Punishment”', time: '1d ago', isUnread: false },
  { id: 'n5', kind: 'follow', group: 'community', actor: 'Chani', title: 'started following you', avatarImage: 'notif-avatar-chani', time: '1d ago', isUnread: true },
  { id: 'n6', kind: 'download', group: 'books', title: 'The Brothers Karamazov • download completed', time: '1d ago', isUnread: false },
  { id: 'n7', kind: 'resume', group: 'activity', title: 'You left off at Chapter 12 of Dune', subtitle: 'tap to continue', bookId: 'book-dune', avatarImage: 'cover-dune', time: '1d ago', isUnread: false },
  { id: 'n8', kind: 'noteLike', group: 'community', actor: 'Emily liked', title: 'your note on “The Lord of the Rings”', avatarImage: 'notif-avatar-anna', time: '1d ago', isUnread: false },
];

export const likerImages = ['notif-avatar-liker-1', 'notif-avatar-liker-2', 'notif-avatar-liker-3', 'notif-avatar-liker-4'];
