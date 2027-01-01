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
  bool slip() => random.nextDouble() < s.slip;

  while (day.phase == Phase.open) {
    day.tick(dt);
    final runner = day.runner;
    if (runner != null && runner.k > .5) {
      if (random.nextDouble() < s.catches) day.catchRunner();
      day.runner = null;
    }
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
          ..soup = slip() && rules.miso ? Soup.mixed : o.soup
          ..broth = slip() ? 1 : o.soup.line;
        busy = o.soup.line / Balance.pourPerSecond + .5 * s.slow;
      } else if (step == 1) {
        b
          ..scallion = slip() ? !o.scallion : o.scallion
          ..egg = o.egg
          ..chashu = o.chashu
              ? (Chashu()..sides.setAll(0, [4, slip() ? 1 : 4]))
              : null;
        busy =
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
      final late = slip() ? 1.6 : random.nextDouble() * .7 * (s.slow - .6);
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
  const runs = 150;
  String man(num v) => (v / 10000).toStringAsFixed(1);
  for (final skill in skills) {
    for (final plan in plans.entries) {
      final days = List.filled(Balance.lastDay, 0);
      final totals = <int>[];
      var lost = 0, served = 0;
      for (var run = 0; run < runs; run++) {
        final random = Random(run);
        var wallet = 0;
        final want = [...plan.value], have = <String>{};
        for (var n = 1; n <= Balance.lastDay; n++) {
          final day = playDay(
            DayRules(
              number: n,
              pots: have.contains('pot') ? 2 : 1,
              chair: have.contains('chair'),
              warmBowl: have.contains('warm'),
            ),
            skill,
            random,
          );
          days[n - 1] += day.money;
          lost += day.lost;
          served += day.served;
          wallet += day.money;
          while (n < Balance.lastDay &&
              want.isNotEmpty &&
              wallet >= costs[want.first]!) {
            wallet -= costs[want.first]!;
            have.add(want.removeAt(0));
          }
        }
        totals.add(wallet);
      }
      totals.sort();
      final wins = totals.where((t) => t >= Balance.debt).length;
      // ignore: avoid_print
      print(
        '${skill.name} ${plan.key.padRight(8)} '
        '날마다 ${[for (final d in days) man(d / runs)].join(' ')} | 갚을 돈 '
        '${man(totals[runs ~/ 10])}~${man(totals[runs ~/ 2])}~'
        '${man(totals[runs * 9 ~/ 10])}만 | 대접 ${served ~/ runs} '
        '놓침 ${lost ~/ runs} | 빚 ${man(Balance.debt)}만 성공 '
        '${wins * 100 ~/ runs}%',
      );
    }
  }
}
