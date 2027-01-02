part of 'stall_painter.dart';

enum _Mood { calm, angry, chew, gulp, bliss }

/// 보스 세 마리. 발밑 가운데가 원점이고 위로 여든 칸쯤 된다.
extension _Boss on StallPainter {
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
    final image = Portraits.images[_fileOf(f.food)];
    if (image != null) {
      // 상에 엎드린 높이를 조리대 모서리에 맞춘다.
      final rest = switch (f.food) {
        Food.friedRice => 388.0,
        Food.takoyaki => 367.0,
        Food.okonomiyaki => 370.0,
      };
      const k = .25;
      final bite = switch (mood) {
        _Mood.chew => .018,
        _Mood.gulp => -.018,
        _ => 0.0,
      };
      _c.save();
      _c.scale(1 + bite, 1 - bite);
      final at = Rect.fromLTWH(
        -image.width * k / 2,
        -rest * k,
        image.width * k,
        image.height * k,
      );
      _sprite(('boss', f.food), at, () => _photo(image, at));
      _c.restore();
    }
    if (mood == _Mood.angry) _vein(const Offset(40, -72));
    if (mood == _Mood.chew || mood == _Mood.gulp) {
      _text('냠냠', 46, -78, size: 12, color: _gold, align: .5);
    }
    if (mood == _Mood.bliss) {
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

  static String _fileOf(Food food) => switch (food) {
    Food.friedRice => 'boss_dragon',
    Food.takoyaki => 'boss_angelcat',
    Food.okonomiyaki => 'boss_oni',
  };

  /// 화났을 때의 힘줄 표시.
  void _vein(Offset at) {
    final k = 1 + .12 * math.sin(fx.t * 12);
    for (final (w, color) in const [
      (4.6, Color(0xFFFFFFFF)),
      (2.4, Color(0xFFE0303A)),
    ]) {
      for (var i = 0; i < 4; i++) {
        _c.save();
        _c.translate(at.dx, at.dy);
        _c.scale(k);
        _c.rotate(i * math.pi / 2);
        _c.drawPath(
          Path()
            ..moveTo(1.8, -7)
            ..quadraticBezierTo(2, -2, 7, -1.8),
          _line(color, w),
        );
        _c.restore();
      }
    }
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
    Food.friedRice => const Color(0xFFFFE9E6),
    Food.takoyaki => const Color(0xFFFFF6F0),
    Food.okonomiyaki => const Color(0xFF6A70D0),
  };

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
    final cards = Portraits.images['boss_cards'];
    if (cards == null) {
      _dim(.84, .93);
    } else {
      _photo(cards, const Rect.fromLTWH(0, 0, 320, 180));
    }
    _text('누구에게 먹여 볼까?', 160, 2.4, size: 9, align: .5);
    for (final food in Food.values) {
      final r = Stall.foodCard(food.index);
      if (hand.mouse && r.contains(hand.at)) {
        _round(r, 9, _fill(const Color(0x22FFFFFF)));
        _round(r, 9, _line(const Color(0xFFFFF3C0), 2));
      }
      // 그림에 적힌 레벨 자리에 지금 도전할 레벨과 요리를 적는다.
      final done = game.cleared[food] ?? 0;
      final pill = Rect.fromCenter(
        center: Offset(const [59.0, 160.8, 261.5][food.index], 142.2),
        width: 76,
        height: 13.4,
      );
      _round(pill, 6.7, _fill(const Color(0xFF41284F)));
      _round(pill, 6.7, _line(const Color(0xAAFFE6F4), .8));
      _text(
        'Lv.${done + 1} ${food.label}',
        pill.center.dx,
        pill.top + 1.7,
        size: food.label.length > 5 ? 7.4 : 8.4,
        color: done > 0 ? const Color(0xFFFFE08A) : _paper,
        align: .5,
      );
    }
    _button(Stall.menuBack, '돌아가기');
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
