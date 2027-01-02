part of 'stall_painter.dart';

/// 가게를 채우는 소품, 효과, 메뉴 그림.
extension _Decor on StallPainter {
  // ---- 골목 소품

  /// 가게 위에 드리운 줄무늬 차양.
  void _awning() {
    const w = 16.0, h = 9.0;
    for (var i = 0; i < 20; i++) {
      final r = Rect.fromLTWH(i * w, 13, w, h);
      final p = Path()
        ..moveTo(r.left, r.top)
        ..lineTo(r.right, r.top)
        ..lineTo(r.right, r.bottom - 3)
        ..quadraticBezierTo(r.center.dx, r.bottom + 4, r.left, r.bottom - 3)
        ..close();
      _c.drawPath(
        p.shift(const Offset(0, 1.6)),
        _fill(const Color(0x55000000)),
      );
      _c.drawPath(
        p,
        _shade(
          r,
          // 왼쪽은 천국의 금빛, 오른쪽은 지옥의 붉은빛
          i.isEven
              ? i < 10
                    ? const [Color(0xFFB9852A), Color(0xFFF6CC62)]
                    : const [Color(0xFF7A1420), Color(0xFFD5303E)]
              : i < 10
              ? const [Color(0xFFD8D2CC), Color(0xFFFFFDF6)]
              : const [Color(0xFF1E1224), Color(0xFF43283E)],
        ),
      );
    }
  }

  void _bulbs() {
    for (var i = 1; i < 16; i++) {
      final k = i / 16, u = 1 - k;
      final at = Offset(320 * k, u * u * 22 + 2 * u * k * 62 + k * k * 20 + 2);
      final on = .65 + .35 * math.sin(fx.t * 2 + i * 1.9);
      const colors = [Color(0xFFFFD27A), Color(0xFFFF9A6A), Color(0xFFFFE9B8)];
      final c = colors[i % 3];
      _glow(at, 9, c.withValues(alpha: .45 * on));
      _oval(at.dx, at.dy, 1.3, 1.8, _fill(Color.lerp(c, _paper, on * .6)!));
    }
  }

  void _passersby() {
    for (var i = 0; i < 3; i++) {
      final right = i.isEven;
      final way = (fx.t * (7 + i * 2.5) + i * 150) % 400 - 40;
      final x = right ? way : 320 - way;
      final y = 90 + math.sin(fx.t * 5 + i).abs() * -1.2;
      final p = _fill(const Color(0xB0241B3C));
      _c.drawPath(StallPainter._shoulders(x, y, 7.5, 118), p);
      _oval(x, y - 5.5, 4.4, 5.2, p);
      if (x < 160) {
        _oval(x, y - 13, 4.4, 1.3, _line(const Color(0xCCFFE48A), 1.1));
      } else {
        for (final s in const [-1, 1]) {
          _c.drawPath(
            Path()
              ..moveTo(x + s * 1.4, y - 10)
              ..quadraticBezierTo(x + s * 4, y - 11, x + s * 4.4, y - 15.4)
              ..quadraticBezierTo(x + s * 6.4, y - 10.6, x + s * 3.6, y - 7.4)
              ..close(),
            p,
          );
        }
      }
    }
  }

  /// 떠다니는 불티.
  void _embers() {
    for (var i = 0; i < 16; i++) {
      final k = (fx.t * (.05 + i % 4 * .012) + i * .137) % 1;
      final x = (i * 61 % 320) + math.sin(fx.t * .8 + i) * 9;
      _glow(Offset(x, 112 - k * 88), 2.2, _mote(x, math.sin(k * math.pi)));
    }
  }

  // ---- 조리대 소품

  void _woodGrain() {
    for (var i = 0; i < 14; i++) {
      final y = 112.0 + i * 5;
      _c.drawPath(
        Path()
          ..moveTo(0, y)
          ..cubicTo(90, y + (i % 3) * 2, 210, y - (i % 4) * 1.6, 320, y + 1),
        _line(const Color(0x22301408), .8),
      );
    }
  }

  void _condiments(double x) {
    // 젓가락 통
    for (final (dx, tilt) in [
      (-9.0, -2.2),
      (-7.0, -.6),
      (-5.2, 1.0),
      (-3.6, 2.4),
    ]) {
      _c.drawLine(
        Offset(x + dx, 104),
        Offset(x + dx + tilt, 86),
        _line(const Color(0xFFC98D55), 1.1),
      );
    }
    final cup = Rect.fromLTWH(x - 11, 97, 9.5, 15);
    _round(
      cup,
      1.6,
      _shade(cup, const [Color(0xFF38557A), Color(0xFF1F2F4C)], across: true),
    );
    _c.drawLine(
      Offset(x - 10.6, 100),
      Offset(x - 2, 100),
      _line(const Color(0x99FFFFFF), .7),
    );
    // 간장병
    final bottle = Path()
      ..moveTo(x + 3.4, 89)
      ..lineTo(x + 6.6, 89)
      ..lineTo(x + 6.8, 93)
      ..quadraticBezierTo(x + 10, 95, x + 10, 99)
      ..lineTo(x + 10, 112)
      ..lineTo(x, 112)
      ..lineTo(x, 99)
      ..quadraticBezierTo(x, 95, x + 3.2, 93)
      ..close();
    _c.drawPath(
      bottle,
      _shade(Rect.fromLTWH(x, 89, 10, 23), const [
        Color(0xFF6B3320),
        Color(0xFF2A120D),
      ], across: true),
    );
    _round(Rect.fromLTWH(x + 2.8, 86.4, 4.4, 3.2), 1, _fill(_red));
  }

