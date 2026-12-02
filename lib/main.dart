import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import 'data/local/game_database.dart';
import 'data/local/seed_loader.dart';
import 'data/local/web_local_store.dart';
import 'data/repositories/game_repositories.dart';
import 'presentation/screens/title_screen.dart';
import 'services/audio_service.dart';
import 'theme/nusantara_theme.dart';

Future<GameDatabase> _initDatabaseSafely() async {
  final primaryDb = GameDatabase.createDefault();
  try {
    await primaryDb.init().timeout(const Duration(seconds: 6));
    return primaryDb;
  } catch (e, stack) {
    debugPrint('Primary DB init failed, falling back to local prefs store: $e\n$stack');
    final fallbackDb = GameDatabase.withAdapter(
      WebLocalStore(seedLoader: SeedLoader()),
    );
    try {
      await fallbackDb.init().timeout(const Duration(seconds: 6));
    } catch (fallbackErr) {
      debugPrint('Fallback store init failed: $fallbackErr');
    }
    return fallbackDb;
  }
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;
  if (!kIsWeb) {
    try {
      await SystemChrome.setPreferredOrientations(const [
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ]);
      await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    } catch (e) {
      debugPrint('Orientation lock skipped: $e');
    }
  }
  final db = await _initDatabaseSafely();
  final audio = AudioService();
  runApp(NusantaraQuestApp(db: db, audio: audio));
}

class NusantaraQuestApp extends StatelessWidget {
  final GameDatabase db;
  final AudioService audio;

  const NusantaraQuestApp({
    super.key,
    required this.db,
    required this.audio,
  });

  @override
  Widget build(BuildContext context) {
    final campaignRepo = CampaignRepository(db.adapter);
    final shopRepo = ShopRepository(db.adapter);
    final codexRepo = CodexRepository(db.adapter);
    final leaderboardRepo = LeaderboardRepository(db.adapter);
    final settingsRepo = SettingsRepository(db.adapter);

    return MaterialApp(
      title: 'Petualangan Nusantara',
      debugShowCheckedModeBanner: false,
      theme: NusantaraTheme.build(),
      home: TitleScreen(
        campaignRepo: campaignRepo,
        shopRepo: shopRepo,
        codexRepo: codexRepo,
        leaderboardRepo: leaderboardRepo,
        settingsRepo: settingsRepo,
        audio: audio,
      ),
    );
  }
}
