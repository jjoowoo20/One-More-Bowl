import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';

import '../game/balance.dart';
import '../game/campaign.dart';
import '../game/ramen_day.dart';
import 'layout.dart';

enum Held { nothing, rawNoodles, strainer, bowl, meat }

/// 손에 든 것과 손의 위치.
class Hand {
  Held held = Held.nothing;
  Offset at = Offset.zero;
}

const _ink = Color(0xFF17131F);
const _paper = Color(0xFFFFF3DC);
const _noodle = Color(0xFFF2CF73);
const _noodleDark = Color(0xFFD3A548);
const _soup = Color(0xFF9A4F24);
const _green = Color(0xFF69B45A);
const _red = Color(0xFFC8402F);
const _water = Color(0xFF7FB7C9);

class StallPainter extends CustomPainter {
  StallPainter(this.game, this.hand, Listenable repaint)
      : super(repaint: repaint);

  final Campaign game;
  RamenDay get day => game.day;
  final Hand hand;

  late Canvas _c;
  final _p = Paint()..isAntiAlias = false;
  static final Map<(String, double, Color), TextPainter> _texts = {};

  /// 웹은 한글 글꼴을 나중에 받아 오므로, 도착하면 글자를 새로 짜야 한다.
  static void forgetText() {
    for (final t in _texts.values) {
      t.dispose();
    }
    _texts.clear();
  }

  void _box(double x, double y, double w, double h, Color color) =>
      _c.drawRect(Rect.fromLTWH(x, y, w, h), _p..color = color);

  /// 한 줄씩 쌓아 만든 도트 타원.
  void _blob(double cx, double cy, double rx, double ry, Color color) {
    for (var y = -ry; y < ry; y++) {
      final k = (y + .5) / ry;
      final half = (rx * math.sqrt(1 - k * k)).roundToDouble();
      if (half > 0) _box(cx - half, cy + y, half * 2, 1, color);
    }
  }