  /// 손님이 돈을 낼 때마다 신나게 손을 흔드는 복고양이.
  void _luckyCat(double x) {
    const y = 111.0;
    final happy = fx.t - fx.lastSale < 2.5;
    final wave = math.sin(fx.t * (happy ? 13 : 2.6));
    const fur = Color(0xFFFFF6E8);
    if (day.catRest <= 0 && !day.closing) {
      _glow(
        Offset(x, y - 14),
        24,
        Color.fromRGBO(255, 210, 122, .3 + .2 * math.sin(fx.t * 4)),
      );
    }
    // 흔드는 팔
    _c.save();
    _c.translate(x + 7.5, y - 12);
    _c.rotate(.25 + wave * .35);
    _round(const Rect.fromLTWH(-2.2, -13, 4.8, 14), 2.4, _fill(fur));
    _oval(.2, -11.8, 3, 2.8, _fill(fur));
    _c.restore();
    _c.save();
    _c.translate(x, 0);
    _sprite('cat', const Rect.fromLTRB(-14, 78, 14, 115), _catBody);
    _c.restore();
  }

  void _catBody() {
    const x = 0.0, y = 111.0;
    const fur = Color(0xFFFFF6E8), shade = Color(0xFFE6D2BC);
    _oval(x, y, 11, 2, _fill(const Color(0x66000000)));
    final body = Rect.fromCenter(
      center: const Offset(0, 0) + Offset(x, y - 8),
      width: 18,
      height: 18,
    );
    _c.drawOval(body, _shade(body, const [fur, shade]));
    for (final s in [-1, 1]) {
      _c.drawPath(
        Path()
          ..moveTo(x + s * 8, y - 20)
          ..lineTo(x + s * 7.4, y - 29)
          ..lineTo(x + s * 2, y - 25)
          ..close(),
        _fill(s < 0 ? const Color(0xFFE59A4C) : fur),
      );
    }
    _oval(x, y - 19.5, 9, 7.6, _fill(fur));
    for (final s in [-1, 1]) {
      _c.drawArc(
        Rect.fromCenter(
          center: Offset(x + s * 3.6, y - 19.5),
          width: 3.4,
          height: 3,
        ),
        math.pi,
        math.pi,
        false,
        _line(_ink, .9),
      );
      _glow(Offset(x + s * 5.8, y - 17), 2.4, const Color(0x99F0806A));
    }
    _oval(x, y - 17.6, .9, .6, _fill(_red));
    _round(Rect.fromLTWH(x - 6.5, y - 13.4, 13, 2.2), 1.1, _fill(_red));
    _c.drawCircle(Offset(x, y - 11), 1.5, _fill(_gold));
    _coin(Offset(x - 1, y - 5), 3.8);
  }

  // ---- 작은 그림

  void _coin(Offset at, double r, [double turn = 1]) {
    final w = math.max(.25, turn.abs());
    _oval(at.dx, at.dy, r * w, r, _fill(const Color(0xFFB9742A)));
    _oval(at.dx - .2, at.dy - r * .08, r * w * .88, r * .88, _fill(_gold));
    _oval(
      at.dx,
      at.dy,
      r * w * .5,
      r * .5,
      _line(const Color(0xFFD08E38), r * .18),
    );
  }

  void _heart(Offset at, double r, Color c) {
    final x = at.dx, y = at.dy;
    _c.drawPath(
      Path()
        ..moveTo(x, y + r)
        ..cubicTo(
          x - r * 1.9,
          y - r * .3,
          x - r * .9,
          y - r * 1.4,
          x,
          y - r * .4,
        )
        ..cubicTo(x + r * .9, y - r * 1.4, x + r * 1.9, y - r * .3, x, y + r)
        ..close(),
      _fill(c),
    );
  }

  void _star(Offset at, double r, Color c) {
    final p = Path();
    for (var i = 0; i < 8; i++) {
      final d = i.isEven ? r : r * .35, a = i * math.pi / 4;
      final q = at + Offset(math.sin(a) * d, -math.cos(a) * d);
      i == 0 ? p.moveTo(q.dx, q.dy) : p.lineTo(q.dx, q.dy);
    }
    _c.drawPath(p..close(), _fill(c));
  }

