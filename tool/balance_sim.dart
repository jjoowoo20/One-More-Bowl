// 모의 플레이어로 7일을 여러 번 살아 보고 얼마나 버는지 잰다.
// 실행: dart run tool/balance_sim.dart
import 'dart:math';

import 'package:ramen/game/balance.dart';
import 'package:ramen/game/ramen_day.dart';

/// [slow] 손이 느린 정도(1이 능숙), [slip] 한 단계마다 실수할 확률.
class Skill {
  const Skill(this.name, this.slow, this.slip, this.catches);
  final String name;
  final double slow, slip, catches;
}

const skills = [
  Skill('초보', 1.9, .16, .4),
  Skill('보통', 1.4, .08, .7),
  Skill('고수', 1.0, .03, .95),
];

RamenDay playDay(DayRules rules, Skill s, Random random) {
  final day = RamenDay(rules: rules, random: random);
  const dt = .05;
  Customer? target;
  var busy = 0.0;
  var step = 0;
  final cooking = <int, (Customer, double)>{};
  Customer? inBowl;
  final asked = Expando<bool>();
  bool slip() => random.nextDouble() < s.slip;

  while (day.phase == Phase.open) {
    day.tick(dt);
    final runner = day.runner;
    if (runner != null && runner.k > .5) {
      if (random.nextDouble() < s.catches) day.catchRunner();
      day.runner = null;
    }
    for (var i = 0; i < day.seats.length; i++) {
      final c = day.seats[i];
      if (c == null || asked[c] == true) continue;
      final soon =
          c.plan != null && c.threat < .6 || c.ask != null && c.askLeft < 3;
      if (!soon) continue;
      if (random.nextDouble() < s.catches) {
        day.talk(i);
        busy += .5;
      } else if (c.ask != null) {
        asked[c] = true;
      }
    }
    if (day.gauge >= Balance.feverNeed &&
        day.seats.whereType<Customer>().length > 1) {
      day.startFever();
    }
    if (s.slow < 1.6 && day.line.isEmpty && day.seats.contains(null)) {
      day.callIn();
    }
    day.notes.clear();
    busy -= dt;
    if (busy > 0) continue;
    final waiting =
        day.seats.whereType<Customer>().where((c) => c.receipt == null).toList()
          ..sort(
            (a, b) => (a.patience - a.waited).compareTo(b.patience - b.waited),
          );
    cooking.removeWhere((pot, job) {
      if (waiting.contains(job.$1)) return false;
      day.pots[pot] = null;
      return true;
    });

    if (inBowl != null) {
      if (!waiting.contains(inBowl)) {
        day.tossBowl();
        inBowl = null;
        busy = .8 * s.slow;
        continue;
      }
      final o = inBowl.order, b = day.bowl;
      if (step == 0) {
        b
          ..soup = slip() ? Soup.mixed : o.soup
          ..broth = slip() ? 1 : o.soup.line;
        busy =
            day.ladleBlocked +
            (o.soup == Soup.tonkotsu ? 0 : .5 * s.slow) +
            o.soup.line / Balance.pourPerSecond +
            .5 * s.slow;
      } else if (step == 1) {
        b
          ..scallion = slip() ? !o.scallion : o.scallion
          ..egg = o.egg
          ..chashu = o.chashu
              ? (Chashu()..sides.setAll(0, [4, slip() ? 1 : 4]))
              : null;
        busy =
            (o.scallion ? day.leekBlocked : 0) +
            ((o.scallion ? .5 : 0) + (o.egg ? .5 : 0) + (o.chashu ? 2.6 : 0)) *
                s.slow;
      } else {
        final seat = day.seats.indexOf(inBowl);
        day.serve(seat);
        inBowl = null;
        busy = .8 * s.slow;
      }
      step++;
      continue;
    }

    var acted = false;
    for (final pot in cooking.keys.toList()) {
      final (c, at) = cooking[pot]!;
      if (day.pots[pot]!.cooked < at) continue;
      day.bowl = Bowl()
        ..cooked = day.pots[pot]!.cooked
        ..portions = c.order.portions
        ..drained = !slip();
      day.pots[pot] = null;
      cooking.remove(pot);
      inBowl = c;
      step = 0;
      busy = 2.0 * s.slow;
      acted = true;
      break;
    }
    if (acted) continue;
    for (var pot = 0; pot < day.pots.length; pot++) {
      if (day.pots[pot] != null) continue;
      target = waiting
          .where((c) => !cooking.values.any((j) => j.$1 == c))
          .firstOrNull;
      if (target == null) break;
      day.pots[pot] = Noodles(0, target.order.portions);
      final late = slip() ? 1.2 : random.nextDouble() * .42 * (s.slow - .6);
      cooking[pot] = (target, target.order.firmness.seconds + late);
      busy = .8 * s.slow * target.order.portions;
      break;
    }
  }
  return day;
}

const plans = {
  '안 삼': <String>[],
  '솥만': ['pot'],
  '솥+의자': ['pot', 'chair'],
  '솥+보온+의자': ['pot', 'warm', 'chair'],
};
const costs = {
  'pot': Balance.potCost,
  'warm': Balance.warmBowlCost,
  'chair': Balance.chairCost,
};

void main() {
  const runs = 200;
  String man(num v) => (v / 10000).toStringAsFixed(1);
  for (final skill in skills) {
    for (final plan in plans.entries) {
      final days = [for (var n = 0; n < Balance.lastDay; n++) <int>[]];
      final wallets = List.filled(Balance.lastDay, 0);
      for (var run = 0; run < runs; run++) {
        final random = Random(run);
        var wallet = 0;
        final want = [...plan.value], have = <String>{};
        for (var n = 1; n <= Balance.lastDay; n++) {
          final rules = DayRules(
            number: n,
            stopAtQuota: true,
            pots: have.contains('pot') ? 2 : 1,
            chair: have.contains('chair'),
            warmBowl: have.contains('warm'),
          );
          final money = playDay(rules, skill, random).money;
          days[n - 1].add(money);
          // 실패한 날은 겨우 채울 때까지 다시 했다고 친다.
          wallet += max(0, money - rules.quota);
          while (want.isNotEmpty && wallet >= costs[want.first]!) {
            wallet -= costs[want.first]!;
            have.add(want.removeAt(0));
          }
          wallets[n - 1] += wallet;
        }
      }
      final cells = [
        for (var n = 0; n < Balance.lastDay; n++)
          () {
            final d = days[n]..sort();
            final ok = d.where((m) => m >= Balance.quotas[n]).length;
            return '${man(d[runs ~/ 2])}(${ok * 100 ~/ runs}%)';
          }(),
      ];
      // ignore: avoid_print
      print(
        '${skill.name} ${plan.key.padRight(8)} 가운데 수입+보너스(할당 성공률) '
        '${cells.join(' ')} | 지갑 '
        '${[for (final w in wallets) man(w / runs)].join(' ')}',
      );
    }
  }
}
