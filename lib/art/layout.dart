import 'dart:ui';

import '../game/snack_day.dart';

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

  /// 육수 자리 왼쪽은 돈코츠 솥, 오른쪽은 간장과 된장.
  static const pour = Rect.fromLTWH(192, counterTop, 40, 66);
  static Rect soy({required bool miso}) =>
      Rect.fromLTWH(232, counterTop, 24, miso ? 33 : 66);
  static const miso = Rect.fromLTWH(232, counterTop + 33, 24, 33);
  static const trash = Rect.fromLTWH(256, 154, 64, 26);

  static const button = Rect.fromLTWH(110, 138, 100, 22);

  static Rect pot(int i, int count) {
    final w = potArea.width / count;
    return Rect.fromLTWH(potArea.left + w * i, potArea.top, w, potArea.height);
  }

  static const titleMain = Rect.fromLTWH(28, 128, 156, 22);

  /// 동전이 빨려 들어가는 곳.
  static const purse = Offset(232, 7);
  static const speaker = Rect.fromLTWH(37, 0, 20, 17);
  static const fever = Rect.fromLTWH(58, 0, 60, 17);
  static const nextButton = Rect.fromLTWH(100, 150, 120, 22);
  static const leftButton = Rect.fromLTWH(48, 138, 108, 22);
  static const rightButton = Rect.fromLTWH(164, 138, 108, 22);

  /// 복고양이. 의자가 넷이면 오른쪽 끝으로 옮긴다.
  static double catX(int seats) => seats <= 3 ? 17 : 307;
  static Rect cat(int seats) => Rect.fromLTWH(catX(seats) - 15, 76, 32, 36);

  /// 시작 화면의 도전 모드 버튼.
  static const titleChallenge = Rect.fromLTWH(28, 154, 156, 21);

  // 도전 모드: 왼쪽 재료 여섯, 가운데 불, 오른쪽 양념과 버리기
  static const surface = Rect.fromLTWH(97, counterTop, 126, 66);
  static Rect snackLeft(int i) =>
      Rect.fromLTWH(1 + i % 3 * 32, counterTop + i ~/ 3 * 33, 32, 33);
  static Rect snackRight(int i) =>
      Rect.fromLTWH(223 + i * 32, counterTop, 32, 33);
  static const snackInfo = Rect.fromLTWH(223, counterTop + 33, 64, 33);
  static const snackTrash = Rect.fromLTWH(287, counterTop + 33, 32, 33);

  /// 타코야끼 틀의 구멍.
  static Offset hole(int i) => Offset(123.0 + i % 3 * 37, 132.0 + i ~/ 3 * 25);
  static Rect snackItem(Food food, Item i) {
    final left = food.left.indexOf(i);
    return left >= 0 ? snackLeft(left) : snackRight(food.right.indexOf(i));
  }

  /// 보스가 앉는 곳. 접시를 여기에 놓고, 손을 뻗으면 여기를 누른다.
  static const boss = Rect.fromLTWH(132, 26, 172, 84);

  /// 메인으로 돌아가는 버튼과, 정말 나갈지 묻는 창.
  static const home = Rect.fromLTWH(118, 0, 22, 17);
  static const stayButton = Rect.fromLTWH(68, 102, 90, 22);
  static const leaveButton = Rect.fromLTWH(166, 102, 86, 22);
  static Rect foodCard(int i) => Rect.fromLTWH(12.4 + i * 100.6, 31.6, 95, 122);

  /// 보스와 챕터를 고르는 화면의 돌아가기.
  static const menuBack = Rect.fromLTWH(112, 157, 96, 20);
  static Rect chapter(int number) => Rect.fromLTWH(
    14 + (number - 1) % 5 * 59.0,
    32 + (number - 1) ~/ 5 * 30.5,
    56,
    28,
  );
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
