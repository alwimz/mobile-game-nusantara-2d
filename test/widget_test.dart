import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:nusantara_quest/data/local/game_database.dart';
import 'package:nusantara_quest/data/local/seed_loader.dart';
import 'package:nusantara_quest/data/local/web_local_store.dart';
import 'package:nusantara_quest/data/repositories/game_repositories.dart';
import 'package:nusantara_quest/domain/models/game_models.dart';
import 'package:nusantara_quest/game/game_engine.dart';
import 'package:nusantara_quest/main.dart';
import 'package:nusantara_quest/presentation/screens/leaderboard_screen.dart';
import 'package:nusantara_quest/presentation/screens/settings_screen.dart';
import 'package:nusantara_quest/presentation/screens/shop_screen.dart';
import 'package:nusantara_quest/presentation/widgets/gameplay_hud.dart';
import 'package:nusantara_quest/presentation/widgets/gameplay_modals.dart';
import 'package:nusantara_quest/services/audio_service.dart';
import 'package:nusantara_quest/theme/nusantara_theme.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  Future<GameDatabase> createTestDb(WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final store = WebLocalStore(seedLoader: SeedLoader());
    final db = GameDatabase.withAdapter(store);
    await tester.runAsync(() => db.init());
    return db;
  }

  Future<void> pumpFrames(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump(const Duration(milliseconds: 200));
  }

  testWidgets(
      'TitleScreen renders cleanly in Horizontal 844x390 and 1280x800 with developer credit',
      (tester) async {
    final db = await createTestDb(tester);
    final audio = AudioService(enabled: false);

    // 1. Mobile Landscape 844x390 (Primary Horizontal-Only profile)
    tester.view.physicalSize = const Size(844, 390);
    tester.view.devicePixelRatio = 1.0;
    await tester.pumpWidget(NusantaraQuestApp(db: db, audio: audio));
    await pumpFrames(tester);

    expect(
      find.bySemanticsLabel(
        'Petualangan Nusantara - Jelajahi Keindahan Indonesia',
      ),
      findsOneWidget,
    );
    expect(find.text('Pilih Pulau'), findsOneWidget);
    expect(find.text('Toko Pustaka'), findsOneWidget);
    expect(find.text('Pusaka Budaya'), findsOneWidget);
    expect(find.text('Pengaturan'), findsOneWidget);
    expect(find.text('Leaderboard'), findsOneWidget);
    expect(find.text('Keluar'), findsOneWidget);
    expect(find.text('DEPELOPER BY MUH ALWI SYAHRIR'), findsOneWidget);

    // Verify unified NusantaraModalPanel Exit dialog
    await tester.tap(find.text('Keluar'));
    await pumpFrames(tester);
    expect(find.text('Keluar Permainan?'), findsOneWidget);
    expect(find.text('Batal'), findsOneWidget);
    await tester.tap(find.text('Batal'));
    await pumpFrames(tester);
    expect(find.text('Keluar Permainan?'), findsNothing);

    // 2. Wide Landscape 1280x800, 1024x768, 1440x900 & Portrait 390x844
    for (final viewport in const [
      Size(1024, 768),
      Size(1280, 800),
      Size(1440, 900),
      Size(390, 844),
    ]) {
      tester.view.physicalSize = viewport;
      await pumpFrames(tester);
      expect(find.text('Pilih Pulau'), findsOneWidget);
      expect(find.text('DEPELOPER BY MUH ALWI SYAHRIR'), findsOneWidget);
    }

    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  testWidgets('Navigates to WorldMap and Codex Empty State in Horizontal 844x390',
      (tester) async {
    final db = await createTestDb(tester);
    final audio = AudioService(enabled: false);

    tester.view.physicalSize = const Size(844, 390);
    tester.view.devicePixelRatio = 1.0;
    await tester.pumpWidget(NusantaraQuestApp(db: db, audio: audio));
    await pumpFrames(tester);

    // Open World Map
    await tester.tap(find.text('Pilih Pulau'));
    await pumpFrames(tester);
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Peta Dunia Nusantara'), findsOneWidget);
    expect(find.text('6 Pulau • Ketuk pin untuk pilih stage'), findsOneWidget);
    expect(find.text('Ranah Sumatra & Danau Toba'), findsOneWidget);
    expect(find.text('Lembah Harau Minang'), findsOneWidget);
    expect(find.text('Borneo'), findsOneWidget);
    expect(find.text('Papua'), findsOneWidget);

    // Tap Borneo pin -> switches to separated Borneo world
    await tester.tap(find.text('Borneo'));
    await pumpFrames(tester);
    expect(find.text('Rimba Borneo & Sungai Kapuas'), findsOneWidget);
    expect(find.text('Desa Betang Dayak'), findsOneWidget);

    // Tap Papua pin -> switches to separated Papua world
    await tester.tap(find.text('Papua'));
    await pumpFrames(tester);
    expect(find.text('Lembah Baliem & Jayawijaya'), findsOneWidget);
    expect(find.text('Lembah Baliem'), findsOneWidget);

    // Open StagePreviewSheet on 6-1 Lembah Baliem (locked initially) -> shows biome strip, difficulty & tags
    await tester.tap(find.text('Lembah Baliem'));
    await pumpFrames(tester);
    expect(find.text('Level 6-1: Lembah Baliem'), findsOneWidget);
    expect(find.text('Mudah'), findsWidgets);
    expect(find.text('Selesaikan Level Sebelumnya'), findsOneWidget);
    await tester.tapAt(const Offset(10, 10));
    await pumpFrames(tester);

    // Switch back to Sumatra & open unlocked 1-1 Lembah Harau Minang -> shows 'Mulai Petualangan'
    await tester.tap(find.text('1. Pulau Sumatra'));
    await pumpFrames(tester);
    await tester.tap(find.text('Lembah Harau Minang'));
    await pumpFrames(tester);
    expect(find.text('Level 1-1: Lembah Harau Minang'), findsOneWidget);
    expect(find.text('Mulai Petualangan'), findsOneWidget);
    await tester.tapAt(const Offset(10, 10));
    await pumpFrames(tester);

    // Back to Title
    await tester.pageBack();
    await pumpFrames(tester);
    await tester.pump(const Duration(milliseconds: 300));

    // Open Toko Pustaka & verify 3 tabs + Sutan Muda Sumatra + Buku Edukasi
    await tester.tap(find.text('Toko Pustaka'));
    await pumpFrames(tester);
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Ksatria Suku'), findsOneWidget);
    expect(find.text('Pusaka Nusantara'), findsOneWidget);
    expect(find.text('Buku Edukasi'), findsOneWidget);
    expect(find.text('Sutan Muda'), findsOneWidget);
    await tester.tap(find.text('Buku Edukasi'));
    await pumpFrames(tester);
    expect(
      find.text('Buku: Arsitektur Rumah Gadang & Jam Gadang'),
      findsOneWidget,
    );

    // Back to Title
    await tester.pageBack();
    await pumpFrames(tester);
    await tester.pump(const Duration(milliseconds: 300));

    // Open Codex & test Empty State
    await tester.tap(find.text('Pusaka Budaya'));
    await pumpFrames(tester);
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Pustaka Budaya Nusantara'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'TidakAdaBudayaXYZ');
    await pumpFrames(tester);
    expect(find.text('Belum Ada Catatan Budaya yang Cocok'), findsOneWidget);
    expect(find.text('Reset Filter'), findsOneWidget);

    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  testWidgets(
      'Leaderboard pagination, Settings audio card, and GameplayHud render with zero overflow at 390x844 and 844x390',
      (tester) async {
    final db = await createTestDb(tester);
    final audio = AudioService(enabled: false);
    final campaignRepo = CampaignRepository(db.adapter);
    final leaderboardRepo = LeaderboardRepository(db.adapter);
    final settingsRepo = SettingsRepository(db.adapter);

    // Seed 12 runs so pagination bar renders
    await tester.runAsync(() async {
      for (var i = 0; i < 12; i++) {
        await campaignRepo.recordRunOutcome(SaveRunRequestDto(
          runId: 'widget-run-$i',
          levelId: '3-1',
          heroId: 'hero_toraja',
          score: 2350 + i * 100,
          coinsCollected: 20,
          starsEarned: 3,
          timeRemainingSec: 210,
          outcome: RunOutcome.victory,
        ));
      }
    });

    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;

    // 1. LeaderboardScreen Portrait 390x844
    await tester.pumpWidget(MaterialApp(
      theme: NusantaraTheme.build(),
      home: LeaderboardScreen(
        leaderboardRepo: leaderboardRepo,
        audio: audio,
      ),
    ));
    await pumpFrames(tester);
    await tester.scrollUntilVisible(
      find.text('Halaman 1 dari 2'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await pumpFrames(tester);
    expect(find.text('Halaman 1 dari 2'), findsOneWidget);
    expect(find.text('Sebelumnya'), findsOneWidget);
    expect(find.text('Berikutnya'), findsOneWidget);

    // 2. SettingsScreen Horizontal 844x390 with developer credit
    tester.view.physicalSize = const Size(844, 390);
    await tester.pumpWidget(MaterialApp(
      theme: NusantaraTheme.build(),
      home: SettingsScreen(
        settingsRepo: settingsRepo,
        leaderboardRepo: leaderboardRepo,
        audio: audio,
      ),
    ));
    await pumpFrames(tester);
    expect(find.text('Volume Musik Latar (BGM)'), findsOneWidget);
    expect(find.text('Volume Efek Suara (SFX)'), findsOneWidget);
    expect(find.text('DEPELOPER BY MUH ALWI SYAHRIR'), findsOneWidget);

    // 3. GameplayHud Portrait 390x844 & Landscape 844x390
    final seed = await tester.runAsync(() => SeedLoader().load());
    final lvl = seed!.levels.firstWhere((l) => l.id == '3-1');
    final shop = await tester.runAsync(() => ShopRepository(db.adapter).getShopOverview());
    final engine = GameEngine(
      level: lvl,
      hero: shop!.heroes.first,
      equippedPusaka: const [
        PusakaItemDto(
          id: 'p1',
          name: 'Jimat Hati',
          description: '+1 HP',
          effectType: 'max_hp_bonus',
          effectValue: 1,
          priceCoins: 100,
          iconAsset: 'assets/images/props/heart_pixel.png',
          isOwned: true,
          isEquipped: true,
        ),
      ],
    );
    engine.score = 2350;
    engine.coinsCollected = 125;

    await tester.pumpWidget(MaterialApp(
      theme: NusantaraTheme.build(),
      home: Scaffold(
        body: GameplayHud(
          engine: engine,
          controlSize: ControlSize.large,
          onPause: () {},
          onLeftChanged: (_) {},
          onRightChanged: (_) {},
          onJumpChanged: (_) {},
          onFirePressed: () {},
        ),
      ),
    ));
    await pumpFrames(tester);
    expect(find.text('Level 3-1'), findsOneWidget);
    expect(find.text('Toraja Land'), findsOneWidget);
    expect(find.text('Skor : 002350'), findsOneWidget);

    tester.view.physicalSize = const Size(844, 390);
    await pumpFrames(tester);
    expect(find.text('Toraja Land'), findsOneWidget);

    // 4. GameplayPauseModal renders cleanly in 844x390 and 390x844
    await tester.pumpWidget(MaterialApp(
      theme: NusantaraTheme.build(),
      home: Scaffold(
        body: GameplayPauseModal(
          audio: audio,
          levelTitle: 'Level 3-1: Toraja Land',
          onResume: () {},
          onRestart: () {},
          onToggleMute: () {},
          onExit: () {},
        ),
      ),
    ));
    await pumpFrames(tester);
    expect(find.text('Petualangan Dijeda'), findsOneWidget);
    expect(find.text('Level 3-1: Toraja Land'), findsOneWidget);
    expect(find.text('Lanjutkan'), findsOneWidget);
    expect(find.text('Ulangi Stage'), findsOneWidget);
    expect(find.text('Keluar ke Peta'), findsOneWidget);

    tester.view.physicalSize = const Size(390, 844);
    await pumpFrames(tester);
    expect(find.text('Petualangan Dijeda'), findsOneWidget);

    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  testWidgets(
      'Shop Buku Edukasi displays full descriptions and opens multi-page reader across 844x390 and 390x844',
      (tester) async {
    final db = await createTestDb(tester);
    final audio = AudioService(enabled: false);
    final campaignRepo = CampaignRepository(db.adapter);
    final shopRepo = ShopRepository(db.adapter);

    // Earn coins from a run and purchase the Sumatra book
    await tester.runAsync(() async {
      await campaignRepo.recordRunOutcome(const SaveRunRequestDto(
        runId: 'book-test-coins',
        levelId: '1-1',
        heroId: 'hero_sumatra',
        score: 1200,
        coinsCollected: 100,
        starsEarned: 3,
        timeRemainingSec: 220,
        outcome: RunOutcome.victory,
      ));
      await shopRepo.purchasePusaka('buku_arsitektur_sumatra');
    });

    for (final viewport in const [Size(844, 390), Size(390, 844)]) {
      tester.view.physicalSize = viewport;
      tester.view.devicePixelRatio = 1.0;

      await tester.pumpWidget(MaterialApp(
        theme: NusantaraTheme.build(),
        home: ShopScreen(shopRepo: shopRepo, audio: audio),
      ));
      await pumpFrames(tester);

      await tester.tap(find.text('Buku Edukasi'));
      await pumpFrames(tester);

      // Verify full untruncated description renders (no ellipsis cutting off text)
      expect(
        find.text(
          'Kitab edukasi budaya Minangkabau tentang filosofi atap gonjong tanduk kerbau, pasak kayu tahan gempa, dan sejarah menara Jam Gadang di Bukittinggi.',
        ),
        findsOneWidget,
      );
      expect(find.text('5 Lembar'), findsWidgets);
      final readBtn = find.text('Baca Buku');
      expect(readBtn, findsOneWidget);

      // Open multi-page BookReaderDialog
      await tester.ensureVisible(readBtn);
      await pumpFrames(tester);
      await tester.tap(readBtn);
      await pumpFrames(tester);
      expect(find.textContaining('Lembar 1 dari 5'), findsOneWidget);
      expect(find.text('Mengenal Rumah Gadang Minangkabau'), findsOneWidget);

      // Flip to page 2
      await tester.tap(find.text('Berikutnya'));
      await pumpFrames(tester);
      expect(find.textContaining('Lembar 2 dari 5'), findsOneWidget);
      expect(
        find.text('Pasak Kayu & Fondasi Batu Tahan Gempa'),
        findsOneWidget,
      );

      // Jump directly to page 5 and finish reading
      await tester.tap(find.text('5'));
      await pumpFrames(tester);
      expect(find.textContaining('Lembar 5 dari 5'), findsOneWidget);
      expect(find.text('Selesai Baca'), findsOneWidget);

      await tester.tap(find.text('Selesai Baca'));
      await pumpFrames(tester);
      expect(find.text('Selesai Baca'), findsNothing);
    }

    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}
