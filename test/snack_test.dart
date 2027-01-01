import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ramen/art/layout.dart';
import 'package:ramen/game/campaign.dart';
import 'package:ramen/game/snack_day.dart';
import 'package:ramen/main.dart';

void pass(BossFight s, double seconds) {
  for (var i = 0; i < (seconds * 20).round(); i++) {
    s.tick(.05);
  }
}

void main() {
  test('볶음밥은 기름, 계란, 밥 순서를 지켜야 한다', () {
    final s = BossFight(Food.friedRice, random: Random(1));
    expect(s.add(Item.rice), false);
    expect(s.add(Item.oil), true);
    expect(s.add(Item.rice), false);
    expect([s.add(Item.egg), s.add(Item.rice)], [true, true]);
    expect(s.add(Item.sesame), false);
  });

  test('재료가 틀리면 무엇이 잘못됐는지 헷갈리지 않게 말한다', () {
    String serve(Item want, List<Item> put, {bool mayo = false}) {
      final d = Dish(Food.okonomiyaki)
        ..poured = true
        ..added.addAll({...Food.okonomiyaki.always, ...put});
      d.pieces.first.sides.setAll(0, [4, 4]);
      return d
          .judge(SnackOrder(Food.okonomiyaki, want, {if (mayo) Item.mayo}))
          .comment;
    }

    expect(serve(Item.pork, [Item.pork]), '진짜 맛있다!');
    expect(serve(Item.shrimp, [Item.pork]), '새우 시켰는데!');
    expect(serve(Item.pork, [Item.shrimp]), '삼겹살 시켰는데!');
    expect(serve(Item.pork, []), '삼겹살 안 넣었어!');
    expect(serve(Item.pork, [Item.pork, Item.cheese]), '치즈 안 시켰어!');
    expect(serve(Item.pork, [Item.pork, Item.mayo]), '마요 안 시켰어!');
    expect(serve(Item.pork, [Item.pork], mayo: true), '마요 안 넣었어!');
  });

  test('웍을 안 흔들면 탄다', () {
    final s = BossFight(Food.friedRice, random: Random(1));
    [Item.oil, Item.egg, Item.rice].forEach(s.add);
    for (var i = 0; i < 6; i++) {
      pass(s, 1.5);
      s.toss();
    }
    expect(s.dish.burnt, false);
    pass(s, Dish.scorchLimit + .5);
    expect(s.dish.burnt, true);
  });

  test('타코야끼는 덜 익으면 안 구르고, 양면이 익어야 소스를 뿌린다', () {
    final s = BossFight(Food.takoyaki, random: Random(1));
    s
      ..add(Item.oil)
      ..add(Item.batter);
    pass(s, 1.6);
    s.pouring = false;
    expect(s.dish.batter, closeTo(Dish.batterLine, .03));
    expect(s.flip(0), false);
    expect(s.add(Item.octopus), true);
    pass(s, 3);
    for (var i = 0; i < 6; i++) {
      expect(s.flip(i), true);
    }
    expect(s.add(Item.sauce), false);
    pass(s, 3);
    expect(s.add(Item.sauce), true);
  });

  test('오코노미야키는 섞어서 붓고 뒤집는다', () {
    final s = BossFight(Food.okonomiyaki, random: Random(1));
    expect(s.add(Item.pork), false);
    s.add(Item.batter);
    s.stir();
    expect(s.dish.stirred, 0);
    [Item.cabbage, Item.egg].forEach(s.add);
    for (var i = 0; i < Dish.stirsNeeded; i++) {
      s.stir();
    }
    expect(s.dish.poured, true);
    expect(s.add(Item.pork), true);
    pass(s, 4);
    expect(s.flip(0), true);
    pass(s, 4);
    expect(s.dish.cooked, true);
  });

  /// 주문대로 완벽하게 만든 접시. [wrong]이면 재료를 몽땅 뺀다.
  Dish plate(BossFight f, {bool wrong = false, bool slip = false}) {
    final d = Dish(f.food)
      ..batter = Dish.batterLine
      ..poured = true
      ..tossed = Dish.tossesNeeded
      ..added.addAll(f.order.items);
    for (final p in d.pieces) {
      p.sides.setAll(0, [4, 4]);
    }
    if (slip) d.added.remove(f.order.main);
    if (wrong) {
      d.added
        ..clear()
        ..add(Item.rice);
    }
    return d;
  }

  test('맛있게 먹으면 HP가 깎이고, 빠르고 이어질수록 세다', () {
    final f = BossFight(Food.takoyaki, random: Random(1));
    f.dish = plate(f);
    expect(f.serve(), true);
    final first = f.lastDamage;
    expect((first, f.hp), (160, f.maxHp - 160));
    f.dish = plate(f);
    expect(f.serve(), false, reason: '먹는 동안에는 못 낸다');
    pass(f, BossFight.eatFor + .1);
    f.dish = plate(f);
    f.serve();
    expect(f.lastDamage, greaterThan(first));
    expect(f.hearts, 3);
  });

  test('하나 틀리면 조금만 깎이고, 엉망이면 목숨이 깎인다', () {
    final f = BossFight(Food.friedRice, random: Random(1));
    f.dish = plate(f, slip: true);
    f.serve();
    expect((f.lastDamage, f.hearts), (45, 3));
    pass(f, BossFight.eatFor + .1);
    f.dish = plate(f, wrong: true);
    f.serve();
    expect((f.lastDamage, f.hearts), (0, 2));
  });

  test('기다리게 하면 목숨이 깎이고, 세 번이면 진다', () {
    final f = BossFight(Food.okonomiyaki, random: Random(1));
    pass(f, f.patience + .1);
    expect((f.hearts, f.lost), (2, false));
    pass(f, f.patience * 2 + BossFight.outro + 1);
    expect((f.hearts, f.lost, f.over, f.won), (0, true, true, false));
  });

  test('사나워지면 재료를 뺏으려 하고, 누르면 막는다', () {
    BossFight angry() {
      final f = BossFight(Food.friedRice, random: Random(3))..hp = 300;
      while (f.reaching == null) {
        f.tick(.05);
      }
      return f;
    }

    final calm = BossFight(Food.friedRice, random: Random(3));
    pass(calm, 20);
    expect((calm.phase, calm.reaching), (1, null));

    final blocked = angry();
    expect(blocked.phase, 2);
    final hp = blocked.hp;
    expect(blocked.parry(), true);
    expect(
      (blocked.hp, blocked.reaching, blocked.grabbed.length),
      (hp - 15, null, 0),
    );

    final robbed = angry();
    final item = robbed.reaching!;
    pass(robbed, BossFight.reachTime + .1);
    expect(robbed.grabbed.keys, [item]);
    expect(robbed.add(item), false);
    pass(robbed, BossFight.grabTime);
    expect(robbed.grabbed, isEmpty);
  });

  test('모든 보스를 이길 수 있고, 레벨이 오르면 더 세다', () {
    for (final food in Food.values) {
      for (final level in [1, 4]) {
        final f = BossFight(food, level: level, random: Random(level));
        while (!f.over) {
          if (f.eating <= 0) {
            f.dish = plate(f);
            f.serve();
          }
          f.tick(.1);
        }
        expect((f.won, f.hearts), (true, 3));
      }
    }
    final low = BossFight(Food.takoyaki),
        high = BossFight(Food.takoyaki, level: 3);
    expect(high.maxHp, greaterThan(low.maxHp));
    expect(high.patience, lessThan(low.patience));
  });

  for (final food in Food.values) {
    testWidgets('손으로 ${food.label} 한 접시를 만들어 낸다', (tester) async {
      final game = Campaign(random: Random(2));
      await tester.pumpWidget(RamenApp(game: game));
      final area = tester.getRect(find.byKey(const Key('stall')));
      Offset at(Offset p) => area.topLeft + p * (area.width / Stall.width);
      Future<void> wait(double seconds) async {
        for (var i = 0; i < (seconds * 20).round(); i++) {
          await tester.pump(const Duration(milliseconds: 50));
        }
      }

      await tester.tapAt(at(Stall.titleChallenge.center));
      await wait(.1);
      expect(game.stage, Stage.challengeMenu);
      await tester.tapAt(at(Stall.foodCard(food.index).center));
      await wait(.3);
      final s = game.fight!;
      final order = s.order;
      Future<void> tap(Item i) async {
        if (!order.items.contains(i)) return;
        final left = food.left.indexOf(i);
        await tester.tapAt(
          at(
            left >= 0
                ? Stall.snackLeft(left).center
                : Stall.snackRight(food.right.indexOf(i)).center,
          ),
        );
        await wait(.1);
      }

      const fire = Offset(160, 147);
      Future<void> rub(Offset by, int times) async {
        final g = await tester.startGesture(at(fire));
        for (var i = 0; i < times; i++) {
          await g.moveTo(at(fire + by));
          await g.moveTo(at(fire - by));
          await wait(.1);
        }
        await g.up();
      }

      switch (food) {
        case Food.friedRice:
          for (final i in [...food.left, Item.kimchi, Item.soy]) {
            await tap(i);
          }
          await rub(const Offset(0, 12), 5);
          await tap(Item.sesame);
        case Food.takoyaki:
          await tap(Item.oil);
          final pour = await tester.startGesture(
            at(Stall.snackLeft(food.left.indexOf(Item.batter)).center),
          );
          await wait(1.6);
          await pour.up();
          for (final i in food.left.skip(2)) {
            await tap(i);
          }
          await wait(2.6);
          for (final row in [0, 3]) {
            final g = await tester.startGesture(
              at(Stall.hole(row) - const Offset(16, 0)),
            );
            await g.moveTo(at(Stall.hole(row + 2) + const Offset(8, 0)));
            await g.up();
          }
          await wait(3);
          for (final i in food.right) {
            await tap(i);
          }
        case Food.okonomiyaki:
          for (final i in food.left.take(3)) {
            await tap(i);
          }
          await rub(const Offset(20, 0), 4);
          for (final i in food.left.skip(3)) {
            await tap(i);
          }
          await wait(4);
          await tester.tapAt(at(fire));
          await wait(4);
          for (final i in food.right) {
            await tap(i);
          }
      }

      final g = await tester.startGesture(at(fire));
      await g.moveTo(at(const Offset(150, 100)));
      await g.moveTo(at(Stall.boss.center));
      await g.up();
      await wait(.3);
      expect(s.verdict?.comment, '진짜 맛있다!');
      expect(s.hp, lessThan(s.maxHp - 100));
      expect(s.dish.isEmpty, true);
      expect(tester.takeException(), isNull);
    });
  }

  test('재료마다 넣을지 뺄지 알려 준다', () {
    final f = BossFight(Food.friedRice, random: Random(1));
    final skipped = f.food.mains.firstWhere((i) => i != f.order.main);
    expect(f.needOf(Item.oil), Need.now);
    expect(f.needOf(Item.egg), Need.later);
    expect(f.needOf(skipped), Need.never);
    f.add(Item.oil);
    expect(f.needOf(Item.oil), Need.done);
    expect(f.needOf(Item.egg), Need.now);
    expect(f.needOf(f.order.main), Need.now);
    f.add(skipped);
    expect(f.needOf(skipped), Need.wrong);
  });

  test('타코야끼 반죽은 선까지 차야 다 넣은 것이다', () {
    final f = BossFight(Food.takoyaki, random: Random(1))..add(Item.oil);
    expect(f.needOf(Item.batter), Need.now);
    f.dish.batter = .3;
    expect(f.needOf(Item.batter), Need.now);
    f.dish.batter = Dish.batterLine;
    expect(f.needOf(Item.batter), Need.done);
  });
}
