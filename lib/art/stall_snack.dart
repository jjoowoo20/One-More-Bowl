part of 'stall_painter.dart';

/// 도전 모드: 볶음밥, 타코야끼, 오코노미야키.
extension _Snack on StallPainter {
  static const _sauceBrown = Color(0xFF5A2A17);

  // ---- 재료 그림. 원점을 가운데로 크기는 스무 칸쯤.

  void _item(Item i, double x, double y, [double k = 1]) {
    _c.save();
    _c.translate(x, y);
    _c.scale(k);
    _sprite(
      ('item', i),
      const Rect.fromLTRB(-13, -12, 13, 12),
      () => _itemRaw(i),
    );
    _c.restore();
  }

  void _bottle(Color body, Color cap, Color label) {
    final p = Path()
      ..moveTo(-2, -7)
      ..lineTo(2, -7)
      ..lineTo(2.4, -4)
      ..quadraticBezierTo(5.5, -2.5, 5.5, 1)
      ..lineTo(5.5, 10)
      ..lineTo(-5.5, 10)
      ..lineTo(-5.5, 1)
      ..quadraticBezierTo(-5.5, -2.5, -2.4, -4)
      ..close();
    _solid(p, body);
    _round(const Rect.fromLTWH(-2.6, -10.5, 5.2, 4), 1.2, _fill(cap));
    _round(const Rect.fromLTWH(-4.3, 1.5, 8.6, 5.5), 1, _fill(label));
  }

  void _itemRaw(Item i) {
    switch (i) {
      case Item.oil:
        _bottle(const Color(0xFFF0C34E), const Color(0xFFD1452F), _paper);
      case Item.soy:
        _bottle(const Color(0xFF4A2012), _red, _paper);
      case Item.sesame:
        _bottle(
          const Color(0xFFA8641E),
          const Color(0xFF6CC067),
          const Color(0xFFFFE3B0),
        );
      case Item.sauce:
        _bottle(const Color(0xFF6B2E1A), const Color(0xFF2A120D), _gold);
      case Item.mayo:
        _bottle(const Color(0xFFFFF3D0), _red, const Color(0xFFE4574A));
      case Item.egg:
        for (final (x, y) in [(-4.5, 1.0), (4.5, 1.5)]) {
          final p = Path()
            ..addOval(
              Rect.fromCenter(center: Offset(x, y), width: 9, height: 11.5),
            );
          _solid(p, const Color(0xFFF2C9A0), dark: .2);
        }
      case Item.rice:
        final bowl = Path()
          ..moveTo(-10, 0)
          ..quadraticBezierTo(-8, 9, -4, 9.5)
          ..lineTo(4, 9.5)
          ..quadraticBezierTo(8, 9, 10, 0)
          ..close();
        _oval(0, -.5, 9.4, 7, _fill(const Color(0xFFFFFDF6)));
        for (var n = 0; n < 16; n++) {
          _oval(
            -7 + n * 5.3 % 14,
            -5.5 + n * 3.7 % 6,
            1.3,
            .7,
            _fill(const Color(0xFFE6DFCC)),
          );
        }
        _solid(bowl, const Color(0xFF4A78B0));
      case Item.leek:
        for (var n = 0; n < 11; n++) {
          _ring(-7.5 + n * 6.1 % 15, -5 + n * 4.3 % 11, n, 1.5);
        }
      case Item.ham:
        for (final (x, y) in [(-4.0, 2.5), (4.0, 3.5), (0.0, -3.5)]) {
          _round(
            Rect.fromCenter(center: Offset(x, y + 1), width: 8, height: 7),
            1.5,
            _fill(const Color(0xFFC96A6E)),
          );
          _round(
            Rect.fromCenter(center: Offset(x, y), width: 8, height: 6.4),
            1.5,
            _fill(const Color(0xFFF2A0A0)),
          );
        }
      case Item.shrimp:
        for (final (x, y, s) in [(-3.5, 0.0, 1.0), (4.0, 2.0, -1.0)]) {
          final p = Path()
            ..moveTo(x + 4 * s, y - 5)
            ..quadraticBezierTo(x - 5 * s, y - 6, x - 4 * s, y + 2)
            ..quadraticBezierTo(x - 3 * s, y + 7, x + 3 * s, y + 5);
          _c.drawPath(p, _line(const Color(0xFFE8714A), 5));
          _c.drawPath(p, _line(const Color(0xFFFFB08C), 3));
          _c.drawLine(
            Offset(x + 3 * s, y + 5),
            Offset(x + 6 * s, y + 7),
            _line(const Color(0xFFE8714A), 2),
          );
        }
      case Item.kimchi:
        for (var n = 0; n < 5; n++) {
          final a = n * 1.26;
          final p = Path()
            ..addOval(
              Rect.fromCenter(
                center: Offset(math.cos(a) * 4.5, math.sin(a) * 3.5),
                width: 9,
                height: 6,
              ),
            );
          _solid(
            p,
            n.isEven ? const Color(0xFFD8402A) : const Color(0xFFF0B48A),
          );
        }
      case Item.batter:
        final jug = Path()
          ..moveTo(-7, -6)
          ..lineTo(7, -6)
          ..lineTo(5.5, 9.5)
          ..lineTo(-5.5, 9.5)
          ..close();
        _c.drawArc(
          const Rect.fromLTWH(3, -4, 9, 9),
          -1.4,
          2.8,
          false,
          _line(const Color(0xFFB9BFCA), 1.8),
        );
        _solid(jug, const Color(0xFFDDE1EA), dark: .3);
        _oval(0, -6, 7, 2.2, _fill(const Color(0xFFFFEBC0)));
      case Item.octopus:
        for (final (x, y) in [(-4.0, 1.0), (4.5, 2.5)]) {
          final p = Path()
            ..addOval(
              Rect.fromCenter(center: Offset(x, y), width: 9, height: 8),
            );
          _solid(p, const Color(0xFFC25A6E));
          for (final d in [-2.0, .8]) {
            _c.drawCircle(
              Offset(x + d, y - 1),
              1.1,
              _fill(const Color(0xFFFFD9D2)),
            );
          }
        }
      case Item.cheese:
        final p = Path()
          ..moveTo(-9, 5)
          ..lineTo(8, -5)
          ..lineTo(9, 1)
          ..lineTo(9, 7)
          ..lineTo(-9, 8)
          ..close();
        _solid(p, const Color(0xFFF7C744));
        for (final (x, y) in [(-2.0, 4.5), (4.0, 2.0), (5.5, 5.5)]) {
          _c.drawCircle(Offset(x, y), 1.2, _fill(const Color(0xFFD9982A)));
        }
      case Item.ginger:
        for (var n = 0; n < 9; n++) {
          _c.drawLine(
            Offset(-7 + n * 1.6, -4 + n * 3.1 % 7),
            Offset(-3 + n * 1.5, 1 + n * 2.3 % 7),
            _line(
              n.isEven ? const Color(0xFFE0455A) : const Color(0xFFF58A94),
              1.5,
            ),
          );
        }
      case Item.cabbage:
        final p = Path()
          ..addOval(
            Rect.fromCenter(center: Offset.zero, width: 20, height: 17),
          );
        _solid(p, const Color(0xFF9FD17A));
        for (var n = -2; n <= 2; n++) {
          _c.drawPath(
            Path()
              ..moveTo(0, 8)
              ..quadraticBezierTo(n * 4.5, 1, n * 3.6, -7),
            _line(const Color(0xCCEFFAD8), 1),
          );
        }
      case Item.pork:
        for (final y in [-4.0, 1.0, 6.0]) {
          final r = Rect.fromCenter(
            center: Offset(0, y),
            width: 20,
            height: 4.4,
          );
          _round(r, 2, _fill(const Color(0xFFE88A84)));
          _c.drawLine(
            Offset(-8, y - .8),
            Offset(8, y + .4),
            _line(const Color(0xFFFFE6DA), 1.4),
          );
        }
      case Item.bonito:
        for (var n = 0; n < 8; n++) {
          _flake(-6.5 + n * 5.2 % 14, -4 + n * 3.9 % 10, n * 1.1, 1.2);
        }
    }
  }