  void _sparks() {
    for (final s in fx.sparks) {
      final k = s.k;
      if (k < 0) continue;
      final fade = math.min(1.0, (1 - k) * 2.5);
      switch (s.kind) {
        case SparkKind.coin:
          final turn = math.max(.25, math.cos(s.age * 14).abs());
          _sparkCoin(s.at, 1 - k * .3, turn);
        case SparkKind.heart:
          _sparkHeart(s.at, fade);
        case SparkKind.star:
          _sparkStar(s.at, s.color, fade);
        case SparkKind.drop:
          _oval(
            s.at.dx,
            s.at.dy,
            1.1,
            1.5,
            _fill(s.color.withValues(alpha: fade)),
          );
        case SparkKind.leek:
          _c.save();
          _c.translate(s.at.dx, s.at.dy);
          _c.rotate(s.age * 15 + s.seed);
          _c.scale(1, .45 + .55 * math.cos(s.age * 18 + s.seed).abs());
          _spark(
            ('sparkLeek', s.seed % 3),
            Offset.zero,
            1,
            1,
            1,
            () => _ring(0, 0, s.seed, 1.25),
          );
          _c.restore();
      }
    }
  }

  void _sparkCoin(Offset at, double size, double turn) => _spark(
    'sparkCoin',
    at,
    size * turn,
    size,
    1,
    () => _coin(Offset.zero, 4),
  );

  void _sparkHeart(Offset at, double fade) => _spark(
    'sparkHeart',
    at,
    1,
    1,
    fade,
    () => _heart(Offset.zero, 2.8, const Color(0xFFFF6E78)),
  );

  void _sparkStar(Offset at, Color color, double fade) => _spark(
    ('sparkStar', color),
    at,
    1,
    1,
    fade,
    () => _star(Offset.zero, 3.6, color),
  );

  /// 구워 둔 작은 조각을 찍는다. 한꺼번에 수십 개가 튀어도 가볍다.
  void _spark(
    Object key,
    Offset at,
    double sx,
    double sy,
    double alpha,
    void Function() draw,
  ) {
    _c.save();
    _c.translate(at.dx, at.dy);
    _c.scale(sx, sy);
    _sprite(
      key,
      const Rect.fromLTRB(-6, -6, 6, 6),
      draw,
      paint: Paint()
        ..filterQuality = FilterQuality.low
        ..color = Color.fromRGBO(0, 0, 0, alpha.clamp(0, 1)),
    );
    _c.restore();
  }

  static String _wordKey(String text, double size, Color color) =>
      'word:$text:$size:${color.toARGB32()}';

  void _wordSprite(String text, double size, Color color) {
    // 크기가 바뀌는 글자를 매번 새로 뜨면 무거워서, 한 번 구워 늘인다.
    final half = _width(text, size) / 2 + 3;
    _sprite(
      _wordKey(text, size, color),
      Rect.fromLTRB(-half, -size * .8, half, size * .9),
      () {
        for (final d in const [
          Offset(-.9, 0),
          Offset(.9, 0),
          Offset(0, -.9),
          Offset(0, .9),
          Offset(.9, 1.5), //
        ]) {
          _text(
            text,
            d.dx,
            -size * .6 + d.dy,
            size: size,
            color: _ink,
            align: .5,
          );
        }
        _text(text, 0, -size * .6, size: size, color: color, align: .5);
      },
      finest: 7,
    );
  }

  void _words() {
    for (final w in fx.words) {
      final k = w.age / w.life;
      // 톡 튀어나와 살짝 떠오르다 사라진다.
      final pop = w.age < .12
          ? w.age / .12 * 1.3
          : 1 + .3 * math.exp(-(w.age - .12) * 14);
      final fade = k > .7 ? (1 - k) / .3 : 1.0;
      _c.save();
      _c.translate(w.at.dx.clamp(34, 286), w.at.dy - k * 10);
      _c.rotate(-.09);
      _c.scale(pop * (.6 + .4 * fade));
      _wordSprite(w.text, w.size, w.color);
      _c.restore();
    }
  }

  void _comboBadge() {
    final pop = 1 + .5 * math.exp(-(fx.t - fx.lastCombo) * 6);
    _c.save();
    _c.translate(205, 6.8);
    _c.scale(pop);
    const r = Rect.fromLTWH(-19, -5.2, 38, 10.4);
    _glow(Offset.zero, 24, const Color(0x66FF9A40));
    _round(r, 5.2, _shade(r, const [Color(0xFFFFB84A), Color(0xFFEB6446)]));
    _star(const Offset(-12.5, 0), 3.8, _paper);
    _text('${day.combo}연속', 4, -4.8, size: 7.5, align: .5);
    _c.restore();
  }

