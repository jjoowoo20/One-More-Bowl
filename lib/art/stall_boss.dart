part of 'stall_painter.dart';

enum _Mood { calm, angry, chew, gulp, bliss }

/// 보스 세 마리. 발밑 가운데가 원점이고 위로 여든 칸쯤 된다.
extension _Boss on StallPainter {
  static const _area = Rect.fromLTRB(-68, -94, 68, 6);

  _Mood _moodOf(BossFight f) {
    if (f.won) return _Mood.bliss;
    if (f.eating > 0 && f.lastDamage > 0) {
      if (f.eating < .9) {
        return f.verdict!.faults.isEmpty ? _Mood.bliss : _Mood.calm;
      }
      return math.sin(fx.t * 13) > 0 ? _Mood.chew : _Mood.gulp;
    }
    final angry =
        f.lost || f.reaching != null || f.patienceLeft < .3 || f.phase == 3;
    return angry ? _Mood.angry : _Mood.calm;
  }

  void _boss(BossFight f) {
    final mood = _moodOf(f);
    final rage = fx.bossRage, hit = fx.bossHit;
    final breath = math.sin(fx.t * (f.phase == 3 ? 6 : 2.4)) * .012;
    final c = Stall.boss.center.dx;
    _c.save();
    _c.translate(
      c + (mood == _Mood.angry ? math.sin(fx.t * 31) * .7 : 0),
      113 + rage * 7,
    );
    // 숨 쉬고, 맛있으면 통통 튀고, 화나면 앞으로 덮친다.
    _c.scale(
      .87 * (1 + rage * .16 + hit * .07 - breath),
      .87 * (1 + rage * .16 - hit * .08 + breath),
    );
    if (f.phase == 3 && !f.won) {
      _glow(
        const Offset(0, -45),
        78,
        Color.fromRGBO(255, 60, 30, .32 + .14 * math.sin(fx.t * 9)),
      );
    }
    _sheet(
      ('boss', f.food, mood),
      _area,
      [() => _bossRaw(f.food, mood)],
      0,
      finest: 6,
    );
    if (f.food == Food.friedRice) {
      // 꼬리 끝의 불꽃
      for (var i = 0; i < 3; i++) {
        final h = 9 + math.sin(fx.t * 12 + i * 2) * 3;
        _c.drawPath(
          Path()
            ..moveTo(54 + i * 3.0 - 5, -40)
            ..quadraticBezierTo(53 + i * 3.0, -42 - h, 56 + i * 3.0, -43 - h)
            ..quadraticBezierTo(59 + i * 3.0, -41, 58 + i * 3.0, -39)
            ..close(),
          _fill(i == 1 ? _gold : const Color(0xFFFF8A3A)),
        );
      }
    }
    if (f.won) {
      for (var i = 0; i < 6; i++) {
        final k = (fx.t * .5 + i / 6) % 1;
        _heart(
          Offset(-45 + i * 18 + math.sin(fx.t * 2 + i) * 4, -60 - k * 38),
          3.6,
          Color.fromRGBO(255, 110, 130, 1 - k),
        );
      }
    }
    _c.restore();
  }

  void _bossReach(BossFight f) {
    final c = Stall.boss.center.dx;
    final target = f.reaching;
    if (target == null) return;
    // 재료 쪽으로 뻗는 손과, 눌러서 막으라는 표시
    final k = 1 - f.reach / BossFight.reachTime;
    final slot = Stall.snackItem(f.food, target);
    final from = Offset(c, 92);
    final to = Offset.lerp(from, slot.center, k * k)!;
    final color = _skinOf(f.food);
    _c.drawLine(from, to, _line(_ink, 13));
    _c.drawLine(from, to, _line(color, 10.5));
    _c.drawCircle(to, 9, _fill(color));
    _c.drawCircle(to, 9, _line(_ink, 1.3));
    for (final d in [-5.0, 0.0, 5.0]) {
      _c.drawCircle(to + Offset(d, 7), 3.2, _fill(color));
      _c.drawCircle(to + Offset(d, 7), 3.2, _line(_ink, 1));
    }
    final beat = .5 + .5 * math.sin(fx.t * 18);
    _round(
      slot.deflate(1.5),
      4,
      _line(Color.fromRGBO(255, 80, 50, .5 + .5 * beat), 2),
    );
    _c.drawCircle(
      Stall.boss.center,
      46 - k * 12,
      _line(Color.fromRGBO(255, 90, 60, .6 + .4 * beat), 2.6),
    );
  }

