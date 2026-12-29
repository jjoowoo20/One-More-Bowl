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
  RamenDay open() => RamenDay(random: Random(1))..start();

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
    for (final (t, ok) in [(4.9, false), (5.1, true), (6.9, true), (7.1, false)]) {
      expect((good(order)..cooked = t).judge(order).faults.isEmpty, ok,
          reason: '$t초');
    }
  });

  test('물을 덜 털면 면이 틀린 것', () {
    expect((good(order)..drained = false).judge(order).faults, {Fault.noodle});
  });

  test('올렸다 내리기 세 번이면 물이 빠지고, 잔떨림은 세지 않는다', () {
    final s = Strainer(0, 6, 100);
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

  test('손님은 18초마다 오고 40초를 기다리다 간다', () {
    final day = open();
    pass(day, 1);
    expect(day.seats.whereType<Customer>().length, 1);
    pass(day, 18);
    expect(day.seats.whereType<Customer>().length, 2);
    pass(day, 22);
    expect(day.lost, 1);
  });

  test('다 맞게 내면 첫날은 손님 10명, 10만 원', () {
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
    expect((day.served, day.lost, day.money), (10, 0, 100000));
    expect(day.debtLeft, 400000);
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
    expect(day.pots[0], closeTo(2, .01));
  });

  test('면 없는 그릇은 낼 수 없다', () {
    final day = open()..tick(.05);
    day.bowl.broth = .8;
    expect(day.serve(0), false);
  });

  test('돈 표기', () {
    expect([won(0), won(12000), won(1234567)],
        ['₩0', '₩12,000', '₩1,234,567']);
  });
}