  void _speaker() {
    const c = Offset(46, 6.8);
    final p = _fill(fx.sound.muted ? _muted : _paper);
    _c.drawPath(
      Path()
        ..moveTo(c.dx - 4, c.dy - 1.5)
        ..lineTo(c.dx - 2, c.dy - 1.5)
        ..lineTo(c.dx + 1, c.dy - 4)
        ..lineTo(c.dx + 1, c.dy + 4)
        ..lineTo(c.dx - 2, c.dy + 1.5)
        ..lineTo(c.dx - 4, c.dy + 1.5)
        ..close(),
      p,
    );
    if (fx.sound.muted) {
      _c.drawLine(
        c + const Offset(-4, -4),
        c + const Offset(4, 4),
        _line(_red, 1.2),
      );
    } else {
      for (final r in [2.6, 4.6]) {
        _c.drawArc(
          Rect.fromCircle(center: c + const Offset(1, 0), radius: r),
          -.8,
          1.6,
          false,
          _line(_paper, .8),
        );
      }
    }
  }

  /// 간장병과 된장 단지.
  void _sauces() {
    final miso = day.rules.miso;
    final y = miso ? 127.0 : 139.0;
    final k = miso ? .78 : 1.1;
    _c.save();
    _c.translate(244, y);
    _c.scale(k);
    _oval(0, 23, 8, 2, _fill(const Color(0x66000000)));
    final bottle = Path()
      ..moveTo(-2, 1)
      ..lineTo(2, 1)
      ..lineTo(2.3, 5)
      ..quadraticBezierTo(7, 7, 7, 12)
      ..lineTo(7, 23)
      ..lineTo(-7, 23)
      ..lineTo(-7, 12)
      ..quadraticBezierTo(-7, 7, -2.3, 5)
      ..close();
    _c.drawPath(
      bottle,
      _shade(const Rect.fromLTWH(-7, 1, 14, 22), const [
        Color(0xFF7A3A22),
        Color(0xFF2A120D),
      ], across: true),
    );
    _round(const Rect.fromLTWH(-3, -2.4, 6, 4), 1.2, _fill(_red));
    _round(const Rect.fromLTWH(-5.4, 12, 10.8, 7.5), 1, _fill(_paper));
    _oval(0, 15.7, 2.4, 2.4, _fill(_red));
    _c.restore();
    if (!miso) return;
    const jar = Rect.fromLTWH(235.5, 162, 17, 13);
    _round(
      jar,
      4,
      _shade(jar, const [Color(0xFF9C6A42), Color(0xFF4E2E1C)], across: true),
    );
    _oval(244, 162, 8.5, 2.9, _fill(const Color(0xFFD9A066)));
    _oval(244, 162, 7, 2.1, _fill(const Color(0xFFC07A26)));
    _c.drawLine(
      const Offset(246, 162),
      const Offset(251, 155),
      _line(const Color(0xFFE2B47C), 1.6),
    );
  }

  void _eggHalf(double x, double y, double k) {
    _oval(x, y + 1 * k, 6.4 * k, 4.6 * k, _fill(const Color(0xFFD9B58C)));
    _oval(x, y, 6.4 * k, 4.4 * k, _fill(const Color(0xFFFFFAF0)));
    _oval(x, y, 3.5 * k, 2.5 * k, _fill(const Color(0xFFF59A2C)));
    _oval(
      x - 1 * k,
      y - .8 * k,
      1.1 * k,
      .7 * k,
      _fill(const Color(0xAAFFE0A0)),
    );
  }

  void _eggTray() {
    const r = Rect.fromLTWH(290.5, 131, 27, 19);
    _round(r.shift(const Offset(0, 1.5)), 4, _fill(const Color(0x66000000)));
    _round(r, 4, _shade(r, const [Color(0xFFDDE1EA), Color(0xFF9DA3B2)]));
    _round(r.deflate(2), 3, _fill(const Color(0xFF6B4A32)));
    for (final (x, y) in [(298.0, 137.0), (310.0, 137.0), (304.0, 144.0)]) {
      _eggHalf(x, y, .85);
    }
  }

  // ---- 손님과 주고받기

