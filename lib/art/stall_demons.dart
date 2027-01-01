part of 'stall_painter.dart';

/// 머리카락 한 가닥. 뿌리에서 끝으로 가며, [bx], [by]만큼 가운데가 휜다.
typedef _Lock = (
  double x0,
  double y0,
  double x1,
  double y1,
  double w,
  double bx,
  double by,
);

/// 굵은 남색 선과 포즈가 있는 악마 손님들.
/// 얼굴은 턱이 (0, 95), 정수리가 (0, 55)쯤인 칸에 그린다.
extension _Demons on StallPainter {
  static const _navy = Color(0xFF1B1530);
  static const _hornColor = Color(0xFF2E2648);
  static const _blood = Color(0xFFD3304C);
  static const _knuckle = Color(0xFF9A5A5E);

  void _inked(Path p, Color fill, [double w = 1.25]) {
    _c.drawPath(p, _fill(fill));
    _c.drawPath(p, _line(_navy, w));
  }

  /// 점을 이어 살짝 휜 가닥으로 만든다. [bow]는 휘는 정도.
  static Path _spikes(List<(double, double)> dots, [double bow = .1]) {
    final p = Path()..moveTo(dots.first.$1, dots.first.$2);
    for (var i = 1; i < dots.length; i++) {
      final (ax, ay) = dots[i - 1];
      final (bx, by) = dots[i];
      final side = i.isOdd ? bow : -bow;
      p.quadraticBezierTo(
        (ax + bx) / 2 - (by - ay) * side,
        (ay + by) / 2 + (bx - ax) * side,
        bx,
        by,
      );
    }
    return p..close();
  }

  static List<_Lock> _both(List<_Lock> right) => [
    for (final (a, b, c, d, w, x, y) in right) ...[
      (-a, b, -c, d, w, -x, y),
      (a, b, c, d, w, x, y),
    ],
  ];

  /// 가닥의 양옆 선. 끝에서 만난다.
  static Path _strand(_Lock l) {
    final (x0, y0, x1, y1, w, bx, by) = l;
    final dx = x1 - x0, dy = y1 - y0, len = math.sqrt(dx * dx + dy * dy);
    final nx = -dy / len * w / 2, ny = dx / len * w / 2;
    final mx = (x0 + x1) / 2 + bx, my = (y0 + y1) / 2 + by;
    return Path()
      ..moveTo(x0 + nx, y0 + ny)
      ..quadraticBezierTo(mx + nx * .95, my + ny * .95, x1, y1)
      ..quadraticBezierTo(mx - nx * .95, my - ny * .95, x0 - nx, y0 - ny);
  }

  // ---- 머리카락

  static List<_Lock> _backLocks(_Back b) => switch (b) {
    // 바깥으로 물결치는 긴 머리
    _Back.flowing => _both(const [
      (15, 64, 31, 82, 9, -1, 3),
      (14, 70, 35, 100, 12, -4, 3),
      (11, 78, 31, 116, 14, -5, 2),
      (7, 84, 21, 122, 14, -3, 0),
    ]),
    // 한쪽으로 휘날리는 머리
    _Back.flung => const [
      (-14, 66, -36, 80, 11, -2, -6),
      (-13, 72, -33, 92, 12, -5, -3),
      (-12, 78, -34, 117, 15, 3, 2),
      (-7, 84, -22, 122, 14, 2, 0),
      (14, 64, 34, 60, 10, 2, 7),
      (15, 67, 37, 74, 11, 3, -7),
      (12, 78, 31, 116, 14, -3, 2),
      (7, 84, 20, 122, 14, -2, 0),
    ],
    // 곧게 떨어지다 끝만 삐치는 머리
    _Back.long => _both(const [
      (16, 66, 30, 90, 9, -3, 3),
      (14, 72, 31, 107, 13, -2, 4),
      (11, 80, 27, 121, 15, -2, 2),
      (6, 84, 15, 122, 14, 0, 0),
    ]),
    // 어깨에서 뻗치는 단발
    _Back.bob => _both(const [
      (15, 63, 31, 76, 9, -1, 4),
      (15, 70, 33, 90, 12, -3, 4),
      (12, 76, 29, 104, 14, -3, 3),
      (8, 82, 20, 112, 13, -1, 2),
    ]),
    // 양쪽으로 높이 묶은 머리
    _Back.twin => _both(const [
      (19, 62, 36, 78, 10, 5, -5),
      (20, 64, 37, 116, 15, 8, -6),
      (18, 68, 27, 118, 12, 2, 0),
    ]),
    // 한쪽으로 묶어 내린 머리
    _Back.pony => const [
      (-15, 64, -24, 82, 9, 0, 3),
      (-14, 72, -23, 96, 10, -1, 3),
      (14, 60, 38, 82, 13, 5, -7),
      (16, 62, 36, 114, 18, 9, -6),
      (15, 70, 24, 120, 12, 2, 0),
    ],
    _Back.curly => const [],
    _Back.short => _both(const [
      (15, 64, 26, 74, 9, 0, 3),
      (15, 70, 25, 86, 10, -1, 3),
      (12, 76, 19, 96, 10, 0, 2),
    ]),
  };

  static List<_Lock> _bangs(_Fringe f) => switch (f) {
    // 얼굴 위로 어지럽게 흘러내린다.
    _Fringe.messy => const [
      (-12, 66, -17, 101, 8, -3, 0),
      (12, 66, 17, 101, 8, 3, 0),
      (10, 60, 12.6, 82, 8, 2.4, -2),
      (-9, 60, -12.4, 80, 9, -2, -2),
      (5, 58, 8, 78.5, 8, 1.6, -2),
      (-4, 58, -7, 78, 8, -1, -2),
      (1.4, 57.4, 1.6, 84, 7.4, -2.6, -1),
    ],
    // 일자 앞머리는 따로 잘라 그린다.
    _Fringe.blunt => const [
      (-12, 66, -17.4, 106, 8.6, -3, 0),
      (12, 66, 17.4, 106, 8.6, 3, 0),
    ],
    // 가운데로 갈라 양쪽으로 쓸어내린다.
    _Fringe.parted => const [
      (-12, 66, -17, 105, 9, -4, 0),
      (12, 66, 17, 105, 9, 4, 0),
      (-7, 59, -15, 86, 9.6, -3.4, -3),
      (7, 59, 15, 86, 9.6, 3.4, -3),
      (-3, 57.6, -10.6, 78, 8, -2, -3),
      (3, 57.6, 10.6, 78, 8, 2, -3),
      (0, 57, -2.6, 74, 5, 0, 0),
    ],
    // 한쪽으로 넘긴다.
    _Fringe.swept => const [
      (-12, 66, -17.4, 104, 8.6, -3, 0),
      (12, 66, 17, 108, 9, 4, 0),
      (-9, 60, -13.4, 82, 9, -2.6, -2),
      (9, 60, 14.6, 84, 9, 3, -3),
      (-3, 58, -7.4, 79, 9, -2.6, -2),
      (4, 57.6, 9.6, 77.4, 8.4, 2.6, -3),
      (1, 57.4, -1.6, 77.4, 8, -1.6, -1),
    ],
    _Fringe.spiky => const [
      (-12, 66, -17, 98, 8, -3, 0),
      (12, 66, 17, 98, 8, 3, 0),
      (-10, 60, -12.6, 79, 8, -1.4, -1),
      (10, 60, 12.6, 79, 8, 1.4, -1),
      (-5, 58, -7.2, 78, 8, -.6, 0),
      (5, 58, 7.2, 78, 8, .6, 0),
      (0, 57.4, -.4, 79.6, 8, 0, 0),
    ],
    // 뒤로 넘겨 이마가 드러난다.
    _Fringe.slick => const [
      (-12, 66, -16.6, 84, 6.4, -2.4, 0),
      (12, 66, 16.6, 84, 6.4, 2.4, 0),
    ],
  };

