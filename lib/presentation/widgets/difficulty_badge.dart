import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// Canonical visual metadata for the 5 stage difficulty tiers.
class DifficultyMeta {
  final String label;
  final Color color;
  final String svgAsset;

  const DifficultyMeta({
    required this.label,
    required this.color,
    required this.svgAsset,
  });

  static DifficultyMeta resolve(String rawDifficulty, {bool isBoss = false}) {
    final lower = rawDifficulty.toLowerCase();
    if (isBoss || lower.contains('bos')) {
      return const DifficultyMeta(
        label: 'Bos',
        color: Color(0xFFEF4444),
        svgAsset: 'assets/images/ui/badge_diff_bos.svg',
      );
    }
    if (lower.contains('ekstrem')) {
      return const DifficultyMeta(
        label: 'Ekstrem',
        color: Color(0xFF9333EA),
        svgAsset: 'assets/images/ui/badge_diff_ekstrem.svg',
      );
    }
    if (lower.contains('sulit') || lower.contains('hard')) {
      return const DifficultyMeta(
        label: 'Sulit',
        color: Color(0xFFEA580C),
        svgAsset: 'assets/images/ui/badge_diff_sulit.svg',
      );
    }
    if (lower.contains('mudah') || lower.contains('easy')) {
      return const DifficultyMeta(
        label: 'Mudah',
        color: Color(0xFF22C55E),
        svgAsset: 'assets/images/ui/badge_diff_mudah.svg',
      );
    }
    return const DifficultyMeta(
      label: 'Sedang',
      color: Color(0xFFF59E0B),
      svgAsset: 'assets/images/ui/badge_diff_sedang.svg',
    );
  }

  /// Maps a mechanic/obstacle tag to a compact icon for level cards & preview tags.
  static IconData iconForMechanic(String tag) {
    return switch (tag) {
      'Jembatan Rapuh' => LucideIcons.footprints,
      'Platform Gerak' => LucideIcons.moveHorizontal,
      'Pegas Bambu' => LucideIcons.arrowUpFromLine,
      'Duri Bambu' => LucideIcons.triangleAlert,
      'Lantai Lahar' => LucideIcons.flame,
      'Medan Salju Licin' => LucideIcons.snowflake,
      'Musuh Udara' => LucideIcons.feather,
      'Penembak Rawa' => LucideIcons.crosshair,
      'Pertarungan Bos' => LucideIcons.crown,
      _ => LucideIcons.compass,
    };
  }
}

/// Crisp vector badge representing stage difficulty tier.
class DifficultySvgBadge extends StatelessWidget {
  final DifficultyMeta meta;
  final double size;

  const DifficultySvgBadge({
    super.key,
    required this.meta,
    this.size = 15,
  });

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      meta.svgAsset,
      width: size,
      height: size,
      semanticsLabel: 'Kesulitan ${meta.label}',
    );
  }
}
