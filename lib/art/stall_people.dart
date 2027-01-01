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
    final student = c.kind == Kind.student, rude = c.kind == Kind.rude;
    final grandpa = c.kind == Kind.grandpa;
    const coats = [
      Color(0xFF3F5F8E),
      Color(0xFF7A4F5E),
      Color(0xFF4D7566),
      Color(0xFF8A6A48),
    ];
    const hoods = [Color(0xFFE79A3F), Color(0xFF5B8FC7), Color(0xFFD0605A)];
    final outfit = n % 4;
    final cloth = rude
        ? const Color(0xFF97306F)
        : grandpa
        ? const Color(0xFF74814F)
        : student
        ? hoods[n % 3]
        : coats[(n ~/ 2 + outfit) % 4];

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

    if (rude) return _openCollar(cloth, skin);
    if (student) return _hoodie(cloth, n);
    if (grandpa) return _vest(cloth);
    switch (outfit) {
      case 0:
        _suit(cloth, n);
      case 1:
        _knit(cloth);
      case 2:
        _scarf(n);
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

  static const _skins = [
    Color(0xFFFFE8DA),
    Color(0xFFFFDFC9),
    Color(0xFFF9D2B6),
  ];

  /// 머리색: 뿌리, 끝, 윤기.
  static const _hairs = [
    (Color(0xFF4A3F63), Color(0xFF8A5FA0), Color(0xFFC9B4F0)),
    (Color(0xFFF4D48E), Color(0xFFF0A878), Color(0xFFFFF6D8)),
    (Color(0xFFCFD6F0), Color(0xFF9DB0E4), Color(0xFFFFFFFF)),
    (Color(0xFF9A6248), Color(0xFFD99A68), Color(0xFFFFD9AE)),
    (Color(0xFFF2B4C6), Color(0xFFD884B8), Color(0xFFFFEFF4)),
    (Color(0xFF45588C), Color(0xFF7FB0DC), Color(0xFFC4E2FF)),
    (Color(0xFFA6DACB), Color(0xFF66A9BC), Color(0xFFEFFFF8)),
  ];

  static const _irises = [
    (Color(0xFF5A2E7A), Color(0xFFC79AF0)),
    (Color(0xFF1F5F86), Color(0xFF7FE0EC)),
    (Color(0xFF8A3A2C), Color(0xFFFFB469)),
    (Color(0xFF2F6B4C), Color(0xFFA6EBA0)),
    (Color(0xFF8C2F5C), Color(0xFFFF9FC0)),
  ];

  void _headSpace(double x) {
    _c.translate(x, 92);
    _c.scale(1.08);
    _c.translate(-x, -90);
  }

  static Path _facePath() => Path()
    ..moveTo(-11.6, 70)
    ..cubicTo(-11.9, 77, -11.2, 81, -8.8, 84.2)
    ..cubicTo(-6.2, 87.5, -2.4, 89.7, 0, 90)
    ..cubicTo(2.4, 89.7, 6.2, 87.5, 8.8, 84.2)
    ..cubicTo(11.2, 81, 11.9, 77, 11.6, 70)
    ..cubicTo(11, 57, -11, 57, -11.6, 70)
    ..close();

  /// 뾰족한 가닥이 겹치는 앞머리. 오른쪽에서 왼쪽으로 끝과 골을 잇는다.
  static Path _bangs(int cut) {
    final (tips, dips) = switch (cut) {
      // 일자에 가까운 앞머리
      0 => (
        const [
          (12.0, 80.0),
          (7.6, 77.0),
          (2.8, 76.0),
          (-2.2, 76.6),
          (-7.0, 76.4),
          (-12.0, 80.0),
        ],
        const [
          (10.0, 70.5),
          (5.2, 69.5),
          (.4, 69.8),
          (-4.6, 69.5),
          (-9.8, 70.5),
        ],
      ),
      // 가운데 가르마
      1 => (
        const [
          (12.6, 83.0),
          (9.0, 78.0),
          (5.0, 74.5),
          (-3.6, 74.5),
          (-8.4, 78.4),
          (-12.6, 83.0),
        ],
        const [
          (10.8, 72.0),
          (7.0, 69.5),
          (.8, 62.5),
          (-6.0, 69.5),
          (-10.6, 72.0),
        ],
      ),
      // 한쪽으로 넘긴 머리
      2 => (
        const [
          (12.6, 81.0),
          (9.4, 75.0),
          (-1.0, 77.0),
          (-5.4, 78.4),
          (-9.0, 78.0),
          (-12.6, 82.0),
        ],
        const [
          (10.8, 69.5),
          (5.6, 63.5),
          (-3.2, 71.5),
          (-7.2, 72.5),
          (-10.8, 73.0),
        ],
      ),
      // 짧고 부스스한 머리
      _ => (
        const [
          (12.8, 76.5),
          (8.4, 74.5),
          (4.4, 77.2),
          (-.4, 74.4),
          (-5.0, 77.6),
          (-9.0, 74.6),
          (-12.8, 77.0),
        ],
        const [
          (10.6, 69.5),
          (6.6, 69.0),
          (2.0, 69.0),
          (-2.8, 69.2),
          (-7.2, 69.5),
          (-10.8, 70.0),
        ],
      ),
    };
    final p = Path()..moveTo(-13.4, 75);
    if (cut == 3) {
      for (final (x, y) in const [
        (-17.0, 69.0),
        (-14.2, 65.5),
        (-17.2, 60.5),
        (-11.6, 59.0),
        (-10.4, 53.5),
        (-4.6, 56.2), //
        (-.6, 51.6),
        (3.4, 55.6),
        (9.6, 53.0),
        (10.8, 58.4),
        (16.6, 59.8),
        (14.2, 65.0),
        (17.0, 69.4),
      ]) {
        p.lineTo(x, y);
      }
      p.lineTo(13.4, 75);
    } else {
      p.cubicTo(-16.6, 49.5, 16.6, 49.5, 13.4, 75);
    }
    for (var i = 0; i < tips.length; i++) {
      final (x, y) = tips[i];
      if (i == 0) {
        p.quadraticBezierTo(13.4, y - 2, x, y);
      } else {
        final (dx, dy) = dips[i - 1];
        final (px, py) = tips[i - 1];
        p.quadraticBezierTo(px - 1.3, py - 4, dx, dy);
        p.quadraticBezierTo(dx - .3, y - 3.4, x, y);
      }
    }
    return p
      ..quadraticBezierTo(-13.6, 79, -13.4, 75)
      ..close();
  }

  static Path _sideLock(int s, double length) => Path()
    ..moveTo(s * 9.8, 68)
    ..cubicTo(s * 15.2, 74, s * 14.8, 84, s * 12.4, 84 + length)
    ..cubicTo(s * 11.6, 86, s * 10.8, 80, s * 9.8, 68)
    ..close();

  static Path _backHair(int length) {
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

  static Path _beastEars(bool round) {
    final p = Path();
    for (final s in [-1, 1]) {
      if (round) {
        p.addOval(Rect.fromCircle(center: Offset(s * 11.2, 58.6), radius: 4.8));
      } else {
        p
          ..moveTo(s * 4.6, 58)
          ..quadraticBezierTo(s * 8, 51.5, s * 13.4, 49.6)
          ..quadraticBezierTo(s * 16, 57, s * 14.4, 66)
          ..close();
      }
    }
    return p;
  }

  /// 만화 선을 두른 머리카락 한 덩이.
  void _lock(Path p, (Color, Color, Color) hair, {double deep = 0}) {
    final (root, tip, _) = hair;
    _c.drawPath(
      p,
      Paint()
        ..shader = ui.Gradient.linear(
          const Offset(0, 58),
          const Offset(0, 106),
          [_deep(root, deep), _deep(tip, deep)],
          const [.15, .9],
        ),
    );
    _c.drawPath(p, _line(_deep(root, .5), .6));
  }

  void _gloss(Path bangs, (Color, Color, Color) hair) {
    final (root, _, shine) = hair;
    _c.save();
    _c.clipPath(bangs);
    // 정수리에서 내려오는 결
    for (var i = -5; i <= 5; i++) {
      if (i == 0) continue;
      _c.drawPath(
        Path()
          ..moveTo(i * .9, 55)
          ..quadraticBezierTo(i * 2.5, 61, i * 2.45, 74),
        _line(_deep(root, .38).withValues(alpha: .4), .55),
      );
    }
    // 천사링: 들쭉날쭉한 윤기 띠
    for (var i = -6; i <= 6; i++) {
      final x = i * 1.85, y = 62.6 + x * x * .036;
      if (i == -3 || i == 2) continue;
      final tall = const [2.6, 3.8, 1.8, 3.1][(i + 6) % 4];
      _c.drawPath(
        Path()
          ..moveTo(x - 1, y)
          ..lineTo(x + 1, y)
          ..lineTo(x + .2, y + tall)
          ..close(),
        _fill(shine.withValues(alpha: .55)),
      );
    }
    _c.restore();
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

  void _mouth(
    Customer c, {
    required bool eating,
    required bool angry,
    required bool wide,
  }) {
    const line = Color(0xFF9A4A4C), inside = Color(0xFFB5444F);
    if (eating) {
      final open = wide ? 1.9 : 1.1;
      _oval(0, 85.6, 1.7, open, _fill(inside));
      _oval(
        0,
        85.6 + open * .45,
        1.1,
        open * .45,
        _fill(const Color(0xFFFF9C9A)),
      );
      return;
    }
    if (angry) {
      _c.drawPath(
        Path()
          ..moveTo(-2.1, 86.2)
          ..quadraticBezierTo(-1, 84.4, 0, 85.5)
          ..quadraticBezierTo(1, 84.4, 2.1, 86.2),
        _line(line, .8),
      );
      return;
    }
    switch (c.look % 3) {
      case 0:
        _c.drawPath(
          Path()
            ..moveTo(-2, 85)
            ..quadraticBezierTo(0, 86.9, 2, 85),
          _line(line, .8),
        );
      case 1: // 활짝 벌린 입
        final p = Path()
          ..moveTo(-2.5, 84.6)
          ..quadraticBezierTo(0, 85.3, 2.5, 84.6)
          ..quadraticBezierTo(1.8, 87.9, 0, 87.9)
          ..quadraticBezierTo(-1.8, 87.9, -2.5, 84.6)
          ..close();
        _c.drawPath(p, _fill(inside));
        _c.save();
        _c.clipPath(p);
        _oval(0, 87.9, 1.6, 1.1, _fill(const Color(0xFFFF9C9A)));
        _c.restore();
        _c.drawPath(p, _line(line, .5));
      default: // 고양이 입과 덧니
        _c.drawPath(
          Path()
            ..moveTo(-2.4, 84.8)
            ..quadraticBezierTo(-1.2, 86.7, 0, 85.1)
            ..quadraticBezierTo(1.2, 86.7, 2.4, 84.8),
          _line(line, .8),
        );
        _c.drawPath(
          Path()
            ..moveTo(.9, 85.7)
            ..lineTo(1.4, 87)
            ..lineTo(1.9, 85.5)
            ..close(),
          _fill(const Color(0xFFFFFFFF)),
        );
    }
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
      _line(const Color(0xFFFFFFFF), 3.4),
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

    if (eating && c.snack != null) {
      _snackEating(c, x);
    } else if (eating) {
      // 먹는 손은 여섯 장면을 돌려 쓴다.
      final phase = (c.ate * 7 / (math.pi * 2) * 6).floor() % 6;
      _c.save();
      _c.translate(x, 2);
      _sheet(
        ('eat', (n * 2 + 1) % 3, c.order.soup),
        const Rect.fromLTRB(-20, 80, 24, 116),
        [
          for (var i = 0; i < 6; i++)
            () => _eating(c, 0, _skins[(n * 2 + 1) % 3], i),
        ],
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
            ? const Rect.fromLTRB(-29, 43, 29, 118)
            : const Rect.fromLTRB(-25, 43, 25, 100),
        () {
          switch (look) {
            case _Look.rear:
              _rear(c);
            case _Look.body:
              final half = c.kind == Kind.rude
                  ? 22.0
                  : const [18.5, 20.0, 19.0][c.look % 3];
              _c.translate(0, 2);
              _body(c, half, _skins[(c.look * 2 + 1) % 3]);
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

  /// 손님 머리를 그리는 데 쓰는 것들.
  ({
    Color skin,
    (Color, Color, Color) hair,
    (Color, Color) iris,
    int cut,
    int back,
    bool beast,
  })
  _styleOf(Customer c) {
    final rude = c.kind == Kind.rude, student = c.kind == Kind.student;
    final grandpa = c.kind == Kind.grandpa;
    final n = c.look;
    final skin = _skins[(n * 2 + 1) % 3];
    final hair = rude
        ? const (Color(0xFFC2412E), Color(0xFFF08A3C), Color(0xFFFFD29A))
        : grandpa
        ? const (Color(0xFFDCDDE6), Color(0xFFB4B8CC), Color(0xFFFFFFFF))
        : _hairs[(n * 3 + (student ? 1 : 0)) % _hairs.length];
    final iris = rude ? _irises[2] : _irises[(n * 2) % _irises.length];
    final cut = rude
        ? 3
        : grandpa
        ? 2
        : n % 4;
    // 짧은 앞머리는 짧은 뒷머리와 짝을 짓는다.
    final back = cut == 3 || grandpa ? 3 : (n ~/ 2 + (student ? 1 : 0)) % 3;
    final beast = !rude && !grandpa && (n % 5 == 1 || n % 5 == 2);

    return (
      skin: skin,
      hair: hair,
      iris: iris,
      cut: cut,
      back: back,
      beast: beast,
    );
  }

  /// 흰 테두리와 뒷머리.
  void _rear(Customer c) {
    final (:hair, :cut, :back, :beast, skin: _, iris: _) = _styleOf(c);
    final n = c.look, grandpa = c.kind == Kind.grandpa;
    final bangs = _bangs(cut), rear = _backHair(back), face = _facePath();
    final ears = beast ? _beastEars(n % 5 == 2) : null;
    final locks = [
      if (cut != 3 && !grandpa)
        for (final s in [-1, 1]) _sideLock(s, back == 3 ? 4 : 11),
    ];

    final white = _line(const Color(0xFFFFFFFF), 3.4);
    _headSpace(0);
    for (final p in [rear, bangs, face, ?ears, ...locks]) {
      _c.drawPath(p, white);
    }
    _lock(rear, hair, deep: .22);
  }

  void _head(
    Customer c, {
    required bool eating,
    required bool happy,
    required bool angry,
    required bool blink,
    required bool wide,
  }) {
    final (:skin, :hair, :iris, :cut, :back, :beast) = _styleOf(c);
    final n = c.look;
    final rude = c.kind == Kind.rude, grandpa = c.kind == Kind.grandpa;
    final drunk = c.kind == Kind.drunk;
    final bangs = _bangs(cut), face = _facePath();
    final ears = beast ? _beastEars(n % 5 == 2) : null;
    final locks = [
      if (cut != 3 && !grandpa)
        for (final s in [-1, 1]) _sideLock(s, back == 3 ? 4 : 11),
    ];

    _c.save();
    _headSpace(0);
    if (cut == 3 || grandpa) {
      for (final s in [-1, 1]) {
        _oval(s * 12, 78.5, 2, 3, _fill(skin));
        _oval(s * 12, 78.5, 2, 3, _line(const Color(0xFFB9776A), .5));
      }
    }
    _c.drawPath(face, _fill(skin));
    _c.save();
    _c.clipPath(face);
    // 앞머리가 드리운 그늘과 왼쪽 볼의 그늘: 경계가 또렷한 만화 명암
    const shadow = Color(0x66E58F86);
    _c.drawPath(bangs.shift(const Offset(-.5, 2)), _fill(shadow));
    _c.drawPath(
      Path()
        ..moveTo(-12, 72)
        ..quadraticBezierTo(-8.8, 83, -1, 90.5)
        ..lineTo(-12, 91)
        ..close(),
      _fill(const Color(0x33E58F86)),
    );
    for (final s in [-1, 1]) {
      _glow(
        Offset(s * 7.8, 84),
        drunk ? 5.4 : 4,
        drunk ? const Color(0xE6FF5A5A) : const Color(0x99FF8A8A),
      );
      for (final d in [-1.0, .6]) {
        _c.drawLine(
          Offset(s * 7.8 + d + .5, 83.2),
          Offset(s * 7.8 + d - .3, 84.9),
          _line(const Color(0x99E8635F), .5),
        );
      }
    }
    _c.restore();
    _c.drawPath(face, _line(const Color(0xFFB9776A), .6));
    _c.drawLine(
      const Offset(.2, 82.6),
      const Offset(-.3, 83.3),
      _line(const Color(0xFFD08A78), .7),
    );
    _mouth(c, eating: eating, angry: angry, wide: wide);

    final wink = !angry && !eating && n % 6 == 4;
    for (final s in [-1, 1]) {
      _anEye(
        s,
        iris,
        closed: eating || blink || grandpa && !angry || wink && s == 1,
        sad: eating && !happy || blink && !wink,
        lid: drunk
            ? 2.2
            : angry
            ? .9
            : 0,
        tilt: angry ? .16 : 0,
      );
    }

    for (final p in locks) {
      _lock(p, hair);
    }
    if (ears != null) {
      _lock(ears, hair);
      for (final s in [-1, 1]) {
        if (n % 5 == 2) {
          _c.drawCircle(
            Offset(s * 11.2, 58.8),
            2.7,
            _fill(const Color(0xFFFFC2C4)),
          );
        } else {
          _c.drawPath(
            Path()
              ..moveTo(s * 8, 57.6)
              ..quadraticBezierTo(s * 10, 53.8, s * 12.6, 52.4)
              ..quadraticBezierTo(s * 13.8, 57, s * 13, 61.5)
              ..close(),
            _fill(const Color(0xFFFFC2C4)),
          );
        }
      }
    }
    _lock(bangs, hair);
    _gloss(bangs, hair);
    // 눈썹은 앞머리 위로 비쳐 보이게
    for (final s in [-1, 1]) {
      _c.drawPath(
        Path()
          ..moveTo(s * 3.2, angry ? 73.6 : 72)
          ..quadraticBezierTo(
            s * 6,
            angry ? 71 : 70.6,
            s * 8.6,
            angry ? 70 : 72,
          ),
        _line(_deep(hair.$1, .45).withValues(alpha: .85), .9),
      );
    }
    _trinkets(c, hair, cut: cut, back: back, beast: beast);
    if (angry && !rude) _vein();
    _c.restore();
    if (c.group != null) {
      _headSpace(0);
      _headband(0, 0);
    }
  }

  /// 손님마다 다른 장신구.
  void _trinkets(
    Customer c,
    (Color, Color, Color) hair, {
    required int cut,
    required int back,
    required bool beast,
  }) {
    final n = c.look;
    switch (c.kind) {
      case Kind.rude:
        // 작은 뿔과 이마에 올린 선글라스
        for (final s in [-1, 1]) {
          final horn = Path()
            ..moveTo(s * 6, 57.5)
            ..quadraticBezierTo(s * 8, 52.5, s * 12.6, 50.4)
            ..quadraticBezierTo(s * 12.8, 55.5, s * 10.6, 60)
            ..close();
          _c.drawPath(
            horn,
            _shade(horn.getBounds(), const [
              Color(0xFFFFE3B0),
              Color(0xFF7A2A30),
            ]),
          );
          _c.drawPath(horn, _line(const Color(0xFF4A1820), .6));
          final lens = Rect.fromCenter(
            center: Offset(s * 5, 66.4),
            width: 8.4,
            height: 5.4,
          );
          _round(
            lens,
            2.4,
            _shade(lens, const [Color(0xFF2A2036), Color(0xFF7A4A86)]),
          );
          _round(lens, 2.4, _line(_gold, .7));
          _c.drawLine(
            Offset(s * 5 - 2, 65.6),
            Offset(s * 5 - .4, 64.8),
            _line(const Color(0xCCFFFFFF), .8),
          );
        }
        _c.drawLine(
          const Offset(-.9, 66),
          const Offset(.9, 66),
          _line(_gold, .8),
        );
        return;
      case Kind.grandpa:
        // 동그란 안경, 콧수염, 짧은 턱수염
        const white = Color(0xFFF6F5FA), edge = Color(0xFF9A9CB4);
        for (final s in [-1, 1]) {
          _c.drawCircle(
            Offset(s * 5.7, 79.4),
            4.6,
            _line(const Color(0xFFB98A3E), .8),
          );
          final tache = Path()
            ..moveTo(0, 83.8)
            ..quadraticBezierTo(s * 3, 82.8, s * 6.4, 85.6)
            ..quadraticBezierTo(s * 3, 86.4, 0, 84.9)
            ..close();
          _c.drawPath(tache, _fill(white));
          _c.drawPath(tache, _line(edge, .5));
        }
        _c.drawLine(
          const Offset(-1.1, 79),
          const Offset(1.1, 79),
          _line(const Color(0xFFB98A3E), .8),
        );
        final beard = Path()
          ..moveTo(-4.4, 87.6)
          ..quadraticBezierTo(-2.6, 94, 0, 96)
          ..quadraticBezierTo(2.6, 94, 4.4, 87.6)
          ..quadraticBezierTo(0, 89.6, -4.4, 87.6)
          ..close();
        _c.drawPath(beard, _fill(white));
        _c.drawPath(beard, _line(edge, .5));
        return;
      case Kind.drunk:
        // 머리에 묶은 넥타이와 비눗방울
        _c.drawPath(
          Path()
            ..moveTo(-14, 69.5)
            ..quadraticBezierTo(0, 62.5, 14, 69.5),
          _line(const Color(0xFF8E2A22), 3.6),
        );
        _c.drawPath(
          Path()
            ..moveTo(-14, 69.5)
            ..quadraticBezierTo(0, 62.5, 14, 69.5),
          _line(_red, 2.6),
        );
        final tail = Path()
          ..moveTo(13, 68.5)
          ..lineTo(18.5, 74)
          ..lineTo(17, 84)
          ..lineTo(13.4, 80.5)
          ..close();
        _c.drawPath(tail, _fill(_red));
        _c.drawPath(tail, _line(const Color(0xFF8E2A22), .6));
        return;
      case Kind.office || Kind.student:
        break;
    }
    const ribbons = [Color(0xFFE4574A), Color(0xFF4A86C8), Color(0xFFF0B03C)];
    final color = ribbons[n % 3];
    if (back == 2) {
      for (final s in [-1, 1]) {
        _ribbon(s * 13.6, 64.5, .95, color);
      }
    } else if (!beast && n % 4 == 1) {
      // 베레모
      final beret = Path()
        ..moveTo(-14.6, 63)
        ..cubicTo(-17.5, 52, 6, 48, 14.6, 57.5)
        ..quadraticBezierTo(16, 61, 12.8, 62.4)
        ..quadraticBezierTo(0, 57.5, -14.6, 63)
        ..close();
      _c.drawPath(
        beret,
        _shade(beret.getBounds(), [_up(color, .2), _deep(color, .2)]),
      );
      _c.drawPath(beret, _line(_deep(color, .5), .6));
    } else if (n.isEven) {
      // 머리핀
      _star(const Offset(-9.6, 70.5), 2.9, _gold);
      _star(const Offset(-9.6, 70.5), 1.3, const Color(0xFFFFFFFF));
    }
    if (cut == 0 && back != 2) {
      // 바보털
      final sprout = Path()
        ..moveTo(-1, 56)
        ..quadraticBezierTo(-3, 51, 3.4, 50.6)
        ..quadraticBezierTo(.2, 52.4, 1, 56.4)
        ..close();
      _lock(sprout, hair);
    }
    if (n % 7 == 3) {
      for (final s in [-1, 1]) {
        final lens = Rect.fromCenter(
          center: Offset(s * 5.7, 79.6),
          width: 9.4,
          height: 8,
        );
        _round(lens, 3, _fill(const Color(0x22D8F2FF)));
        _round(lens, 3, _line(const Color(0xFF5A3040), .75));
      }
      _c.drawLine(
        const Offset(-1, 79),
        const Offset(1, 79),
        _line(const Color(0xFF5A3040), .75),
      );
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