  void _text(String s, double x, double y,
      {double size = 8, Color color = _paper, double align = 0}) {
    // 시계와 돈처럼 계속 바뀌는 글자가 쌓이지 않게 가끔 비운다.
    if (_texts.length > 300) forgetText();
    final t = _texts.putIfAbsent(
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
    t.paint(_c, Offset(x - t.width * align, y));
  }

  @override
  void paint(Canvas canvas, Size size) {
    _c = canvas;
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    canvas.scale(size.width / Stall.width);
    _alley();
    for (var i = 0; i < day.seats.length; i++) {
      final c = day.seats[i];
      if (c != null) _customer(c, Stall.seatX(i, day.seats.length));
    }
    _counter();
    for (var i = 0; i < day.seats.length; i++) {
      final c = day.seats[i];
      if (c != null) _bubble(c, Stall.seatX(i, day.seats.length));
    }
    _hud();
    _inHand();
    switch (game.stage) {
      case Stage.title:
        _title();
      case Stage.day:
        break;
      case Stage.night:
        _night();
      case Stage.ending:
        _ending();
    }
    canvas.restore();
  }

  void _alley() {
    _box(0, 0, 320, 114, const Color(0xFF1D1B33));
    // 뒤쪽 건물과 불 켜진 창
    const tops = [30.0, 22.0, 38.0, 26.0, 34.0, 20.0, 30.0];
    for (var i = 0; i < tops.length; i++) {
      final x = i * 48.0 - 8;
      _box(x, tops[i], 46, 114 - tops[i],
          i.isEven ? const Color(0xFF282440) : const Color(0xFF2F2A4A));
      for (var w = 0; w < 6; w++) {
        final lit = (i * 7 + w * 5) % 4 == 0;
        _box(x + 7 + (w % 2) * 20, tops[i] + 8 + (w ~/ 2) * 18, 9, 8,
            lit ? const Color(0xFFC99A4B) : const Color(0xFF1F1C33));
      }
    }
    // 간판
    if (day.seats.length <= 3) {
      _box(2, 24, 17, 42, _ink);
      _box(3, 25, 15, 40, _red);
      _text('라', 10.5, 29, size: 11, align: .5);
      _text('멘', 10.5, 45, size: 11, align: .5);
    }
    // 등불
    for (final x in [111.0, 209.0]) {
      _box(x, 14, 1, 8, _ink);
      _blob(x, 40, 17, 17, const Color(0x18FFB64A));
      _blob(x, 29, 7, 8, _red);
      _box(x - 7, 28, 14, 1, const Color(0xFFE8763F));
      _box(x - 3, 21, 6, 2, _ink);
      _box(x - 3, 36, 6, 2, _ink);
    }
    // 대기 줄
    for (var i = 0; i < math.min(day.line.length, 3); i++) {
      final x = 312.0 - i * 9;
      _blob(x, 76, 4, 5, const Color(0xFF453E63));
      _box(x - 4, 82, 8, 32, const Color(0xFF3B3557));
    }
    if (day.line.isNotEmpty) {
      _text('대기 ${day.line.length}', 317, 60, size: 7, align: 1);
    }
  }

  void _customer(Customer c, double x) {
    const suits = [Color(0xFF3E5575), Color(0xFF5A4A66), Color(0xFF4C5F55)];
    const hairs = [Color(0xFF2B2026), Color(0xFF4A3024), Color(0xFF1E2230)];
    const skin = Color(0xFFEBBE96);
    final student = c.kind == Kind.student;
    final suit = student ? const Color(0xFFD08A3C) : suits[c.look % 3], hair = hairs[(c.look ~/ 2) % 3];
    final eating = c.receipt != null;
    final bob = eating && (c.ate * 4).floor().isEven ? 1.0 : 0.0;
    final angry = !eating && c.patienceLeft < .3;

    _blob(x, 104, 19, 16, suit);
    _box(x - 19, 104, 38, 12, suit);
    if (student) {
      // 후드티와 가방끈
      _box(x - 8, 90, 16, 4, const Color(0xFFE5A85C));
      _box(x - 3, 94, 1, 8, _paper);
      _box(x + 3, 94, 1, 8, _paper);
      _box(x - 14, 92, 4, 22, const Color(0xFF3B4A78));
      _box(x + 10, 92, 4, 22, const Color(0xFF3B4A78));
    } else {
      _box(x - 4, 90, 8, 12, _paper);
      _box(x - 1, 92, 3, 14, _red);
    }
    final y = 74 + bob;
    _blob(x, y, 13, 14, hair);
    _blob(x, y + 3, 11, 11, skin);
    _box(x - 11, y - 7, 22, 4, hair);
    _box(x - 6, y + 1, 2, eating ? 1 : 3, _ink);
    _box(x + 4, y + 1, 2, eating ? 1 : 3, _ink);
    if (angry) {
      _box(x - 8, y - 2, 4, 1, _ink);
      _box(x + 4, y - 2, 4, 1, _ink);
      _box(x - 3, y + 9, 6, 1, _ink);
    } else {
      _box(x - 2, y + 8, 4, eating ? 3 : 1, _ink);
    }
    if (eating) {
      _box(x - 11, 97, 22, 3, _paper);
      _box(x - 9, 100, 18, 3, const Color(0xFFD9C7A8));
      _box(x - 7, 103, 14, 3, const Color(0xFFD9C7A8));
      _steam(x, 94);
    }
  }

  void _bubble(Customer c, double x) {
    const w = 72.0, top = 18.0, h = 32.0;
    final left = x - w / 2;
    _box(left - 1, top, w + 2, h, _ink);
    _box(left, top - 1, w, h + 2, _ink);
    _box(left, top, w, h, _paper);
    _box(x - 3, top + h, 6, 3, _paper);
    final r = c.receipt;
    if (r != null) {
      _text('+${won(r.paid)}', x, top + 3,
          size: 10,
          color: r.faults.isEmpty ? const Color(0xFF2F7D3A) : _red,
          align: .5);
      _text(r.comment, x, top + 18, size: 8, color: _ink, align: .5);
      return;
    }
    final o = c.order;
    _text('${o.portions > 1 ? '곱빼기' : '쇼유'} · ${o.firmness.label}', x, top + 2,
        size: 9, color: _ink, align: .5);
    const yes = Color(0xFF2F7D3A);
    final (toppings, color) = switch ((o.scallion, o.chashu)) {
      _ when !day.rules.chashu => o.scallion ? ('파 올려서', yes) : ('파 빼고', _red),
      (true, true) => ('파 + 차슈', yes),
      (true, false) => ('파만', yes),
      (false, true) => ('차슈만', yes),
      (false, false) => ('토핑 없이', _red),
    };
    _text(toppings, x, top + 14, size: 8, color: color, align: .5);
    final left01 = c.patienceLeft;
    _box(left + 5, top + 27, w - 10, 3, const Color(0xFFD9C7A8));
    _box(left + 5, top + 27, (w - 10) * left01, 3,
        left01 < .3 ? _red : _green);
  }

  void _steam(double x, double y) {
    for (var i = 0; i < 3; i++) {
      final k = (day.time * .7 + i / 3) % 1;
      _box((x - 6 + i * 6 + math.sin((day.time + i) * 3) * 2).roundToDouble(),
          (y - k * 12).roundToDouble(), 2, 3,
          _paper.withValues(alpha: .45 * (1 - k)));
    }
  }

  void _counter() {
    _box(0, 111, 320, 69, const Color(0xFF6B4129));
    _box(0, 111, 320, 3, const Color(0xFFA56A3F));
    for (var i = 0; i < 5; i++) {
      _box(i * 64 + 2, 116, 60, 62, const Color(0xFF50301F));
    }
    // 면
    final grill = day.rules.chashu;
    for (var i = 0; i < (grill ? 2 : 5); i++) {
      if (grill) {
        _noodleNest(30.0 + i * 20, 132);
        continue;
      }
      final x = 12.0 + (i % 3) * 20 + (i ~/ 3) * 10;
      _noodleNest(x, i < 3 ? 152 : 142);
    }
    _text('면', 6, 118);
    if (grill) _grill();
    // 솥
    for (var i = 0; i < day.pots.length; i++) {
      _pot(i);
    }
    // 그릇
    _text('그릇', 134, 118);
    if (hand.held != Held.bowl) _bowl(160, 140, day.bowl);
    if (day.rules.soggy && day.bowl.cooked != null) {
      final k = math.max(0.0, 1 - day.bowl.rested / day.rules.soggyAfter);
      _box(139, 171, 42, 5, _ink);
      _box(140, 172, 40, 3, const Color(0xFF6E7480));
      _box(140, 172, 40 * k, 3, k < .35 ? _red : _green);
    }
    // 육수
    _text('육수', 198, 118);
    _blob(224, 146, 22, 8, _ink);
    _box(202, 146, 44, 20, const Color(0xFF6E7480));
    _blob(224, 166, 22, 7, const Color(0xFF6E7480));
    _box(206, 148, 3, 18, const Color(0xFF949BA8));
    _blob(224, 146, 20, 6, _soup);
    if (day.pouring) {
      // 국자로 붓는 줄기
      _box(166, 131, 58, 2, const Color(0xFFB9BFCA));
      _blob(166, 132, 6, 4, const Color(0xFFB9BFCA));
      _box(164, 135, 3, 10, const Color(0xFFC06A32));
    } else {
      _box(232, 126, 2, 18, const Color(0xFFB9BFCA));
      _steam(222, 138);
    }
    // 토핑
    _text('파', 262, 118);
    _box(274, 124, 40, 24, _ink);
    _box(275, 125, 38, 22, const Color(0xFFB9BFCA));
    for (var i = 0; i < 28; i++) {
      _box(277 + (i * 11 % 33).toDouble(), 127 + (i * 7 % 17).toDouble(), 3, 2,
          i.isEven ? _green : const Color(0xFF9BD47F));
    }
    // 버리는 통
    _box(258, 154, 60, 2, const Color(0xFF6B4129));
    _box(292, 160, 18, 3, const Color(0xFF949BA8));
    _box(293, 164, 16, 13, const Color(0xFF6E7480));
    _box(297, 166, 1, 9, _ink);
    _box(304, 166, 1, 9, _ink);
    _text('버리기', 262, 162, size: 7);

    if (game.stage == Stage.day) {
      _box(66, 103, 188, 11, _ink.withValues(alpha: .85));
      _text(day.hint, 160, 103.5, size: 8, align: .5);
    }
  }

  void _noodleNest(double x, double y) {
    _blob(x, y, 9, 6, _noodleDark);
    _blob(x, y - 1, 8, 5, _noodle);
    _box(x - 5, y - 2, 9, 1, _noodleDark);
    _box(x - 3, y + 1, 8, 1, _noodleDark);
  }

  static Color _meatColor(double t) => t > Balance.meatTo
      ? const Color(0xFF2E211D)
      : t >= Balance.meatFrom
          ? const Color(0xFF9C5A34)
          : const Color(0xFFE59A8E);

  /// 보이는 쪽은 윗면이다.
  void _meat(double x, double y, Chashu m) {
    _blob(x, y + 1, 11, 6, _ink);
    _blob(x, y, 10, 5, _meatColor(m.sides[1 - m.down]));
    _box(x - 5, y - 2, 8, 1, const Color(0xFFF3D3BC));
    _box(x - 3, y + 1, 7, 1, const Color(0xFFF3D3BC));
  }

  void _grill() {
    _box(2, 145, 60, 2, const Color(0xFF6B4129));
    _text('차슈', 4, 148, size: 7);
    _box(24, 149, 37, 19, _ink);
    for (var i = 0; i < 6; i++) {
      _box(26 + i * 6, 150, 3, 17, const Color(0xFF565C68));
    }
    // 아랫면 굽기 막대. 초록 칸에서 뒤집는다.
    const full = 8.0, left = 5.0, w = 54.0;
    _box(left - 1, 171, w + 2, 6, _ink);
    _box(left + Balance.meatFrom / full * w, 172,
        (Balance.meatTo - Balance.meatFrom) / full * w, 4, _green);
    final m = day.grill;
    if (m == null) return;
    _meat(42, 158, m);
    _steam(42, 152);
    final k = math.min(m.sides[m.down] / full, 1.0);
    _box(left + k * w - 1, 169, 2, 9, m.burnt ? _red : _paper);
  }

  void _pot(int i) {
    final r = Stall.pot(i, day.pots.length);
    final x = r.center.dx, half = r.width / 2 - 6;
    final inside = day.pots[i];
    final cooked = inside?.cooked;
    if (i == 0) _text('솥', 70, 118);
    _box(x - half, 140, half * 2, 18, const Color(0xFF565C68));
    _blob(x, 158, half, 5, const Color(0xFF565C68));
    _blob(x, 140, half, 6, _ink);
    _blob(x, 140, half - 2, 5, _water);
    if (cooked != null) {
      _blob(x, 140, half - 6, 3, _noodle);
      for (var b = 0; b < 4; b++) {
        final k = (day.time * 2 + b * .3) % 1;
        if (k < .6) {
          _box((x - half + 6 + (b * 13) % (half * 2 - 12)).roundToDouble(),
              137 + (b % 3) * 2, 2, 2, _paper);
        }
      }
      _steam(x, 134);
    }
    if (inside != null && inside.portions > 1) {
      _text('곱빼기', x, 146, size: 7, color: _noodle, align: .5);
    }
    // 익힘 막대: 초록 칸이 '꼬들'과 '보통'.
    const full = 12.0;
    final w = half * 2, left = x - half;
    _box(left - 1, 164, w + 2, 6, _ink);
    for (final f in Firmness.values) {
      final from = (f.seconds - Balance.cookSlack) / full * w;
      _box(left + from, 165, Balance.cookSlack * 2 / full * w, 4, _green);
      _text(day.pots.length == 1 ? f.label : f.label[0],
          left + f.seconds / full * w, 170,
          size: 6,
          align: day.pots.length == 1
              ? .5
              : f == Firmness.firm
                  ? .8
                  : .2);
    }
    if (cooked != null) {
      final k = math.min(cooked / full, 1.0);
      _box(left + k * w - 1, 162, 2, 9, cooked > full ? _red : _paper);
    }
  }

  /// 옆에서 잘라 본 그릇. (x, y)는 윗면 가운데.
  void _bowl(double x, double y, Bowl b) {
    const rows = 24;
    double half(int i) => (24 - i * i / (rows * rows) * 11).roundToDouble();
    for (var i = 0; i < rows; i++) {
      _box(x - half(i), y + i, half(i) * 2, 1, _paper);
      if (i >= rows - 3) continue;
      final inner = half(i) - 2;
      final level = 1 - (i + .5) / (rows - 3);
      _box(x - inner, y + i, inner * 2, 1,
          level <= b.broth ? _soup : const Color(0xFF3A2A2C));
      if (b.cooked != null && i > (b.portions > 1 ? 4 : 7)) {
        _box(x - inner + 3, y + i, inner * 2 - 6, 1,
            i.isEven ? _noodle : _noodleDark);
      }
    }
    _box(x - 9, y + rows, 18, 2, const Color(0xFFD9C7A8));
    final m = b.chashu;
    if (m != null) _meat(x + 7, y + 6, m);
    if (b.scallion) {
      final surface = b.broth > .4
          ? ((1 - b.broth) * (rows - 3)).roundToDouble()
          : b.cooked != null
              ? 7.0
              : 18.0;
      for (var i = 0; i < 6; i++) {
        _box(x - 11 + i * 4, y + surface + (i % 2), 3, 2,
            i.isEven ? _green : const Color(0xFF9BD47F));
      }
    }
    // 육수 선
    final line = y + ((1 - Balance.brothLine) * (rows - 3)).roundToDouble();
    for (var dx = -20.0; dx < 20; dx += 4) {
      _box(x + dx, line, 2, 1, const Color(0xFFFF8A5C));
    }
    _box(x - 29, line - 1, 4, 3, const Color(0xFFFF8A5C));
    _box(x + 25, line - 1, 4, 3, const Color(0xFFFF8A5C));
  }

  void _inHand() {
    final x = hand.at.dx.roundToDouble(), y = hand.at.dy.roundToDouble();
    switch (hand.held) {
      case Held.nothing:
        break;
      case Held.rawNoodles:
        _noodleNest(x, y);
      case Held.bowl:
        _bowl(x, y - 12, day.bowl);
      case Held.meat:
        final m = day.meat;
        if (m != null) _meat(x, y, m);
      case Held.strainer:
        final s = day.strainer;
        if (s == null) return;
        _box(x + 8, y - 16, 3, 16, const Color(0xFF8A5A36));
        _blob(x, y, 11, 8, const Color(0xFF949BA8));
        _blob(x, y - 2, 9, 6, _noodle);
        _box(x - 5, y - 3, 10, 1, _noodleDark);
        for (var i = 0; i < Balance.shakesNeeded - s.shakes; i++) {
          final k = (day.time * 2 + i * .37) % 1;
          _box(x - 6 + i * 6, (y + 9 + k * 10).roundToDouble(), 2, 3, _water);
        }
    }
  }

  void _hud() {
    _box(0, 0, 320, 14, _ink);
    _text('${game.number}일차', 5, 2);
    final left = day.timeLeft.ceil();
    _text(
        day.closing
            ? '영업 끝 · 남은 손님까지만'
            : '${left ~/ 60}:${(left % 60).toString().padLeft(2, '0')}',
        160,
        2,
        color: left <= 30 ? const Color(0xFFFF8A5C) : _paper,
        align: .5);
    _text(won(day.money), 315, 2, color: _noodle, align: 1);
  }

  void _button(Rect r, String label, {bool on = true}) {
    _box(r.left - 1, r.top - 1, r.width + 2, r.height + 2,
        on ? _paper : const Color(0xFF6E7480));
    _box(r.left, r.top, r.width, r.height, on ? _red : const Color(0xFF3A3540));
    _text(label, r.center.dx, r.top + 4,
        size: 11, color: on ? _paper : const Color(0xFF949BA8), align: .5);
  }

  void _title() {
    _box(0, 0, 320, 180, _ink.withValues(alpha: .8));
    _text('한 그릇만 더', 160, 36, size: 30, align: .5);
    _text('${Balance.lastDay}일 안에 가게 빚 ${won(Balance.debt)}을 갚아야 한다', 160, 82,
        size: 10, color: _noodle, align: .5);
    if (game.canResume) {
      _text('${game.number}일차 · 남은 빚 ${won(game.debt)}', 160, 102,
          size: 9, align: .5);
      _button(Stall.leftButton, '이어하기');
      _button(Stall.rightButton, '처음부터');
    } else {
      _button(Stall.button, '가게 열기');
    }
  }

  void _night() {
    _box(0, 0, 320, 180, _ink.withValues(alpha: .9));
    _text('${game.number}일차 밤', 30, 6, size: 15);
    _text('가진 돈 ${won(game.money)}', 290, 5,
        size: 10, color: _noodle, align: 1);
    _text('남은 빚 ${won(game.debt)}', 290, 19,
        size: 10, color: const Color(0xFFFF8A5C), align: 1);
    if (day.phase == Phase.over) {
      int n(Fault f) => day.faults[f] ?? 0;
      _text(
          '번 돈 ${won(day.money)} · 대접 ${day.served}명 · 놓침 ${day.lost}명',
          160, 37, size: 9, align: .5);
      _text(
          '실수  면 ${n(Fault.noodle)} · 육수 ${n(Fault.broth)} · '
          '토핑 ${n(Fault.topping)}',
          160, 51, size: 8, align: .5);
    }
    for (final g in Gear.values) {
      final r = Stall.shopRow(g.index);
      final owned = game.gear.contains(g), can = game.canBuy(g);
      _box(r.left, r.top, r.width, r.height,
          can ? const Color(0xFF6B4129) : const Color(0xFF2C2732));
      final color = can ? _paper : const Color(0xFF949BA8);
      _text(g.label, r.left + 7, r.top + 5, size: 10, color: color);
      _text(g.effect, r.left + 70, r.top + 6, size: 8, color: color);
      _text(owned ? '있음' : won(g.cost), r.right - 7, r.top + 5,
          size: 10, color: owned ? _green : color, align: 1);
    }
    _button(Stall.leftButton, '빚 갚기', on: game.money > 0);
    _button(Stall.rightButton, '다음 날');
  }

  void _ending() {
    _box(0, 0, 320, 180, _ink.withValues(alpha: .9));
    final won_ = game.debt == 0;
    _text(won_ ? '빚을 다 갚았다!' : '가게를 넘겼다', 160, 34,
        size: 24, color: won_ ? _noodle : const Color(0xFFFF8A5C), align: .5);
    _text(
        won_
            ? '${game.number}일 만에 골목의 불을 지켰다'
            : '${won(game.debt)}이 모자랐다',
        160, 76, size: 11, align: .5);
    if (won_) _text('남은 돈 ${won(game.money)}', 160, 98, size: 10, align: .5);
    _button(Stall.button, '처음으로');
  }

  @override
  bool shouldRepaint(StallPainter old) => old.game != game || old.hand != hand;
}
