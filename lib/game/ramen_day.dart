import 'dart:math';

import 'balance.dart';
import 'gear.dart';

enum Firmness {
  firm('꼬들', Balance.firmTime),
  normal('보통', Balance.normalTime);

  const Firmness(this.label, this.seconds);
  final String label;
  final double seconds;
}

/// 그날 영업의 조건. 날짜와 산 장비로 정해진다.
class DayRules {
  const DayRules({
    this.number = 1,
    int pots = 1,
    this.gear = const {},
    this.surprises = true,
    this.stopAtQuota = false,
  }) : _pots = pots;

  /// 몇 챕터인지.
  final int number;
  final int _pots;

  /// 장비마다 올린 단계.
  final Map<Gear, int> gear;

  /// 할당을 채우는 순간 영업을 끝낼지.
  final bool stopAtQuota;

  /// 진상과 단체 손님이 오는지.
  final bool surprises;

  bool get groups => surprises && number >= 2;
  bool get chashu => number >= 3;
  bool get rudes => surprises && number >= 4;
  bool get egg => number >= 5;
  bool get students => number >= 6;
  bool get miso => number >= 8;
  bool get grandpas => number >= 9;
  bool get drunks => number >= 11;
  bool get soggy => number >= 12;
  bool get twoRudes => number >= 14;
  bool get rainy => const {7, 13, 16, 18}.contains(number);
  bool get rush => const {10, 15, 20}.contains(number);
  int get groupSize => Balance.groupSize + (number >= 17 ? 1 : 0);

  int level(Gear g) => gear[g] ?? 0;
  int get quota => Balance.quotas[number - 1];

  int get pots => max(_pots, 1 + level(Gear.pot));
  int get seats => Balance.seats + level(Gear.chair);

  /// 등불이 있으면 늘고, 날이 갈수록 준다.
  double get comfort =>
      (1 + Balance.lanternPatience * level(Gear.lantern)) *
      (1 - Balance.patienceDrop * (number - 1));

  double get moreSlack => Balance.timerSlack * level(Gear.timer);
  double get cookSlack => Balance.cookSlack + moreSlack;
  double get brothSlack =>
      Balance.brothSlack + Balance.ladleSlack * level(Gear.ladle);
  double get pourPerSecond =>
      Balance.pourPerSecond * (1 + Balance.ladleSpeed * level(Gear.ladle));
  double get meatFrom =>
      Balance.meatFrom - Balance.grillEarly * level(Gear.grill);
  double get meatTo => Balance.meatTo + Balance.grillLate * level(Gear.grill);
  double get soggyAfter =>
      Balance.soggyAfter + Balance.warmAfter * level(Gear.warmBowl);
  double get catRest => Balance.catRest - Balance.catRestCut * level(Gear.cat);
  double get feverTime =>
      Balance.feverTime + Balance.charmTime * level(Gear.charm);
  int get morePrice => Balance.menuPrice * level(Gear.menu);
  int get moreTip => Balance.warmTip * level(Gear.warmBowl);
  int get tipTimes => rainy ? Balance.rainyTip : 1;

  double get arrivalEvery =>
      Balance.arrivalEvery *
      (1 - Balance.signSpeed * level(Gear.sign)) *
      (rainy
          ? Balance.rainySpacing
          : rush
          ? Balance.rushSpacing
          : 1);
}

enum Kind {
  office(Balance.price),
  student(Balance.studentPrice),
  grandpa(
    Balance.price,
    patience: Balance.grandpaPatience,
    slack: Balance.grandpaSlack,
    tip: Balance.grandpaTip,
  ),
  drunk(Balance.price),
  rude(Balance.price, patience: Balance.rudePatience);

  const Kind(
    this.price, {
    this.patience = Balance.patience,
    this.slack = Balance.cookSlack,
    this.tip = Balance.tip,
  });
  final int price, tip;
  final double patience, slack;
}

/// 육수는 돈코츠 하나이고, 무엇을 타느냐로 라멘이 갈린다.
enum Soup {
  tonkotsu('돈코츠', Balance.brothLine),
  shoyu('쇼유', Balance.brothLine),
  miso('미소', Balance.misoLine),

  /// 간장과 된장을 다 타 버린 것.
  mixed('짬뽕', Balance.brothLine);

