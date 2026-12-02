import 'package:sqflite/sqflite.dart';
import '../../domain/models/game_models.dart';
import 'seed_loader.dart';

Future<List<CodexEntryDto>> queryCodexFromSqlite(
  Database db, {
  int? worldId,
  String searchQuery = '',
  CodexSort sort = CodexSort.unlockedFirst,
}) async {
  final whereClauses = <String>[];
  final args = <Object?>[];

  if (worldId != null) {
    whereClauses.add('world_id = ?');
    args.add(worldId);
  }

  final trimmed = searchQuery.trim();
  if (trimmed.isNotEmpty) {
    final escaped = trimmed
        .toLowerCase()
        .replaceAll('\\', '\\\\')
        .replaceAll('%', '\\%')
        .replaceAll('_', '\\_');
    final pattern = '%$escaped%';
    whereClauses.add(
      "(LOWER(title) LIKE ? ESCAPE '\\' OR LOWER(island_tribe) LIKE ? ESCAPE '\\' OR LOWER(summary) LIKE ? ESCAPE '\\')",
    );
    args.addAll([pattern, pattern, pattern]);
  }

  final orderBy = switch (sort) {
    CodexSort.unlockedFirst => 'is_unlocked DESC, world_id ASC, title ASC',
    CodexSort.titleAsc => 'title ASC',
    CodexSort.worldOrder => 'world_id ASC, unlock_level_id ASC',
  };

  final rows = await db.query(
    'cultural_codex',
    where: whereClauses.isEmpty ? null : whereClauses.join(' AND '),
    whereArgs: args.isEmpty ? null : args,
    orderBy: orderBy,
  );

  return rows
      .map((r) => CodexEntryDto(
            id: r['id'] as String,
            worldId: r['world_id'] as int,
            title: r['title'] as String,
            category: r['category'] as String,
            islandTribe: r['island_tribe'] as String,
            summary: r['summary'] as String,
            detailBody: r['detail_body'] as String,
            imageAsset: r['image_asset'] as String,
            unlockLevelId: r['unlock_level_id'] as String,
            isUnlocked: (r['is_unlocked'] as int) == 1,
          ))
      .toList();
}

Future<PaginatedRunsDto> queryRunHistoryFromSqlite(
  Database db, {
  int? worldId,
  String? levelId,
  RunSort sort = RunSort.highestScore,
  int page = 1,
  int pageSize = 10,
}) async {
  final whereClauses = <String>[];
  final args = <Object?>[];

  if (worldId != null) {
    whereClauses.add('l.world_id = ?');
    args.add(worldId);
  }
  if (levelId != null && levelId.isNotEmpty) {
    whereClauses.add('r.level_id = ?');
    args.add(levelId);
  }
  final whereSql =
      whereClauses.isEmpty ? '' : 'WHERE ${whereClauses.join(' AND ')}';

  final countRows = await db.rawQuery('''
    SELECT COUNT(*) AS cnt
    FROM run_history r
    JOIN levels l ON l.id = r.level_id
    $whereSql
  ''', args);
  final total = (countRows.first['cnt'] as num).toInt();

  final orderSql = switch (sort) {
    RunSort.highestScore => 'r.score DESC, r.played_at DESC',
    RunSort.fastestTime => 'r.time_remaining_sec DESC, r.score DESC',
    RunSort.newest => 'r.played_at DESC',
  };
  final safePage = page < 1 ? 1 : page;
  final offset = (safePage - 1) * pageSize;

  final rows = await db.rawQuery('''
    SELECT r.*, l.title AS level_title, l.world_id,
           h.name AS hero_name, h.portrait_asset AS hero_portrait
    FROM run_history r
    JOIN levels l ON l.id = r.level_id
    JOIN heroes h ON h.id = r.hero_id
    $whereSql
    ORDER BY $orderSql
    LIMIT ? OFFSET ?
  ''', [...args, pageSize, offset]);

  final items = rows
      .map((r) => RunHistoryEntryDto(
            runId: r['run_id'] as String,
            levelId: r['level_id'] as String,
            levelTitle: r['level_title'] as String,
            worldId: r['world_id'] as int,
            heroId: r['hero_id'] as String,
            heroName: r['hero_name'] as String,
            heroPortraitAsset: r['hero_portrait'] as String,
            score: r['score'] as int,
            coinsCollected: r['coins_collected'] as int,
            starsEarned: r['stars_earned'] as int,
            timeRemainingSec: r['time_remaining_sec'] as int,
            outcome: r['outcome'] == 'victory'
                ? RunOutcome.victory
                : RunOutcome.gameOver,
            playedAt: DateTime.parse(r['played_at'] as String),
          ))
      .toList();

  return PaginatedRunsDto(
    items: items,
    page: safePage,
    pageSize: pageSize,
    totalItems: total,
  );
}

