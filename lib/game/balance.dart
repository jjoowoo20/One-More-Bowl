/// 직접 해 보면서 고칠 숫자는 전부 여기에 있다. 시간은 초, 돈은 원.
class Balance {
  const Balance({this.pots = 1});

  /// 솥이 하나라 답답하면 2로. 실행할 때 --dart-define=POTS=2 로도 바뀐다.
  final int pots;

  // 하루
  static const dayLength = 180.0;
  static const arrivalEvery = 18.0;
  static const seats = 3;

  // 손님
  static const patience = 40.0;
  static const eatTime = 8.0;

  // 면
  static const firmTime = 6.0;
  static const normalTime = 9.0;
  static const cookSlack = 1.0;
  static const shakesNeeded = 3;

  /// 이만큼(화면 칸) 움직여야 한 번 흔든 것으로 친다.
  static const shakeTravel = 8.0;

  // 육수. 그릇이 가득 차면 1.
  static const pourPerSecond = 0.4;
  static const brothLine = 0.8;
  static const brothSlack = 0.08;

  // 돈
  static const price = 8000;
  static const faultCost = 2000;
  static const tip = 2000;
  static const debt = 500000;
}
