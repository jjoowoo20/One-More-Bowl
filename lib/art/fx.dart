import 'dart:math' as math;
import 'dart:ui';

import '../game/balance.dart';
import '../game/campaign.dart';
import '../game/chapters.dart';
import '../game/ramen_day.dart';
import '../game/snack_day.dart';
import '../game/sound.dart';
import 'layout.dart';

enum SparkKind { coin, heart, star, drop, leek }

class Spark {
  Spark(
    this.kind,
    this.from,
    this.velocity,
    this.life, {
    this.delay = 0,
    this.to,
    this.color = const Color(0xFFFFFFFF),
    this.seed = 0,
  });
  final SparkKind kind;
  final Offset from, velocity;

  /// 정해져 있으면 튀어 올랐다가 그리로 떨어진다.
  final Offset? to;
  final double life, delay;
  final Color color;
  final int seed;
  double age = 0;

  /// 0..1. 아직 나오기 전이면 음수.
  double get k => (age - delay) / life;

  Offset get at {
    final k = this.k.clamp(0.0, 1.0);
    final to = this.to;
    if (to != null) {
      final u = 1 - k;
      return from * (u * u) + (from + velocity) * (2 * u * k) + to * (k * k);
    }
    final s = k * life;
    final pull = kind == SparkKind.drop ? 90.0 : 14.0;
    return from + velocity * s + Offset(0, pull * s * s);
  }
}

/// 퐁당! 치이익~ 같은 만화 글자.
class Word {
  Word(this.text, this.at, this.color, this.size, this.life);
  final String text;
  final Offset at;
  final Color color;
  final double size;
  double age = 0;
  final double life;
}

/// 규칙과 상관없는 눈요기와 소리. 지난 프레임과 달라진 것을 보고 터뜨린다.
class Fx {
  Fx(this.sound);

  final StallSound sound;
  double t = 0;

  /// 화면에 보이는 돈. 진짜 돈을 따라 드르륵 올라간다.
  double shown = 0;
  double lastSale = -100, lastCombo = -100;
  final List<Spark> sparks = [];
  final List<Word> words = [];
  final _random = math.Random();
  final _seen = Expando<bool>();

  /// 이미 퐁당 소리를 낸 덩이 수.
  final _sunk = Expando<int>();

  double _shake = 0, _bowlHit = -100, _leekAt = -100;

  // 지난 프레임의 모습
  RamenDay? _day;
  Stage? _stage;
  Bowl? _bowl;
  bool _hadNoodles = false, _hadLeek = false, _hadMeat = false;
  bool _hadEgg = false;
  Soup _soup = Soup.tonkotsu;
  final _orders = Expando<Order>();
  int _side = 0, _shakes = 0, _gear = 0;
  bool _meatReady = false, _burnt = false, _filled = false, _last30 = false;
  List<bool> _ready = [];
  Runner? _runner;
  Group? _group;
  bool _groupDone = false, _groupFailed = false;
  int _caught = 0;
  bool _finished = false;
  List<Customer?> _seats = [];

  Offset get shake => _shake <= 0
      ? Offset.zero
      : Offset(math.sin(t * 71), math.cos(t * 83)) * (_shake * 6);

  /// 그릇이 눌렸다 펴지는 정도. 1이면 그대로.
  double get squash {
    final s = t - _bowlHit;
    return s < 0 || s > .5 ? 1 : 1 - .13 * math.cos(s * 26) * math.exp(-s * 9);
  }

  /// 그릇에 내려앉은 파의 수(최대 8).
  int get leeksLanded => ((t - _leekAt - .36) / .045).floor().clamp(0, 8);

  double _spread(double w) => (_random.nextDouble() - .5) * w;

  void _say(
    String text,
    Offset at, [
    Color color = const Color(0xFFFFF4E0),
    double size = 13,
    double life = .9,
  ]) => words.add(Word(text, at, color, size, life));

  void _splash(Offset at, Color color, int n, [double power = 1]) {
    for (var i = 0; i < n; i++) {
      sparks.add(
        Spark(
          SparkKind.drop,
          at + Offset(_spread(14), 0),
          Offset(_spread(75), -28 - _random.nextDouble() * 32) * power,
          .5 + _random.nextDouble() * .25,
          color: color,
        ),
      );
    }
  }

