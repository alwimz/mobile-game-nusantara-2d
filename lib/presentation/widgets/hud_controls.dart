import 'package:flutter/material.dart';
import '../../game/game_entities.dart';
import '../../theme/nusantara_theme.dart';
import 'game_ui_widgets.dart';

class BossHpBar extends StatelessWidget {
  final BossEntity boss;
  const BossHpBar({super.key, required this.boss});

  @override
  Widget build(BuildContext context) {
    final ratio = (boss.hp / boss.maxHp).clamp(0.0, 1.0);
    return WoodPlaquePanel(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      borderRadius: 10,
      child: SizedBox(
        width: 220,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    boss.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: NusantaraColors.goldBright,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                Text(
                  '${boss.hp}/${boss.maxHp}',
                  style: NusantaraTheme.tabularNumber(size: 11),
                ),
              ],
            ),
            const SizedBox(height: 3),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: ratio,
                minHeight: 7,
                backgroundColor: NusantaraColors.inkOutline,
                valueColor: const AlwaysStoppedAnimation<Color>(
                  NusantaraColors.crimsonToraja,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class TouchCircleButton extends StatefulWidget {
  final double diameter;
  final Widget child;
  final ValueChanged<bool>? onHoldChanged;
  final VoidCallback? onTapOnly;
  final Color? glowColor;

  const TouchCircleButton({
    super.key,
    required this.diameter,
    required this.child,
    this.onHoldChanged,
    this.onTapOnly,
    this.glowColor,
  });

  @override
  State<TouchCircleButton> createState() => _TouchCircleButtonState();
}

class _TouchCircleButtonState extends State<TouchCircleButton> {
  bool _down = false;

  void _setDown(bool val) {
    if (_down == val) return;
    setState(() => _down = val);
    widget.onHoldChanged?.call(val);
    if (val) widget.onTapOnly?.call();
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: (_) => _setDown(true),
      onPointerUp: (_) => _setDown(false),
      onPointerCancel: (_) => _setDown(false),
      child: AnimatedScale(
        scale: _down ? 0.92 : 1.0,
        duration: const Duration(milliseconds: 60),
        child: Container(
          width: widget.diameter,
          height: widget.diameter,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: _down
                ? const Color(0xCC2C211B)
                : NusantaraColors.hudTouchBg,
            border: Border.all(color: Colors.white, width: 2.2),
            boxShadow: [
              if (widget.glowColor != null)
                BoxShadow(
                  color: widget.glowColor!.withValues(alpha: 0.45),
                  blurRadius: 10,
                ),
              const BoxShadow(
                color: Color(0x66000000),
                offset: Offset(0, 3),
                blurRadius: 6,
              ),
            ],
          ),
          child: Container(
            margin: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.65),
                width: 1.3,
              ),
            ),
            child: Center(child: widget.child),
          ),
        ),
      ),
    );
  }
}
