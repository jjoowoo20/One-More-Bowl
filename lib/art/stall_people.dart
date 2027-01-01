part of 'stall_painter.dart';

/// 손님 그림. 빛은 오른쪽 위 등불에서 온다.
extension _People on StallPainter {
  static const _rim = Color(0x99FFC07A);

  static Color _up(Color c, double k) =>
      Color.lerp(c, const Color(0xFFFFE9C8), k)!;
  static Color _deep(Color c, double k) =>
      Color.lerp(c, const Color(0xFF1C1230), k)!;

  void _customer(Customer c, double x, {bool running = false}) {
    final rude = c.kind == Kind.rude, student = c.kind == Kind.student;
    final grandpa = c.kind == Kind.grandpa, drunk = c.kind == Kind.drunk;
    final n = c.look;
    const skins = [
      Color(0xFFF7CDA4),
      Color(0xFFEBB78C),
      Color(0xFFFBDCC0),
      Color(0xFFD99F74),
    ];
    const hairs = [
      Color(0xFF2E2230),
      Color(0xFF6A3F28),
      Color(0xFF2B3350),
      Color(0xFF8C5A34),
      Color(0xFF45262A), //
    ];
    final skin = rude ? const Color(0xFFE3A578) : skins[(n * 3 + 1) % 4];
    final hair = grandpa ? const Color(0xFFD9D5CF) : hairs[(n * 2) % 5];
    final eating = c.receipt != null && !running;
    final happy = eating && c.receipt!.faults.isEmpty;
    final angry = !eating && !running && (rude || c.patienceLeft < .3);
    final sway = eating
        ? math.sin(c.ate * 7) * .9
        : math.sin(fx.t * (drunk ? 2.6 : 1.6) + n) * (drunk ? 2.4 : .4);
    final breath = math.sin(fx.t * 2 + n) * .5;
    final build = rude ? 27.0 : const [22.5, 25.0, 21.0][n % 3];
    final style = grandpa
        ? 6
        : rude
        ? 3
        : drunk
        ? 0
        : (n * 5 + (student ? 1 : 0)) % 6;

    // 아래에서 쑥 올라와 앉고, 다 먹으면 내려간다.
    final rise = running ? 1.0 : StallPainter._presence(c);
    _c.save();
    _c.translate(0, (1 - rise) * 54);
    if (running) _c.translate(0, -math.sin(fx.t * 17).abs() * 7);

    _c.save();
    _c.translate(x, 0);
    // 뒤로 번지는 그림자가 배경에서 사람을 띄운다.
    _glow(const Offset(-3, 88), 36, const Color(0x66100A1E));
    _c.save();
    _c.translate(0, sway);
    _hairBack(style, hair);
    _c.restore();

    _c.save();
    _c.translate(0, breath);
    _body(c, build, skin);
    _c.restore();

    _c.translate(0, sway);
    _face(skin, n, grandpa || rude);
    _features(c, skin, hair, eating: eating, happy: happy, angry: angry);
    _hairFront(style, hair, n.isOdd);
    if (style == 5) _cap(n);
    if (grandpa) _flatCap();
    if (!rude && !grandpa && n % 4 == 2) _glasses();
    if (angry && !rude) _vein();
    _c.restore();

    if (rude) _rudeLook(x, sway);
    if (grandpa) _grandpaLook(x, sway);
    if (drunk) _drunkLook(x, sway);
    if (c.group != null) _headband(x, sway);
    if (eating) _eating(c, x, skin);
    _c.restore();
  }

