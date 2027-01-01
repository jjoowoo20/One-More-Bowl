import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ramen/art/layout.dart';
import 'package:ramen/game/balance.dart';
import 'package:ramen/game/campaign.dart';
import 'package:ramen/game/ramen_day.dart';
import 'package:ramen/main.dart';

void main() {
  for (final pots in [1, 2]) {
    testWidgets('손으로 한 그릇을 끝까지 만들어 낸다 (솥 $pots개)', (tester) async {
      final game = Campaign(startingPots: pots, random: Random(1));
      await tester.pumpWidget(RamenApp(game: game));
      final area = tester.getRect(find.byKey(const Key('stall')));
      Offset at(Offset p) => area.topLeft + p * (area.width / Stall.width);
      Future<void> wait(double seconds) async {
        for (var i = 0; i < (seconds * 20).round(); i++) {
          await tester.pump(const Duration(milliseconds: 50));
        }
      }

      final pot = Stall.pot(pots - 1, pots).center;
      await tester.tapAt(at(Stall.titleMain.center));
      await tester.tapAt(at(Stall.chapter(1).center));
      await wait(.5);
      final day = game.day;
      final order = day.seats[0]!.order;

      await tester.dragFrom(
        at(Stall.noodles(grill: false).center),
        at(pot) - at(Stall.noodles(grill: false).center),
      );
      await wait(order.firmness.seconds);

      final lift = await tester.startGesture(at(pot));
      for (var i = 0; i < 3; i++) {
        await lift.moveTo(at(pot - const Offset(0, 20)));
        await lift.moveTo(at(pot));
      }
      await lift.moveTo(at(Stall.bowl.center));
      await lift.up();
      expect(day.bowl.drained, true);

      final pour = await tester.startGesture(at(Stall.pour.center));
      await wait(Balance.brothLine / Balance.pourPerSecond);
      await pour.up();
      await wait(.5);

      if (order.soup == Soup.shoyu) {
        await tester.tapAt(at(Stall.soy(miso: false).center));
      }
      if (order.scallion) await tester.tapAt(at(Stall.scallion.center));
      await tester.dragFrom(
        at(Stall.bowl.center),
        at(Stall.seat(0, 3).center) - at(Stall.bowl.center),
      );
      await wait(.2);

      expect(day.seats[0]!.receipt!.faults, isEmpty);
      expect(day.money, greaterThanOrEqualTo(10000));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('3장 불판: 누르면 올리고, 누르면 뒤집고, 끌면 그릇으로', (tester) async {
    final game = Campaign(startDay: 3, random: Random(1));
    await tester.pumpWidget(RamenApp(game: game));
    final area = tester.getRect(find.byKey(const Key('stall')));
    Offset at(Offset p) => area.topLeft + p * (area.width / Stall.width);
    Future<void> wait(double seconds) async {
      for (var i = 0; i < (seconds * 20).round(); i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
    }

    await tester.tapAt(at(Stall.titleMain.center));
    await tester.tapAt(at(Stall.chapter(game.startDay).center));
    await wait(.1);
    await tester.tapAt(at(Stall.grill.center));
    await wait(4);
    await tester.tapAt(at(Stall.grill.center));
    await wait(4);
    await tester.dragFrom(
      at(Stall.grill.center),
      at(Stall.bowl.center) - at(Stall.grill.center),
    );
    expect(game.day.bowl.chashu!.good, true);
    expect(game.day.grill, null);
    expect(tester.takeException(), isNull);
  });

  testWidgets('휴대폰을 세로로 들면 눕혀서 꽉 채우고, 손가락으로도 된다', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final game = Campaign(random: Random(1));
    await tester.pumpWidget(RamenApp(game: game));
    final stall = find.byKey(const Key('stall'));
    final area = tester.getRect(stall);
    expect(area.height, greaterThan(690));
    expect(area.width, lessThanOrEqualTo(390));
    final box = tester.renderObject<RenderBox>(stall);
    Offset at(Offset p) =>
        box.localToGlobal(p * (box.size.width / Stall.width));

    await tester.tapAt(at(Stall.titleMain.center));
    await tester.tapAt(at(Stall.chapter(1).center));
    await tester.pump(const Duration(milliseconds: 50));
    expect(game.stage, Stage.day);
    await tester.dragFrom(
      at(Stall.noodles(grill: false).center),
      at(Stall.potArea.center) - at(Stall.noodles(grill: false).center),
    );
    expect(game.day.pots[0], isNotNull);
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('집 모양 버튼을 누르면 묻고, 나가면 메인 화면이다', (tester) async {
    final game = Campaign(random: Random(1));
    await tester.pumpWidget(RamenApp(game: game));
    final area = tester.getRect(find.byKey(const Key('stall')));
    Offset at(Offset p) => area.topLeft + p * (area.width / Stall.width);
    Future<void> tap(Rect r) async {
      await tester.tapAt(at(r.center));
      await tester.pump(const Duration(milliseconds: 50));
    }

    await tap(Stall.titleMain);
    await tap(Stall.chapter(1));
    expect(game.stage, Stage.day);
    await tap(Stall.home);
    expect(game.leaving, true);
    await tap(Stall.stayButton);
    expect((game.leaving, game.stage), (false, Stage.day));
    await tap(Stall.home);
    await tap(Stall.leaveButton);
    expect(game.stage, Stage.title);
  });
}