  void tick(double dt, Campaign game) {
    t += dt;
    _shake = math.max(0, _shake - dt);
    for (final s in sparks) {
      s.age += dt;
    }
    sparks.removeWhere((s) => s.k >= 1);
    for (final w in words) {
      w.age += dt;
    }
    words.removeWhere((w) => w.age >= w.life);

    final fight = game.stage == Stage.challenge ? game.fight : null;
    final day = game.day;
    final target = day.money.toDouble();
    shown = target < shown || target - shown < 60
        ? target
        : shown + (target - shown) * math.min(1, dt * 5);

    if (_stage != null && _stage != game.stage) {
      sound.play(switch (game.stage) {
        Stage.night || Stage.ending || Stage.challengeOver => 'finish',
        Stage.failed => 'bad',
        Stage.challenge => 'group',
        _ => 'click',
      });
    }
    if (_stage == Stage.night && game.bought.length > _gear) {
      sound.play('coin');
    }
    if (game.stage == Stage.day && _day == day) _watch(day);
    final open = game.stage == Stage.day;
    if (open && _day != day || open && _stage == Stage.title) {
      _say(
        '챕터 ${day.rules.number} · ${Chapter.of(day.rules.number).title}',
        const Offset(160, 66),
        const Color(0xFFFFF4E0),
        16,
        2.6,
      );
      _say(
        '오늘 할당 ${won(day.rules.quota)}',
        const Offset(160, 92),
        const Color(0xFFFFD27A),
        20,
        2.6,
      );
      sound.play('group');
    }
    sound.loop(
      'pour',
      fight?.pouring ?? open && day.pouring && day.bowl.broth < 1,
    );
    if (fight != null) _watchFight(fight, dt);
    sound.loop('rain', open && day.rules.rainy);
    sound.loop('music', game.stage != Stage.title);

    _stage = game.stage;
    _gear = game.bought.length;
    day.notes.clear();
    _remember(day);
  }

  void _remember(RamenDay day) {
    final b = day.bowl;
    _day = day;
    _bowl = b;
    _hadNoodles = b.cooked != null;
    _hadLeek = b.scallion;
    _hadMeat = b.chashu != null;
    _hadEgg = b.egg;
    _soup = b.soup;
    _filled = _inLine(b);
    _side = day.grill?.down ?? 0;
    _meatReady = _sideReady(day.grill);
    _burnt = day.grill?.burnt ?? false;
    _shakes = day.strainer?.shakes ?? 0;
    _ready = [for (final p in day.pots) _potReady(p)];
    _seats = List.of(day.seats);
    _last30 = day.timeLeft <= 30;
    _runner = day.runner;
    _group = day.group;
    _groupDone = day.group?.done ?? false;
    _groupFailed = day.group?.failed ?? false;
    _caught = day.caught;
    _finished = day.finished;
  }

  static bool _inLine(Bowl b) => (b.broth - b.line).abs() <= b.brothSlack;
  static bool _sideReady(Chashu? m) => m != null && m.sides[m.down] >= m.from;
  bool _potReady(Noodles? p) =>
      p != null &&
      Firmness.values.any(
        (f) =>
            (p.cooked - f.seconds).abs() <=
            (_day?.rules.cookSlack ?? Balance.cookSlack),
      );

