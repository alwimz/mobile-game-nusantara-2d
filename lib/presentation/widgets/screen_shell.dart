import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../services/audio_service.dart';
import '../../theme/nusantara_theme.dart';
import 'game_ui_widgets.dart';

Route<T> nusantaraRoute<T>(Widget page) {
  return PageRouteBuilder<T>(
    pageBuilder: (context, animation, secondaryAnimation) => page,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final slide = Tween<Offset>(
        begin: const Offset(0.04, 0),
        end: Offset.zero,
      ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic));
      return FadeTransition(
        opacity: animation,
        child: SlideTransition(position: slide, child: child),
      );
    },
    transitionDuration: const Duration(milliseconds: 220),
  );
}

class NusantaraScreenShell extends StatelessWidget {
  final String title;
  final String? subtitle;
  final int? coins;
  final AudioService audio;
  final Widget child;
  final String backgroundAsset;

  const NusantaraScreenShell({
    super.key,
    required this.title,
    required this.audio,
    required this.child,
    this.subtitle,
    this.coins,
    this.backgroundAsset = 'assets/images/bg_world_toraja.png',
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NusantaraColors.obsidianPanel,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Opacity(
            opacity: 0.22,
            child: Image.asset(
              backgroundAsset,
              fit: BoxFit.cover,
              cacheWidth: 960,
              filterQuality: FilterQuality.low,
            ),
          ),
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xD91E1713),
                  Color(0xEE1A120E),
                ],
              ),
            ),
          ),
          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1200),
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
                      child: Row(
                        children: [
                          Tooltip(
                            message: 'Back',
                            child: Semantics(
                              button: true,
                              label: 'Kembali',
                              child: GestureDetector(
                                onTap: () {
                                  audio.playSfx('sfx_click.wav',
                                      triggerHaptic: true);
                                  Navigator.of(context).pop();
                                },
                                child: Container(
                                  width: 48,
                                  height: 48,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(12),
                                    gradient: const LinearGradient(
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                      colors: [
                                        NusantaraColors.woodHighlight,
                                        NusantaraColors.woodBase,
                                        NusantaraColors.woodBorderDark,
                                      ],
                                    ),
                                    border: Border.all(
                                      color: NusantaraColors.inkOutline,
                                      width: 2.2,
                                    ),
                                    boxShadow: const [
                                      BoxShadow(
                                        color: NusantaraColors.woodBorderDark,
                                        offset: Offset(0, 3),
                                      ),
                                      BoxShadow(
                                        color: Color(0x66000000),
                                        offset: Offset(0, 5),
                                        blurRadius: 6,
                                      ),
                                    ],
                                  ),
                                  padding: const EdgeInsets.all(2),
                                  child: Container(
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(9),
                                      border: Border.all(
                                        color: const Color(0x55E6C288),
                                        width: 1.1,
                                      ),
                                    ),
                                    child: const Icon(
                                      LucideIcons.arrowLeft,
                                      color: NusantaraColors.textOnDark,
                                      size: 21,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: WoodPlaquePanel(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 7,
                              ),
                              borderRadius: 12,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  FittedBox(
                                    fit: BoxFit.scaleDown,
                                    alignment: Alignment.centerLeft,
                                    child: Text(
                                      title,
                                      maxLines: 1,
                                      style:
                                          NusantaraTheme.displayTitle(size: 18),
                                    ),
                                  ),
                                  if (subtitle != null)
                                    Text(
                                      subtitle!,
                                      maxLines: 2,
                                      overflow: TextOverflow.visible,
                                      style: const TextStyle(
                                        color: NusantaraColors.textSubtleOnDark,
                                        fontSize: 11.5,
                                        height: 1.25,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                          if (coins != null) ...[
                            const SizedBox(width: 10),
                            WoodPlaquePanel(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 10,
                              ),
                              borderRadius: 12,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Image.asset(
                                    'assets/images/props/coin_gold.png',
                                    width: 20,
                                    height: 20,
                                    filterQuality: FilterQuality.none,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    '$coins',
                                    style: NusantaraTheme.tabularNumber(
                                      size: 14.5,
                                      color: NusantaraColors.goldBright,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    Expanded(child: child),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
