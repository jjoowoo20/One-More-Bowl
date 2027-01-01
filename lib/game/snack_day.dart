import 'dart:math';

import 'ramen_day.dart';

/// 도전 모드의 재료와 양념.
enum Item {
  oil('기름'),
  egg('계란'),
  rice('밥'),
  leek('파'),
  ham('햄'),
  shrimp('새우'),
  soy('간장'),
  kimchi('김치'),
  sesame('참기름'),
  batter('반죽'),
  octopus('문어'),
  cheese('치즈'),
  ginger('생강'),
  cabbage('양배추'),
  pork('삼겹살'),
  sauce('소스'),
  mayo('마요'),
  bonito('가쓰오');

  const Item(this.label);
  final String label;
}

enum Food {
  friedRice(
    '볶음밥',
    9000,
    [Item.oil, Item.egg, Item.rice, Item.leek, Item.ham, Item.shrimp],
    [Item.soy, Item.kimchi, Item.sesame],
    {Item.oil, Item.egg, Item.rice, Item.leek, Item.soy},
    [Item.ham, Item.shrimp, Item.kimchi],
    [Item.sesame],
  ),
  takoyaki(
    '타코야끼',
    10000,
    [Item.oil, Item.batter, Item.octopus, Item.cheese, Item.leek, Item.ginger],
    [Item.sauce, Item.mayo, Item.bonito],
    {Item.oil, Item.batter, Item.leek, Item.sauce},
    [Item.octopus, Item.cheese],
    [Item.ginger, Item.mayo, Item.bonito],
  ),
  okonomiyaki(
    '오코노미야키',
    12000,
    [Item.batter, Item.cabbage, Item.egg, Item.pork, Item.shrimp, Item.cheese],
    [Item.sauce, Item.mayo, Item.bonito],
    {Item.batter, Item.cabbage, Item.egg, Item.sauce},
    [Item.pork, Item.shrimp, Item.cheese],
    [Item.mayo, Item.bonito],
  );

  /// 이 요리를 주문하는 보스.
  String get boss => switch (this) {
    friedRice => '아기 화룡 화르르',
    takoyaki => '먹보 냥대장',
    okonomiyaki => '도깨비 쿵쾅이',
  };

  const Food(
    this.label,
    this.price,
    this.left,
    this.right,
    this.always,
    this.mains,
    this.extras,
  );
  final String label;
  final int price;

  /// 조리대 왼쪽과 오른쪽에 놓인 것.
  final List<Item> left, right;

  /// 언제나 들어가는 것, 하나만 고르는 것, 손님마다 다른 것.
  final Set<Item> always;
  final List<Item> mains, extras;
}

class SnackOrder {
  const SnackOrder(this.food, this.main, this.extras);
  final Food food;
  final Item main;
  final Set<Item> extras;

  Set<Item> get items => {...food.always, main, ...extras};
  String get title => '${main.label} ${food.label}';
}

/// 손을 [travel]만큼 왔다 갔다 한 횟수를 센다.
class Shaker {
  Shaker(this.travel, this._extreme);
  final double travel;
  double _extreme;
  bool _up = true;

  bool moveTo(double v) {
    if (_up ? v >= _extreme : v <= _extreme) {
      _extreme = v;
      return false;
    }
    if ((v - _extreme).abs() < travel) return false;
    _extreme = v;
    _up = !_up;
    return true;
  }
}

/// 불 위에서 만들고 있는 한 접시.
class Dish {
  Dish(this.food)
    : pieces = switch (food) {
        Food.friedRice => const [],
        Food.takoyaki => List.generate(6, (_) => Chashu(2.2, 6)),
        Food.okonomiyaki => [Chashu(3, 7.5)],
      };

  final Food food;
  final Set<Item> added = {};

  /// 뒤집어 굽는 것들. 차슈와 똑같이 양면을 따로 잰다.
  final List<Chashu> pieces;

  /// 타코야끼 반죽의 높이. 1이면 넘치기 직전.
  double batter = 0;

  /// 오코노미야키 반죽을 섞은 횟수와, 철판에 부었는지.
  int stirred = 0;
  bool poured = false;

  /// 볶음밥을 볶은 횟수와, 눌어붙은 정도.
  int tossed = 0;
  double scorch = 0;
  bool burnt = false;