  /// 몽글몽글 말린 곱슬머리
  static List<Path> _curls(_Back b) => [
    if (b == _Back.curly)
      for (final (x, y, r) in const [
        (17.0, 66.0, 7.4),
        (22.6, 75.0, 8.0),
        (24.4, 86.0, 8.6),
        (21.0, 97.0, 8.4),
        (13.0, 103.0, 7.0),
      ])
        for (final s in const [-1, 1])
          Path()..addOval(Rect.fromCircle(center: Offset(s * x, y), radius: r)),
  ];

  static Path _cap(_Fringe f) {
    final line = f == _Fringe.slick ? 67.0 : 64.0;
    return Path()
      ..moveTo(-20, 80)
      ..cubicTo(-21.6, 63, -11, 55, 0, 55)
      ..cubicTo(11, 55, 21.6, 63, 20, 80)
      ..quadraticBezierTo(16.6, 76, 15, 70)
      ..quadraticBezierTo(8, line - 3, 0, line)
      ..quadraticBezierTo(-8, line - 3, -15, 70)
      ..quadraticBezierTo(-16.6, 76, -20, 80)
      ..close();
  }

  static Path _bluntCut() => Path()
    ..moveTo(-15.4, 61)
    ..quadraticBezierTo(-16.4, 72, -15, 79.4)
    ..lineTo(-9.4, 77.6)
    ..lineTo(-8.2, 73)
    ..lineTo(-7.4, 77.8)
    ..lineTo(-.6, 78)
    ..lineTo(.8, 72)
    ..lineTo(2, 78)
    ..lineTo(8.4, 77.8)
    ..lineTo(9.6, 74)
    ..lineTo(10.4, 77.6)
    ..lineTo(15, 79.4)
    ..quadraticBezierTo(16.4, 72, 15.4, 61)
    ..close();

  void _tresses(
    Path base,
    List<_Lock> locks,
    Color strand,
    Paint paint, {
    List<Path> more = const [],
  }) {
    final strands = [for (final l in locks) _strand(l)];
    final bold = _line(_navy, 2.5);
    for (final p in [base, ...more, ...strands]) {
      _c.drawPath(p, bold);
    }
    for (final p in [base, ...more]) {
      _c.drawPath(p, paint);
    }
    final thin = _line(strand, .65);
    for (final p in strands) {
      _c.drawPath(p, paint);
      _c.drawPath(p, thin);
    }
  }

  Color _strandOf(_Cast k) => Color.lerp(k.dark, _navy, .45)!;

  Paint _hairPaint(_Cast k, {required bool behind}) {
    final color = behind ? Color.lerp(k.hair, k.dark, .22)! : k.hair;
    return k.tip == null
        ? _fill(color)
        : _dye(color, k.tip!, behind ? 78 : 80, behind ? 114 : 106);
  }

  void _backHair(_Cast k) {
    final base = Path()
      ..addOval(const Rect.fromLTRB(-20.5, 55, 20.5, 98))
      ..addRect(
        const {_Back.short, _Back.bob, _Back.curly, _Back.twin}.contains(k.back)
            ? const Rect.fromLTRB(-12, 84, 12, 96)
            : const Rect.fromLTRB(-16, 84, 16, 121),
      );
    _tresses(
      base,
      _backLocks(k.back),
      _strandOf(k),
      _hairPaint(k, behind: true),
      more: _curls(k.back),
    );
    final swirl = _line(_strandOf(k), .7);
    for (final p in _curls(k.back)) {
      final r = p.getBounds();
      _c.drawArc(r.deflate(2.6), r.center.dx < 0 ? 1.4 : -.6, 3, false, swirl);
    }
    // 목 뒤의 그늘
    _c.save();
    _c.clipPath(base);
    _oval(0, 96, 17, 20, _fill(k.dark.withValues(alpha: .7)));
    _c.restore();
  }

  void _frontHair(_Cast k) {
    final cap = _cap(k.fringe), strand = _strandOf(k);
    _tresses(
      cap,
      _bangs(k.fringe),
      strand,
      _hairPaint(k, behind: false),
      more: [if (k.fringe == _Fringe.blunt) _bluntCut()],
    );
    _c.save();
    _c.clipPath(cap);
    // 가닥 뿌리를 덮고 정수리에서 퍼지는 결
    _c.drawPath(cap, _hairPaint(k, behind: false));
    final thin = _line(strand, .65);
    for (final x in const [-15.0, -8.6, -2.6, 4.6, 10.4, 16.0]) {
      _c.drawPath(
        Path()
          ..moveTo(x * .22, 55)
          ..quadraticBezierTo(x * .8, 58, x, 70),
        thin,
      );
    }
    final light = Color.lerp(k.hair, const Color(0xFFFFFFFF), .45)!;
    for (final (x, y, w, a) in const [
      (-11.4, 62.4, 5.4, -.6),
      (7.4, 60.0, 7.0, .36),
      (14.0, 64.6, 3.0, .8),
    ]) {
      _c.save();
      _c.translate(x, y);
      _c.rotate(a);
      _oval(0, 0, w / 2, .85, _fill(light.withValues(alpha: .8)));
      _c.restore();
    }
    _c.restore();
    if (k.fringe == _Fringe.blunt) {
      for (final (x, y0, y1) in const [
        (-11.6, 66.0, 76.0),
        (-4.0, 64.0, 76.6),
        (5.0, 64.0, 76.6),
        (12.0, 66.0, 76.0),
      ]) {
        _c.drawLine(Offset(x * .92, y0), Offset(x, y1), thin);
      }
    }
  }

  // ---- 뿔과 꼬리

  static Path _bull(int s, [double k = 1]) {
    double x(double v) => s * (13 + (v - 13) * k);
    double y(double v) => 64 + (v - 64) * k;
    return Path()
      ..moveTo(x(8), y(61))
      ..cubicTo(x(14.6), y(57), x(15.4), y(50), x(12.4), y(41))
      ..cubicTo(x(23), y(44), x(29), y(55), x(25), y(64))
      ..quadraticBezierTo(x(22.6), y(70), x(18), y(71.6))
      ..close();
  }

  static List<Path> _hornsOf(_Cast k) => switch (k.horns) {
    _Horns.none => const [],
    _Horns.bull => [_bull(-1), _bull(1)],
    _Horns.small => [_bull(-1, .62), _bull(1, .62)],
    _Horns.stub => [
      // 닳아서 뭉툭해진 뿔
      for (final s in const [-1, 1])
        Path()
          ..moveTo(s * 8, 62)
          ..lineTo(s * 12.6, 53.6)
          ..quadraticBezierTo(s * 17, 50.6, s * 20, 54.6)
          ..lineTo(s * 19, 70)
          ..close(),
    ],
    _Horns.broken => [
      _bull(1),
      _spikes(const [
        (-8.0, 61.0),
        (-13.0, 55.6),
        (-16.4, 57.0),
        (-18.8, 52.4),
        (-21.0, 56.6), //
        (-25.0, 55.6), (-24.6, 65.0), (-18.0, 71.6),
      ], .03),
    ],
    _Horns.flame => [
      for (final s in const [-1.0, 1.0])
        _spikes([
          for (final (x, y) in const [
            (6.6, 61.0),
            (9.0, 51.0),
            (11.6, 55.0),
            (14.6, 44.0),
            (17.6, 53.6), //
            (24.0, 48.0), (22.6, 59.0), (17.0, 67.6),
          ])
            (s * x, y),
        ], .04),
    ],
  };

