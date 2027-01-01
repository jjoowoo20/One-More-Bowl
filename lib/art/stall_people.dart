part of 'stall_painter.dart';

/// 따로 구워 두는 손님의 표정.
enum _Look { calm, blink, angry, meh, mehWide, yum, yumWide }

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

    // 아래에서 쑥 올라와 앉고, 다 먹으면 내려간다.
    final rise = running ? 1.0 : StallPainter._presence(c);
    _c.save();
    _c.translate(0, (1 - rise) * 56);
    if (running) _c.translate(0, -math.sin(fx.t * 17).abs() * 7);
    _c.save();
    _c.translate(x, 0);
    final mood = eating
        ? happy
              ? (wide ? _Look.yumWide : _Look.yum)
              : (wide ? _Look.mehWide : _Look.meh)
        : angry
        ? _Look.angry
        : blink
        ? _Look.blink
        : _Look.calm;
    if (!_part(c, mood, Offset(0, sway))) {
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
      _c.translate(x + _Cast.of(c).mouth, 3.5);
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

  static Object _partKey(Customer c, _Look look) {
    final name = _Cast.of(c).portrait;
    return name == null
        ? (look, _Cast.of(c), c.kind == Kind.student)
        : (name, look == _Look.angry);
  }

  static bool _baked(Customer c, _Look look) =>
      StallPainter._baked.containsKey(_partKey(c, look));

  /// 손님을 한 표정으로 찍는다. 이번 프레임에 못 구우면 false.
  bool _part(Customer c, _Look look, Offset at, {bool show = true}) {
    final k = _Cast.of(c), name = k.portrait;
    if (name != null) {
      final image = Portraits.images[name];
      if (image == null) return false;
      // 그림은 표정이 하나라 두 장이면 된다.
      final angry = look == _Look.angry;
      return _spriteSoon(
        (name, angry),
        const Rect.fromLTRB(-46, 38, 46, 118),
        () => _portrait(k, image, angry: angry),
        at: at,
        show: show,
      );
    }
    return _spriteSoon(
      _partKey(c, look),
      const Rect.fromLTRB(-46, 38, 46, 118),
      () => _demon(
        _Cast.of(c),
        student: c.kind == Kind.student,
        eating: look.index >= _Look.meh.index,
        happy: look == _Look.yum || look == _Look.yumWide,
        angry: look == _Look.angry,
        blink: look == _Look.blink,
        wide: look == _Look.mehWide || look == _Look.yumWide,
      ),
      at: at,
      show: show,
    );
  }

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
    _c.drawPath(side, _line(_Demons._navy, 1));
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
    _oval(0, 99, 14, 2.7, _line(_Demons._navy, .9));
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
    _c.drawPath(left, _line(_Demons._navy, 1));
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
    _c.drawPath(right, _line(_Demons._navy, 1));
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