  void _flake(double x, double y, double turn, double k) {
    _c.save();
    _c.translate(x, y);
    _c.rotate(turn);
    _c.scale(k);
    _c.drawPath(
      Path()
        ..moveTo(-3, 0)
        ..quadraticBezierTo(-1, -2.6, 1, -.6)
        ..quadraticBezierTo(2.4, .6, 3.4, -.8)
        ..quadraticBezierTo(1.6, 2.4, -.4, 1.1)
        ..quadraticBezierTo(-1.8, .4, -3, 0)
        ..close(),
      _fill(const Color(0xFFE9A98A)),
    );
    _c.restore();
  }

  // ---- 조리대

  void _snackBase(Food food) {
    const wood = Rect.fromLTWH(0, 111, 320, 69);
    _c.drawRect(
      wood,
      _shade(wood, const [Color(0xFF9A5E36), Color(0xFF5E3520)]),
    );
    _woodGrain();
    const edge = Rect.fromLTWH(0, 110, 320, 4);
    _c.drawRect(
      edge,
      _shade(edge, const [Color(0xFFE2A266), Color(0xFF9A5E36)]),
    );
    for (var i = 0; i < 6; i++) {
      _panel(Stall.snackLeft(i));
    }
    for (var i = 0; i < 3; i++) {
      _panel(Stall.snackRight(i));
    }
    _panel(Stall.snackInfo);
    _panel(Stall.snackTrash);
    _panel(Stall.surface);
    for (final x in [111.0, 209.0]) {
      _condiments(x);
    }
    switch (food) {
      case Food.friedRice:
        break;
      case Food.takoyaki:
        const plate = Rect.fromLTWH(102, 119, 116, 51);
        _round(
          plate.shift(const Offset(0, 2)),
          5,
          _fill(const Color(0x88000000)),
        );
        _round(
          plate,
          5,
          _shade(plate, const [Color(0xFF55505C), Color(0xFF27232C)]),
        );
        for (var i = 0; i < 6; i++) {
          final at = Stall.hole(i);
          _oval(at.dx, at.dy, 14.5, 11, _fill(const Color(0xFF1A171E)));
          _c.drawArc(
            Rect.fromCenter(center: at, width: 28, height: 21),
            .3,
            2.5,
            false,
            _line(const Color(0x55FFFFFF), 1),
          );
        }
      case Food.okonomiyaki:
        const plate = Rect.fromLTWH(101, 118, 118, 50);
        _round(
          plate.shift(const Offset(0, 2)),
          4,
          _fill(const Color(0x88000000)),
        );
        _round(
          plate,
          4,
          _shade(plate, const [Color(0xFF6C6874), Color(0xFF38343E)]),
        );
        _c.drawLine(
          const Offset(106, 122),
          const Offset(170, 120.5),
          _line(const Color(0x44FFFFFF), 1.6),
        );
    }
  }

