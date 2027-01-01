part of 'stall_painter.dart';

/// 천국과 지옥이 맞닿은 골목. 왼쪽 반이 천국, 오른쪽 반이 지옥이다.
extension _World on StallPainter {
  static const _all = Rect.fromLTWH(0, 0, 320, 116);

  /// 두 세계가 갈라지는 금.
  static const _crack = [
    (163.0, 0.0), (155.0, 18.0), (165.0, 32.0), (154.0, 50.0), (166.0, 66.0), //
    (156.0, 84.0), (164.0, 100.0), (158.0, 116.0),
  ];

  static Path _seam() {
    final p = Path()..moveTo(_crack.first.$1, _crack.first.$2);
    for (final (x, y) in _crack.skip(1)) {
      p.lineTo(x, y);
    }
    return p;
  }

  void _twoWorlds({required bool rainy}) {
    _c.save();
    _c.clipPath(
      _seam()
        ..lineTo(0, 116)
        ..lineTo(0, 0)
        ..close(),
    );
    _heaven();
    _c.restore();
    _c.save();
    _c.clipPath(
      _seam()
        ..lineTo(320, 116)
        ..lineTo(320, 0)
        ..close(),
    );
    _hell();
    _c.restore();

    // 금에서 새어 나오는 빛
    final seam = _seam();
    for (final (w, color) in const [
      (16.0, Color(0x22FFF0C0)),
      (9.0, Color(0x44FFE6A0)),
      (4.0, Color(0xAAFFF3D0)),
      (1.5, Color(0xFFFFFFFF)),
    ]) {
      _c.drawPath(seam, _line(color, w)..strokeJoin = StrokeJoin.round);
    }
    if (rainy) _c.drawRect(_all, _fill(const Color(0x66243A5C)));
  }