  static Color _skinOf(Food food) => switch (food) {
    Food.friedRice => const Color(0xFFEE6A45),
    Food.takoyaki => const Color(0xFFFFF3E0),
    Food.okonomiyaki => const Color(0xFF6C9BE0),
  };

  void _bossRaw(Food food, _Mood mood) {
    switch (food) {
      case Food.friedRice:
        _dragon(mood);
      case Food.takoyaki:
        _fatCat(mood);
      case Food.okonomiyaki:
        _oni(mood);
    }
  }

  Path _egg(double x, double y, double rx, double ry) => Path()
    ..addOval(
      Rect.fromCenter(center: Offset(x, y), width: rx * 2, height: ry * 2),
    );

  /// 흰 스티커 테두리와 만화 선을 두른 덩어리들.
  void _sticker(List<Path> parts) {
    for (final p in parts) {
      _c.drawPath(p, _line(const Color(0xFFFFFFFF), 5.4));
    }
  }

  void _part(Path p, Color color) {
    _solid(p, color, dark: .26);
    _c.drawPath(
      p,
      _line(
        Color.lerp(_People._deep(color, .45), const Color(0xFF5E3A36), .5)!,
        1.2,
      ),
    );
  }

  void _bossEyes(
    double y,
    double dx,
    double k,
    (Color, Color) iris,
    _Mood mood,
    Color skin,
  ) {
    for (final s in [-1, 1]) {
      _c.save();
      _c.translate(s * dx, y);
      _c.scale(k);
      _softEye(
        s,
        iris: iris.$1,
        glow: iris.$2,
        skin: skin,
        slit: true,
        lid: mood == _Mood.angry ? 2.1 : 0,
        closed: mood == _Mood.bliss || mood == _Mood.gulp,
      );
      _c.restore();
      if (mood == _Mood.angry) {
        _c.drawLine(
          Offset(s * (dx - 5), y - 8.5),
          Offset(s * (dx + 5), y - 11),
          _line(const Color(0xFF54342F), 1.9),
        );
      }
    }
  }

  void _bossMouth(double y, double w, _Mood mood) {
    const inside = Color(0xFFD0606C), lip = Color(0xFF6E3A3A);
    void fang(double x, double top, double h) {
      final p = Path()
        ..moveTo(x - 2.2, top)
        ..lineTo(x + 2.2, top)
        ..lineTo(x, top + h)
        ..close();
      _c.drawPath(p, _fill(const Color(0xFFFFFFFF)));
      _c.drawPath(p, _line(lip, .6));
    }

    switch (mood) {
      case _Mood.calm:
        _c.drawPath(
          Path()
            ..moveTo(-w * .5, y)
            ..quadraticBezierTo(-w * .25, y + 4, 0, y + .8)
            ..quadraticBezierTo(w * .25, y + 4, w * .5, y),
          _line(lip, 1.6),
        );
        fang(w * .28, y + 1.8, 3.6);
      case _Mood.angry:
        final p = Path()
          ..moveTo(-w * .7, y + 5)
          ..quadraticBezierTo(0, y - 8, w * .7, y + 5)
          ..quadraticBezierTo(0, y + 11, -w * .7, y + 5)
          ..close();
        _c.drawPath(p, _fill(inside));
        _c.drawPath(p, _line(lip, 1.4));
        for (final x in [-.38, .38]) {
          fang(w * x, y - .2, 5.4);
        }
      case _Mood.chew:
        _oval(0, y + 2, w * .3, 4.6, _fill(inside));
        _oval(0, y + 2, w * .3, 4.6, _line(lip, 1.3));
      case _Mood.gulp:
        _c.drawPath(
          Path()
            ..moveTo(-w * .35, y + 2)
            ..quadraticBezierTo(-w * .17, y - 1, 0, y + 2)
            ..quadraticBezierTo(w * .17, y + 5, w * .35, y + 2),
          _line(lip, 1.6),
        );
      case _Mood.bliss:
        final p = Path()
          ..moveTo(-w * .6, y - 1)
          ..quadraticBezierTo(0, y + 2.5, w * .6, y - 1)
          ..quadraticBezierTo(w * .45, y + 13, 0, y + 13)
          ..quadraticBezierTo(-w * .45, y + 13, -w * .6, y - 1)
          ..close();
        _c.drawPath(p, _fill(inside));
        _c.save();
        _c.clipPath(p);
        _oval(0, y + 13, w * .36, 6, _fill(const Color(0xFFFF8F96)));
        _c.restore();
        _c.drawPath(p, _line(lip, 1.4));
        fang(-w * .36, y, 3.8);
        fang(w * .36, y, 3.8);
    }
  }

