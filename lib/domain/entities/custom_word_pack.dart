/// User-created custom word pack stored locally.
class CustomWordPack {
  const CustomWordPack({
    required this.id,
    required this.name,
    required this.words,
  });

  final String id;
  final String name;
  final List<String> words;

  CustomWordPack copyWith({String? id, String? name, List<String>? words}) {
    return CustomWordPack(
      id: id ?? this.id,
      name: name ?? this.name,
      words: words ?? this.words,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{'id': id, 'name': name, 'words': words};
  }

  factory CustomWordPack.fromJson(Map<String, dynamic> json) {
    final List<dynamic> rawWords =
        (json['words'] as List<dynamic>?) ?? const <dynamic>[];
    return CustomWordPack(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? 'Custom Pack',
      words: rawWords.map((dynamic e) => e.toString()).toList(),
    );
  }
}