  void _snackCounter(SnackDay s) {
    final d = s.dish;
    void button(Item i, Rect r) {
      final used =
          d.has(i) && (i != Item.batter || d.food != Food.takoyaki);
      final over = hand.mouse && r.contains(hand.at);
      if (over) {
        _round(r.deflate(2), 4, _fill(const Color(0x22FFE0B0)));
        _round(r.deflate(2), 4, _line(const Color(0x99FFD9A0), .9));
      }
      _item(i, r.center.dx, r.top + 13, .88);
      _text(
        i.label,
        r.center.dx,
        r.bottom - 10.5,
        size: 6.8,
        color: used ? _green : _paper,
        align: .5,
      );
      if (used) {
        final at = Offset(r.right - 7, r.top + 7);
        _c.drawCircle(at, 3.6, _fill(_greenText));
        _c.drawPath(
          Path()
            ..moveTo(at.dx - 1.7, at.dy)
            ..lineTo(at.dx - .4, at.dy + 1.5)
            ..lineTo(at.dx + 1.9, at.dy - 1.5),
          _line(_paper, 1.1),
        );
      }
    }

    for (final (i, item) in s.food.left.indexed) {
      button(item, Stall.snackLeft(i));
    }
    for (final (i, item) in s.food.right.indexed) {
      button(item, Stall.snackRight(i));
    }
    final bin = Stall.snackTrash;
    final can = Rect.fromLTWH(bin.center.dx - 7, bin.top + 8, 14, 12);
    _round(can, 2, _shade(can, const [Color(0xFF9AA0AE), Color(0xFF5F6473)]));
    _round(
      Rect.fromLTWH(can.left - 2, can.top - 3.4, 18, 2.6),
      1.3,
      _fill(const Color(0xFFBDC2CE)),
    );
    _text('버리기', bin.center.dx, bin.bottom - 10.5, size: 6.8, align: .5);

    if (!hand.carrying) {
      switch (s.food) {
        case Food.friedRice:
          _wok(d);
        case Food.takoyaki:
          _takoPlate(d, s.pouring);
        case Food.okonomiyaki:
          _okoPlate(d);
      }
    }
    _snackInfo(d);

    const r = Rect.fromLTWH(62, 101.5, 196, 12);
    _round(r, 6, _fill(const Color(0xF01A1320)));
    _round(r.deflate(.5), 5.5, _line(const Color(0x88FFD27A), .6));
    _text(s.hint, 160, 102.6, size: 8, align: .5);

    if (hand.carrying) {
      for (var i = 0; i < 3; i++) {
        final c = s.seats[i];
        if (c == null || c.receipt != null) continue;
        _target(
          Rect.fromCenter(
            center: Offset(Stall.seatX(i, 3), 63),
            width: 84,
            height: 94,
          ),
        );
      }
      _plate(d, hand.shown.dx, hand.shown.dy);
    }
  }

  /// 지금 접시의 진행 막대.
  void _snackInfo(Dish d) {
    const r = Stall.snackInfo;
    void row(String label, double y, double k, Color color) {
      _text(label, r.left + 6, y, size: 6.5, color: _muted);
      _bar(
        Rect.fromLTWH(r.left + 6, y + 9, r.width - 12, 3.4),
        k.clamp(0, 1),
        color,
        const Color(0xFF1E1218),
      );
    }

    switch (d.food) {
      case Food.friedRice:
        row('볶기', r.top + 3.5, d.tossed / Dish.tossesNeeded, _green);
        final k = d.burnt ? 1.0 : d.scorch / Dish.scorchLimit;
        row('눌어붙음', r.top + 17, k, k > .6 ? _red : _orange);
      case Food.takoyaki:
        row(
          '반죽',
          r.top + 3.5,
          d.batter,
          (d.batter - Dish.batterLine).abs() <= Dish.batterSlack
              ? _green
              : _gold,
        );
        row(
          '뒤집기',
          r.top + 17,
          d.pieces.where((p) => p.down == 1).length / 6,
          _green,
        );
      case Food.okonomiyaki:
        row('섞기', r.top + 3.5, d.stirred / Dish.stirsNeeded, _green);
        final p = d.pieces.first;
        row(
          '굽기',
          r.top + 17,
          p.sides[p.down] / p.to,
          p.sides[p.down] >= p.from ? _green : _gold,
        );
    }
  }

  // ---- 볶음밥

  void _fire(double x, double y, double w) {
    for (var i = 0; i < 7; i++) {
      final fx0 = x - w / 2 + i * w / 6;
      final h = 7 + math.sin(fx.t * 13 + i * 2.1) * 3;
      _c.drawPath(
        Path()
          ..moveTo(fx0 - 4, y)
          ..quadraticBezierTo(fx0 - 3, y - h * .6, fx0, y - h)
          ..quadraticBezierTo(fx0 + 3, y - h * .6, fx0 + 4, y)
          ..close(),
        _fill(i.isEven ? const Color(0xCCFF8A3A) : const Color(0xCC5AA8F0)),
      );
    }
  }

