import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';

import 'balance.dart';
import 'gear.dart';
import 'ramen_day.dart';
import 'snack_day.dart';

enum Stage {
  title,
  day,
  night,
  failed,
  ending,
  challengeMenu,
  challenge,
  challengeOver,
}

/// 저장하는 곳. 시험할 때는 쓰지 않는다.
abstract interface class SaveSlot {
  Future<String?> read();
  Future<void> write(String data);
}

/// 스토리 20챕터의 돈과 장비, 그리고 보스전 기록.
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
  late int number, money;

  /// 장비마다 올린 단계.
  final Map<Gear, int> gear = {};

  /// 오늘 밤 상점에 나온 것과 이미 산 것.
  List<Gear> offers = [];
  final Set<Gear> bought = {};
  late RamenDay day;

  /// 지금 하는 보스전과, 요리마다 이긴 가장 높은 레벨.
  BossFight? fight;
  final Map<Food, int> cleared = {};

  bool canResume = false;
  bool _night = false;

  void _clear() {
    number = startDay;
    money = 0;
    gear.clear();
    offers = [];
    bought.clear();
    _night = false;
    day = _makeDay();
  }

  RamenDay _makeDay() => RamenDay(
    rules: DayRules(
      number: number,
      stopAtQuota: true,
      pots: startingPots,
      gear: Map.of(gear),
    ),
    random: _random,
  );

  Future<void> load() async {
    try {
      final data = await slot?.read();
      if (data == null || data.isEmpty) return;
      final m = jsonDecode(data) as Map<String, dynamic>;
      for (final MapEntry(:key, :value)
          in ((m['bosses'] as Map?) ?? const {}).entries) {
        final food = Food.values.asNameMap()[key];
        if (food != null) cleared[food] = value as int;
      }
      final story = m['story'] as Map<String, dynamic>?;
      if (story == null) return;
      final names = Gear.values.asNameMap();
      List<Gear> gears(String key) => [
        for (final name in story[key] as List) ?names[name],
      ];
      number = (story['number'] as int).clamp(1, Balance.lastDay);
      money = story['money'] as int;
      _night = story['night'] as bool;
      for (final MapEntry(:key, :value) in (story['gear'] as Map).entries) {
        final g = names[key];
        if (g != null) gear[g] = (value as int).clamp(0, g.max);
      }
      offers = gears('offers');
      bought.addAll(gears('bought'));
      day = _makeDay();
      canResume = true;
    } catch (e) {
      debugPrint('저장을 읽지 못해 처음부터 시작합니다: $e');
      _clear();
    }
  }

  Future<void> _write({required bool story}) async {
    final data = jsonEncode({
      'bosses': {for (final e in cleared.entries) e.key.name: e.value},
      'story': story
          ? {
              'number': number,
              'money': money,
              'night': _night,
              'gear': {for (final e in gear.entries) e.key.name: e.value},
              'offers': [for (final g in offers) g.name],
              'bought': [for (final g in bought) g.name],
            }
          : null,
    });
    try {
      await slot?.write(data);
    } catch (e) {
      debugPrint('저장하지 못했습니다: $e');
    }
  }

  void _save() {
    _fresh = false;
    canResume = true;
    _write(story: true);
  }

  /// 이전 저장은 첫 챕터를 마칠 때까지 남아 있다.
  void newGame() {
    _clear();
    _fresh = true;
    stage = Stage.day;
  }

  void resume() => stage = _night ? Stage.night : Stage.day;

  // ---- 메인으로 나가기

  /// 나갈지 묻는 중. 그동안 시간은 멈춘다.
  bool leaving = false;

  /// 새로 시작하고 아직 한 번도 저장하지 않았는지.
  bool _fresh = false;

  bool get canLeave => switch (stage) {
    Stage.day || Stage.challenge || Stage.night || Stage.failed => true,
    _ => false,
  };

  /// 하던 것이 사라지는 때만 물어보고, 아니면 바로 나간다.
  void askLeave() {
    if (!canLeave) return;
    if (stage == Stage.day || stage == Stage.challenge) {
      leaving = true;
    } else {
      toTitle();
    }
  }

  void stay() => leaving = false;

  void tick(double dt) {
    if (leaving) return;
    if (stage == Stage.challenge) return _tickFight(dt);
    if (stage != Stage.day) return;
    day.tick(dt);
    if (day.phase != Phase.over) return;
    if (!day.reached) {
      stage = Stage.failed;
      return;
    }
    money += day.money - day.rules.quota;
    if (number >= Balance.lastDay) {
      stage = Stage.ending;
      _fresh = false;
      canResume = false;
      _write(story: false);
    } else {
      _night = true;
      offers = _pickOffers();
      bought.clear();
      stage = Stage.night;
      _save();
    }
  }

  int level(Gear g) => gear[g] ?? 0;
  int cost(Gear g) => level(g) < g.max ? g.costs[level(g)] : 0;

  /// 막 풀린 것을 앞세우고, 낮은 단계부터 골고루 세 가지만 내놓는다.
  List<Gear> _pickOffers() {
    final open = [
      for (final g in Gear.values)
        if (g.unlock <= number && level(g) < g.max) g,
    ];
    int rank(Gear g) =>
        (g.unlock == number ? 0 : 1000) +
        level(g) * 100 +
        (g.index + number * 3) % Gear.values.length;
    open.sort((a, b) => rank(a).compareTo(rank(b)));
    return open.take(3).toList();
  }

  /// 한 밤에 한 장비를 한 단계만 올릴 수 있다.
  bool canBuy(Gear g) =>
      offers.contains(g) &&
      !bought.contains(g) &&
      level(g) < g.max &&
      money >= cost(g);

  void buy(Gear g) {
    if (!canBuy(g)) return;
    money -= cost(g);
    gear[g] = level(g) + 1;
    bought.add(g);
    _save();
  }

  void nextDay() {
    number++;
    _night = false;
    day = _makeDay();
    stage = Stage.day;
    _save();
  }

  /// 실패한 날을 처음부터 다시 한다. 가진 돈과 장비는 그대로다.
  void retry() {
    day = _makeDay();
    stage = Stage.day;
  }

  void toTitle() {
    leaving = false;
    fight = null;
    stage = Stage.title;
    if (_fresh || !canResume) {
      // 새로 하다 그만두면 전에 저장해 둔 것으로 돌아간다.
      _fresh = false;
      canResume = false;
      _clear();
      load();
    } else {
      day = _makeDay();
    }
  }

  // ---- 도전 모드

  void openChallenge() {
    fight = null;
    // 배경으로 쓸 조용한 가게.
    day = RamenDay(rules: const DayRules(surprises: false), random: _random)
      ..catRest = double.infinity;
    stage = Stage.challengeMenu;
  }

  /// 이긴 레벨 다음부터 싸운다.
  int nextLevel(Food food) => (cleared[food] ?? 0) + 1;

  void startFight(Food food) {
    fight = BossFight(food, level: nextLevel(food), random: _random);
    stage = Stage.challenge;
  }

  void _tickFight(double dt) {
    final f = fight!;
    f.tick(dt);
    if (!f.over) return;
    if (f.won) {
      cleared[f.food] = max(cleared[f.food] ?? 0, f.level);
      _write(story: canResume);
    }
    stage = Stage.challengeOver;
  }
}
