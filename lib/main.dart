import 'package:flutter/material.dart';

import 'game/balance.dart';
import 'game/ramen_day.dart';
import 'screens/stall_screen.dart';

/// 개발용 스위치. 예: flutter run --dart-define=POTS=2 --dart-define=SPEED=5
const _pots = int.fromEnvironment('POTS', defaultValue: 1);
const _speed = int.fromEnvironment('SPEED', defaultValue: 1);

void main() => runApp(
      RamenApp(
        day: RamenDay(balance: const Balance(pots: _pots)),
        speed: _speed.toDouble(),
      ),
    );

class RamenApp extends StatelessWidget {
  const RamenApp({super.key, required this.day, this.speed = 1});

  final RamenDay day;
  final double speed;

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: '한 그릇만 더',
        debugShowCheckedModeBanner: false,
        theme: ThemeData.dark(),
        home: StallScreen(day: day, speed: speed),
      );
}