  /// 웍 안이나 접시 위에 쌓인 볶음밥. [spread]가 1이면 웍 가득.
  void _riceHeap(Dish d, double spread, double lift) {
    if (lift > 0) return _riceGrains(d, spread, lift);
    // 가만히 있을 때는 구워 둔 그림을 쓴다.
    final look = (d.added.map((i) => i.index).toList()..sort()).join(',');
    _sprite(
      ('rice', look, d.burnt, spread),
      const Rect.fromLTRB(-52, -30, 52, 22),
      () => _riceGrains(d, spread, 0),
    );
  }

  void _riceGrains(Dish d, double spread, double lift) {
    final soy = d.has(Item.soy);
    final burnt = d.burnt;
    Color tint(Color c) => burnt
        ? Color.lerp(c, const Color(0xFF2A1A14), .65)!
        : soy
        ? Color.lerp(c, const Color(0xFFB5742E), .32)!
        : c;
    double jump(int n) =>
        lift <= 0 ? 0 : math.sin(lift * math.pi) * (9 + n * 7 % 17);
    Offset spot(int n) {
      final a = n * 2.4, r = math.sqrt((n % 40) / 40);
      return Offset(math.cos(a) * 37 * r, math.sin(a) * 8.5 * r) * spread -
          Offset(0, jump(n) + (1 - r) * 5 * (2 - spread));
    }

    if (d.has(Item.egg)) {
      for (var n = 0; n < 14; n++) {
        final at = spot(n * 3 + 1);
        _oval(at.dx, at.dy, 4.6, 2.8, _fill(tint(const Color(0xFFFFD34E))));
      }
    }
    if (d.has(Item.rice)) {
      for (var n = 0; n < 90; n++) {
        final at = spot(n);
        _oval(
          at.dx + n % 3 - 1,
          at.dy + n % 2,
          2,
          1.15,
          _fill(
            tint(
              n % 4 == 0
                  ? const Color(0xFFE9DCC0)
                  : n % 7 == 0
                  ? const Color(0xFFFFDD6E)
                  : const Color(0xFFFFFAEC),
            ),
          ),
        );
      }
    }
    for (var n = 0; n < 11; n++) {
      if (d.has(Item.leek)) {
        final at = spot(n * 3 + 2);
        _ring(at.dx, at.dy - 1, n, .8);
      }
      if (d.has(Item.ham) && n < 9) {
        final at = spot(n * 4 + 3);
        _round(
          Rect.fromCenter(
            center: at - const Offset(0, 1.5),
            width: 4.6,
            height: 3.6,
          ),
          .8,
          _fill(tint(const Color(0xFFF08E8E))),
        );
      }
      if (d.has(Item.kimchi) && n < 9) {
        final at = spot(n * 4 + 5);
        _oval(at.dx, at.dy - 1, 3.4, 1.7, _fill(tint(const Color(0xFFD8402A))));
      }
      if (d.has(Item.shrimp) && n < 6) {
        final at = spot(n * 6 + 4);
        _c.drawArc(
          Rect.fromCenter(
            center: at - const Offset(0, 1.5),
            width: 6.5,
            height: 5,
          ),
          .5,
          4.2,
          false,
          _line(const Color(0xFFFF9468), 2.2),
        );
      }
      if (d.has(Item.sesame)) {
        final at = spot(n * 3 + 7);
        _oval(at.dx, at.dy - 2, .8, .5, _fill(const Color(0xFFFFF2CC)));
      }
    }
  }

  void _wok(Dish d) {
    _fire(160, 174, 54);
    final lift = fx.tossing;
    _c.save();
    _c.translate(160, 142 - math.sin(lift * math.pi) * 4);
    _c.rotate(math.sin(lift * math.pi * 2) * .06);
    _sprite('wok', const Rect.fromLTRB(-64, -22, 64, 34), () {
      final body = Path()
        ..moveTo(-50, 0)
        ..cubicTo(-44, 20, -22, 29, 0, 29)
        ..cubicTo(22, 29, 44, 20, 50, 0)
        ..close();
      _c.drawLine(
        const Offset(-48, -2),
        const Offset(-61, -7),
        _line(const Color(0xFF8A5532), 5),
      );
      _c.drawLine(
        const Offset(48, -2),
        const Offset(58, -5),
        _line(const Color(0xFF55505C), 4),
      );
      _solid(body, const Color(0xFF3A3640), light: .3);
      _oval(0, 0, 51, 14.5, _fill(const Color(0xFF6C6874)));
      _oval(0, .6, 48.5, 12.8, _fill(const Color(0xFF211E26)));
    });
    _c.save();
    _c.clipPath(
      Path()
        ..addOval(
          Rect.fromCenter(center: const Offset(0, .6), width: 97, height: 25.6),
        )
        ..addRect(const Rect.fromLTRB(-60, -60, 60, 0)),
    );
    if (d.has(Item.oil)) {
      _oval(0, 2, 36, 8.5, _fill(const Color(0x55F5CF5A)));
      _oval(-12, 0, 7, 1.6, _fill(const Color(0x88FFF0B0)));
    }
    _c.translate(0, 1);
    _riceHeap(d, 1, lift);
    _c.restore();
    _c.restore();
    if (d.has(Item.oil)) _steam(160, 132, 1.5);
    if (d.burnt) {
      for (var i = 0; i < 4; i++) {
        final k = (fx.t * .6 + i / 4) % 1;
        _glow(
          Offset(140 + i * 13, 134 - k * 30),
          7 + k * 8,
          Color.fromRGBO(40, 32, 38, .7 * (1 - k)),
        );
      }
    }
  }

  // ---- 타코야끼

