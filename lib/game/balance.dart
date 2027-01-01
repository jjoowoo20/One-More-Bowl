/// 직접 해 보면서 고칠 숫자는 전부 여기에 있다. 시간은 초, 돈은 원.
abstract final class Balance {
  // 하루
  static const dayLength = 120.0;

  /// 시간이 끝나고도 앉은 손님을 받아 주는 시간.
  static const overtime = 15.0;
  static const arrivalEvery = 13.0;
  static const seats = 3;
  static const lastDay = 20;

  // 손님
  static const patience = 52.0;

  /// 하루가 지날수록 손님들의 참을성이 이만큼씩 준다.
  static const patienceDrop = 0.01;
  static const eatTime = 8.0;

  // 면
  static const firmTime = 3.5;
  static const normalTime = 5.5;
  static const cookSlack = 0.7;
  static const shakesNeeded = 3;

  /// 이만큼(화면 칸) 움직여야 한 번 흔든 것으로 친다.
  static const shakeTravel = 8.0;

  /// 그릇에 담은 면은 이 시간이 지나면 분다.
  static const soggyAfter = 14.0;

  // 차슈. 한 면을 이 사이만큼 구우면 잘 익은 것.
  static const meatFrom = 2.5;
  static const meatTo = 6.5;

  // 육수. 그릇이 가득 차면 1.
  static const pourPerSecond = 0.4;
  static const brothLine = 0.8;
  static const brothSlack = 0.08;

  /// 된장을 풀면 선이 낮아진다. 먼저 붓고 나중에 풀면 넘친다.
  static const misoLine = 0.6;

  // 돈
  static const price = 8000;
  static const studentPrice = 6000;
  static const faultCost = 2000;

  // 손이 더 가는 주문은 값도 더 받는다
  static const chashuPrice = 3000;
  static const eggPrice = 1000;
  static const misoPrice = 1000;
  static const tip = 2000;

  /// 완벽한 그릇이 이어질 때마다 붙는 돈과, 더 붙는 횟수의 끝.
  static const comboStep = 500;
  static const comboMax = 5;

  /// 이 시간 안에 완벽하게 내면 더 받는다.
  static const quickWithin = 15.0;
  static const quickBonus = 500;

  /// 날마다 영업이 끝날 때까지 벌어야 하는 돈. 못 벌면 그날은 실패다.
  static const quotas = [
    68000,
    70000,
    72000,
    74000,
    77000,
    79000,
    81000,
    83000,
    85000,
    87000,
    90000,
    92000,
    94000,
    96000,
    98000,
    100000,
    102000,
    105000,
    107000,
    109000,
  ];

  // 밤 상점
  /// 할당을 채우면 바로 문을 닫고, 남은 시간 1초마다 이만큼 더 준다.
  static const earlyPerSecond = 200;

  /// "오늘 영업 종료!"를 보여 주는 시간.
  static const outro = 2.4;

  // 장비 한 단계의 효과. 값과 풀리는 때는 gear.dart에 있다.
  static const timerSlack = .1;
  static const lanternPatience = .1;
  static const ladleSlack = .02;
  static const ladleSpeed = .2;
  static const menuPrice = 500;
  static const grillEarly = .3;
  static const grillLate = .6;
  static const signSpeed = .07;
  static const catRestCut = 3.0;
  static const charmTime = 2.5;
  static const warmAfter = 5.0;
  static const warmTip = 500;

  // 진상: 참을성이 짧고, 상을 내리쳐 옆 손님을 조급하게 하고, 먹고 튄다
  static const rudePatience = 44.0;
  static const mischiefEvery = 8.0;

  /// 손을 들고 나서 사고를 치기까지. 이 안에 누르면 말릴 수 있다.
  static const threatTime = 1.5;
  static const bangHurry = 3.0;

  /// 엎어진 파나 빼앗긴 국자를 못 쓰는 시간.
  static const blockTime = 3.0;
  static const runTime = 2.6;
  static const catchBonus = 3000;

  // 할아버지: 오래 기다려 주지만 면 익힘에 깐깐하고, 마음에 들면 팁이 후하다
  static const grandpaPatience = 85.0;
  static const grandpaSlack = 0.45;
  static const grandpaTip = 5000;

  // 취객: 기다리다 주문을 한 번 바꾼다
  static const drunkChangeFrom = 5.0;
  static const drunkChangeTo = 11.0;

  // 비 오는 밤은 손님이 뜸하고 팁이 두 배, 폭주하는 밤은 몰려온다
  static const rainySpacing = 1.35;
  static const rainyTip = 2;
  static const rushSpacing = 0.75;

  // 단체: 한꺼번에 와서, 모두 받아 내면 보너스
  static const groupSize = 3;
  static const groupBonus = 5000;

  // 부탁: 물이나 국물을 달라는 손님. 제때 눌러 주면 팁, 무시하면 짜증
  static const askChance = .5;
  static const askTime = 5.0;
  static const askTip = 1000;
  static const askRest = 4.0;
  static const askAnger = 3.0;

  /// 복고양이로 손님을 부르고 다시 부를 수 있을 때까지.
  static const catRest = 14.0;

  // 피버: 완벽한 그릇을 모아 터뜨리면 손님이 기다려 주고 돈을 더 받는다
  static const feverNeed = 5;
  static const feverTime = 12.0;
  static const feverTimes = 1.5;

  // 확률 0..1
  static const scallionChance = .75;
  static const chashuChance = .35;
  static const studentChance = .25;
  static const grandpaChance = .2;
  static const drunkChance = .25;
  static const eggChance = .45;
  static const shoyuChance = .5;
  static const misoChance = .3;
}
