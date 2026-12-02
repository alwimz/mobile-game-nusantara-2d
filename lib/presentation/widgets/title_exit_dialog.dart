import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../services/audio_service.dart';
import '../../theme/nusantara_theme.dart';
import 'game_ui_widgets.dart';
import 'title_cards_and_footer.dart';

/// Unified Nusantara wood-plaque confirmation dialog when tapping Keluar on Home.
Future<bool?> showTitleExitDialog(BuildContext context, AudioService audio) {
  return showDialog<bool>(
    context: context,
    builder: (ctx) => Dialog(
      backgroundColor: Colors.transparent,
      child: NusantaraModalPanel(
        maxWidth: 420,
        headerTitle: 'Keluar Permainan?',
        headerSubtitle: 'Petualangan Nusantara',
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              LucideIcons.logOut,
              size: 36,
              color: Color(0xFFFCA5A5),
            ),
            const SizedBox(height: 10),
            const Text(
              'Seluruh progres, koin, dan bintang petualangan Anda sudah tersimpan aman secara lokal.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: NusantaraColors.textOnDark,
                fontSize: 13.5,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TactileWoodButton(
                    label: 'Batal',
                    tone: TactileButtonTone.wood,
                    audio: audio,
                    expanded: true,
                    onPressed: () => Navigator.of(ctx).pop(false),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TactileWoodButton(
                    label: 'Keluar',
                    icon: LucideIcons.logOut,
                    tone: TactileButtonTone.crimson,
                    audio: audio,
                    expanded: true,
                    onPressed: () => Navigator.of(ctx).pop(true),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

/// Three primary Home feature cards arranged in a clean horizontal row.
class HomeFeatureCardsRow extends StatelessWidget {
  final int highlightedCard;
  final Animation<double> bounceAnimation;
  final double scale;
  final VoidCallback onOpenWorldMap;
  final VoidCallback onOpenShop;
  final VoidCallback onOpenCodex;

  const HomeFeatureCardsRow({
    super.key,
    required this.highlightedCard,
    required this.bounceAnimation,
    required this.scale,
    required this.onOpenWorldMap,
    required this.onOpenShop,
    required this.onOpenCodex,
  });

  @override
  Widget build(BuildContext context) {
    final gap = (16 * scale).clamp(11.0, 24.0);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: HomeFeatureCard(
            title: 'Pilih Pulau',
            subtitle: 'Jelajahi berbagai pulau di Indonesia',
            imageAsset: 'assets/images/ui/card_home_pilih_pulau.png',
            ribbonKind: HomeRibbonIconKind.map,
            isHighlighted: highlightedCard == 0,
            bounceAnimation: bounceAnimation,
            scale: scale,
            onTap: onOpenWorldMap,
          ),
        ),
        SizedBox(width: gap),
        Expanded(
          child: HomeFeatureCard(
            title: 'Toko Pustaka',
            subtitle: 'Beli buku & akses konten edukasi',
            imageAsset: 'assets/images/ui/card_home_toko_pustaka.png',
            ribbonKind: HomeRibbonIconKind.book,
            isHighlighted: highlightedCard == 1,
            bounceAnimation: bounceAnimation,
            scale: scale,
            onTap: onOpenShop,
          ),
        ),
        SizedBox(width: gap),
        Expanded(
          child: HomeFeatureCard(
            title: 'Pusaka Budaya',
            subtitle: 'Koleksi dan pelajari warisan budaya Indonesia',
            imageAsset: 'assets/images/ui/card_home_pusaka_budaya.png',
            ribbonKind: HomeRibbonIconKind.gunungan,
            isHighlighted: highlightedCard == 2,
            bounceAnimation: bounceAnimation,
            scale: scale,
            onTap: onOpenCodex,
          ),
        ),
      ],
    );
  }
}