  void _ball(Dish d, Chashu p, double x, double y, double k) {
    _c.save();
    _c.translate(x, y);
    _c.scale(k);
    final flipped = p.down == 1;
    final top = flipped ? p.sides[0] : 0.0;
    final grow = (d.batter / Dish.batterLine).clamp(.15, 1.18);
    if (!flipped) {
      // 아직 뒤집기 전: 틀에 고인 반죽
      _oval(0, 1, 12.5 * grow, 9 * grow, _fill(const Color(0xFFE9C88C)));
      _oval(0, 0, 11.6 * grow, 8 * grow, _fill(const Color(0xFFFFEFC8)));
      if (d.has(Item.octopus)) {
        _oval(0, 0, 4.4, 3.4, _fill(const Color(0xFFC25A6E)));
        _c.drawCircle(
          const Offset(-1, -.6),
          .8,
          _fill(const Color(0xFFFFD9D2)),
        );
      }
      if (d.has(Item.cheese)) {
        _round(
          Rect.fromCenter(center: Offset.zero, width: 7, height: 5),
          1,
          _fill(const Color(0xFFF7C744)),
        );
      }
      for (var n = 0; n < 4; n++) {
        if (d.has(Item.leek)) {
          _ring(-6 + n * 4.0, 3 - n % 2 * 6.0, n, .7);
        }
        if (d.has(Item.ginger)) {
          _c.drawLine(
            Offset(-5 + n * 3.4, -3 + n % 2 * 5.0),
            Offset(-3 + n * 3.4, -2 + n % 2 * 5.0),
            _line(const Color(0xFFE0455A), 1),
          );
        }
      }
    } else {
      final color = top > p.to
          ? const Color(0xFF3A2018)
          : Color.lerp(
              const Color(0xFFF6DDA2),
              const Color(0xFFCF8636),
              (top / p.from * .8).clamp(0, 1),
            )!;
      final r = Rect.fromCenter(
        center: const Offset(0, -3),
        width: 24,
        height: 22,
      );
      _c.drawOval(
        r,
        Paint()
          ..shader = RadialGradient(
            center: const Alignment(.3, -.5),
            colors: [_People._up(color, .45), color, _People._deep(color, .35)],
            stops: const [0, .6, 1],
          ).createShader(r),
      );
      if (d.has(Item.sauce)) {
        _c.drawPath(
          Path()
            ..moveTo(-9.5, -5)
            ..cubicTo(-8, -15, 8, -15, 9.5, -5)
            ..quadraticBezierTo(7, -1, 5, -4)
            ..quadraticBezierTo(2, 1, -1, -3)
            ..quadraticBezierTo(-5, 1, -6, -4)
            ..quadraticBezierTo(-8, -1, -9.5, -5)
            ..close(),
          _fill(_sauceBrown),
        );
        _oval(3, -10, 3, 1.2, _fill(const Color(0x66FFE0B0)));
      }
      if (d.has(Item.mayo)) {
        _c.drawPath(
          Path()
            ..moveTo(-7, -6)
            ..lineTo(-3.5, -10)
            ..lineTo(-1, -5)
            ..lineTo(2, -11)
            ..lineTo(4.5, -5.5)
            ..lineTo(7, -8.5),
          _line(const Color(0xFFFFF8E0), 1.4),
        );
      }
      if (d.has(Item.bonito)) {
        for (var n = 0; n < 3; n++) {
          _flake(
            -4 + n * 4.0,
            -11 - n % 2 * 2.0,
            math.sin(fx.t * 4 + n * 2 + x) * .5 + n,
            1,
          );
        }
      }
    }
    _c.restore();
  }

  void _takoPlate(Dish d, bool pouring) {
    if (d.has(Item.oil) && d.batter == 0) {
      for (var i = 0; i < 6; i++) {
        final at = Stall.hole(i);
        _oval(at.dx, at.dy + 2, 9, 5, _fill(const Color(0x66F5CF5A)));
      }
    }
    for (var i = 0; i < 6 && d.batter > 0; i++) {
      final at = Stall.hole(i), p = d.pieces[i];
      _ball(d, p, at.dx, at.dy, .96);
      // 익은 정도를 둘레에 그린다. 초록이면 뒤집을 때.
      final t = p.sides[p.down];
      _c.drawArc(
        Rect.fromCenter(center: at, width: 32, height: 25),
        -math.pi / 2,
        math.pi * 2 * (t / p.to).clamp(0, 1),
        false,
        _line(
          t > p.to
              ? _red
              : t >= p.from
              ? const Color(0xFF8BEA7C)
              : _gold,
          1.7,
        ),
      );
    }
    if (pouring) {
      for (var i = 0; i < 6; i++) {
        final at = Stall.hole(i);
        _c.drawLine(
          at - const Offset(0, 17),
          at,
          _line(const Color(0xFFFFEFC8), 1.8),
        );
      }
    }
    if (d.batter > 0) {
      _steam(135, 128);
      _steam(185, 128);
    }
  }

  // ---- 오코노미야키

