/// Preferred book format.
enum FormatPreference {
  all('All'),
  audio('Audio'),
  ebook('Ebook');

  const FormatPreference(this.label);
  final String label;
}

/// Preferred kind of content.
enum KindPreference {
  all('All'),
  stories('Stories'),
  novels('Novels');

  const KindPreference(this.label);
  final String label;
}

/// How the reading goal is measured.
enum GoalMode {
  period('Period'),
  daily('Daily');

  const GoalMode(this.label);
  final String label;
}

/// Appearance picked on the last step.
enum ThemePreference {
  dark('Dark'),
  light('Light'),
  system('System');

  const ThemePreference(this.label);
  final String label;
}

/// The answers collected while the user moves through the personalization steps.
class PersonalizationDraft {
  /// Genre chips, three per row, in layout order.
  static const genreRows = <List<({String name, String emoji})>>[
    [(name: 'Classics', emoji: '📚'), (name: 'Sci-Fi', emoji: '🚀'), (name: 'Mystery', emoji: '🕵️‍♂️')],
    [(name: 'Fantasy', emoji: '🐉'), (name: 'Romance', emoji: '💖'), (name: 'Historical', emoji: '🏰')],
    [(name: 'Non-fiction', emoji: '📖'), (name: 'Thriller', emoji: '🔪'), (name: 'Horror', emoji: '👻')],
    [(name: 'Poetry', emoji: '✒️'), (name: 'Biography', emoji: '🧑‍🎤'), (name: 'Philosophy', emoji: '🧠')],
  ];

  static Iterable<({String name, String emoji})> get allGenres => genreRows.expand((r) => r);

  static String emojiFor(String name) =>
      allGenres.firstWhere((g) => g.name == name, orElse: () => (name: name, emoji: '📚')).emoji;

  final Set<String> genres = {'Sci-Fi', 'Mystery', 'Non-fiction'};
  FormatPreference format = FormatPreference.all;
  KindPreference kind = KindPreference.all;
  GoalMode goalMode = GoalMode.period;
  int periodDays = 30;
  int dailyMinutes = 30;
  double booksCount = 80;
  double chaptersPerDay = 3;
  ThemePreference theme = ThemePreference.dark;
  bool accentEnabled = true;
  int accentIndex = 0;
  bool autoBrightness = true;
  double brightness = 0.42;
  double textSize = 0.26;

  /// Picked genres in the order the chips are laid out.
  List<String> get selectedGenres => [
    for (final g in allGenres)
      if (genres.contains(g.name)) g.name,
  ];
}