  const Soup(this.label, this.line);
  final String label;
  final double line;
}

class Order {
  const Order(
    this.firmness, {
    required this.scallion,
    this.chashu = false,
    this.egg = false,
    this.soup = Soup.tonkotsu,
    this.portions = 1,
  });
  final Soup soup;

  /// 기본 값에 더 받는 돈.
  int get extra =>
      (chashu ? Balance.chashuPrice : 0) +
      (egg ? Balance.eggPrice : 0) +
      (soup == Soup.miso ? Balance.misoPrice : 0);
  final Firmness firmness;
  final bool scallion, chashu, egg;

  /// 면 몇 덩이. 곱빼기는 2.
  final int portions;
}

/// 불판 위의 차슈. 아래로 놓인 면만 익는다.
class Chashu {
  Chashu([this.from = Balance.meatFrom, this.to = Balance.meatTo]);

  /// 한 면을 이 사이만큼 구우면 잘 익은 것.
  final double from, to;
  final List<double> sides = [0, 0];
  int down = 0;

  void flip() => down = 1 - down;
  bool get raw => sides.any((t) => t < from);
  bool get burnt => sides.any((t) => t > to);
  bool get good => !raw && !burnt;
}

/// 솥에 든 면.
class Noodles {
  Noodles([this.cooked = 0, this.portions = 1]);
  double cooked;
  int portions;

  /// 찬 면을 더 넣으면 그만큼 덜 익은 상태로 돌아간다.
  void add() {
    cooked = cooked * portions / (portions + 1);
    portions++;
  }
}

enum Fault { noodle, broth, topping }

/// 그릇을 받은 손님의 평가.
class Receipt {
  const Receipt(
    this.faults,
    this.comment, {
    this.price = Balance.price,
    this.bonus = 0,
    this.tip = Balance.tip,
  });
  final int price, bonus, tip;
  final Set<Fault> faults;
  final String comment;

  int get paid =>
      price -
      faults.length * Balance.faultCost +
      (faults.isEmpty ? tip : 0) +
      bonus;
}

/// 진상이 치는 사고.
enum Mischief { bang, leek, ladle }

enum Ask {
  water('물 좀요!'),
  refill('국물 더!');

  const Ask(this.label);
  final String label;
}

enum NoteKind { scolded, mischief, asked, answered, ignored, called, fever }

/// 그림과 소리 쪽에 알려 줄 일.
class Note {
  const Note(this.kind, [this.seat = 0, this.mischief]);
  final NoteKind kind;
  final int seat;
  final Mischief? mischief;
}

/// 함께 온 손님들.
class Group {
  Group(this.size);
  final int size;
  int served = 0;
  bool failed = false;
  bool get done => served == size;
}

/// 먹고 튀는 진상. [k]가 1이 되면 놓친다.
class Runner {
  Runner(this.who, this.seat);
  final Customer who;
  final int seat;
  double time = 0;
  double get k => time / Balance.runTime;
}

class Customer {
  Customer(this.order, this.look, [this.kind = Kind.office, this.group]);
  final Group? group;

  /// 진상이 지금 치려는 사고와 남은 시간, 다음 사고까지.
  Mischief? plan;
  double threat = 0, calm = Balance.mischiefEvery;

  /// 부탁할 시각과 지금 하는 부탁.
  double? askAt;
  Ask? ask;
  double askLeft = 0;

  double get patience => kind.patience * comfort;

  double comfort = 1;

  /// 취객이 주문을 바꿀 시각. 바꾸지 않으면 null.
  double? changeAt;
  final Kind kind;
  Order order;

  /// 겉모습 번호.
  final int look;

  /// 얼굴의 가짓수. 그림 쪽 명단과 같아야 한다.
  static const looks = 17;
  double waited = 0;
  double ate = 0;
  Receipt? receipt;

  double get patienceLeft => max(0, 1 - waited / patience);
}

class Bowl {
  Bowl([this.brothSlack = Balance.brothSlack]);
  final double brothSlack;

  /// 담긴 면이 삶아진 시간. 면이 없으면 null.
  double? cooked;
  bool drained = false;
  double broth = 0;
  int portions = 1;
  bool scallion = false;
  bool egg = false;
  Chashu? chashu;

  /// 아무것도 안 탔으면 돈코츠.
  Soup soup = Soup.tonkotsu;

