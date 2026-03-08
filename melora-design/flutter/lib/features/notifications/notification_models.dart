/// Filter segments of the notification center.
enum NotificationFilter {
  all('All'),
  activity('Activity'),
  books('Books'),
  community('Community');

  const NotificationFilter(this.title);
  final String title;
}

enum NotificationKind { release, goal, friendRequest, like, follow, download, resume, noteLike }

/// One entry of the notification center (mock data).
class AppNotification {
  AppNotification({
    required this.id,
    required this.kind,
    required this.group,
    this.actor,
    required this.title,
    this.subtitle,
    this.bookId,
    this.avatarImage,
    required this.time,
    required this.isUnread,
  });

  final String id;
  final NotificationKind kind;
  final NotificationFilter group;

  /// Person (or group) the notification is about, shown before the arrow.
  final String? actor;
  final String title;

  /// Supports inline `**bold**` markup.
  final String? subtitle;
  final String? bookId;

  /// Photo of the person or book behind the notification, if any.
  final String? avatarImage;
  final String time;
  bool isUnread;

  static List<AppNotification> samples() => [
    AppNotification(
      id: 'n1',
      kind: NotificationKind.release,
      group: NotificationFilter.books,
      title: 'New Release',
      subtitle: 'Oblomov - Ivan Goncharov',
      bookId: 'book-oblomov',
      time: '1d ago',
      isUnread: false,
    ),
    AppNotification(
      id: 'n2',
      kind: NotificationKind.goal,
      group: NotificationFilter.activity,
      title: 'Reading Goal',
      subtitle: 'You finished **3 books** this month \u{1F389}',
      time: '1d ago',
      isUnread: true,
    ),
    AppNotification(
      id: 'n3',
      kind: NotificationKind.friendRequest,
      group: NotificationFilter.community,
      actor: 'Anna',
      title: 'sent you a friend request',
      avatarImage: 'notif-avatar-anna',
      time: '1d ago',
      isUnread: true,
    ),
    AppNotification(
      id: 'n4',
      kind: NotificationKind.like,
      group: NotificationFilter.community,
      actor: '5 people',
      title: 'liked your review on “Crime and Punishment”',
      time: '1d ago',
      isUnread: false,
    ),
    AppNotification(
      id: 'n5',
      kind: NotificationKind.follow,
      group: NotificationFilter.community,
      actor: 'Chani',
      title: 'started following you',
      avatarImage: 'notif-avatar-chani',
      time: '1d ago',
      isUnread: true,
    ),
    AppNotification(
      id: 'n6',
      kind: NotificationKind.download,
      group: NotificationFilter.books,
      title: 'The Brothers Karamazov • download completed',
      time: '1d ago',
      isUnread: false,
    ),
    AppNotification(
      id: 'n7',
      kind: NotificationKind.resume,
      group: NotificationFilter.activity,
      title: 'You left off at Chapter 12 of Dune',
      subtitle: 'tap to continue',
      bookId: 'book-dune',
      avatarImage: 'cover-dune',
      time: '1d ago',
      isUnread: false,
    ),
    AppNotification(
      id: 'n8',
      kind: NotificationKind.noteLike,
      group: NotificationFilter.community,
      actor: 'Emily liked',
      title: 'your note on “The Lord of the Rings”',
      avatarImage: 'notif-avatar-anna',
      time: '1d ago',
      isUnread: false,
    ),
  ];
}
