part of 'stall_painter.dart';

/// 손님 그림. 빛은 오른쪽 위 등불에서 온다.
extension _People on StallPainter {
  static const _rim = Color(0x66FFD09A);

  static Color _up(Color c, double k) =>
      Color.lerp(c, const Color(0xFFFFE9C8), k)!;
  static Color _deep(Color c, double k) =>
      Color.lerp(c, const Color(0xFF1C1230), k)!;

  /// 모양을 채우고 오른쪽 가장자리에 등불 빛을 입힌다.
  void _solid(Path p, Color color, {double light = .2, double dark = .24}) {
    final r = p.getBounds();
    _c.drawPath(
      p,
      Paint()
        ..shader = LinearGradient(
          begin: const Alignment(-1, .6),
          end: const Alignment(.9, -.8),
          colors: [_deep(color, dark), color, _up(color, light)],
          stops: const [0, .55, 1],
        ).createShader(r),
    );
    _c.save();
    _c.clipPath(p);
    _c.clipRect(
      Rect.fromLTRB(
        r.center.dx + r.width * .12,
        r.top - 2,
        r.right + 2,
        r.bottom + 2,
      ),
    );
    _c.drawPath(p, _line(_rim, 1.5));
    _c.restore();
  }

  void _customer(Customer c, double x, {bool running = false}) {
    final guest = _Guests._of(c), drunk = c.kind == Kind.drunk;
    final eating = c.receipt != null && !running;
    final angry =
        !eating && !running && (c.kind == Kind.rude || c.patienceLeft < .3);
    final sway =
        math.sin(fx.t * (drunk ? 2.6 : 1.6) + c.look) * (drunk ? 2.2 : .4);

    // 아래에서 쑥 올라와 앉고, 다 먹으면 내려간다.
    final rise = running ? 1.0 : StallPainter._presence(c);
    _c.save();
    _c.translate(x, (1 - rise) * 56);
    if (running) _c.translate(0, -math.sin(fx.t * 17).abs() * 7);
    _c.save();
    eating ? _moveBody(_bodyOf(c, _Bite(c))) : _c.translate(0, sway);
    _guest(guest, angry: angry);
    _c.restore();
    if (drunk) {
      for (var i = 0; i < 3; i++) {
        final k = (fx.t * .5 + i / 3) % 1;
        _c.drawCircle(
          Offset(19 + math.sin(fx.t * 3 + i) * 2, 75 - k * 15),
          1 + k * 1.5,
          _line(Color.fromRGBO(255, 190, 210, 1 - k), .8),
        );
      }
    }
    _c.restore();
  }
}
