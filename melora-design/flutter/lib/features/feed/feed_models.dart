import 'package:flutter/painting.dart';

// Feed models
//
// Value types and in-file mock data for the social feed. Replace `FeedMock`
// with your own API client to connect a backend. Posts reference real book
// ids from `MockRepository`.

int _idSeed = 0;
String _nextId(String prefix) => '$prefix-${++_idSeed}';

/// A reader in the social feed.
class FeedUser {
  const FeedUser({
    required this.id,
    required this.name,
    required this.handle,
    required this.bio,
    required this.avatarSymbol,
    this.avatarImage,
    this.profileImage,
    this.isVerified = false,
    this.showsBadgeOnPosts = false,
    this.location = '',
    this.joined = '',
    this.followers = 0,
    this.bookshelfCount = 49,
    this.following = 0,
    this.nowListeningBookId,
  });

  final String id;
  final String name;
  final String handle;
  final String bio;
  final String avatarSymbol;

  /// Optional photo (kit image name); falls back to [avatarSymbol].
  final String? avatarImage;

  /// Larger portrait shown on the public profile; falls back to [avatarImage].
  final String? profileImage;
  final bool isVerified;

  /// Whether the verified badge is drawn next to the name in the timeline.
  final bool showsBadgeOnPosts;
  final String location;
  final String joined;
  final int followers;
  final int bookshelfCount;
  final int following;

  /// Book id the user is currently listening to.
  final String? nowListeningBookId;

  /// First name, used when inviting the user to a session.
  String get firstName => name.split(' ').first;

  FeedUser copyWith({String? avatarImage, bool? showsBadgeOnPosts}) => FeedUser(
    id: id,
    name: name,
    handle: handle,
    bio: bio,
    avatarSymbol: avatarSymbol,
    avatarImage: avatarImage ?? this.avatarImage,
    profileImage: profileImage,
    isVerified: isVerified,
    showsBadgeOnPosts: showsBadgeOnPosts ?? this.showsBadgeOnPosts,
    location: location,
    joined: joined,
    followers: followers,
    bookshelfCount: bookshelfCount,
    following: following,
    nowListeningBookId: nowListeningBookId,
  );

  @override
  bool operator ==(Object other) => other is FeedUser && other.id == id;
  @override
  int get hashCode => id.hashCode;
}

/// Media shown below the text of a post.
sealed class FeedAttachment {
  const FeedAttachment();
}

/// A book from the catalog.
class FeedBookAttachment extends FeedAttachment {
  const FeedBookAttachment(this.bookId);
  final String bookId;
}

/// Achievement badge artwork (kit image name).
class FeedBadgeAttachment extends FeedAttachment {
  const FeedBadgeAttachment({required this.title, required this.image});
  final String title;
  final String image;
}

/// A bundled photo (kit image name).
class FeedPhotoAttachment extends FeedAttachment {
  const FeedPhotoAttachment(this.image);
  final String image;
}

/// A photo picked from the device (local file path).
class FeedFileAttachment extends FeedAttachment {
  const FeedFileAttachment(this.path);
  final String path;
}

/// A post in the timeline. Interaction state (likes, saves) is mutable so the
/// same post can be shared between the timeline and its detail screen.
class FeedPost {
  FeedPost({
    String? id,
    required this.author,
    required this.text,
    required this.dateText,
    this.attachment,
    this.likes = 0,
    this.comments = 0,
    this.saves = 0,
    this.isLiked = false,
    this.isSaved = false,
    this.isBold = false,
    this.isItalic = false,
    this.isUnderlined = false,
    this.location,
  }) : id = id ?? _nextId('post');

  final String id;
  final FeedUser author;
  String text;
  String dateText;
  FeedAttachment? attachment;
  int likes;
  int comments;
  int saves;
  bool isLiked;
  bool isSaved;

  /// Text formatting chosen in the composer.
  bool isBold;
  bool isItalic;
  bool isUnderlined;

  /// Optional place added in the composer.
  String? location;

  /// Text shared or copied for this post.
  String get shareText => text.isEmpty ? author.name : feedPlain(text);

  FeedPost copyWith({FeedUser? author}) => FeedPost(
    id: id,
    author: author ?? this.author,
    text: text,
    dateText: dateText,
    attachment: attachment,
    likes: likes,
    comments: comments,
    saves: saves,
    isLiked: isLiked,
    isSaved: isSaved,
    isBold: isBold,
    isItalic: isItalic,
    isUnderlined: isUnderlined,
    location: location,
  );
}

/// A comment (or reply) on a post.
class FeedComment {
  FeedComment({
    required this.author,
    required this.text,
    this.likes = 0,
    this.saves = 0,
    this.commentCount = 1,
    List<FeedComment>? replies,
  }) : id = _nextId('comment'),
       replies = replies ?? [];

  final String id;
  final FeedUser author;
  final String text;
  int likes;
  int saves;
  int commentCount;
  bool isLiked = false;
  bool isSaved = false;
  final List<FeedComment> replies;
}

// MARK: Mock data