  /// 진상이 사고 치기 직전이거나, 손님이 부탁할 때 머리 옆에 뜬다.
  void _calls(Customer c, double x) {
    if (c.plan != null) {
      final k = (c.threat / Balance.threatTime).clamp(0.0, 1.0);
      final beat = .5 + .5 * math.sin(fx.t * 20);
      final at = Offset(x, 77);
      _c.drawCircle(
        at,
        20 + k * 16,
        _line(Color.fromRGBO(255, 80, 50, .5 + .5 * beat), 2.4),
      );
      final sign = Offset(x + 20, 66);
      _c.drawCircle(sign, 9 + beat, _fill(_red));
      _c.drawCircle(sign, 9 + beat, _line(_paper, 1));
      switch (c.plan!) {
        case Mischief.leek:
          _ring(sign.dx - 2, sign.dy - 1, 1, 1.5);
          _ring(sign.dx + 2.4, sign.dy + 1.6, 2, 1.5);
        case Mischief.ladle:
          _c.drawLine(
            sign + const Offset(1, 1),
            sign + const Offset(4, -5),
            _line(_paper, 1.5),
          );
          _c.drawArc(
            Rect.fromCenter(
              center: sign + const Offset(-1, 1),
              width: 8,
              height: 7,
            ),
            0,
            math.pi,
            true,
            _fill(_paper),
          );
        case Mischief.bang:
          _text('!', sign.dx, sign.dy - 7.4, size: 12, align: .5);
      }
      return;
    }
    final ask = c.ask;
    if (ask == null) return;
    final k = c.askLeft / Balance.askTime;
    final bob = math.sin(fx.t * 6) * 1.2;
    final at = Offset(x - 21, 68 + bob);
    _glow(at, 17, const Color(0x8890D8FF));
    _c.drawCircle(at, 9, _fill(_paper));
    _c.drawArc(
      Rect.fromCircle(center: at, radius: 9),
      -math.pi / 2,
      math.pi * 2 * k,
      false,
      _line(k < .35 ? _red : const Color(0xFF4AA3DF), 1.8),
    );
    if (ask == Ask.water) {
      _c.drawPath(
        Path()
          ..moveTo(at.dx, at.dy - 5)
          ..quadraticBezierTo(at.dx + 5.5, at.dy + 1.5, at.dx, at.dy + 4.8)
          ..quadraticBezierTo(at.dx - 5.5, at.dy + 1.5, at.dx, at.dy - 5)
          ..close(),
        _fill(const Color(0xFF4AA3DF)),
      );
    } else {
      _c.drawArc(
        Rect.fromCenter(center: at, width: 11, height: 10),
        0,
        math.pi,
        true,
        _fill(_red),
      );
      _oval(at.dx, at.dy, 5.5, 1.5, _fill(const Color(0xFFC9793A)));
    }
    _tag(ask.label, at.dx - 14, at.dy + 9.5);
  }

  /// 못 쓰게 된 자리와 남은 시간.
  void _blocked(Rect r, double left, String label) {
    if (left <= 0) return;
    final inner = r.deflate(2);
    _round(inner, 4, _fill(const Color(0xCC2A1016)));
    _round(inner, 4, _line(_red, 1.2));
    _text(
      '${left.ceil()}',
      r.center.dx,
      r.center.dy - 13,
      size: 18,
      color: _orange,
      align: .5,
    );
    _text(label, r.center.dx, r.center.dy + 7, size: 6.5, align: .5);
  }

  void _feverGauge() {
    const r = Rect.fromLTWH(60, 1.6, 54, 10.6);
    final hot = day.fever > 0, full = day.gauge >= Balance.feverNeed;
    final k = hot
        ? day.fever / day.rules.feverTime
        : day.gauge / Balance.feverNeed;
    final beat = .5 + .5 * math.sin(fx.t * 9);
    if (hot || full) {
      _glow(r.center, 36, Color.fromRGBO(255, 130, 50, .4 + .4 * beat));
    }
    _round(r, 5.3, _fill(const Color(0xFF3B2630)));
    if (k > 0) {
      final f = Rect.fromLTWH(
        r.left,
        r.top,
        math.max(10.6, r.width * k),
        r.height,
      );
      _round(f, 5.3, _shade(f, const [Color(0xFFFFB84A), Color(0xFFF0562E)]));
    }
    _round(
      r,
      5.3,
      _line(full ? _paper : const Color(0x66FFD9A0), full ? 1 : .6),
    );
    _text(
      hot
          ? '피버!'
          : full
          ? '눌러서 피버!'
          : '피버 ${day.gauge}/${Balance.feverNeed}',
      r.center.dx,
      r.top + .5,
      size: 7.5,
      align: .5,
    );
  }

  /// 피버 동안 화면 가장자리가 달아오른다.
  void _feverEdge() {
    if (day.fever <= 0) return;
    final a = (.35 + .2 * math.sin(fx.t * 8)) * math.min(1, day.fever);
    const all = Rect.fromLTWH(0, 14, 320, 166);
    _c.drawRect(
      all,
      Paint()
        ..shader = RadialGradient(
          radius: 1,
          colors: [const Color(0x00FF7A30), Color.fromRGBO(255, 110, 40, a)],
          stops: const [.55, 1],
        ).createShader(all),
    );
  }

  // ---- 돌발 손님

  void _badge(String s, Rect bubble, Color color) {
    final w = _width(s, 6.5) + 7;
    final r = Rect.fromLTWH(bubble.right - w - 1, bubble.bottom - 1.4, w, 9);
    _round(r, 4.5, _fill(color));
    _round(r, 4.5, _line(_paper, .7));
    _text(s, r.center.dx, r.top + .6, size: 6.5, align: .5);
  }

  void _runner() {
    final r = day.runner;
    if (r == null) return;
    final at = Stall.runner(r.seat, day.seats.length, r.k);
    final way = at.dx > Stall.seatX(r.seat, day.seats.length) ? -1 : 1;
    for (var i = 0; i < 4; i++) {
      final y = 76.0 + i * 9;
      _c.drawLine(
        Offset(at.dx + way * (24 + i % 2 * 5), y),
        Offset(at.dx + way * (38 + i % 2 * 9), y),
        _line(const Color(0xAAFFF4E0), 1.3),
      );
    }
    _c.save();
    _c.translate(at.dx, 118);
    _c.rotate(way * -.16);
    _c.translate(-at.dx, -118);
    _customer(r.who, at.dx, running: true);
    _c.restore();
  }

