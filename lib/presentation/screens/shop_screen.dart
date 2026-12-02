import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../data/repositories/game_repositories.dart';
import '../../domain/models/game_models.dart';
import '../../services/audio_service.dart';
import '../../theme/nusantara_theme.dart';
import '../widgets/game_ui_widgets.dart';
import '../widgets/screen_shell.dart';
import '../widgets/shop_widgets.dart';

class ShopScreen extends StatefulWidget {
  final ShopRepository shopRepo;
  final AudioService audio;

  const ShopScreen({
    super.key,
    required this.shopRepo,
    required this.audio,
  });

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> {
  int _tabIndex = 0;
  bool _loading = true;
  bool _submitting = false;
  String? _error;
  ShopOverviewDto? _overview;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final data = await widget.shopRepo.getShopOverview();
      if (!mounted) return;
      setState(() {
        _overview = data;
        _loading = false;
      });
    } catch (e) {
      debugPrint('ShopScreen load error: $e');
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'Gagal memuat etalase Toko Pusaka.';
      });
    }
  }

  Future<void> _confirmAndBuy({
    required String title,
    required int price,
    required Future<PurchaseResultDto> Function() action,
  }) async {
    if (_submitting) return;
    final coins = _overview?.totalCoins ?? 0;
    if (coins < price) {
      try {
        await action();
      } on InsufficientCoinsException catch (e) {
        if (!mounted) return;
        widget.audio.playSfx('sfx_hurt.wav');
        showNusantaraToast(context, e.toString(), isError: true);
      }
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        child: NusantaraModalPanel(
          maxWidth: 400,
          headerTitle: 'Konfirmasi Pembelian',
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Buka "$title" seharga $price Koin Nusantara?',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: NusantaraColors.textOnDark,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TactileWoodButton(
                      label: 'Batal',
                      tone: TactileButtonTone.wood,
                      audio: widget.audio,
                      onPressed: () => Navigator.of(ctx).pop(false),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TactileWoodButton(
                      label: 'Beli Sekarang',
                      tone: TactileButtonTone.emerald,
                      audio: widget.audio,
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
    if (confirmed != true) return;

    setState(() => _submitting = true);
    try {
      final res = await action();
      await widget.audio.playSfx('sfx_powerup.wav', triggerHaptic: true);
      await _load();
      if (!mounted) return;
      showNusantaraToast(
        context,
        '${res.itemName} berhasil dibuka! Sisa koin: ${res.remainingCoins}.',
      );
    } on InsufficientCoinsException catch (e) {
      if (!mounted) return;
      showNusantaraToast(context, e.toString(), isError: true);
    } on ValidationException catch (e) {
      if (!mounted) return;
      showNusantaraToast(context, e.message, isError: true);
    } catch (e) {
      debugPrint('Purchase error: $e');
      if (!mounted) return;
      showNusantaraToast(
        context,
        'Transaksi gagal diproses. Coba lagi.',
        isError: true,
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _selectHero(HeroDto hero) async {
    try {
      await widget.shopRepo.selectActiveHero(hero.id);
      await widget.audio.playSfx('sfx_click.wav', triggerHaptic: true);
      await _load();
      if (!mounted) return;
      showNusantaraToast(context, '${hero.name} dipilih sebagai ksatria aktif.');
    } catch (e) {
      debugPrint('Select hero error: $e');
      if (!mounted) return;
      showNusantaraToast(context, 'Gagal mengganti ksatria.', isError: true);
    }
  }

  Future<void> _togglePusaka(PusakaItemDto item) async {
    try {
      await widget.shopRepo.toggleEquipPusaka(item.id);
      await widget.audio.playSfx('sfx_click.wav', triggerHaptic: true);
      await _load();
    } catch (e) {
      debugPrint('Toggle pusaka error: $e');
      if (!mounted) return;
      showNusantaraToast(context, 'Gagal mengubah status pusaka.', isError: true);
    }
  }

  void _openBookReader(PusakaItemDto book) =>
      showBookReaderDialog(context, book, widget.audio);

  @override
  Widget build(BuildContext context) {
    return NusantaraScreenShell(
      title: 'Toko Pustaka & Ksatria',
      subtitle: 'Beli ksatria suku, pusaka sakti, dan buku edukasi Nusantara',
      coins: _overview?.totalCoins ?? 0,
      audio: widget.audio,
      child: _loading
          ? ListView(
              padding: const EdgeInsets.all(16),
              children: const [
                NusantaraShimmerBox(height: 110),
                SizedBox(height: 12),
                NusantaraShimmerBox(height: 110),
                SizedBox(height: 12),
                NusantaraShimmerBox(height: 110),
              ],
            )
          : _error != null
              ? NusantaraErrorState(
                  message: _error!,
                  audio: widget.audio,
                  onRetry: _load,
                )
              : Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 2, 16, 8),
                      child: Row(
                        children: [
                          Expanded(
                            child: ShopTabButton(
                              label: 'Ksatria Suku',
                              icon: LucideIcons.swords,
                              active: _tabIndex == 0,
                              onTap: () {
                                widget.audio.playSfx('sfx_click.wav');
                                setState(() => _tabIndex = 0);
                              },
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: ShopTabButton(
                              label: 'Pusaka Nusantara',
                              icon: LucideIcons.sparkles,
                              active: _tabIndex == 1,
                              onTap: () {
                                widget.audio.playSfx('sfx_click.wav');
                                setState(() => _tabIndex = 1);
                              },
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: ShopTabButton(
                              label: 'Buku Edukasi',
                              icon: LucideIcons.bookOpen,
                              active: _tabIndex == 2,
                              onTap: () {
                                widget.audio.playSfx('sfx_click.wav');
                                setState(() => _tabIndex = 2);
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 200),
                        child: switch (_tabIndex) {
                          0 => _buildHeroesGrid(),
                          1 => _buildPusakaGrid(booksOnly: false),
                          _ => _buildPusakaGrid(booksOnly: true),
                        },
                      ),
                    ),
                  ],
                ),
    );
  }

  Widget _buildHeroesGrid() {
    final heroes = _overview?.heroes ?? const [];
    if (heroes.isEmpty) {
      return NusantaraEmptyState(
        title: 'Belum Ada Ksatria',
        subtitle: 'Muat ulang toko untuk melihat daftar ksatria Nusantara.',
        ctaLabel: 'Muat Ulang',
        audio: widget.audio,
        onAction: _load,
      );
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final cols = constraints.maxWidth >= 960
            ? 3
            : (constraints.maxWidth >= 680 ? 2 : 1);
        return _ResponsiveCardRows(
          listKey: const ValueKey('heroes_grid'),
          cols: cols,
          itemCount: heroes.length,
          itemBuilder: (i) {
            final h = heroes[i];
            return HeroShopCard(
              hero: h,
              playerCoins: _overview?.totalCoins ?? 0,
              audio: widget.audio,
              onSelect: () => _selectHero(h),
              onBuy: () => _confirmAndBuy(
                title: h.name,
                price: h.priceCoins,
                action: () => widget.shopRepo.purchaseHero(h.id),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildPusakaGrid({required bool booksOnly}) {
    final allItems = _overview?.pusakaItems ?? const [];
    final items = allItems
        .where((e) => booksOnly
            ? e.effectType == 'edu_book'
            : e.effectType != 'edu_book')
        .toList();
    if (items.isEmpty) {
      return NusantaraEmptyState(
        title: booksOnly ? 'Belum Ada Buku Edukasi' : 'Belum Ada Pusaka',
        subtitle: booksOnly
            ? 'Muat ulang toko untuk melihat koleksi buku edukasi Nusantara.'
            : 'Muat ulang toko untuk melihat koleksi pusaka Nusantara.',
        ctaLabel: 'Muat Ulang',
        audio: widget.audio,
        onAction: _load,
      );
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final cols = constraints.maxWidth >= 700 ? 2 : 1;
        return _ResponsiveCardRows(
          listKey: ValueKey(booksOnly ? 'books_grid' : 'pusaka_grid'),
          cols: cols,
          itemCount: items.length,
          itemBuilder: (i) {
            final item = items[i];
            return PusakaShopCard(
              item: item,
              playerCoins: _overview?.totalCoins ?? 0,
              audio: widget.audio,
              onToggleEquip: () => _togglePusaka(item),
              onReadBook: () => _openBookReader(item),
              onBuy: () => _confirmAndBuy(
                title: item.name,
                price: item.priceCoins,
                action: () => widget.shopRepo.purchasePusaka(item.id),
              ),
            );
          },
        );
      },
    );
  }
}

class _ResponsiveCardRows extends StatelessWidget {
  final Key listKey;
  final int cols;
  final int itemCount;
  final Widget Function(int index) itemBuilder;

  const _ResponsiveCardRows({
    required this.listKey,
    required this.cols,
    required this.itemCount,
    required this.itemBuilder,
  });

  @override
  Widget build(BuildContext context) {
    final rowCount = (itemCount / cols).ceil();
    return ListView.separated(
      key: listKey,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      itemCount: rowCount,
      separatorBuilder: (_, _) => const SizedBox(height: 14),
      itemBuilder: (context, rowIndex) {
        final start = rowIndex * cols;
        if (cols == 1) {
          return IntrinsicHeight(child: itemBuilder(start));
        }
        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: List.generate(cols, (colIndex) {
              final idx = start + colIndex;
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(right: colIndex < cols - 1 ? 14 : 0),
                  child: idx < itemCount
                      ? itemBuilder(idx)
                      : const SizedBox.shrink(),
                ),
              );
            }),
          ),
        );
      },
    );
  }
}
