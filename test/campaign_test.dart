import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:ramen/game/balance.dart';
import 'package:ramen/game/campaign.dart';
import 'package:ramen/game/gear.dart';
import 'package:ramen/game/snack_day.dart';

class MemorySlot implements SaveSlot {
  String? data;
  @override
  Future<String?> read() async => data;
  @override
  Future<void> write(String d) async => data = d;
}

void finishDay(Campaign g, int earned) {
  g.day.money = earned;
  while (g.stage == Stage.day) {
    g.tick(.1);
  }
}

void main() {
  final first = Balance.quotas.first;

  test('할당은 날마다 오른다', () {
    for (var i = 1; i < Balance.quotas.length; i++) {
      expect(Balance.quotas[i], greaterThan(Balance.quotas[i - 1]));
    }
  });

  test('밤마다 셋만 나오고, 한 번에 한 단계씩만 올린다', () {
    final g = Campaign()..newGame();
    finishDay(g, first);
    expect(g.stage, Stage.night);
    expect(g.offers.toSet(), {Gear.pot, Gear.timer, Gear.lantern});
    g.money = 100000;
    g.buy(Gear.timer);
    g.buy(Gear.timer);
    g.buy(Gear.chair);
    expect(g.gear, {Gear.timer: 1});
    expect(g.money, 100000 - Gear.timer.costs.first);
    g.buy(Gear.pot);
    g.nextDay();
    expect((g.number, g.day.pots.length), (2, 2));
    expect(g.day.rules.cookSlack, greaterThan(Balance.cookSlack));
  });

  test('돈만 있으면 20장 안에 모든 장비를 끝까지 올릴 수 있다', () {
    final g = Campaign()..newGame();
    while (g.stage != Stage.ending) {
      finishDay(g, g.day.rules.quota);
      if (g.stage != Stage.night) break;
      // 막 풀린 장비는 그날 밤 반드시 나온다.
      for (final gear in Gear.values) {
        if (gear.unlock == g.number) expect(g.offers, contains(gear));
      }
      g.money = 1000000;
      [...g.offers].forEach(g.buy);
      g.nextDay();
    }
    expect(g.stage, Stage.ending);
    for (final gear in Gear.values) {
      expect(g.level(gear), gear.max, reason: gear.label);
    }
  });

  test('할당을 못 채우면 실패하고, 그 장부터 다시 할 수 있다', () {
    final g = Campaign(startDay: 3)
      ..newGame()
      ..money = 20000;
    finishDay(g, Balance.quotas[2] - 1);
    expect((g.stage, g.money), (Stage.failed, 20000));
    g.retry();
    expect((g.stage, g.number, g.day.money, g.day.time), (Stage.day, 3, 0, 0));
    expect(g.money, 20000);
  });

  test('할당을 채우는 순간 문을 닫고 남은 시간만큼 더 받는다', () {
    final g = Campaign()..newGame();
    while (g.day.time < 50) {
      g.tick(.1);
    }
    g.day.money = first;
    g.tick(.1);
    expect(g.day.finished, true);
    final left = Balance.dayLength - g.day.time;
    expect(g.day.timeBonus, closeTo(left * Balance.earlyPerSecond, 100));
    final time = g.day.time;
    for (var i = 0; i < 30; i++) {
      g.tick(.1);
    }
    expect((g.stage, g.day.time), (Stage.night, time));
  });

  test('20장을 채우면 이긴다', () {
    final g = Campaign(startDay: 20)..newGame();
    finishDay(g, Balance.quotas.last + 30000);
    expect(
      (g.stage, g.money, g.canResume),
      (Stage.ending, 30000 + g.day.timeBonus, false),
    );
  });

  test('껐다 켜도 밤과 상점, 기록이 이어진다', () async {
    final slot = MemorySlot();
    final g = Campaign(slot: slot, random: Random(1))..newGame();
    finishDay(g, first);
    g.money = 50000;
    g.buy(Gear.pot);
    g.toTitle();
    g.openChallenge();
    g.startFight(Food.takoyaki);
    g.fight!.hp = 0;
    while (g.stage == Stage.challenge) {
      g.tick(.1);
    }
    expect((g.stage, g.nextLevel(Food.takoyaki)), (Stage.challengeOver, 2));

    final again = Campaign(slot: slot);
    await again.load();
    expect(again.cleared, {Food.takoyaki: 1});
    expect(again.canResume, true);
    again.resume();
    expect((again.stage, again.number), (Stage.night, 1));
    expect(again.money, 50000 - Gear.pot.costs.first);
    expect(again.gear, {Gear.pot: 1});
    expect(again.bought, {Gear.pot});
    expect(again.offers, g.offers);
  });

  test('도전 모드를 하고 와도 스토리는 그대로다', () {
    final g = Campaign()..newGame();
    finishDay(g, first);
    g
      ..nextDay()
      ..toTitle()
      ..openChallenge()
      ..startFight(Food.friedRice)
      ..toTitle();
    expect((g.number, g.canResume, g.day.rules.number), (2, true, 2));
    g.resume();
    expect((g.stage, g.day.money), (Stage.day, 0));
  });

  test('하다가 메인으로 나갈 수 있다. 묻는 동안 시간은 멈춘다', () async {
    final slot = MemorySlot();
    final g = Campaign(slot: slot)..newGame();
    finishDay(g, first);
    g.nextDay();
    for (var i = 0; i < 50; i++) {
      g.tick(.1);
    }
    final time = g.day.time;
    g.askLeave();
    g.tick(5);
    expect((g.leaving, g.day.time), (true, time));
    g.stay();
    g.tick(.1);
    expect(g.day.time, greaterThan(time));
    g
      ..askLeave()
      ..toTitle();
    expect((g.stage, g.leaving, g.canResume), (Stage.title, false, true));
    g.resume();
    expect((g.stage, g.number, g.day.time), (Stage.day, 2, 0));

    // 새로 시작했다 그만두면 전에 저장한 챕터로 돌아간다.
    g
      ..newGame()
      ..toTitle();
    await pumpEventQueue();
    expect((g.canResume, g.number), (true, 2));
  });

  test('저장이 깨져 있으면 처음부터', () async {
    final g = Campaign(
      slot: MemorySlot()..data = '{"best":{},"story":{"number":3}}',
    );
    await g.load();
    expect((g.canResume, g.number, g.gear.length), (false, 1, 0));
  });

  test('깬 챕터는 다시 고를 수 있고, 잠긴 챕터는 못 고른다', () async {
    final slot = MemorySlot();
    final g = Campaign(slot: slot, random: Random(1))..newGame();
    finishDay(g, first);
    g.money = 50000;
    g.buy(Gear.pot);
    g.nextDay();
    final money = g.money;
    finishDay(g, Balance.quotas[1]);
    g.nextDay();
    expect((g.best, g.current), (3, 3));

    g.toTitle();
    g.openChapters();
    g.startChapter(4);
    expect(g.stage, Stage.chapters);

    // 2챕터는 그때 가졌던 돈과 장비로 다시 시작한다.
    g.startChapter(2);
    expect((g.stage, g.number, g.money), (Stage.day, 2, money));
    expect(g.gear, {Gear.pot: 1});

    // 그만두면 하던 곳은 그대로다.
    g.toTitle();
    await pumpEventQueue();
    expect((g.best, g.current), (3, 3));
    g.startChapter(3);
    expect((g.stage, g.number), (Stage.day, 3));

    final again = Campaign(slot: slot);
    await again.load();
    expect((again.best, again.current), (3, 3));
    again.startChapter(1);
    expect((again.number, again.money, again.gear.length), (1, 0, 0));
  });

  test('챕터 기록이 없던 옛 저장도 이어진다', () async {
    final g = Campaign(
      slot: MemorySlot()
        ..data =
            '{"bosses":{},"story":{"number":7,"money":500,"night":false,'
            '"gear":{"pot":2},"offers":[],"bought":[]}}',
    );
    await g.load();
    expect((g.best, g.current, g.unlocked(8)), (7, 7, false));
    g.startChapter(1);
    expect((g.number, g.money, g.gear.length), (1, 0, 0));
  });
}
