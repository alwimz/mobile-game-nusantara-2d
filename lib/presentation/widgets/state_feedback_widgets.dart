import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../services/audio_service.dart';
import '../../theme/nusantara_theme.dart';
import 'game_ui_widgets.dart';

class NusantaraShimmerBox extends StatefulWidget {
  final double height;
  final double borderRadius;
  const NusantaraShimmerBox({
    super.key,
    this.height = 92,
    this.borderRadius = 16,
  });

  @override
  State<NusantaraShimmerBox> createState() => _NusantaraShimmerBoxState();
}

class _NusantaraShimmerBoxState extends State<NusantaraShimmerBox>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, _) {
        final color = Color.lerp(
          NusantaraColors.obsidianSurface,
          NusantaraColors.obsidianShimmer,
          _ctrl.value,
        )!;
        return Container(
          height: widget.height,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(widget.borderRadius),
            border: Border.all(
              color: NusantaraColors.woodBorderDark,
              width: 1.5,
            ),
          ),
        );
      },
    );
  }
}

class NusantaraEmptyState extends StatelessWidget {
  final String title;
  final String subtitle;
  final String ctaLabel;
  final VoidCallback onAction;
  final AudioService? audio;

  const NusantaraEmptyState({
    super.key,
    required this.title,
    required this.subtitle,
    required this.ctaLabel,
    required this.onAction,
    this.audio,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: WoodPlaquePanel(
            overrideBg: NusantaraColors.obsidianSurface,
            padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 68,
                height: 68,
                decoration: BoxDecoration(
                  color: NusantaraColors.woodBase,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: NusantaraColors.goldBright,
                    width: 2,
                  ),
                ),
                child: const Icon(
                  LucideIcons.compass,
                  size: 34,
                  color: NusantaraColors.goldBright,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                title,
                textAlign: TextAlign.center,
                style: NusantaraTheme.displayTitle(
                  size: 19,
                  color: NusantaraColors.textOnDark,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: NusantaraColors.textSubtleOnDark,
                  fontSize: 13.5,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 18),
              TactileWoodButton(
                label: ctaLabel,
                icon: LucideIcons.rotateCcw,
                tone: TactileButtonTone.gold,
                audio: audio,
                onPressed: onAction,
              ),
            ],
          ),
        ),
        ),
      ),
    );
  }
}

class NusantaraErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  final AudioService? audio;

  const NusantaraErrorState({
    super.key,
    required this.message,
    required this.onRetry,
    this.audio,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: WoodPlaquePanel(
            overrideBg: NusantaraColors.obsidianSurface,
            padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                LucideIcons.triangleAlert,
                size: 44,
                color: Color(0xFFFCA5A5),
              ),
              const SizedBox(height: 12),
              Text(
                'Gagal Memuat Data Nusantara',
                textAlign: TextAlign.center,
                style: NusantaraTheme.displayTitle(
                  size: 18,
                  color: const Color(0xFFFCA5A5),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: NusantaraColors.textSubtleOnDark,
                  fontSize: 13.5,
                ),
              ),
              const SizedBox(height: 18),
              TactileWoodButton(
                label: 'Coba Lagi',
                icon: LucideIcons.refreshCw,
                tone: TactileButtonTone.crimson,
                audio: audio,
                onPressed: onRetry,
              ),
            ],
          ),
        ),
        ),
      ),
    );
  }
}

class MerahPutihFlagBadge extends StatelessWidget {
  final double width;
  final double height;
  const MerahPutihFlagBadge({super.key, this.width = 20, this.height = 14});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(2),
        border: Border.all(color: NusantaraColors.inkOutline, width: 1.2),
      ),
      child: Column(
        children: [
          Expanded(child: Container(color: const Color(0xFFDC2626))),
          Expanded(child: Container(color: Colors.white)),
        ],
      ),
    );
  }
}

void showNusantaraToast(
  BuildContext context,
  String message, {
  bool isError = false,
}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        backgroundColor: isError
            ? const Color(0xFF7F1D1D)
            : NusantaraColors.woodBorderDark,
        content: Row(
          children: [
            Icon(
              isError ? LucideIcons.circleAlert : LucideIcons.circleCheck,
              color: isError
                  ? const Color(0xFFFCA5A5)
                  : NusantaraColors.goldBright,
              size: 18,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                  color: NusantaraColors.textOnDark,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
}