  void _drawHorns(_Cast k) {
    for (final p in _hornsOf(k)) {
      if (k.horns == _Horns.flame) {
        _c.drawPath(
          p,
          _dye(const Color(0xFFF2604A), const Color(0xFF3A1830), 46, 66),
        );
        _c.drawPath(p, _line(_navy, 1.25));
        continue;
      }
      _inked(p, _hornColor);
      _c.save();
      _c.clipPath(p);
      final b = p.getBounds(), s = b.center.dx < 0 ? -1 : 1;
      _c.drawPath(
        Path()
          ..moveTo(b.center.dx + s * 1.5, b.top + 4)
          ..quadraticBezierTo(
            b.center.dx + s * 6.4,
            b.center.dy,
            b.center.dx + s * 3,
            b.bottom - 5,
          ),
        _line(const Color(0xFF574B78), 1.5),
      );
      _c.restore();
    }
  }

  void _tail(int s) {
    _c.save();
    _c.scale(s.toDouble(), 1);
    _c.drawPath(
      Path()
        ..moveTo(26, 119)
        ..cubicTo(38, 117, 40, 108, 36.4, 101),
      _line(_navy, 2.8),
    );
    _inked(
      Path()
        ..moveTo(34.4, 91.4)
        ..lineTo(40.4, 100)
        ..lineTo(36.6, 99.6)
        ..lineTo(33, 103)
        ..close(),
      _hornColor,
      1,
    );
    _c.restore();
  }

  // ---- 얼굴

  static Path _demonFace() => Path()
    ..moveTo(-16.4, 74)
    ..cubicTo(-18.2, 85, -15.8, 91.4, -8.4, 94.2)
    ..quadraticBezierTo(0, 96.6, 8.4, 94.2)
    ..cubicTo(15.8, 91.4, 18.2, 85, 16.4, 74)
    ..cubicTo(13, 60, -13, 60, -16.4, 74)
    ..close();

  void _demonEye(
    int s,
    _Cast k, {
    required bool closed,
    required bool happy,
    required bool angry,
  }) {
    _c.save();
    _c.translate(s * 8.5, 83);
    _c.scale(s.toDouble(), 1);
    if (closed) {
      final up = happy ? 1.0 : -1.0;
      _c.drawPath(
        Path()
          ..moveTo(-4.4, 1.2 * up)
          ..quadraticBezierTo(0, -3.4 * up, 4.8, 1.2 * up),
        _line(_navy, 1.7),
      );
      if (up < 0) {
        _c.drawLine(
          const Offset(3.6, .2),
          const Offset(5.6, 1.2),
          _line(_navy, .9),
        );
      }
      _c.restore();
      return;
    }
    final round = !angry && k.gaze != _Gaze.lidded;
    final iris = k.iris;
    Color toward(double t) => Color.lerp(iris, const Color(0xFF2A0828), t)!;
    final lid = k.lid + (angry ? .6 : 0);
    final slant = k.slant - (angry ? .6 : 0);
    final top = -2.6 + lid, inner = top - slant * .6, outer = top + slant * .6;
    final eye = round
        ? (Path()
            ..moveTo(-4.6, .4)
            ..cubicTo(-4.6, -6, 4.6, -6.4, 4.9, 0)
            ..cubicTo(5, 3.6, 3, 5.4, .2, 5.4)
            ..cubicTo(-3, 5.4, -4.6, 3.6, -4.6, .4)
            ..close())
        : (Path()
            ..moveTo(-4.7, inner)
            ..lineTo(5, outer)
            ..cubicTo(5.1, 2.6, 3.2, 4.9, .2, 4.9)
            ..cubicTo(-3.1, 4.9, -4.7, 2.6, -4.7, inner)
            ..close());
    _c.drawPath(eye, _fill(const Color(0xFFFFFFFF)));
    _c.save();
    _c.clipPath(eye);
    final ball = Rect.fromCenter(
      center: Offset(-.1, round ? .5 : .8),
      width: round ? 7.6 : 7,
      height: round ? 9.6 : 7.6,
    );
    _c.drawOval(ball, _fill(iris));
    _c.drawArc(ball, math.pi, math.pi, true, _fill(toward(.38)));
    _c.drawOval(ball, _line(toward(.62), .7));
    if (round) {
      _oval(-.1, .8, 1.3, round ? 2.1 : 1.7, _fill(toward(.8)));
    } else {
      _oval(-.1, 1, .7, 1.9, _fill(toward(.8)));
    }
    _oval(-.1, 3.3, 1.9, .85, _fill(const Color(0x99FFFFFF)));
    if (!round) {
      // 윗눈꺼풀 그늘
      _c.drawLine(
        Offset(-5, inner + 1),
        Offset(5.2, outer + 1),
        _line(const Color(0x44301040), 1.4),
      );
    }
    _c.restore();
    _c.drawCircle(
      Offset(-.1 - 1.5 * s, round ? -1.3 : math.max(-.3, top + 1.9)),
      round ? 1.25 : .75,
      _fill(const Color(0xFFFFFFFF)),
    );
    _c.drawPath(
      Path()
        ..moveTo(.6, 5.3)
        ..quadraticBezierTo(3.6, 4.8, 4.7, 1.8),
      _line(_navy.withValues(alpha: .55), .6),
    );
    if (round) {
      // 둥글게 말려 올라간 속눈썹
      _c.drawPath(
        Path()
          ..moveTo(-4.8, .2)
          ..cubicTo(-4.6, -5.8, 4.2, -6.2, 5, -.8)
          ..lineTo(6.8, -2.4)
          ..cubicTo(4.6, -8, -4.6, -7.4, -4.8, .2)
          ..close(),
        _fill(_navy),
      );
    } else {
      // 일자로 굵은 윗선과 눈꼬리
      _c.drawPath(
        Path()
          ..moveTo(-5.1, inner - .5)
          ..lineTo(5, outer - .8)
          ..lineTo(7, outer - .3)
          ..lineTo(6, outer + 1.4)
          ..lineTo(5, outer + .9)
          ..lineTo(-5, inner + .7)
          ..close(),
        _fill(_navy),
      );
    }
    _c.restore();
  }

  void _features(
    _Cast k, {
    required bool eating,
    required bool happy,
    required bool angry,
    required bool blink,
    required bool wide,
  }) {
    if (k.flushed) {
      _oval(0, 86, 12, 3.4, _fill(const Color(0x66FF6E6E)));
    }
    for (final s in [-1, 1]) {
      _oval(
        s * 12.2,
        89,
        3,
        1.5,
        _fill(k.flushed ? const Color(0xAAFF6470) : const Color(0x66FF8C98)),
      );
      for (final x in [-.9, .7]) {
        _c.drawLine(
          Offset(s * 12.2 + x + .3, 88.3),
          Offset(s * 12.2 + x - .3, 89.7),
          _line(const Color(0x99E0506A), .5),
        );
      }
      _demonEye(
        s,
        k,
        closed: eating || blink,
        happy: eating && happy,
        angry: angry,
      );
      final lean = angry ? -1.3 : k.slant;
      _c.drawLine(
        Offset(s * 5.2, 77 - lean * .9),
        Offset(s * 10.8, 76.8 + lean * .9),
        k.gear == _Gear.beard
            ? _line(k.dark, 2.6)
            : _line(_navy.withValues(alpha: .7), .75),
      );
      if (k.gear == _Gear.beard) {
        _c.drawLine(
          Offset(s * 5.2, 77 - lean * .9),
          Offset(s * 10.8, 76.8 + lean * .9),
          _line(k.hair, 1.7),
        );
      }
    }
    _mouth(k, eating: eating, angry: angry, wide: wide);
  }

