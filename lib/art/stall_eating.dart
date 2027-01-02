part of 'stall_painter.dart';

/// 먹는 순간의 몸과 젓가락, 그릇. 모두 0에서 1 사이로 천천히 바뀐다.
class _Bite {
  _Bite(Customer c) {
    final t = c.ate;
    final tasty = c.receipt!.faults.isEmpty;
    final bolting = c.kind == Kind.rude;
    serve = _ease(t / .4);

    // 맛있으면 네 입 먹고 국물까지, 별로면 두 입 먹고 만다.
    final bites = bolting ? 5 : (tasty ? 4 : 2);
    final each = bolting ? .95 : (tasty ? 1.35 : 1.7);
    final at = (t - .45) / each;
    final done = at.clamp(0.0, bites.toDouble());
    left = 1 - done / bites * (tasty ? .92 : .45);
    final after = t - .45 - bites * each;

    if (at >= 0 && at < bites) {
      final u = at % 1;
      // 그릇으로 내렸다가, 집어 올리고, 후루룩, 오물오물
      raise = _ease((u - .16) / .24) * (1 - _ease((u - .84) / .16));
      lean = _ease((u - .2) / .22) * (1 - _ease((u - .72) / .14));
      slurp = _ease((u - .42) / .32);
      held = u > .14 && u < .76;
      sucking = u > .42 && u < .74;
      chew = u < .74 ? 0 : math.sin((u - .74) / .26 * math.pi);
      // 첫 입 전이 아니면 앞 입을 마저 씹는다.
      if (at > 1 && u < .14) chew = .6 * (1 - u / .14);
    } else if (after >= 0) {
      raise = 0;
      if (tasty && !bolting) {
        drink = _ease(after / .35) * (1 - _ease((after - 1.2) / .3));
        glad = _ease((after - 1.45) / .2);
        left = .08 * (1 - _ease((after - .3) / .8));
      } else if (!tasty) {
        // 고개를 젓는다.
        refuse = _ease(after / .3) * (1 - _ease((after - 2.6) / .4));
      }
      if (bolting) peek = math.sin(after * 4) * _ease(after / .3);
    }
  }

  double serve = 1, left = 1, raise = 0, lean = 0, slurp = 0, chew = 0;
  double drink = 0, glad = 0, refuse = 0, peek = 0;
  bool held = false, sucking = false;

  static double _ease(double k) {
    final x = k.clamp(0.0, 1.0);
    return x * x * (3 - 2 * x);
  }
}

/// 손님이 먹는 모습. 그림은 고치지 않고 몸을 기울이고 늘이기만 한다.
extension _Eating on StallPainter {
  static const _floor = 111.4;
  static const _skin = Color(0xFFFFEDE2);

  /// 그림 안에서 입이 있는 곳.
  static Offset _mouthOf(Guest g) => g.cut
      ? Offset(
          (g.mouthX - g.centre) * _Guests._cutScale,
          _Guests._cutFloor - (g.floor - g.mouthY) * _Guests._cutScale,
        )
      : Offset(g.mouthX, g.mouthY);

  /// 몸을 움직이는 정도: 옆으로, 아래로, 기울기, 세로 늘이기.
  (double, double, double, double) _bodyOf(Customer c, _Bite b) {
    final t = c.ate;
    final shake = math.sin(t * 11) * b.refuse;
    final munch = math.sin(t * 24) * .014 * b.chew;
    // 얼굴이 낮은 손님은 먹을 때 허리를 펴고 올라와 앉는다.
    final sit = _Guests._of(c).cut ? b.serve * 8 : 0.0;
    final suck = b.sucking ? math.sin(t * 34) * .35 : 0.0;
    return (
      shake * 1.6 + b.peek * 3 + suck,
      b.lean * 1.8 - sit + b.peek.abs() * .6 + shake.abs() * .4,
      shake * .02 + b.peek * .03 - b.drink * .012,
      1 -
          b.lean * .045 +
          munch +
          b.drink * .03 +
          b.glad * .035 * math.sin(t * 13).abs(),
    );
  }

  /// [_floor]를 붙박아 두고 몸을 움직인다.
  void _moveBody((double, double, double, double) m) {
    _c.translate(m.$1, _floor + m.$2 + m.$3.abs() * 34);
    _c.rotate(m.$3);
    _c.scale(2 - m.$4, m.$4);
    _c.translate(0, -_floor);
  }

  static Offset _moved(Offset p, (double, double, double, double) m) {
    final x = p.dx * (2 - m.$4), y = (p.dy - _floor) * m.$4;
    final cos = math.cos(m.$3), sin = math.sin(m.$3);
    return Offset(
      m.$1 + x * cos - y * sin,
      _floor + m.$2 + m.$3.abs() * 34 + x * sin + y * cos,
    );
  }