  /// 눌러서 잡으라는 표시.
  void _runnerMark() {
    final r = day.runner;
    if (r == null) return;
    final at = Stall.runner(r.seat, day.seats.length, r.k);
    final k = .5 + .5 * math.sin(fx.t * 16);
    _c.drawCircle(
      at,
      29 + k * 4,
      _line(Color.fromRGBO(255, 90, 60, .6 + .4 * k), 2.2),
    );
    for (var i = 0; i < 4; i++) {
      final a = i * math.pi / 2 + fx.t * 3;
      final d = Offset(math.cos(a), math.sin(a));
      _c.drawLine(
        at + d * (27 + k * 4),
        at + d * (37 + k * 4),
        _line(_gold, 2),
      );
    }
  }

  /// 나무 이름표.
  void _tag(String s, double x, double y) {
    final w = _width(s, 7.5) + 8;
    final r = Rect.fromLTWH(x, y, w, 11);
    _round(r.shift(const Offset(0, 1)), 3, _fill(const Color(0x77000000)));
    _round(r, 3, _shade(r, const [Color(0xFFF1C88B), Color(0xFFC98D4E)]));
    _round(r.deflate(.7), 2.4, _line(const Color(0x66703C18), .5));
    _text(
      s,
      r.center.dx,
      y + .9,
      size: 7.5,
      color: const Color(0xFF4A2412),
      align: .5,
    );
  }

  /// 놓을 수 있는 곳을 금빛으로 알려 준다.
  void _target(Rect r) {
    final k = .5 + .5 * math.sin(fx.t * 7);
    _round(r, 7, _fill(Color.fromRGBO(255, 210, 122, .03 + .04 * k)));
    _round(r, 7, _line(Color.fromRGBO(255, 210, 122, .55 + .45 * k), 1.5));
  }

  void _targets() {
    switch (hand.held) {
      case Held.nothing:
        if (!hand.mouse || game.stage != Stage.day) return;
        final grill = day.rules.chashu;
        for (final r in [
          Stall.noodles(grill: grill), if (grill) Stall.grill, Stall.potArea, //
          Stall.bowl, Stall.trash, //
          Stall.pour,
          Stall.soy(miso: day.rules.miso),
          if (day.rules.miso) Stall.miso,
          Stall.scallionAt(egg: day.rules.egg), if (day.rules.egg) Stall.egg,
        ]) {
          if (r.contains(hand.at)) {
            _round(r.deflate(2), 4, _fill(const Color(0x14FFE0B0)));
            _round(r.deflate(2), 4, _line(const Color(0x77FFD9A0), .8));
          }
        }
      case Held.rawNoodles:
        for (var i = 0; i < day.pots.length; i++) {
          final p = day.pots[i];
          if (p == null || (day.rules.students && p.portions < 2)) {
            _target(Stall.pot(i, day.pots.length).deflate(2));
          }
        }
      case Held.strainer:
        if (day.bowl.cooked == null) _target(Stall.bowl.deflate(2));
      case Held.meat:
        if (day.bowl.chashu == null) _target(Stall.bowl.deflate(2));
      case Held.bowl:
        if (day.bowl.cooked == null) return;
        for (var i = 0; i < day.seats.length; i++) {
          final c = day.seats[i];
          if (c != null && c.receipt == null) {
            _target(
              Rect.fromCenter(
                center: Offset(Stall.seatX(i, day.seats.length), 63),
                width: 78,
                height: 94,
              ),
            );
          }
        }
    }
  }

  // ---- 메뉴 그림

  /// 시작 화면의 큼직한 라멘.
  void _heroBowl(double x, double y) {
    _c.save();
    _c.translate(x, y);
    _sprite(
      'hero',
      const Rect.fromLTRB(-94, -94, 94, 94),
      () => _heroBowlRaw(0, 0),
    );
    _c.restore();
    _steam(x - 14, y - 8, 2.3);
    _steam(x + 18, y - 10, 1.9);
  }

