/// 직접 해 보면서 고칠 숫자는 전부 여기에 있다. 시간은 초, 돈은 원.
abstract final class Balance {
  // 하루
  static const dayLength = 180.0;
  static const arrivalEvery = 13.0;
  static const seats = 3;
  static const lastDay = 7;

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

  /// 그릇에 담은 면은 이 시간이 지나면 분다.
  static const soggyAfter = 10.0;
  static const soggyAfterWarm = 25.0;

  // 차슈. 한 면을 이 사이만큼 구우면 잘 익은 것.
  static const meatFrom = 3.0;
  static const meatTo = 6.0;

  // 육수. 그릇이 가득 차면 1.
  static const pourPerSecond = 0.4;
  static const brothLine = 0.8;
  static const brothSlack = 0.08;

  // 돈
  static const price = 8000;
  static const studentPrice = 6000;
  static const faultCost = 2000;
  static const tip = 2000;

  /// 완벽한 그릇이 이어질 때마다 붙는 돈과, 더 붙는 횟수의 끝.
  static const comboStep = 500;
  static const comboMax = 5;

  /// 이 시간 안에 완벽하게 내면 더 받는다.
  static const quickWithin = 15.0;
  static const quickBonus = 500;
  static const debt = 500000;

  // 밤 상점
  static const potCost = 60000;
  static const warmBowlCost = 40000;
  static const chairCost = 80000;

  /// 의자를 사면 손님이 이만큼 자주 온다.
  static const arrivalWithChair = 10.0;

  // 진상: 참을성이 짧고, 상을 내리쳐 옆 손님을 조급하게 하고, 먹고 튄다
  static const rudePatience = 30.0;
  static const bangEvery = 7.0;
  static const bangHurry = 2.0;
  static const runTime = 2.6;
  static const catchBonus = 3000;

  // 단체: 한꺼번에 와서, 모두 받아 내면 보너스
  static const groupSize = 3;
  static const groupBonus = 5000;

  // 확률 0..1
  static const scallionChance = .75;
  static const chashuChance = .5;
  static const studentChance = .4;
}
