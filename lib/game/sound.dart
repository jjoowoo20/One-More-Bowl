import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'voice.dart';

/// 가게의 소리. 테스트에서는 이 조용한 기본형을 그대로 쓴다.
class StallSound {
  bool muted = false;

  void play(String name) {}

  /// 이랏샤이마세!
  void welcome() {}

  /// 계속 도는 소리(music, rain, pour)를 켜고 끈다. 매 프레임 불러도 된다.
  void loop(String name, bool on) {}

  /// 도는 소리를 모두 멈춘다. 다음 [loop]에서 다시 켜진다.
  void hush() {}
}

class SpeakerSound extends StallSound {
  final _voices = List.generate(6, (_) => AudioPlayer());
  final _loops = <String, AudioPlayer>{};
  final _on = <String>{};
  int _next = 0;

  /// 직접 녹음한 파일. 있으면 브라우저 목소리 대신 이걸 쓴다.
  static const _dubs = ['irasshai.wav', 'irasshai.mp3', 'irasshai.m4a'];
  late final Future<String?> _dub = _findDub();
  DateTime _welcomed = DateTime(0);

  static Future<String?> _findDub() async {
    final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
    final all = manifest.listAssets();
    return _dubs
        .where((name) => all.contains('assets/sounds/$name'))
        .firstOrNull;
  }

  @override
  void welcome() {
    final now = DateTime.now();
    if (muted || now.difference(_welcomed).inMilliseconds < 2500) return;
    _welcomed = now;
    _dub
        .then<void>((name) async {
          if (name == null) {
            sayWelcome();
            return;
          }
          final voice = _voices[_next++ % _voices.length];
          await voice.stop();
          await voice.play(AssetSource('sounds/$name'));
        })
        .catchError(_shrug);
  }

  static const _volume = {'music': .38, 'rain': .5};

  /// 소리가 안 나도 장사는 계속돼야 한다.
  static void _shrug(Object e) => debugPrint('소리를 내지 못했습니다: $e');

  @override
  void play(String name) {
    if (muted) return;
    final voice = _voices[_next++ % _voices.length];
    voice
        .stop()
        .then((_) => voice.play(AssetSource('sounds/$name.wav')))
        .catchError(_shrug);
  }

  @override
  void loop(String name, bool on) {
    final want = on && !muted;
    if (want == _on.contains(name)) return;
    final player = _loops[name] ??= AudioPlayer();
    if (!want) {
      _on.remove(name);
      player.stop().catchError(_shrug);
      return;
    }
    _on.add(name);
    player
        .setReleaseMode(ReleaseMode.loop)
        .then(
          (_) => player.play(
            AssetSource('sounds/$name.wav'),
            volume: _volume[name] ?? 1,
          ),
        )
        // 켜지는 사이에 꺼졌으면 바로 멈춘다.
        .then((_) => _on.contains(name) ? null : player.stop())
        .catchError(_shrug);
  }

  @override
  void hush() {
    for (final name in [..._on]) {
      loop(name, false);
    }
  }
}
