part of 'stall_painter.dart';

/// 따로 구워 두는 손님의 부분과 표정.
enum _Look { rear, body, calm, blink, angry, meh, mehWide, yum, yumWide }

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

  // ---- 옷

  void _body(Customer c, double half, Color skin) {
    final n = c.look;
    final body = StallPainter._shoulders(0, 91, half, 119);
    final cast = _Cast.of(c);
    final cloth = cast.cloth;
    // 학생은 누구든 후드티에 가방을 멘다.
    final outfit = c.kind == Kind.student ? 4 : cast.outfit;
    final rude = c.kind == Kind.rude;

    _solid(body, cloth);
    _c.save();
    _c.clipPath(body);
    final fold = _line(_deep(cloth, .6).withValues(alpha: .5), 1);
    final crest = _line(_up(cloth, .35).withValues(alpha: .5), .9);
    for (final s in [-1, 1]) {
      // 팔과 몸통 사이, 어깨 주름
      _c.drawPath(
        Path()
          ..moveTo(s * half * .66, 101)
          ..quadraticBezierTo(s * half * .56, 110, s * half * .62, 120),
        _line(_deep(cloth, .65).withValues(alpha: .6), 1.5),
      );
      _c.drawPath(
        Path()
          ..moveTo(s * half * .8, 99)
          ..quadraticBezierTo(s * half * .72, 103, s * half * .74, 108),
        fold,
      );
      _c.drawPath(
        Path()
          ..moveTo(s * half * .5, 97)
          ..quadraticBezierTo(s * half * .42, 104, s * half * .46, 112),
        crest,
      );
    }
    if (rude) {
      for (var i = 0; i < 17; i++) {
        final at = Offset(
          -half + (i * 11 % (half * 2)),
          97 + (i * 7 % 21).toDouble(),
        );
        _oval(at.dx, at.dy, 2.3, 1.6, _line(const Color(0xFFF2B33C), 1.1));
        _oval(at.dx, at.dy, .8, .6, _fill(const Color(0xFF3A1230)));
      }
    }
    _c.restore();

    // 목. 턱 아래에 그늘이 진다.
    final neck = Path()
      ..moveTo(-3.5, 82)
      ..lineTo(3.5, 82)
      ..quadraticBezierTo(3.5, 90, 6, 92.5)
      ..quadraticBezierTo(0, 97, -6.5, 92.5)
      ..quadraticBezierTo(-3.5, 90, -3.5, 82)
      ..close();
    _solid(neck, _deep(skin, .1));
    _c.save();
    _c.clipPath(neck);
    _oval(0, 85, 8.5, 5, _fill(_deep(skin, .5).withValues(alpha: .55)));
    _c.restore();

    switch (outfit) {
      case 0:
        _suit(cloth, n);
      case 1:
        _knit(cloth);
      case 2:
        _scarf(n);
      case 4:
        _hoodie(cloth, n);
      case 5:
        _vest(cloth);
      case 6:
        _openCollar(cloth, skin);
      case 7:
        _kimono(cloth);
      default:
        _apronCoat(cloth, n);
    }
  }

  void _suit(Color cloth, int n) {
    final shirt = Path()
      ..moveTo(-6.4, 90)
      ..lineTo(0, 110)
      ..lineTo(6.4, 90)
      ..quadraticBezierTo(0, 96, -6.4, 90)
      ..close();
    _solid(shirt, const Color(0xFFF7F1EA), dark: .25);
    const ties = [Color(0xFFD1452F), Color(0xFF3D7EA6), Color(0xFFE0A93C)];
    final tie = ties[n ~/ 4 % 3];
    _solid(
      Path()
        ..moveTo(-1.9, 94.4)
        ..lineTo(1.9, 94.4)
        ..lineTo(1.2, 97.4)
        ..lineTo(2.7, 106)
        ..lineTo(0, 109.5)
        ..lineTo(-2.7, 106)
        ..lineTo(-1.2, 97.4)
        ..close(),
      tie,
    );
    for (final y in [99.5, 102.5, 105.5]) {
      _c.drawLine(
        Offset(-1.6, y + .8),
        Offset(1.8, y - .8),
        _line(_up(tie, .5), .7),
      );
    }
    for (final s in [-1, 1]) {
      // 셔츠 깃과 재킷 깃
      _solid(
        Path()
          ..moveTo(s * 5.6, 88.5)
          ..lineTo(s * .6, 94.6)
          ..lineTo(s * 4.6, 97.6)
          ..lineTo(s * 7.4, 91)
          ..close(),
        const Color(0xFFFFFBF4),
        dark: .18,
      );
      final lapel = Path()
        ..moveTo(s * 6.6, 90)
        ..lineTo(s * 12, 97.5)
        ..lineTo(s * 9, 99.6)
        ..lineTo(s * 10.2, 101.6)
        ..lineTo(0, 115)
        ..lineTo(s * 4.8, 99)
        ..close();
      _c.drawPath(
        lapel.shift(Offset(s * .6, 1)),
        _fill(const Color(0x40100818)),
      );
      _solid(lapel, _up(cloth, .07));
    }
    _c.drawCircle(const Offset(0, 116), 1, _fill(_deep(cloth, .6)));
    _c.drawPath(
      Path()
        ..moveTo(10.5, 106)
        ..lineTo(12, 103)
        ..lineTo(13.6, 105)
        ..lineTo(15, 103.2)
        ..lineTo(15.6, 106)
        ..close(),
      _fill(const Color(0xFFFFF4E0)),
    );
  }

  void _knit(Color cloth) {
    for (var i = -3; i <= 3; i++) {
      for (var y = 99.0; y < 119; y += 3.4) {
        _c.drawPath(
          Path()
            ..moveTo(i * 4.6 - 1.5, y)
            ..lineTo(i * 4.6, y + 1.7)
            ..lineTo(i * 4.6 + 1.5, y),
          _line(_up(cloth, .28).withValues(alpha: .6), .7),
        );
      }
    }
    final roll = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(-7.6, 87, 15.2, 7.4),
          const Radius.circular(3.4),
        ),
      );
    _solid(roll, _up(cloth, .14));
    for (var i = -3; i <= 3; i++) {
      _c.drawLine(
        Offset(i * 1.9, 88.4),
        Offset(i * 2.0, 93),
        _line(_deep(cloth, .5).withValues(alpha: .45), .6),
      );
    }
  }

  void _scarf(int n) {
    const colors = [Color(0xFFC9503C), Color(0xFFE8C15A), Color(0xFF4C8A8C)];
    final color = colors[n ~/ 4 % 3];
    final tail = Path()
      ..moveTo(2, 94)
      ..lineTo(9.5, 93)
      ..lineTo(12, 112)
      ..lineTo(4.5, 113.5)
      ..close();
    _solid(tail, color);
    for (var i = 0; i < 4; i++) {
      _c.drawLine(
        Offset(5 + i * 2.1, 113),
        Offset(5.2 + i * 2.1, 116),
        _line(color, 1),
      );
    }
    final wrap = Path()
      ..moveTo(-10.5, 90)
      ..quadraticBezierTo(0, 84.5, 10.5, 90)
      ..quadraticBezierTo(12, 96, 7, 98)
      ..quadraticBezierTo(0, 101, -7, 98)
      ..quadraticBezierTo(-12, 96, -10.5, 90)
      ..close();
    _c.drawPath(
      wrap.shift(const Offset(0, 1.4)),
      _fill(const Color(0x55100818)),
    );
    _solid(wrap, color);
    _c.save();
    _c.clipPath(wrap);
    for (final y in [90.5, 94.5]) {
      _c.drawPath(
        Path()
          ..moveTo(-12, y)
          ..quadraticBezierTo(0, y + 5, 12, y),
        _line(_up(color, .55).withValues(alpha: .75), 1.1),
      );
    }
    _c.drawPath(
      Path()
        ..moveTo(-10, 94)
        ..quadraticBezierTo(0, 93, 8, 97.5),
      _line(_deep(color, .55).withValues(alpha: .6), 1),
    );
    _c.restore();
  }

  void _apronCoat(Color cloth, int n) {
    final inner = Path()
      ..moveTo(-6, 91)
      ..quadraticBezierTo(0, 97, 6, 91)
      ..lineTo(5, 120)
      ..lineTo(-5, 120)
      ..close();
    _solid(inner, const Color(0xFFEFE3D2), dark: .28);
    for (var y = 100.0; y < 118; y += 5) {
      _c.drawCircle(Offset(0, y), .8, _fill(const Color(0xFFB79A78)));
    }
    for (final s in [-1, 1]) {
      _solid(
        Path()
          ..moveTo(s * 5.4, 89)
          ..quadraticBezierTo(s * 13, 91, s * 13.5, 98)
          ..lineTo(s * 6.6, 103)
          ..close(),
        _up(cloth, .12),
      );
    }
    // 가방끈과 목걸이
    _c.drawPath(
      Path()
        ..moveTo(-14, 94)
        ..quadraticBezierTo(0, 106, 15, 119),
      _line(const Color(0xFF4A2C20), 3),
    );
    _c.drawPath(
      Path()
        ..moveTo(-14, 93.3)
        ..quadraticBezierTo(0, 105.2, 15.4, 118),
      _line(const Color(0x88D99A66), .7),
    );
    _c.drawArc(
      const Rect.fromLTWH(-5.5, 86, 11, 12),
      .3,
      math.pi - .6,
      false,
      _line(_gold, .8),
    );
    _c.drawCircle(const Offset(0, 98.2), 1.3, _fill(_gold));
  }

  void _hoodie(Color cloth, int n) {
    final hood = Path()
      ..moveTo(-13.5, 95)
      ..cubicTo(-13, 86, -6, 86, 0, 89)
      ..cubicTo(6, 86, 13, 86, 13.5, 95)
      ..cubicTo(9, 101, 3, 101, 0, 99.5)
      ..cubicTo(-3, 101, -9, 101, -13.5, 95)
      ..close();
    _c.drawPath(
      hood.shift(const Offset(0, 1.6)),
      _fill(const Color(0x55100818)),
    );
    _solid(hood, _up(cloth, .12));
    _oval(0, 92, 7, 3.6, _fill(_deep(cloth, .6)));
    _oval(0, 90.6, 5, 2.6, _fill(const Color(0xFFD79B72)));
    for (final s in [-1, 1]) {
      _c.drawPath(
        Path()
          ..moveTo(s * 3.6, 98)
          ..quadraticBezierTo(s * 4.8, 103, s * 3.8, 107),
        _line(const Color(0xFFFFF4E0), 1.1),
      );
      _c.drawCircle(Offset(s * 3.8, 107.4), .9, _fill(const Color(0xFFB9BFCA)));
      // 가방끈
      final strap = Path()
        ..moveTo(s * 11, 95)
        ..lineTo(s * 15.4, 95.5)
        ..quadraticBezierTo(s * 18.5, 107, s * 17, 120)
        ..lineTo(s * 12.4, 120)
        ..quadraticBezierTo(s * 14, 107, s * 11, 95)
        ..close();
      _solid(strap, const Color(0xFF3C5496));
      _round(
        Rect.fromCenter(center: Offset(s * 15.0, 108), width: 5, height: 2.6),
        .8,
        _fill(const Color(0xFFB9BFCA)),
      );
    }
    if (n.isEven) {
      // 목에 건 헤드폰
      _c.drawArc(
        const Rect.fromLTWH(-11, 82, 22, 18),
        .35,
        math.pi - .7,
        false,
        _line(const Color(0xFF20242F), 2.6),
      );
      for (final s in [-1, 1]) {
        _solid(
          Path()..addRRect(
            RRect.fromRectAndRadius(
              Rect.fromCenter(
                center: Offset(s * 10.4, 92.5),
                width: 5.4,
                height: 8,
              ),
              const Radius.circular(2.4),
            ),
          ),
          const Color(0xFFE4574A),
        );
      }
    }
  }

  void _vest(Color cloth) {
    final shirt = Path()
      ..moveTo(-7, 90)
      ..quadraticBezierTo(0, 96, 7, 90)
      ..lineTo(3.5, 113)
      ..lineTo(-3.5, 113)
      ..close();
    _solid(shirt, const Color(0xFFF3EBDD), dark: .28);
    for (final s in [-1, 1]) {
      _solid(
        Path()
          ..moveTo(s * 7, 89.6)
          ..lineTo(s * 11.5, 93)
          ..lineTo(s * .6, 116)
          ..lineTo(s * .4, 112)
          ..close(),
        _up(cloth, .2),
      );
    }
    for (final y in [106.0, 111.0, 116.0]) {
      _c.drawCircle(Offset(0, y), 1.1, _fill(const Color(0xFF5A3A22)));
      _c.drawCircle(Offset(.3, y - .3), .4, _fill(const Color(0xAAFFE0B0)));
    }
  }

  void _openCollar(Color cloth, Color skin) {
    _solid(
      Path()
        ..moveTo(-6.6, 90)
        ..lineTo(0, 111)
        ..lineTo(6.6, 90)
        ..quadraticBezierTo(0, 95, -6.6, 90)
        ..close(),
      skin,
    );
    for (final (a, b) in [(-1.5, 103.0), (.6, 105.0), (1.8, 102.5)]) {
      _c.drawLine(
        Offset(a, b),
        Offset(a + .5, b + 2),
        _line(const Color(0x88402418), .6),
      );
    }
    for (final s in [-1, 1]) {
      _solid(
        Path()
          ..moveTo(s * 5.6, 87.5)
          ..lineTo(s * 15, 92.5)
          ..lineTo(s * 8.6, 102.5)
          ..lineTo(s * 4.4, 94)
          ..close(),
        _up(cloth, .2),
      );
    }
  }

  void _vein() {
    final beat = 1 + .2 * math.sin(fx.t * 9);
    _c.save();
    _c.translate(9.5, 65.5);
    _c.scale(beat);
    final p = _line(const Color(0xFFE0402E), 1.1);
    for (var i = 0; i < 4; i++) {
      _c.rotate(math.pi / 2);
      _c.drawPath(
        Path()
          ..moveTo(.8, 2.6)
          ..quadraticBezierTo(.9, .9, 2.6, .8),
        p,
      );
    }
    _c.restore();
  }

  // ---- 애니메이션풍 머리
  // 머리는 턱이 (0, 90), 정수리가 (0, 55)쯤인 칸에 그린다.

  void _headSpace(double x) {
    _c.translate(x, 92);
    _c.scale(1.08);
    _c.translate(-x, -90);
  }

  static Path backHair(int length) {
    final p = Path();
    switch (length) {
      case 0: // 긴 머리
        p
          ..moveTo(-14.2, 70)
          ..cubicTo(-17.5, 84, -18, 98, -20.5, 112)
          ..quadraticBezierTo(-15, 112, -12.5, 107)
          ..quadraticBezierTo(-10, 114, -5.5, 114)
          ..lineTo(5.5, 114)
          ..quadraticBezierTo(10, 114, 12.5, 107)
          ..quadraticBezierTo(15, 112, 20.5, 112)
          ..cubicTo(18, 98, 17.5, 84, 14.2, 70)
          ..cubicTo(14, 49, -14, 49, -14.2, 70)
          ..close();
      case 1: // 단발
        p
          ..moveTo(-14.4, 70)
          ..cubicTo(-17, 80, -16.5, 88, -18, 93.5)
          ..quadraticBezierTo(-12, 96.5, -7, 92.5)
          ..lineTo(7, 92.5)
          ..quadraticBezierTo(12, 96.5, 18, 93.5)
          ..cubicTo(16.5, 88, 17, 80, 14.4, 70)
          ..cubicTo(14, 49, -14, 49, -14.4, 70)
          ..close();
      case 2: // 양갈래
        p.addOval(
          Rect.fromCenter(center: const Offset(0, 71), width: 29, height: 32),
        );
        for (final s in [-1, 1]) {
          p
            ..moveTo(s * 11, 64)
            ..cubicTo(s * 21, 61, s * 25, 76, s * 21.5, 92)
            ..quadraticBezierTo(s * 20.5, 100, s * 22.5, 106)
            ..quadraticBezierTo(s * 15.5, 103, s * 14.8, 92)
            ..quadraticBezierTo(s * 15, 80, s * 11, 64)
            ..close();
        }
      default: // 짧은 머리
        p
          ..moveTo(-14, 72)
          ..quadraticBezierTo(-15.5, 82, -12.5, 88)
          ..lineTo(-8, 85)
          ..lineTo(8, 85)
          ..lineTo(12.5, 88)
          ..quadraticBezierTo(15.5, 82, 14, 72)
          ..cubicTo(14, 51, -14, 51, -14, 72)
          ..close();
    }
    return p;
  }

  void _anEye(
    int s,
    (Color, Color) iris, {
    required bool closed,
    bool sad = false,
    double lid = 0,
    double tilt = 0,
  }) {
    const lash = Color(0xFF3B2233);
    _c.save();
    _c.translate(s * 5.7, 79.3);
    _c.scale(s.toDouble(), 1);
    _c.rotate(tilt);
    if (closed) {
      final up = sad ? -1.0 : 1.0;
      _c.drawPath(
        Path()
          ..moveTo(-3.3, .9 * up)
          ..quadraticBezierTo(0, -3.6 * up, 3.6, .9 * up)
          ..quadraticBezierTo(0, -2 * up, -3.3, .9 * up)
          ..close(),
        _fill(lash),
      );
      _c.drawPath(
        Path()
          ..moveTo(-3.3, .9 * up)
          ..quadraticBezierTo(0, -3.1 * up, 3.6, .9 * up),
        _line(lash, .8),
      );
      _c.restore();
      return;
    }
    final eye = Path()
      ..moveTo(-3.2, -.4)
      ..quadraticBezierTo(-1.6, -4.3, .8, -4)
      ..quadraticBezierTo(3.4, -3.4, 3.5, .1)
      ..quadraticBezierTo(2.6, 3.7, 0, 3.8)
      ..quadraticBezierTo(-2.5, 3.5, -3.2, -.4)
      ..close();
    _c.drawPath(eye, _fill(const Color(0xFFFFFDFF)));
    _c.save();
    _c.clipPath(eye);
    const at = Offset(.2, .1);
    final ball = Rect.fromCenter(center: at, width: 5.5, height: 7.4);
    _c.drawOval(ball, _shade(ball, [_deep(iris.$1, .35), iris.$1, iris.$2]));
    _c.drawOval(ball, _line(_deep(iris.$1, .5), .5));
    _oval(at.dx, at.dy - .3, 1.05, 1.6, _fill(_deep(iris.$1, .7)));
    _oval(at.dx, at.dy + 2.5, 1.7, .8, _fill(iris.$2.withValues(alpha: .9)));
    // 윗눈꺼풀이 드리운 그늘
    _c.drawRect(
      Rect.fromLTRB(-5, -5, 5, -2.2 + lid),
      _fill(const Color(0x553B2A55)),
    );
    _c.restore();
    _c.drawCircle(
      at + Offset(-.95 * s, -1.5 + lid * .5),
      1.15,
      _fill(const Color(0xFFFFFFFF)),
    );
    _c.drawCircle(
      at + Offset(1.1 * s, 1.5),
      .55,
      _fill(const Color(0xEEFFFFFF)),
    );
    // 두툼하고 끝이 올라간 속눈썹
    _c.translate(0, lid);
    _c.drawPath(
      Path()
        ..moveTo(-3.7, .2)
        ..quadraticBezierTo(-1.9, -4.5, .9, -4.1)
        ..quadraticBezierTo(3.1, -3.7, 3.9, -.5)
        ..lineTo(5.1, -1.9)
        ..lineTo(4.2, -2.3)
        ..lineTo(4.9, -3.3)
        ..quadraticBezierTo(3.2, -5.4, .7, -5.2)
        ..quadraticBezierTo(-2.6, -5.3, -3.7, .2)
        ..close(),
      _fill(lash),
    );
    _c.drawPath(
      Path()
        ..moveTo(-1.8, -6.1)
        ..quadraticBezierTo(.9, -7, 3.3, -5.7),
      _line(const Color(0x88C97F6C), .5),
    );
    _c.translate(0, -lid);
    _c.drawPath(
      Path()
        ..moveTo(.8, 4)
        ..quadraticBezierTo(2.6, 3.6, 3.4, 1.5),
      _line(const Color(0xBB6B3B4C), .6),
    );
    _c.restore();
  }

  void _ribbon(double x, double y, double size, Color color) {
    for (final s in [-1, 1]) {
      final p = Path()
        ..moveTo(x, y)
        ..quadraticBezierTo(
          x + s * 2.5 * size,
          y - 3 * size,
          x + s * 4.8 * size,
          y - 2.3 * size,
        )
        ..quadraticBezierTo(
          x + s * 4 * size,
          y,
          x + s * 4.8 * size,
          y + 2.4 * size,
        )
        ..quadraticBezierTo(x + s * 2.4 * size, y + 2.4 * size, x, y)
        ..close();
      _c.drawPath(p, _fill(color));
      _c.drawPath(p, _line(_deep(color, .45), .5));
    }
    _c.drawCircle(Offset(x, y), 1.1 * size, _fill(_up(color, .25)));
    _c.drawCircle(Offset(x, y), 1.1 * size, _line(_deep(color, .45), .5));
  }

  void _customer(Customer c, double x, {bool running = false}) {
    final n = c.look;
    final rude = c.kind == Kind.rude, drunk = c.kind == Kind.drunk;
    final eating = c.receipt != null && !running;
    final happy = eating && c.receipt!.faults.isEmpty;
    final angry = !eating && !running && (rude || c.patienceLeft < .3);
    final blink = !eating && !angry && (fx.t + n * 1.37) % 3.8 < .12;
    final wide = eating && math.sin(c.ate * 7).abs() > .5;
    final sway = eating
        ? math.sin(c.ate * 7) * .8
        : math.sin(fx.t * (drunk ? 2.6 : 1.6) + n) * (drunk ? 2.2 : .4);
    final half = rude ? 22.0 : const [18.5, 20.0, 19.0][n % 3];

    // 아래에서 쑥 올라와 앉고, 다 먹으면 내려간다.
    final rise = running ? 1.0 : StallPainter._presence(c);
    _c.save();
    _c.translate(0, (1 - rise) * 56);
    if (running) _c.translate(0, -math.sin(fx.t * 17).abs() * 7);
    _c.save();
    _c.translate(x, 0);
    _c.drawPath(
      StallPainter._shoulders(0, 93, half, 124),
      _line(const Color(0xE6FFFFFF), 2.2),
    );

    // 다 구워질 때까지 한두 프레임은 아직 안 보인다.
    final ready =
        _part(c, _Look.rear, Offset(0, sway)) &&
        _part(c, _Look.body, Offset(0, math.sin(fx.t * 2 + n) * .4));
    final mood = eating
        ? happy
              ? (wide ? _Look.yumWide : _Look.yum)
              : (wide ? _Look.mehWide : _Look.meh)
        : angry
        ? _Look.angry
        : blink
        ? _Look.blink
        : _Look.calm;
    if (ready && !_part(c, mood, Offset(0, sway))) {
      // 새 표정이 아직이면 이미 구운 표정으로 잠깐 버틴다.
      for (final other in const [
        _Look.calm,
        _Look.yum,
        _Look.meh,
        _Look.angry,
      ]) {
        if (_baked(c, other) && _part(c, other, Offset(0, sway))) break;
      }
    }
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

    if (eating) {
      // 먹는 손은 여섯 장면을 돌려 쓴다.
      final phase = (c.ate * 7 / (math.pi * 2) * 6).floor() % 6;
      _c.save();
      _c.translate(x, 2);
      _sheet(
        ('eat', _Cast.of(c).skin, c.order.soup),
        const Rect.fromLTRB(-20, 80, 24, 116),
        [for (var i = 0; i < 6; i++) () => _eating(c, 0, _Cast.of(c).skin, i)],
        phase,
        finest: 5,
      );
      _c.restore();
      _steam(x, 99);
    }
    _c.restore();
  }

  static Object _partKey(Customer c, _Look look) =>
      (look, c.kind, c.look, c.group != null);

  static bool _baked(Customer c, _Look look) =>
      StallPainter._baked.containsKey(_partKey(c, look));

  /// 손님의 한 부분을 찍는다. 이번 프레임에 못 구우면 false.
  bool _part(Customer c, _Look look, Offset at, {bool show = true}) =>
      _spriteSoon(
        _partKey(c, look),
        look == _Look.rear || look == _Look.body
            ? const Rect.fromLTRB(-29, 41, 29, 118)
            : const Rect.fromLTRB(-29, 41, 29, 116),
        () {
          switch (look) {
            case _Look.rear:
              _rear(c);
            case _Look.body:
              final half = c.kind == Kind.rude
                  ? 22.0
                  : const [18.5, 20.0, 19.0][c.look % 3];
              _c.translate(0, 2);
              _body(c, half, _Cast.of(c).skin);
            default:
              _head(
                c,
                eating: look.index >= _Look.meh.index,
                happy: look == _Look.yum || look == _Look.yumWide,
                angry: look == _Look.angry,
                blink: look == _Look.blink,
                wide: look == _Look.mehWide || look == _Look.yumWide,
              );
          }
        },
        at: at,
        show: show,
      );

  /// 한가한 프레임에 곧 쓸 표정을 미리 굽는다.
  void _bakeAhead() {
    if (_bakesLeft <= 0 || StallPainter._frame % 6 != 0) return;
    for (final c in _seats.nonNulls) {
      for (final look in [
        if (c.receipt == null) ...[
          _Look.blink,
          if (c.patienceLeft < .6) _Look.angry,
        ],
      ]) {
        if (_baked(c, look)) continue;
        _part(c, look, Offset.zero, show: false);
        return;
      }
    }
  }

  // ---- 먹는 모습

  void _eating(Customer c, double x, Color skin, int phase) {
    final lift = math.sin((phase + .5) / 6 * math.pi * 2) * 2;
    _c.save();
    _c.translate(x, 0);
    // 젓가락에서 입으로 이어지는 면
    for (var i = 0; i < 4; i++) {
      _c.drawPath(
        Path()
          ..moveTo(-1.5 + i, 85.5)
          ..quadraticBezierTo(-3 + i * 1.6 + lift * .4, 92, 1 + i * 1.5, 100),
        _line(i.isEven ? _noodle : _noodleDark, 1),
      );
    }
    final side = Path()
      ..moveTo(-14, 99)
      ..cubicTo(-13, 107, -7, 112, -5.5, 112)
      ..lineTo(5.5, 112)
      ..cubicTo(7, 112, 13, 107, 14, 99)
      ..close();
    _solid(side, const Color(0xFFD14A33));
    _c.save();
    _c.clipPath(side);
    for (var i = -2; i <= 2; i++) {
      _c.drawCircle(
        Offset(i * 5.6, 104.6),
        2,
        _line(const Color(0x88FFE3B0), .7),
      );
    }
    _c.restore();
    _oval(0, 99, 14, 2.7, _fill(const Color(0xFFFFEBCB)));
    _oval(
      0,
      99.3,
      12.3,
      2,
      _fill(StallPainter._soupColors(c.order.soup).first),
    );
    _ring(-5, 99.2, 1, .7);
    _ring(-2, 99.8, 0, .7);
    for (final d in [0.0, 2.1]) {
      _c.drawLine(
        Offset(1.5 + d, 97.5 + lift),
        Offset(17 + d, 88.5 + lift),
        _line(const Color(0xFF7A3B22), 1.1),
      );
    }
    // 그릇을 받친 손과 젓가락을 쥔 손
    final left = Path()
      ..addOval(
        Rect.fromCenter(
          center: const Offset(-12.6, 105),
          width: 7.4,
          height: 6,
        ),
      );
    _solid(left, skin);
    for (var i = 0; i < 3; i++) {
      _c.drawLine(
        Offset(-11.6 + i * 1.1, 103.2 + i * 1.3),
        Offset(-9.2 + i, 103.8 + i * 1.3),
        _line(_deep(skin, .4).withValues(alpha: .6), .6),
      );
    }
    final right = Path()
      ..addOval(
        Rect.fromCenter(
          center: Offset(16.4, 91 + lift),
          width: 7.2,
          height: 6.2,
        ),
      );
    _solid(right, skin);
    for (var i = 0; i < 3; i++) {
      _c.drawLine(
        Offset(13.6, 89.8 + i * 1.3 + lift),
        Offset(16, 89.4 + i * 1.3 + lift),
        _line(_deep(skin, .4).withValues(alpha: .6), .6),
      );
    }
    _c.restore();
  }
}