  /// 조리대 위에 놓인 그릇과 젓가락. 조리대보다 나중에 그린다.
  void _meal(Customer c, double x) {
    if (c.receipt == null) return;
    final b = _Bite(c), guest = _Guests._of(c);
    final rest = _mouthOf(guest);
    final mouth = _moved(rest, _bodyOf(c, b));
    final k = guest.cut ? .84 : 1.0;
    final gone = c.kind == Kind.rude ? 1.0 : StallPainter._presence(c);
    final fade = c.ate < 1 ? 1.0 : gone;

    // 그릇은 조리대에 내려앉고, 마실 때는 입으로 올라간다.
    final table = Offset(
      rest.dx,
      (guest.cut ? 102.2 : 100.6) - (1 - b.serve) * 9,
    );
    final bowl = Offset.lerp(table, mouth + Offset(0, 1.2 * k), b.drink)!;

    _c.save();
    _c.translate(x, 0);
    if (fade < 1) {
      _c.saveLayer(
        const Rect.fromLTRB(-46, 60, 46, 122),
        Paint()..color = Color.fromRGBO(0, 0, 0, fade),
      );
    }
    if (b.drink < .5) {
      _oval(
        table.dx,
        table.dy + 13 * k,
        10 * k,
        1.6,
        _fill(const Color(0x55201008)),
      );
    }

    // 젓가락 끝은 그릇 속과 입 앞을 오간다.
    final dip = bowl + Offset(1.5 * k, .6);
    final up = Offset(mouth.dx + 1.2, math.min(mouth.dy + 2.6, bowl.dy - 1));
    final tip = Offset.lerp(dip, up, b.raise)!;

    _bowlInside(c, bowl, k, b);
    if (b.held) _strands(c, mouth, tip, bowl, k, b);
    _bowlFront(bowl, k);
    if (b.drink > .05) {
      for (final s in const [-1.0, 1.0]) {
        _mitt(bowl + Offset(s * 12.4 * k, 5.4 * k), 3.5 * k);
      }
    } else {
      _mitt(bowl + Offset(-12.2 * k, 6 * k), 3.5 * k);
      _sticks(tip, k);
    }
    if (b.drink < .3 && b.left > .1) _steam(bowl.dx, bowl.dy - 1, .8 * k, 2);
    _mealMarks(c, mouth, b);
    if (fade < 1) _c.restore();
    _c.restore();
  }

  void _bowlInside(Customer c, Offset at, double k, _Bite b) {
    final empty = b.drink >= .6;
    final step = empty ? 0 : (b.left * 10).round();
    final o = c.order;
    _c.save();
    _c.translate(at.dx, at.dy);
    // 마실 때는 그릇이 입 쪽으로 기울어 속이 안 보인다.
    _c.scale(k, k * (1 - b.drink * .75));
    _insideSprite(o, step, empty);
    _c.restore();
  }

  /// 남은 양마다 한 번씩만 그린다.
  void _bowlInsideRaw(Order o, double left, bool empty) {
    final rim = Rect.fromCenter(center: Offset.zero, width: 28, height: 6.2);
    _c.save();
    _c.drawOval(rim, _fill(const Color(0xFFFFEBCB)));
    final inner = rim.deflate(1.1);
    _c.drawOval(inner, _fill(const Color(0xFF8E2A1C)));
    if (!empty) {
      _c.clipPath(Path()..addOval(inner));
      // 먹을수록 국물이 낮아지며 좁아진다.
      final low = (1 - left) * 2.2, w = 11.8 - (1 - left) * 3.4;
      _oval(
        0,
        .3 + low,
        w,
        3.1 * .78,
        _fill(StallPainter._soupColors(o.soup).first),
      );
      final heap = (w - 2.6) * (.35 + .65 * left);
      for (var i = -2; i <= 2; i++) {
        _c.drawArc(
          Rect.fromCenter(
            center: Offset(i * heap * .3, low + .1),
            width: heap * .8,
            height: 2.6,
          ),
          math.pi,
          math.pi,
          false,
          _line(i.isEven ? _noodle : _noodleDark, .9),
        );
      }
      if (left > .3) {
        if (o.egg) {
          _oval(7, low - .2, 2.6, 1.5, _fill(const Color(0xFFFFFBF2)));
          _oval(7, low - .2, 1.3, .8, _fill(const Color(0xFFF7A22E)));
        }
        if (o.chashu) {
          _oval(-7.2, low, 3, 1.5, _fill(const Color(0xFFB86A42)));
          _oval(-7.2, low, 1.6, .7, _line(const Color(0xFFF6D2AE), .6));
        }
      }
      if (o.scallion && left > .15) {
        _ring(-3.4, low - .3, 1, .6);
        _ring(2.6, low + .5, 0, .6);
      }
    }
    _c.restore();
  }