  static const stirsNeeded = 6;
  static const tossesNeeded = 6;
  static const scorchLimit = 5.0;
  static const batterLine = .8;
  static const batterSlack = .1;

  bool has(Item i) => added.contains(i);
  bool get isEmpty => added.isEmpty && batter == 0;

  /// 불에서 할 일이 끝나 마무리 양념을 뿌려도 되는지.
  bool get cooked => switch (food) {
    Food.friedRice => tossed >= tossesNeeded && has(Item.soy),
    _ => pieces.every((p) => !p.raw) && (food == Food.takoyaki || poured),
  };

  /// 접시에 담아 들 수 있는지.
  bool get canServe => switch (food) {
    Food.friedRice => has(Item.rice),
    Food.takoyaki => batter > 0 && pieces.every((p) => p.sides[0] > 1),
    Food.okonomiyaki => poured && pieces.first.sides[0] > 1,
  };

  Receipt judge(SnackOrder order) {
    final faults = <Fault>{};
    final comments = <String>[];
    void wrong(Fault f, String comment) {
      faults.add(f);
      comments.add(comment);
    }

    switch (food) {
      case Food.friedRice:
        if (burnt) {
          wrong(Fault.noodle, '탄 맛이 나…');
        } else if (tossed < tossesNeeded) {
          wrong(Fault.noodle, '덜 볶았어');
        }
      case Food.takoyaki || Food.okonomiyaki:
        if (pieces.any((p) => p.burnt)) {
          wrong(Fault.noodle, '겉이 탔어');
        } else if (pieces.any((p) => p.raw)) {
          wrong(Fault.noodle, '속이 안 익었어');
        } else if (food == Food.takoyaki &&
            (batter - batterLine).abs() > batterSlack) {
          wrong(Fault.noodle, batter < batterLine ? '너무 작아' : '반죽이 넘쳤어');
        }
    }
    final want = order.items;
    const finish = {Item.soy, Item.sesame, Item.sauce, Item.mayo, Item.bonito};
    for (final i in Item.values) {
      if (want.contains(i) == has(i)) continue;
      final fault = finish.contains(i) ? Fault.topping : Fault.broth;
      if (faults.contains(fault)) continue;
      // 다른 주재료를 넣었으면 무엇을 시켰는지부터 말한다.
      final swapped = food.mains.contains(i) && !has(order.main);
      wrong(
        fault,
        swapped && food.mains.any(has)
            ? '${order.main.label} 시켰는데!'
            : has(i)
            ? '${i.label} 안 시켰어!'
            : '${i.label} 안 넣었어!',
      );
    }
    return Receipt(
      faults,
      comments.isEmpty ? '진짜 맛있다!' : comments.first,
      price: order.food.price,
    );
  }
}

/// 이번 주문에서 재료를 어떻게 해야 하는지.
/// 지금 넣기, 이따가 넣기, 다 넣음, 잘못 넣음, 넣으면 안 됨.
enum Need { now, later, done, wrong, never }

enum PopKind { add, good, bad, hit, hurt, taunt, parry }

/// 그림과 소리 쪽에 알려 줄 일.
class Pop {
  const Pop(this.kind, this.text, {this.sound, this.item});
  final PopKind kind;
  final String text;
  final String? sound;
  final Item? item;
}

/// 도전 모드의 보스전. 보스 한 마리가 주문하고, 맛있게 먹을수록 HP가 깎인다.
class BossFight {
  BossFight(this.food, {this.level = 1, Random? random})
    : _random = random ?? Random(),
      dish = Dish(food),
      maxHp = 550 + 150 * (level - 1) {
    hp = maxHp;
    _ask();
  }

  final Food food;
  final int level;
  final Random _random;
  final int maxHp;
  late int hp;
  Dish dish;

  late SnackOrder order;
  final List<Pop> pops = [];

  /// 목숨. 너무 기다리게 하거나 엉망인 접시를 내면 하나 깎인다.
  int hearts = 3;
  double time = 0;
  int served = 0, combo = 0, bestCombo = 0;
  bool pouring = false;

  /// 지금 주문을 기다린 시간과, 먹고 있는 남은 시간.
  double waited = 0, eating = 0;
  Receipt? verdict;
  int lastDamage = 0;