  void _blush(double y, double dx, double r) {
    for (final s in [-1, 1]) {
      _glow(Offset(s * dx, y), r, const Color(0xB3FF7A86));
      for (final d in [-2.4, .0, 2.4]) {
        _c.drawLine(
          Offset(s * dx + d + .8, y - 1.6),
          Offset(s * dx + d - .6, y + 1.6),
          _line(const Color(0x99E0505E), .9),
        );
      }
    }
  }

  // ---- 아기 화룡

  void _dragon(_Mood mood) {
    const red = Color(0xFFEE6A45), cream = Color(0xFFFFE6B4);
    const wing = Color(0xFFC2413A);
    final wings = [
      for (final s in [-1, 1])
        Path()
          ..moveTo(s * 24, -38)
          ..cubicTo(s * 40, -74, s * 56, -76, s * 62, -66)
          ..quadraticBezierTo(s * 54, -60, s * 55, -50)
          ..quadraticBezierTo(s * 46, -50, s * 44, -38)
          ..quadraticBezierTo(s * 36, -38, s * 28, -28)
          ..close(),
    ];
    final tail = Path()
      ..moveTo(26, -4)
      ..cubicTo(48, -2, 62, -16, 57, -40)
      ..quadraticBezierTo(50, -24, 24, -22)
      ..close();
    final body = _egg(0, -25, 38, 28);
    final head = Path()
      ..moveTo(-35, -56)
      ..cubicTo(-36, -84, 36, -84, 35, -56)
      ..cubicTo(36, -36, 18, -30, 0, -30)
      ..cubicTo(-18, -30, -36, -36, -35, -56)
      ..close();
    final horns = [
      for (final s in [-1, 1])
        Path()
          ..moveTo(s * 13, -74)
          ..quadraticBezierTo(s * 17, -88, s * 29, -91)
          ..quadraticBezierTo(s * 31, -79, s * 24, -68)
          ..close(),
    ];
    final fins = [
      for (final s in [-1, 1])
        Path()
          ..moveTo(s * 32, -64)
          ..lineTo(s * 47, -68)
          ..lineTo(s * 42, -58)
          ..lineTo(s * 48, -52)
          ..lineTo(s * 33, -48)
          ..close(),
    ];
    _sticker([...wings, tail, body, head, ...horns, ...fins]);
    for (final p in wings) {
      _part(p, wing);
    }
    _part(tail, red);
    _part(body, red);
    _part(_egg(0, -19, 25, 21), cream);
    for (final y in [-27.0, -19.0, -11.0]) {
      _c.drawPath(
        Path()
          ..moveTo(-20, y)
          ..quadraticBezierTo(0, y + 5, 20, y),
        _line(const Color(0x66C98A4E), 1.1),
      );
    }
    for (final p in [...horns, ...fins]) {
      _part(p, horns.contains(p) ? cream : wing);
    }
    _part(head, red);
    // 이마 비늘과 콧등
    for (final (x, y) in [(0.0, -73.0), (-6.0, -69.0), (6.0, -69.0)]) {
      _oval(x, y, 3, 2, _fill(const Color(0x55FFD9A0)));
    }
    _part(_egg(0, -45, 17, 9.5), const Color(0xFFF58E62));
    for (final s in [-1, 1]) {
      _oval(s * 5, -48.5, 1.5, 1.1, _fill(const Color(0xFF6B2420)));
    }
    _blush(-48, 25, 9);
    _bossEyes(
      -60,
      16,
      2.1,
      const (Color(0xFF8A3A1C), Color(0xFFFFC24A)),
      mood,
      red,
    );
    _bossMouth(-44, 20, mood);
    for (final s in [-1, 1]) {
      _part(_egg(s * 26, -6, 9, 7), red);
      for (final d in [-4.0, 0.0, 4.0]) {
        _oval(s * 26 + d, -1.4, 1.5, 2, _fill(cream));
      }
    }
  }

