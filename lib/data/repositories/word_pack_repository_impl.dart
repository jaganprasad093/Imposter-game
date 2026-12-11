import 'dart:convert';

import '../../domain/entities/custom_word_pack.dart';
import '../../domain/entities/word_category.dart';
import '../../domain/repositories/word_pack_repository.dart';
import '../datasources/local_storage_datasource.dart';
import '../datasources/word_pack_datasource.dart';

/// Repository combining built-in word lists and locally stored custom packs.
class WordPackRepositoryImpl implements WordPackRepository {
  WordPackRepositoryImpl({
    required LocalStorageDataSource storage,
    required WordPackDataSource wordPackDataSource,
  }) : _storage = storage,
       _wordPackDataSource = wordPackDataSource;

  static const String _customPacksKey = 'imposter_party_custom_packs_v1';

  final LocalStorageDataSource _storage;
  final WordPackDataSource _wordPackDataSource;

  @override
  List<String> getBuiltInWords({
    required WordCategory category,
    required GameDifficulty difficulty,
  }) {
    return _wordPackDataSource.getBuiltInWords(
      category: category,
      difficulty: difficulty,
    );
  }

  @override
  Future<List<CustomWordPack>> loadCustomPacks() async {
    final String? raw = await _storage.getString(_customPacksKey);
    if (raw == null || raw.isEmpty) {
      return const <CustomWordPack>[];
    }
    try {
      final List<dynamic> decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(CustomWordPack.fromJson)
          .toList();
    } catch (_) {
      return const <CustomWordPack>[];
    }
  }

  @override
  Future<void> saveCustomPack(CustomWordPack pack) async {
    final List<CustomWordPack> existing = List<CustomWordPack>.from(
      await loadCustomPacks(),
    );
    final int idx = existing.indexWhere((CustomWordPack p) => p.id == pack.id);
    if (idx >= 0) {
      existing[idx] = pack;
    } else {
      existing.add(pack);
    }
    await _storage.setString(
      _customPacksKey,
      jsonEncode(existing.map((CustomWordPack p) => p.toJson()).toList()),
    );
  }

  @override
  Future<void> deleteCustomPack(String packId) async {
    final List<CustomWordPack> remaining = (await loadCustomPacks())
        .where((CustomWordPack p) => p.id != packId)
        .toList();
    await _storage.setString(
      _customPacksKey,
      jsonEncode(remaining.map((CustomWordPack p) => p.toJson()).toList()),
    );
  }
}
