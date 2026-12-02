import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../services/audio_service.dart';
import '../../theme/nusantara_theme.dart';

export 'nusantara_modal_frame.dart';
export 'state_feedback_widgets.dart';

enum TactileButtonTone { gold, emerald, crimson, wood }

/// Unified sculpted Nusantara wood plaque & card border matching the Home
/// feature cards: outer crisp pixel outline (`#1F140E` or `#FFD54F` when
/// highlighted), 3-stop sculpted wood frame (`#A35E31` -> `#7C4422` -> `#4A2511`),
/// inner cream-gold bevel (`#E6C288`), and inner surface (wood, obsidian, or parchment).
class WoodPlaquePanel extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final bool showTorajaTrim;
  final double borderRadius;
  final Color? overrideBg;
  final Gradient? innerGradient;
  final bool highlighted;
  final double frameThickness;

  const WoodPlaquePanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.showTorajaTrim = false,
    this.borderRadius = 15,
    this.overrideBg,
    this.innerGradient,
    this.highlighted = false,
    this.frameThickness = 4.0,
  });

  @override
  Widget build(BuildContext context) {
    final innerRadius = (borderRadius - frameThickness).clamp(6.0, 24.0);
    final content = showTorajaTrim
        ? Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SvgPicture.asset(
                'assets/images/ui/toraja_diamond_trim.svg',
                width: 20,
                height: 20,
              ),
              const SizedBox(width: 8),
              Flexible(child: child),
              const SizedBox(width: 8),
              SvgPicture.asset(
                'assets/images/ui/toraja_diamond_trim.svg',
                width: 20,
                height: 20,
              ),
            ],
          )
        : child;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            NusantaraColors.woodHighlight,
            NusantaraColors.woodBase,
            NusantaraColors.woodBorderDark,
          ],
          stops: [0.0, 0.25, 1.0],
        ),
        border: Border.all(
          color: highlighted
              ? NusantaraColors.goldBright
              : NusantaraColors.inkOutline,
          width: highlighted ? 2.6 : 2.2,
        ),
        boxShadow: [
          if (highlighted)
            const BoxShadow(
              color: Color(0xAAFFD54F),
              blurRadius: 14,
              spreadRadius: 1,
            ),
          const BoxShadow(
            color: Color(0x88000000),
            offset: Offset(0, 4),
            blurRadius: 7,
          ),
        ],
      ),
      padding: EdgeInsets.all(frameThickness),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(innerRadius),
          border: Border.all(
            color: highlighted
                ? const Color(0xFFFFF8E7)
                : NusantaraColors.woodInnerBevel,
            width: 1.35,
          ),
          gradient: innerGradient ??
              (overrideBg == null
                  ? const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color(0xFF8B4D27),
                        NusantaraColors.woodBase,
                        Color(0xFF5D3117),
                      ],
                    )
                  : null),
          color: innerGradient == null ? overrideBg : null,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular((innerRadius - 1.2).clamp(4.0, 20.0)),
          child: Padding(
            padding: padding,
            child: content,
          ),
        ),
      ),
    );
  }
}

/// Standardized 16-bit portrait / icon / artwork frame matching HomeTopBar & HUD.
class NusantaraArtworkFrame extends StatelessWidget {
  final Widget child;
  final double? width;
  final double? height;
  final double borderRadius;
  final Color backgroundColor;
  final Color innerBorderColor;
  final EdgeInsetsGeometry padding;

