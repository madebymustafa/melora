// Domain models
//
// Plain immutable classes decoded from the bundled mock JSON
// (`assets/mock-data`). Replace `MockRepository` with your own API client to
// connect a real backend; the screens only depend on these models.

class Book {
  const Book({
    required this.id,
    required this.title,
    this.subtitle,
    required this.authorId,
    required this.narratorId,
    this.seriesId,
    required this.categoryIds,
    required this.synopsis,
    required this.durationSeconds,
    required this.releaseYear,
    required this.language,
    required this.rating,
    required this.ratingCount,
    required this.tags,
    required this.coverImage,
    required this.coverColor,
    required this.chapters,
    required this.isPremium,
  });

  final String id;
  final String title;
  final String? subtitle;
  final String authorId;
  final String narratorId;
  final String? seriesId;
  final List<String> categoryIds;
  final String synopsis;
  final int durationSeconds;
  final int releaseYear;
  final String language;
  final double rating;
  final int ratingCount;
  final List<String> tags;

  /// Kit asset name of the cover (e.g. "cover-dune"), see `KitImage`.
  final String coverImage;

  /// Dominant cover color ("#RRGGBB"), used for tinted backgrounds such as the player.
  final String coverColor;
  final List<Chapter> chapters;
  final bool isPremium;

  factory Book.fromJson(Map<String, dynamic> j) => Book(
    id: j['id'],
    title: j['title'],
    subtitle: j['subtitle'],
    authorId: j['authorId'],
    narratorId: j['narratorId'],
    seriesId: j['seriesId'],
    categoryIds: List<String>.from(j['categoryIds'] ?? const []),
    synopsis: j['synopsis'] ?? '',
    durationSeconds: j['durationSeconds'] ?? 0,
    releaseYear: j['releaseYear'] ?? 0,
    language: j['language'] ?? '',
    rating: (j['rating'] as num?)?.toDouble() ?? 0,
    ratingCount: j['ratingCount'] ?? 0,
    tags: List<String>.from(j['tags'] ?? const []),
    coverImage: j['coverImage'],
    coverColor: j['coverColor'] ?? '#121316',
    chapters: [for (final c in (j['chapters'] as List? ?? const [])) Chapter.fromJson(c)],
    isPremium: j['isPremium'] ?? false,
  );

  @override
  bool operator ==(Object other) => other is Book && other.id == id;
  @override
  int get hashCode => id.hashCode;
}

class Chapter {
  const Chapter({required this.id, required this.title, required this.durationSeconds});
  final String id;
  final String title;
  final int durationSeconds;

  factory Chapter.fromJson(Map<String, dynamic> j) =>
      Chapter(id: j['id'], title: j['title'], durationSeconds: j['durationSeconds'] ?? 0);
}

class Author {
  const Author({
    required this.id,
    required this.name,
    required this.bio,
    required this.born,
    required this.avatarSymbol,
    this.avatarImage,
    required this.followers,
  });
  final String id;
  final String name;
  final String bio;
  final String born;
  final String avatarSymbol;

  /// Optional photo (kit image name); falls back to [avatarSymbol].
  final String? avatarImage;
  final int followers;

  factory Author.fromJson(Map<String, dynamic> j) => Author(
    id: j['id'],
    name: j['name'],
    bio: j['bio'] ?? '',
    born: '${j['born'] ?? ''}',
    avatarSymbol: j['avatarSymbol'] ?? 'person.fill',
    avatarImage: j['avatarImage'],
    followers: j['followers'] ?? 0,
  );

  @override
  bool operator ==(Object other) => other is Author && other.id == id;
  @override
  int get hashCode => id.hashCode;
}

class Narrator {
  const Narrator({
    required this.id,
    required this.name,
    required this.bio,
    required this.avatarSymbol,
    this.avatarImage,
    required this.followers,
  });
  final String id;
  final String name;
  final String bio;
  final String avatarSymbol;
  final String? avatarImage;
  final int followers;

