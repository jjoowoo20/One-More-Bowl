import 'dart:ui';

/// 320×180 칸 안에서 무엇이 어디 있는지. 그림과 입력이 같이 쓴다.
abstract final class Stall {
  static const width = 320.0;
  static const height = 180.0;

  static const counterTop = 114.0;
  static const _left = Rect.fromLTWH(0, counterTop, 64, 66);
  static const _leftTop = Rect.fromLTWH(0, counterTop, 64, 32);

  /// 불판이 생기면 면 자리가 반으로 준다.
  static Rect noodles({required bool grill}) => grill ? _leftTop : _left;
  static const grill = Rect.fromLTWH(0, 146, 64, 34);
  static const potArea = Rect.fromLTWH(64, counterTop, 64, 66);
  static const bowl = Rect.fromLTWH(128, counterTop, 64, 66);
  static const broth = Rect.fromLTWH(192, counterTop, 64, 66);
  static const scallion = Rect.fromLTWH(256, counterTop, 64, 40);

  /// 계란이 생기면 파 자리를 반씩 나눠 쓴다.
  static const egg = Rect.fromLTWH(288, counterTop, 32, 40);
  static Rect scallionAt({required bool egg}) =>
      egg ? const Rect.fromLTWH(256, counterTop, 32, 40) : scallion;

  /// 미소가 생기면 육수 솥이 둘이 된다. 왼쪽이 쇼유.
  static const shoyuHalf = Rect.fromLTWH(192, counterTop, 32, 66);
  static const misoHalf = Rect.fromLTWH(224, counterTop, 32, 66);
  static const trash = Rect.fromLTWH(256, 154, 64, 26);

  static const button = Rect.fromLTWH(110, 138, 100, 22);

  static Rect pot(int i, int count) {
    final w = potArea.width / count;
    return Rect.fromLTWH(potArea.left + w * i, potArea.top, w, potArea.height);
  }

  static const titleMain = Rect.fromLTWH(28, 128, 88, 22);
  static const titleSub = Rect.fromLTWH(122, 128, 70, 22);

  /// 동전이 빨려 들어가는 곳.
  static const purse = Offset(268, 7);
  static const speaker = Rect.fromLTWH(38, 0, 18, 14);
  static const leftButton = Rect.fromLTWH(48, 150, 108, 22);
  static const rightButton = Rect.fromLTWH(164, 150, 108, 22);
  static Rect shopRow(int i) => Rect.fromLTWH(30, 68.0 + 26 * i, 260, 23);

  static double seatX(int i, int count) =>
      count <= 3 ? 62.0 + 98 * i : 42.0 + 78 * i;

  /// 도망가는 진상의 가운데. 먼 쪽 끝으로 달린다.
  static Offset runner(int seat, int count, double k) {
    final from = seatX(seat, count);
    final to = from < width / 2 ? width + 24 : -24.0;
    return Offset(from + (to - from) * k, 84);
  }

  static Rect seat(int i, int count) {
    final w = count <= 3 ? 88.0 : 78.0;
    return Rect.fromLTWH(seatX(i, count) - w / 2, 14, w, 98);
  }
}
