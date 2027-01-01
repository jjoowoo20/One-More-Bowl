import 'package:flutter_test/flutter_test.dart';
import 'package:ramen/game/balance.dart';
import 'package:ramen/game/campaign.dart';
import 'package:ramen/game/ramen_day.dart';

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

  test('할당은 날마다 오르고 7일치가 있다', () {
    expect(Balance.quotas.length, Balance.lastDay);
    for (var i = 1; i < Balance.quotas.length; i++) {
      expect(Balance.quotas[i], greaterThan(Balance.quotas[i - 1]));
    }
  });

  test('할당을 내고 남은 돈으로 장비를 사면 다음 날 적용된다', () {
    final g = Campaign()..newGame();
    finishDay(g, first + 50000);
    final bonus = g.day.timeBonus;
    expect((g.stage, g.money), (Stage.night, 50000 + bonus));
    g.money = 50000;
    g.buy(Gear.pot);
    g.buy(Gear.pot);
    g.buy(Gear.chair);
    expect((g.money, g.gear.join()), (50000 - Balance.potCost, 'Gear.pot'));
    g.nextDay();
    expect((g.number, g.day.pots.length, g.day.seats.length), (2, 2, 3));
  });

  test('할당을 못 채우면 실패하고, 그날부터 다시 할 수 있다', () {
    final g = Campaign(startDay: 3)
      ..newGame()
      ..money = 20000;
    finishDay(g, Balance.quotas[2] - 1);
    expect((g.stage, g.money), (Stage.failed, 20000));
    g.retry();
    expect((g.stage, g.number, g.day.money, g.day.time), (Stage.day, 3, 0, 0));
    expect(g.money, 20000);
    finishDay(g, Balance.quotas[2]);
    expect(g.stage, Stage.night);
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
    expect(g.stage, Stage.day);
    final time = g.day.time;
    for (var i = 0; i < 30; i++) {
      g.tick(.1);
    }
    expect((g.stage, g.day.time), (Stage.night, time));
  });

  test('마지막 날까지 채우면 이긴다', () {
    final g = Campaign(startDay: 7)..newGame();
    finishDay(g, Balance.quotas.last + 30000);
    expect(
      (g.stage, g.money, g.canResume),
      (Stage.ending, 30000 + g.day.timeBonus, false),
    );
  });

  test('의자를 사면 자리가 넷이고 손님이 더 온다', () {
    final g = Campaign()
      ..newGame()
      ..money = Balance.chairCost
      ..buy(Gear.chair)
      ..nextDay();
    expect(g.day.seats.length, 4);
    finishDay(g, 0);
    // 11.5초마다 11명, 거기에 진상 한 명과 단체 세 명.
    expect(g.day.lost, 15);
  });

  test('껐다 켜도 밤부터 이어진다', () async {
    final slot = MemorySlot();
    final g = Campaign(slot: slot)..newGame();
    finishDay(g, first + 50000);
    g.money = 50000;
    g.buy(Gear.warmBowl);
    final again = Campaign(slot: slot);
    await again.load();
    expect(again.canResume, true);
    again.resume();
    expect(
      (again.stage, again.number, again.money, again.gear.join()),
      (Stage.night, 1, 50000 - Balance.warmBowlCost, 'Gear.warmBowl'),
    );
  });

  test('저장이 깨져 있으면 처음부터', () async {
    final g = Campaign(
      slot: MemorySlot()..data = '{"number":3,"gear":["pot"]}',
    );
    await g.load();
    expect((g.canResume, g.number, g.gear.length), (false, 1, 0));
    expect(g.day.phase, Phase.open);
  });
}