  double get line => soup.line;

  void pour(double amount) => broth = min(1, broth + amount);

  void addSauce(Soup sauce) =>
      soup = soup == Soup.tonkotsu || soup == sauce ? sauce : Soup.mixed;

  /// 면을 담고 지난 시간과, 그래서 불었는지.
  double rested = 0;
  bool soggy = false;

  bool get isEmpty =>
      cooked == null &&
      broth == 0 &&
      soup == Soup.tonkotsu &&
      !scallion &&
      !egg &&
      chashu == null;

  Receipt judge(
    Order order, [
    int price = Balance.price,
    double slack = Balance.cookSlack,
    int tip = Balance.tip,
  ]) {
    final faults = <Fault>{};
    final comments = <String>[];
    final off = (cooked ?? 0) - order.firmness.seconds;
    if (off.abs() > slack) {
      faults.add(Fault.noodle);
      comments.add(off < 0 ? '면이 덜 익었어' : '면이 퍼졌어');
    } else if (!drained) {
      faults.add(Fault.noodle);
      comments.add('면에 물이 흥건해');
    } else if (soggy) {
      faults.add(Fault.noodle);
      comments.add('면이 불었어');
    } else if (portions != order.portions) {
      faults.add(Fault.noodle);
      comments.add(portions < order.portions ? '곱빼기인데?' : '너무 많아');
    }
    final level = broth - line;
    if (soup == Soup.mixed) {
      faults.add(Fault.broth);
      comments.add('간장에 된장까지?');
    } else if (soup != order.soup) {
      faults.add(Fault.broth);
      comments.add(
        soup == Soup.tonkotsu
            ? '${order.soup.label}인데 싱거워'
            : '${order.soup.label} 시켰는데',
      );
    } else if (level.abs() > brothSlack) {
      faults.add(Fault.broth);
      comments.add(level < 0 ? '국물이 모자라' : '국물이 넘쳐');
    }
    if (scallion != order.scallion) {
      faults.add(Fault.topping);
      comments.add(scallion ? '파 빼랬는데' : '파가 없네');
    }
    if (egg != order.egg) {
      faults.add(Fault.topping);
      comments.add(egg ? '계란 안 시켰어' : '계란이 없네');
    }
    final meat = chashu;
    if ((meat != null) != order.chashu || (meat != null && !meat.good)) {
      faults.add(Fault.topping);
      comments.add(
        meat == null
            ? '차슈가 없네'
            : !order.chashu
            ? '차슈 안 시켰어'
            : meat.burnt
            ? '차슈가 탔어'
            : '차슈가 덜 익었어',
      );
    }
    return Receipt(
      faults,
      comments.isEmpty ? '딱 좋아!' : comments.first,
      price: price,
      tip: tip,
    );
  }
}

/// 솥에서 건져 손에 들고 있는 면.
class Strainer {
  Strainer(this.pot, this.noodles, this._extreme);
  final int pot;
  final Noodles noodles;
  int shakes = 0;

  double _extreme;
  bool _down = true;

  /// 올렸다가 내리면 한 번이다.
  void moveTo(double y) {
    if (_down ? y >= _extreme : y <= _extreme) {
      _extreme = y;
    } else if ((y - _extreme).abs() >= Balance.shakeTravel) {
      _extreme = y;
      _down = !_down;
      if (_down) shakes++;
    }
  }

  bool get drained => shakes >= Balance.shakesNeeded;
}

enum Phase { open, over }

/// 하루 영업. 화면을 전혀 모르며, [tick]으로만 시간이 흐른다.
class RamenDay {
  RamenDay({this.rules = const DayRules(), Random? random})
    : _random = random ?? Random(),
      pots = List.filled(rules.pots, null),
      seats = List.filled(rules.seats, null) {
    bowl = Bowl(rules.brothSlack);
    _plan();
  }

  final DayRules rules;
  final Random _random;

  Phase phase = Phase.open;
  double time = 0;
  int money = 0;
  int served = 0;
  int lost = 0;

  /// 지금 이어지는 완벽한 그릇 수. 틀리거나 손님을 놓치면 끊긴다.
  int combo = 0, bestCombo = 0;
  final Map<Fault, int> faults = {};