  factory Narrator.fromJson(Map<String, dynamic> j) => Narrator(
    id: j['id'],
    name: j['name'],
    bio: j['bio'] ?? '',
    avatarSymbol: j['avatarSymbol'] ?? 'person.fill',
    avatarImage: j['avatarImage'],
    followers: j['followers'] ?? 0,
  );

  @override
  bool operator ==(Object other) => other is Narrator && other.id == id;
  @override
  int get hashCode => id.hashCode;
}

class Series {
  const Series({required this.id, required this.title, required this.bookIds});
  final String id;
  final String title;
  final List<String> bookIds;

  factory Series.fromJson(Map<String, dynamic> j) =>
      Series(id: j['id'], title: j['title'], bookIds: List<String>.from(j['bookIds'] ?? const []));

  @override
  bool operator ==(Object other) => other is Series && other.id == id;
  @override
  int get hashCode => id.hashCode;
}

class Category {
  const Category({required this.id, required this.name, required this.symbol, required this.color});
  final String id;
  final String name;
  final String symbol;

  /// "#RRGGBB"; use `p3Hex(category.color)` for the vivid accent.
  final String color;

  factory Category.fromJson(Map<String, dynamic> j) =>
      Category(id: j['id'], name: j['name'], symbol: j['symbol'] ?? '', color: j['color'] ?? '#888888');

  @override
  bool operator ==(Object other) => other is Category && other.id == id;
  @override
  int get hashCode => id.hashCode;
}

class Review {
  const Review({
    required this.id,
    required this.bookId,
    required this.userName,
    required this.rating,
    required this.text,
    required this.tags,
    required this.likes,
    required this.comments,
    required this.date,
  });
  final String id;
  final String bookId;
  final String userName;
  final int rating;
  final String text;
  final List<String> tags;
  final int likes;
  final int comments;
  final String date;

  factory Review.fromJson(Map<String, dynamic> j) => Review(
    id: j['id'],
    bookId: j['bookId'],
    userName: j['userName'],
    rating: j['rating'] ?? 0,
    text: j['text'] ?? '',
    tags: List<String>.from(j['tags'] ?? const []),
    likes: j['likes'] ?? 0,
    comments: j['comments'] ?? 0,
    date: j['date'] ?? '',
  );
}

/// A named horizontal shelf on the Home screen ("Trending Now", "Just for You", ...).
class Shelf {
  const Shelf({required this.id, required this.title, required this.style, required this.bookIds});
  final String id;
  final String title;

  /// "cover", "ranked", "featured", "wide"
  final String style;
  final List<String> bookIds;

  factory Shelf.fromJson(Map<String, dynamic> j) => Shelf(
    id: j['id'],
    title: j['title'],
    style: j['style'] ?? 'cover',
    bookIds: List<String>.from(j['bookIds'] ?? const []),
  );
}

class UserProfile {
  const UserProfile({
    required this.name,
    required this.handle,
    required this.avatarSymbol,
    this.avatarImage,
    required this.isPremium,
    required this.listeningStreakDays,
    required this.minutesListenedThisWeek,
    required this.dailyGoalMinutes,
    required this.progress,
  });
  final String name;
  final String handle;
  final String avatarSymbol;
  final String? avatarImage;
  final bool isPremium;
  final int listeningStreakDays;
  final int minutesListenedThisWeek;
  final int dailyGoalMinutes;

  /// Book id → seconds listened.
  final Map<String, int> progress;

  factory UserProfile.fromJson(Map<String, dynamic> j) => UserProfile(
    name: j['name'],
    handle: j['handle'],
    avatarSymbol: j['avatarSymbol'] ?? 'person.fill',
    avatarImage: j['avatarImage'],
    isPremium: j['isPremium'] ?? false,
    listeningStreakDays: j['listeningStreakDays'] ?? 0,
    minutesListenedThisWeek: j['minutesListenedThisWeek'] ?? 0,
    dailyGoalMinutes: j['dailyGoalMinutes'] ?? 30,
    progress: Map<String, int>.from(j['progress'] ?? const {}),
  );
}