  // ---- 먹보 냥대장

  void _fatCat(_Mood mood) {
    const white = Color(0xFFFFF3E0), orange = Color(0xFFF0A050);
    const grey = Color(0xFF6A5A66);
    final body = _egg(0, -21, 50, 27);
    final head = Path()
      ..moveTo(-41, -50)
      ..cubicTo(-42, -80, 42, -80, 41, -50)
      ..cubicTo(42, -29, 22, -23, 0, -23)
      ..cubicTo(-22, -23, -42, -29, -41, -50)
      ..close();
    final ears = [
      for (final s in [-1, 1])
        Path()
          ..moveTo(s * 12, -70)
          ..quadraticBezierTo(s * 20, -88, s * 35, -91)
          ..quadraticBezierTo(s * 42, -74, s * 39, -57)
          ..close(),
    ];
    final tail = Path()
      ..moveTo(36, -12)
      ..cubicTo(62, -12, 64, -40, 50, -46)
      ..quadraticBezierTo(60, -28, 34, -26)
      ..close();
    _sticker([tail, body, ...ears, head]);
    _part(tail, orange);
    _part(body, white);
    _part(ears[0], orange);
    _part(ears[1], grey);
    for (final s in [-1, 1]) {
      _c.drawPath(
        Path()
          ..moveTo(s * 19, -71)
          ..quadraticBezierTo(s * 24, -81, s * 32, -84)
          ..quadraticBezierTo(s * 36, -75, s * 34, -65)
          ..close(),
        _fill(const Color(0xFFFFB9B8)),
      );
    }
    _part(head, white);
    _c.save();
    _c.clipPath(head);
    _oval(-27, -72, 19, 15, _fill(orange));
    _oval(28, -72, 18, 15, _fill(grey));
    _c.restore();
    _c.drawPath(head, _line(_People._deep(white, .6), 1.1));
    // 대장 머리띠
    final band = Path()
      ..moveTo(-37, -67)
      ..quadraticBezierTo(0, -82, 37, -67)
      ..lineTo(38, -60)
      ..quadraticBezierTo(0, -75, -38, -60)
      ..close();
    _part(band, _red);
    _star(const Offset(0, -71.3), 4.6, _gold);
    _blush(-40, 29, 9.5);
    _bossEyes(
      -51,
      18,
      2.2,
      const (Color(0xFF2F6B4C), Color(0xFFB6F09A)),
      mood,
      white,
    );
    _c.drawPath(
      Path()
        ..moveTo(-3, -43)
        ..lineTo(3, -43)
        ..lineTo(0, -40)
        ..close(),
      _fill(const Color(0xFFFF8A92)),
    );
    _bossMouth(-38.5, 20, mood);
    for (final s in [-1, 1]) {
      for (final (y, d) in [(-42.0, -3.0), (-37.0, 1.5)]) {
        _c.drawLine(
          Offset(s * 33, y),
          Offset(s * 51, y + d),
          _line(const Color(0xCCFFFFFF), 1.3),
        );
      }
    }
    // 턱받이와 앞발
    final bib = Path()
      ..moveTo(-19, -24)
      ..quadraticBezierTo(0, -17, 19, -24)
      ..quadraticBezierTo(17, -3, 0, -2)
      ..quadraticBezierTo(-17, -3, -19, -24)
      ..close();
    _part(bib, const Color(0xFFFFFFFF));
    _oval(0, -11.5, 5, 4, _fill(const Color(0xFFE4574A)));
    for (final (x, y) in [(-5.0, -17.0), (0.0, -18.6), (5.0, -17.0)]) {
      _oval(x, y, 1.8, 2, _fill(const Color(0xFFE4574A)));
    }
    for (final s in [-1, 1]) {
      _part(_egg(s * 32, -5, 12, 8), white);
      for (final d in [-3.6, 3.6]) {
        _c.drawLine(
          Offset(s * 32 + d, -3),
          Offset(s * 32 + d, 1.5),
          _line(const Color(0xFFB79A88), 1.2),
        );
      }
    }
  }

