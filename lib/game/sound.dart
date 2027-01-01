import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

/// 가게의 소리. 테스트에서는 이 조용한 기본형을 그대로 쓴다.
class StallSound {
  bool muted = false;

  void play(String name) {}

  /// 육수 붓는 소리. 같은 값으로 여러 번 불러도 된다.
  void pour(bool on) {}
}

class SpeakerSound extends StallSound {
  final _voices = List.generate(6, (_) => AudioPlayer());
  final _pour = AudioPlayer();
  int _next = 0;
  bool _pouring = false;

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
  void pour(bool on) {
    final want = on && !muted;
    if (want == _pouring) return;
    _pouring = want;
    if (!want) {
      _pour.stop().catchError(_shrug);
      return;
    }
    _pour
        .setReleaseMode(ReleaseMode.loop)
        .then((_) => _pour.play(AssetSource('sounds/pour.wav')))
        // 켜지는 사이에 손을 뗐으면 바로 끈다.
        .then((_) => _pouring ? null : _pour.stop())
        .catchError(_shrug);
  }
}