  void _pancake(Dish d, double k) {
    _c.save();
    _c.scale(k);
    final p = d.pieces.first;
    final flipped = p.down == 1;
    final top = flipped ? p.sides[0] : 0.0;
    final color = top > p.to
        ? const Color(0xFF3A2018)
        : Color.lerp(
            const Color(0xFFF7E3AE),
            const Color(0xFFCB8A3C),
            (top / p.from * .8).clamp(0, 1),
          )!;
    _oval(0, 5, 43, 16.5, _fill(_People._deep(color, .4)));
    final r = Rect.fromCenter(center: Offset.zero, width: 86, height: 32);
    _c.drawOval(r, _shade(r, [_People._up(color, .25), color]));
    // 양배추 결
    for (var n = 0; n < 22; n++) {
      final a = n * 2.4, q = math.sqrt(n / 22);
      final at = Offset(math.cos(a) * 36 * q, math.sin(a) * 12 * q);
      _c.drawLine(
        at,
        at + Offset(3.5 * math.cos(n * 1.7), 1.6 * math.sin(n * 1.7)),
        _line(
          n.isEven ? const Color(0x99B8DB8A) : const Color(0x88FFF6D0),
          1.1,
        ),
      );
    }
    void filling() {
      if (d.has(Item.pork)) {
        for (final (x, y, a) in [
          (-14.0, -3.0, .1),
          (12.0, -5.0, -.15),
          (2.0, 5.0, .05),
        ]) {
          _c.save();
          _c.translate(x, y);
          _c.rotate(a);
          final strip = Rect.fromCenter(
            center: Offset.zero,
            width: 30,
            height: 6.4,
          );
          final raw = Color.lerp(
            const Color(0xFFF0958E),
            const Color(0xFFB0603A),
            flipped ? 1 : 0,
          )!;
          _round(strip, 2.6, _fill(raw));
          _c.drawLine(
            const Offset(-12, -1),
            const Offset(12, .8),
            _line(const Color(0xFFFFE2D2), 1.6),
          );
          _c.restore();
        }
      }
      if (d.has(Item.shrimp)) {
        for (final (x, y) in [
          (-18.0, -3.0),
          (0.0, -6.0),
          (18.0, -2.0),
          (-6.0, 5.0),
          (11.0, 6.0),
        ]) {
          _c.drawArc(
            Rect.fromCenter(center: Offset(x, y), width: 11, height: 8),
            .5,
            4.2,
            false,
            _line(const Color(0xFFFF9468), 3.2),
          );
        }
      }
      if (d.has(Item.cheese)) {
        _c.drawPath(
          Path()
            ..moveTo(-28, -2)
            ..cubicTo(-22, -13, 20, -14, 29, -3)
            ..quadraticBezierTo(26, 6, 18, 3)
            ..quadraticBezierTo(8, 11, -2, 5)
            ..quadraticBezierTo(-14, 11, -19, 4)
            ..quadraticBezierTo(-27, 6, -28, -2)
            ..close(),
          _fill(const Color(0xFFFFD25A)),
        );
      }
    }

    filling();
    if (d.has(Item.sauce)) {
      _oval(0, -1, 37, 12.5, _fill(_sauceBrown.withValues(alpha: .88)));
      _oval(10, -6, 12, 2.6, _fill(const Color(0x44FFE0B0)));
    }
    if (d.has(Item.mayo)) {
      final zig = Path()..moveTo(-32, -2);
      for (var n = 0; n < 12; n++) {
        zig.lineTo(-29 + n * 5.3, n.isEven ? 7 : -9);
      }
      _c.drawPath(zig, _line(const Color(0xFFFFF8E0), 1.9));
    }
    if (d.has(Item.bonito)) {
      for (var n = 0; n < 12; n++) {
        _flake(
          -24 + n * 17.3 % 50,
          -7 + n * 5.1 % 13,
          math.sin(fx.t * 4 + n * 1.7) * .6 + n,
          1.5,
        );
      }
    }
    _c.restore();
  }

  void _okoPlate(Dish d) {
    if (!d.poured) {
      // 철판 위에 올려 둔 섞는 볼
      _c.save();
      _c.translate(160, 138);
      _sprite('mixing', const Rect.fromLTRB(-46, -18, 46, 34), () {
        final bowl = Path()
          ..moveTo(-40, 0)
          ..cubicTo(-36, 20, -18, 28, 0, 28)
          ..cubicTo(18, 28, 36, 20, 40, 0)
          ..close();
        _oval(0, 28, 26, 4, _fill(const Color(0x66000000)));
        _solid(bowl, const Color(0xFFB9BFCA), dark: .4);
        _oval(0, 0, 41, 13, _fill(const Color(0xFFE6E9F0)));
        _oval(0, .8, 38, 11.2, _fill(const Color(0xFF7C8291)));
      });
      final turn = d.stirred * 1.2 + fx.tossing * 1.2;
      if (d.has(Item.batter)) {
        _oval(0, 2, 34, 9, _fill(const Color(0xFFFFEFC8)));
      }
      if (d.has(Item.egg)) {
        final mixed = d.stirred / Dish.stirsNeeded;
        for (final s in [-1, 1]) {
          _oval(
            math.cos(turn) * 10 * s,
            1 + math.sin(turn) * 3 * s,
            5.5 + mixed * 12,
            3 + mixed * 3.5,
            _fill(const Color(0xFFFFC23A).withValues(alpha: 1 - mixed * .72)),
          );
        }
      }
      if (d.has(Item.cabbage)) {
        for (var n = 0; n < 26; n++) {
          final a = n * 2.4 + turn, q = math.sqrt(n / 26);
          final at = Offset(math.cos(a) * 30 * q, 1 + math.sin(a) * 7.5 * q);
          _c.drawLine(
            at,
            at + Offset(4.5 * math.cos(a * 2), 2 * math.sin(a * 2)),
            _line(
              n.isEven ? const Color(0xFF9FD17A) : const Color(0xFFE2F4C6),
              1.5,
            ),
          );
        }
      }
      if (!d.isEmpty) {
        final at = Offset(math.cos(turn) * 16, math.sin(turn) * 4);
        _c.drawLine(
          at,
          at + const Offset(20, -26),
          _line(const Color(0xFFC98D55), 2.6),
        );
      }
      _c.restore();
      return;
    }
    final k = fx.flipping;
    _oval(160, 148, 44, 17, _fill(const Color(0x66000000)));
    _c.save();
    _c.translate(160, 144 - math.sin(k * math.pi) * 24);
    _c.scale(1, math.cos(k * math.pi * 2).abs().clamp(.12, 1));
    _pancake(d, 1);
    _c.restore();
    _steam(160, 130, 1.5);
    final p = d.pieces.first;
    const full = 9.0, left = 106.0, w = 108.0;
    _round(
      const Rect.fromLTWH(left, 169.5, w, 4.5),
      2.2,
      _fill(const Color(0xFF1E1218)),
    );
    _round(
      Rect.fromLTWH(
        left + p.from / full * w,
        169.5,
        (p.to - p.from) / full * w,
        4.5,
      ),
      1,
      _fill(_green),
    );
    final t = math.min(p.sides[p.down] / full, 1.0);
    if (p.sides[p.down] >= p.from) {
      _alert(Offset(left + t * w, 171.7), p.sides[p.down] > p.to);
    }
    _needle(left + t * w, 168, 175.5, p.sides[p.down] > p.to);
  }

