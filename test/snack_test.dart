import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ramen/art/layout.dart';
import 'package:ramen/game/campaign.dart';
import 'package:ramen/game/ramen_day.dart';
import 'package:ramen/game/snack_day.dart';
import 'package:ramen/main.dart';

void pass(SnackDay s, double seconds) {
  for (var i = 0; i < (seconds * 20).round(); i++) {
    s.tick(.05);
  }
}

void main() {
  test('볶음밥은 기름, 계란, 밥 순서를 지켜야 한다', () {
    final s = SnackDay(Food.friedRice, random: Random(1));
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
    final s = SnackDay(Food.friedRice, random: Random(1));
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
    final s = SnackDay(Food.takoyaki, random: Random(1));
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
    final s = SnackDay(Food.okonomiyaki, random: Random(1));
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

  test('세 명을 놓치면 끝나고, 손님은 갈수록 빨라진다', () {
    final s = SnackDay(Food.takoyaki, random: Random(1));
    final (gap, patience) = (s.interval, s.patience);
    pass(s, 300);
    expect((s.over, s.hearts, s.served), (true, 0, 0));
    expect(s.interval, lessThan(gap));
    expect(s.patience, lessThan(patience));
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
      final s = game.snack!;
      final order = s.seats[0]!.snack!;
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
      await g.moveTo(at(Stall.seat(0, 3).center));
      await g.up();
      await wait(.3);
      final receipt = s.seats[0]!.receipt;
      expect(receipt?.comment, '진짜 맛있다!');
      expect(receipt!.faults, <Fault>{});
      expect(s.money, receipt.paid);
      expect(s.dish.isEmpty, true);
      expect(tester.takeException(), isNull);
    });
  }
}