  void _bowlFront(Offset at, double k) {
    _c.save();
    _c.translate(at.dx, at.dy);
    _c.scale(k);
    _sprite('bowlFront', const Rect.fromLTRB(-16, -2, 16, 16), _bowlFrontRaw);
    _c.restore();
  }

  void _bowlFrontRaw() {
    _c.save();
    _c.translate(0, -99);
    // 앞쪽 테두리 아래만 덮어 면이 그릇 속에서 나오게 한다.
    final side = Path()
      ..moveTo(-14, 99)
      ..cubicTo(-13, 107, -7, 111, -5.5, 111)
      ..lineTo(-5, 112.6)
      ..lineTo(5, 112.6)
      ..lineTo(5.5, 111)
      ..cubicTo(7, 111, 13, 107, 14, 99)
      ..quadraticBezierTo(0, 105.2, -14, 99)
      ..close();
    _solid(side, const Color(0xFFD14A33));
    _c.save();
    _c.clipPath(side);
    for (var i = -2; i <= 2; i++) {
      _c.drawCircle(
        Offset(i * 5.6, 106.2 - i.abs() * .7),
        1.9,
        _line(const Color(0x99FFE3B0), .7),
      );
    }
    _c.restore();
    _c.drawPath(side, _line(_Guests._navy, 1));
    _c.restore();
  }

  /// 집어 올린 면. 후루룩 하면 꼬리가 입으로 빨려 올라간다.
  void _strands(
    Customer c,
    Offset mouth,
    Offset tip,
    Offset bowl,
    double k,
    _Bite b,
  ) {
    final t = c.ate;
    final tail = ui.lerpDouble(bowl.dy + 1, mouth.dy + 1, b.slurp)!;
    final top = b.slurp > 0 ? mouth.dy : tip.dy - .6;
    if (b.sucking) {
      _oval(mouth.dx, mouth.dy + .2, 1.9, 1.4, _fill(const Color(0xFF8E2438)));
    }
    if (tail - top < .8) return;
    // 구워 둔 면 한 다발을 길이에 맞춰 늘이고, 빨려 들 때 찰랑이게 기울인다.
    final x0 = b.slurp > 0 ? mouth.dx : tip.dx - 1.2 * k;
    final swing = b.sucking ? math.sin(t * 26) * .22 : math.sin(t * 6) * .03;
    _c.save();
    _c.translate(x0, top);
    _c.rotate(swing);
    _c.scale(k, (tail - top) / 12);
    _strandsSprite();
    _c.restore();
  }

  void _strandsSprite() =>
      _sprite('strands', const Rect.fromLTRB(-4, -.5, 4, 12.5), _strandsRaw);

  void _strandsRaw() {
    for (var i = 0; i < 6; i++) {
      final x = (i - 2.5) * .55, wave = i.isEven ? .55 : -.55;
      _c.drawPath(
        Path()
          ..moveTo(x * .6, 0)
          ..cubicTo(x + wave, 3.5, x * 1.2 - wave, 7.5, x * 1.5, 12),
        _line(i.isEven ? _noodle : _noodleDark, 1.05),
      );
    }
  }

  void _sticks(Offset tip, double k) {
    _c.save();
    _c.translate(tip.dx, tip.dy);
    _c.scale(k);
    _sprite('sticks', const Rect.fromLTRB(-4, -11, 21, 3), _sticksRaw);
    _c.restore();
  }

  void _sticksRaw() {
    const hand = Offset(13.5, -5.4);
    for (final d in const [-.9, .9]) {
      final a = Offset(-2.2, d * .5), z = hand + Offset(6, -2.6 + d);
      _c.drawLine(a, z, _line(_Guests._navy, 1.9));
      _c.drawLine(a, z, _line(const Color(0xFF9A5530), 1.05));
    }
    _mittRaw(hand, 3.4);
  }

  void _mitt(Offset at, double r) {
    _c.save();
    _c.translate(at.dx, at.dy);
    _c.scale(r / 3.5);
    _sprite(
      'mitt',
      const Rect.fromLTRB(-5, -4.5, 5, 4.5),
      () => _mittRaw(Offset.zero, 3.5),
    );
    _c.restore();
  }

  void _mittRaw(Offset at, double r) {
    final p = Path()
      ..addOval(Rect.fromCenter(center: at, width: r * 2.1, height: r * 1.8));
    _c.drawPath(p, _fill(_skin));
    _c.drawPath(p, _line(_Guests._navy, .95));
    for (final d in const [-.45, .2]) {
      _c.drawLine(
        at + Offset(-r * .75, r * d),
        at + Offset(-r * .1, r * (d + .05)),
        _line(const Color(0xFFC99A90), .55),
      );
    }
  }