  void _mouth(
    _Cast k, {
    required bool eating,
    required bool angry,
    required bool wide,
  }) {
    const inside = Color(0xFFC22C46), tongue = Color(0xFFF58A94);
    final ink = _line(_navy, .95);
    if (eating) {
      final h = wide ? 1.9 : 1.1;
      _oval(0, 90.6, 1.9, h, _fill(inside));
      _oval(0, 90.6, 1.9, h, ink);
      return;
    }
    switch (angry ? _Lips.pout : k.lips) {
      case _Lips.pout:
        _c.drawPath(
          Path()
            ..moveTo(-1.5, angry ? 91.6 : 91)
            ..quadraticBezierTo(0, angry ? 89.6 : 90, 1.5, angry ? 91.6 : 91),
          ink,
        );
      case _Lips.smirk:
        _c.drawPath(
          Path()
            ..moveTo(-2.8, 90.2)
            ..quadraticBezierTo(-.8, 91.8, 0, 90.4)
            ..quadraticBezierTo(1.4, 92, 3.6, 89.2),
          ink,
        );
      case _Lips.wobble:
        _c.drawPath(
          Path()
            ..moveTo(-3.4, 90.6)
            ..quadraticBezierTo(-2.2, 89, -1, 90.6)
            ..quadraticBezierTo(.2, 92, 1.4, 90.6)
            ..quadraticBezierTo(2.4, 89.2, 3.4, 90.4),
          ink,
        );
      case _Lips.tongue:
        final lick = Path()
          ..moveTo(-1, 90.6)
          ..lineTo(1.8, 90.4)
          ..quadraticBezierTo(2.2, 93.6, .5, 93.6)
          ..quadraticBezierTo(-1, 93.4, -1, 90.6)
          ..close();
        _c.drawPath(lick, _fill(tongue));
        _c.drawPath(lick, _line(_navy, .7));
        _c.drawPath(
          Path()
            ..moveTo(-3, 89.8)
            ..quadraticBezierTo(-1, 91.8, 0, 90.2)
            ..quadraticBezierTo(1.4, 91.8, 3.4, 89.4),
          ink,
        );
      case _Lips.laugh:
        // 고양이처럼 벌린 입과 송곳니
        final p = Path()
          ..moveTo(-4.8, 87.8)
          ..quadraticBezierTo(-2.2, 89.6, 0, 88.2)
          ..quadraticBezierTo(2.4, 89.4, 5.2, 87.2)
          ..quadraticBezierTo(4.6, 93.6, .4, 93.8)
          ..quadraticBezierTo(-4, 93.6, -4.8, 87.8)
          ..close();
        _c.drawPath(p, _fill(inside));
        _c.save();
        _c.clipPath(p);
        _oval(.5, 93.4, 2.8, 1.9, _fill(tongue));
        for (final (x, y) in const [(-2.9, 88.3), (3.1, 88.0)]) {
          _c.drawPath(
            Path()
              ..moveTo(x - 1, y)
              ..lineTo(x + 1, y)
              ..lineTo(x, y + 2)
              ..close(),
            _fill(const Color(0xFFFFFFFF)),
          );
        }
        _c.restore();
        _c.drawPath(p, ink);
    }
  }

  // ---- 몸과 포즈

  void _suitUp(_Cast k) {
    if (k.gear == _Gear.coat) {
      // 어깨에 걸친 코트
      _inked(
        Path()
          ..moveTo(-25, 120)
          ..quadraticBezierTo(-25, 103, -13, 98.6)
          ..lineTo(13, 98.6)
          ..quadraticBezierTo(25, 103, 25, 120)
          ..close(),
        const Color(0xFF7E1F36),
      );
      for (final s in [-1, 1]) {
        _c.drawLine(
          Offset(s * 15, 101.4),
          Offset(s * 21.4, 105.6),
          _line(_gold, 1.5),
        );
      }
    }
    _inked(
      Path()
        ..moveTo(-18, 120)
        ..cubicTo(-18, 105, -14, 99.6, -6, 97)
        ..lineTo(6, 97)
        ..cubicTo(14, 99.6, 18, 105, 18, 120)
        ..close(),
      k.suit,
    );
    switch (k.outfit) {
      case _Outfit.suit:
        _jacket(k);
      case _Outfit.dress:
        _dress(k);
      case _Outfit.robe:
        _robe(k);
      case _Outfit.cape:
        _cape(k);
      case _Outfit.knit:
        _sweater(k);
      case _Outfit.hoodie:
        _hood(k);
    }
  }

  void _jacket(_Cast k) {
    _inked(
      Path()
        ..moveTo(-5.8, 95.6)
        ..lineTo(0, 112)
        ..lineTo(5.8, 95.6)
        ..close(),
      k.shirt,
      1,
    );
    for (final s in [-1, 1]) {
      _inked(
        Path()
          ..moveTo(s * 5.4, 94.6)
          ..lineTo(0, 98.4)
          ..lineTo(s * 4, 101.4)
          ..lineTo(s * 7.2, 97)
          ..close(),
        Color.lerp(k.shirt, const Color(0xFFFFFFFF), .14)!,
        .9,
      );
    }
    if (k.gear != _Gear.headband) {
      _inked(
        Path()
          ..moveTo(-1.7, 98.6)
          ..lineTo(1.7, 98.6)
          ..lineTo(1.1, 101)
          ..lineTo(2.5, 108)
          ..lineTo(0, 111)
          ..lineTo(-2.5, 108)
          ..lineTo(-1.1, 101)
          ..close(),
        k.tie,
        .9,
      );
    }
    final edge = Color.lerp(k.suit, const Color(0xFFB9A8E8), .32)!;
    for (final s in [-1, 1]) {
      _c.drawPath(
        Path()
          ..moveTo(s * 7.2, 97.6)
          ..lineTo(s * 9.8, 102.6)
          ..lineTo(s * 7.6, 103.6)
          ..lineTo(0, 116),
        _line(edge, .9),
      );
    }
  }

  /// 목까지 올라온 원피스와 큰 리본.
  void _dress(_Cast k) {
    _inked(
      Path()
        ..moveTo(-7, 94.6)
        ..lineTo(7, 94.6)
        ..lineTo(8.6, 100)
        ..quadraticBezierTo(0, 103.6, -8.6, 100)
        ..close(),
      k.shirt,
      1,
    );
    for (final s in const [-1, 1]) {
      _inked(
        Path()
          ..moveTo(0, 102)
          ..quadraticBezierTo(s * 4, 97.6, s * 8.4, 98.8)
          ..quadraticBezierTo(s * 7, 102.6, s * 8.2, 106.4)
          ..quadraticBezierTo(s * 4, 106.4, 0, 102)
          ..close(),
        k.shirt,
        1,
      );
    }
    _c.drawCircle(const Offset(0, 102.2), 2.2, _fill(_navy));
    _c.drawCircle(const Offset(0, 102.2), 1.3, _fill(_gold));
  }

