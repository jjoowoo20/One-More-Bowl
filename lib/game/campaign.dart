import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';

import 'balance.dart';
import 'ramen_day.dart';

enum Gear {
  pot('솥 추가', '면을 두 군데서 삶는다', Balance.potCost),
  warmBowl('보온 그릇', '면이 늦게 분다 (3일차부터)', Balance.warmBowlCost),
  chair('의자 추가', '자리가 늘고 손님이 자주 온다', Balance.chairCost);

  const Gear(this.label, this.effect, this.cost);
  final String label, effect;
  final int cost;
}

enum Stage { title, day, night, ending }

/// 저장하는 곳. 시험할 때는 쓰지 않는다.
abstract interface class SaveSlot {
  Future<String?> read();
  Future<void> write(String data);
}

/// 7일 동안의 돈과 빚, 장비. 하루가 끝날 때마다 저장한다.
class Campaign {
  Campaign({
    this.slot,
    this.startDay = 1,
    this.startingPots = 1,
    Random? random,
  }) : _random = random ?? Random() {
    _clear();
  }

  final SaveSlot? slot;
  final int startDay, startingPots;
  final Random _random;

  Stage stage = Stage.title;
  late int number, money, debt;
  final Set<Gear> gear = {};
  late RamenDay day;

  bool canResume = false;
  bool _night = false;

  void _clear() {
    number = startDay;
    money = 0;
    debt = Balance.debt;
    gear.clear();
    _night = false;
    day = _makeDay();
  }

  RamenDay _makeDay() => RamenDay(
        rules: DayRules(
          number: number,
          pots: max(startingPots, gear.contains(Gear.pot) ? 2 : 1),
          chair: gear.contains(Gear.chair),
          warmBowl: gear.contains(Gear.warmBowl),
        ),
        random: _random,
      );

  Future<void> load() async {
    try {
      final data = await slot?.read();
      if (data == null || data.isEmpty) return;
      final m = jsonDecode(data) as Map<String, dynamic>;
      final names = (m['gear'] as List).cast<String>();
      number = (m['number'] as int).clamp(1, Balance.lastDay);
      money = m['money'] as int;
      debt = m['debt'] as int;
      _night = m['night'] as bool;
      gear.addAll(Gear.values.where((g) => names.contains(g.name)));
      day = _makeDay();
      canResume = true;
    } catch (e) {
      debugPrint('저장을 읽지 못해 처음부터 시작합니다: $e');
      _clear();
    }
  }

  Future<void> _write(String data) async {
    try {
      await slot?.write(data);
    } catch (e) {
      debugPrint('저장하지 못했습니다: $e');
    }
  }

  void _save() => _write(jsonEncode({
        'number': number,
        'money': money,
        'debt': debt,
        'night': _night,
        'gear': [for (final g in gear) g.name],
      }));

  /// 이전 저장은 첫날을 마칠 때까지 남아 있다.
  void newGame() {
    _clear();
    stage = Stage.day;
  }

  void resume() => stage = _night ? Stage.night : Stage.day;

  void tick(double dt) {
    if (stage != Stage.day) return;
    day.tick(dt);
    if (day.phase != Phase.over) return;
    money += day.money;
    if (number >= Balance.lastDay) {
      pay();
      _end();
    } else {
      _night = true;
      stage = Stage.night;
      _save();
    }
  }

  bool canBuy(Gear g) =>
      !gear.contains(g) &&
      money >= g.cost &&
      !(g == Gear.pot && startingPots > 1);

  void buy(Gear g) {
    if (!canBuy(g)) return;
    money -= g.cost;
    gear.add(g);
    _save();
  }

  /// 가진 돈을 모두 빚 갚는 데 쓴다.
  void pay() {
    final amount = min(money, debt);
    money -= amount;
    debt -= amount;
    if (debt == 0) {
      _end();
    } else if (amount > 0) {
      _save();
    }
  }

  void nextDay() {
    number++;
    _night = false;
    day = _makeDay();
    stage = Stage.day;
    _save();
  }

  void _end() {
    stage = Stage.ending;
    canResume = false;
    _write('');
  }

  void toTitle() {
    _clear();
    stage = Stage.title;
  }
}
