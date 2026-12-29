import 'dart:ui';

/// 320×180 칸 안에서 무엇이 어디 있는지. 그림과 입력이 같이 쓴다.
abstract final class Stall {
  static const width = 320.0;
  static const height = 180.0;

  static const counterTop = 114.0;
  static const noodles = Rect.fromLTWH(0, counterTop, 64, 66);
  static const potArea = Rect.fromLTWH(64, counterTop, 64, 66);
  static const bowl = Rect.fromLTWH(128, counterTop, 64, 66);
  static const broth = Rect.fromLTWH(192, counterTop, 64, 66);
  static const scallion = Rect.fromLTWH(256, counterTop, 64, 40);
  static const trash = Rect.fromLTWH(256, 154, 64, 26);

  static const button = Rect.fromLTWH(110, 138, 100, 22);

  static Rect pot(int i, int count) {
    final w = potArea.width / count;
    return Rect.fromLTWH(potArea.left + w * i, potArea.top, w, potArea.height);
  }

  static double seatX(int i) => 62.0 + 98 * i;
  static Rect seat(int i) => Rect.fromLTWH(seatX(i) - 44, 14, 88, 98);
}
