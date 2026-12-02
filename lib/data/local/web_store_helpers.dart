import '../../domain/models/game_models.dart';
import 'seed_loader.dart';

Map<String, dynamic> buildInitialWebState(SeedBundle seed) {
  final levelProgress = <String, dynamic>{};
  for (final l in seed.levels) {
    final open = l.id == '1-1' || l.id == '3-1';
    levelProgress[l.id] = {
      'is_unlocked': open,
      'is_completed': false,
      'stars_earned': 0,
      'best_score': 0,
      'best_time_remaining': 0,
    };
  }
  final unlockedHeroes = <String>[
    for (final h in seed.heroesRaw)
      if (h['is_default_unlocked'] == true) h['id'] as String,
  ];
  final unlockedCodex = <String>[
    for (final c in seed.codexRaw)
      if (c['is_default_unlocked'] == true) c['id'] as String,
  ];
  return {
    'profile': {
      'nickname': 'Ksatria Nusantara',
      'active_hero_id': 'hero_toraja',
      'total_coins': 50,
      'total_score': 0,
      'total_stars': 0,
    },
    'settings': {
      'bgm_volume': 0.7,
      'sfx_volume': 0.85,
      'haptic_enabled': true,
      'control_size': 'medium',
    },
    'unlocked_heroes': unlockedHeroes,
    'inventory': <String, dynamic>{},
    'level_progress': levelProgress,
    'unlocked_codex': unlockedCodex,
    'run_history': <dynamic>[],
  };
}

List<CodexEntryDto> filterCodexWeb(
  SeedBundle seed,
  List<String> unlocked, {
  int? worldId,
  String searchQuery = '',
  CodexSort sort = CodexSort.unlockedFirst,
}) {
  final q = searchQuery.trim().toLowerCase();
  final list = seed.codexRaw.where((c) {
    if (worldId != null && c['world_id'] != worldId) return false;
    if (q.isNotEmpty) {
      final hay =
          '${c['title']} ${c['island_tribe']} ${c['summary']}'.toLowerCase();
      if (!hay.contains(q)) return false;
    }
    return true;
  }).map((c) {
    final id = c['id'] as String;
    return CodexEntryDto(
      id: id,
      worldId: c['world_id'] as int,
      title: c['title'] as String,
      category: c['category'] as String,
      islandTribe: c['island_tribe'] as String,
      summary: c['summary'] as String,
      detailBody: c['detail_body'] as String,
      imageAsset: c['image_asset'] as String,
      unlockLevelId: c['unlock_level_id'] as String,
      isUnlocked: unlocked.contains(id),
    );
  }).toList();

  list.sort((a, b) {
    switch (sort) {
      case CodexSort.unlockedFirst:
        if (a.isUnlocked != b.isUnlocked) return a.isUnlocked ? -1 : 1;
        final wCmp = a.worldId.compareTo(b.worldId);
        return wCmp != 0 ? wCmp : a.title.compareTo(b.title);
      case CodexSort.titleAsc:
        return a.title.compareTo(b.title);
      case CodexSort.worldOrder:
        final wCmp = a.worldId.compareTo(b.worldId);
        return wCmp != 0 ? wCmp : a.unlockLevelId.compareTo(b.unlockLevelId);
    }
  });
  return list;
}

PaginatedRunsDto filterRunHistoryWeb(
  SeedBundle seed,
  List<Map<String, dynamic>> rawRuns, {
  int? worldId,
  String? levelId,
  RunSort sort = RunSort.highestScore,
  int page = 1,
  int pageSize = 10,
}) {
  final levelMap = {for (final l in seed.levels) l.id: l};
  final heroMap = {for (final h in seed.heroesRaw) h['id'] as String: h};

  final filtered = rawRuns.where((r) {
    final lvl = levelMap[r['level_id']];
    if (lvl == null) return false;
    if (worldId != null && lvl.worldId != worldId) return false;
    if (levelId != null && levelId.isNotEmpty && r['level_id'] != levelId) {
      return false;
    }
    return true;
  }).map((r) {
    final lvl = levelMap[r['level_id']]!;
    final hero = heroMap[r['hero_id']] ?? seed.heroesRaw.first;
    return RunHistoryEntryDto(
      runId: r['run_id'] as String,
      levelId: r['level_id'] as String,
      levelTitle: lvl.title,
      worldId: lvl.worldId,
      heroId: r['hero_id'] as String,
      heroName: hero['name'] as String,
      heroPortraitAsset: hero['portrait_asset'] as String,
      score: r['score'] as int,
      coinsCollected: r['coins_collected'] as int,
      starsEarned: r['stars_earned'] as int,
      timeRemainingSec: r['time_remaining_sec'] as int,
      outcome:
          r['outcome'] == 'victory' ? RunOutcome.victory : RunOutcome.gameOver,
      playedAt: DateTime.parse(r['played_at'] as String),
    );
  }).toList();

  filtered.sort((a, b) {
    switch (sort) {
      case RunSort.highestScore:
        final cmp = b.score.compareTo(a.score);
        return cmp != 0 ? cmp : b.playedAt.compareTo(a.playedAt);
      case RunSort.fastestTime:
        final cmp = b.timeRemainingSec.compareTo(a.timeRemainingSec);
        return cmp != 0 ? cmp : b.score.compareTo(a.score);
      case RunSort.newest:
        return b.playedAt.compareTo(a.playedAt);
    }
  });

  final safePage = page < 1 ? 1 : page;
  final start = (safePage - 1) * pageSize;
  final end = (start + pageSize) > filtered.length
      ? filtered.length
      : (start + pageSize);
  final items =
      start >= filtered.length ? <RunHistoryEntryDto>[] : filtered.sublist(start, end);

  return PaginatedRunsDto(
    items: items,
    page: safePage,
    pageSize: pageSize,
    totalItems: filtered.length,
  );
}
