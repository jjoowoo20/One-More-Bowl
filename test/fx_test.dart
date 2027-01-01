import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:ramen/art/fx.dart';
import 'package:ramen/game/campaign.dart';
import 'package:ramen/game/sound.dart';

class Recorder extends StallSound {
  final List<String> heard = [];
  @override
  void play(String name) => heard.add(name);
}

void main() {
  late Recorder sound;
  late Fx fx;
  late Campaign game;

  void run(double seconds) {
    for (var i = 0; i < (seconds * 50).round(); i++) {
      game.tick(.02);
      fx.tick(.02, game);
    }
  }

  setUp(() {
    sound = Recorder();
    fx = Fx(sound);
    game = Campaign(random: Random(1))..newGame();
    run(.1);
    sound.heard.clear();
  });

  test('파를 뿌리면 소리가 한 번 나고, 차례로 내려앉고, 그릇은 살짝만 눌린다', () {
    game.day.addScallion();
    run(.1);
    expect((fx.leeksLanded, sound.heard.join()), (0, 'leek'));
    for (var i = 0; i < 60; i++) {
      run(.02);
      expect(fx.squash, inInclusiveRange(.85, 1.15));
    }
    game.day.addScallion();
    run(.1);
    expect(fx.leeksLanded, 8);
    expect(sound.heard.where((s) => s == 'leek').length, 1);
  });

  test('건졌다 도로 넣은 면은 퐁당 소리가 다시 나지 않는다', () {
    game.day.addNoodles(0);
    run(.1);
    game.day.lift(0, 100);
    run(.1);
    game.day.putBack();
    run(.1);
    expect(sound.heard.where((s) => s == 'plop').length, 1);
  });
}