  const NusantaraArtworkFrame({
    super.key,
    required this.child,
    this.width,
    this.height,
    this.borderRadius = 11,
    this.backgroundColor = NusantaraColors.obsidianPanel,
    this.innerBorderColor = NusantaraColors.woodInnerBevel,
    this.padding = EdgeInsets.zero,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: NusantaraColors.woodBorderDark,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: NusantaraColors.inkOutline, width: 2.0),
        boxShadow: const [
          BoxShadow(
            color: Color(0x55000000),
            offset: Offset(0, 2),
            blurRadius: 3,
          ),
        ],
      ),
      padding: const EdgeInsets.all(2),
      child: Container(
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular((borderRadius - 2).clamp(4.0, 18.0)),
          border: Border.all(color: innerBorderColor, width: 1.3),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular((borderRadius - 3.2).clamp(3.0, 16.0)),
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

/// Tactile wood/gold selector chip used consistently across World Map, Codex,
/// Shop, and Settings.
class NusantaraTactileChip extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;
  final double minHeight;
  final EdgeInsetsGeometry padding;
  final double fontSize;

  const NusantaraTactileChip({
    super.key,
    required this.label,
    required this.active,
    required this.onTap,
    this.minHeight = 38,
    this.padding = const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
    this.fontSize = 12,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        constraints: BoxConstraints(minHeight: minHeight),
        padding: padding,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(11),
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
            width: 1.8,
          ),
          boxShadow: [
            BoxShadow(
              color: active
                  ? NusantaraColors.goldDarkLip
                  : NusantaraColors.inkOutline,
              offset: const Offset(0, 2.5),
            ),
          ],
        ),
        child: Center(
          child: Text(
            label,
            maxLines: 1,
            style: TextStyle(
              color: active
                  ? NusantaraColors.inkOutline
                  : NusantaraColors.textOnDark,
              fontWeight: FontWeight.w800,
              fontSize: fontSize,
            ),
          ),
        ),
      ),
    );
  }
}

class TactileWoodButton extends StatefulWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final TactileButtonTone tone;
  final AudioService? audio;
  final double minHeight;
  final bool expanded;

  const TactileWoodButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.tone = TactileButtonTone.gold,
    this.audio,
    this.minHeight = 48,
    this.expanded = false,
  });

  @override
  State<TactileWoodButton> createState() => _TactileWoodButtonState();
}

class _TactileWoodButtonState extends State<TactileWoodButton> {
  bool _pressed = false;

  (Color top, Color bottom, Color lip, Color text) _palette(bool disabled) {
    if (disabled) {
      return (
        const Color(0xFF473A32),
        const Color(0xFF332922),
        const Color(0xFF1F1814),
        const Color(0xFF9C8978),
      );
    }
    return switch (widget.tone) {
      TactileButtonTone.gold => (
          NusantaraColors.goldBright,
          NusantaraColors.goldPrimary,
          NusantaraColors.goldDarkLip,
          NusantaraColors.inkOutline,
        ),
      TactileButtonTone.emerald => (
          NusantaraColors.emeraldBright,
          NusantaraColors.emeraldGrass,
          const Color(0xFF1B4D20),
          NusantaraColors.textOnDark,
        ),
      TactileButtonTone.crimson => (
          const Color(0xFFEF4444),
          NusantaraColors.crimsonToraja,
          const Color(0xFF7F1D1D),
          NusantaraColors.textOnDark,
        ),
      TactileButtonTone.wood => (
          NusantaraColors.woodHighlight,
          NusantaraColors.woodBase,
          NusantaraColors.woodBorderDark,
          NusantaraColors.textOnDark,
        ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final disabled = widget.onPressed == null;
    final (top, bottom, lip, fg) = _palette(disabled);

    return GestureDetector(
      onTapDown: disabled ? null : (_) => setState(() => _pressed = true),
      onTapUp: disabled ? null : (_) => setState(() => _pressed = false),
      onTapCancel: disabled ? null : () => setState(() => _pressed = false),
      onTap: disabled
          ? null
          : () {
              widget.audio?.playSfx('sfx_click.wav', triggerHaptic: true);
              widget.onPressed?.call();
            },
      child: AnimatedScale(
        scale: _pressed ? 0.96 : 1.0,
        duration: const Duration(milliseconds: 90),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 90),
          transform: Matrix4.translationValues(0, _pressed ? 2 : 0, 0),
          width: widget.expanded ? double.infinity : null,
          constraints: BoxConstraints(minHeight: widget.minHeight, minWidth: 48),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [top, bottom],
            ),
            border: Border.all(color: NusantaraColors.inkOutline, width: 2),
            boxShadow: _pressed
                ? const []
                : [
                    BoxShadow(
                      color: lip,
                      offset: const Offset(0, 4),
                      blurRadius: 0,
                    ),
                    const BoxShadow(
                      color: Color(0x66000000),
                      offset: Offset(0, 6),
                      blurRadius: 8,
                    ),
                  ],
          ),
          child: Row(
            mainAxisSize: widget.expanded ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (widget.icon != null) ...[
                Icon(widget.icon, size: 18, color: fg),
                const SizedBox(width: 7),
              ],
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    widget.label,
                    maxLines: 1,
                    style: TextStyle(
                      color: fg,
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.2,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