  void _watch(RamenDay day) {
    const gold = Color(0xFFFFD27A), water = Color(0xFFBCE3E6);
    const soup = Color(0xFFF2DDB4), red = Color(0xFFFF6A50);
    const green = Color(0xFFB5F09A);

    for (var i = 0; i < day.pots.length; i++) {
      final p = day.pots[i];
      final at = Offset(Stall.pot(i, day.pots.length).center.dx, 136);
      // 건졌다가 도로 넣은 면은 새로 넣은 것이 아니다.
      if (p != null && p.portions > (_sunk[p] ?? 0)) {
        _sunk[p] = p.portions;
        final again = p.portions > 1;
        _splash(at, water, 16);
        _say(again ? '곱빼기!' : '퐁당!', at - const Offset(0, 14), water);
        sound.play('plop');
      }
      if (_potReady(p) && !_ready[i]) sound.play('ready');
    }

    final shakes = day.strainer?.shakes ?? 0;
    if (shakes > _shakes) {
      final done = shakes == Balance.shakesNeeded;
      _splash(const Offset(118, 112), water, 10);
      if (shakes <= Balance.shakesNeeded) {
        _say(
          done ? '다 털었다!' : '착!',
          const Offset(112, 84),
          done ? gold : water,
        );
      }
      sound.play(done ? 'ready' : 'swish');
    }

    final g = day.grill;
    if (g != null) {
      const at = Offset(42, 155);
      final fresh = _seen[g] != true;
      if (fresh || g.down != _side) {
        _seen[g] = true;
        _say('치이익~', at - const Offset(4, 16), gold);
        for (var i = 0; i < 12; i++) {
          sparks.add(
            Spark(
              SparkKind.star,
              at + Offset(_spread(20), 0),
              Offset(_spread(60), -20 - _random.nextDouble() * 30),
              .5,
              color: const Color(0xFFFFB060),
            ),
          );
        }
        sound.play('sizzle');
      } else {
        if (_sideReady(g) && !_meatReady) sound.play('ready');
        if (g.burnt && !_burnt) {
          _say('탔다!', at - const Offset(0, 16), red, 15);
          _shake = .25;
          sound.play('bad');
        }
      }
    }

    final b = day.bowl;
    const rim = Offset(160, 143);
    if (b == _bowl) {
      if (b.cooked != null && !_hadNoodles) {
        _bowlHit = t;
        _splash(rim, b.broth > .2 ? soup : water, 8);
        _say('착지!', rim - const Offset(0, 20));
        sound.play('tap');
      }
      if (b.chashu != null && !_hadMeat) {
        _bowlHit = t;
        _splash(rim, b.broth > .2 ? soup : gold, 8);
        _say('턱!', rim - const Offset(0, 20), gold);
        sound.play('tap');
      }
      if (b.soup != _soup) {
        final miso = b.soup == Soup.miso;
        final color = Color(miso ? 0xFFD98A2E : 0xFF7A3E1C);
        for (var i = 0; i < 16; i++) {
          sparks.add(
            Spark(
              SparkKind.drop,
              Offset(244, miso ? 158 : 132),
              Offset(-46 + _spread(16), -44 + _spread(14)),
              .34,
              delay: i * .012,
              to: rim + Offset(_spread(18), 4),
              color: color,
            ),
          );
        }
        _bowlHit = t + .3;
        _say(
          b.soup == Soup.mixed
              ? '앗, 섞였다!'
              : miso
              ? '된장 풀기!'
              : '간장 쪼르륵~',
          const Offset(200, 98),
          b.soup == Soup.mixed ? red : gold,
          14,
        );
        sound.play(b.soup == Soup.mixed ? 'bad' : 'swish');
      }
      if (b.egg && !_hadEgg) {
        _bowlHit = t;
        _splash(rim, const Color(0xFFFFC04A), 12);
        _say('톡, 반숙!', rim - const Offset(0, 20), const Color(0xFFFFC04A));
        sound.play('tap');
      }
      if (b.scallion && !_hadLeek) _sprinkle(b, day.rules.egg);
      if (day.pouring) {
        if (_random.nextDouble() < .35) {
          _splash(Offset(163, 140 + (1 - b.broth) * 20), soup, 1, .5);
        }
        if (_inLine(b) && !_filled) {
          _say('지금!', rim - const Offset(0, 20), green, 15);
          sound.play('ready');
        }
      }
    }

    for (var i = 0; i < day.seats.length; i++) {
      final c = day.seats[i], before = _seats[i];
      final at = Offset(Stall.seatX(i, day.seats.length), 78);
      if (before != null && before != c && before.receipt == null) {
        _say('안 먹어!', at, red, 15);
        _shake = .3;
        sound.play('bad');
      }
      if (c == null) continue;
      if (c != before) {
        sound
          ..play('bell')
          ..welcome();
        _say('이랏샤이마세!', at + const Offset(0, 26), gold, 11);
      }
      final asked = _orders[c];
      _orders[c] = c.order;
      if (asked != null && asked != c.order && c.receipt == null) {
        _say('딸꾹! 바꿀래~', at + const Offset(0, 20), const Color(0xFFFFB0C8), 15);
        sound.play('hic');
      }
      final r = c.receipt;
      if (r == null || _seen[r] == true) continue;
      _seen[r] = true;
      // 진상의 돈은 잡아야 들어온다.
      if (c.kind == Kind.rude) {
        sound.play('tap');
      } else {
        _served(at, r, day.combo);
      }
    }

    _surprises(day, gold, red);
    for (final n in day.notes) {
      _note(day, n, gold, red);
    }
    if (day.finished && !_finished) {
      _say(
        '오늘 영업 종료!',
        const Offset(160, 68),
        const Color(0xFFB5F09A),
        27,
        2.3,
      );
      _say(
        '남은 시간 보너스 +${won(day.timeBonus)}',
        const Offset(160, 95),
        gold,
        15,
        2.3,
      );
      _coins(const Offset(160, 90), 16);
      sound.play('finish');
    }

    if (day.timeLeft <= 30 && !_last30) {
      _say(
        day.reached
            ? '마지막 30초!'
            : '30초! ${won(day.rules.quota - day.money)} 더!',
        const Offset(160, 84),
        red,
        20,
        1.4,
      );
      sound.play('bell');
    }
  }