  // ---- 도깨비 쿵쾅이

  void _oni(_Mood mood) {
    const blue = Color(0xFF6C9BE0), hair = Color(0xFF3A2A52);
    const horn = Color(0xFFFFD873);
    final club = Path()
      ..moveTo(40, 0)
      ..lineTo(47, 0)
      ..lineTo(63, -62)
      ..quadraticBezierTo(58, -76, 46, -68)
      ..close();
    final body = _egg(0, -20, 41, 25);
    final mane = Path();
    for (final (x, y, r) in [
      (-34.0, -50.0, 13.0),
      (-31.0, -66.0, 13.0),
      (-17.0, -76.0, 13.0),
      (0.0, -79.0, 13.5),
      (17.0, -76.0, 13.0),
      (31.0, -66.0, 13.0),
      (34.0, -50.0, 13.0),
      (0.0, -60.0, 30.0),
    ]) {
      mane.addOval(Rect.fromCircle(center: Offset(x, y), radius: r));
    }
    final head = Path()
      ..moveTo(-31, -52)
      ..cubicTo(-32, -76, 32, -76, 31, -52)
      ..cubicTo(32, -32, 16, -26, 0, -26)
      ..cubicTo(-16, -26, -32, -32, -31, -52)
      ..close();
    final horns = [
      for (final s in [-1, 1])
        Path()
          ..moveTo(s * 9, -76)
          ..quadraticBezierTo(s * 12, -88, s * 19, -93)
          ..quadraticBezierTo(s * 24, -84, s * 22, -73)
          ..close(),
    ];
    _sticker([club, body, mane, ...horns]);
    _part(club, const Color(0xFF6A5040));
    for (var i = 0; i < 5; i++) {
      _c.drawCircle(
        Offset(49 + i * 2.2, -26 - i * 9.5),
        2.5,
        _fill(const Color(0xFFD5DAE4)),
      );
    }
    _part(body, blue);
    // 호랑이 무늬 띠
    _c.save();
    _c.clipPath(body);
    final sash = Path()
      ..moveTo(-44, -30)
      ..lineTo(-26, -40)
      ..lineTo(42, -2)
      ..lineTo(24, 8)
      ..close();
    _c.drawPath(sash, _fill(const Color(0xFFF7B93C)));
    for (var i = 0; i < 6; i++) {
      _c.drawLine(
        Offset(-32 + i * 12.0, -36 + i * 6.6),
        Offset(-35 + i * 12.0, -25 + i * 6.6),
        _line(const Color(0xFF4A2C20), 3),
      );
    }
    _c.restore();
    _part(mane, hair);
    for (final (x, y) in [
      (-31.0, -62.0),
      (-15.0, -77.0),
      (3.0, -80.0),
      (20.0, -76.0),
      (33.0, -60.0),
    ]) {
      _c.drawArc(
        Rect.fromCircle(center: Offset(x, y), radius: 7),
        2.8,
        2.8,
        false,
        _line(const Color(0xFF7E62A8), 1.8),
      );
    }
    for (final p in horns) {
      _part(p, horn);
      final b = p.getBounds();
      for (final k in [.45, .7]) {
        _c.drawLine(
          Offset(b.left + 2, b.top + b.height * k),
          Offset(b.right - 2, b.top + b.height * (k - .06)),
          _line(const Color(0x88A8641E), 1.2),
        );
      }
    }
    _part(head, blue);
    // 이마로 내려온 앞머리
    final fringe = Path()
      ..moveTo(-30, -58)
      ..cubicTo(-28, -80, 28, -80, 30, -58)
      ..lineTo(22, -64)
      ..lineTo(15, -57)
      ..lineTo(7, -65)
      ..lineTo(0, -58)
      ..lineTo(-7, -65)
      ..lineTo(-15, -57)
      ..lineTo(-22, -64)
      ..close();
    _part(fringe, hair);
    _blush(-41, 21, 8.5);
    _bossEyes(
      -50,
      14,
      2,
      const (Color(0xFF8A2A3C), Color(0xFFFF9AA8)),
      mood,
      blue,
    );
    _bossMouth(-38, 19, mood);
    for (final s in [-1, 1]) {
      _part(_egg(s * 29, -6, 10.5, 8), blue);
      for (final d in [-4.0, .5, 5.0]) {
        _oval(s * 29 + d, -1, 1.5, 1.6, _fill(const Color(0xFFFFF3D6)));
      }
    }
  }

