import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../data/repositories/game_repositories.dart';
import '../../domain/models/game_models.dart';
import '../../services/audio_service.dart';
import '../../theme/nusantara_theme.dart';
import '../widgets/codex_widgets.dart';
import '../widgets/game_ui_widgets.dart';
import '../widgets/screen_shell.dart';

class CodexScreen extends StatefulWidget {
  final CodexRepository codexRepo;
  final LeaderboardRepository leaderboardRepo;
  final AudioService audio;

  const CodexScreen({
    super.key,
    required this.codexRepo,
    required this.leaderboardRepo,
    required this.audio,
  });

  @override
  State<CodexScreen> createState() => _CodexScreenState();
}

class _CodexScreenState extends State<CodexScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  int? _worldFilter;
  CodexSort _sort = CodexSort.unlockedFirst;
  bool _loading = true;
  String? _error;
  List<CodexEntryDto> _entries = [];
  int _coins = 0;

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
      final list = await widget.codexRepo.queryCodex(
        worldId: _worldFilter,
        searchQuery: _searchCtrl.text,
        sort: _sort,
      );
      final sum = await widget.leaderboardRepo.getPlayerSummary();
      if (!mounted) return;
      setState(() {
        _entries = list;
        _coins = sum.totalCoins;
        _loading = false;
      });
    } catch (e) {
      debugPrint('CodexScreen load error: $e');
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'Gagal memuat Pustaka Budaya Nusantara.';
      });
    }
  }

  void _resetFilters() {
    _searchCtrl.clear();
    setState(() {
      _worldFilter = null;
      _sort = CodexSort.unlockedFirst;
    });
    _load();
  }

  void _openDetailModal(CodexEntryDto item) {
    widget.audio.playSfx('sfx_click.wav', triggerHaptic: true);
    showDialog<void>(
      context: context,
      builder: (ctx) => CodexDetailModal(item: item),
    );
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return NusantaraScreenShell(
      title: 'Pustaka Budaya Nusantara',
      subtitle: 'Ensiklopedia suku, rumah adat, dan pusaka Indonesia',
      coins: _coins,
      audio: widget.audio,
      child: Column(
        children: [
          _buildToolbar(),
          Expanded(
            child: _loading
                ? ListView(
                    padding: const EdgeInsets.all(16),
                    children: const [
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
                    : _entries.isEmpty
                        ? Padding(
                            padding: const EdgeInsets.all(16),
                            child: NusantaraEmptyState(
                              title: 'Belum Ada Catatan Budaya yang Cocok',
                              subtitle:
                                  'Coba kata kunci lain atau reset filter pulau untuk melihat semua warisan.',
                              ctaLabel: 'Reset Filter',
                              audio: widget.audio,
                              onAction: _resetFilters,
                            ),
                          )
                        : LayoutBuilder(
                            builder: (context, c) {
                              final cols = c.maxWidth >= 920
                                  ? 3
                                  : (c.maxWidth >= 600 ? 2 : 1);
                              return GridView.builder(
                                padding:
                                    const EdgeInsets.fromLTRB(16, 4, 16, 24),
                                gridDelegate:
                                    SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: cols,
                                  crossAxisSpacing: 12,
                                  mainAxisSpacing: 12,
                                  mainAxisExtent: 146,
                                ),
                                itemCount: _entries.length,
                                itemBuilder: (context, i) => CodexEntryCard(
                                  item: _entries[i],
                                  onTap: () => _openDetailModal(_entries[i]),
                                ),
                              );
                            },
                          ),
          ),
        ],
      ),
    );
  }

  Widget _buildToolbar() {
    final chips = <(int?, String)>[
      (null, 'Semua'),
      (1, 'Sumatra'),
      (2, 'Jawa'),
      (3, 'Toraja'),
      (4, 'Bali'),
      (5, 'Borneo'),
      (6, 'Papua'),
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 6),
      child: WoodPlaquePanel(
        overrideBg: NusantaraColors.obsidianSurface,
        padding: const EdgeInsets.all(8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            LayoutBuilder(
              builder: (context, c) {
                final isWide = c.maxWidth >= 640;
                final searchField = Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Cari Budaya, Rumah Adat, atau Suku',
                      style: TextStyle(
                        color: NusantaraColors.textSubtleOnDark,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _searchCtrl,
                      onChanged: (_) => _load(),
                      style: const TextStyle(
                        color: NusantaraColors.textOnParchment,
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: NusantaraColors.parchmentBg,
                        hintText: 'Contoh: Tongkonan, Subak, Keris...',
                        hintStyle: const TextStyle(
                          color: NusantaraColors.textMutedOnParchment,
                        ),
                        prefixIcon: const Icon(
                          LucideIcons.search,
                          color: NusantaraColors.woodBorderDark,
                          size: 18,
                        ),
                        suffixIcon: _searchCtrl.text.isNotEmpty
                            ? IconButton(
                                onPressed: () {
                                  _searchCtrl.clear();
                                  _load();
                                },
                                icon: const Icon(
                                  LucideIcons.x,
                                  color: NusantaraColors.woodBorderDark,
                                  size: 18,
                                ),
                              )
                            : null,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(11),
                          borderSide: const BorderSide(
                            color: NusantaraColors.inkOutline,
                            width: 1.8,
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(11),
                          borderSide: const BorderSide(
                            color: NusantaraColors.inkOutline,
                            width: 1.8,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(11),
                          borderSide: const BorderSide(
                            color: NusantaraColors.goldBright,
                            width: 2.0,
                          ),
                        ),
                      ),
                    ),
                  ],
                );

                final sortDropdown = LabeledWoodDropdown<CodexSort>(
                  label: 'Urutkan',
                  value: _sort,
                  items: const [
                    DropdownMenuItem(
                      value: CodexSort.unlockedFirst,
                      child: Text('Terbuka Dulu'),
                    ),
                    DropdownMenuItem(
                      value: CodexSort.titleAsc,
                      child: Text('Judul A–Z'),
                    ),
                    DropdownMenuItem(
                      value: CodexSort.worldOrder,
                      child: Text('Urutan Pulau'),
                    ),
                  ],
                  onChanged: (v) {
                    if (v == null) return;
                    setState(() => _sort = v);
                    _load();
                  },
                );

                if (isWide) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(flex: 3, child: searchField),
                      const SizedBox(width: 12),
                      Expanded(flex: 2, child: sortDropdown),
                    ],
                  );
                }
                return Column(
                  children: [
                    searchField,
                    const SizedBox(height: 10),
                    sortDropdown,
                  ],
                );
              },
            ),
            const SizedBox(height: 10),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: chips.map((c) {
                  final active = _worldFilter == c.$1;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: NusantaraTactileChip(
                      label: c.$2,
                      active: active,
                      minHeight: 40,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      fontSize: 12.5,
                      onTap: () {
                        widget.audio.playSfx('sfx_click.wav');
                        setState(() => _worldFilter = c.$1);
                        _load();
                      },
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
