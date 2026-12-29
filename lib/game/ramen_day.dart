import 'dart:math';

import 'balance.dart';

enum Firmness {
  firm('꼬들', Balance.firmTime),
  normal('보통', Balance.normalTime);

  const Firmness(this.label, this.seconds);
  final String label;
  final double seconds;
}

class Order {
  const Order(this.firmness, {required this.scallion});
  final Firmness firmness;
  final bool scallion;
}

enum Fault { noodle, broth, topping }

/// 그릇을 받은 손님의 평가.
class Receipt {
  const Receipt(this.faults, this.comment);
  final Set<Fault> faults;
  final String comment;

  int get paid =>
      Balance.price -
      faults.length * Balance.faultCost +
      (faults.isEmpty ? Balance.tip : 0);
}

class Customer {
  Customer(this.order, this.look);
  final Order order;

  /// 겉모습 번호.
  final int look;
  double waited = 0;
  double ate = 0;
  Receipt? receipt;

  double get patienceLeft => max(0, 1 - waited / Balance.patience);
}

class Bowl {
  /// 담긴 면이 삶아진 시간. 면이 없으면 null.
  double? cooked;
  bool drained = false;
  double broth = 0;
  bool scallion = false;

  bool get isEmpty => cooked == null && broth == 0 && !scallion;

  Receipt judge(Order order) {
    final faults = <Fault>{};
    final comments = <String>[];
    final off = (cooked ?? 0) - order.firmness.seconds;
    if (off.abs() > Balance.cookSlack) {
      faults.add(Fault.noodle);
      comments.add(off < 0 ? '면이 덜 익었어' : '면이 퍼졌어');
    } else if (!drained) {
      faults.add(Fault.noodle);
      comments.add('면에 물이 흥건해');
    }
    final level = broth - Balance.brothLine;
    if (level.abs() > Balance.brothSlack) {
      faults.add(Fault.broth);
      comments.add(level < 0 ? '국물이 모자라' : '국물이 넘쳐');
    }
    if (scallion != order.scallion) {
      faults.add(Fault.topping);
      comments.add(scallion ? '파 빼랬는데' : '파가 없네');
    }
    return Receipt(faults, comments.isEmpty ? '딱 좋아!' : comments.first);
  }
}

/// 솥에서 건져 손에 들고 있는 면.
class Strainer {
  Strainer(this.pot, this.cooked, this._extreme);
  final int pot;
  final double cooked;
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

enum Phase { title, open, over }

/// 1일차 영업. 화면을 전혀 모르며, [tick]으로만 시간이 흐른다.
class RamenDay {
  RamenDay({this.balance = const Balance(), Random? random})
      : _random = random ?? Random() {
    _reset();
  }

  final Balance balance;
  final Random _random;

  Phase phase = Phase.title;
  double time = 0;
  int money = 0;
  int served = 0;
  int lost = 0;
  final Map<Fault, int> faults = {};

  /// 솥마다 면을 삶은 시간. 비었으면 null.
  late List<double?> pots;
  late List<Customer?> seats;
  final List<Customer> line = [];
  Bowl bowl = Bowl();
  Strainer? strainer;
  bool pouring = false;
  int _arrived = 0;

  double get timeLeft => max(0, Balance.dayLength - time);
  bool get closing => timeLeft == 0;
  int get debtLeft => max(0, Balance.debt - money);

  void _reset() {
    time = 0;
    money = served = lost = _arrived = 0;
    faults.clear();
    pots = List.filled(balance.pots, null);
    seats = List.filled(Balance.seats, null);
    line.clear();
    bowl = Bowl();
    strainer = null;
    pouring = false;
  }

  void start() {
    _reset();
    phase = Phase.open;
  }

  void tick(double dt) {
    if (phase != Phase.open) return;
    time += dt;

    for (var i = 0; i < pots.length; i++) {
      final cooked = pots[i];
      if (cooked != null) pots[i] = cooked + dt;
    }
    if (pouring) {
      bowl.broth = min(1, bowl.broth + Balance.pourPerSecond * dt);
    }

    for (var i = 0; i < seats.length; i++) {
      final c = seats[i];
      if (c == null) continue;
      if (c.receipt != null) {
        c.ate += dt;
        if (c.ate >= Balance.eatTime) seats[i] = null;
      } else {
        c.waited += dt;
        if (c.waited >= Balance.patience) {
          seats[i] = null;
          lost++;
        }
      }
    }

    while (_arrived * Balance.arrivalEvery < Balance.dayLength &&
        _arrived * Balance.arrivalEvery <= time) {
      line.add(_newCustomer());
      _arrived++;
    }
    for (var i = 0; i < seats.length && line.isNotEmpty; i++) {
      seats[i] ??= line.removeAt(0);
    }

    // 시간이 끝나면 줄은 돌려보내고, 앉은 손님까지만 받는다.
    if (closing) {
      lost += line.length;
      line.clear();
      if (seats.every((c) => c == null)) {
        phase = Phase.over;
        pouring = false;
        strainer = null;
      }
    }
  }

  Customer _newCustomer() => Customer(
        Order(
          Firmness.values[_random.nextInt(Firmness.values.length)],
          scallion: _random.nextInt(4) != 0,
        ),
        _arrived,
      );

  bool addNoodles(int pot) {
    if (phase != Phase.open || pots[pot] != null || strainer?.pot == pot) {
      return false;
    }
    pots[pot] = 0;
    return true;
  }

  bool lift(int pot, double y) {
    final cooked = pots[pot];
    if (phase != Phase.open || cooked == null || strainer != null) return false;
    pots[pot] = null;
    strainer = Strainer(pot, cooked, y);
    return true;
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
      ..cooked = s.cooked
      ..drained = s.drained;
    strainer = null;
    return true;
  }

  void putBack() {
    final s = strainer;
    if (s == null) return;
    pots[s.pot] = s.cooked;
    strainer = null;
  }

  void tossNoodles() => strainer = null;

  void tossBowl() => bowl = Bowl();

  void addScallion() {
    if (phase == Phase.open) bowl.scallion = true;
  }

  bool serve(int seat) {
    final c = seats[seat];
    if (c == null || c.receipt != null || bowl.cooked == null) return false;
    final receipt = c.receipt = bowl.judge(c.order);
    money += receipt.paid;
    served++;
    for (final f in receipt.faults) {
      faults[f] = (faults[f] ?? 0) + 1;
    }
    bowl = Bowl();
    return true;
  }

  /// 지금 할 일 한 줄.
  String get hint {
    final s = strainer;
    if (s != null) {
      return s.drained
          ? '물이 다 빠졌다! 그릇에 놓기'
          : '위아래로 흔들어 물 털기 ${s.shakes}/${Balance.shakesNeeded}';
    }
    if (bowl.cooked != null) {
      if (bowl.broth < Balance.brothLine - Balance.brothSlack) {
        return '육수를 꾹 눌러 그릇의 선까지';
      }
      return '주문대로 파를 올리고, 그릇을 손님에게';
    }
    if (pots.any((p) => p != null)) return '주문한 익힘 칸에 오면 면을 건져 올리기';
    return '면을 솥으로 끌어다 넣기';
  }
}

String won(int amount) => '₩${amount.toString().replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+$)'),
      (m) => '${m[1]},',
    )}';