  // ---- 전투 화면의 글자판

  void _orderCard(BossFight f) {
    const r = Rect.fromLTWH(7, 21, 112, 76);
    _sprite('orderCard', const Rect.fromLTRB(4, 18, 132, 102), () {
      final shape = Path()
        ..addRRect(RRect.fromRectAndRadius(r, const Radius.circular(8)))
        ..moveTo(r.right - 2, 48)
        ..lineTo(r.right + 9, 56)
        ..lineTo(r.right - 2, 60)
        ..close();
      _c.drawPath(
        shape.shift(const Offset(0, 1.6)),
        _fill(const Color(0x66000000)),
      );
      _c.drawPath(
        shape,
        _shade(r, const [Color(0xFFFFFBF0), Color(0xFFFFEBCB)]),
      );
      _round(r.deflate(1.6), 6.6, _line(const Color(0x66C98D4E), .7));
    });
    final v = f.verdict;
    if (f.won || f.lost || v != null) {
      final text = f.won
          ? '배불러!'
          : f.lost
          ? '흥!'
          : v!.faults.isEmpty
          ? '맛있다!'
          : v.comment;
      _text(
        text,
        r.center.dx,
        42,
        size: text.length > 7 ? 11 : 16,
        color: f.won || (v?.faults.isEmpty ?? false) ? _greenText : _red,
        align: .5,
      );
      if (v != null && f.lastDamage > 0 && !f.won) {
        _text(
          'HP -${f.lastDamage}',
          r.center.dx,
          65,
          size: 11,
          color: _ink,
          align: .5,
        );
      }
      return;
    }
    final o = f.order;
    _item(o.main, r.left + 16, 36, .95);
    _text(
      o.main.label,
      r.left + 31,
      24.5,
      size: 12,
      color: const Color(0xFF8A3F16),
    );
    _text(o.food.label, r.left + 31, 39, size: 7.5, color: _ink);
    final n = o.food.extras.length;
    for (final (i, extra) in o.food.extras.indexed) {
      final want = o.extras.contains(extra);
      final y = 53 + i * (n > 2 ? 11.2 : 14.0);
      _item(extra, r.left + 17, y + 4.5, .5);
      if (!want) {
        _c.drawLine(
          Offset(r.left + 12, y - .5),
          Offset(r.left + 22, y + 9.5),
          _line(_red, 1.4),
        );
      }
      _text(
        '${extra.label} ${want ? '넣고' : '빼고'}',
        r.left + 31,
        y - .8,
        size: 8.5,
        color: want ? _greenText : _red,
      );
    }
    final k = f.patienceLeft;
    _bar(
      Rect.fromLTWH(r.left + 8, r.bottom - 8, r.width - 16, 4),
      k,
      k < .3 ? _red : _green,
      const Color(0xFFE3D2B6),
    );
  }