  /// 모양을 채우고 오른쪽 가장자리에 등불 빛을 입힌다.
  void _solid(Path p, Color color, {double light = .22, double dark = .42}) {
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
      ..moveTo(-4.4, 82)
      ..lineTo(4.4, 82)
      ..quadraticBezierTo(4.4, 90, 6.5, 92.5)
      ..quadraticBezierTo(0, 97, -6.5, 92.5)
      ..quadraticBezierTo(-4.4, 90, -4.4, 82)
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

  // ---- 얼굴

  void _face(Color skin, int n, bool square) {
    final w = square ? 11.9 : const [11.3, 11.7, 10.9][n % 3];
    final jaw = square ? 6.2 : const [3.8, 4.8, 3.2][(n ~/ 2) % 3];
    for (final s in [-1, 1]) {
      _solid(
        Path()..addOval(
          Rect.fromCenter(
            center: Offset(s * (w + .2), 77.4),
            width: 5,
            height: 6.8,
          ),
        ),
        _deep(skin, .08),
      );
      _c.drawArc(
        Rect.fromCenter(
          center: Offset(s * (w + .3), 77.4),
          width: 2.4,
          height: 3.8,
        ),
        s > 0 ? -1.6 : 1.5,
        3.1,
        false,
        _line(_deep(skin, .42).withValues(alpha: .7), .8),
      );
    }
    final face = Path()
      ..moveTo(-w, 72)
      ..cubicTo(-w, 59, w, 59, w, 72)
      ..cubicTo(w, 80.5, w * .68, 86, jaw, 88)
      ..quadraticBezierTo(0, 89.8, -jaw, 88)
      ..cubicTo(-w * .68, 86, -w, 80.5, -w, 72)
      ..close();
    _c.drawPath(
      face,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(.35, -.15),
          radius: .78,
          colors: [_up(skin, .42), skin, _deep(skin, .2)],
          stops: const [0, .58, 1],
        ).createShader(face.getBounds()),
    );
    _c.save();
    _c.clipPath(face);
    // 왼쪽 볼의 그늘, 이마에 드리운 머리 그림자, 턱 밑 반사광
    _oval(-w - 1.5, 80, 6.5, 12, _fill(_deep(skin, .55).withValues(alpha: .2)));
    _oval(0, 64, 13, 7.5, _fill(_deep(skin, .6).withValues(alpha: .26)));
    for (final s in [-1, 1]) {
      _glow(Offset(s * 6.8, 81.2), 4.4, const Color(0x8CF2735E));
    }
    _glow(const Offset(6, 78.6), 3.2, const Color(0x66FFF3DC));
    _c.drawPath(
      Path()
        ..moveTo(3, 89)
        ..quadraticBezierTo(w * .8, 85, w - .2, 74),
      _line(_rim.withValues(alpha: .5), 1.4),
    );
    _c.restore();
  }

  void _features(
    Customer c,
    Color skin,
    Color hair, {
    required bool eating,
    required bool happy,
    required bool angry,
  }) {
    final n = c.look;
    final shade = _deep(skin, .48);
    const irises = [Color(0xFF6A3E22), Color(0xFF3F5E4A), Color(0xFF40507E)];
    final blink = (fx.t + n * 1.37) % 3.8 < .13;
    final tired = c.kind == Kind.drunk;
    for (final s in [-1, 1]) {
      final ex = s * 4.9;
      _oval(ex, 76.2, 3.6, 2.8, _fill(shade.withValues(alpha: .1)));
      if (eating || blink) {
        _c.drawPath(
          Path()
            ..moveTo(ex - 2.5, 77.4)
            ..quadraticBezierTo(ex, happy ? 74 : 78.6, ex + 2.5, 77.4),
          _line(const Color(0xFF2A1A22), 1.2),
        );
      } else {
        final open = tired
            ? 1.25
            : angry
            ? 1.7
            : 2.25;
        final eye = Path()
          ..moveTo(ex - 2.7, 77.2)
          ..quadraticBezierTo(ex, 77.2 - open * 1.9, ex + 2.7, 77)
          ..quadraticBezierTo(ex, 77.2 + open * 1.15, ex - 2.7, 77.2)
          ..close();
        _c.drawPath(eye, _fill(const Color(0xFFFFFCF6)));
        _c.save();
        _c.clipPath(eye);
        // 손에 든 것을 눈으로 좇는다.
        final look = ((hand.at.dx - 160) / 160).clamp(-1.0, 1.0) * .6;
        final iris = Offset(ex + look, 76.7);
        _c.drawCircle(iris, 1.95, _fill(_deep(irises[n % 3], .35)));
        _c.drawCircle(iris + const Offset(0, .4), 1.45, _fill(irises[n % 3]));
        _c.drawCircle(iris, .9, _fill(const Color(0xFF140C14)));
        _oval(ex, 74.7, 3.2, 1.1, _fill(const Color(0x44201020)));
        _c.restore();
        _c.drawCircle(
          Offset(ex + look + .7, 75.9),
          .62,
          _fill(const Color(0xFFFFFFFF)),
        );
        _c.drawPath(
          Path()
            ..moveTo(ex - 2.9, 77.3)
            ..quadraticBezierTo(ex, 77 - open * 2, ex + 2.9, 76.9),
          _line(const Color(0xFF2A1A22), 1.25),
        );
        if (n % 3 == 1) {
          _c.drawLine(
            Offset(ex + s * 2.7, 76.6),
            Offset(ex + s * 3.9, 75.4),
            _line(const Color(0xFF2A1A22), .9),
          );
        }
      }
      // 눈썹
      final inY = angry ? 73.6 : 72.3, outY = angry ? 70.9 : 72.4;
      _c.drawPath(
        Path()
          ..moveTo(ex - s * 2.6, inY - .7)
          ..quadraticBezierTo(
            ex + s * .4,
            (inY + outY) / 2 - 1.7,
            ex + s * 3.4,
            outY,
          )
          ..quadraticBezierTo(
            ex + s * .4,
            (inY + outY) / 2 - .1,
            ex - s * 2.6,
            inY + .6,
          )
          ..close(),
        _fill(_deep(hair, .25)),
      );
    }
    // 코: 그늘진 왼쪽 면과 콧등의 빛
    _c.drawPath(
      Path()
        ..moveTo(-.5, 76.5)
        ..quadraticBezierTo(-1.1, 79.6, -2, 81)
        ..quadraticBezierTo(-.6, 82.6, 1.5, 81.5),
      _line(shade.withValues(alpha: .62), .9),
    );
    _c.drawLine(
      const Offset(.7, 76.4),
      const Offset(.9, 79.6),
      _line(const Color(0x88FFF6E4), 1),
    );
    _c.drawCircle(const Offset(.7, 80.4), .75, _fill(const Color(0xAAFFF6E4)));
    // 입
    if (eating) {
      final open = .9 + math.sin(c.ate * 7).abs() * 1.3;
      _oval(0, 84.6, 2.5, open + .5, _fill(const Color(0xFFB4564A)));
      _oval(0, 84.7, 1.9, open, _fill(const Color(0xFF5E1F22)));
      _oval(
        0,
        84.6 + open * .5,
        1.3,
        open * .4,
        _fill(const Color(0xFFE07A70)),
      );
      return;
    }
    final bend = angry ? -1.5 : 1.3;
    _c.drawPath(
      Path()
        ..moveTo(-2.9, 84.4 - bend * .35)
        ..quadraticBezierTo(0, 84.4 + bend, 2.9, 84.4 - bend * .35)
        ..quadraticBezierTo(0, 84.4 + bend + 1.9, -2.9, 84.4 - bend * .35)
        ..close(),
      _fill(const Color(0xCCD2705F)),
    );
    _c.drawPath(
      Path()
        ..moveTo(-3.2, 84.3 - bend * .4)
        ..quadraticBezierTo(0, 84.4 + bend, 3.2, 84.3 - bend * .4),
      _line(const Color(0xFF7E322E), .9),
    );
    _c.drawLine(
      const Offset(-1, 87),
      const Offset(1.2, 87),
      _line(shade.withValues(alpha: .35), .7),
    );
  }