  void _note(RamenDay day, Note n, Color gold, Color red) {
    final at = Offset(Stall.seatX(n.seat, day.seats.length), 92);
    switch (n.kind) {
      case NoteKind.scolded:
        _say('아이고 죄송…', at, gold, 14);
        sound.play('catch');
      case NoteKind.answered:
        _say('고마워요! +${won(Balance.askTip)}', at, gold, 13);
        _coins(at - const Offset(0, 14), 3);
        sound.play('coin');
      case NoteKind.ignored:
        _say('쳇…', at, red);
      case NoteKind.asked:
        sound.play('ready');
      case NoteKind.called:
        _say('냐옹~ 손님 와라!', Offset(Stall.catX(day.seats.length), 72), gold, 13);
        sound.play('meow');
      case NoteKind.fever:
        _say('피버 타임!', const Offset(160, 84), const Color(0xFFFF9A50), 28, 1.5);
        _shake = .3;
        sound.play('fever');
      case NoteKind.mischief:
        _shake = .45;
        final (text, name, spot) = switch (n.mischief!) {
          Mischief.bang => ('빨리 안 줘?!', 'bang', at),
          Mischief.leek => ('와장창! 파 엎었다!', 'crash', const Offset(250, 100)),
          Mischief.ladle => ('국자 압수!', 'crash', const Offset(224, 104)),
        };
        _say(text, spot, red, 16, 1.2);
        sound.play(name);
        if (n.mischief != Mischief.leek) return;
        for (var i = 0; i < 46; i++) {
          sparks.add(
            Spark(
              SparkKind.leek,
              Offset(284 + _spread(40), 134),
              Offset(_spread(190), -20 - _random.nextDouble() * 60),
              .9,
              seed: i,
            ),
          );
        }
    }
  }

  // ---- 도전 모드

  double _tossAt = -100, _flipAt = -100;
  double get tossing => ((t - _tossAt) / .32).clamp(0, 1) % 1;
  double get flipping => ((t - _flipAt) / .4).clamp(0, 1) % 1;

  static const _itemColors = {
    Item.oil: Color(0xFFF5CF5A),
    Item.egg: Color(0xFFFFD34E),
    Item.rice: Color(0xFFFFFAEC),
    Item.ham: Color(0xFFF08E8E),
    Item.shrimp: Color(0xFFFF9468),
    Item.soy: Color(0xFF7A3E1C),
    Item.kimchi: Color(0xFFE0503A),
    Item.sesame: Color(0xFFD9A04A),
    Item.batter: Color(0xFFFFEFC8),
    Item.octopus: Color(0xFFD06A7E),
    Item.cheese: Color(0xFFF7C744),
    Item.ginger: Color(0xFFF0607A),
    Item.cabbage: Color(0xFFB4E08E),
    Item.pork: Color(0xFFF0958E),
    Item.sauce: Color(0xFF7A3A20),
    Item.mayo: Color(0xFFFFF3C8),
    Item.bonito: Color(0xFFEFB093),
  };

