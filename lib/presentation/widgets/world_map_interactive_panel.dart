import 'package:flutter/material.dart';

import '../../domain/models/game_models.dart';
import '../../theme/nusantara_theme.dart';
import 'game_ui_widgets.dart';
import 'world_map_components.dart';

class WorldMapInteractivePanel extends StatelessWidget {
  final List<WorldWithLevelsDto> worlds;
  final int activeWorldId;
  final ValueChanged<int> onSelectWorld;

  const WorldMapInteractivePanel({
    super.key,
    required this.worlds,
    required this.activeWorldId,
    required this.onSelectWorld,
  });

  @override
  Widget build(BuildContext context) {
    final activeItem = worlds.firstWhere(
      (w) => w.world.id == activeWorldId,
      orElse: () => worlds.first,
    );

    return WoodPlaquePanel(
      padding: const EdgeInsets.all(6),
      frameThickness: 4.5,
      borderRadius: 16,
      overrideBg: NusantaraColors.obsidianSurface,
      child: LayoutBuilder(
        builder: (context, panelConstraints) {
          final showRibbonHeader = panelConstraints.maxHeight >= 310;
          final tallDesktopPanel = panelConstraints.maxHeight >= 360;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (showRibbonHeader) ...[
                const Center(
                  child: NusantaraFoldedRibbon(
                    title: 'Peta Kepulauan Nusantara',
                    height: 28,
                    fontSize: 12.5,
                  ),
                ),
                const SizedBox(height: 6),
              ],
              Expanded(
                child: NusantaraArtworkFrame(
                  borderRadius: 11,
                  backgroundColor: NusantaraColors.mapOceanBase,
                  innerBorderColor: NusantaraColors.woodInnerBevel,
                  child: LayoutBuilder(
                    builder: (context, c) {
                      const mapAspectSize = Size(1376, 768);
                      final containerSize = Size(c.maxWidth, c.maxHeight);
                      final fitted = applyBoxFit(
                        BoxFit.contain,
                        mapAspectSize,
                        containerSize,
                      );
                      final imageRect = Alignment.center.inscribe(
                        fitted.destination,
                        Offset.zero & containerSize,
                      );
                      final compact = c.maxHeight < 245 || c.maxWidth < 430;
                      final hasVerticalOceanBands = imageRect.top > 2.0 &&
                          imageRect.bottom < c.maxHeight - 2.0;

                      return Stack(
                        fit: StackFit.expand,
                        children: [
                          const DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  NusantaraColors.mapOceanBase,
                                  Color(0xFF099BC0),
                                  NusantaraColors.mapOceanDeep,
                                ],
                              ),
                            ),
                          ),
                          const CustomPaint(
                            painter: NusantaraOceanRipplePainter(),
                          ),
                          Positioned.fromRect(
                            rect: imageRect,
                            child: Image.asset(
                              'assets/images/world_map_nusantara.png',
                              fit: BoxFit.fill,
                              cacheWidth: 1100,
                              filterQuality: FilterQuality.none,
                            ),
                          ),
                          if (hasVerticalOceanBands) ...[
                            _OceanBandFeather(
                              left: imageRect.left,
                              right: c.maxWidth - imageRect.right,
                              top: (imageRect.top - 2).clamp(0.0, c.maxHeight),
                              isTop: true,
                            ),
                            _OceanBandFeather(
                              left: imageRect.left,
                              right: c.maxWidth - imageRect.right,
                              top: (imageRect.bottom - 8)
                                  .clamp(0.0, c.maxHeight),
                              isTop: false,
                            ),
                          ],
                          ...worlds.map((item) {
                            final w = item.world;
                            final pos = pinPositionForWorld(w);
                            final active = w.id == activeWorldId;
                            final label = shortLabelForWorld(w);
                            final pinW = compact ? 60.0 : 72.0;
                            final pinH = compact ? 22.0 : 25.0;
                            final rawX =
                                imageRect.left + pos.dx * imageRect.width;
                            final rawY =
                                imageRect.top + pos.dy * imageRect.height;
                            final left = (rawX - pinW / 2).clamp(
                              4.0,
                              (c.maxWidth - pinW - 4).clamp(4.0, 2000.0),
                            );
                            final top = (rawY - pinH / 2 + (compact ? 6 : 8))
                                .clamp(
                              4.0,
                              (c.maxHeight - pinH - 4).clamp(4.0, 2000.0),
                            );

                            return Positioned(
                              left: left,
                              top: top,
                              child: WorldMapIslandPin(
                                label: label,
                                earnedStars: item.earnedStars,
                                active: active,
                                compact: compact,
                                onTap: () => onSelectWorld(w.id),
                              ),
                            );
                          }),
                        ],
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(height: 6),
              WorldMapFooterCard(
                activeItem: activeItem,
                tallPanel: tallDesktopPanel,
              ),
            ],
          );
        },
      ),
    );
  }
}

class _OceanBandFeather extends StatelessWidget {
  final double left;
  final double right;
  final double top;
  final bool isTop;

  const _OceanBandFeather({
    required this.left,
    required this.right,
    required this.top,
    required this.isTop,
  });

  @override
  Widget build(BuildContext context) {
    final baseColor =
        isTop ? NusantaraColors.mapOceanBase : NusantaraColors.mapOceanDeep;
    return Positioned(
      left: left,
      right: right,
      top: top,
      height: 10,
      child: IgnorePointer(
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: isTop
                  ? [
                      baseColor.withValues(alpha: 0.72),
                      baseColor.withValues(alpha: 0.0),
                    ]
                  : [
                      baseColor.withValues(alpha: 0.0),
                      baseColor.withValues(alpha: 0.72),
                    ],
            ),
          ),
        ),
      ),
    );
  }
}
