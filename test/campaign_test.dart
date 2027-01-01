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
  test('장비를 사면 돈이 줄고 다음 날 적용된다', () {
    final g = Campaign()..newGame();
    finishDay(g, 100000);
    expect((g.stage, g.money, g.debt), (Stage.night, 100000, Balance.debt));
    g.buy(Gear.pot);
    g.buy(Gear.pot);
    g.buy(Gear.chair);
    expect((g.money, g.gear.join()), (40000, 'Gear.pot'));
    g.pay();
    expect((g.money, g.debt), (0, Balance.debt - 40000));
    g.nextDay();
    expect((g.number, g.day.pots.length, g.day.seats.length), (2, 2, 3));
    expect(g.day.rules.chashu, true);
  });

  test('의자를 사면 자리가 넷이고 손님이 더 온다', () {
    final g = Campaign()
      ..newGame()
      ..money = 80000
      ..buy(Gear.chair)
      ..nextDay();
    expect(g.day.seats.length, 4);
    finishDay(g, 0);
    // 13.5초마다 14명, 거기에 진상 한 명과 단체 세 명.
    expect(g.day.lost, 18);
  });

  test('빚을 다 갚으면 바로 끝난다', () {
    final g = Campaign()..newGame();
    finishDay(g, Balance.debt + 10000);
    g.pay();
    expect((g.stage, g.debt, g.money), (Stage.ending, 0, 10000));
  });

  test('7일째에는 남은 돈으로 갚고, 모자라면 진다', () {
    final g = Campaign(startDay: 7)..newGame();
    finishDay(g, 100000);
    expect((g.stage, g.debt), (Stage.ending, Balance.debt - 100000));
    g.toTitle();
    expect((g.stage, g.canResume), (Stage.title, false));
  });

  test('껐다 켜도 밤부터 이어진다', () async {
    final slot = MemorySlot();
    final g = Campaign(slot: slot)..newGame();
    finishDay(g, 100000);
    g.buy(Gear.warmBowl);
    final again = Campaign(slot: slot);
    await again.load();
    expect(again.canResume, true);
    again.resume();
    expect(
      (again.stage, again.number, again.money, again.gear.join()),
      (Stage.night, 1, 60000, 'Gear.warmBowl'),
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