  double _hitAt = -100, _rageAt = -100;

  /// 보스가 맛있어서 출렁이는 정도와, 화나서 덮치는 정도.
  double get bossHit {
    final s = t - _hitAt;
    return s < 0 || s > 1.2 ? 0 : math.sin(s * 15) * math.exp(-s * 3.2);
  }

  double get bossRage {
    final s = (t - _rageAt) / .55;
    return s < 0 || s > 1 ? 0 : math.sin(s * math.pi);
  }

  /// HP가 깎인 만큼 밝은 자국이 천천히 따라온다.
  double shownHp = 0;

  void _watchFight(BossFight s, double dt) {
    final gap = shownHp - s.hp;
    shownHp = gap < 0 || gap < 2
        ? s.hp.toDouble()
        : shownHp - gap * math.min(1, dt * 2.6);
    final boss = Stall.boss.center;
    const gold = Color(0xFFFFD27A), red = Color(0xFFFF6A50);
    const fire = Offset(160, 140);
    for (final p in s.pops) {
      final sound_ = p.sound;
      if (sound_ != null) sound.play(sound_);
      switch (p.kind) {
        case PopKind.add:
          final i = p.item!;
          final from = Stall.snackItem(s.food, i).center;
          for (var n = 0; n < 24; n++) {
            sparks.add(
              Spark(
                i == Item.leek ? SparkKind.leek : SparkKind.drop,
                from + Offset(_spread(14), _spread(8)),
                Offset(
                  (fire.dx - from.dx) * .5 + _spread(30),
                  -52 + _spread(24),
                ),
                .36,
                delay: n * .009,
                to: fire + Offset(_spread(66), _spread(14)),
                color: _itemColors[i] ?? gold,
                seed: n,
              ),
            );
          }
          _say('${p.text}!', from - const Offset(0, 14), gold, 12);
        case PopKind.good:
          if (p.text == '촥!' || p.text == '고슬고슬!' || p.text == '휘휘') {
            _tossAt = t;
          }
          if (p.text == '뒤집기!') _flipAt = t;
          _say(
            p.text,
            fire + Offset(_spread(40), -32),
            p.sound == 'ready' ? const Color(0xFFB5F09A) : gold,
            p.sound == 'ready' ? 16 : 12,
          );
          _splash(fire, const Color(0xFFFFB060), 5);
        case PopKind.bad:
          _say(p.text, fire - const Offset(0, 28), red, 14);
          _shake = .2;
        case PopKind.hit:
          final great = p.sound == 'perfect';
          _hitAt = t;
          _shake = great ? .22 : .08;
          _say(
            p.text,
            boss - const Offset(0, 6),
            great ? gold : const Color(0xFFD8C8C0),
            great ? 21 : 14,
            1.3,
          );
          for (var n = 0; n < (great ? 34 : 6); n++) {
            sparks.add(
              Spark(
                n.isEven ? SparkKind.heart : SparkKind.star,
                boss + Offset(_spread(80), 10 + _spread(30)),
                Offset(_spread(120), -24 - _random.nextDouble() * 36),
                1.1,
                delay: n * .008,
                color: const Color(0xFFFFDA78),
              ),
            );
          }
        case PopKind.parry:
          _hitAt = t;
          _shake = .2;
          _say(p.text, boss, const Color(0xFF9AD0FF), 17);
          _splash(boss, const Color(0xFF9AD0FF), 16);
        case PopKind.taunt:
          _rageAt = t;
          _shake = .45;
          _say(p.text, boss - const Offset(0, 14), red, 19, 1.3);
        case PopKind.hurt:
          for (var n = 0; n < 14; n++) {
            sparks.add(
              Spark(
                SparkKind.drop,
                const Offset(99, 10),
                Offset(_spread(90), 10 + _random.nextDouble() * 30),
                .7,
                color: const Color(0xFFFF5A68),
              ),
            );
          }
          _say('목숨 -1', const Offset(99, 30), red, 14, 1.3);
      }
    }
    s.pops.clear();
  }