  final List<Noodles?> pots;
  final List<Customer?> seats;
  final List<Customer> line = [];
  Bowl bowl = Bowl();
  Strainer? strainer;

  /// 불판 위의 차슈와 손에 든 차슈.
  Chashu? grill, meat;
  bool pouring = false;
  int _arrived = 0;

  /// 섞어 둔 손님 얼굴. 다 나오기 전에는 같은 얼굴이 또 오지 않는다.
  final _faces = <int>[];
  final _shuffle = Random();

  /// 오늘 올 진상과 단체의 시각.
  final List<double> _rudeAt = [], _groupAt = [];
  Runner? runner;
  Group? group;
  int caught = 0, escaped = 0;

  void _plan() {
    // 하루 길이가 바뀌어도 같은 무렵에 오도록 비율로 정한다.
    double around(double from, double to) =>
        Balance.dayLength * (from + _random.nextDouble() * (to - from));
    final early = around(.23, .31), late = around(.71, .82);
    if (rules.rudes) {
      _rudeAt.addAll(
        rules.twoRudes ? [early, late] : [_random.nextBool() ? early : late],
      );
    }
    if (!rules.groups) return;
    _groupAt.add(around(.41, .58));
    if (rules.rush) _groupAt.add(around(.75, .8));
  }

  void _surprise() {
    if (_rudeAt.isNotEmpty && time >= _rudeAt.first) {
      _rudeAt.removeAt(0);
      line.insert(0, _newCustomer(kind: Kind.rude));
    }
    if (_groupAt.isNotEmpty && time >= _groupAt.first) {
      _groupAt.removeAt(0);
      final g = group = Group(rules.groupSize);
      // 취향이 같아서 면 익힘은 모두 똑같이 시킨다.
      final firmness = Firmness.values[_random.nextInt(Firmness.values.length)];
      line.insertAll(0, [
        for (var i = 0; i < g.size; i++)
          _newCustomer(kind: Kind.office, group: g, firmness: firmness),
      ]);
    }
  }

  void _lose(Customer c) {
    lost++;
    c.group?.failed = true;
  }

  final List<Note> notes = [];
  double leekBlocked = 0, ladleBlocked = 0, catRest = 0, fever = 0;

  /// 피버까지 모은 완벽한 그릇 수.
  int gauge = 0;

  bool get reached => money >= rules.quota;

  /// 할당을 채워 문을 닫는 중인지와, 일찍 닫아 받은 돈.
  bool finished = false;
  int timeBonus = 0;
  double _outro = 0;

  void _finish() {
    finished = true;
    timeBonus = (timeLeft * Balance.earlyPerSecond / 100).round() * 100;
    money += timeBonus;
    pouring = false;
    strainer = null;
    meat = null;
    runner = null;
  }

  void _listen(Customer c, int seat, double dt) {
    final askAt = c.askAt;
    if (askAt != null && c.waited + c.ate >= askAt) {
      c
        ..askAt = null
        ..ask = c.receipt == null ? Ask.water : Ask.refill
        ..askLeft = Balance.askTime;
      notes.add(Note(NoteKind.asked, seat));
    } else if (c.ask != null) {
      c.askLeft -= dt;
      if (c.askLeft > 0) return;
      c.ask = null;
      if (c.receipt == null) c.waited += Balance.askAnger;
      notes.add(Note(NoteKind.ignored, seat));
    }
  }

  void _scheme(Customer c, int seat, double dt) {
    final plan = c.plan;
    if (plan == null) {
      c.calm -= dt;
      if (c.calm <= 0) {
        threaten(c, Mischief.values[_random.nextInt(Mischief.values.length)]);
      }
      return;
    }
    c.threat -= dt;
    if (c.threat > 0) return;
    c
      ..plan = null
      ..calm = Balance.mischiefEvery;
    notes.add(Note(NoteKind.mischief, seat, plan));
    switch (plan) {
      case Mischief.leek:
        leekBlocked = Balance.blockTime;
      case Mischief.ladle:
        ladleBlocked = Balance.blockTime;
      case Mischief.bang:
        for (final other in seats) {
          if (other != null && other != c && other.receipt == null) {
            other.waited += Balance.bangHurry;
          }
        }
    }
  }

  void threaten(Customer c, Mischief plan) => c
    ..plan = plan
    ..threat = Balance.threatTime;