  /// 금빛 띠를 두른 긴 옷.
  void _robe(_Cast k) {
    _inked(
      Path()
        ..moveTo(-3.6, 98)
        ..lineTo(3.6, 98)
        ..lineTo(3.6, 121)
        ..lineTo(-3.6, 121)
        ..close(),
      k.tie,
      .9,
    );
    for (final s in const [-1, 1]) {
      _inked(
        Path()
          ..moveTo(0, 101)
          ..lineTo(s * 6, 94.6)
          ..quadraticBezierTo(s * 14, 97, s * 15.6, 103.6)
          ..quadraticBezierTo(s * 7, 106.4, 0, 101)
          ..close(),
        k.shirt,
        1,
      );
      _c.drawPath(
        Path()
          ..moveTo(s * 13.8, 102.8)
          ..quadraticBezierTo(s * 7, 104.6, s * 1.4, 100.6),
        _line(k.tie, 1),
      );
    }
  }

  void _cape(_Cast k) {
    final cape = Path()
      ..moveTo(-7, 95)
      ..lineTo(7, 95)
      ..quadraticBezierTo(20, 98, 22.6, 113)
      ..quadraticBezierTo(11, 117, 0, 108)
      ..quadraticBezierTo(-11, 117, -22.6, 113)
      ..quadraticBezierTo(-20, 98, -7, 95)
      ..close();
    _inked(cape, k.shirt, 1.15);
    _c.drawPath(
      Path()
        ..moveTo(-21, 111.4)
        ..quadraticBezierTo(-11, 114.6, 0, 105.8)
        ..quadraticBezierTo(11, 114.6, 21, 111.4),
      _line(k.tie, 1.3),
    );
    for (final s in const [-1, 1]) {
      _inked(
        Path()
          ..moveTo(0, 99)
          ..lineTo(s * 6.6, 94.4)
          ..lineTo(s * 9.6, 99)
          ..lineTo(s * 3, 103)
          ..close(),
        k.suit,
        .9,
      );
    }
    _c.drawCircle(const Offset(0, 101), 2.6, _fill(_navy));
    _c.drawCircle(const Offset(0, 101), 1.7, _fill(k.tie));
  }

