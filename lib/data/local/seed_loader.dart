import 'dart:convert';
import 'package:flutter/services.dart';
import '../../domain/models/game_models.dart';

class SeedBundle {
  final List<WorldDto> worlds;
  final List<LevelDefinitionDto> levels;
  final List<Map<String, dynamic>> heroesRaw;
  final List<Map<String, dynamic>> pusakaRaw;
  final List<Map<String, dynamic>> codexRaw;

  const SeedBundle({
    required this.worlds,
    required this.levels,
    required this.heroesRaw,
    required this.pusakaRaw,
    required this.codexRaw,
  });

  /// Returns the next level ID in campaign progression, or null at the final stage.
  String? nextLevelId(String currentLevelId) {
    final sortedWorlds = [...worlds]
      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    final ordered = <String>[];
    for (final w in sortedWorlds) {
      final wLevels = levels.where((l) => l.worldId == w.id).toList()
        ..sort((a, b) => a.levelNumber.compareTo(b.levelNumber));
      for (final l in wLevels) {
        ordered.add(l.id);
      }
    }
    final idx = ordered.indexOf(currentLevelId);
    if (idx >= 0 && idx + 1 < ordered.length) {
      return ordered[idx + 1];
    }
    return null;
  }
}

class SeedLoader {
  SeedBundle? _cache;

  Future<SeedBundle> load() async {
    if (_cache != null) return _cache!;
    final levelsStr = await rootBundle.loadString('assets/data/levels_seed.json');
    final catalogStr = await rootBundle.loadString('assets/data/catalog_seed.json');

    final levelsMap = jsonDecode(levelsStr) as Map<String, dynamic>;
    final catalogMap = jsonDecode(catalogStr) as Map<String, dynamic>;

    final levels = (levelsMap['levels'] as List<dynamic>)
        .map((e) => LevelDefinitionDto.fromJson(e as Map<String, dynamic>))
        .toList();

    final worlds = (catalogMap['worlds'] as List<dynamic>)
        .map((e) => WorldDto.fromJson(e as Map<String, dynamic>))
        .toList();

    final heroesRaw = (catalogMap['heroes'] as List<dynamic>)
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();

    final pusakaRaw = (catalogMap['pusaka_items'] as List<dynamic>)
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();

    final codexRaw = (catalogMap['codex'] as List<dynamic>)
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();

    _cache = SeedBundle(
      worlds: worlds,
      levels: levels,
      heroesRaw: heroesRaw,
      pusakaRaw: pusakaRaw,
      codexRaw: codexRaw,
    );
    return _cache!;
  }
}
