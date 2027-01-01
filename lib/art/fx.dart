import 'dart:math' as math;
import 'dart:ui';

import '../game/campaign.dart';
import '../game/ramen_day.dart';
import 'layout.dart';

enum SparkKind { coin, heart, star }

class Spark {
  Spark(this.kind, this.from, this.velocity, this.life, [this.delay = 0]);
  final SparkKind kind;
  final Offset from, velocity;
  final double life, delay;
  double age = 0;

  /// 0..1. 아직 나오기 전이면 음수.
  double get k => (age - delay) / life;

  Offset get at {
    final k = this.k.clamp(0.0, 1.0);
    if (kind == SparkKind.coin) {
      // 위로 튀었다가 돈 표시로 빨려 들어간다.
      final up = from + velocity;
      final u = 1 - k;
      return from * (u * u) + up * (2 * u * k) + Stall.purse * (k * k);
    }
    final s = k * life;
    return from + velocity * s + Offset(0, 14 * s * s);
  }
}

/// 규칙과 상관없는 눈요기. 영업이 멈춰 있어도 시간이 흐른다.
class Fx {
  double t = 0;

  /// 화면에 보이는 돈. 진짜 돈을 따라 드르륵 올라간다.
  double shown = 0;
  double lastSale = -100;
  final List<Spark> sparks = [];
  final _random = math.Random();
  final _paid = Expando<bool>();

  void tick(double dt, Campaign game) {
    t += dt;
    final target = game.day.money.toDouble();
    shown = target < shown || target - shown < 60
        ? target
        : shown + (target - shown) * math.min(1, dt * 5);
    for (final s in sparks) {
      s.age += dt;
    }
    sparks.removeWhere((s) => s.k >= 1);
    final seats = game.day.seats;
    for (var i = 0; i < seats.length; i++) {
      final c = seats[i], r = c?.receipt;
      if (c == null || r == null || _paid[c] == true) continue;
      _paid[c] = true;
      _burst(Offset(Stall.seatX(i, seats.length), 78), r);
    }
  }

  double _spread(double w) => (_random.nextDouble() - .5) * w;

  void _burst(Offset at, Receipt r) {
    lastSale = t;
    for (var i = 0; i < r.paid ~/ 1000; i++) {
      sparks.add(
        Spark(
          SparkKind.coin,
          at + Offset(_spread(16), 12),
          Offset(_spread(70), -40 + _spread(20)),
          .75,
          i * .05,
        ),
      );
    }
    if (r.faults.isNotEmpty) return;
    for (var i = 0; i < 14; i++) {
      sparks.add(
        Spark(
          i.isEven ? SparkKind.heart : SparkKind.star,
          at + Offset(_spread(26), _spread(12)),
          Offset(_spread(60), -18 - _random.nextDouble() * 22),
          1.1,
          i * .02,
        ),
      );
    }
  }
}