  void _sweater(_Cast k) {
    for (final x in const [-12.0, -7.6, 7.6, 12.0]) {
      _c.drawLine(Offset(x, 103), Offset(x * 1.06, 120), _line(k.shirt, 1.1));
    }
    _inked(
      Path()..addRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(-8.4, 93.6, 16.8, 7.6),
          const Radius.circular(3.4),
        ),
      ),
      k.suit,
      1.1,
    );
    for (var x = -6.0; x <= 6; x += 3) {
      _c.drawLine(Offset(x, 96), Offset(x, 100.4), _line(k.shirt, .9));
    }
  }

  void _hood(_Cast k) {
    _inked(
      Path()
        ..moveTo(-15, 101)
        ..cubicTo(-14, 92, -6, 94, 0, 97)
        ..cubicTo(6, 94, 14, 92, 15, 101)
        ..cubicTo(10, 106, 4, 105, 0, 103)
        ..cubicTo(-4, 105, -10, 106, -15, 101)
        ..close(),
      Color.lerp(k.suit, const Color(0xFFFFFFFF), .18)!,
      1.1,
    );
    for (final s in const [-1, 1]) {
      _c.drawLine(
        Offset(s * 4, 103.6),
        Offset(s * 4.6, 110),
        _line(_navy, 2.2),
      );
      _c.drawLine(
        Offset(s * 4, 103.6),
        Offset(s * 4.6, 110),
        _line(k.tie, 1.1),
      );
    }
  }

  void _sleeve(List<(double, double)> arm, double w, Color suit) {
    final p = Path()..moveTo(arm.first.$1, arm.first.$2);
    for (final (x, y) in arm.skip(1)) {
      p.lineTo(x, y);
    }
    _c.drawPath(p, _line(_navy, w + 2.4));
    _c.drawPath(p, _line(suit, w));
  }

  void _cuff(double x, double y, double turn, double w, Color shirt) {
    _c.save();
    _c.translate(x, y);
    _c.rotate(turn);
    final r = Rect.fromCenter(center: Offset.zero, width: w, height: 2.8);
    _round(r.inflate(.9), 1.4, _fill(_navy));
    _round(r, 1, _fill(shirt));
    _c.restore();
  }

  /// 주먹. [s]는 손가락이 보이는 쪽.
  void _fist(double x, double y, int s, _Cast k) {
    _inked(
      Path()..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(x, y), width: 7, height: 7.6),
          const Radius.circular(3),
        ),
      ),
      k.skin,
      1.15,
    );
    for (final d in const [-1.8, .1, 2.0]) {
      _c.drawLine(
        Offset(x + s * .4, y + d),
        Offset(x + s * 3, y + d),
        _line(_knuckle, .7),
      );
    }
  }

  /// 볼을 받친 손. [s]의 부호가 어느 쪽 손인지 정한다.
  void _palm(double s, _Cast k) {
    _sleeve([(s * 16.0, 118), (s * 15.0, 105)], 7, k.suit);
    _cuff(s * 14.8, 103, s * -.1, 8, k.shirt);
    final palm = Path()
      ..moveTo(s * 11.2, 101.4)
      ..quadraticBezierTo(s * 8.2, 97.6, s * 9.4, 94.2)
      ..quadraticBezierTo(s * 12, 95.2, s * 13.6, 92.6)
      ..quadraticBezierTo(s * 15.6, 88.4, s * 17.4, 86.4)
      ..quadraticBezierTo(s * 19.4, 86.2, s * 18.9, 88.8)
      ..quadraticBezierTo(s * 21, 89, s * 20.2, 91.6)
      ..quadraticBezierTo(s * 21.4, 93, s * 19.8, 95)
      ..quadraticBezierTo(s * 19.4, 99.6, s * 17.8, 101.4)
      ..close();
    _inked(palm, k.skin, 1.15);
    for (final (x0, y0, x1, y1) in [
      (18.9, 88.8, 16.8, 91.4),
      (20.2, 91.6, 17.4, 93.8),
    ]) {
      _c.drawLine(
        Offset(s * x0, y0),
        Offset(s * x1, y1),
        _line(const Color(0xFF9A5A5E), .7),
      );
    }
  }

  /// 머리카락 뒤로 넘긴 팔. 머리보다 먼저 그린다.
  void _raisedArms(_Cast k) {
    for (final s in const [-1.0, 1.0]) {
      final arm = [(s * 14, 109.0), (s * 31, 95.0), (s * 24, 79.0)];
      _c.drawPath(
        Path()
          ..moveTo(arm[0].$1, arm[0].$2)
          ..lineTo(arm[1].$1, arm[1].$2)
          ..lineTo(arm[2].$1, arm[2].$2),
        _line(const Color(0xB8FFF4F0), 11.4),
      );
      _sleeve(arm, 7.4, Color.lerp(k.suit, const Color(0xFF6A5E96), .35)!);
      _cuff(s * 23.4, 78, s * -.4, 8, k.shirt);
    }
  }

  void _hold(_Cast k) {
    switch (k.pose) {
      case _Pose.stretch:
        break;
      case _Pose.fist:
        // 주먹으로 볼을 받친다.
        _sleeve(const [(17, 118), (18, 107)], 7, k.suit);
        _cuff(17.8, 103.4, .05, 8, k.shirt);
        _fist(16.6, 97.4, -1, k);
      case _Pose.cheek:
        _palm(-1.12, k);
        _sleeve(const [(17, 112), (4, 110)], 6.4, k.suit);
      case _Pose.chin:
        _palm(-1.12, k);
        _palm(1.12, k);
      case _Pose.mug:
        // 입가로 가져간 머그컵
        _sleeve(const [(-17, 117), (-15, 108), (-10.4, 103)], 6.6, k.suit);
        _cuff(-9.8, 102.2, .75, 7.4, k.shirt);
        final cup = Path()
          ..moveTo(-5.4, 92)
          ..lineTo(6.6, 92)
          ..lineTo(6, 103)
          ..quadraticBezierTo(.6, 104.4, -4.8, 103)
          ..close();
        _inked(cup, const Color(0xFFFFFBF2), 1.2);
        _oval(.6, 92.2, 6, 1.5, _fill(const Color(0xFF6A3A2A)));
        _oval(.6, 92.2, 6, 1.5, _line(_navy, 1));
        // 컵에 그린 라멘 그릇
        _c.drawArc(
          const Rect.fromLTWH(-2.6, 94.6, 6.6, 6.4),
          0,
          math.pi,
          true,
          _fill(_blood),
        );
        for (final x in [-.9, .7, 2.3]) {
          _c.drawLine(Offset(x, 97.2), Offset(x, 95.4), _line(_blood, .6));
        }
        final fist = Path()
          ..addRRect(
            RRect.fromRectAndRadius(
              const Rect.fromLTWH(-11.4, 94.4, 7, 8),
              const Radius.circular(3),
            ),
          );
        _inked(fist, k.skin, 1.15);
        for (final y in [96.6, 98.6, 100.5]) {
          _c.drawLine(
            Offset(-7.6, y),
            Offset(-4.8, y),
            _line(const Color(0xFF9A5A5E), .7),
          );
        }
      case _Pose.crossed:
        // 팔짱
        _sleeve(const [(16, 108.6), (-7.5, 107.4)], 5.8, k.suit);
        _sleeve(const [(-16, 109.4), (8, 105)], 5.8, k.suit);
        _cuff(9.4, 104.8, 1.4, 6.6, k.shirt);
        final hand = Path()
          ..addRRect(
            RRect.fromRectAndRadius(
              const Rect.fromLTWH(10.4, 101.6, 6, 5.8),
              const Radius.circular(2.6),
            ),
          );
        _inked(hand, k.skin, 1.1);
        for (final y in [103.5, 105.3]) {
          _c.drawLine(
            Offset(13.4, y),
            Offset(16, y),
            _line(const Color(0xFF9A5A5E), .7),
          );
        }
      case _Pose.glass:
        // 찰랑이는 포도 주스
        _sleeve(const [(17, 118), (25, 108)], 6.6, k.suit);
        _cuff(25, 104.6, .1, 7.4, k.shirt);
        _c.drawLine(
          const Offset(25, 93),
          const Offset(25, 102),
          _line(_navy, 2.2),
        );
        final glass = Path()
          ..moveTo(19.6, 80)
          ..lineTo(30.4, 80)
          ..cubicTo(31.6, 90, 28, 94, 25, 94)
          ..cubicTo(22, 94, 18.4, 90, 19.6, 80)
          ..close();
        _c.drawPath(glass, _fill(const Color(0xE6FFF6F8)));
        _c.save();
        _c.clipPath(glass);
        _c.drawRect(
          const Rect.fromLTRB(17, 86, 33, 95),
          _fill(const Color(0xFFB3213F)),
        );
        _oval(25, 86, 6, 1, _fill(const Color(0xFFE0506A)));
        _c.drawLine(
          const Offset(21.6, 82),
          const Offset(21.6, 89),
          _line(const Color(0xCCFFFFFF), 1),
        );
        _c.restore();
        _c.drawPath(glass, _line(_navy, 1.15));
        _fist(25, 99.4, -1, k);
      case _Pose.book:
        _sleeve(const [(-17, 118), (-8, 108)], 6.6, k.suit);
        _sleeve(const [(17, 118), (20, 109)], 6.6, k.suit);
        for (final s in const [-1, 1]) {
          final page = Path()
            ..moveTo(7, 99.4)
            ..quadraticBezierTo(7 + s * 6, 95, 7 + s * 13, 97)
            ..lineTo(7 + s * 12.4, 112)
            ..quadraticBezierTo(7 + s * 6, 110.6, 7, 113.6)
            ..close();
          _inked(page.shift(const Offset(0, -1)), const Color(0xFFFFF8EC), 1);
          _inked(page, const Color(0xFF3A2A4E), 1.15);
        }
        _star(const Offset(13.6, 103.6), 3, _gold);
        _fist(-4.4, 104, 1, k);
      case _Pose.tea:
        // 두 손으로 감싼 찻잔
        for (final s in const [-1.0, 1.0]) {
          _sleeve([(s * 17, 117), (s * 11, 109)], 6.6, k.suit);
        }
        _inked(
          Path()
            ..moveTo(-5.4, 98.6)
            ..lineTo(5.4, 98.6)
            ..lineTo(4.6, 112)
            ..lineTo(-4.6, 112)
            ..close(),
          const Color(0xFF6E9A84),
          1.15,
        );
        _oval(0, 98.8, 5.4, 1.4, _fill(const Color(0xFFC9D88A)));
        _oval(0, 98.8, 5.4, 1.4, _line(_navy, 1));
        _fist(-7, 104.6, 1, k);
        _fist(7, 104.6, -1, k);
      case _Pose.bottle:
        _sleeve(const [(17, 118), (25, 108)], 6.6, k.suit);
        _cuff(25, 105.4, .1, 7.4, k.shirt);
        _inked(
          Path()
            ..moveTo(22.8, 80)
            ..lineTo(27.2, 80)
            ..lineTo(27.2, 86)
            ..quadraticBezierTo(31.4, 89, 31, 94)
            ..lineTo(30, 107)
            ..lineTo(20, 107)
            ..lineTo(19, 94)
            ..quadraticBezierTo(18.6, 89, 22.8, 86)
            ..close(),
          const Color(0xFFF3EFE6),
          1.15,
        );
        _c.drawRect(const Rect.fromLTRB(20, 89.4, 30, 94.4), _fill(_blood));
        _fist(25, 99.8, -1, k);
    }
  }

  // ---- 장신구

  /// 얼굴과 앞머리 위에 얹는 것.
  void _adorn(_Cast k) {
    switch (k.gear) {
      case _Gear.none || _Gear.coat:
        break;
      case _Gear.clip:
        for (final (a, b) in const [
          (Offset(7.6, 65.6), Offset(13, 71.6)),
          (Offset(13.2, 65.4), Offset(8, 72)),
        ]) {
          _c.drawLine(a, b, _line(_navy, 2.6));
          _c.drawLine(a, b, _line(const Color(0xFF6E6296), 1));
        }
      case _Gear.star:
        _star(const Offset(-11.6, 69), 5, _navy);
        _star(const Offset(-11.6, 69), 3.6, _gold);
      case _Gear.heart:
        _heart(const Offset(11.4, 68.6), 3.6, _navy);
        _heart(const Offset(11.4, 68.5), 2.6, const Color(0xFFF2557F));
      case _Gear.ribbon:
        for (final s in const [-1, 1]) {
          // 검은 리본 안쪽은 붉다.
          _inked(
            Path()
              ..moveTo(-20, 76)
              ..lineTo(-20 + s * 3.4, 90)
              ..lineTo(-20 + s * 7.6, 86.6)
              ..close(),
            _blood,
            1,
          );
          final wing = Path()
            ..moveTo(-20, 74.6)
            ..quadraticBezierTo(-20 + s * 5, 67, -20 + s * 9.6, 68)
            ..quadraticBezierTo(-20 + s * 8, 74, -20 + s * 9, 80.6)
            ..quadraticBezierTo(-20 + s * 4, 80, -20, 74.6)
            ..close();
          _inked(wing, _hornColor, 1.15);
          _c.drawLine(
            Offset(-20 + s * 2.6, 74.4),
            Offset(-20 + s * 7.4, 72.8),
            _line(_blood, 1.5),
          );
        }
        _c.drawCircle(const Offset(-20, 74.8), 2.3, _fill(_navy));
        _c.drawCircle(const Offset(-20, 74.8), 1.4, _fill(_blood));
      case _Gear.halo:
        _c.save();
        _c.translate(0, 54.6);
        _c.rotate(-.1);
        _oval(0, 0, 11.4, 3.1, _line(_navy, 3.4));
        _oval(0, 0, 11.4, 3.1, _line(const Color(0xFFF07C98), 1.5));
        _c.restore();
      case _Gear.hat:
        _inked(
          Path()
            ..moveTo(-12, 64)
            ..quadraticBezierTo(0, 60, 12, 64)
            ..lineTo(14, 48)
            ..lineTo(0, 42)
            ..lineTo(-14, 48)
            ..close(),
          _hornColor,
        );
        _c.drawPath(
          Path()
            ..moveTo(-12, 62)
            ..quadraticBezierTo(0, 58, 12, 62),
          _line(const Color(0xFFF3EFF8), 1.3),
        );
        // 라멘 그릇 문장
        _c.drawArc(
          const Rect.fromLTWH(-4, 51.6, 8, 7.6),
          0,
          math.pi,
          true,
          _fill(const Color(0xFFF3EFF8)),
        );
      case _Gear.beard:
        _tresses(
          Path()
            ..moveTo(-14, 90)
            ..quadraticBezierTo(0, 94.4, 14, 90)
            ..quadraticBezierTo(11, 99, 0, 101)
            ..quadraticBezierTo(-11, 99, -14, 90)
            ..close(),
          const [
            (-9, 93, -11, 105, 8, -1, 0),
            (9, 93, 11, 105, 8, 1, 0),
            (-4, 94, -4.6, 109, 9, 0, 0),
            (4, 94, 4.6, 109, 9, 0, 0),
          ],
          _strandOf(k),
          _fill(k.hair),
        );
        for (final s in const [-1, 1]) {
          _inked(
            Path()
              ..moveTo(0, 88.6)
              ..quadraticBezierTo(s * 5, 87.4, s * 9.6, 92.6)
              ..quadraticBezierTo(s * 4, 93.4, 0, 90.8)
              ..close(),
            k.hair,
            .9,
          );
        }
      case _Gear.shades:
        for (final s in const [-1, 1]) {
          final lens = Path()
            ..moveTo(s * 2.6, 68.4)
            ..lineTo(s * 14, 67)
            ..quadraticBezierTo(s * 13.6, 74.6, s * 8, 74.8)
            ..quadraticBezierTo(s * 3.4, 74.4, s * 2.6, 68.4)
            ..close();
          _inked(lens, const Color(0xFF8E2242), 1.3);
          _c.drawLine(
            Offset(s * 8 - 2, 72.4),
            Offset(s * 8 + 1, 69.4),
            _line(const Color(0xCCFFB0C0), 1.1),
          );
        }
        _c.drawLine(
          const Offset(-3, 69),
          const Offset(3, 69),
          _line(_navy, 1.5),
        );
      case _Gear.headband:
        final band = Path()
          ..moveTo(-19, 69)
          ..quadraticBezierTo(0, 62.4, 19, 69);
        _c.drawPath(band, _line(_navy, 5));
        _c.drawPath(band, _line(k.tie, 2.9));
        for (final (x, y) in const [(-27.0, 82.0), (-23.0, 88.0)]) {
          _inked(
            Path()
              ..moveTo(-18, 68)
              ..lineTo(x - 2, y)
              ..lineTo(x + 2.4, y + 1.4)
              ..lineTo(-16.6, 71)
              ..close(),
            k.tie,
            1,
          );
        }
    }
  }

  void _headphones() {
    final band = Path()
      ..moveTo(-20.4, 78)
      ..cubicTo(-22, 50, 22, 50, 20.4, 78);
    _c.drawPath(band, _line(_navy, 4));
    _c.drawPath(band, _line(const Color(0xFFF2B33C), 1.9));
    for (final s in const [-1, 1]) {
      _inked(
        Path()..addRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset(s * 20.6, 81), width: 7, height: 11),
            const Radius.circular(3),
          ),
        ),
        const Color(0xFFF2B33C),
        1.2,
      );
    }
  }

  /// 타락 천사의 검은 깃과 흰 깃.
  void _wings() {
    for (final s in const [-1.0, 1.0]) {
      for (final (x, y, w, color) in const [
        (38.0, 66.0, 8.0, _hornColor),
        (37.0, 74.0, 8.0, Color(0xFFFFFFFF)),
        (32.0, 80.0, 7.0, Color(0xFFFFFFFF)),
      ]) {
        final p = _strand((s * 18, 74, s * x, y, w, s * 1, 3))..close();
        _inked(p, color, 1.1);
      }
    }
  }

  void _marks(_Cast k, {required bool angry}) {
    if (angry) {
      final puff = Path();
      for (final (x, y, q) in const [
        (30.0, 85.0, 2.2),
        (33.2, 83.6, 2.5),
        (33.6, 86.8, 2.0),
      ]) {
        puff.addOval(Rect.fromCircle(center: Offset(x, y), radius: q));
      }
      _c.drawPath(puff, _line(_navy, 2));
      _c.drawPath(puff, _fill(const Color(0xFFFFFFFF)));
      return;
    }
    switch (k.mark) {
      case _Mark.none:
        break;
      case _Mark.scribble:
        final p = Path()
          ..moveTo(-38, 71)
          ..cubicTo(-37, 65, -31, 66, -33, 70)
          ..cubicTo(-35, 73, -39, 70, -35, 68)
          ..cubicTo(-31, 67, -31, 73, -35, 73)
          ..cubicTo(-37, 74, -33, 77, -29.6, 75.6);
        _c.drawPath(p, _line(const Color(0xCCFFF4F0), 2.6));
        _c.drawPath(p, _line(_navy, 1));
      case _Mark.rays:
        for (final (x, y, a) in const [
          (-27.0, 61.0, 1.0),
          (-32.0, 65.6, .7),
          (-35.0, 72.0, .35),
        ]) {
          _c.save();
          _c.translate(x, y);
          _c.rotate(a);
          _inked(
            Path()
              ..moveTo(-3.2, -1.6)
              ..lineTo(2.6, -.7)
              ..lineTo(2.6, .9)
              ..lineTo(-3.2, 1.9)
              ..close(),
            const Color(0xFFFFF7EA),
            .9,
          );
          _c.restore();
        }
      case _Mark.twinkle:
        _star(const Offset(35, 70), 5.6, _navy);
        _star(const Offset(35, 70), 4, const Color(0xFFFFF7EA));
      case _Mark.hearts:
        for (final (x, y, r) in const [
          (-34.0, 69.0, 3.6),
          (-37.0, 77.4, 2.3),
        ]) {
          _heart(Offset(x, y), r + 1, _navy);
          _heart(Offset(x, y), r, const Color(0xFFEE4468));
        }
    }
  }

  /// 받은 그림을 그대로 찍는다. 잘라낼 때 말풍선 꼬리가 있던 자리를
  /// 가운데에 맞추면 게임의 말풍선 꼬리가 그 자리를 덮는다.
  void _portrait(_Cast k, ui.Image image, {required bool angry}) {
    const top = 46.4, bottom = 110.6;
    final scale = (bottom - top) / image.height;
    final left = -_tailAt[k.portrait]! * scale;
    _c.drawImageRect(
      image,
      Offset.zero & Size(image.width.toDouble(), image.height.toDouble()),
      Rect.fromLTWH(left, top, image.width * scale, bottom - top),
      Paint()..filterQuality = FilterQuality.medium,
    );
    if (angry) _marks(k, angry: true);
  }

  /// 그림 왼쪽 끝에서 말풍선 꼬리까지의 픽셀 수.
  static const _tailAt = {
    'valkyrie': 184.0,
    'cupid': 173.0,
    'archangel': 163.0,
    'knight': 155.0,
    'saint': 151.0,
    'bishop': 168.0,
    'guardian': 175.0,
  };

  /// 손님 한 명을 통째로 그린다. 먹을 때는 그릇을 드니 포즈를 푼다.
  void _demon(
    _Cast k, {
    bool student = false,
    bool eating = false,
    bool happy = false,
    bool angry = false,
    bool blink = false,
    bool wide = false,
  }) {
    // 머리는 크고 옆으로 넓게. 사람에 따라 고개를 갸웃한다.
    void head() {
      _c.translate(0, 95);
      _c.scale(1.13 * k.size, 1.05 * k.size);
      if (!eating) _c.rotate(k.tilt);
      _c.translate(0, -95);
    }

    // 어두운 밤거리에서 떠 보이게 하는 흰 테두리
    _c.save();
    head();
    final glow = _line(const Color(0xB8FFF4F0), 4.2);
    for (final l in _backLocks(k.back)) {
      _c.drawPath(_strand(l), glow);
    }
    for (final p in [_cap(k.fringe), ..._curls(k.back), ..._hornsOf(k)]) {
      _c.drawPath(p, glow);
    }
    _c.restore();

    if (k.tail != 0) _tail(k.tail);
    _c.save();
    head();
    if (k.gear == _Gear.halo) _wings();
    _backHair(k);
    _c.restore();
    _suitUp(k);
    if (k.pose == _Pose.stretch && !eating) _raisedArms(k);

    _c.save();
    head();
    final face = _demonFace();
    _inked(face, k.skin);
    _c.save();
    _c.clipPath(face);
    final shade = _fill(const Color(0x30C0507A));
    for (final l in _bangs(k.fringe)) {
      _c.drawPath(_strand(l).shift(const Offset(0, 1.6)), shade);
    }
    if (k.fringe == _Fringe.blunt) {
      _c.drawPath(_bluntCut().shift(const Offset(0, 1.6)), shade);
    }
    _c.restore();
    _features(
      k,
      eating: eating,
      happy: happy,
      angry: angry,
      blink: blink,
      wide: wide,
    );
    _drawHorns(k);
    _frontHair(k);
    _adorn(k);
    if (k.back == _Back.twin) {
      for (final s in const [-1, 1]) {
        _c.drawCircle(Offset(s * 19.4, 64), 3.4, _fill(_navy));
        _c.drawCircle(Offset(s * 19.4, 64), 2.3, _fill(k.tie));
      }
    }
    if (student) _headphones();
    _c.restore();
    if (!eating) {
      _hold(k);
      _marks(k, angry: angry);
    }
  }

  // ---- 보스와 같이 쓰는 것

  /// 위에서 아래로 물드는 색.
  Paint _dye(Color root, Color tip, double from, double to) => Paint()
    ..shader = ui.Gradient.linear(Offset(0, from), Offset(0, to), [root, tip]);

  /// 눈동자가 꽉 찬 동그란 눈. 원점이 눈 한가운데다.
  void _softEye(
    int s, {
    required Color iris,
    required Color glow,
    required Color skin,
    bool slit = false,
    double size = 1,
    double tilt = 0,
    double lid = 0,
    bool closed = false,
    bool sad = false,
  }) {
    const lash = Color(0xFF54342F);
    _c.save();
    _c.scale(s.toDouble(), 1);
    _c.rotate(tilt);
    if (closed) {
      final up = sad ? -1.0 : 1.0;
      _c.drawPath(
        Path()
          ..moveTo(-3.3, .9 * up)
          ..quadraticBezierTo(0, -2.9 * up, 3.5, 1.1 * up),
        _line(lash, 1.25),
      );
      if (!sad) {
        _c.drawLine(
          const Offset(3.3, .9),
          const Offset(4.4, 1),
          _line(lash, .8),
        );
      }
      _c.restore();
      return;
    }
    final h = 3.75 * size;
    const w = 3.35;
    final eye = Path()
      ..moveTo(-w, .4)
      ..cubicTo(-w, -h * 1.18, w, -h * 1.22, w, .2)
      ..cubicTo(w, h * .86, 1.9, h, 0, h)
      ..cubicTo(-1.9, h, -w, h * .86, -w, .4)
      ..close();
    _c.drawPath(eye, _fill(const Color(0xFFFFFBF6)));
    _c.save();
    _c.clipPath(eye);
    final ball = Rect.fromCenter(
      center: const Offset(.1, .1),
      width: 6.1,
      height: h * 2.1,
    );
    _c.drawOval(
      ball,
      _shade(ball, [
        _People._deep(iris, .12),
        Color.lerp(iris, glow, .6)!,
        glow,
      ]),
    );
    _c.drawOval(ball, _line(_People._deep(iris, .3).withValues(alpha: .8), .5));
    final pupil = _fill(_People._deep(iris, .58));
    if (slit) {
      _oval(.1, .1, .8, h * .5, pupil);
    } else {
      _oval(.1, 0, 1.45, h * .42, pupil);
    }
    // 아래쪽에 고인 밝은 빛과 위쪽의 옅은 그늘
    _oval(.1, h * .7, 2, h * .2, _fill(const Color(0x77FFFFFF)));
    _c.drawRect(
      Rect.fromLTRB(-5, -7, 5, -h * .58 + lid),
      _fill(const Color(0x33553040)),
    );
    if (lid > 0) {
      _c.drawRect(Rect.fromLTRB(-5, -7, 5, -h + lid), _fill(skin));
    }
    _c.restore();
    final top = -h + lid;
    _c.drawCircle(
      Offset(.1 - 1.25 * s, math.max(-h * .38, top + 1.3)),
      1.15,
      _fill(const Color(0xFFFFFFFF)),
    );
    _c.drawCircle(
      Offset(.1 + 1.2 * s, h * .42),
      .55,
      _fill(const Color(0xCCFFFFFF)),
    );
    if (lid > 1.2) {
      // 반쯤 감은 눈꺼풀
      _c.drawPath(
        Path()
          ..moveTo(-3.7, top + .5)
          ..quadraticBezierTo(0, top - .5, 4, top + .2),
        _line(lash, 1),
      );
    } else {
      _c.drawPath(
        Path()
          ..moveTo(-3.5, .3)
          ..cubicTo(-3.4, -h * 1.16 + lid, 3.2, -h * 1.24 + lid, 3.6, -.2)
          ..lineTo(4.2, -.9)
          ..cubicTo(3.5, -h * 1.62 + lid, -3.3, -h * 1.5 + lid, -3.5, .3)
          ..close(),
        _fill(lash),
      );
    }
    _c.restore();
  }
}
