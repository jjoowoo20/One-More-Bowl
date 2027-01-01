import 'dart:ui' as ui;

import 'package:flutter/services.dart';

/// 그림 파일로 된 손님과 보스. 받은 그림을 고치지 않고 그대로 찍는다.
abstract final class Portraits {
  static const names = [
    'dreamer.png',
    'starlet.png',
    'prayer.png',
    'grumpy.png',
    'knight.png',
    'sleeper.png',
    'reader.png',
    'sunny.png',
    'guests.webp',
    'boss_dragon.png',
    'boss_angelcat.png',
    'boss_oni.png',
    'boss_cards.webp',
  ];

  static String _key(String file) => file.split('.').first;

  static final images = <String, ui.Image>{};
  static Future<void>? _loading;

  /// 처음 부를 때만 읽는다. 못 읽은 그림은 다음에 부를 때 다시 읽는다.
  static Future<void> load() =>
      _loading ??= _load().whenComplete(() => _loading = null);

  static Future<void> _load() async {
    for (final name in names) {
      if (images.containsKey(_key(name))) continue;
      try {
        final data = await rootBundle.load('assets/customers/$name');
        final codec = await ui.instantiateImageCodec(
          data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
        );
        images[_key(name)] = (await codec.getNextFrame()).image;
      } on Object {
        // 그림 한 장이 없어도 장사는 계속한다.
      }
    }
  }
}