class FeedMock {
  static const me = FeedUser(
    id: 'me',
    name: 'Mia Carter',
    handle: '@miacarter',
    bio: 'Night owl. Always one chapter more.',
    avatarSymbol: 'person.fill',
    avatarImage: 'avatar-person-06',
    location: 'Canada',
    joined: 'March 2025',
    followers: 86,
    following: 120,
    nowListeningBookId: 'book-dune',
  );
  static const enzo = FeedUser(
    id: 'enzo',
    name: 'Enzo Santi',
    handle: '@enzosanti',
    bio: 'Dostoevsky for depth, Gogol for grin.',
    avatarSymbol: 'figure.mind.and.body',
    avatarImage: 'avatar-person-06',
    profileImage: 'avatar-person-09',
    isVerified: true,
    showsBadgeOnPosts: true,
    location: 'Italy',
    joined: 'July 2025',
    followers: 149,
    following: 311,
    nowListeningBookId: 'book-oblomov',
  );
  static const daniel = FeedUser(
    id: 'daniel',
    name: 'Daniel Kim',
    handle: '@danielkim',
    bio: 'Sci-fi, dystopias and strong coffee.',
    avatarSymbol: 'headphones',
    avatarImage: 'avatar-person-08',
    isVerified: true,
    location: 'South Korea',
    joined: 'January 2025',
    followers: 412,
    following: 98,
    nowListeningBookId: 'book-1984',
  );
  static const ethan = FeedUser(
    id: 'ethan',
    name: 'Ethan Brown',
    handle: '@ethanbrown',
    bio: 'Listening on every commute.',
    avatarSymbol: 'moon.stars.fill',
    avatarImage: 'avatar-person-07',
    location: 'United Kingdom',
    joined: 'May 2025',
    followers: 57,
    following: 143,
    nowListeningBookId: 'book-sapiens',
  );
  static const mark = FeedUser(
    id: 'mark',
    name: 'Mark Davis',
    handle: '@markdavis',
    bio: 'Slow reader, fast talker.',
    avatarSymbol: 'bolt.fill',
    avatarImage: 'avatar-person-01',
    isVerified: true,
    location: 'United States',
    joined: 'February 2025',
    followers: 230,
    following: 75,
    nowListeningBookId: 'book-ikigai',
  );

  static const users = [enzo, daniel, ethan, mark];

  static List<FeedPost> posts() => [
    FeedPost(
      author: enzo,
      text: 'Finished reading **War and Peace** by **Leo Tolstoy.**',
      dateText: '15:24',
      likes: 18,
      comments: 3,
      saves: 2,
      isLiked: true,
    ),
    FeedPost(
      author: daniel,
      text: 'Halfway through 1984 and I’m both hooked and uncomfortable… in a good way. 😅',
      dateText: 'Yesterday',
      attachment: const FeedPhotoAttachment('post-photo-barbed'),
      likes: 18,
      comments: 3,
      saves: 2,
    ),
    FeedPost(
      author: ethan,
      text: '',
      dateText: 'Jul 27',
      attachment: const FeedBadgeAttachment(title: 'Night Owl', image: 'badge-night-owl'),
      likes: 18,
      comments: 3,
      saves: 2,
      isLiked: true,
    ),
    FeedPost(
      author: mark,
      text: 'Dune hits different at 1.2x speed. #NowListening',
      dateText: 'Jul 25',
      attachment: const FeedBookAttachment('book-dune'),
      likes: 42,
      comments: 7,
      saves: 9,
    ),
  ];

  static List<FeedComment> comments() => [
    FeedComment(
      author: daniel,
      text: 'Same here, I always end up listening way past midnight 😅',
      likes: 1,
      replies: [
        FeedComment(author: enzo, text: 'Exactly! Midnight sessions hit different ✨', likes: 1),
        FeedComment(author: daniel, text: "That's when stories sound the best, no distractions.", likes: 1),
      ],
    ),
    FeedComment(author: ethan, text: 'Night owl gang ✌️ best time to keep listening.', likes: 1),
    FeedComment(author: mark, text: 'Which book were you listening to when you got this badge?', likes: 1),
  ];
}

// MARK: Text styling

final _highlight = RegExp(r'\*\*(.+?)\*\*');
final _hashtag = RegExp(r'#\w+');

/// Text without the `**highlight**` markers.
String feedPlain(String text) => text.replaceAllMapped(_highlight, (m) => m.group(1)!);

/// Spans for post text: `**highlights**` in [highlight], `#hashtags` in [hashtag].
List<InlineSpan> feedStyledSpans(String text, {required Color highlight, required Color hashtag}) {
  final spans = <InlineSpan>[];
  void addPlain(String part, {Color? color}) {
    var last = 0;
    for (final m in _hashtag.allMatches(part)) {
      if (m.start > last) {
        spans.add(
          TextSpan(
            text: part.substring(last, m.start),
            style: TextStyle(color: color),
          ),
        );
      }
      spans.add(
        TextSpan(
          text: m.group(0),
          style: TextStyle(color: hashtag),
        ),
      );
      last = m.end;
    }
    if (last < part.length) {
      spans.add(
        TextSpan(
          text: part.substring(last),
          style: TextStyle(color: color),
        ),
      );
    }
  }

  var last = 0;
  for (final m in _highlight.allMatches(text)) {
    if (m.start > last) addPlain(text.substring(last, m.start));
    addPlain(m.group(1)!, color: highlight);
    last = m.end;
  }
  if (last < text.length) addPlain(text.substring(last));
  return spans;
}