  void _heroBowlRaw(double x, double y) {
    _glow(Offset(x, y), 92, const Color(0x66FF9A4A));
    _oval(x, y + 50, 44, 6, _fill(const Color(0x77000000)));
    _round(
      Rect.fromLTWH(x - 20, y + 40, 40, 9),
      3,
      _fill(const Color(0xFF7E2014)),
    );
    final side = Path()
      ..moveTo(x - 58, y)
      ..cubicTo(x - 55, y + 30, x - 32, y + 44, x - 22, y + 44)
      ..lineTo(x + 22, y + 44)
      ..cubicTo(x + 32, y + 44, x + 55, y + 30, x + 58, y)
      ..close();
    _c.drawPath(
      side,
      _shade(Rect.fromLTWH(x - 58, y, 116, 44), const [
        Color(0xFFF0684A),
        Color(0xFFA02B1B),
      ]),
    );
    // 그릇 무늬
    _c.save();
    _c.clipPath(side);
    for (var i = -3; i <= 3; i++) {
      final c = Offset(x + i * 17, y + 24 - i.abs() * 1.6);
      for (final r in [6.0, 3.4]) {
        _c.drawCircle(c, r, _line(const Color(0x88FFE3B0), 1));
      }
    }
    _c.restore();
    _oval(x, y, 58, 16.5, _fill(const Color(0xFFFFEBCB)));
    final soup = Rect.fromCenter(
      center: Offset(x, y + .8),
      width: 107,
      height: 27,
    );
    _c.drawOval(
      soup,
      _shade(soup, const [Color(0xFF8A431B), Color(0xFFD98A45)]),
    );
    _c.save();
    _c.clipPath(Path()..addOval(soup));
    for (var i = 0; i < 9; i++) {
      final py = y - 7 + i * 2.4;
      final path = Path()..moveTo(x - 42, py);
      for (var j = 0; j < 7; j++) {
        path.relativeQuadraticBezierTo(6, (i + j).isEven ? -3.4 : 3.4, 12, 0);
      }
      _c.drawPath(path, _line(i.isEven ? _noodle : _noodleDark, 1.9));
    }
    for (var i = 0; i < 9; i++) {
      _oval(
        x - 44 + i * 11,
        y + 9 + math.sin(i * 2.0) * 2.5,
        2.3,
        1,
        _line(const Color(0x99FFD79A), .6),
      );
    }
    _c.restore();
    // 김
    for (final (dx, tilt) in [(27.0, .12), (37.0, .24)]) {
      _c.save();
      _c.translate(x + dx, y + 1);
      _c.rotate(tilt);
      const nori = Rect.fromLTWH(-8, -27, 16, 29);
      _round(
        nori,
        1,
        _shade(nori, const [Color(0xFF2E4A3A), Color(0xFF14231C)]),
      );
      _c.restore();
    }
    final done = Chashu()..sides.setAll(0, [4, 4]);
    _meat(x - 26, y - 3, done, 1.5);
    _meat(x - 13, y + 3, done, 1.5);
    // 계란
    for (final (dx, dy) in [(12.0, -4.0), (24.0, 4.0)]) {
      _oval(x + dx, y + dy + 1, 9, 6.2, _fill(const Color(0xFFD9B58C)));
      _oval(x + dx, y + dy, 9, 6, _fill(const Color(0xFFFFFAF0)));
      _oval(x + dx, y + dy, 5, 3.5, _fill(const Color(0xFFF59A2C)));
      _oval(x + dx - 1.4, y + dy - 1, 1.5, .9, _fill(const Color(0xAAFFE0A0)));
    }
    for (var i = 0; i < 15; i++) {
      _ring(x - 7 + (i * 7 % 19), y + 5 + (i * 5 % 7), i, 1.15);
    }
    // 젓가락
    for (final d in [0.0, 5.0]) {
      _c.drawLine(
        Offset(x - 66, y - 15 + d),
        Offset(x - 22, y - 3 + d * .4),
        _line(const Color(0xFF7A3B22), 2.3),
      );
    }
  }

