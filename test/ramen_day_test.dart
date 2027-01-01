import 'dart:math';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:ramen/art/guest_outlines.dart';
import 'package:ramen/art/guests.dart';
import 'package:ramen/game/balance.dart';
import 'package:ramen/game/chapters.dart';
import 'package:ramen/game/gear.dart';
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

/// 국물까지 주문에 맞춘 그릇.
Bowl exact(Order o) => good(o)
  ..soup = o.soup
  ..broth = o.soup.line;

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

  test('익힘은 허용 오차까지만 봐준다', () {
    final t = order.firmness.seconds, slack = Balance.cookSlack;
    for (final (off, ok) in [
      (-slack - .1, false),
      (-slack + .1, true),
      (slack - .1, true),
      (slack + .1, false),
    ]) {
      expect(
        (good(order)..cooked = t + off).judge(order).faults.isEmpty,
        ok,
        reason: '$off초',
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

  test('손님은 13초마다 오고, 기다리다 지치면 간다', () {
    final day = open();
    pass(day, 1);
    expect(day.seats.whereType<Customer>().length, 1);
    pass(day, 13);
    expect(day.seats.whereType<Customer>().length, 2);
    pass(day, Balance.patience - 13.5);
    expect(day.lost, 1);
  });

  test('다 맞게 내면 첫날 손님 10명에게서 보너스까지 받는다', () {
    final day = open();
    while (day.phase == Phase.open) {
      day.tick(.05);
      for (var i = 0; i < day.seats.length; i++) {
        final c = day.seats[i];
        if (c == null || c.receipt != null) continue;
        day.bowl = exact(c.order);
        expect(day.serve(i), true);
      }
    }
    expect((day.served, day.lost, day.money), (10, 0, 122500));
  });

  test('아무것도 안 해도 하루는 끝나고 손님 수가 맞는다', () {
    final day = open();
    pass(day, 230);
    expect(day.phase, Phase.over);
    expect((day.served, day.lost, day.money), (0, 10, 0));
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
    final day = RamenDay(rules: const DayRules(number: 3), random: Random(1));
    day.placeMeat();
    pass(day, 4);
    day.flipMeat();
    pass(day, 2);
    expect(day.grill!.sides[0], closeTo(4, .01));
    expect(day.grill!.sides[1], closeTo(2, .01));
    expect(day.grill!.good, false);
  });

  test('곱빼기는 면을 두 번 넣고, 넣으면 익은 정도가 반으로 준다', () {
    final day = RamenDay(rules: const DayRules(number: 6), random: Random(1));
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

  test('12장부터 면이 불고, 보온 그릇이면 더 버틴다', () {
    for (final (number, warm, soggy) in [
      (11, 0, false),
      (12, 0, true),
      (12, 1, false),
    ]) {
      final day = RamenDay(
        rules: DayRules(
          number: number,
          gear: {Gear.warmBowl: warm},
          surprises: false,
        ),
      );
      day.bowl.cooked = 6;
      pass(day, Balance.soggyAfter + 2);
      expect(day.bowl.soggy, soggy, reason: '$number장 보온 $warm');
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

  (RamenDay, Customer) withRude(Mischief plan) {
    final day = open()..tick(.05);
    final rude = day.seats[0] = Customer(order, 1, Kind.rude);
    day.threaten(rude, plan);
    return (day, rude);
  }

  test('진상을 안 말리면 사고를 친다', () {
    final (day, _) = withRude(Mischief.leek);
    pass(day, Balance.threatTime + .1);
    day.addScallion();
    expect(day.bowl.scallion, false);
    pass(day, Balance.blockTime);
    day.addScallion();
    expect(day.bowl.scallion, true);

    final (other, _) = withRude(Mischief.ladle);
    pass(other, Balance.threatTime + .1);
    other.pouring = true;
    pass(other, 1);
    expect(other.bowl.broth, 0);

    final (third, _) = withRude(Mischief.bang);
    final calm = third.seats[1] = Customer(order, 0);
    pass(third, Balance.threatTime + .1);
    expect(calm.waited, closeTo(1.6 + Balance.bangHurry, .1));
  });

  test('제때 누르면 말릴 수 있다', () {
    final (day, rude) = withRude(Mischief.leek);
    pass(day, 1);
    expect(day.talk(0), true);
    pass(day, 1);
    expect((rude.plan, day.leekBlocked), (null, 0));
    expect(day.talk(0), false);
  });

  test('부탁을 들어주면 팁과 여유, 무시하면 짜증', () {
    for (final help in [true, false]) {
      final day = open()..tick(.05);
      final c = day.seats[0] = Customer(order, 0)
        ..waited = 10
        ..askAt = 10;
      pass(day, .1);
      expect(c.ask, Ask.water);
      if (help) day.talk(0);
      pass(day, Balance.askTime + .1);
      expect(day.money, help ? Balance.askTip : 0);
      expect(
        c.waited,
        closeTo(15.2 + (help ? -Balance.askRest : Balance.askAnger), .2),
      );
    }
  });

  test('고양이는 손님을 부르고 잠시 쉰다', () {
    final day = open()..tick(.05);
    expect((day.callIn(), day.callIn()), (true, false));
    day.tick(.05);
    expect(day.seats.whereType<Customer>().length, 2);
    pass(day, Balance.catRest);
    expect(day.callIn(), true);
  });

  test('피버는 다 모아야 켜지고, 손님이 기다려 주고 돈을 더 준다', () {
    final day = open()..tick(.05);
    expect(day.startFever(), false);
    day.gauge = Balance.feverNeed;
    final c = day.seats[0] = Customer(order, 0)..waited = 20;
    expect(day.startFever(), true);
    pass(day, 5);
    expect(c.waited, 20);
    day.bowl = good(order);
    day.serve(0);
    expect((c.receipt!.paid, day.gauge), (15000, 0));
    pass(day, Balance.feverTime);
    expect(day.fever, 0);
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

  test('정해진 장부터 진상과 단체가 오고, 하루는 끝난다', () {
    for (var number = 1; number <= Balance.lastDay; number++) {
      for (var seed = 0; seed < 3; seed++) {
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
            day.bowl = exact(c.order)..portions = c.order.portions;
            day.serve(s);
          }
        }
        expect(day.phase, Phase.over);
        expect(
          rude,
          number >= 14 ? 2 : (number >= 4 ? 1 : 0),
          reason: '$number장 $seed',
        );
        expect(day.group?.done, number >= 2 ? true : null);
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

    expect(serve(4.0, Kind.office).paid, 10000);
    expect(serve(4.0, Kind.grandpa).faults, {Fault.noodle});
    expect(serve(3.7, Kind.grandpa).paid, 13000);
  });

  test('돈코츠에 간장을 타면 쇼유, 된장을 타면 미소', () {
    Receipt make(Soup want, List<Soup> sauces, [double? broth]) {
      final o = Order(Firmness.firm, scallion: true, soup: want);
      final b = good(o)..broth = broth ?? want.line;
      sauces.forEach(b.addSauce);
      return b.judge(o);
    }

    expect(make(Soup.tonkotsu, []).faults, isEmpty);
    expect(make(Soup.shoyu, [Soup.shoyu]).faults, isEmpty);
    expect(make(Soup.miso, [Soup.miso]).faults, isEmpty);
    expect(make(Soup.shoyu, []).comment, '쇼유인데 싱거워');
    expect(make(Soup.tonkotsu, [Soup.shoyu]).comment, '돈코츠 시켰는데');
    expect(make(Soup.shoyu, [Soup.shoyu, Soup.miso]).faults, {Fault.broth});
    // 된장을 풀면 선이 낮아서, 평소만큼 부으면 넘친다.
    expect(make(Soup.miso, [Soup.miso], .8).comment, '국물이 넘쳐');
  });

  test('된장은 8장부터', () {
    final day = calm(1)..addSauce(Soup.miso);
    expect(day.bowl.soup, Soup.tonkotsu);
    day.addSauce(Soup.shoyu);
    expect(day.bowl.soup, Soup.shoyu);
  });

  test('계란은 주문대로, 손이 가는 주문은 값을 더 받는다', () {
    const o = Order(
      Firmness.firm,
      scallion: true,
      egg: true,
      chashu: true,
      soup: Soup.miso,
    );
    expect(exact(o).judge(o).faults, {Fault.topping});
    final day = calm(8);
    final c = day.seats[0] = Customer(o, 0)..waited = 20;
    day.bowl = good(o)
      ..broth = 0
      ..chashu = meat(4, 4)
      ..addSauce(Soup.miso)
      ..pour(Balance.misoLine);
    day.addEgg();
    day.serve(0);
    expect((c.receipt!.faults.length, c.receipt!.paid), (0, 15000));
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
    const normal = DayRules(number: 8), rain = DayRules(number: 7);
    const last = DayRules(number: 20);
    expect(rain.arrivalEvery, greaterThan(normal.arrivalEvery));
    expect(last.arrivalEvery, lessThan(normal.arrivalEvery));
    final day = calm(7);
    final c = day.seats[0] = Customer(order, 0)..waited = 20;
    day.bowl = good(order);
    day.serve(0);
    expect(c.receipt!.paid, 12000);
  });

  test('20장마다 제목과 이야기, 할당이 있다', () {
    expect(Chapter.all.length, Balance.lastDay);
    expect(Balance.quotas.length, Balance.lastDay);
    expect({for (final c in Chapter.all) c.title}.length, Balance.lastDay);
  });

  test('장비는 단계마다 좋아지고, 끝까지 올려도 말이 된다', () {
    const base = DayRules(number: 12);
    final top = DayRules(
      number: 12,
      gear: {for (final g in Gear.values) g: g.max},
    );
    expect((top.pots, top.seats), (2, 4));
    expect(top.cookSlack, greaterThan(base.cookSlack));
    // 꼬들과 보통의 초록 칸이 겹치면 안 된다.
    expect(
      Firmness.normal.seconds - Firmness.firm.seconds,
      greaterThanOrEqualTo(top.cookSlack * 2),
    );
    expect(top.brothSlack, greaterThan(base.brothSlack));
    expect(top.meatFrom, lessThan(base.meatFrom));
    expect(top.arrivalEvery, lessThan(base.arrivalEvery));
    expect(top.comfort, greaterThan(base.comfort));
    expect(top.catRest, inExclusiveRange(0, base.catRest));
    expect(top.feverTime, greaterThan(base.feverTime));
  });

  test('손님 얼굴은 골고루 섞여 나온다', () {
    final day = RamenDay(rules: const DayRules(surprises: false));
    final seen = <int>{};
    for (var i = 0; i < 4000 && day.phase == Phase.open; i++) {
      day.tick(.05);
      final now = [for (final c in day.seats.nonNulls) c.look];
      expect(now.toSet().length, now.length, reason: '같은 얼굴이 나란히 앉았다');
      seen.addAll(now);
    }
    expect(seen.length, greaterThan(4));
    expect(seen.every((i) => i >= 0 && i < Customer.looks), isTrue);
  });

  test('손님 명단과 얼굴 수, 윤곽이 맞는다', () {
    expect(Guest.all.length, Customer.looks);
    for (final g in Guest.all.where((g) => g.cut)) {
      final r = guestShape(g.name).getBounds();
      expect(r.contains(Offset(g.mouthX, g.mouthY)), isTrue, reason: g.label);
      expect(r.bottom, closeTo(g.floor, 6), reason: g.label);
    }
  });
}
