import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';

import '../game/balance.dart';
import '../game/campaign.dart';
import '../game/chapters.dart';
import '../game/gear.dart';
import '../game/ramen_day.dart';
import '../game/snack_day.dart';
import '../game/sound.dart';
import 'fx.dart';
import 'guest_outlines.dart';
import 'guests.dart';
import 'layout.dart';
import 'letters.dart';
import 'portraits.dart';

part 'stall_boss.dart';
part 'stall_decor.dart';
part 'stall_eating.dart';
part 'stall_guests.dart';
part 'stall_people.dart';
part 'stall_snack.dart';
part 'stall_world.dart';

enum Held { nothing, rawNoodles, strainer, bowl, meat }

/// 손에 든 것과 손의 위치.
class Hand {
  Held held = Held.nothing;
  Offset at = Offset.zero;

  /// 마우스로 가리키는 중인지. 손가락이면 가리킨 표시를 하지 않는다.
  bool mouse = false;

  /// 도전 모드에서 만든 접시를 들고 있는지.
  bool carrying = false;

  /// 손가락에 가리지 않게 든 것을 조금 위에 그린다.
  Offset get shown => mouse ? at : at - const Offset(0, 15);
}

const _ink = Color(0xFF1A1320);
const _paper = Color(0xFFFFF4E0);
const _gold = Color(0xFFFFD27A);
const _noodle = Color(0xFFF6D583);
const _noodleDark = Color(0xFFD6A24A);
const _green = Color(0xFF6CC067);
const _greenText = Color(0xFF2C7A3C);
const _rose = Color(0xFFD11F45);
const _red = Color(0xFFD1452F);
const _orange = Color(0xFFFF9360);
const _muted = Color(0xFFA79CAB);

Paint _fill(Color c) => Paint()..color = c;

Paint _line(Color c, double w) => Paint()
  ..color = c
  ..style = PaintingStyle.stroke
  ..strokeWidth = w
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round;

Paint _shade(Rect r, List<Color> colors, {bool across = false}) =>
    Paint()
      ..shader = LinearGradient(
        begin: across ? Alignment.centerLeft : Alignment.topCenter,
        end: across ? Alignment.centerRight : Alignment.bottomCenter,
        colors: colors,
      ).createShader(r);

/// 앱과 브라우저 탭에 쓰는 라멘 그릇 로고. tool/make_icons.dart가 쓴다.
/// [back]이 없으면 배경 없이 그릇만, [full]이면 모서리까지 채운다.
void paintLogo(
  Canvas canvas,
  double size, {
  bool back = true,
  bool full = false,
}) {
  final painter = StallPainter(
    Campaign(),
    Hand(),
    Fx(StallSound()),
    ValueNotifier(0),
  ).._c = canvas;
  final all = Offset.zero & Size.square(size);
  if (back) {
    painter._round(
      all,
      full ? 0 : size * .22,
      _shade(all, const [Color(0xFF3A2350), Color(0xFF8E3A3A)]),
    );
  }
  canvas.save();
  canvas.translate(size / 2, size * (back ? .44 : .4));
  canvas.scale(
    size /
        (!back
            ? 120
            : full
            ? 176
            : 146),
  );
  painter._heroBowl(0, 0);
  canvas.restore();
}

class StallPainter extends CustomPainter {
  StallPainter(this.game, this.hand, this.fx, Listenable repaint)
    : super(repaint: repaint);

  final Campaign game;
  final Hand hand;
  final Fx fx;
  RamenDay get day => game.day;

  /// 지금 하는 보스전. 스토리와 메뉴에서는 null.
  BossFight? get _fight =>
      game.stage == Stage.challenge || game.stage == Stage.challengeOver
      ? game.fight
      : null;
  List<Customer?> get _seats => _fight == null ? day.seats : const [];
  List<Customer> get _waiting => _fight == null ? day.line : const [];

  late Canvas _c;
  static final Map<(String, double, Color), TextPainter> _texts = {};

  /// 한 번 그려 이미지로 구워 둔 그림들. 오래 안 쓴 것부터 버린다.
  static final Map<Object, ui.Image> _baked = {};
  static const _bakedMax = 18e6;
  static double _bakedPixels = 0;
  static double _bakedAt = 0;

  /// 칸 하나가 실제 픽셀 몇 개인지.
  static double _dots = 4;

  static void _forgetBaked() {
    for (final image in _baked.values) {
      image.dispose();
    }
    _baked.clear();
    _bakedPixels = 0;
  }

  /// 웹은 한글 글꼴을 나중에 받아 오므로, 도착하면 글자를 새로 짜야 한다.
  static void forgetText() {
    for (final t in _texts.values) {
      t.dispose();
    }
    _texts.clear();
    _baked.keys
        .whereType<String>()
        .where((k) => k.startsWith('word:'))
        .toList()
        .forEach(_drop);
  }