Future<SaveRunResultDto> recordRunOutcomeInSqlite(
  Database db,
  SaveRunRequestDto req,
  SeedBundle seed,
) {
  return db.transaction((txn) async {
    final existing = await txn.query(
      'run_history',
      columns: ['run_id'],
      where: 'run_id = ?',
      whereArgs: [req.runId],
    );
    if (existing.isNotEmpty) {
      final prof = (await txn.query('player_profiles', where: 'id = 1')).first;
      return SaveRunResultDto(
        wasDuplicate: true,
        newTotalCoins: prof['total_coins'] as int,
        newTotalStars: prof['total_stars'] as int,
        newTotalScore: prof['total_score'] as int,
        newlyUnlockedLevelId: null,
        newlyUnlockedCodexTitles: const [],
      );
    }

    final now = DateTime.now().toIso8601String();
    await txn.insert('run_history', {
      'run_id': req.runId,
      'level_id': req.levelId,
      'hero_id': req.heroId,
      'score': req.score,
      'coins_collected': req.coinsCollected,
      'stars_earned': req.outcome == RunOutcome.victory ? req.starsEarned : 0,
      'time_remaining_sec': req.timeRemainingSec,
      'outcome': req.outcome == RunOutcome.victory ? 'victory' : 'game_over',
      'played_at': now,
    });

    final prof = (await txn.query('player_profiles', where: 'id = 1')).first;
    final totalCoins = (prof['total_coins'] as int) + req.coinsCollected;
    String? unlockedLevelId;
    final unlockedCodexTitles = <String>[];

    if (req.outcome == RunOutcome.victory) {
      final curProg = (await txn.query('level_progress',
              where: 'level_id = ?', whereArgs: [req.levelId]))
          .first;
      final bestScore = (curProg['best_score'] as int) > req.score
          ? (curProg['best_score'] as int)
          : req.score;
      final bestStars = (curProg['stars_earned'] as int) > req.starsEarned
          ? (curProg['stars_earned'] as int)
          : req.starsEarned;
      final bestTime =
          (curProg['best_time_remaining'] as int) > req.timeRemainingSec
              ? (curProg['best_time_remaining'] as int)
              : req.timeRemainingSec;

      await txn.update(
        'level_progress',
        {
          'is_unlocked': 1,
          'is_completed': 1,
          'stars_earned': bestStars,
          'best_score': bestScore,
          'best_time_remaining': bestTime,
          'completed_at': now,
        },
        where: 'level_id = ?',
        whereArgs: [req.levelId],
      );

      final nextId = seed.nextLevelId(req.levelId);
      if (nextId != null) {
        final nextProg = await txn.query('level_progress',
            where: 'level_id = ?', whereArgs: [nextId]);
        if (nextProg.isNotEmpty &&
            (nextProg.first['is_unlocked'] as int) == 0) {
          await txn.update(
            'level_progress',
            {'is_unlocked': 1},
            where: 'level_id = ?',
            whereArgs: [nextId],
          );
          unlockedLevelId = nextId;
        }
      }

      final codexRows = await txn.query(
        'cultural_codex',
        where: 'unlock_level_id = ? AND is_unlocked = 0',
        whereArgs: [req.levelId],
      );
      for (final cr in codexRows) {
        await txn.update(
          'cultural_codex',
          {'is_unlocked': 1},
          where: 'id = ?',
          whereArgs: [cr['id']],
        );
        unlockedCodexTitles.add(cr['title'] as String);
      }
    }

    final agg = (await txn.rawQuery('''
      SELECT COALESCE(SUM(stars_earned), 0) AS s_stars,
             COALESCE(SUM(best_score), 0) AS s_score
      FROM level_progress
    ''')).first;
    final newStars = (agg['s_stars'] as num).toInt();
    final newScore = (agg['s_score'] as num).toInt();

    await txn.update(
      'player_profiles',
      {
        'total_coins': totalCoins,
        'total_stars': newStars,
        'total_score': newScore,
        'updated_at': now,
      },
      where: 'id = 1',
    );

    return SaveRunResultDto(
      wasDuplicate: false,
      newTotalCoins: totalCoins,
      newTotalStars: newStars,
      newTotalScore: newScore,
      newlyUnlockedLevelId: unlockedLevelId,
      newlyUnlockedCodexTitles: unlockedCodexTitles,
    );
  });
}