  /// 아래가 평평한 뭉게구름.
  void _cloud(double x, double y, double k, Color top, Color bottom) {
    final p = Path();
    for (final (dx, dy, r) in const [
      (-17.0, -2.0, 6.0),
      (-9.0, -6.0, 8.0),
      (1.0, -9.0, 10.0),
      (11.0, -5.0, 8.0),
      (19.0, -2.0, 5.4),
    ]) {
      p.addOval(
        Rect.fromCircle(center: Offset(x + dx * k, y + dy * k), radius: r * k),
      );
    }
    p.addRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTRB(x - 23 * k, y - 4 * k, x + 24 * k, y + 4 * k),
        Radius.circular(4 * k),
      ),
    );
    _c.drawPath(
      p,
      _shade(Rect.fromLTRB(x, y - 19 * k, x + 1, y + 4 * k), [top, bottom]),
    );
  }

  void _heaven() {
    _c.drawRect(
      _all,
      _shade(_all, const [
        Color(0xFF3F74C4),
        Color(0xFF6FA6E2),
        Color(0xFFAED2F2),
        Color(0xFFFFE2A6),
      ]),
    );
    // 햇살
    const sun = Offset(20, 30);
    for (var i = 0; i < 9; i++) {
      final a = -.5 + i * .27;
      _c.drawPath(
        Path()
          ..moveTo(sun.dx, sun.dy)
          ..lineTo(sun.dx + math.cos(a) * 220, sun.dy + math.sin(a) * 220)
          ..lineTo(
            sun.dx + math.cos(a + .11) * 220,
            sun.dy + math.sin(a + .11) * 220,
          )
          ..close(),
        _fill(const Color(0x1FFFF6D0)),
      );
    }
    _glow(sun, 52, const Color(0xAAFFF0B0));
    _c.drawCircle(sun, 9, _fill(const Color(0xFFFFF6D8)));

    const white = Color(0xFFFFFFFF), blue = Color(0xFFC9DDF6);
    _cloud(70, 36, .7, white, blue);
    _cloud(132, 54, .8, white, blue);
    // 구름 위의 신전
    const marble = Color(0xFFFFF9EC), shade = Color(0xFFD8CFE0);
    void temple(double x, double y, double k) {
      _c.save();
      _c.translate(x, y);
      _c.scale(k);
      for (final dx in const [-15.0, -7.5, 0.0, 7.5, 15.0]) {
        final r = Rect.fromLTWH(dx - 2, -24, 4, 25);
        _c.drawRect(r, _shade(r, const [marble, shade], across: true));
        _c.drawLine(
          Offset(dx - .3, -23),
          Offset(dx - .3, 0),
          _line(const Color(0x55A898B8), .6),
        );
      }
      _c.drawRect(const Rect.fromLTRB(-20, -28, 20, -24), _fill(marble));
      _c.drawRect(const Rect.fromLTRB(-20, -25, 20, -23.6), _fill(_gold));
      _c.drawPath(
        Path()
          ..moveTo(-22, -28)
          ..lineTo(0, -40)
          ..lineTo(22, -28)
          ..close(),
        _fill(marble),
      );
      _c.drawPath(
        Path()
          ..moveTo(-16, -29.5)
          ..lineTo(0, -38)
          ..lineTo(16, -29.5)
          ..close(),
        _fill(const Color(0xFFE9DCE8)),
      );
      _star(const Offset(0, -32.4), 3.4, _gold);
      _c.drawRect(const Rect.fromLTRB(-22, 0, 22, 3.4), _fill(marble));
      _c.drawRect(const Rect.fromLTRB(-25, 3.4, 25, 7), _fill(shade));
      _c.restore();
    }

    temple(111, 92, .92);
    temple(12, 88, .8);
    // 떠 있는 섬으로 오르는 계단
    for (var i = 0; i < 6; i++) {
      _round(
        Rect.fromLTWH(134.0 + i * 3, 98.0 - i * 6, 11, 2.6),
        1,
        _fill(const Color(0xDDFFF9EC)),
      );
    }
    for (final (x, y, k) in const [
      (4.0, 102.0, 1.0),
      (52.0, 99.0, .9),
      (92.0, 105.0, 1.1),
      (136.0, 106.0, 1.1),
      (30.0, 114.0, 1.3),
      (74.0, 116.0, 1.2),
      (120.0, 117.0, 1.3),
      (158.0, 116.0, 1.1),
    ]) {
      _cloud(x, y, k, white, const Color(0xFFF6DDBE));
    }
  }

  void _hell() {
    _c.drawRect(
      _all,
      _shade(_all, const [
        Color(0xFF1C0A1E),
        Color(0xFF4A1028),
        Color(0xFF9A2226),
        Color(0xFFF0702C),
      ]),
    );
    // 붉은 달
    _glow(const Offset(300, 32), 36, const Color(0x99FF4A34));
    _c.drawCircle(const Offset(300, 32), 9, _fill(const Color(0xFFFF8A5A)));
    _c.drawCircle(const Offset(303, 30), 1.8, _fill(const Color(0x66A02A20)));
    _c.drawCircle(const Offset(297, 35), 1.3, _fill(const Color(0x66A02A20)));
    const smoke = Color(0xFF3A1226), ash = Color(0xFF5E1A2A);
    _cloud(188, 34, .8, smoke, ash);
    _cloud(252, 40, .9, smoke, ash);

    // 화산과 흘러내리는 용암
    void volcano(double x, double top, double half) {
      _glow(Offset(x, top), half * .8, const Color(0xAAFF7A30));
      final r = Rect.fromLTRB(x - half, top, x + half, 116);
      _c.drawPath(
        Path()
          ..moveTo(x - half, 116)
          ..lineTo(x - half * .42, top + 24)
          ..lineTo(x - 7, top)
          ..lineTo(x - 2, top + 3)
          ..lineTo(x + 3, top - 1)
          ..lineTo(x + 8, top + 1)
          ..lineTo(x + half * .5, top + 28)
          ..lineTo(x + half, 116)
          ..close(),
        _shade(r, const [Color(0xFF3A1424), Color(0xFF6A1E28)]),
      );
      final lava = Path()
        ..moveTo(x - 3, top + 3)
        ..lineTo(x + 3, top + 2)
        ..lineTo(x + 5, top + 16)
        ..lineTo(x + 2, top + 26)
        ..lineTo(x + 8, top + 42)
        ..lineTo(x + 2, top + 36)
        ..lineTo(x - 4, top + 50)
        ..lineTo(x - 2, top + 24)
        ..close();
      _c.drawPath(lava, _line(const Color(0x88FF6A20), 3));
      _c.drawPath(lava, _fill(const Color(0xFFFFB03A)));
    }

    volcano(250, 56, 46);
    volcano(322, 50, 40);
    // 마왕성
    const stone = Color(0xFF241026);
    void tower(double x, double top, double w) {
      _c.drawRect(Rect.fromLTRB(x - w, top, x + w, 116), _fill(stone));
      _c.drawPath(
        Path()
          ..moveTo(x - w - 2, top)
          ..lineTo(x, top - w * 3.4)
          ..lineTo(x + w + 2, top)
          ..close(),
        _fill(const Color(0xFF3A142E)),
      );
      final win = Rect.fromCenter(
        center: Offset(x, top + 9),
        width: w * .8,
        height: 6,
      );
      _glow(win.center, 11, const Color(0x88FF8A30));
      _round(win, w * .4, _fill(const Color(0xFFFFC04A)));
    }

    tower(194, 76, 5);
    tower(224, 74, 5);
    tower(209, 64, 7);
    _c.drawRect(const Rect.fromLTRB(190, 88, 229, 116), _fill(stone));
    for (var x = 190.0; x < 228; x += 6) {
      _c.drawRect(Rect.fromLTWH(x, 85, 3.4, 4), _fill(stone));
    }
    _c.drawPath(
      Path()
        ..moveTo(202, 116)
        ..lineTo(202, 100)
        ..quadraticBezierTo(209, 91, 216, 100)
        ..lineTo(216, 116)
        ..close(),
      _fill(const Color(0xFFF2742C)),
    );
    // 뾰족한 바위와 용암 바다
    for (final (x, h) in const [
      (172.0, 26.0), (181.0, 17.0), (238.0, 20.0), (272.0, 24.0), //
      (284.0, 15.0), (312.0, 28.0),
    ]) {
      _c.drawPath(
        Path()
          ..moveTo(x - 7, 116)
          ..lineTo(x - 1, 112 - h)
          ..lineTo(x + 2, 116 - h * .7)
          ..lineTo(x + 7, 116)
          ..close(),
        _fill(const Color(0xFF32122A)),
      );
    }
    final sea = Path()..moveTo(150, 116);
    sea.lineTo(150, 106);
    for (var x = 150.0; x < 320; x += 17) {
      sea.quadraticBezierTo(x + 4.2, 102.4, x + 8.5, 105.6);
      sea.quadraticBezierTo(x + 12.8, 108.4, x + 17, 105.6);
    }
    sea
      ..lineTo(330, 116)
      ..close();
    _c.drawPath(sea, _line(const Color(0xFFFFD870), 1.6));
    _c.drawPath(
      sea,
      _shade(const Rect.fromLTWH(0, 103, 320, 13), const [
        Color(0xFFFFA238),
        Color(0xFFD83A1C),
      ]),
    );
  }

  /// 천국 쪽은 빛 가루, 지옥 쪽은 불티.
  Color _mote(double x, double fade) => x < 160
      ? Color.fromRGBO(255, 250, 214, .9 * fade)
      : Color.fromRGBO(255, 130, 60, .9 * fade);
}