  void _gearIcon(Gear g, Offset at, bool bright) {
    _c.drawCircle(
      at,
      9.3,
      _fill(bright ? const Color(0xFF3A2219) : const Color(0xFF221B29)),
    );
    _c.save();
    _c.translate(at.dx, at.dy);
    switch (g) {
      case Gear.pot:
        _c.scale(.5);
        _vessel(0, 12, -6, 7);
        _oval(0, -6, 11, 2.8, _fill(const Color(0xFF8CC6D0)));
        _steam(0, -9, .9);
      case Gear.warmBowl:
        _c.scale(.5);
        _c.drawArc(
          const Rect.fromLTWH(-13, -15, 26, 28),
          0,
          math.pi,
          true,
          _fill(_red),
        );
        _oval(0, -1, 13, 3, _fill(_paper));
        _oval(0, -.8, 11, 2, _fill(const Color(0xFFC9793A)));
        _steam(0, -4, 1);
      case Gear.timer:
        final glass = Path()
          ..moveTo(-4, -6)
          ..lineTo(4, -6)
          ..lineTo(.7, 0)
          ..lineTo(4, 6)
          ..lineTo(-4, 6)
          ..lineTo(-.7, 0)
          ..close();
        _c.drawPath(glass, _fill(const Color(0xFFDDF2F8)));
        _c.drawPath(
          Path()
            ..moveTo(-3, 5.6)
            ..lineTo(3, 5.6)
            ..lineTo(0, 1.6)
            ..close(),
          _fill(_gold),
        );
        for (final y in [-6.5, 6.5]) {
          _c.drawLine(
            Offset(-5, y),
            Offset(5, y),
            _line(const Color(0xFFC98D55), 1.8),
          );
        }
      case Gear.lantern:
        _glow(Offset.zero, 12, const Color(0x99FFA040));
        _oval(0, 0, 5, 5.6, _fill(const Color(0xFFF2693A)));
        _oval(0, 0, 2, 5.6, _line(const Color(0x88801C10), .5));
        for (final y in [-5.8, 5.8]) {
          _round(
            Rect.fromCenter(center: Offset(0, y), width: 5, height: 1.6),
            .6,
            _fill(_ink),
          );
        }
      case Gear.ladle:
        _c.drawLine(
          const Offset(0, 1),
          const Offset(5, -7),
          _line(const Color(0xFFC9CED9), 1.5),
        );
        _c.drawArc(
          const Rect.fromLTWH(-6, -3, 9, 9),
          0,
          math.pi,
          true,
          _fill(const Color(0xFFC9CED9)),
        );
        _oval(-1.5, 1.5, 4.5, 1.2, _fill(const Color(0xFFF2DDB4)));
      case Gear.menu:
        _round(const Rect.fromLTWH(-5.5, -6.5, 11, 13), 1, _fill(_paper));
        for (final y in [-3.6, -.6, 2.4]) {
          _c.drawLine(
            Offset(-3.5, y),
            Offset(3.5, y),
            _line(const Color(0xFF8A3F16), 1),
          );
        }
        _coin(const Offset(4, 5), 3);
      case Gear.grill:
        _round(const Rect.fromLTWH(-7, -4, 14, 9), 1.5, _fill(_ink));
        _glow(Offset.zero, 9, const Color(0xAAFF6020));
        for (var i = -2; i <= 2; i++) {
          _c.drawLine(
            Offset(i * 2.8, -3),
            Offset(i * 2.8, 4),
            _line(const Color(0xFF9A94A0), .9),
          );
        }
      case Gear.sign:
        _round(const Rect.fromLTWH(-4, -7, 8, 14), 1.4, _fill(_red));
        _round(
          const Rect.fromLTWH(-3.2, -6.2, 6.4, 12.4),
          1,
          _line(const Color(0xFFFFE3B0), .6),
        );
        _star(const Offset(0, -2.6), 2.4, _gold);
        _star(const Offset(0, 3), 2.4, _gold);
      case Gear.cat:
        _oval(0, 1, 5.6, 5, _fill(const Color(0xFFFFF6E8)));
        for (final s in [-1, 1]) {
          _c.drawPath(
            Path()
              ..moveTo(s * 5.2, 0)
              ..lineTo(s * 5, -6)
              ..lineTo(s * 1.2, -3.2)
              ..close(),
            _fill(s < 0 ? const Color(0xFFE59A4C) : const Color(0xFFFFF6E8)),
          );
          _c.drawCircle(Offset(s * 2.3, .6), .7, _fill(_ink));
        }
        _oval(0, 2.4, .7, .5, _fill(_red));
      case Gear.charm:
        _round(
          const Rect.fromLTWH(-4, -4.5, 8, 11),
          1.2,
          _fill(const Color(0xFFF0562E)),
        );
        _c.drawLine(
          const Offset(0, -4.5),
          const Offset(0, -8),
          _line(_gold, 1),
        );
        _star(const Offset(0, 1), 3.2, _gold);
      case Gear.chair:
        final p = _line(const Color(0xFFC98D55), 1.5);
        for (final s in [-1.0, 1.0]) {
          _c.drawLine(Offset(s * 3, -1), Offset(s * 4.6, 6), p);
        }
        _c.drawLine(const Offset(-3.8, 3), const Offset(3.8, 3), p);
        _round(const Rect.fromLTWH(-5.6, -4.4, 11.2, 3.8), 1.8, _fill(_red));
    }
    _c.restore();
  }

  void _confetti() {
    const colors = [_gold, _red, _green, Color(0xFF7FC4E8), _paper];
    for (var i = 0; i < 70; i++) {
      final k = (fx.t * (.13 + i % 5 * .025) + i * .0731) % 1;
      _c.save();
      _c.translate((i * 47 % 320) + math.sin(fx.t * 1.5 + i) * 8, k * 200 - 10);
      _c.rotate(fx.t * (2 + i % 3) + i);
      _c.drawRect(
        Rect.fromCenter(
          center: Offset.zero,
          width: 4.2,
          height: 2.4 * math.cos(fx.t * 4 + i).abs() + .4,
        ),
        _fill(colors[i % 5]),
      );
      _c.restore();
    }
  }

  void _rain() {
    final p = _line(const Color(0x448FB6D8), .7);
    for (var i = 0; i < 90; i++) {
      final k = (fx.t * (1.3 + i % 4 * .2) + i * .173) % 1;
      final x = i * 53 % 340 - k * 14;
      _c.drawLine(Offset(x, k * 200 - 12), Offset(x - 1, k * 200), p);
    }
  }
}