  // ---- 접시에 담은 모습

  void _plate(Dish d, double x, double y, [double k = 1]) {
    _c.save();
    _c.translate(x, y);
    _c.scale(k);
    _oval(0, 12, 38, 7, _fill(const Color(0x55000000)));
    switch (d.food) {
      case Food.friedRice:
        _oval(0, 8, 36, 10, _fill(const Color(0xFFD9DEE8)));
        _oval(0, 6.5, 36, 9.6, _fill(const Color(0xFFFFFFFF)));
        _oval(0, 6.5, 29, 7, _line(const Color(0xFF4A78B0), 1.2));
        _c.translate(0, 3);
        _riceHeap(d, .62, 0);
      case Food.takoyaki:
        final boat = Path()
          ..moveTo(-38, 0)
          ..lineTo(38, 0)
          ..lineTo(32, 13)
          ..lineTo(-32, 13)
          ..close();
        _solid(boat, const Color(0xFFE2B878));
        for (var i = 0; i < 6; i++) {
          final back = i < 3;
          _ball(
            d,
            d.pieces[i],
            -21 + i % 3 * 21 + (back ? 4 : -2),
            back ? -3 : 5,
            .8,
          );
        }
      case Food.okonomiyaki:
        _oval(0, 8, 44, 13, _fill(const Color(0xFF2A2630)));
        _oval(0, 6, 44, 12.6, _fill(const Color(0xFF4A4552)));
        _c.translate(0, 1);
        _pancake(d, .88);
    }
    _c.restore();
  }

  /// 메뉴와 먹는 장면에 쓰는 다 된 접시.
  static Dish _finished(Food food, [SnackOrder? order]) {
    final d = Dish(food)
      ..batter = Dish.batterLine
      ..poured = true
      ..tossed = Dish.tossesNeeded
      ..added.addAll(
        order?.items ?? {...food.always, food.mains.first, ...food.extras},
      );
    for (final p in d.pieces) {
      p
        ..sides.setAll(0, [4, 4])
        ..down = 1;
    }
    return d;
  }

  void _snackEating(Customer c, double x) {
    final o = c.snack!;
    final key = ('snackPlate', o.food, o.main, o.extras.join());
    _c.save();
    _c.translate(x, 97);
    _sprite(
      key,
      const Rect.fromLTRB(-26, -14, 26, 12),
      () => _plate(_finished(o.food, o), 0, 0, .52),
    );
    final lift = math.sin(c.ate * 7) * 2;
    for (final d in [0.0, 2.1]) {
      _c.drawLine(
        Offset(3 + d, -4 + lift),
        Offset(19 + d, -14 + lift),
        _line(const Color(0xFF7A3B22), 1.1),
      );
    }
    _c.restore();
    _steam(x, 91);
  }

  // ---- 말풍선과 글자판

  void _snackBubble(Customer c, double x) {
    const w = 84.0, top = 15.0, h = 32.0;
    final pop = StallPainter._presence(c);
    if (pop <= .02) return;
    _c.save();
    _c.translate(x, 56);
    _c.scale(pop);
    _c.translate(-x, -56);
    _c.save();
    _c.translate(x, 0);
    _sprite(
      'snackBubble',
      const Rect.fromLTRB(-w / 2 - 2, top - 2, w / 2 + 2, top + h + 9),
      () => _bubbleFrame(const Rect.fromLTWH(-w / 2, top, w, h)),
    );
    _c.restore();
    final r = c.receipt;
    if (r != null) {
      _text(
        '+${won(math.max(0, r.paid))}',
        x,
        top + 3,
        size: 10.5,
        color: r.faults.isEmpty ? _greenText : _red,
        align: .5,
      );
      _text(r.comment, x, top + 18, size: 8.5, color: _ink, align: .5);
      _c.restore();
      return;
    }
    final o = c.snack!;
    final name = o.main.label;
    final wide = _width(name, 9.5) + 15;
    _item(o.main, x - wide / 2 + 6, top + 8.6, .56);
    _text(
      name,
      x + wide / 2,
      top + 2.6,
      size: 9.5,
      color: const Color(0xFF8A3F16),
      align: 1,
    );
    // 손님마다 다른 것은 그림으로. 빼야 하면 빨간 줄을 긋는다.
    final n = o.food.extras.length;
    for (final (i, extra) in o.food.extras.indexed) {
      final want = o.extras.contains(extra);
      final cx = x + (i - (n - 1) / 2) * 26;
      _item(extra, cx - 7, top + 20, .42);
      _text(
        want ? '넣고' : '빼고',
        cx - 1.5,
        top + 15.8,
        size: 6.8,
        color: want ? _greenText : _red,
      );
      if (!want) {
        _c.drawLine(
          Offset(cx - 11, top + 16),
          Offset(cx - 3, top + 24),
          _line(_red, 1.1),
        );
      }
    }
    final k = c.patienceLeft;
    _bar(
      const Rect.fromLTWH(-w / 2 + 7, top + 27, w - 14, 3).shift(Offset(x, 0)),
      k,
      k < .3 ? _red : _green,
      const Color(0xFFE3D2B6),
    );
    _c.restore();
  }