  void _bossHp(BossFight f) {
    const r = Rect.fromLTWH(128, 17, 184, 10.5);
    final k = f.hp / f.maxHp;
    final slow = (fx.shownHp / f.maxHp).clamp(0.0, 1.0);
    _round(r.inflate(1.2), 6.2, _fill(const Color(0xF01A1018)));
    _round(r, 5, _fill(const Color(0xFF3B2630)));
    void fill(double k, List<Color> colors) {
      if (k <= 0) return;
      final b = Rect.fromLTWH(
        r.left,
        r.top,
        math.max(10, r.width * k),
        r.height,
      );
      _round(b, 5, _shade(b, colors));
    }

    fill(slow, const [Color(0xFFFFF0C0), Color(0xFFFFD27A)]);
    fill(
      k,
      f.phase == 3
          ? const [Color(0xFFFF5A48), Color(0xFFB01E20)]
          : f.phase == 2
          ? const [Color(0xFFFF9A48), Color(0xFFD0561E)]
          : const [Color(0xFF7ED070), Color(0xFF3C8A42)],
    );
    for (final cut in [.33, .66]) {
      _c.drawLine(
        Offset(r.left + r.width * cut, r.top + 1),
        Offset(r.left + r.width * cut, r.bottom - 1),
        _line(const Color(0x99000000), .9),
      );
    }
    _round(r, 5, _line(const Color(0x99FFE3B0), .7));
    _text('Lv.${f.level} ${f.food.boss}', r.left + 6, r.top + .1, size: 8);
    _text('${f.hp}', r.right - 6, r.top + .1, size: 8, align: 1);
  }

  void _fightHud(BossFight f) {
    const r = Rect.fromLTWH(0, 0, 320, 14);
    _c.drawRect(r, _shade(r, const [Color(0xFF2B1B22), Color(0xFF1A1018)]));
    const pill = Rect.fromLTWH(4, 1.6, 32, 10.6);
    _round(
      pill,
      5.3,
      _shade(pill, const [Color(0xFF7A58C8), Color(0xFF4A3090)]),
    );
    _text('보스전', 20, 2.1, size: 7.5, align: .5);
    _speaker();
    _text('목숨', 66, 2, size: 7.5, color: _muted);
    for (var i = 0; i < 3; i++) {
      _heart(
        Offset(88 + i * 11, 6.6),
        3.8,
        i < f.hearts ? const Color(0xFFFF5A68) : const Color(0xFF4A3640),
      );
    }
    _text('늦거나 엉망이면 목숨 -1', 146, 2.4, size: 7, color: const Color(0xFFC9A8B4));
    if (f.combo > 1) {
      _c.save();
      _c.translate(252, 6.8);
      const b = Rect.fromLTWH(-17, -5.2, 34, 10.4);
      _round(b, 5.2, _shade(b, const [Color(0xFFFFB84A), Color(0xFFEB6446)]));
      _text('${f.combo}연속', 0, -4.8, size: 7.5, align: .5);
      _c.restore();
    }
    final t = f.time.toInt();
    _text(
      '${t ~/ 60}:${(t % 60).toString().padLeft(2, '0')}',
      314,
      1.6,
      size: 8.5,
      color: _gold,
      align: 1,
    );
  }

  // ---- 메뉴

  void _challengeMenu() {
    _dim(.84, .93);
    _text('보스전', 160, 15, size: 17, align: .5);
    _text(
      '주문대로 만들어 먹여서 HP를 0으로! 늦거나 엉망이면 목숨 -1',
      160,
      37,
      size: 8.5,
      color: _muted,
      align: .5,
    );
    for (final food in Food.values) {
      var r = Stall.foodCard(food.index);
      final over = hand.mouse && r.contains(hand.at);
      if (over) r = r.shift(const Offset(0, -2));
      _round(r.shift(const Offset(0, 2)), 7, _fill(const Color(0x88000000)));
      _round(
        r,
        7,
        _shade(
          r,
          over
              ? const [Color(0xFF7A5AA8), Color(0xFF3E2A5E)]
              : const [Color(0xFF5C4286), Color(0xFF2E2048)],
        ),
      );
      _round(
        r.deflate(.7),
        6.4,
        _line(Color(over ? 0xCCFFD27A : 0x66FFD27A), .8),
      );
      _glow(Offset(r.center.dx, r.top + 30), 40, const Color(0x55FFB0E0));
      _c.save();
      _c.translate(r.center.dx, r.top + 53);
      _c.scale(.55, .55 + math.sin(fx.t * 2.4 + food.index) * .01);
      _sheet(
        ('boss', food, over ? _Mood.bliss : _Mood.calm),
        _area,
        [() => _bossRaw(food, over ? _Mood.bliss : _Mood.calm)],
        0,
        finest: 6,
      );
      _c.restore();
      _c.save();
      _c.translate(r.center.dx + 29, r.top + 50);
      _sprite(
        ('cardPlate', food),
        const Rect.fromLTRB(-17, -9, 17, 9),
        () => _plate(_Snack._finished(food), 0, 0, .35),
      );
      _c.restore();
      _text(food.label, r.center.dx, r.top + 56.5, size: 10.5, align: .5);
      final done = game.cleared[food] ?? 0;
      _text(
        done > 0
            ? 'Lv.$done 클리어 · 다음 Lv.${done + 1}'
            : 'Lv.1 ${food.boss.split(' ').last}',
        r.center.dx,
        r.top + 73,
        size: 7.5,
        color: done > 0 ? _gold : const Color(0xFFD8C8E8),
        align: .5,
      );
    }
    _button(Stall.nextButton, '돌아가기');
  }