  void _glasses() {
    for (final s in [-1, 1]) {
      final lens = Rect.fromCenter(
        center: Offset(s * 5, 77),
        width: 8.2,
        height: 6.8,
      );
      _round(lens, 2.8, _fill(const Color(0x22CFEFFF)));
      _round(lens, 2.8, _line(const Color(0xFF33232C), 1.05));
      _c.drawLine(
        Offset(s * 5 - 2, 76.2),
        Offset(s * 5 - .2, 74.6),
        _line(const Color(0xAAFFFFFF), .8),
      );
      _c.drawLine(
        Offset(s * 9, 76.4),
        Offset(s * 11.6, 75.6),
        _line(const Color(0xFF33232C), .9),
      );
    }
    _c.drawArc(
      const Rect.fromLTWH(-1.3, 75.3, 2.6, 2),
      math.pi,
      math.pi,
      false,
      _line(const Color(0xFF33232C), .9),
    );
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

  // ---- 머리

  void _strands(Path p, Color hair, {bool curly = false}) {
    _solid(p, hair, light: .1, dark: .45);
    _c.save();
    _c.clipPath(p);
    if (!curly) {
      for (var i = -6; i <= 6; i++) {
        final light = i % 3 == 0;
        _c.drawPath(
          Path()
            ..moveTo(i * .7 + 2, 57)
            ..cubicTo(i * 1.9, 61, i * 2.5, 66, i * 2.35, 80),
          _line(
            (light ? _up(hair, .4) : _deep(hair, .55)).withValues(
              alpha: light ? .5 : .45,
            ),
            light ? .8 : .7,
          ),
        );
      }
    }
    // 정수리의 윤기
    _c.drawPath(
      Path()
        ..moveTo(-8.5, 66.5)
        ..quadraticBezierTo(0, 59.5, 9.5, 65.5),
      _line(const Color(0x20FFF2DC), 2.6),
    );
    _c.drawPath(
      Path()
        ..moveTo(1, 62)
        ..quadraticBezierTo(5.5, 62.2, 9, 65),
      _line(const Color(0x4DFFF2DC), 1),
    );
    _c.restore();
  }

  void _hairBack(int style, Color hair) {
    final p = Path();
    switch (style) {
      case 2: // 긴 생머리
        p
          ..moveTo(-13.6, 72)
          ..cubicTo(-16.5, 84, -15, 95, -16.5, 103)
          ..quadraticBezierTo(0, 108, 16.5, 103)
          ..cubicTo(15, 95, 16.5, 84, 13.6, 72)
          ..cubicTo(13, 56, -13, 56, -13.6, 72)
          ..close();
      case 4: // 묶은 머리
        p
          ..addOval(const Rect.fromLTWH(2, 51, 13, 12))
          ..addOval(
            Rect.fromCenter(center: const Offset(0, 72), width: 27, height: 26),
          );
      default:
        p.addOval(
          Rect.fromCenter(
            center: const Offset(0, 72),
            width: 26.6,
            height: style == 6 ? 25 : 27,
          ),
        );
    }
    _solid(p, _deep(hair, .22), dark: .6);
    if (style == 2) {
      for (final s in [-1, 1]) {
        for (var i = 0; i < 3; i++) {
          _c.drawPath(
            Path()
              ..moveTo(s * (12.4 + i * .8), 78)
              ..quadraticBezierTo(
                s * (14.6 + i * .4),
                90,
                s * (11.5 + i * 1.7),
                103,
              ),
            _line(
              (i == 1 ? _up(hair, .35) : _deep(hair, .6)).withValues(alpha: .5),
              .8,
            ),
          );
        }
      }
    }
    if (style == 4) {
      _c.drawArc(
        const Rect.fromLTWH(4, 53, 9, 8),
        3.4,
        2.4,
        false,
        _line(_up(hair, .5), 1),
      );
      _round(
        const Rect.fromLTWH(3.5, 60, 7, 2.4),
        1.2,
        _fill(const Color(0xFFE4574A)),
      );
    }
  }

  void _hairFront(int style, Color hair, bool flip) {
    _c.save();
    if (flip) _c.scale(-1, 1);
    final side = Path()
      ..moveTo(-12.9, 78)
      ..cubicTo(-16, 54.5, 16, 54.5, 12.9, 78)
      ..cubicTo(12.2, 72.5, 10.4, 69.5, 7, 67.4)
      ..cubicTo(4, 71, -2, 72.4, -7.4, 70)
      ..quadraticBezierTo(-10.6, 71.5, -12.9, 78)
      ..close();
    switch (style) {
      case 1: // 뾰족머리
        final p = Path()..moveTo(-13.2, 77);
        const tips = [
          (-16.5, 66.0),
          (-11.5, 64.0),
          (-13.5, 56.5),
          (-6.6, 59.5),
          (-5.0, 51.5),
          (-.2, 57.5), //
          (4.0, 50.5),
          (6.4, 58.0),
          (12.5, 54.0),
          (11.5, 63.0),
          (16.8, 64.0),
          (13.2, 77.0),
        ];
        for (final (x, y) in tips) {
          p.lineTo(x, y);
        }
        for (final (x, y) in [
          (10.2, 69.5),
          (8.0, 73.5),
          (5.0, 68.5),
          (1.6, 73.0),
          (-2.0, 68.3),
          (-5.6, 73.0),
          (-8.4, 69.0),
          (-10.8, 73.0), //
        ]) {
          p.lineTo(x, y);
        }
        _strands(p..close(), hair);
      case 2: // 가지런한 앞머리
        final p = Path()
          ..moveTo(-13.2, 82)
          ..cubicTo(-16.4, 54, 16.4, 54, 13.2, 82)
          ..quadraticBezierTo(11.4, 76, 10.6, 71.6);
        for (var i = 4; i >= -4; i--) {
          p.quadraticBezierTo(i * 2.35 + 1.2, 73.6, i * 2.35 - 1.1, 71);
        }
        p
          ..quadraticBezierTo(-11.4, 76, -13.2, 82)
          ..close();
        _strands(p, hair);
      case 3: // 곱슬
        final p = Path();
        const curls = [
          (-12.5, 71.0, 4.0),
          (-11.5, 64.5, 4.6),
          (-7.0, 60.0, 5.0),
          (-.8, 58.2, 5.4),
          (5.6, 59.4, 5.2), //
          (10.8, 63.6, 4.8),
          (12.8, 70.4, 4.0),
          (-5.4, 66.4, 4.4),
          (1.0, 65.6, 4.6),
          (7.2, 66.6, 4.2),
        ];
        for (final (x, y, r) in curls) {
          p.addOval(Rect.fromCircle(center: Offset(x, y), radius: r));
        }
        _strands(p, hair, curly: true);
        for (final (x, y, r) in curls) {
          _c.drawArc(
            Rect.fromCircle(center: Offset(x, y), radius: r * .62),
            2.6,
            3.4,
            false,
            _line(_up(hair, .42).withValues(alpha: .6), .9),
          );
          _c.drawArc(
            Rect.fromCircle(center: Offset(x, y), radius: r * .9),
            .3,
            1.9,
            false,
            _line(_deep(hair, .6).withValues(alpha: .6), .9),
          );
        }
      case 6: // 희끗한 옆머리
        for (final s in [-1, 1]) {
          _strands(
            Path()
              ..moveTo(s * 13.2, 80)
              ..quadraticBezierTo(s * 15, 70, s * 11, 65)
              ..quadraticBezierTo(s * 9.6, 70, s * 10.6, 74)
              ..close(),
            hair,
          );
        }
      default:
        _strands(side, hair);
        // 가르마에서 삐져나온 한 가닥
        _c.drawPath(
          Path()
            ..moveTo(5, 58.5)
            ..quadraticBezierTo(9, 54, 12, 56.5),
          _line(hair, 1.1),
        );
    }
    _c.restore();
  }

  void _cap(int n) {
    const colors = [Color(0xFF3F6FA8), Color(0xFFC24B3C), Color(0xFF4E7A52)];
    final color = colors[n % 3];
    final dome = Path()
      ..moveTo(-13.6, 69.5)
      ..cubicTo(-14, 52, 14, 52, 13.6, 69.5)
      ..quadraticBezierTo(0, 64.6, -13.6, 69.5)
      ..close();
    _solid(dome, color);
    for (final s in [-1, 1]) {
      _c.drawPath(
        Path()
          ..moveTo(0, 56.3)
          ..quadraticBezierTo(s * 7, 59, s * 7.6, 67),
        _line(_deep(color, .5).withValues(alpha: .5), .7),
      );
    }
    _c.drawCircle(const Offset(0, 56.4), 1.2, _fill(_up(color, .3)));
    final brim = Path()
      ..moveTo(-13.2, 68.4)
      ..quadraticBezierTo(0, 63, 13.2, 68.4)
      ..quadraticBezierTo(12, 73.6, 0, 71.4)
      ..quadraticBezierTo(-12, 73.6, -13.2, 68.4)
      ..close();
    _solid(brim, _deep(color, .18));
    _star(const Offset(0, 62), 2.8, const Color(0xFFFFE3B0));
  }

  void _flatCap() {
    const color = Color(0xFF7B5E45);
    final top = Path()
      ..moveTo(-14.6, 68)
      ..cubicTo(-16, 56, 6, 51, 14.5, 62)
      ..quadraticBezierTo(16, 66, 14.2, 69)
      ..quadraticBezierTo(0, 63.5, -14.6, 68)
      ..close();
    _solid(top, color);
    _c.save();
    _c.clipPath(top);
    for (var i = -5; i <= 5; i++) {
      _c.drawLine(
        Offset(i * 3.4 - 4, 52),
        Offset(i * 3.4 + 2, 72),
        _line(const Color(0x33FFE6C0), .7),
      );
      _c.drawLine(
        Offset(-18, 60 + i * 2.6),
        Offset(18, 58 + i * 2.6),
        _line(const Color(0x33201008), .7),
      );
    }
    _c.restore();
    _solid(
      Path()
        ..moveTo(-14.2, 68)
        ..quadraticBezierTo(0, 62.8, 13.8, 68.6)
        ..quadraticBezierTo(8, 72.6, -4, 71.2)
        ..quadraticBezierTo(-12, 72, -14.2, 68)
        ..close(),
      _deep(color, .2),
    );
  }

  // ---- 먹는 모습

  void _eating(Customer c, double x, Color skin) {
    final lift = math.sin(c.ate * 7) * 2;
    _c.save();
    _c.translate(x, 0);
    // 젓가락에서 입으로 이어지는 면
    for (var i = 0; i < 4; i++) {
      _c.drawPath(
        Path()
          ..moveTo(-1.5 + i, 85.5 + c.ate % .3)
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
    _steam(x, 97);
  }
}