  /// 손님을 누른다. 사고 치려는 진상은 말리고, 부탁은 들어준다.
  bool talk(int seat) {
    final c = seats[seat];
    if (phase != Phase.open || c == null) return false;
    if (c.plan != null) {
      c
        ..plan = null
        ..calm = Balance.mischiefEvery;
      notes.add(Note(NoteKind.scolded, seat));
      return true;
    }
    if (c.ask == null) return false;
    c.ask = null;
    if (c.receipt == null) c.waited = max(0, c.waited - Balance.askRest);
    money += Balance.askTip;
    notes.add(Note(NoteKind.answered, seat));
    return true;
  }

  /// 복고양이를 눌러 손님을 한 명 더 부른다.
  bool callIn() {
    if (phase != Phase.open || closing || catRest > 0) return false;
    catRest = rules.catRest;
    line.add(_newCustomer());
    notes.add(const Note(NoteKind.called));
    return true;
  }

  bool startFever() {
    if (phase != Phase.open || gauge < Balance.feverNeed || fever > 0) {
      return false;
    }
    gauge = 0;
    fever = rules.feverTime;
    notes.add(const Note(NoteKind.fever));
    return true;
  }

  /// 도망가는 진상을 붙잡아 밥값과 벌금을 받는다.
  bool catchRunner() {
    final r = runner;
    if (r == null) return false;
    money += r.who.receipt!.paid + Balance.catchBonus;
    caught++;
    runner = null;
    return true;
  }

  double get timeLeft => max(0, Balance.dayLength - time);
  bool get closing => timeLeft == 0;

  void tick(double dt) {
    if (phase != Phase.open) return;
    if (finished) {
      _outro += dt;
      if (_outro >= Balance.outro) phase = Phase.over;
      return;
    }
    if (rules.stopAtQuota && reached) return _finish();
    time += dt;

    for (var i = 0; i < pots.length; i++) {
      pots[i]?.cooked += dt;
    }
    fever = max(0, fever - dt);
    leekBlocked = max(0, leekBlocked - dt);
    ladleBlocked = max(0, ladleBlocked - dt);
    catRest = max(0, catRest - dt);
    final g = grill;
    if (g != null) g.sides[g.down] += dt;
    if (rules.soggy && bowl.cooked != null) {
      bowl.rested += dt;
      bowl.soggy = bowl.rested > rules.soggyAfter;
    }
    if (pouring && ladleBlocked <= 0) {
      bowl.pour(rules.pourPerSecond * dt);
    }

    for (var i = 0; i < seats.length; i++) {
      final c = seats[i];
      if (c == null) continue;
      if (c.receipt != null) {
        _listen(c, i, dt);
        c.ate += dt;
        if (c.ate >= Balance.eatTime) {
          seats[i] = null;
          if (c.kind == Kind.rude) runner = Runner(c, i);
        }
      } else if (fever <= 0) {
        _listen(c, i, dt);
        c.waited += dt;
        final changeAt = c.changeAt;
        if (changeAt != null && c.waited >= changeAt) {
          c.changeAt = null;
          c.order = _changed(c.order);
        }
        if (c.kind == Kind.rude) _scheme(c, i, dt);
        if (c.waited >= c.patience) {
          seats[i] = null;
          _lose(c);
          combo = 0;
        }
      }
    }

    final r = runner;
    if (r != null) {
      r.time += dt;
      if (r.k >= 1) {
        runner = null;
        escaped++;
      }
    }

    if (!closing) _surprise();
    while (_arrived * rules.arrivalEvery < Balance.dayLength &&
        _arrived * rules.arrivalEvery <= time) {
      line.add(_newCustomer());
      _arrived++;
    }
    for (var i = 0; i < seats.length && line.isNotEmpty; i++) {
      seats[i] ??= line.removeAt(0);
    }

    // 시간이 끝나면 줄은 돌려보내고, 앉은 손님까지만 받는다.
    if (closing) {
      line.forEach(_lose);
      line.clear();
      if (time >= Balance.dayLength + Balance.overtime) {
        for (var i = 0; i < seats.length; i++) {
          final c = seats[i];
          if (c != null && c.receipt == null) {
            _lose(c);
            seats[i] = null;
          }
        }
      }
      if (runner == null && seats.every((c) => c == null)) {
        phase = Phase.over;
        pouring = false;
        strainer = null;
        meat = null;
      }
    }
  }

