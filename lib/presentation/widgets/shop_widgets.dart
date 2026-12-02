import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../data/seed/edu_books_data.dart';
import '../../domain/models/game_models.dart';
import '../../services/audio_service.dart';
import '../../theme/nusantara_theme.dart';
import 'book_reader_dialog.dart';
import 'game_ui_widgets.dart';

class ShopTabButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool active;
  final VoidCallback onTap;

  const ShopTabButton({
    super.key,
    required this.label,
    required this.icon,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        constraints: const BoxConstraints(minHeight: 48),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(13),
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: active
                ? const [
                    NusantaraColors.goldBright,
                    NusantaraColors.goldPrimary,
                  ]
                : const [
                    NusantaraColors.woodHighlight,
                    NusantaraColors.woodBase,
                    NusantaraColors.woodBorderDark,
                  ],
          ),
          border: Border.all(
            color: active
                ? const Color(0xFFFFF8E7)
                : NusantaraColors.inkOutline,
            width: 2.0,
          ),
          boxShadow: [
            BoxShadow(
              color: active
                  ? NusantaraColors.goldDarkLip
                  : NusantaraColors.inkOutline,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 18,
              color: active
                  ? NusantaraColors.inkOutline
                  : NusantaraColors.textOnDark,
            ),
            const SizedBox(width: 8),
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  maxLines: 1,
                  style: TextStyle(
                    color: active
                        ? NusantaraColors.inkOutline
                        : NusantaraColors.textOnDark,
                    fontWeight: FontWeight.w800,
                    fontSize: 13.5,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class HeroShopCard extends StatelessWidget {
  final HeroDto hero;
  final int playerCoins;
  final AudioService audio;
  final VoidCallback onSelect;
  final VoidCallback onBuy;

  const HeroShopCard({
    super.key,
    required this.hero,
    required this.playerCoins,
    required this.audio,
    required this.onSelect,
    required this.onBuy,
  });

  @override
  Widget build(BuildContext context) {
    final canAfford = playerCoins >= hero.priceCoins;
    final btnLabel = hero.isActive
        ? 'Sedang Aktif'
        : hero.isUnlocked
            ? 'Pilih Ksatria'
            : canAfford
                ? 'Buka (${hero.priceCoins} Koin)'
                : 'Butuh ${hero.priceCoins - playerCoins} Koin';

    return WoodPlaquePanel(
      padding: const EdgeInsets.all(12),
      highlighted: hero.isActive,
      overrideBg: NusantaraColors.obsidianSurface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              NusantaraArtworkFrame(
                width: 64,
                height: 64,
                borderRadius: 11,
                backgroundColor: NusantaraColors.skyDeep,
                innerBorderColor: hero.isActive
                    ? NusantaraColors.goldBright
                    : const Color(0xFFFFF8E7),
                child: Image.asset(
                  hero.portraitAsset,
                  fit: BoxFit.cover,
                  filterQuality: FilterQuality.none,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      hero.name,
                      style: NusantaraTheme.displayTitle(size: 17),
                    ),
                    Text(
                      '${hero.tribeOrigin} • ${hero.skillName}',
                      style: const TextStyle(
                        color: NusantaraColors.textSubtleOnDark,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        _MiniStatChip(label: '${hero.baseHp} Hati'),
                        _MiniStatChip(
                          label: 'Lari ${(hero.speedMultiplier * 100).round()}%',
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            hero.description,
            style: const TextStyle(
              color: NusantaraColors.textOnDark,
              fontSize: 12,
              height: 1.38,
            ),
          ),
          const Spacer(),
          const SizedBox(height: 10),
          TactileWoodButton(
            label: btnLabel,
            icon: hero.isActive
                ? LucideIcons.check
                : hero.isUnlocked
                    ? LucideIcons.userCheck
                    : LucideIcons.coins,
            tone: hero.isActive
                ? TactileButtonTone.emerald
                : hero.isUnlocked
                    ? TactileButtonTone.gold
                    : (canAfford
                        ? TactileButtonTone.gold
                        : TactileButtonTone.wood),
            audio: audio,
            minHeight: 44,
            expanded: true,
            onPressed: hero.isActive ? null : (hero.isUnlocked ? onSelect : onBuy),
          ),
        ],
      ),
    );
  }
}

class PusakaShopCard extends StatelessWidget {
  final PusakaItemDto item;
  final int playerCoins;
  final AudioService audio;
  final VoidCallback onToggleEquip;
  final VoidCallback onBuy;
  final VoidCallback? onReadBook;

  const PusakaShopCard({
    super.key,
    required this.item,
    required this.playerCoins,
    required this.audio,
    required this.onToggleEquip,
    required this.onBuy,
    this.onReadBook,
  });

  @override
  Widget build(BuildContext context) {
    final isBook = item.effectType == 'edu_book';
    final canAfford = playerCoins >= item.priceCoins;
    final btnLabel = isBook
        ? (item.isOwned
            ? 'Baca Buku'
            : (canAfford
                ? 'Beli Buku (${item.priceCoins} Koin)'
                : 'Butuh ${item.priceCoins - playerCoins} Koin'))
        : (item.isOwned
            ? (item.isEquipped ? 'Terpasang (Lepas)' : 'Dimiliki (Pasang)')
            : (canAfford
                ? 'Beli (${item.priceCoins} Koin)'
                : 'Butuh ${item.priceCoins - playerCoins} Koin'));

    final equippedOrOwned = isBook ? item.isOwned : item.isEquipped;
    final pageCount = isBook ? getEduBookContent(item).pages.length : 0;
    return WoodPlaquePanel(
      padding: const EdgeInsets.all(10),
      highlighted: equippedOrOwned,
      overrideBg: NusantaraColors.obsidianSurface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              NusantaraArtworkFrame(
                width: 48,
                height: 48,
                borderRadius: 10,
                backgroundColor: NusantaraColors.obsidianPanel,
                innerBorderColor: equippedOrOwned
                    ? NusantaraColors.emeraldBright
                    : NusantaraColors.woodInnerBevel,
                padding: const EdgeInsets.all(4),
                child: Image.asset(
                  item.iconAsset,
                  filterQuality: FilterQuality.none,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      style: NusantaraTheme.displayTitle(size: 14.5)
                          .copyWith(height: 1.2),
                    ),
                    const SizedBox(height: 3),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          item.isOwned
                              ? (isBook
                                  ? 'Koleksi Pustaka'
                                  : 'Pusaka Dimiliki')
                              : '${item.priceCoins} Koin',
                          style: TextStyle(
                            color: item.isOwned
                                ? NusantaraColors.emeraldBright
                                : NusantaraColors.goldBright,
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        if (isBook)
                          _MiniStatChip(label: '$pageCount Lembar'),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            item.description,
            style: const TextStyle(
              color: NusantaraColors.textOnDark,
              fontSize: 12,
              height: 1.32,
            ),
          ),
          const Spacer(),
          const SizedBox(height: 8),
          TactileWoodButton(
            label: btnLabel,
            icon: isBook
                ? (item.isOwned ? LucideIcons.bookOpen : LucideIcons.coins)
                : (item.isOwned
                    ? (item.isEquipped
                        ? LucideIcons.shieldCheck
                        : LucideIcons.shield)
                    : LucideIcons.coins),
            tone: (isBook ? item.isOwned : item.isEquipped)
                ? TactileButtonTone.emerald
                : (item.isOwned || canAfford
                    ? TactileButtonTone.gold
                    : TactileButtonTone.wood),
            audio: audio,
            minHeight: 44,
            expanded: true,
            onPressed: item.isOwned
                ? (isBook ? onReadBook : onToggleEquip)
                : onBuy,
          ),
        ],
      ),
    );
  }
}

class _MiniStatChip extends StatelessWidget {
  final String label;
  const _MiniStatChip({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: NusantaraColors.obsidianPanel,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: NusantaraColors.inkOutline,
          width: 1.2,
        ),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: NusantaraColors.goldBright,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

void showBookReaderDialog(
  BuildContext context,
  PusakaItemDto book,
  AudioService audio,
) {
  audio.playSfx('sfx_click.wav', triggerHaptic: true);
  showDialog<void>(
    context: context,
    builder: (ctx) => BookReaderDialog(book: book, audio: audio),
  );
}