  /// 쓸 글자를 미리 한 번 짜서, 장사 중에 글꼴을 받느라 멈추지 않게 한다.
  static void loadLetters() =>
      TextPainter(
          text: const TextSpan(
            text: letters,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              fontFamily: 'Malgun Gothic',
            ),
          ),
          textDirection: TextDirection.ltr,
        )
        ..layout()
        ..dispose();

  static void _drop(Object key) {
    final old = _baked.remove(key);
    if (old == null) return;
    _bakedPixels -= old.width * old.height;
    old.dispose();
  }

  /// [area] 안에 그리는 [draw]를 처음 한 번만 그리고, 다음부터는 이미지로 찍는다.
  void _sprite(
    Object key,
    Rect area,
    void Function() draw, {
    Paint? paint,
    double finest = 9,
  }) => _sheet(key, area, [draw], 0, paint: paint, finest: finest);

  /// 크기가 같은 장면 여러 개를 한 장에 모아 굽고 [cell]번째만 찍는다.
  /// 굽는 일은 한 번에 몰아야 덜 끊긴다.
  void _sheet(
    Object key,
    Rect area,
    List<void Function()> cells,
    int cell, {
    double finest = 9,
    Paint? paint,
  }) {
    final dots = math.min(_dots, finest);
    final w = (area.width * dots).ceilToDouble();
    final h = (area.height * dots).ceilToDouble();
    final columns = math.min(cells.length, 5);
    Offset corner(int i) => Offset(i % columns * w, i ~/ columns * h);

    var image = _baked.remove(key);
    if (image == null) {
      final live = _c;
      final recorder = ui.PictureRecorder();
      final sheet = _c = Canvas(recorder);
      for (var i = 0; i < cells.length; i++) {
        sheet
          ..save()
          ..translate(corner(i).dx, corner(i).dy)
          ..clipRect(Rect.fromLTWH(0, 0, w, h))
          ..scale(dots)
          ..translate(-area.left, -area.top);
        cells[i]();
        sheet.restore();
      }
      final picture = recorder.endRecording();
      final rows = (cells.length / columns).ceil();
      image = picture.toImageSync((w * columns).toInt(), (h * rows).toInt());
      picture.dispose();
      _c = live;
      _bakedPixels += image.width * image.height;
      while (_bakedPixels > _bakedMax && _baked.isNotEmpty) {
        _drop(_baked.keys.first);
      }
    }
    _baked[key] = image;
    _c.drawImageRect(
      image,
      corner(cell) & Size(area.width * dots, area.height * dots),
      area,
      paint ?? (Paint()..filterQuality = FilterQuality.low),
    );
  }

  void _glow(Offset at, double radius, Color color) {
    const unit = Rect.fromLTWH(-8, -8, 16, 16);
    _c.save();
    _c.translate(at.dx, at.dy);
    _c.scale(radius / 8);
    _sprite(
      'glow',
      unit,
      () => _c.drawCircle(
        Offset.zero,
        8,
        Paint()
          ..shader = const RadialGradient(
            colors: [Color(0xFFFFFFFF), Color(0x00FFFFFF)],
          ).createShader(unit),
      ),
      paint: Paint()
        ..filterQuality = FilterQuality.low
        ..colorFilter = ColorFilter.mode(color, BlendMode.modulate),
    );
    _c.restore();
  }

  void _oval(double x, double y, double rx, double ry, Paint p) => _c.drawOval(
    Rect.fromCenter(center: Offset(x, y), width: rx * 2, height: ry * 2),
    p,
  );

  void _round(Rect r, double radius, Paint p) =>
      _c.drawRRect(RRect.fromRectAndRadius(r, Radius.circular(radius)), p);

  TextPainter _laidOut(String s, double size, Color color) {
    // 시계와 돈처럼 계속 바뀌는 글자가 쌓이지 않게 가끔 비운다.
    if (_texts.length > 300) forgetText();
    return _texts.putIfAbsent(
      (s, size, color),
      () => TextPainter(
        text: TextSpan(
          text: s,
          style: TextStyle(
            fontSize: size,
            height: 1.2,
            color: color,
            fontWeight: FontWeight.w700,
            fontFamily: 'Malgun Gothic',
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout(),
    );
  }

  double _width(String s, double size, [Color color = _paper]) =>
      _laidOut(s, size, color).width;

  void _text(
    String s,
    double x,
    double y, {
    double size = 8,
    Color color = _paper,
    double align = 0,
  }) {
    final t = _laidOut(s, size, color);
    t.paint(_c, Offset(x - t.width * align, y));
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    canvas.scale(size.width / Stall.width);
    canvas.translate(fx.shake.dx, fx.shake.dy);

    _c = canvas;
    // 화면 크기가 바뀌면 선명하게 다시 굽는다.
    final ratio =
        ui.PlatformDispatcher.instance.views.firstOrNull?.devicePixelRatio ?? 1;
    final dots = (size.width / Stall.width * ratio).clamp(1.0, 9.0);
    if (dots != _bakedAt) {
      _forgetBaked();
      _dots = _bakedAt = dots;
    }
    final scene = (day.seats.length, day.rules.number);
    _sheet(
      ('alley', scene),
      const Rect.fromLTWH(0, 0, 320, 116),
      [_alley],
      0,
      finest: 6,
    );
    // 간판 글자는 따로. 글꼴이 늦게 와도 배경을 다시 굽지 않는다.
    if (day.seats.length <= 3) {
      _text('라', 11, 30, size: 11, align: .5);
      _text('멘', 11, 46, size: 11, align: .5);
    }

    _bulbs();
    _passersby();
    if (day.rules.rainy) {
      _c.save();
      _c.clipRect(const Rect.fromLTWH(0, 14, 320, 97));
      _rain();
      _c.restore();
    }
    _queue();
    _warmGuests();
    if (day.seats.any((c) => c != null)) _warmMeal();
    final seats = _seats;
    for (var i = 0; i < seats.length; i++) {
      final c = seats[i];
      if (c != null) _customer(c, Stall.seatX(i, seats.length));
    }
    final fight = _fight;
    if (fight != null) {
      _boss(fight);
      _sprite(
        ('snackBase', fight.food),
        const Rect.fromLTWH(0, 84, 320, 96),
        () => _snackBase(fight.food),
      );
      _orderCard(fight);
      _snackCounter(fight);
      _bossReach(fight);
      _embers();
      _bossHp(fight);
      _fightHud(fight);
    } else {
      _story(scene);
    }
    _sparks();
    _words();
    switch (game.stage) {
      case Stage.title:
        _title();
      case Stage.chapters:
        _chapters();
      case Stage.day || Stage.challenge:
        break;
      case Stage.night:
        _night();
      case Stage.failed:
        _failed();
      case Stage.ending:
        _ending();
      case Stage.challengeMenu:
        _challengeMenu();
      case Stage.challengeOver:
        _challengeOver(fight!);
    }
    if (game.canLeave) _homeButton();
    if (game.leaving) _leaveDialog();
    canvas.restore();
  }

  void _story((int, int) scene) {
    _runner();
    _sprite(
      ('counter', scene),
      const Rect.fromLTWH(0, 84, 320, 96),
      _counterBase,
    );
    if (game.stage != Stage.title) _luckyCat(Stall.catX(day.seats.length));
    for (var i = 0; i < day.seats.length; i++) {
      final c = day.seats[i];
      if (c != null) _meal(c, Stall.seatX(i, day.seats.length));
    }
    _counter();
    _embers();
    _targets();
    for (var i = 0; i < day.seats.length; i++) {
      final c = day.seats[i];
      if (c != null) _bubble(c, Stall.seatX(i, day.seats.length));
    }
    for (var i = 0; i < day.seats.length; i++) {
      final c = day.seats[i];
      if (c != null) _calls(c, Stall.seatX(i, day.seats.length));
    }
    _blocked(Stall.scallionAt(egg: day.rules.egg), day.leekBlocked, '줍는 중');
    _blocked(Stall.pour, day.ladleBlocked, '국자 뺏김');
    _feverEdge();
    _runnerMark();
    _hud();
    _inHand();
  }

  // ---- 골목

  void _alley() {
    _twoWorlds(rainy: day.rules.rainy);
    // 전깃줄
    for (final (a, sag) in [(18.0, 30.0), (22.0, 40.0)]) {
      _c.drawPath(
        Path()
          ..moveTo(0, a)
          ..quadraticBezierTo(160, a + sag, 320, a - 2),
        _line(const Color(0xCC100D20), .7),
      );
    }
    _awning();
    // 간판
    if (day.seats.length <= 3) {
      const sign = Rect.fromLTWH(3, 25, 16, 42);
      _glow(sign.center, 34, const Color(0x66FF5A3C));
      _round(
        sign,
        3,
        _shade(sign, const [Color(0xFFEF6044), Color(0xFFB9301F)]),
      );
      _round(sign.deflate(1.3), 2, _line(const Color(0xAAFFE3B0), .6));
    }
    // 등불
    for (final x in [111.0, 209.0]) {
      final holy = x < 160;
      _glow(
        Offset(x, 31),
        40,
        holy ? const Color(0x88FFF2B8) : const Color(0x88FF5A30),
      );
      _c.drawLine(Offset(x, 14), Offset(x, 22), _line(_ink, .8));
      final r = Rect.fromCenter(center: Offset(x, 31), width: 17, height: 18);
      _c.drawOval(
        r,
        Paint()
          ..shader = RadialGradient(
            colors: holy
                ? const [
                    Color(0xFFFFFFFF),
                    Color(0xFFFFE9A8),
                    Color(0xFFE0A93C),
                  ]
                : const [
                    Color(0xFFFFC05A),
                    Color(0xFFE0402E),
                    Color(0xFF8E1626),
                  ],
            stops: const [0, .55, 1],
          ).createShader(r),
      );
      for (final dx in [3.0, 6.2]) {
        _c.drawOval(
          Rect.fromCenter(center: r.center, width: dx * 2, height: 18),
          _line(const Color(0x55801C10), .5),
        );
      }
      _round(
        Rect.fromCenter(center: Offset(x, 22), width: 8, height: 2.4),
        1,
        _fill(_ink),
      );
      _round(
        Rect.fromCenter(center: Offset(x, 40), width: 8, height: 2.4),
        1,
        _fill(_ink),
      );
      _c.drawLine(Offset(x, 41), Offset(x, 46), _line(_red, 1));
    }
  }

  static Path _shoulders(double x, double top, double half, double bottom) =>
      Path()
        ..moveTo(x - half, bottom)
        ..cubicTo(x - half, top + 8, x - half * .66, top + 3, x - 5, top)
        ..lineTo(x + 5, top)
        ..cubicTo(x + half * .66, top + 3, x + half, top + 8, x + half, bottom)
        ..close();

  void _queue() {
    for (var i = math.min(_waiting.length, 3) - 1; i >= 0; i--) {
      final x = 312.0 - i * 9;
      final p = _fill(
        Color.lerp(const Color(0xFF2B2145), const Color(0xFF493152), i / 2)!,
      );
      _c.drawPath(_shoulders(x, 86, 8, 116), p);
      _oval(x, 80, 5, 5.8, p);
    }
    if (_waiting.isNotEmpty) {
      _text('대기 ${_waiting.length}', 317, 63, size: 7, align: 1);
    }
  }

  // ---- 손님

  static double _presence(Customer c) {
    final come = (c.waited + c.ate) / .4;
    // 진상은 내려앉지 않고 그대로 튄다.
    final go = c.kind == Kind.rude ? 1.0 : (Balance.eatTime - c.ate) / .35;
    final k = math.min(come, go).clamp(0.0, 1.0);
    return 1 - math.pow(1 - k, 3).toDouble();
  }

  void _bubbleFrame(Rect r) {
    final x = r.center.dx;
    // 꼬리까지 한 줄로 이어 굵은 선이 끊기지 않게 한다.
    final shape = Path.combine(
      PathOperation.union,
      Path()..addRRect(RRect.fromRectAndRadius(r, const Radius.circular(7))),
      Path()
        ..moveTo(x - 4, r.bottom - 1)
        ..lineTo(x + 4, r.bottom - 1)
        ..lineTo(x, r.bottom + 5)
        ..close(),
    );
    _c.drawPath(
      shape.shift(const Offset(0, 1.5)),
      _fill(const Color(0x55000000)),
    );
    _c.drawPath(shape, _shade(r, const [Color(0xFFFFFAF2), Color(0xFFFFF1E2)]));
    _c.drawPath(shape, _line(_Guests._navy, 1.3));
    _round(r.deflate(2), 5.4, _line(const Color(0x66E2C3A0), .6));
  }

  void _bubble(Customer c, double x) {
    const w = 73.0, top = 15.0, h = 32.0;
    final r = Rect.fromLTWH(x - w / 2, top, w, h);
    final pop = _presence(c);
    if (pop <= .02) return;
    _c.save();
    _c.translate(x, 56);
    _c.scale(pop);
    _c.translate(-x, -56);
    _c.save();
    _c.translate(x, 0);
    _sprite(
      'bubble',
      const Rect.fromLTRB(-w / 2 - 2, top - 2, w / 2 + 2, top + h + 9),
      () => _bubbleFrame(const Rect.fromLTWH(-w / 2, top, w, h)),
    );
    _c.restore();

    final receipt = c.receipt;
    if (c.kind == Kind.rude) _badge('진상', r, const Color(0xFF8E2F6B));
    if (c.kind == Kind.grandpa) _badge('깐깐', r, const Color(0xFF4A5A6E));
    if (c.kind == Kind.drunk) _badge('취객', r, const Color(0xFF9A5A2E));
    if (c.group != null) _badge('단체', r, const Color(0xFF2F6FB0));
    if (receipt != null && c.kind == Kind.rude) {
      final soon = c.ate > Balance.eatTime * .6;
      _text(
        soon ? '(두리번두리번)' : '계산은 이따가~',
        x,
        top + 10,
        size: 9,
        color: soon ? _red : _ink,
        align: .5,
      );
      _c.restore();
      return;
    }
    if (receipt != null) {
      _text(
        '+${won(receipt.paid)}',
        x,
        top + 3,
        size: 10.5,
        color: receipt.faults.isEmpty ? _greenText : _red,
        align: .5,
      );
      _text(receipt.comment, x, top + 18, size: 8.5, color: _ink, align: .5);
      _c.restore();
      return;
    }
    final o = c.order;
    final big = o.portions > 1;
    _text(
      '${o.soup.label}${big ? ' 곱빼기' : ''} · ${o.firmness.label}',
      x,
      top + (big ? 3.8 : 2.5),
      size: big ? 7.2 : 9,
      color: switch (o.soup) {
        Soup.shoyu => const Color(0xFF8A3F16),
        Soup.miso => const Color(0xFFC07208),
        _ => _ink,
      },
      align: .5,
    );
    // 천사는 금빛, 악마는 붉은빛 말풍선이다.
    final holy = _Guests._of(c).holy;
    final accent = holy ? const Color(0xFFC07C0E) : _rose;
    final names = [if (o.scallion) '파', if (o.chashu) '차슈', if (o.egg) '계란'];
    final (toppings, color) = switch (names.length) {
      _ when !day.rules.chashu =>
        o.scallion ? ('파 올려서', accent) : ('파 빼고', _ink),
      0 => ('토핑 없이', _ink),
      1 => ('${names.first}만', accent),
      2 => (names.join(' + '), accent),
      _ => ('전부 다!', accent),
    };
    final icons = [
      if (o.scallion || !day.rules.chashu) 0,
      if (o.chashu) 1,
      if (o.egg) 2,
    ];
    final wide = _width(toppings, 8) + icons.length * 10;
    var ix = x - wide / 2 + 4;
    for (final icon in icons) {
      final at = Offset(ix, top + 20);
      if (icon == 0) {
        _ring(at.dx - 1.5, at.dy - 1, 0, .95);
        _ring(at.dx + 1.7, at.dy + 1, 1, .95);
        if (!o.scallion) {
          _c.drawLine(
            at + const Offset(-4, -3.4),
            at + const Offset(4, 3.4),
            _line(_red, 1.1),
          );
        }
      } else if (icon == 2) {
        _eggHalf(at.dx, at.dy, .7);
      } else {
        _meat(at.dx, at.dy, Chashu()..sides.setAll(0, [4, 4]), .4);
      }
      ix += 10;
    }
    _text(toppings, x + wide / 2, top + 14.5, size: 8, color: color, align: 1);
    final k = c.patienceLeft;
    _bar(
      Rect.fromLTWH(r.left + 7, top + 27, w - 14, 3),
      k,
      // 얼마 안 남으면 깜빡인다.
      k < .3 && math.sin(fx.t * 12) > 0 ? const Color(0xFF7A1030) : accent,
      holy ? const Color(0xFFDDD0C0) : const Color(0xFFF3AEBB),
    );
    _c.restore();
  }

  void _bar(Rect r, double k, Color color, Color back) {
    final radius = r.height / 2;
    _round(r, radius, _fill(back));
    if (k > 0) {
      _round(
        Rect.fromLTWH(r.left, r.top, math.max(r.height, r.width * k), r.height),
        radius,
        _fill(color),
      );
    }
  }

  /// 천천히 퍼지며 사라지는 김.
  void _steam(double x, double y, [double size = 1, int puffs = 4]) {
    for (var i = 0; i < puffs; i++) {
      final k = (fx.t * .45 + i / puffs) % 1;
      _glow(
        Offset(
          x +
              (i - (puffs - 1) / 2) * 4 * size +
              math.sin(fx.t * 1.5 + i * 2) * 2,
          y - k * 17 * size,
        ),
        (3 + k * 5) * size,
        Color.fromRGBO(255, 244, 228, .34 * math.sin(k * math.pi)),
      );
    }
  }

  // ---- 조리대

  void _panel(Rect r) {
    final inner = r.deflate(2);
    _round(
      inner,
      4,
      _shade(inner, const [Color(0xFF3A2219), Color(0xFF52301F)]),
    );
    _round(inner, 4, _line(const Color(0x33FFC98A), .5));
  }

  void _counterBase() {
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
    final grill = day.rules.chashu;
    _panel(Stall.noodles(grill: grill));
    if (grill) _panel(Stall.grill);
    _panel(Stall.potArea);
    _panel(Stall.bowl);
    _panel(Stall.pour);
    _panel(Stall.soy(miso: day.rules.miso));
    if (day.rules.miso) _panel(Stall.miso);
    _sauces();
    _panel(Stall.scallionAt(egg: day.rules.egg));
    if (day.rules.egg) {
      _panel(Stall.egg);
      _eggTray();
    }
    _panel(Stall.trash);
    final seats = day.seats.length;
    // 자리가 넷이면 손님 손을 가려서 치운다.
    for (var i = 0; seats <= 3 && i + 1 < seats; i++) {
      _condiments((Stall.seatX(i, seats) + Stall.seatX(i + 1, seats)) / 2);
    }
    _scallionTray();
  }

  void _counter() {
    final grill = day.rules.chashu;
    // 면
    if (grill) {
      _nest(32, 132);
      _nest(50, 132);
    } else {
      for (final (x, y) in [
        (21.0, 142.0), (43.0, 142.0), //
        (12.5, 156.0), (32.0, 156.0), (51.5, 156.0),
      ]) {
        _nest(x, y);
      }
    }
    _tag('면', 4, 117.5);
    if (grill) _grill();
    for (var i = 0; i < day.pots.length; i++) {
      _pot(i);
    }
    _tag('솥', 68, 117.5);

    // 그릇
    _tag('그릇', 132, 117.5);
    if (hand.held != Held.bowl) {
      final k = fx.squash;
      _c.save();
      _c.translate(160, 168);
      _c.scale(2 - k, k);
      _c.translate(-160, -168);
      _bowl(160, 140, day.bowl, leeks: fx.leeksLanded);
      _c.restore();
    }
    if (day.rules.soggy && day.bowl.cooked != null) {
      final k = math.max(0.0, 1 - day.bowl.rested / day.rules.soggyAfter);
      _bar(
        const Rect.fromLTWH(140, 172, 40, 3),
        k,
        k < .35 ? _red : _green,
        const Color(0xFF1E1218),
      );
    }

    _brothPot(212, 15);
    if (day.pouring && day.ladleBlocked <= 0) {
      _ladle(_soupColors(Soup.tonkotsu).first);
    }
    _tag('돈코츠', 194, 117.5);
    _tag('간장', 233, 115.5);
    if (day.rules.miso) _tag('된장', 233, 148.5);
    _tag('파', 260, 117.5);
    if (day.rules.egg) _tag('계란', 290.5, 117.5);

    // 버리는 통
    const bin = Rect.fromLTWH(294, 163, 15, 13);
    _round(bin, 2, _shade(bin, const [Color(0xFF9AA0AE), Color(0xFF5F6473)]));
    for (final x in [298.5, 301.5, 304.5]) {
      _c.drawLine(
        Offset(x, 166),
        Offset(x, 173),
        _line(const Color(0x55201820), .8),
      );
    }
    _round(
      const Rect.fromLTWH(292, 159.5, 19, 2.8),
      1.4,
      _fill(const Color(0xFFBDC2CE)),
    );
    _round(
      const Rect.fromLTWH(299, 157.8, 5, 2),
      1,
      _fill(const Color(0xFFBDC2CE)),
    );
    _tag('버리기', 260, 161.5);

    if (game.stage == Stage.day) {
      _hintBar(day.hint);
    }
  }

  /// 다음에 할 일. 손님의 손을 가리지 않게 조리대 모서리에 얹는다.
  void _hintBar(String hint) {
    final r = Rect.fromCenter(
      center: const Offset(160, 111.4),
      width: _width(hint, 7.4) + 22,
      height: 10.6,
    );
    _round(r, 5.3, _fill(const Color(0xFF17122A)));
    _round(r, 5.3, _line(_Guests._navy, 1.2));
    _round(r.deflate(1), 4.4, _line(const Color(0x88E8DCD0), .6));
    _text(hint, 160, 106.9, size: 7.4, align: .5);
  }

  void _nest(double x, double y) {
    _c.save();
    _c.translate(x, y);
    _sprite('nest', const Rect.fromLTRB(-11, -8, 11, 9), () => _nestRaw(0, 0));
    _c.restore();
  }

  void _nestRaw(double x, double y) {
    _oval(x, y + 2, 9.5, 5.5, _fill(const Color(0x55000000)));
    final r = Rect.fromCenter(center: Offset(x, y), width: 18, height: 12);
    _c.drawOval(r, _shade(r, const [_noodle, _noodleDark]));
    for (var i = 0; i < 4; i++) {
      _c.drawArc(
        Rect.fromCenter(
          center: Offset(x + (i.isEven ? -.6 : .6), y - .5),
          width: 15.5 - i * 3.6,
          height: 9.5 - i * 2.2,
        ),
        i * 1.3,
        4.6,
        false,
        _line(i.isEven ? const Color(0xFFFFEBB0) : _noodleDark, .8),
      );
    }
  }

  static const _steel = [
    Color(0xFF4E5361),
    Color(0xFFB3B9C6),
    Color(0xFF7C8291),
    Color(0xFF3F4350), //
  ];

  void _vessel(double x, double half, double top, double bottom) {
    final lip = half * .26, tall = bottom - top;
    _c.save();
    _c.translate(x, top);
    _sprite(
      ('vessel', half, tall),
      Rect.fromLTRB(-half - 3, -lip - 3, half + 3, tall + lip * 2 + 3),
      () => _vesselRaw(0, half, 0, tall),
    );
    _c.restore();
  }

  void _vesselRaw(double x, double half, double top, double bottom) {
    final lip = half * .26;
    final r = Rect.fromLTRB(x - half, top, x + half, bottom + lip);
    _oval(x, bottom + lip * .8, half + 1, lip, _fill(const Color(0x66000000)));
    _c.drawPath(
      Path()
        ..moveTo(r.left, top)
        ..arcTo(
          Rect.fromCenter(
            center: Offset(x, bottom),
            width: half * 2 - 2,
            height: lip * 2,
          ),
          math.pi,
          -math.pi,
          false,
        )
        ..lineTo(r.right, top)
        ..close(),
      _shade(r, _steel, across: true),
    );
    _oval(x, top, half + 1, lip + .8, _fill(const Color(0xFFD5DAE4)));
  }

  void _pot(int i) {
    final r = Stall.pot(i, day.pots.length);
    final x = r.center.dx, half = r.width / 2 - 6;
    final inside = day.pots[i];
    final cooked = inside?.cooked;
    final lip = half * .26;
    _vessel(x, half, 139, 155);
    final water = Rect.fromCenter(
      center: Offset(x, 139),
      width: half * 2 - 2,
      height: lip * 2 - .6,
    );
    _c.drawOval(
      water,
      _shade(water, const [Color(0xFF6FA9B8), Color(0xFFBCE3E6)]),
    );
    if (cooked != null) {
      _c.save();
      _c.clipPath(Path()..addOval(water));
      for (var n = 0; n < 7; n++) {
        final y = 139 - lip * .55 + n * lip * .2;
        final shift = math.sin(fx.t * 3 + n) * 1.2;
        _c.drawPath(
          Path()
            ..moveTo(x - half * .68 + shift, y)
            ..quadraticBezierTo(x - half * .3, y - 2, x + shift, y)
            ..quadraticBezierTo(
              x + half * .35,
              y + 2,
              x + half * .68 + shift,
              y,
            ),
          _line(n.isEven ? _noodle : _noodleDark, 1),
        );
      }
      for (var b = 0; b < 7; b++) {
        final k = (fx.t * 1.7 + b * .31) % 1;
        _c.drawCircle(
          Offset(
            x - half * .75 + (b * 37 % 100) / 100 * half * 1.5,
            139 - lip * .5 + (b * 53 % 100) / 100 * lip,
          ),
          .6 + k * 1.3,
          _line(Color.fromRGBO(255, 255, 255, .85 * (1 - k)), .6),
        );
      }
      _c.restore();
      _steam(x, 134, day.pots.length == 1 ? 1.1 : .8);
    }
    if (inside != null && inside.portions > 1) {
      _round(
        Rect.fromCenter(center: Offset(x, 150), width: 23, height: 9),
        4.5,
        _fill(const Color(0xCC1A1320)),
      );
      _text('곱빼기', x, 145.8, size: 6.5, color: _gold, align: .5);
    }

    // 익힘 막대: 초록 칸이 '꼬들'과 '보통'.
    const full = 8.0;
    final w = half * 2, left = x - half;
    _round(
      Rect.fromLTWH(left, 164.5, w, 4.5),
      2.2,
      _fill(const Color(0xFF1E1218)),
    );
    for (final f in Firmness.values) {
      _round(
        Rect.fromLTWH(
          left + (f.seconds - day.rules.cookSlack) / full * w,
          164.5,
          day.rules.cookSlack * 2 / full * w,
          4.5,
        ),
        1,
        _fill(_green),
      );
      final one = day.pots.length == 1;
      _text(
        one ? f.label : f.label[0],
        left + f.seconds / full * w,
        169.5,
        size: 6,
        align: one ? .5 : (f == Firmness.firm ? .8 : .2),
      );
    }
    if (cooked != null) {
      final ready = Firmness.values.any(
        (f) => (cooked - f.seconds).abs() <= day.rules.cookSlack,
      );
      final over = cooked > Balance.normalTime + day.rules.cookSlack;
      if (ready || over) {
        _alert(Offset(left + math.min(cooked / full, 1) * w, 166.7), over);
      }
      _needle(left + math.min(cooked / full, 1) * w, 163, 170.5, cooked > full);
    }
  }

  void _alert(Offset at, bool late) {
    final k = .6 + .4 * math.sin(fx.t * 12);
    _glow(
      at,
      13,
      late
          ? Color.fromRGBO(255, 70, 50, .8 * k)
          : Color.fromRGBO(150, 255, 140, .8 * k),
    );
  }

  void _needle(double x, double top, double bottom, bool late) {
    _c.drawLine(Offset(x, top), Offset(x, bottom), _line(_ink, 2.8));
    _c.drawLine(
      Offset(x, top),
      Offset(x, bottom),
      _line(late ? _red : _paper, 1.5),
    );
  }

  static List<Color> _soupColors(Soup soup) => switch (soup) {
    Soup.tonkotsu => const [Color(0xFFFBEBCB), Color(0xFFD8B582)],
    Soup.shoyu => const [Color(0xFFC07F42), Color(0xFF7A431F)],
    Soup.miso => const [Color(0xFFECAE58), Color(0xFFB0742A)],
    Soup.mixed => const [Color(0xFF7C6A3E), Color(0xFF3E351F)],
  };

  void _brothPot(double x, double half) {
    final colors = _soupColors(Soup.tonkotsu), lip = half * .26;
    _vessel(x, half, 144, 164);
    final soup = Rect.fromCenter(
      center: Offset(x, 144),
      width: half * 2 - 2,
      height: lip * 2 - .4,
    );
    _c.drawOval(soup, _shade(soup, [colors.last, colors.first]));
    for (var i = 0; i < 6; i++) {
      _oval(
        x + (i - 2.5) * half * .23,
        143.4 + math.sin(i * 2.3) * lip * .42,
        half * .075,
        lip * .15,
        _line(const Color(0xAAFFE0A8), .5),
      );
    }
    _steam(x, 139, half > 15 ? 1.1 : .75);
    if (!day.pouring) {
      _c.drawLine(
        Offset(x + half * .4, 143),
        Offset(x + half * .72, 129),
        _line(const Color(0xFFC9CED9), 1.8),
      );
    }
  }

  void _ladle(Color color) {
    // 국자로 붓는 줄기
    _c.drawLine(
      const Offset(175, 129),
      const Offset(187, 113),
      _line(const Color(0xFFC9CED9), 1.8),
    );
    _c.drawPath(
      Path()
        ..moveTo(165, 134)
        ..quadraticBezierTo(163.2, 138, 163.5, 146),
      _line(color, 2.6),
    );
    const cup = Rect.fromLTWH(164, 127, 13, 9);
    _c.drawArc(
      cup,
      0,
      math.pi,
      true,
      _shade(cup, const [Color(0xFFE2E6EE), Color(0xFF7C8291)]),
    );
    _oval(170.5, 131.5, 6.5, 1.8, _fill(color));
  }

  static const _leek = [
    Color(0xFF4FA24E),
    Color(0xFF8FD07A),
    Color(0xFFC9EBA9),
  ];

  void _ring(double x, double y, int i, [double size = 1]) {
    _oval(x, y, 1.9 * size, 1.4 * size, _line(_leek[i % 3], 1.1 * size));
  }

  void _scallionTray() {
    final half = day.rules.egg;
    final r = half
        ? const Rect.fromLTWH(258.5, 131, 27, 19)
        : const Rect.fromLTWH(275, 123, 39, 25);
    _round(r.shift(const Offset(0, 1.5)), 4, _fill(const Color(0x66000000)));
    _round(r, 4, _shade(r, const [Color(0xFFDDE1EA), Color(0xFF9DA3B2)]));
    _round(r.deflate(2), 3, _fill(const Color(0xFF3B5A3A)));
    for (var i = 0; i < (half ? 24 : 48); i++) {
      _ring(
        r.left + 5 + (i * 17 % (r.width - 9)),
        r.top + 4.5 + (i * 7 % (r.height - 8)),
        i,
      );
    }
  }

  static Color _meatColor(double t, Chashu m) {
    const raw = Color(0xFFF0A79B), done = Color(0xFFA85F35);
    const burnt = Color(0xFF2B1B17);
    if (t <= m.from) {
      return Color.lerp(raw, done, t / m.from * .75)!;
    }
    return t <= m.to
        ? done
        : Color.lerp(done, burnt, math.min(1, .6 + (t - m.to)))!;
  }

  /// 보이는 쪽은 윗면이다.
  void _meat(double x, double y, Chashu m, [double size = 1]) {
    final top = m.sides[1 - m.down];
    final color = _meatColor(top, m);
    _oval(
      x,
      y + 1.6 * size,
      11 * size,
      6.2 * size,
      _fill(Color.lerp(color, _ink, .5)!),
    );
    _oval(x, y, 11 * size, 6.2 * size, _fill(color));
    // 돌돌 말린 비계
    final fat = Color.lerp(
      const Color(0xFFFFE6D2),
      color,
      top > m.to ? .8 : .1,
    )!;
    _c.drawArc(
      Rect.fromCenter(center: Offset(x, y), width: 17 * size, height: 9 * size),
      .4,
      4.9,
      false,
      _line(fat, 1.2 * size),
    );
    _c.drawArc(
      Rect.fromCenter(
        center: Offset(x + size, y),
        width: 9 * size,
        height: 4.6 * size,
      ),
      2.6,
      4.4,
      false,
      _line(fat, 1.1 * size),
    );
  }

  void _grill() {
    const r = Rect.fromLTWH(24, 149, 36, 18);
    _round(r, 3, _fill(const Color(0xFF1B1216)));
    final heat = .55 + math.sin(fx.t * 5) * .1;
    _c.save();
    _c.clipRRect(RRect.fromRectAndRadius(r, const Radius.circular(3)));
    for (final x in [33.0, 51.0]) {
      _glow(Offset(x, 159), 15, Color.fromRGBO(255, 96, 32, heat));
    }
    _c.restore();
    for (var i = 0; i < 7; i++) {
      _c.drawLine(
        Offset(27.0 + i * 5, 151),
        Offset(27.0 + i * 5, 165),
        _line(const Color(0xFF5B5560), 1.3),
      );
    }
    _tag('차슈', 3, 148);

    // 아랫면 굽기 막대. 초록 칸에서 뒤집는다.
    const full = 8.0, left = 6.0, w = 52.0;
    _round(
      const Rect.fromLTWH(left, 170.5, w, 4.5),
      2.2,
      _fill(const Color(0xFF1E1218)),
    );
    _round(
      Rect.fromLTWH(
        left + day.rules.meatFrom / full * w,
        170.5,
        (day.rules.meatTo - day.rules.meatFrom) / full * w,
        4.5,
      ),
      1,
      _fill(_green),
    );
    final m = day.grill;
    if (m == null) return;
    _meat(42, 157, m);
    _steam(42, 152, .8);
    final now = m.sides[m.down];
    if (now >= day.rules.meatFrom) {
      _alert(Offset(left + math.min(now / full, 1) * w, 172.7), m.burnt);
    }
    _needle(
      left + math.min(m.sides[m.down] / full, 1) * w,
      169,
      176.5,
      m.burnt,
    );
  }

  /// 옆에서 잘라 본 그릇. (x, y)는 윗면 가운데.
  void _bowl(double x, double y, Bowl b, {int leeks = 8}) {
    const depth = 21.0;
    Path cup(double half, double foot, double h) => Path()
      ..moveTo(x - half, y)
      ..cubicTo(x - half + 1, y + h * .6, x - foot - 4, y + h, x - foot, y + h)
      ..lineTo(x + foot, y + h)
      ..cubicTo(x + foot + 4, y + h, x + half - 1, y + h * .6, x + half, y)
      ..close();
    _oval(x, y + 28, 15, 2.6, _fill(const Color(0x66000000)));
    _round(
      Rect.fromLTWH(x - 9, y + 23, 18, 5),
      1.5,
      _fill(const Color(0xFF8E2517)),
    );
    _c.drawPath(
      cup(25, 11, 25),
      _shade(Rect.fromLTWH(x - 25, y, 50, 25), const [
        Color(0xFFE2583E),
        Color(0xFF9C2A1B),
      ]),
    );
    final inner = cup(22.6, 9, depth + 1);
    _c.drawPath(inner, _fill(const Color(0xFF2B1A1C)));
    _c.save();
    _c.clipPath(inner);
    final level = y + (1 - b.broth) * depth;
    if (b.broth > 0) {
      final r = Rect.fromLTRB(x - 24, level, x + 24, y + depth + 2);
      _c.drawRect(r, _shade(r, _soupColors(b.soup)));
    }
    if (b.cooked != null) {
      _c.save();
      _c.translate(x, y);
      _sprite(('noodles', b.portions), const Rect.fromLTRB(-24, 0, 24, 24), () {
        final top = b.portions > 1 ? 4.5 : 8.0;
        for (var row = top; row < depth; row += 1.5) {
          final n = (row * 2).round();
          final path = Path()..moveTo(-20, row);
          for (var i = 0; i < 5; i++) {
            final up = (i + n).isEven ? -1.6 : 1.6;
            path.relativeQuadraticBezierTo(4, up, 8, 0);
          }
          _c.drawPath(path, _line(n % 4 < 2 ? _noodle : _noodleDark, 1.25));
        }
      });
      _c.restore();
    }
    if (b.broth > 0) {
      _c.drawLine(
        Offset(x - 24, level),
        Offset(x + 24, level),
        _line(const Color(0xCCFFC98A), .8),
      );
    }
    _c.restore();

    final surface = b.broth > .4
        ? (1 - b.broth) * depth
        : b.cooked != null
        ? (b.portions > 1 ? 4.5 : 8.0)
        : 17.0;
    if (b.egg) _eggHalf(x - 11, y + surface - .5, .95);
    final m = b.chashu;
    if (m != null) _meat(x + 8, y + surface + .5, m, .85);
    if (b.scallion) {
      for (var i = 0; i < leeks; i++) {
        _ring(x - 14 + i * 2.3, y + surface - .6 + (i % 3) * 1.1, i, .85);
      }
    }
    // 육수 선
    final line = (1 - b.line) * depth;
    for (var dx = -20.0; dx < 20; dx += 4) {
      _c.drawLine(
        Offset(x + dx, y + line),
        Offset(x + dx + 1.8, y + line),
        _line(const Color(0xCCFFF4E0), .7),
      );
    }
    for (final s in [-1, 1]) {
      _c.drawPath(
        Path()
          ..moveTo(x + s * 25, y + line)
          ..lineTo(x + s * 29, y + line - 2.4)
          ..lineTo(x + s * 29, y + line + 2.4)
          ..close(),
        _fill(_gold),
      );
    }
    if (b.broth > .4) _steam(x, y - 1);
  }

  void _inHand() {
    final x = hand.shown.dx, y = hand.shown.dy;
    switch (hand.held) {
      case Held.nothing:
        break;
      case Held.rawNoodles:
        _nest(x, y);
      case Held.bowl:
        _bowl(x, y - 12, day.bowl);
      case Held.meat:
        final m = day.meat;
        if (m != null) _meat(x, y, m);
      case Held.strainer:
        final s = day.strainer;
        if (s == null) return;
        _c.drawLine(
          Offset(x + 9, y - 2),
          Offset(x + 17, y - 19),
          _line(const Color(0xFF8A5532), 2.6),
        );
        final net = Rect.fromCenter(
          center: Offset(x, y - 2),
          width: 24,
          height: 22,
        );
        _c.drawArc(
          net,
          0,
          math.pi,
          true,
          _shade(net, const [Color(0xFFD5DAE4), Color(0xFF6C7282)]),
        );
        for (final dx in [-7.0, -3.5, 0.0, 3.5, 7.0]) {
          _c.drawLine(
            Offset(x + dx, y),
            Offset(x + dx * .6, y + 7),
            _line(const Color(0x66323644), .6),
          );
        }
        _nest(x, y - 3);
        for (var i = 0; i < (Balance.shakesNeeded - s.shakes) * 2; i++) {
          final k = (fx.t * 1.8 + i * .29) % 1;
          _oval(
            x - 7 + i * 2.8,
            y + 9 + k * 12,
            .9,
            1.5,
            _fill(Color.fromRGBO(169, 221, 242, 1 - k)),
          );
        }
        _steam(x, y - 6);
    }
  }

  // ---- 글자판과 화면

  void _hud() {
    const r = Rect.fromLTWH(0, 0, 320, 14);
    _c.drawRect(r, _shade(r, const [Color(0xFF2B1B22), Color(0xFF1A1018)]));
    const pill = Rect.fromLTWH(4, 1.6, 32, 10.6);
    _round(
      pill,
      5.3,
      _shade(pill, const [Color(0xFFEB6446), Color(0xFFB5321F)]),
    );
    _text('${game.number}챕터', 20, 2.4, size: 7, align: .5);

    final left = day.timeLeft.ceil();
    final hurry = left <= 30;
    final label = day.closing || day.finished
        ? '영업 끝!'
        : '${left ~/ 60}:${(left % 60).toString().padLeft(2, '0')}';
    final w = _width(label, 8.5);
    _text(
      label,
      166,
      1.4,
      size: 8.5,
      color: hurry ? _orange : _paper,
      align: .5,
    );
    final clock = Offset(166 - w / 2 - 8, 6.8);
    _c.drawCircle(clock, 4.6, _fill(_paper));
    _c.drawArc(
      Rect.fromCircle(center: clock, radius: 3.7),
      -math.pi / 2,
      math.pi * 2 * day.timeLeft / Balance.dayLength,
      true,
      _fill(hurry ? _red : const Color(0xFFE59A4C)),
    );
    _c.drawCircle(clock, .8, _fill(_ink));

    _speaker();
    _feverGauge();
    if (day.combo > 1) _comboBadge();

    // 오늘 번 돈과 할당
    final quota = day.rules.quota;
    const box = Rect.fromLTWH(227, 1.6, 90, 10.6);
    final reached = day.reached;
    final k = math.min(1.0, fx.shown / math.max(1, quota));
    _round(box, 5.3, _fill(const Color(0xFF3B2630)));
    if (k > 0) {
      final f = Rect.fromLTWH(
        box.left,
        box.top,
        math.max(10.6, box.width * k),
        box.height,
      );
      _round(
        f,
        5.3,
        _shade(
          f,
          reached
              ? const [Color(0xFF6CC067), Color(0xFF3C8A42)]
              : const [Color(0xFFB9742A), Color(0xFF7E4A1C)],
        ),
      );
    }
    _round(box, 5.3, _line(const Color(0x66FFD27A), .6));
    final bump = math.max(0.0, 1 - (fx.t - fx.lastSale - .6).abs() * 2.5);
    _coin(Offset(box.left + 5.5, 6.9), 4.2 + bump);
    final shown = won((fx.shown / 100).round() * 100).substring(1);
    _text(
      '$shown / ${won(quota).substring(1)}',
      box.right - 5,
      2,
      size: 7.5,
      color: _paper,
      align: 1,
    );
    // 하루가 얼마나 지났는지
    _c.drawRect(
      const Rect.fromLTWH(0, 13, 320, 1),
      _fill(const Color(0xFF3A2630)),
    );
    _c.drawRect(
      Rect.fromLTWH(0, 13, 320 * day.timeLeft / Balance.dayLength, 1),
      _fill(hurry ? _red : const Color(0xFFE59A4C)),
    );
  }

  void _button(Rect r, String label, {bool on = true, bool purple = false}) {
    final over = on && hand.mouse && r.contains(hand.at);
    if (over) {
      _glow(r.center, r.width * .7, const Color(0x66FF8A50));
      r = r.shift(const Offset(0, -1));
    }
    _round(r.shift(const Offset(0, 1.8)), 7, _fill(const Color(0x88000000)));
    _round(
      r,
      7,
      on
          ? _shade(
              r,
              purple
                  ? over
                        ? const [Color(0xFFA584F0), Color(0xFF6A4AC0)]
                        : const [Color(0xFF8664D0), Color(0xFF523698)]
                  : over
                  ? const [Color(0xFFFF8260), Color(0xFFD94A32)]
                  : const [Color(0xFFEB6446), Color(0xFFC03A26)],
            )
          : _fill(const Color(0xFF3B3340)),
    );
    _round(
      r.deflate(.6),
      6.4,
      _line(on ? const Color(0x80FFD9B0) : const Color(0x22FFFFFF), .7),
    );
    _text(
      label,
      r.center.dx,
      r.top + 4,
      size: 11,
      color: on ? _paper : _muted,
      align: .5,
    );
  }

  void _dim(double top, double bottom) {
    const all = Rect.fromLTWH(0, 0, 320, 180);
    _c.drawRect(
      all,
      _shade(all, [
        Color.fromRGBO(20, 14, 30, top),
        Color.fromRGBO(20, 14, 30, bottom),
      ]),
    );
  }

  /// 굵은 테두리와 위아래로 물드는 제목 글자.
  void _logoWord(String s, double x, double y, double size, List<Color> dye) {
    final height = size * 1.2;
    void put(Paint paint) {
      TextPainter(
          text: TextSpan(
            text: s,
            style: TextStyle(
              fontSize: size,
              height: 1.2,
              fontWeight: FontWeight.w900,
              fontFamily: 'Malgun Gothic',
              foreground: paint,
            ),
          ),
          textDirection: TextDirection.ltr,
        )
        ..layout()
        ..paint(_c, Offset(x, y))
        ..dispose();
    }

    Paint edge(Color c, double w) => _line(c, w)..strokeJoin = StrokeJoin.round;
    put(edge(const Color(0xE6FFF6EA), 7));
    put(edge(_Guests._navy, 4.4));
    put(
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(0, y + height * .25),
          Offset(0, y + height * .88),
          dye,
        ),
    );
  }

  /// 천사의 Soul, 악마의 Spice.
  void _logo() {
    const size = 38.0, soul = Offset(38, 14), spice = Offset(62, 50);
    final soulEnd = soul.dx + _width('Soul', size);
    final spiceEnd = spice.dx + _width('Spice', size);

    // 천사의 날개와 악마의 꼬리는 글자 뒤로 들어간다.
    for (final (s, x) in [(-1.0, soul.dx + 4), (1.0, soulEnd - 2)]) {
      for (final (dx, y, w) in const [
        (25.0, 24.0, 10.0),
        (24.0, 34.0, 9.0),
        (18.0, 42.0, 8.0),
      ]) {
        final p = _Guests._strand((x, 44, x + s * dx, y, w, s * 1, 4))..close();
        _c.drawPath(p, _line(const Color(0xE6FFF6EA), 4));
        _inked(p, const Color(0xFFFFFFFF), 1.3);
      }
    }
    final tail = Path()
      ..moveTo(spiceEnd - 6, 86)
      ..cubicTo(spiceEnd + 14, 92, spiceEnd + 18, 76, spiceEnd + 11, 68);
    _c.drawPath(tail, _line(const Color(0xE6FFF6EA), 6.4));
    final barb = Path()
      ..moveTo(spiceEnd + 8, 57)
      ..lineTo(spiceEnd + 17, 67)
      ..lineTo(spiceEnd + 11.6, 66.6)
      ..lineTo(spiceEnd + 6, 70.6)
      ..close();
    _c.drawPath(barb, _line(const Color(0xE6FFF6EA), 4));
    _c.drawPath(tail, _line(_Guests._navy, 3.4));
    _inked(barb, const Color(0xFFC8203F), 1.3);

    // 마지막 글자 e에서 솟은 뿔
    for (final s in const [-1.0, 1.0]) {
      final x = spiceEnd - 10.5;
      final horn = Path()
        ..moveTo(x + s * 2.4, 68)
        ..quadraticBezierTo(x + s * 7, 63, x + s * 5, 53)
        ..quadraticBezierTo(x + s * 14.6, 59, x + s * 9.6, 72)
        ..close();
      _c.drawPath(horn, _line(const Color(0xE6FFF6EA), 4));
      _inked(horn, const Color(0xFF2E2648), 1.3);
    }

    _logoWord('Spice', spice.dx, spice.dy, size, const [
      Color(0xFFFF6A5C),
      Color(0xFFB3153A),
    ]);
    _logoWord('Soul', soul.dx, soul.dy, size, const [
      Color(0xFFFFFFFF),
      Color(0xFFFFC94A),
    ]);
    _logoWord('&', 32, 57, 27, const [Color(0xFFFFD873), Color(0xFFE0334F)]);

    // 머리 위의 고리
    _c.save();
    _c.translate(soul.dx + 11, 20);
    _c.rotate(-.14);
    _oval(0, 0, 13, 3.6, _line(const Color(0xE6FFF6EA), 6));
    _oval(0, 0, 13, 3.6, _line(_Guests._navy, 4));
    _oval(0, 0, 13, 3.6, _line(const Color(0xFFFFDF7A), 2));
    _c.restore();
  }

  void _title() {
    _dim(.5, .86);
    _heroBowl(246, 104);
    _logo();
    _text('천사도 악마도 배고픈 밤', 28, 99.5, size: 9, color: _gold);
    final now = game.current;
    _text(
      now == null ? '스토리 20챕터' : '챕터 $now · ${Chapter.of(now).title}',
      28,
      112,
      size: 8.5,
      color: _muted,
    );
    _button(Stall.titleMain, '스토리 모드');
    _button(Stall.titleChallenge, '보스전 도전', purple: true);
    _embers();
  }

  void _chapters() {
    _dim(.95, .9);
    _text('몇 챕터를 할까?', 14, 2, size: 14);
    final now = game.current;
    var shown = now ?? math.min(game.best, Balance.lastDay);
    for (var n = 1; n <= Balance.lastDay; n++) {
      final r = Stall.chapter(n), open = game.unlocked(n);
      final over = open && hand.mouse && r.contains(hand.at);
      if (over) shown = n;
      final done = open && n < game.best;
      final top = n == now || now == null && n == game.best;
      _round(r.shift(const Offset(0, 1.6)), 5, _fill(const Color(0x88000000)));
      _round(
        r,
        5,
        open
            ? _shade(
                r,
                top
                    ? const [Color(0xFFF2784E), Color(0xFFC23A2A)]
                    : over
                    ? const [Color(0xFF8468B8), Color(0xFF4E3880)]
                    : const [Color(0xFF64508E), Color(0xFF382858)],
              )
            : _fill(const Color(0xCC241C30)),
      );
      _round(
        r.deflate(.6),
        4.5,
        _line(
          top || over
              ? const Color(0xFFFFE08A)
              : open
              ? const Color(0x66FFE3B0)
              : const Color(0x22FFFFFF),
          top || over ? 1.2 : .7,
        ),
      );
      _text(
        '$n',
        r.left + 7,
        r.top + 2.2,
        size: 13,
        color: open ? _paper : const Color(0xFF6A5E74),
      );
      _text(
        n == now
            ? '이어하기'
            : open
            ? '할당 ${won(Balance.quotas[n - 1])}'
            : '잠김',
        r.left + 7,
        r.top + 18,
        size: 6.2,
        color: n == now
            ? const Color(0xFFFFE8B0)
            : open
            ? const Color(0xFFCDBFE0)
            : const Color(0xFF6A5E74),
      );
      final at = Offset(r.right - 9, r.top + 9);
      if (done) {
        _c.drawCircle(at, 4.6, _fill(_greenText));
        _c.drawPath(
          Path()
            ..moveTo(at.dx - 2, at.dy)
            ..lineTo(at.dx - .5, at.dy + 1.8)
            ..lineTo(at.dx + 2.3, at.dy - 1.8),
          _line(_paper, 1.3),
        );
      } else if (!open) {
        const gray = Color(0xFF6A5E74);
        _c.drawArc(
          Rect.fromCenter(center: at, width: 5, height: 7),
          math.pi,
          math.pi,
          false,
          _line(gray, 1.2),
        );
        _round(
          Rect.fromCenter(center: at + const Offset(0, 2), width: 8, height: 6),
          1.4,
          _fill(gray),
        );
      }
    }
    _text(
      '$shown. ${Chapter.of(shown).title}',
      306,
      6,
      size: 9,
      color: _gold,
      align: 1,
    );
    _text(
      Chapter.of(shown).line,
      306,
      18,
      size: 7.4,
      color: const Color(0xFFE8C9A8),
      align: 1,
    );
    _button(Stall.menuBack, '돌아가기');
  }

  void _night() {
    _dim(.88, .94);
    _text('챕터 ${game.number} 마감', 30, 5, size: 14);
    _text('가진 돈 ${won(game.money)}', 290, 4, size: 10, color: _gold, align: 1);
    _text(
      '다음 할당 ${won(Balance.quotas[game.number])}',
      290,
      17,
      size: 9,
      color: _orange,
      align: 1,
    );
    _text(
      '“${Chapter.of(game.number).line}”',
      30,
      23.5,
      size: 8,
      color: const Color(0xFFE8C9A8),
    );
    if (day.phase == Phase.over) {
      int n(Fault f) => day.faults[f] ?? 0;
      _text(
        '번 돈 ${won(day.money)} - 할당 ${won(day.rules.quota)}'
        ' (시간 보너스 ${won(day.timeBonus)})',
        160,
        36,
        size: 8,
        align: .5,
      );
      _text(
        '대접 ${day.served}명 · 놓침 ${day.lost}명 · 먹튀 ${day.escaped}명 · '
        '실수 면 ${n(Fault.noodle)}, 육수 ${n(Fault.broth)}, '
        '토핑 ${n(Fault.topping)}',
        160,
        46,
        size: 7.5,
        color: _muted,
        align: .5,
      );
    }
    _text(
      '다음 챕터 ${game.number + 1} · ${Chapter.of(game.number + 1).title}',
      160,
      56.5,
      size: 8.5,
      color: _gold,
      align: .5,
    );
    for (final (i, g) in game.offers.indexed) {
      final r = Stall.shopRow(i);
      final over = hand.mouse && r.contains(hand.at);
      final done = game.bought.contains(g), can = game.canBuy(g);
      _round(
        r,
        6,
        can
            ? _shade(
                r,
                over
                    ? const [Color(0xFFAA6B42), Color(0xFF7C482C)]
                    : const [Color(0xFF8A5433), Color(0xFF643923)],
              )
            : _fill(const Color(0xFF2C2433)),
      );
      _round(r, 6, _line(Color(can ? 0x66FFD08A : 0x1AFFFFFF), .6));
      final color = can || done ? _paper : _muted;
      _gearIcon(g, Offset(r.left + 13, r.center.dy), can || done);
      _text(g.label, r.left + 27, r.top + 2.2, size: 9.5, color: color);
      // 단계 표시
      for (var n = 0; n < g.max; n++) {
        final dot = Rect.fromLTWH(r.left + 27.5 + n * 9, r.top + 15.5, 7, 3);
        _round(
          dot,
          1.5,
          _fill(n < game.level(g) ? _gold : const Color(0xFF4A3A44)),
        );
      }
      if (g.unlock == game.number && game.level(g) == 0) {
        final w = _width('새로 나옴', 6.5) + 6;
        final tag = Rect.fromLTWH(r.left + 58, r.top + 13, w, 8);
        _round(tag, 4, _fill(_red));
        _text('새로 나옴', tag.center.dx, tag.top + .2, size: 6.5, align: .5);
      }
      _text(g.effect, r.left + 92, r.top + 6.4, size: 8, color: color);
      _text(
        done ? '올렸다!' : won(game.cost(g)),
        r.right - 9,
        r.top + 5,
        size: 10,
        color: done ? _green : color,
        align: 1,
      );
    }
    if (game.offers.isEmpty) {
      _text('더 올릴 장비가 없다', 160, 96, size: 11, color: _muted, align: .5);
    }
    _button(Stall.nextButton, '다음 챕터로');
  }

  void _failed() {
    _dim(.84, .95);
    _rain();
    _text('할당 실패…', 160, 26, size: 26, color: _orange, align: .5);
    final short = day.rules.quota - day.money;
    _text('${won(short)}이 모자랐다', 160, 64, size: 14, color: _gold, align: .5);
    _bar(
      const Rect.fromLTWH(90, 86, 140, 6),
      day.money / day.rules.quota,
      _orange,
      const Color(0xFF3B3340),
    );
    _text(
      '번 돈 ${won(day.money)} / ${won(day.rules.quota)}',
      160,
      95,
      size: 8.5,
      align: .5,
    );
    int n(Fault f) => day.faults[f] ?? 0;
    _text(
      '놓친 손님 ${day.lost}명 · 먹튀 ${day.escaped}명 · 실수  면 ${n(Fault.noodle)}'
      ' · 육수 ${n(Fault.broth)} · 토핑 ${n(Fault.topping)}',
      160,
      111,
      size: 8,
      color: _muted,
      align: .5,
    );
    _button(Stall.leftButton, '다시 도전');
    _button(Stall.rightButton, '처음부터');
  }

  void _ending() {
    _dim(.8, .94);
    _glow(const Offset(160, 52), 120, const Color(0x55FFB050));
    _confetti();
    _text('가게를 지켰다!', 160, 34, size: 26, color: _gold, align: .5);
    _text('“천사와 악마가 한 상에서 웃었다”', 160, 74, size: 11, align: .5);
    _text(
      '20챕터를 모두 마쳤다 · 남은 돈 ${won(game.money)}',
      160,
      96,
      size: 11,
      align: .5,
    );
    _button(Stall.button, '처음으로');
  }

  @override
  bool shouldRepaint(StallPainter old) => old.game != game || old.hand != hand;
}
