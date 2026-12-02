enum GamePlayState {
  loading,
  ready,
  playing,
  paused,
  bossIntro,
  victory,
  gameOver,
  exiting,
}

class GameInputState {
  bool left;
  bool right;
  bool jumpHeld;
  bool jumpJustPressed;
  bool fireJustPressed;

  GameInputState({
    this.left = false,
    this.right = false,
    this.jumpHeld = false,
    this.jumpJustPressed = false,
    this.fireJustPressed = false,
  });
}

class PlatformEntity {
  final double baseX;
  final double baseY;
  final double width;
  final double height;
  final String type;
  final bool crumbling;
  final double moveRangeX;
  final double moveRangeY;
  final double moveSpeed;
  final double? springX;

  double x;
  double y;
  double prevX;
  double prevY;
  double phase = 0;
  bool triggeredCrumble = false;
  double crumbleTimer = 0;
  bool fallen = false;
  double respawnTimer = 0;

  PlatformEntity({
    required this.baseX,
    required this.baseY,
    required this.width,
    required this.height,
    required this.type,
    required this.crumbling,
    required this.moveRangeX,
    required this.moveRangeY,
    required this.moveSpeed,
    this.springX,
  })  : x = baseX,
        y = baseY,
        prevX = baseX,
        prevY = baseY;
}

class BlockEntity {
  final double x;
  final double baseY;
  final double size;
  final String type;

  double y;
  bool used = false;
  bool broken = false;
  double bumpTimer = 0;

  BlockEntity({
    required this.x,
    required this.baseY,
    required this.size,
    required this.type,
  }) : y = baseY;
}

class CoinEntity {
  final double x;
  final double baseY;
  final double size;
  double y;
  bool collected = false;
  double animTime = 0;

  CoinEntity({
    required this.x,
    required this.baseY,
    this.size = 32,
  }) : y = baseY;
}

class EnemyEntity {
  final String id;
  final String type;
  final double minX;
  final double maxX;
  final double baseY;
  final double width;
  final double height;
  int hp;
  final int maxHp;

  double x;
  double y;
  double vx;
  double vy = 0;
  bool onGround = false;
  bool facingRight = false;
  bool alive = true;
  double actionTimer = 0;
  double hurtFlash = 0;

  EnemyEntity({
    required this.id,
    required this.type,
    required this.x,
    required this.baseY,
    required this.minX,
    required this.maxX,
    required this.width,
    required this.height,
    required this.hp,
    required this.vx,
  })  : y = baseY,
        maxHp = hp;
}

class BossEntity {
  final String id;
  final String name;
  final String asset;
  final String pattern;
  final double arenaMinX;
  final double arenaMaxX;
  final double width;
  final double height;
  int hp;
  final int maxHp;

  double x;
  double y;
  double vx = -110;
  double vy = 0;
  bool onGround = false;
  bool facingRight = false;
  bool alive = true;
  bool active = false;
  double patternTimer = 1.6;
  double hurtFlash = 0;

  BossEntity({
    required this.id,
    required this.name,
    required this.asset,
    required this.pattern,
    required this.x,
    required this.y,
    required this.arenaMinX,
    required this.arenaMaxX,
    required this.hp,
    this.width = 92,
    this.height = 96,
  }) : maxHp = hp;
}

class ProjectileEntity {
  final bool fromHero;
  double x;
  double y;
  double vx;
  double vy;
  final double radius;
  double life = 2.6;
  bool active = true;

  ProjectileEntity({
    required this.fromHero,
    required this.x,
    required this.y,
    required this.vx,
    required this.vy,
    this.radius = 14,
  });
}

class ParticleEntity {
  double x;
  double y;
  double vx;
  double vy;
  double life;
  final double maxLife;
  final String kind; // 'dust' | 'coin' | 'spark'

  ParticleEntity({
    required this.x,
    required this.y,
    required this.vx,
    required this.vy,
    required this.life,
    required this.kind,
  }) : maxLife = life;
}

class MysteryRewardEntity {
  final double x;
  double y;
  double vy;
  final String rewardType; // 'coin' | 'fire' | 'heart'
  final String asset;
  final String label;
  final String subLabel;
  final int accentColorValue;
  double life;
  final double maxLife;

  MysteryRewardEntity({
    required this.x,
    required this.y,
    required this.vy,
    required this.rewardType,
    required this.asset,
    required this.label,
    required this.subLabel,
    required this.accentColorValue,
    this.life = 1.45,
  }) : maxLife = life;
}