  static const eatFor = 2.4;
  static const outro = 2.2;
  double _outro = 0;

  bool get won => hp <= 0;
  bool get lost => hearts <= 0;

  /// 승부가 나고 마무리까지 보여 줬는지.
  bool get over => (won || lost) && _outro >= outro;
  bool get _ended => won || lost;
  bool get _busy => _ended || eating > 0;

  /// HP가 줄수록 1, 2, 3으로 사나워진다.
  int get phase => hp > maxHp * .66
      ? 1
      : hp > maxHp * .33
      ? 2
      : 3;

  double get patience =>
      max(20, const [0, 52, 44, 36][phase] * pow(.93, level - 1).toDouble());
  double get patienceLeft => max(0, 1 - waited / patience);

  // 재료 뺏기: 두 번째 단계부터. 손을 뻗을 때 누르면 막는다.
  static const reachTime = 1.7;
  static const grabTime = 3.0;
  Item? reaching;
  double reach = 0, _calm = 7;
  final Map<Item, double> grabbed = {};

  void _pop(PopKind kind, String text, {String? sound, Item? item}) =>
      pops.add(Pop(kind, text, sound: sound, item: item));

  void _ask() {
    order = SnackOrder(food, food.mains[_random.nextInt(food.mains.length)], {
      for (final i in food.extras)
        if (_random.nextDouble() < .6) i,
    });
    waited = 0;
    verdict = null;
  }

  void tick(double dt) {
    if (over) return;
    if (won || lost) {
      _outro += dt;
      return;
    }
    time += dt;
    _cook(dt);
    grabbed.updateAll((_, left) => left - dt);
    grabbed.removeWhere((_, left) => left <= 0);
    if (eating > 0) {
      eating -= dt;
      if (eating <= 0) _ask();
      return;
    }
    waited += dt;
    if (waited >= patience) {
      _pop(PopKind.taunt, '배고프다고!!', sound: 'bang');
      _hurt();
      waited = 0;
      return;
    }
    _menace(dt);
  }

  void _menace(double dt) {
    if (phase < 2) return;
    final target = reaching;
    if (target == null) {
      _calm -= dt;
      if (_calm > 0) return;
      final all = [...food.left, ...food.right];
      reaching = all[_random.nextInt(all.length)];
      reach = reachTime;
      return;
    }
    reach -= dt;
    if (reach > 0) return;
    grabbed[target] = grabTime;
    _pop(PopKind.taunt, '${target.label} 뺏었다!', sound: 'crash');
    _rest();
  }

  void _rest() {
    reaching = null;
    _calm = phase == 3 ? 6 : 8;
  }

  /// 보스를 누른다. 손을 뻗는 중이면 막아 낸다.
  bool parry() {
    if (_busy || reaching == null) return false;
    _rest();
    _damage(15);
    _pop(PopKind.parry, '막았다! -15', sound: 'catch');
    return true;
  }

  void _hurt() {
    hearts--;
    combo = 0;
    _pop(PopKind.hurt, '');
  }

  void _damage(int amount) {
    final before = phase;
    hp = max(0, hp - amount);
    if (!won && phase > before) {
      _calm = 4;
      _pop(PopKind.taunt, phase == 2 ? '더 배고파졌다!' : '폭주한다!!', sound: 'alarm');
    }
  }

  bool serve() {
    if (_busy || !dish.canServe) return false;
    final r = verdict = dish.judge(order);
    served++;
    dish = Dish(food);
    pouring = false;
    eating = eatFor;
    reaching = null;
    switch (r.faults.length) {
      case 0:
        combo++;
        bestCombo = max(bestCombo, combo);
        lastDamage = 100 + (60 * patienceLeft).round() + min(combo - 1, 5) * 12;
        _pop(PopKind.hit, '맛있다! -$lastDamage', sound: 'perfect');
        _damage(lastDamage);
      case 1:
        combo = 0;
        lastDamage = 45;
        _pop(PopKind.hit, '흠… -45', sound: 'tap');
        _damage(lastDamage);
      default:
        lastDamage = 0;
        _pop(PopKind.taunt, '이게 뭐야!!', sound: 'bang');
        _hurt();
    }
    return true;
  }