  void _snackHud(SnackDay s) {
    const r = Rect.fromLTWH(0, 0, 320, 14);
    _c.drawRect(r, _shade(r, const [Color(0xFF2B1B22), Color(0xFF1A1018)]));
    const pill = Rect.fromLTWH(4, 1.6, 32, 10.6);
    _round(
      pill,
      5.3,
      _shade(pill, const [Color(0xFF7A58C8), Color(0xFF4A3090)]),
    );
    _text('도전', 20, 2.1, size: 7.5, align: .5);
    _speaker();
    _text(s.food.label, 62, 1.8, size: 8.5, color: _gold);
    for (var i = 0; i < 3; i++) {
      _heart(
        Offset(146 + i * 14, 6.6),
        4.4,
        i < s.hearts ? const Color(0xFFFF5A68) : const Color(0xFF4A3640),
      );
    }
    if (s.combo > 1) {
      _c.save();
      _c.translate(205, 6.8);
      const b = Rect.fromLTWH(-17, -5.2, 34, 10.4);
      _round(b, 5.2, _shade(b, const [Color(0xFFFFB84A), Color(0xFFEB6446)]));
      _text('${s.combo}연속', 0, -4.8, size: 7.5, align: .5);
      _c.restore();
    }
    const box = Rect.fromLTWH(227, 1.6, 90, 10.6);
    _round(box, 5.3, _fill(const Color(0xFF3B2630)));
    _round(box, 5.3, _line(const Color(0x66FFD27A), .6));
    _coin(Offset(box.left + 5.5, 6.9), 4.2);
    final record = game.best[s.food] ?? 0;
    _text(
      won((fx.shown / 100).round() * 100),
      box.right - 5,
      1.4,
      size: 8.5,
      color: record > 0 && s.money > record ? const Color(0xFF8BEA7C) : _gold,
      align: 1,
    );
  }

  // ---- 메뉴

  void _challengeMenu() {
    _dim(.84, .93);
    _text('도전 모드', 160, 15, size: 17, align: .5);
    _text(
      '손님을 세 번 놓칠 때까지! 갈수록 빨라진다',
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
              ? const [Color(0xFF9A6240), Color(0xFF5E3826)]
              : const [Color(0xFF7A4A30), Color(0xFF46291C)],
        ),
      );
      _round(
        r.deflate(.7),
        6.4,
        _line(Color(over ? 0xCCFFD27A : 0x66FFD27A), .8),
      );
      _glow(Offset(r.center.dx, r.top + 34), 40, const Color(0x44FFB050));
      _c.save();
      _c.translate(r.center.dx, r.top + 32);
      _sprite(
        ('menuPlate', food),
        const Rect.fromLTRB(-46, -24, 46, 24),
        () => _plate(_finished(food), 0, 0),
      );
      _c.restore();
      _steam(r.center.dx, r.top + 20, 1.2);
      _text(food.label, r.center.dx, r.top + 57, size: 11, align: .5);
      final best = game.best[food] ?? 0;
      _text(
        best > 0 ? '최고 ${won(best)}' : '아직 기록 없음',
        r.center.dx,
        r.top + 73,
        size: 8,
        color: best > 0 ? _gold : _muted,
        align: .5,
      );
    }
    _button(Stall.nextButton, '돌아가기');
  }

  void _challengeOver(SnackDay s) {
    _dim(.84, .95);
    if (game.newRecord) _confetti();
    _text(
      game.newRecord ? '최고 기록!' : '영업 끝',
      160,
      18,
      size: 24,
      color: game.newRecord ? _gold : _orange,
      align: .5,
    );
    _text('${s.food.label} 도전', 160, 50, size: 10, color: _muted, align: .5);
    _text(won(s.money), 160, 64, size: 24, color: _gold, align: .5);
    _text(
      '대접 ${s.served}명 · 최고 ${s.bestCombo}연속 · '
      '${s.time ~/ 60}분 ${s.time.toInt() % 60}초 버팀',
      160,
      98,
      size: 9,
      align: .5,
    );
    _text(
      '최고 기록 ${won(game.best[s.food] ?? 0)}',
      160,
      113,
      size: 8.5,
      color: _muted,
      align: .5,
    );
    _button(Stall.leftButton, '한 판 더');
    _button(Stall.rightButton, '다른 요리');
  }
}
