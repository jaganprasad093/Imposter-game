/// Immutable representation of a participant in a game session.
class Player {
  const Player({
    required this.id,
    required this.name,
    required this.isImposter,
    this.isEliminated = false,
    this.hasViewedRole = false,
    this.colorIndex = 0,
  });

  final String id;
  final String name;
  final bool isImposter;
  final bool isEliminated;
  final bool hasViewedRole;
  final int colorIndex;

  Player copyWith({
    String? id,
    String? name,
    bool? isImposter,
    bool? isEliminated,
    bool? hasViewedRole,
    int? colorIndex,
  }) {
    return Player(
      id: id ?? this.id,
      name: name ?? this.name,
      isImposter: isImposter ?? this.isImposter,
      isEliminated: isEliminated ?? this.isEliminated,
      hasViewedRole: hasViewedRole ?? this.hasViewedRole,
      colorIndex: colorIndex ?? this.colorIndex,
    );
  }
}
