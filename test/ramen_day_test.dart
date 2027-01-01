import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:ramen/game/balance.dart';
import 'package:ramen/game/ramen_day.dart';

void pass(RamenDay day, double seconds) {
  for (var i = 0; i < (seconds * 20).round(); i++) {
    day.tick(.05);
  }
}

Bowl good(Order o) => Bowl()
  ..cooked = o.firmness.seconds
  ..drained = true
  ..broth = Balance.brothLine
  ..scallion = o.scallion;

void main() {
  const order = Order(Firmness.firm, scallion: true);
  RamenDay open() =>
      RamenDay(rules: const DayRules(surprises: false), random: Random(1));

  test('셋 다 맞으면 팁까지 만 원', () {
    expect(good(order).judge(order).paid, 10000);
  });

  test('틀린 것마다 2,000원씩 깎인다', () {
    expect((good(order)..cooked = 9).judge(order).paid, 6000);
    final bad = good(order)
      ..cooked = 9
      ..drained = false
      ..broth = 1
      ..scallion = false;
    expect(bad.judge(order).faults, Fault.values.toSet());
    expect(bad.judge(order).paid, 2000);
  });

  test('익힘은 앞뒤 1초까지 봐준다', () {
    for (final (t, ok) in [
      (4.9, false),
      (5.1, true),
      (6.9, true),
      (7.1, false),
    ]) {
      expect(
        (good(order)..cooked = t).judge(order).faults.isEmpty,
        ok,
        reason: '$t초',
      );
    }
  });

  test('물을 덜 털면 면이 틀린 것', () {
    expect((good(order)..drained = false).judge(order).faults, {Fault.noodle});
  });

  test('올렸다 내리기 세 번이면 물이 빠지고, 잔떨림은 세지 않는다', () {
    final s = Strainer(0, Noodles(6), 100);
    for (var i = 0; i < 20; i++) {
      s.moveTo(i.isEven ? 97 : 100);
    }
    expect(s.shakes, 0);
    for (var i = 0; i < 3; i++) {
      expect(s.drained, false);
      s.moveTo(85);
      s.moveTo(100);
    }
    expect(s.drained, true);
  });

  test('손님은 15초마다 오고 40초를 기다리다 간다', () {
    final day = open();
    pass(day, 1);
    expect(day.seats.whereType<Customer>().length, 1);
    pass(day, 15);
    expect(day.seats.whereType<Customer>().length, 2);
    pass(day, 25);
    expect(day.lost, 1);
  });

  test('다 맞게 내면 첫날 손님 12명에게서 보너스까지 받는다', () {
    final day = open();
    while (day.phase == Phase.open) {
      day.tick(.05);
      for (var i = 0; i < day.seats.length; i++) {
        final c = day.seats[i];
        if (c == null || c.receipt != null) continue;
        day.bowl = good(c.order);
        expect(day.serve(i), true);
      }
    }
    expect((day.served, day.lost, day.money), (12, 0, 148500));
  });

  test('아무것도 안 해도 하루는 끝나고 손님 수가 맞는다', () {
    final day = open();
    pass(day, 230);
    expect(day.phase, Phase.over);
    expect((day.served, day.lost, day.money), (0, 12, 0));
  });

  test('면이 든 그릇에 또 담으면 솥으로 돌아간다', () {
    final day = open();
    day.bowl.cooked = 6;
    day.addNoodles(0);
    pass(day, 2);
    day.lift(0, 100);
    expect(day.dropInBowl(), false);
    expect(day.pots[0]!.cooked, closeTo(2, .01));
  });

  test('면 없는 그릇은 낼 수 없다', () {
    final day = open()..tick(.05);
    day.bowl.broth = .8;
    expect(day.serve(0), false);
  });

  test('돈 표기', () {
    expect([won(0), won(12000), won(1234567)], ['₩0', '₩12,000', '₩1,234,567']);
  });

  Chashu meat(double a, double b) => Chashu()
    ..sides[0] = a
    ..sides[1] = b;

  test('차슈는 양면이 다 익어야 하고 타면 안 된다', () {
    const o = Order(Firmness.firm, scallion: true, chashu: true);
    int paid(Chashu? m) => (good(o)..chashu = m).judge(o).paid;
    expect(paid(meat(4, 4)), 10000);
    expect(
      [paid(null), paid(meat(4, 1)), paid(meat(4, 7))],
      [6000, 6000, 6000],
    );
    expect((good(order)..chashu = meat(4, 4)).judge(order).paid, 6000);
  });

  test('차슈는 아래로 놓인 면만 익는다', () {
    final day = RamenDay(rules: const DayRules(number: 2), random: Random(1));
    day.placeMeat();
    pass(day, 4);
    day.flipMeat();
    pass(day, 2);
    expect(day.grill!.sides[0], closeTo(4, .01));
    expect(day.grill!.sides[1], closeTo(2, .01));
    expect(day.grill!.good, false);
  });

  test('곱빼기는 면을 두 번 넣고, 넣으면 익은 정도가 반으로 준다', () {
    final day = RamenDay(rules: const DayRules(number: 2), random: Random(1));
    day.addNoodles(0);
    pass(day, 2);
    expect(day.addNoodles(0), true);
    expect(day.pots[0]!.cooked, closeTo(1, .01));
    expect(day.addNoodles(0), false);
    const o = Order(Firmness.firm, scallion: true, portions: 2);
    expect(good(o).judge(o, 6000).paid, 4000);
    expect((good(o)..portions = 2).judge(o, 6000).paid, 8000);
  });

  test('1일차에는 차슈도 곱빼기도 없다', () {
    final day = open();
    expect(day.placeMeat(), false);
    day.addNoodles(0);
    expect(day.addNoodles(0), false);
  });

  test('3일차부터 면이 불고, 보온 그릇이면 더 버틴다', () {
    for (final (number, warm, soggy) in [
      (2, false, false),
      (3, false, true),
      (3, true, false),
    ]) {
      final day = RamenDay(
        rules: DayRules(number: number, warmBowl: warm),
      );
      day.bowl.cooked = 6;
      pass(day, 12);
      expect(day.bowl.soggy, soggy, reason: '$number일차 보온 $warm');
    }
  });

  test('완벽하면 연속 보너스가 붙고, 틀리거나 놓치면 끊긴다', () {
    final day = open()..tick(.05);
    Receipt serve({bool wrong = false, double waited = 20}) {
      final c = day.seats[0] = Customer(order, 0)..waited = waited;
      day.bowl = good(order)..scallion = !wrong;
      day.serve(0);
      return c.receipt!;
    }

    expect(
      [for (var i = 0; i < 8; i++) serve().bonus],
      [
        0, 500, 1000, 1500, 2000, 2500, 2500, 2500, //
      ],
    );
    expect((serve(wrong: true).bonus, day.combo, day.bestCombo), (0, 0, 8));
    expect(serve(waited: 5).bonus, Balance.quickBonus);
    expect(day.combo, 1);
    day.seats[0] = Customer(order, 0)..waited = Balance.patience;
    day.tick(.05);
    expect(day.combo, 0);
  });

  test('진상은 상을 내리쳐 옆 손님의 시간을 깎는다', () {
    final day = open()..tick(.05);
    final calm = day.seats[1] = Customer(order, 0);
    day.seats[0] = Customer(order, 1, Kind.rude);
    pass(day, 7.2);
    expect(day.seats[0]!.bangs, 1);
    expect(calm.waited, closeTo(7.2 + Balance.bangHurry, .1));
  });

  RamenDay runaway() {
    final day = open()..tick(.05);
    day.seats[0] = Customer(order, 0, Kind.rude)..waited = 20;
    day.bowl = good(order);
    day.serve(0);
    expect(day.money, 0);
    pass(day, Balance.eatTime + .1);
    expect(day.runner, isNotNull);
    return day;
  }

  test('먹튀를 잡으면 밥값과 벌금을 받는다', () {
    final day = runaway();
    expect(day.catchRunner(), true);
    expect((day.money, day.caught, day.escaped), (13000, 1, 0));
    expect(day.catchRunner(), false);
  });

  test('먹튀를 놓치면 한 푼도 못 받는다', () {
    final day = runaway();
    pass(day, Balance.runTime + .1);
    expect((day.money, day.caught, day.escaped), (0, 0, 1));
  });

  test('단체를 모두 받으면 보너스, 한 명이라도 놓치면 없다', () {
    for (final lose in [false, true]) {
      final day = open()..tick(.05);
      final g = Group(3);
      for (var i = 0; i < 3; i++) {
        day.seats[i] = Customer(order, i, Kind.office, g)..waited = 20;
      }
      if (lose) {
        day.seats[2]!.waited = Balance.patience;
        day.tick(.05);
      }
      for (var i = 0; i < (lose ? 2 : 3); i++) {
        day.bowl = good(order);
        day.serve(i);
      }
      expect((g.done, g.failed), (!lose, lose));
      // 그릇 값에 연속 보너스 500, 1,000원이 더 붙는다.
      expect(day.money, lose ? 20500 : 31500 + Balance.groupBonus);
    }
  });

  test('어느 날이든 진상과 단체가 오고, 하루는 끝난다', () {
    for (var number = 1; number <= 7; number++) {
      for (var seed = 0; seed < 8; seed++) {
        final day = RamenDay(
          rules: DayRules(number: number),
          random: Random(seed),
        );
        var rude = 0;
        final met = <Customer>{};
        for (var i = 0; i < 6000 && day.phase == Phase.open; i++) {
          day.tick(.05);
          for (var s = 0; s < day.seats.length; s++) {
            final c = day.seats[s];
            if (c == null || !met.add(c)) continue;
            if (c.kind == Kind.rude) rude++;
            day.bowl = good(c.order)..portions = c.order.portions;
            day.serve(s);
          }
        }
        expect(day.phase, Phase.over);
        expect(rude, number >= 4 ? 2 : 1, reason: '$number일차 $seed');
        expect(day.group!.done, true);
        expect(day.escaped, rude);
      }
    }
  });

  RamenDay calm(int number) => RamenDay(
    rules: DayRules(number: number, surprises: false),
    random: Random(2),
  )..tick(.05);

  test('할아버지는 익힘에 깐깐하지만 팁이 후하다', () {
    final day = calm(3);
    Receipt serve(double cooked, Kind kind) {
      final c = day.seats[0] = Customer(order, 0, kind)..waited = 20;
      day.combo = 0;
      day.bowl = good(order)..cooked = cooked;
      day.serve(0);
      return c.receipt!;
    }

    expect(serve(6.8, Kind.office).paid, 10000);
    expect(serve(6.8, Kind.grandpa).faults, {Fault.noodle});
    expect(serve(6.4, Kind.grandpa).paid, 13000);
  });

  test('미소는 선이 낮고, 국물을 섞거나 틀리면 안 된다', () {
    const miso = Order(Firmness.firm, scallion: true, soup: Soup.miso);
    Bowl bowl(List<(Soup, double)> pours) {
      final b = good(miso)..broth = 0;
      for (final (soup, amount) in pours) {
        b.pour(soup, amount);
      }
      return b;
    }

    expect(bowl([(Soup.miso, .6)]).judge(miso).faults, isEmpty);
    expect(bowl([(Soup.miso, .8)]).judge(miso).faults, {Fault.broth});
    expect(bowl([(Soup.shoyu, .8)]).judge(miso).faults, {Fault.broth});
    expect(
      bowl([(Soup.shoyu, .3), (Soup.miso, .3)]).judge(miso).comment,
      '국물이 섞였어',
    );
  });

  test('계란은 주문대로, 손이 가는 주문은 값을 더 받는다', () {
    const o = Order(
      Firmness.firm,
      scallion: true,
      egg: true,
      chashu: true,
      soup: Soup.miso,
    );
    expect(good(o).judge(o).faults, {Fault.topping});
    final day = calm(4);
    final c = day.seats[0] = Customer(o, 0)..waited = 20;
    day.bowl = good(o)
      ..broth = 0
      ..chashu = meat(4, 4)
      ..pour(Soup.miso, Balance.misoLine);
    day.addEgg();
    day.serve(0);
    expect((c.receipt!.faults.length, c.receipt!.paid), (0, 14000));
  });

  test('취객은 면 익힘만 두고 주문을 한 번 바꾼다', () {
    final day = calm(6);
    final c = day.seats[0] = Customer(order, 0, Kind.drunk)..changeAt = 2;
    pass(day, 3);
    final changed = c.order;
    expect(changed, isNot(same(order)));
    expect(changed.firmness, order.firmness);
    pass(day, 10);
    expect(c.order, same(changed));
  });

  test('비 오는 날은 뜸하고 팁 두 배, 마지막 날은 몰려온다', () {
    const normal = DayRules(number: 4), rain = DayRules(number: 5);
    const last = DayRules(number: 7);
    expect(rain.arrivalEvery, greaterThan(normal.arrivalEvery));
    expect(last.arrivalEvery, lessThan(normal.arrivalEvery));
    final day = calm(5);
    final c = day.seats[0] = Customer(order, 0)..waited = 20;
    day.bowl = good(order);
    day.serve(0);
    expect(c.receipt!.paid, 12000);
  });
}