  void _challengeOver(BossFight f) {
    _dim(.55, .92);
    if (f.won) {
      _confetti();
    } else {
      _rain();
    }
    _text(
      f.won ? '승리!' : '보스가 가 버렸다…',
      160,
      34,
      size: f.won ? 30 : 22,
      color: f.won ? _gold : _orange,
      align: .5,
    );
    _text(
      f.won
          ? 'Lv.${f.level} ${f.food.boss}, 배불리 먹고 잠들었다'
          : '남은 HP ${f.hp} / ${f.maxHp}',
      160,
      76,
      size: 11,
      align: .5,
    );
    final t = f.time.toInt();
    _text(
      '${f.served}접시 · 최고 ${f.bestCombo}연속 · ${t ~/ 60}분 ${t % 60}초',
      160,
      95,
      size: 9.5,
      color: _gold,
      align: .5,
    );
    _text(
      f.won
          ? 'Lv.${f.level + 1}이 열렸다! HP가 늘고 더 급해진다'
          : '오래 기다리게 하거나 두 가지 넘게 틀리면 목숨이 깎인다',
      160,
      112,
      size: 8.5,
      color: _muted,
      align: .5,
    );
    _button(Stall.leftButton, f.won ? '다음 레벨' : '다시 도전');
    _button(Stall.rightButton, '다른 보스');
  }

  // ---- 메인으로

  void _homeButton() {
    const r = Stall.home;
    final over = hand.mouse && r.contains(hand.at);
    final b = Rect.fromCenter(
      center: Offset(r.center.dx, 6.9),
      width: 15,
      height: 11,
    );
    _round(b, 3, _fill(Color(over ? 0xFF8A5A48 : 0xFF4A3038)));
    _round(b, 3, _line(const Color(0x88FFD9A0), .6));
    final x = b.center.dx, y = b.center.dy;
    _c.drawPath(
      Path()
        ..moveTo(x, y - 4.2)
        ..lineTo(x + 4.8, y)
        ..lineTo(x + 3.2, y)
        ..lineTo(x + 3.2, y + 3.8)
        ..lineTo(x + 1.1, y + 3.8)
        ..lineTo(x + 1.1, y + 1)
        ..lineTo(x - 1.1, y + 1)
        ..lineTo(x - 1.1, y + 3.8)
        ..lineTo(x - 3.2, y + 3.8)
        ..lineTo(x - 3.2, y)
        ..lineTo(x - 4.8, y)
        ..close(),
      _fill(_paper),
    );
  }

  void _leaveDialog() {
    _dim(.72, .8);
    const r = Rect.fromLTWH(56, 48, 208, 86);
    _round(r.shift(const Offset(0, 2)), 9, _fill(const Color(0x99000000)));
    _round(r, 9, _shade(r, const [Color(0xFF4A3038), Color(0xFF2A1A24)]));
    _round(r.deflate(1), 8, _line(const Color(0x88FFD27A), .8));
    _text('메인 화면으로 나갈까요?', 160, 60, size: 13, align: .5);
    _text(
      game.stage == Stage.challenge
          ? '이번 보스전은 사라집니다'
          : game.canResume
          ? '이어하기를 누르면 이 챕터를 처음부터 합니다'
          : '첫 챕터를 마치기 전이라 저장되지 않습니다',
      160,
      81,
      size: 8.5,
      color: _muted,
      align: .5,
    );
    _button(Stall.stayButton, '계속하기');
    _button(Stall.leaveButton, '나가기', purple: true);
  }
}
