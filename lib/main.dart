import 'package:flutter/material.dart';

import 'game/campaign.dart';
import 'game/prefs_slot.dart';
import 'game/sound.dart';
import 'screens/stall_screen.dart';

/// 개발용 스위치. 예: flutter run --dart-define=DAY=2 --dart-define=SPEED=5
/// 하나라도 쓰면 저장하지 않는다.
const _pots = int.fromEnvironment('POTS', defaultValue: 1);
const _speed = int.fromEnvironment('SPEED', defaultValue: 1);
const _day = int.fromEnvironment('DAY', defaultValue: 1);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  const testing = _pots != 1 || _speed != 1 || _day != 1;
  final game = Campaign(
    slot: testing ? null : PrefsSlot(),
    startDay: _day,
    startingPots: _pots,
  );
  await game.load();
  runApp(RamenApp(game: game, speed: _speed.toDouble(), sound: SpeakerSound()));
}

class RamenApp extends StatelessWidget {
  const RamenApp({super.key, required this.game, this.speed = 1, this.sound});

  final Campaign game;
  final double speed;
  final StallSound? sound;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Soul & Spice',
    debugShowCheckedModeBanner: false,
    theme: ThemeData.dark(),
    home: StallScreen(game: game, speed: speed, sound: sound),
  );
}