  bool _chance(double p) => _random.nextDouble() < p;

  /// 면 익힘은 두고 국물이나 토핑을 바꾼다.
  Order _changed(Order o) {
    final what = _random.nextInt(3);
    return Order(
      o.firmness,
      scallion: what == 0 ? !o.scallion : o.scallion,
      chashu: o.chashu,
      egg: what == 1 ? !o.egg : o.egg,
      soup: what == 2
          ? (o.soup == Soup.shoyu ? Soup.tonkotsu : Soup.shoyu)
          : o.soup,
      portions: o.portions,
    );
  }

  Kind _anyone() {
    if (rules.drunks && _chance(Balance.drunkChance)) return Kind.drunk;
    if (rules.grandpas && _chance(Balance.grandpaChance)) return Kind.grandpa;
    if (rules.students && _chance(Balance.studentChance)) return Kind.student;
    return Kind.office;
  }

  int _nextFace() {
    if (_faces.isEmpty) {
      // 아직 앉아 있거나 줄 선 얼굴은 맨 나중에 온다.
      final here = {
        for (final c in [...seats.nonNulls, ...line]) c.look,
      };
      _faces.addAll(List.generate(Customer.looks, (i) => i)..shuffle(_shuffle));
      _faces.sort(
        (a, b) => (here.contains(b) ? 1 : 0) - (here.contains(a) ? 1 : 0),
      );
    }
    return _faces.removeLast();
  }

  Customer _newCustomer({Kind? kind, Group? group, Firmness? firmness}) {
    final who = kind ?? _anyone();
    final c = Customer(
      Order(
        firmness ?? Firmness.values[_random.nextInt(Firmness.values.length)],
        scallion: _chance(Balance.scallionChance),
        chashu: rules.chashu && _chance(Balance.chashuChance),
        egg: rules.egg && _chance(Balance.eggChance),
        soup: rules.miso && _chance(Balance.misoChance)
            ? Soup.miso
            : _chance(Balance.shoyuChance)
            ? Soup.shoyu
            : Soup.tonkotsu,
        portions: who == Kind.student ? 2 : 1,
      ),
      _nextFace(),
      who,
      group,
    );
    c.comfort = rules.comfort;
    if (who != Kind.rude && _chance(Balance.askChance)) {
      c.askAt = 3 + _random.nextDouble() * 20;
    }
    if (who == Kind.drunk) {
      c.changeAt =
          Balance.drunkChangeFrom +
          _random.nextDouble() *
              (Balance.drunkChangeTo - Balance.drunkChangeFrom);
    }
    return c;
  }

  /// 빈 솥에 넣거나, 곱빼기가 있는 날이면 한 덩이 더 넣는다.
  bool addNoodles(int pot) {
    if (phase != Phase.open || strainer?.pot == pot) return false;
    final inside = pots[pot];
    if (inside == null) {
      pots[pot] = Noodles();
      return true;
    }
    if (!rules.students || inside.portions >= 2) return false;
    inside.add();
    return true;
  }

  bool lift(int pot, double y) {
    final inside = pots[pot];
    if (phase != Phase.open || inside == null || strainer != null) return false;
    pots[pot] = null;
    strainer = Strainer(pot, inside, y);
    return true;
  }

  /// 빈 불판이면 차슈를 올린다.
  bool placeMeat() {
    if (phase != Phase.open || !rules.chashu || grill != null || meat != null) {
      return false;
    }
    grill = Chashu(rules.meatFrom, rules.meatTo);
    return true;
  }

  void flipMeat() => grill?.flip();

  bool liftMeat() {
    if (grill == null || meat != null) return false;
    meat = grill;
    grill = null;
    return true;
  }

  void putBackMeat() {
    if (meat == null) return;
    grill = meat;
    meat = null;
  }

  void tossMeat() => meat = null;

  void dropMeatInBowl() {
    if (bowl.chashu != null) return putBackMeat();
    bowl.chashu = meat;
    meat = null;
  }

  /// 그릇에 이미 면이 있으면 담지 않고 솥으로 되돌린다.
  bool dropInBowl() {
    final s = strainer;
    if (s == null) return false;
    if (bowl.cooked != null) {
      putBack();
      return false;
    }
    bowl
      ..cooked = s.noodles.cooked
      ..portions = s.noodles.portions
      ..drained = s.drained;
    strainer = null;
    return true;
  }

