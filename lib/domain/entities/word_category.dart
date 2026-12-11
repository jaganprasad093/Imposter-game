/// Word categories supported by the game.
enum WordCategory {
  movies('Movies', 'Cinema & Blockbusters'),
  animals('Animals', 'Wildlife & Creatures'),
  food('Food', 'Dishes & Cuisine'),
  countries('Countries', 'Nations & Places'),
  technology('Technology', 'Gadgets & Computing'),
  sports('Sports', 'Games & Athletics'),
  random('Random', 'Mystery Mix'),
  custom('Custom', 'Your Word Packs');

  const WordCategory(this.label, this.subtitle);
  final String label;
  final String subtitle;

  static List<WordCategory> get standardCategories => const <WordCategory>[
    WordCategory.movies,
    WordCategory.animals,
    WordCategory.food,
    WordCategory.countries,
    WordCategory.technology,
    WordCategory.sports,
  ];
}

/// Difficulty presets affecting word subtlety and default timers.
enum GameDifficulty {
  easy('Easy', 'Everyday words', 35, 120),
  medium('Medium', 'Balanced challenge', 30, 105),
  hard('Hard', 'Subtle & tricky', 25, 90);

  const GameDifficulty(
    this.label,
    this.subtitle,
    this.defaultTurnSeconds,
    this.defaultDiscussionSeconds,
  );

  final String label;
  final String subtitle;
  final int defaultTurnSeconds;
  final int defaultDiscussionSeconds;
}
