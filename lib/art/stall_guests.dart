part of 'stall_painter.dart';

/// 가닥 하나. 뿌리에서 끝으로 가며, 마지막 둘만큼 가운데가 휜다.
typedef _Lock = (
  double x0,
  double y0,
  double x1,
  double y1,
  double w,
  double bx,
  double by,
);

/// 받은 그림으로 된 손님 찍기.
extension _Guests on StallPainter {
  static const _navy = Color(0xFF1B1530);

  static Guest _of(Customer c) => switch (c.kind) {
    Kind.rude => _rude,
    Kind.grandpa => _elder,
    Kind.drunk => _drunk,
    _ => Guest.all[c.look % Guest.all.length],
  };
  static final _rude = Guest.named('dokkaebi');
  static final _elder = Guest.named('sasin');
  static final _drunk = Guest.named('monghwan');

  void _inked(Path p, Color fill, [double w = 1.25]) {
    _c.drawPath(p, _fill(fill));
    _c.drawPath(p, _line(_navy, w));
  }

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

  /// 손님 한 명. 그림이 아직이면 아무것도 안 그린다.
  void _guest(Guest g, {required bool angry}) {
    if (!Portraits.images.containsKey(g.cut ? 'guests' : g.name)) return;
    // 오려 내고 줄이는 일은 한 번만 하고, 다음부터는 구운 것을 찍는다.
    _sprite(
      ('guest', g.name),
      const Rect.fromLTRB(-56, 42, 56, 121),
      () => _guestRaw(g),
      // 너무 크게 구우면 자리가 모자라 자꾸 다시 굽는다.
      finest: 7,
    );
    if (angry) _puff();
  }

  /// 줄 선 손님을 한 프레임에 한 명씩 미리 구워 앉을 때 끊기지 않게 한다.
  void _warmGuests() {
    for (final c in _waiting) {
      final g = _of(c);
      if (StallPainter._baked.containsKey(('guest', g.name))) continue;
      _c.save();
      _c.clipRect(Rect.zero);
      _guest(g, angry: false);
      _c.restore();
      return;
    }
  }

  void _guestRaw(Guest g) {
    if (g.cut) {
      _cutout(g);
    } else if (Portraits.images[g.name] case final image?) {
      // 잘라낼 때 말풍선 꼬리가 있던 자리를 가운데에 맞추면
      // 게임의 말풍선 꼬리가 그 자리를 덮는다.
      const top = 46.4, bottom = 112.0;
      final scale = (bottom - top) / image.height;
      _photo(
        image,
        Rect.fromLTWH(
          -_tailAt[g.name]! * scale,
          top,
          image.width * scale,
          bottom - top,
        ),
      );
    }
  }

  static const _cutScale = .31, _cutFloor = 111.4;

  /// 그림의 윤곽을 따라 오려 낸다.
  void _cutout(Guest g) {
    final image = Portraits.images['guests'];
    if (image == null) return;
    final path = _shapes.putIfAbsent(g.name, () => guestShape(g.name));
    _c.save();
    _c.translate(0, _cutFloor);
    _c.scale(_cutScale);
    _c.translate(-g.centre, -g.floor);
    _c.drawPath(
      path,
      _line(const Color(0xB8FFF4F0), 5)..strokeJoin = StrokeJoin.round,
    );
    final r = path.getBounds();
    final row = g.floor - 7;
    // 올라와 앉으면 드러나는 아랫도리. 바로 위를 뒤집어 잇는다.
    final fold = Rect.fromLTRB(r.left, row - 34, r.right, row + .5);
    _c.save();
    _c.translate(0, row * 2);
    _c.scale(1, -1);
    _c.clipRect(fold);
    _c.clipPath(path);
    _c.drawImageRect(
      image,
      fold,
      fold,
      Paint()..filterQuality = FilterQuality.medium,
    );
    // 조리대에 가까울수록 그늘진다.
    _c.drawRect(
      fold,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(0, row),
          Offset(0, row - 24),
          const [Color(0x00201038), Color(0xE0201038)],
        ),
    );
    _c.restore();
    _c.clipRect(Rect.fromLTRB(r.left - 4, r.top - 4, r.right + 4, row + .5));
    _c.clipPath(path);
    _c.drawImageRect(
      image,
      r,
      r,
      Paint()
        ..filterQuality = _cutScale * StallPainter._dots > 1
            ? FilterQuality.high
            : FilterQuality.medium,
    );
    _c.restore();
  }

  static final _shapes = <String, Path>{};

  /// 받은 그림을 원본에서 바로 찍는다. 한 번 더 구우면 흐려진다.
  void _photo(ui.Image image, Rect to) => _c.drawImageRect(
    image,
    Offset.zero & Size(image.width.toDouble(), image.height.toDouble()),
    to,
    Paint()
      ..filterQuality = to.width * StallPainter._dots > image.width
          ? FilterQuality.high
          : FilterQuality.medium,
  );

  /// 그림 왼쪽 끝에서 말풍선 꼬리까지의 픽셀 수.
  static const _tailAt = {
    'dreamer': 223.0,
    'starlet': 184.0,
    'prayer': 169.0,
    'grumpy': 148.0,
    'knight': 200.0,
    'sleeper': 174.0,
    'reader': 156.0,
    'sunny': 166.0,
  };

  /// 기다리다 삐쳤을 때의 콧김.
  void _puff() {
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
  }
}