  void _cook(double dt) {
    final d = dish;
    switch (food) {
      case Food.friedRice:
        if (!d.has(Item.oil) || d.burnt) return;
        d.scorch += dt * (d.has(Item.rice) ? 1 : .45);
        if (d.scorch >= Dish.scorchLimit) {
          d.burnt = true;
          _pop(PopKind.bad, '탔다!', sound: 'bad');
        }
      case Food.takoyaki:
        if (pouring) {
          final before = d.batter;
          d.batter = min(1, d.batter + .5 * dt);
          d.added.add(Item.batter);
          bool inLine(double v) =>
              (v - Dish.batterLine).abs() <= Dish.batterSlack;
          if (inLine(d.batter) && !inLine(before)) {
            _pop(PopKind.good, '지금!', sound: 'ready');
          }
        } else if (d.batter > 0) {
          _sear(dt);
        }
      case Food.okonomiyaki:
        if (d.poured) _sear(dt);
    }
  }

  void _sear(double dt) {
    final p = dish.pieces;
    final ready = p.every((c) => c.sides[c.down] >= c.from);
    final burnt = p.any((c) => c.burnt);
    for (final c in p) {
      c.sides[c.down] += dt;
    }
    if (!ready && p.every((c) => c.sides[c.down] >= c.from)) {
      _pop(
        PopKind.good,
        p.every((c) => !c.raw) ? '다 익었다!' : '뒤집어!',
        sound: 'ready',
      );
    }
    if (!burnt && p.any((c) => c.burnt)) {
      _pop(PopKind.bad, '탔다!', sound: 'bad');
    }
  }

  /// 아직 넣으면 안 되는 까닭. 넣어도 되면 null.
  String? _notYet(Item i) {
    final d = dish;
    switch (food) {
      case Food.friedRice:
        if (i != Item.oil && !d.has(Item.oil)) return '기름 먼저!';
        if (i == Item.rice && !d.has(Item.egg)) return '계란 먼저!';
        if (i == Item.soy && !d.has(Item.rice)) return '밥부터!';
        if (i == Item.sesame && !d.cooked) return '참기름은 마지막에!';
      case Food.takoyaki:
        if (i != Item.oil && !d.has(Item.oil)) return '기름칠 먼저!';
        if (i != Item.oil && i != Item.batter && d.batter < .3) {
          return '반죽부터!';
        }
        if (food.right.contains(i) && !d.cooked) return '다 굽고 나서!';
        if (food.left.contains(i) && d.pieces.any((p) => p.down == 1)) {
          return '이미 뒤집었어!';
        }
      case Food.okonomiyaki:
        final mix = i == Item.batter || i == Item.cabbage || i == Item.egg;
        if (mix && d.poured) return '이미 부었어!';
        if (food.mains.contains(i)) {
          if (!d.poured) return '반죽을 섞어 붓고!';
          if (d.pieces.first.down == 1) return '이미 뒤집었어!';
        }
        if (food.right.contains(i) && !d.cooked) return '다 굽고 나서!';
    }
    return null;
  }

  Need needOf(Item i) {
    final wanted = order.items.contains(i);
    if (!wanted) return dish.has(i) ? Need.wrong : Need.never;
    final filling = food == Food.takoyaki && i == Item.batter;
    if (filling
        ? dish.batter >= Dish.batterLine - Dish.batterSlack
        : dish.has(i)) {
      return Need.done;
    }
    return _notYet(i) == null ? Need.now : Need.later;
  }

  bool add(Item i) {
    if (_ended || dish.has(i) && i != Item.batter) return false;
    final why = grabbed.containsKey(i) ? '뺏겼다!' : _notYet(i);
    if (why != null) {
      _pop(PopKind.bad, why, sound: 'tap');
      return false;
    }
    if (food == Food.takoyaki && i == Item.batter) {
      // 반죽은 누르고 있는 동안 차오른다. 굽기 시작하면 더 못 붓는다.
      if (dish.pieces.any((p) => p.sides[0] > .8)) return false;
      pouring = true;
      return true;
    }
    if (dish.has(i)) return false;
    dish.added.add(i);
    final sizzles = food == Food.friedRice || food.mains.contains(i);
    _pop(
      PopKind.add,
      i.label,
      item: i,
      sound: i == Item.leek
          ? 'leek'
          : sizzles
          ? 'sizzle'
          : 'plop',
    );
    return true;
  }

