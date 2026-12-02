import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../domain/models/game_models.dart';
import '../../theme/nusantara_theme.dart';
import 'game_ui_widgets.dart';

class CodexEntryCard extends StatelessWidget {
  final CodexEntryDto item;
  final VoidCallback onTap;

  const CodexEntryCard({
    super.key,
    required this.item,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final locked = !item.isUnlocked;
    final card = InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(15),
      child: WoodPlaquePanel(
        padding: const EdgeInsets.all(10),
        frameThickness: 4.0,
        borderRadius: 15,
        overrideBg: locked ? NusantaraColors.obsidianSurface : null,
        innerGradient: locked
            ? null
            : const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  NusantaraColors.parchmentLight,
                  NusantaraColors.parchmentEdge,
                ],
              ),
        child: Row(
          children: [
            NusantaraArtworkFrame(
              width: 78,
              height: double.infinity,
              borderRadius: 11,
              backgroundColor: locked
                  ? NusantaraColors.obsidianPanel
                  : NusantaraColors.parchmentMuted,
              padding: const EdgeInsets.all(5),
              child: Image.asset(
                item.imageAsset,
                fit: BoxFit.contain,
                filterQuality: FilterQuality.none,
              ),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          item.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: locked
                                ? NusantaraColors.textOnDark
                                : NusantaraColors.textOnParchment,
                            fontWeight: FontWeight.w900,
                            fontSize: 14.5,
                          ),
                        ),
                      ),
                      if (locked)
                        const Icon(
                          LucideIcons.lock,
                          size: 16,
                          color: NusantaraColors.goldBright,
                        ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    item.islandTribe,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: locked
                          ? NusantaraColors.goldBright
                          : NusantaraColors.woodBase,
                      fontWeight: FontWeight.w800,
                      fontSize: 11.5,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Expanded(
                    child: Text(
                      locked
                          ? 'Buka di Stage ${item.unlockLevelId}'
                          : item.summary,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: locked
                            ? NusantaraColors.textSubtleOnDark
                            : NusantaraColors.textMutedOnParchment,
                        fontSize: 12,
                        height: 1.35,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );

    if (!locked) return card;
    return Opacity(
      opacity: 0.72,
      child: ColorFiltered(
        colorFilter: grayscaleMatrixFilter,
        child: card,
      ),
    );
  }
}

class CodexDetailModal extends StatelessWidget {
  final CodexEntryDto item;
  const CodexDetailModal({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: NusantaraModalPanel(
        maxWidth: 520,
        headerTitle: item.isUnlocked ? item.title : 'Warisan Terkunci',
        headerSubtitle:
            item.isUnlocked ? '${item.category} • ${item.islandTribe}' : null,
        trailingHeaderAction: Tooltip(
          message: 'Tutup',
          child: Semantics(
            button: true,
            label: 'Tutup detail budaya',
            child: InkWell(
              onTap: () => Navigator.of(context).pop(),
              borderRadius: BorderRadius.circular(10),
              child: Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                child: Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        NusantaraColors.ribbonRedLight,
                        NusantaraColors.ribbonRed,
                      ],
                    ),
                    borderRadius: BorderRadius.circular(9),
                    border: Border.all(
                      color: NusantaraColors.inkOutline,
                      width: 1.8,
                    ),
                    boxShadow: const [
                      BoxShadow(
                        color: NusantaraColors.ribbonRedDark,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: const Icon(
                    LucideIcons.x,
                    size: 18,
                    color: NusantaraColors.textOnDark,
                  ),
                ),
              ),
            ),
          ),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 460),
          child: SingleChildScrollView(
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    NusantaraColors.parchmentLight,
                    NusantaraColors.parchmentEdge,
                  ],
                ),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: NusantaraColors.inkOutline,
                  width: 1.8,
                ),
              ),
              child: item.isUnlocked
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Center(
                          child: NusantaraArtworkFrame(
                            height: 140,
                            width: double.infinity,
                            borderRadius: 11,
                            backgroundColor: NusantaraColors.parchmentMuted,
                            padding: const EdgeInsets.all(10),
                            child: Image.asset(
                              item.imageAsset,
                              fit: BoxFit.contain,
                              filterQuality: FilterQuality.none,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          item.detailBody,
                          style: const TextStyle(
                            color: NusantaraColors.textOnParchment,
                            fontSize: 13.5,
                            height: 1.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    )
                  : Column(
                      children: [
                        const Icon(
                          LucideIcons.lock,
                          size: 46,
                          color: NusantaraColors.textMutedOnParchment,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Selesaikan Stage ${item.unlockLevelId} untuk membuka ensiklopedia "${item.title}".',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: NusantaraColors.textOnParchment,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
