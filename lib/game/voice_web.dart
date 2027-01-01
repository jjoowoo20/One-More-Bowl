import 'dart:js_interop';

import 'package:web/web.dart' as web;

/// 브라우저에 들어 있는 목소리로 손님을 맞는다.
/// 일본어 목소리가 없으면 한국어 목소리로 읽는다.
void sayWelcome() {
  final synth = web.window.speechSynthesis;
  final voices = synth.getVoices().toDart;
  web.SpeechSynthesisVoice? find(String lang) =>
      voices.where((v) => v.lang.toLowerCase().startsWith(lang)).firstOrNull;
  final ja = find('ja'), voice = ja ?? find('ko');
  if (voice == null || synth.speaking) return;
  synth.speak(
    web.SpeechSynthesisUtterance(ja == null ? '이랏샤이마세!' : 'いらっしゃいませ！')
      ..voice = voice
      ..lang = voice.lang
      ..rate = 1.25
      ..pitch = 1.15
      ..volume = .9,
  );
}
