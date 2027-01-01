/// 가게에 오는 손님의 생김새. 모두 받은 그림을 그대로 쓴다.
class Guest {
  /// 그림 한 장이 통째로 한 명. [mouth]는 말풍선 꼬리에서 입까지의 거리.
  const Guest.photo(this.name, this.label, {required this.mouthX})
    : mouthY = 89,
      centre = 0,
      floor = 0,
      holy = true,
      cut = false;

  /// 여럿이 모인 `guests.webp`에서 윤곽대로 오려 내는 손님.
  /// 값은 모두 그림 픽셀이고, [floor]는 몸이 잘리는 높이다.
  const Guest.cut(
    this.name,
    this.label, {
    required this.mouthX,
    required this.mouthY,
    required this.centre,
    required this.floor,
    this.holy = false,
  }) : cut = true;

  final String name, label;
  final double mouthX, mouthY, centre, floor;

  /// 천사 쪽이면 금빛, 아니면 붉은빛 말풍선을 쓴다.
  final bool holy;
  final bool cut;

  static const all = [
    Guest.photo('dreamer', '나른 천사', mouthX: 4.7),
    Guest.photo('starlet', '지팡이 천사', mouthX: 3.4),
    Guest.photo('prayer', '기도 천사', mouthX: 1.0),
    Guest.photo('grumpy', '삐진 천사', mouthX: 11.8),
    Guest.photo('knight', '기사 천사', mouthX: 5.0),
    Guest.photo('sleeper', '졸린 천사', mouthX: 9.3),
    Guest.photo('reader', '책 읽는 천사', mouthX: 12.5),
    Guest.photo('sunny', '방긋 천사', mouthX: 9.8),
    Guest.cut(
      'cheon',
      '천사밥',
      mouthX: 207,
      mouthY: 162,
      centre: 177.5,
      floor: 199,
      holy: true,
    ),
    Guest.cut(
      'akma',
      '악마덮밥',
      mouthX: 482,
      mouthY: 157,
      centre: 468.0,
      floor: 199,
    ),
    Guest.cut(
      'nyang',
      '냥천국식',
      mouthX: 780,
      mouthY: 163,
      centre: 757.4,
      floor: 199,
      holy: true,
    ),
    Guest.cut(
      'dokkaebi',
      '도깨비탕',
      mouthX: 1080,
      mouthY: 153,
      centre: 1066.5,
      floor: 199,
    ),
    Guest.cut(
      'yuryeong',
      '유령국수',
      mouthX: 1353,
      mouthY: 182,
      centre: 1359.5,
      floor: 199,
    ),
    Guest.cut(
      'yong',
      '용발라면',
      mouthX: 186,
      mouthY: 411,
      centre: 164.0,
      floor: 458,
    ),
    Guest.cut(
      'seongnyeo',
      '성녀카레',
      mouthX: 493,
      mouthY: 414,
      centre: 467.0,
      floor: 458,
      holy: true,
    ),
    Guest.cut(
      'majok',
      '마족비빔밥',
      mouthX: 796,
      mouthY: 427,
      centre: 762.5,
      floor: 458,
    ),
    Guest.cut(
      'gumiho',
      '구미호정식',
      mouthX: 1091,
      mouthY: 424,
      centre: 1068.5,
      floor: 458,
    ),
    Guest.cut(
      'sasin',
      '사신덮밥',
      mouthX: 1360,
      mouthY: 416,
      centre: 1362,
      floor: 458,
    ),
    Guest.cut(
      'pasta',
      '천사파스타',
      mouthX: 193,
      mouthY: 670,
      centre: 172.4,
      floor: 708,
      holy: true,
    ),
    Guest.cut(
      'jiok',
      '지옥라면',
      mouthX: 486,
      mouthY: 666,
      centre: 473.5,
      floor: 708,
    ),
    Guest.cut(
      'yeonghon',
      '영혼덮밥',
      mouthX: 793,
      mouthY: 653,
      centre: 776.0,
      floor: 708,
    ),
    Guest.cut(
      'byeonsin',
      '변신돈까스',
      mouthX: 1077,
      mouthY: 677,
      centre: 1075.5,
      floor: 708,
    ),
    Guest.cut(
      'tarak',
      '타락한천사',
      mouthX: 1370,
      mouthY: 673,
      centre: 1368.0,
      floor: 708,
    ),
    Guest.cut(
      'monghwan',
      '몽환용밥',
      mouthX: 202,
      mouthY: 910,
      centre: 179.0,
      floor: 938,
    ),
    Guest.cut(
      'bit',
      '빛의오므라이스',
      mouthX: 496,
      mouthY: 908,
      centre: 472.1,
      floor: 938,
      holy: true,
    ),
    Guest.cut(
      'akmong',
      '악몽카레',
      mouthX: 790,
      mouthY: 911,
      centre: 779.0,
      floor: 938,
    ),
    Guest.cut(
      'dalbit',
      '달빛정식',
      mouthX: 1085,
      mouthY: 914,
      centre: 1071.5,
      floor: 938,
    ),
    Guest.cut(
      'jeoseung',
      '저승냉면',
      mouthX: 1375,
      mouthY: 915,
      centre: 1352.0,
      floor: 938,
    ),
  ];

  static Guest named(String name) => all.firstWhere((g) => g.name == name);
}