  void _cry(String s, Color color) {
    _sprite('word:$s', const Rect.fromLTRB(-17, -2, 17, 13), () {
      for (final (dx, dy) in const [
        (-.7, 0.0),
        (.7, 0.0),
        (0.0, -.7),
        (0.0, .7),
        (.6, .9),
      ]) {
        _text(s, dx, dy, size: 8, color: _Guests._navy, align: .5);
      }
      _text(s, 0, 0, size: 8, color: color, align: .5);
    });
  }

  void _mealMarks(Customer c, Offset mouth, _Bite b) {
    void word(String s, Offset at, Color color, double turn) {
      _c.save();
      _c.translate(at.dx, at.dy);
      _c.rotate(turn);
      _cry(s, color);
      _c.restore();
    }

    if (b.sucking) {
      word(
        '후루룩',
        mouth + Offset(-23, -6 + math.sin(c.ate * 30) * .5),
        _paper,
        -.2,
      );
    }
    if (b.drink > .6) {
      word('꿀꺽', mouth + const Offset(23, -12), _paper, .15);
    }
    if (b.refuse > .5) {
      word('음…', mouth + const Offset(22, -15), _paper, .1);
    }
    if (b.glad > 0) {
      word('캬~', mouth + Offset(23, -15 - b.glad * 3), _gold, .12);
      for (final (dx, r) in const [(-22.0, 2.6), (17.0, 2.0)]) {
        _c.save();
        _c.translate(mouth.dx + dx, mouth.dy - 14 - b.glad * 7);
        _c.scale(r / 2.6);
        _mealHeart();
        _c.restore();
      }
    }
  }

  /// 처음 먹는 순간 한꺼번에 굽느라 끊기지 않게, 한 프레임에 하나씩 준비한다.
  void _warmMeal() {
    final jobs = <(Object, void Function())>[
      ('bowlFront', () => _bowlFront(Offset.zero, 1)),
      ('strands', () => _strandsSprite()),
      ('sticks', () => _sticks(Offset.zero, 1)),
      ('mitt', () => _mitt(Offset.zero, 3.5)),
      for (final (word, color) in _cries)
        ('word:$word', () => _cry(word, color)),
    ];
    const gold = Color(0xFFFFDA78), cheer = Color(0xFFFFD27A);
    const at = Offset.zero;
    jobs.addAll([
      ('sparkCoin', () => _sparkCoin(at, 1, 1)),
      ('sparkHeart', () => _sparkHeart(at, 1)),
      (('sparkStar', gold), () => _sparkStar(at, gold, 1)),
      ('mealHeart', () => _mealHeart()),
    ]);
    // 다음에 완벽하게 내면 뜰 말.
    final next = day.combo + 1, size = math.min(26.0, 15.0 + next * 2);
    if (next > 1) {
      jobs.add((
        _Decor._wordKey('$next연속!', size, cheer),
        () => _wordSprite('$next연속!', size, cheer),
      ));
    }
    for (final c in day.seats.nonNulls) {
      if (c.receipt == null) {
        // 금액 글자와, 갓 나온 그릇
        _width('+${won(c.kind.price + c.kind.tip)}', 10.5, _greenText);
        _width('딱 좋아!', 8.5, _ink);
      }
      final left = c.receipt == null ? 10 : (_Bite(c).left * 10).round();
      // 지금 모습과 바로 다음 모습까지 준비한다.
      for (final step in [left, left - 1]) {
        if (step < 0) continue;
        jobs.add((
          _insideKey(c.order, step, false),
          () => _insideSprite(c.order, step, false),
        ));
      }
      if (c.receipt != null && left <= 2) {
        jobs.add((
          _insideKey(c.order, 0, true),
          () => _insideSprite(c.order, 0, true),
        ));
      }
    }
    for (final (key, draw) in jobs) {
      if (StallPainter._baked.containsKey(key)) continue;
      _c.save();
      _c.clipRect(Rect.zero);
      draw();
      _c.restore();
      return;
    }
  }

  static Object _insideKey(Order o, int step, bool empty) =>
      ('bowlInside', step, empty, o.soup, o.scallion, o.egg, o.chashu);

  void _insideSprite(Order o, int step, bool empty) => _sprite(
    _insideKey(o, step, empty),
    const Rect.fromLTRB(-15, -4, 15, 4),
    () => _bowlInsideRaw(o, step / 10, empty),
  );

  void _mealHeart() =>
      _sprite('mealHeart', const Rect.fromLTRB(-7, -6, 7, 6), () {
        _heart(Offset.zero, 3.4, _Guests._navy);
        _heart(Offset.zero, 2.6, const Color(0xFFFF6E86));
      });

  static const _cries = [
    ('후루룩', _paper),
    ('꿀꺽', _paper),
    ('캬~', _gold),
    ('음…', _paper),
  ];
}
