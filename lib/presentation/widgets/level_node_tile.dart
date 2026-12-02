import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../domain/models/game_models.dart';
import '../../theme/nusantara_theme.dart';
import 'difficulty_badge.dart';
import 'game_ui_widgets.dart';

class LevelNodeTile extends StatelessWidget {
  final LevelSummaryDto level;
  final bool compactGrid;
  final VoidCallback onTap;

  const LevelNodeTile({
    super.key,
    required this.level,
    this.compactGrid = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final locked = !level.isUnlocked;
    final isBoss = level.bossId != null;
    final diffMeta = DifficultyMeta.resolve(level.difficulty, isBoss: isBoss);

    final tile = InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(13),
      child: WoodPlaquePanel(
        borderRadius: 13,
        frameThickness: 3.0,
        highlighted: !locked && isBoss,
        overrideBg: locked ? const Color(0xFF3A2D24) : null,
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
        padding: EdgeInsets.symmetric(
          horizontal: compactGrid ? 3.5 : 9,
          vertical: compactGrid ? 3 : 7,
        ),
        child: compactGrid
            ? _buildCompactContent(locked, isBoss, diffMeta)
            : _buildWideContent(locked, isBoss, diffMeta),
      ),
    );

    if (!locked) return tile;
    return Opacity(
      opacity: 0.72,
      child: ColorFiltered(
        colorFilter: grayscaleMatrixFilter,
        child: tile,
      ),
    );
  }

  /// Computes the largest font size (6.0..9.8) at which [title] fits in at
  /// most 2 lines within [maxWidth] and [maxHeight] without breaking mid-word.
  static double _fitCompactTitleSize(
    String title,
    double maxWidth,
    double maxHeight,
    TextStyle inheritedStyle,
  ) {
    if (maxWidth <= 0) return 9.8;
    const baseSize = 9.8;
    const minSize = 6.0;
    final words = title.trim().split(RegExp(r'\s+'));
    final longestWord = words.fold<String>(
      '',
      (prev, w) => w.length > prev.length ? w : prev,
    );

    double size = baseSize;
    if (longestWord.isNotEmpty) {
      final wordPainter = TextPainter(
        text: TextSpan(
          text: longestWord,
          style: inheritedStyle.copyWith(
            fontSize: baseSize,
            fontWeight: FontWeight.w800,
            height: 1.08,
          ),
        ),
        maxLines: 1,
        textDirection: TextDirection.ltr,
      )..layout();
      if (wordPainter.width > maxWidth - 0.5) {
        size = (baseSize * (maxWidth - 1.0) / wordPainter.width)
            .clamp(minSize, baseSize);
      }
    }

    while (size > minSize) {
      final fullPainter = TextPainter(
        text: TextSpan(
          text: title,
          style: inheritedStyle.copyWith(
            fontSize: size,
            fontWeight: FontWeight.w800,
            height: 1.08,
          ),
        ),
        maxLines: 2,
        textAlign: TextAlign.center,
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: maxWidth);
      final fitsHeight =
          maxHeight <= 4 || fullPainter.height <= maxHeight - 1.5;
      if (!fullPainter.didExceedMaxLines &&
          fullPainter.width <= maxWidth &&
          fitsHeight) {
        break;
      }
      size = (size - 0.3).clamp(minSize, baseSize);
    }
    return size;
  }