  void toss() {
    final d = dish;
    if (_ended || d.burnt || !d.has(Item.oil)) return;
    d.scorch = max(0, d.scorch - 2.4);
    if (!d.has(Item.rice)) return;
    d.tossed++;
    _pop(
      PopKind.good,
      d.tossed == Dish.tossesNeeded ? '고슬고슬!' : '촥!',
      sound: d.tossed == Dish.tossesNeeded ? 'ready' : 'swish',
    );
  }

  void stir() {
    final d = dish;
    if (_ended || d.poured) return;
    final missing = [
      Item.batter,
      Item.cabbage,
      Item.egg,
    ].where((i) => !d.has(i));
    if (missing.isNotEmpty) {
      if (d.isEmpty) return;
      _pop(PopKind.bad, '${missing.first.label} 넣고!');
      return;
    }
    d.stirred++;
    if (d.stirred >= Dish.stirsNeeded) {
      d.poured = true;
      _pop(PopKind.good, '치이익~', sound: 'sizzle');
    } else {
      _pop(PopKind.good, '휘휘', sound: 'swish');
    }
  }

  /// [i]번째 조각을 뒤집는다. 너무 이르면 아무 일도 없다.
  bool flip(int i) {
    final d = dish;
    if (_ended || food == Food.okonomiyaki && !d.poured) return false;
    final p = d.pieces[i];
    if (p.sides[p.down] < 1.2 || p.down == 1) return false;
    p.flip();
    _pop(
      PopKind.good,
      food == Food.takoyaki ? '데굴!' : '뒤집기!',
      sound: food == Food.takoyaki ? 'tap' : 'sizzle',
    );
    return true;
  }

  void throwAway() {
    if (dish.isEmpty) return;
    dish = Dish(food);
    _pop(PopKind.bad, '버렸다', sound: 'tap');
  }

  String get hint {
    if (won) return '배불리 먹고 만족했다!';
    if (lost) return '보스를 만족시키지 못했다…';
    if (reaching != null) return '재료를 뺏으려 한다! 보스를 눌러서 막아라!';
    final d = dish;
    switch (food) {
      case Food.friedRice:
        if (d.burnt) return '탔다! 버리고 다시';
        if (!d.has(Item.oil)) return '먼저 기름을 두른다';
        if (!d.has(Item.egg)) return '계란을 풀어 넣는다';
        if (!d.has(Item.rice)) return '밥을 넣는다';
        if (d.tossed < Dish.tossesNeeded) {
          return '재료를 넣으며 웍을 위아래로! ${d.tossed}/${Dish.tossesNeeded}';
        }
        if (!d.has(Item.soy)) return '간장으로 간을 한다';
        return '주문을 확인하고, 웍을 보스에게 끌어 올린다';
      case Food.takoyaki:
        if (!d.has(Item.oil)) return '틀에 기름칠을 한다';
        if (d.batter < Dish.batterLine - Dish.batterSlack &&
            d.pieces.first.sides[0] < .8) {
          return '반죽을 꾹 눌러 틀의 선까지';
        }
        if (d.pieces.any((p) => p.down == 0)) {
          return '속을 넣고, 초록이 되면 문질러서 굴린다';
        }
        if (!d.cooked) return '반대쪽도 노릇하게 굽는다';
        return '소스를 뿌리고, 보스에게 끌어 올린다';
      case Food.okonomiyaki:
        if (!d.poured) {
          final need = [
            Item.batter,
            Item.cabbage,
            Item.egg,
          ].where((i) => !d.has(i));
          return need.isEmpty
              ? '좌우로 저어 섞는다 ${d.stirred}/${Dish.stirsNeeded}'
              : '${need.map((i) => i.label).join(', ')} 넣기';
        }
        if (d.pieces.first.down == 0) return '고기를 올리고, 초록이 되면 눌러서 뒤집기';
        if (!d.cooked) return '반대쪽도 노릇하게 굽는다';
        return '소스를 바르고, 보스에게 끌어 올린다';
    }
  }
}