  void putBack() {
    final s = strainer;
    if (s == null) return;
    pots[s.pot] = s.noodles;
    strainer = null;
  }

  void tossNoodles() => strainer = null;

  void tossBowl() => bowl = Bowl(rules.brothSlack);

  void addScallion() {
    if (phase == Phase.open && leekBlocked <= 0) bowl.scallion = true;
  }

  /// 간장이나 된장을 탄다.
  void addSauce(Soup sauce) {
    if (phase != Phase.open || sauce == Soup.miso && !rules.miso) return;
    bowl.addSauce(sauce);
  }

  void addEgg() {
    if (phase == Phase.open && rules.egg) bowl.egg = true;
  }

  bool serve(int seat) {
    if (finished) return false;
    final c = seats[seat];
    if (c == null || c.receipt != null || bowl.cooked == null) return false;
    final receipt = c.receipt = _reward(
      c,
      bowl.judge(
        c.order,
        c.kind.price + c.order.extra + rules.morePrice,
        c.kind.slack + rules.moreSlack,
        (c.kind.tip + rules.moreTip) * rules.tipTimes,
      ),
    );
    // 진상은 먹고 나서 튀므로, 잡아야 돈을 받는다.
    if (c.kind != Kind.rude) money += receipt.paid;
    served++;
    c
      ..ask = null
      ..plan = null;
    final g = c.group;
    if (g != null) {
      g.served++;
      if (g.done) money += Balance.groupBonus;
    }
    for (final f in receipt.faults) {
      faults[f] = (faults[f] ?? 0) + 1;
    }
    bowl = Bowl(rules.brothSlack);
    return true;
  }

  /// 완벽한 그릇이면 연속과 빠르기 보너스를 얹는다.
  Receipt _reward(Customer c, Receipt r) {
    if (r.faults.isNotEmpty) {
      combo = 0;
      return r;
    }
    combo++;
    if (fever <= 0) gauge = min(Balance.feverNeed, gauge + 1);
    bestCombo = max(bestCombo, combo);
    final quick = c.waited <= Balance.quickWithin;
    var bonus =
        min(combo - 1, Balance.comboMax) * Balance.comboStep +
        (quick ? Balance.quickBonus : 0);
    if (fever > 0) {
      bonus += ((r.paid + bonus) * (Balance.feverTimes - 1)).round();
    }
    return Receipt(
      r.faults,
      c.kind == Kind.grandpa
          ? '옛날 그 맛이야'
          : quick
          ? '벌써 나왔어?!'
          : r.comment,
      price: r.price,
      tip: r.tip,
      bonus: bonus,
    );
  }

  /// 지금 할 일 한 줄.
  String get hint {
    if (finished) return '할당을 다 채웠다! 문 닫는 중…';
    if (runner != null) return '먹튀다! 도망가는 손님을 눌러서 잡아라!';
    if (seats.any((c) => c?.plan != null)) return '진상이 사고 치려 한다! 눌러서 말려라!';
    final s = strainer;
    if (s != null) {
      return s.drained
          ? '물이 다 빠졌다! 그릇에 놓기'
          : '위아래로 흔들어 물 털기 ${s.shakes}/${Balance.shakesNeeded}';
    }
    final g = grill;
    if (g != null) {
      if (g.burnt) return '차슈가 탔다! 버리기 통으로';
      if (g.good) return '차슈 완성! 그릇에 올리기';
      if (g.sides[g.down] >= g.from) return '차슈를 눌러서 뒤집기!';
    }
    if (bowl.soggy) return '면이 불었다! 그릇을 버리고 다시';
    if (bowl.cooked != null) {
      if (bowl.broth < bowl.line - bowl.brothSlack) {
        return '육수를 꾹 눌러 그릇의 선까지';
      }
      return '쇼유면 간장 톡! 토핑 올리고 손님에게';
    }
    if (pots.any((p) => p != null)) return '주문한 익힘 칸에 오면 면을 건져 올리기';
    return '면을 솥으로 끌어다 넣기';
  }
}

String won(int amount) =>
    '₩${amount.toString().replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+$)'), (m) => '${m[1]},')}';