  Widget _buildCompactContent(bool locked, bool isBoss, DifficultyMeta diff) {
    final mechIcons = level.mechanicTags
        .where((t) => t != 'Eksplorasi Klasik')
        .take(2)
        .toList();
    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                  decoration: BoxDecoration(
                    color: locked
                        ? NusantaraColors.obsidianPanel
                        : diff.color,
                    borderRadius: BorderRadius.circular(5),
                    border: Border.all(
                      color: NusantaraColors.inkOutline,
                      width: 1.1,
                    ),
                  ),
                  child: Text(
                    level.id,
                    style: NusantaraTheme.tabularNumber(
                      size: 9.5,
                      color: locked
                          ? NusantaraColors.textSubtleOnDark
                          : (isBoss ||
                                  diff.label == 'Ekstrem' ||
                                  diff.label == 'Sulit'
                              ? NusantaraColors.textOnDark
                              : NusantaraColors.inkOutline),
                    ),
                  ),
                ),
              ),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (locked)
                  const Icon(
                    LucideIcons.lock,
                    size: 11.5,
                    color: NusantaraColors.textSubtleOnDark,
                  )
                else ...[
                  for (final tag in mechIcons)
                    Padding(
                      padding: const EdgeInsets.only(right: 2),
                      child: Icon(
                        DifficultyMeta.iconForMechanic(tag),
                        size: 10.0,
                        color: NusantaraColors.woodBorderDark,
                      ),
                    ),
                  DifficultySvgBadge(meta: diff, size: 13.0),
                ],
              ],
            ),
          ],
        ),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final inherited = DefaultTextStyle.of(context).style;
              final fittedSize = _fitCompactTitleSize(
                level.title,
                constraints.maxWidth,
                constraints.maxHeight.isFinite ? constraints.maxHeight : 0,
                inherited,
              );
              return Center(
                child: Text(
                  level.title,
                  maxLines: 2,
                  softWrap: true,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: locked
                        ? NusantaraColors.textOnDark
                        : NusantaraColors.textOnParchment,
                    fontSize: fittedSize,
                    fontWeight: FontWeight.w800,
                    height: 1.08,
                  ),
                ),
              );
            },
          ),
        ),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                diff.label,
                maxLines: 1,
                style: TextStyle(
                  color: locked
                      ? NusantaraColors.textSubtleOnDark
                      : NusantaraColors.woodBorderDark,
                  fontSize: 8.8,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(width: 4),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: List.generate(3, (i) {
                  final earned = i < level.starsEarned;
                  return Icon(
                    Icons.star_rounded,
                    size: 12.0,
                    color: earned
                        ? const Color(0xFFD97706)
                        : const Color(0xFF9C8468),
                  );
                }),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildWideContent(bool locked, bool isBoss, DifficultyMeta diff) {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: locked ? NusantaraColors.obsidianPanel : diff.color,
            borderRadius: BorderRadius.circular(9),
            border: Border.all(
              color: NusantaraColors.inkOutline,
              width: 1.5,
            ),
          ),
          child: Center(
            child: locked
                ? const Icon(
                    LucideIcons.lock,
                    size: 16,
                    color: NusantaraColors.textSubtleOnDark,
                  )
                : Text(
                    level.id,
                    style: NusantaraTheme.tabularNumber(
                      size: 12.5,
                      color: (isBoss ||
                              diff.label == 'Ekstrem' ||
                              diff.label == 'Sulit')
                          ? NusantaraColors.textOnDark
                          : NusantaraColors.inkOutline,
                    ),
                  ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Row(
                children: [
                  Flexible(
                    child: Text(
                      level.title,
                      maxLines: 2,
                      softWrap: true,
                      overflow: TextOverflow.visible,
                      style: TextStyle(
                        color: locked
                            ? NusantaraColors.textOnDark
                            : NusantaraColors.textOnParchment,
                        fontSize: 11.8,
                        fontWeight: FontWeight.w800,
                        height: 1.12,
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  DifficultySvgBadge(meta: diff, size: 14),
                ],
              ),
              const SizedBox(height: 2),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  locked
                      ? '${diff.label} • ${level.biomeLabel} • Terkunci'
                      : '${diff.label} • ${level.biomeLabel} • Skor: ${level.bestScore}',
                  maxLines: 1,
                  style: TextStyle(
                    color: locked
                        ? NusantaraColors.textSubtleOnDark
                        : NusantaraColors.textMutedOnParchment,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 6),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(3, (i) {
            return Icon(
              Icons.star_rounded,
              size: 15,
              color: i < level.starsEarned
                  ? const Color(0xFFD97706)
                  : const Color(0xFF9C8468),
            );
          }),
        ),
      ],
    );
  }
}