  void _surprises(RamenDay day, Color gold, Color red) {
    const middle = Offset(160, 84);
    final g = day.group;
    if (g != null && g != _group) {
      _say('단체 손님 ${g.size}명!', middle, const Color(0xFF9AD0FF), 22);
      sound.play('group');
    } else if (g != null) {
      if (g.done && !_groupDone) {
        _say('단체 완료! +${won(Balance.groupBonus)}', middle, gold, 19);
        _coins(const Offset(160, 90), 12);
        sound.play('finish');
      }
      if (g.failed && !_groupFailed) {
        _say('단체가 실망했다…', middle, red, 15);
      }
    }

    final r = day.runner, before = _runner;
    if (r != null && r != before) {
      _say('먹튀다!', Offset(Stall.seatX(r.seat, day.seats.length), 70), red, 20);
      _shake = .3;
      sound.play('alarm');
    }
    if (r == null && before != null) {
      final at = Stall.runner(before.seat, day.seats.length, before.k);
      final spot = Offset(at.dx.clamp(50, 270), at.dy);
      if (day.caught > _caught) {
        final paid = before.who.receipt!.paid + Balance.catchBonus;
        _say('잡았다! +${won(paid)}', spot, gold, 17);
        _coins(spot, 14);
        _shake = .2;
        sound.play('catch');
        sound.play('coin');
      } else {
        _say('먹튀당했다…', spot, red, 17);
        sound.play('bad');
      }
    }
  }

  void _coins(Offset at, int n) {
    lastSale = t;
    for (var i = 0; i < n; i++) {
      sparks.add(
        Spark(
          SparkKind.coin,
          at + Offset(_spread(30), 0),
          Offset(_spread(90), -40 + _spread(20)),
          .8,
          delay: i * .04,
          to: Stall.purse,
        ),
      );
    }
  }

  /// 파를 한 줌 집어 높이서 촤르르 뿌린다.
  void _sprinkle(Bowl b, bool half) {
    _leekAt = t;
    final top = 140 + (b.broth > .4 ? (1 - b.broth) * 21 : 8.0);
    for (var i = 0; i < 34; i++) {
      final land = Offset(160 + _spread(34), top);
      sparks.add(
        Spark(
          SparkKind.leek,
          Offset((half ? 272 : 288) + _spread(22), 134 + _spread(12)),
          Offset(-82 + _spread(40), -88 + _spread(26)),
          .42 + _random.nextDouble() * .1,
          delay: i * .011,
          to: land,
          seed: i,
        ),
      );
    }
    // 떨어지면서 몇 조각은 톡톡 튄다.
    for (var i = 0; i < 14; i++) {
      sparks.add(
        Spark(
          i % 3 == 0 ? SparkKind.star : SparkKind.drop,
          Offset(160 + _spread(34), top),
          Offset(_spread(60), -30 - _random.nextDouble() * 25),
          .45,
          delay: .42 + i * .025,
          color: const Color(0xFFA8E88C),
        ),
      );
    }
    _bowlHit = t + .42;
    _say('촤르르~', const Offset(200, 98), const Color(0xFFB5F09A), 16);
    sound.play('leek');
  }

  void _served(Offset at, Receipt r, int combo) {
    lastSale = t;
    for (var i = 0; i < math.min(14, r.paid ~/ 1000); i++) {
      sparks.add(
        Spark(
          SparkKind.coin,
          at + Offset(_spread(16), 12),
          Offset(_spread(70), -40 + _spread(20)),
          .75,
          delay: i * .05,
          to: Stall.purse,
        ),
      );
    }
    sound.play('coin');
    if (r.faults.isNotEmpty) {
      sound.play('bad');
      return;
    }
    sound.play('perfect');
    if (combo > 1) {
      lastCombo = t;
      _say(
        '$combo연속!',
        at + const Offset(0, 4),
        const Color(0xFFFFD27A),
        math.min(26, 15 + combo * 2),
      );
    }
    for (var i = 0; i < 14 + math.min(combo, 6) * 4; i++) {
      sparks.add(
        Spark(
          i.isEven ? SparkKind.heart : SparkKind.star,
          at + Offset(_spread(26), _spread(12)),
          Offset(_spread(70 + combo * 8), -18 - _random.nextDouble() * 26),
          1.1,
          delay: i * .012,
          color: const Color(0xFFFFDA78),
        ),
      );
    }
  }
}
