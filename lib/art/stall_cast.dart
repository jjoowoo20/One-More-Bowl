part of 'stall_painter.dart';

enum _Back { flowing, flung, long, bob, short, twin, pony, curly }

enum _Fringe { messy, blunt, parted, swept, spiky, slick }

enum _Horns { none, bull, broken, flame, small, stub }

/// 손에 든 것과 자세.
enum _Pose {
  cheek,
  chin,
  stretch,
  mug,
  glass,
  book,
  crossed,
  tea,
  bottle,
  fist,
}

enum _Outfit { suit, dress, robe, cape, knit, hoodie }

/// 반쯤 감은 눈, 동그란 눈
enum _Gaze { lidded, round }

enum _Lips { pout, smirk, laugh, tongue, wobble }

enum _Gear {
  none,
  clip,
  ribbon,
  halo,
  hat,
  star,
  heart,
  coat,
  beard,
  shades,
  headband,
}

enum _Mark { none, scribble, rays, twinkle, hearts }

/// 밤 골목에 오는 악마나 천사 손님 한 명.
class _Cast {
  const _Cast({
    required this.hair,
    required this.dark,
    required this.back,
    required this.fringe,
    required this.pose,
    this.tip,
    this.horns = _Horns.bull,
    this.lips = _Lips.pout,
    this.gear = _Gear.none,
    this.mark = _Mark.none,
    this.shirt = const Color(0xFFF6F1F4),
    this.suit = const Color(0xFF282140),
    this.tie = const Color(0xFFD3304C),
    this.skin = const Color(0xFFFFF0EA),
    this.lid = 0,
    this.slant = 0,
    this.tilt = 0,
    this.tail = 0,
    this.flushed = false,
    this.outfit = _Outfit.suit,
    this.gaze = _Gaze.lidded,
    this.iris = const Color(0xFFE0334F),
    this.size = 1,
  }) : portrait = null,
       mouth = 0;

  /// 그림 파일로 된 손님. [mouth]는 말풍선 꼬리에서 입까지의 가로 거리다.
  const _Cast.portrait(String this.portrait, {this.mouth = 0})
    : hair = _white,
      dark = _lilac,
      tip = null,
      back = _Back.short,
      fringe = _Fringe.slick,
      horns = _Horns.none,
      pose = _Pose.cheek,
      lips = _Lips.pout,
      gear = _Gear.none,
      mark = _Mark.none,
      shirt = _white,
      suit = _white,
      tie = _white,
      skin = const Color(0xFFFFEDE2),
      lid = 0,
      slant = 0,
      tilt = 0,
      tail = 0,
      flushed = false,
      outfit = _Outfit.suit,
      gaze = _Gaze.lidded,
      iris = _white,
      size = 1;

  final String? portrait;
  final double mouth;

  final _Outfit outfit;
  final _Gaze gaze;

  /// 눈동자색
  final Color iris;

  /// 머리 크기
  final double size;

  /// 머리색과 그늘색. [tip]이 있으면 끝으로 갈수록 그 색으로 물든다.
  final Color hair, dark;
  final Color? tip;
  final _Back back;
  final _Fringe fringe;
  final _Horns horns;
  final _Pose pose;
  final _Lips lips;
  final _Gear gear;
  final _Mark mark;
  final Color shirt, suit, tie, skin;

  /// 내려온 눈꺼풀, 눈꼬리 기울기(음수면 치켜뜬다), 고개를 갸웃한 정도
  final double lid, slant, tilt;

  /// 꼬리가 나오는 쪽. 0이면 안 보인다.
  final int tail;
  final bool flushed;

  static const _white = Color(0xFFEFEDF5), _lilac = Color(0xFFBDB6D6);
  static const _night = Color(0xFF3A3152), _ink = Color(0xFF241C38);

  static const all = [
    // 뱀파이어 백야: 머리핀, 한 손으로 볼을 괸다
    _Cast(
      hair: _white,
      dark: _lilac,
      back: _Back.flowing,
      fringe: _Fringe.messy,
      pose: _Pose.cheek,
      gear: _Gear.clip,
      mark: _Mark.scribble,
      lid: 0.7,
      slant: -0.3,
      tilt: -0.07,
      tail: 1,
    ),
    // 전장의 천사 단비: 뿔 달린 천사, 창
    _Cast.portrait('valkyrie', mouth: 3),
    // 장난꾸러기 로제: 양갈래를 흔들며 기지개를 켠다
    _Cast(
      hair: Color(0xFFF57F9F),
      dark: Color(0xFFC64C78),
      back: _Back.twin,
      fringe: _Fringe.swept,
      pose: _Pose.stretch,
      lips: _Lips.laugh,
      mark: _Mark.rays,
      gaze: _Gaze.round,
      iris: Color(0xFFF29A2E),
      horns: _Horns.small,
      outfit: _Outfit.hoodie,
      suit: Color(0xFFFFD3DE),
      shirt: Color(0xFFFFFFFF),
      tie: Color(0xFFE0557F),
      tilt: -0.07,
      tail: 1,
      size: 0.97,
    ),
    // 사랑의 천사 콩이: 만두 머리, 윙크, 하트 지팡이
    _Cast.portrait('cupid', mouth: 4),
    // 지옥 아가씨 흑단: 리본과 잔
    _Cast(
      hair: _night,
      dark: _ink,
      back: _Back.long,
      fringe: _Fringe.blunt,
      pose: _Pose.glass,
      lips: _Lips.smirk,
      gear: _Gear.ribbon,
      mark: _Mark.twinkle,
      outfit: _Outfit.dress,
      suit: Color(0xFF8E1F3C),
      shirt: Color(0xFF2E2648),
      iris: Color(0xFFA35BE0),
      lid: 0.6,
      slant: -0.3,
      tilt: -0.07,
      tail: -1,
    ),
    // 대천사 새벽: 두 손을 모은다
    _Cast.portrait('archangel', mouth: 5),
    // 타락 천사 하양: 분홍 고리와 검은 깃
    _Cast(
      hair: Color(0xFFD9C8F2),
      dark: Color(0xFF9A82C8),
      back: _Back.curly,
      fringe: _Fringe.parted,
      pose: _Pose.fist,
      gear: _Gear.halo,
      horns: _Horns.none,
      outfit: _Outfit.cape,
      suit: Color(0xFF3A3156),
      shirt: Color(0xFFD9C8F2),
      tie: Color(0xFFF07C98),
      iris: Color(0xFF54B8E8),
      lid: 0.9,
      slant: 0.3,
      tilt: 0.05,
    ),
    // 기사 천사 여명: 깃 장식과 검
    _Cast.portrait('knight', mouth: 5),
    // 주교 묵상: 높은 모자와 책
    _Cast(
      hair: Color(0xFF2F7C80),
      dark: Color(0xFF1B4A56),
      back: _Back.long,
      fringe: _Fringe.blunt,
      pose: _Pose.book,
      gear: _Gear.hat,
      mark: _Mark.scribble,
      outfit: _Outfit.robe,
      suit: Color(0xFF2A2540),
      tie: Color(0xFFE2A93B),
      iris: Color(0xFFE8C23C),
      lid: 0.4,
      slant: -0.9,
    ),
    // 성녀 포근: 졸면서 볼을 괸다
    _Cast.portrait('saint', mouth: 4),
    // 서큐버스 라즈: 옆으로 묶은 머리 끝이 분홍빛
    _Cast(
      hair: Color(0xFF4A2C5E),
      dark: _ink,
      tip: Color(0xFFF0558C),
      back: _Back.pony,
      fringe: _Fringe.swept,
      pose: _Pose.chin,
      lips: _Lips.tongue,
      gear: _Gear.heart,
      mark: _Mark.hearts,
      horns: _Horns.small,
      outfit: _Outfit.dress,
      suit: Color(0xFFD8447A),
      shirt: Color(0xFF2E2648),
      gaze: _Gaze.round,
      iris: Color(0xFFF0588E),
      tilt: -0.07,
      tail: 1,
    ),
    // 수녀 천사 은결: 베일과 책
    _Cast.portrait('bishop', mouth: 6),
    // 마녀 자두: 별 머리핀
    _Cast(
      hair: Color(0xFFA0335C),
      dark: Color(0xFF6A1E42),
      back: _Back.bob,
      fringe: _Fringe.blunt,
      pose: _Pose.cheek,
      gear: _Gear.star,
      outfit: _Outfit.robe,
      suit: Color(0xFF4B2A66),
      tie: Color(0xFF9AD06A),
      iris: Color(0xFF5FC25A),
      lid: 0.5,
      slant: -0.2,
      tilt: -0.05,
      tail: 1,
    ),
    // 수호자 석류: 레이스 머리띠, 뿔
    _Cast.portrait('guardian', mouth: 0),
    // 나른이: 스웨터에 라멘 머그컵
    _Cast(
      hair: Color(0xFF9CCBEA),
      dark: Color(0xFF5B8FC0),
      back: _Back.curly,
      fringe: _Fringe.messy,
      pose: _Pose.mug,
      horns: _Horns.stub,
      outfit: _Outfit.knit,
      suit: Color(0xFFE9D9BE),
      shirt: Color(0xFFC9AE86),
      iris: Color(0xFF3F8FD0),
      lid: 1.1,
      slant: 0.7,
      size: 1.03,
    ),
    // 히죽이: 부러진 뿔, 짧은 머리 말썽꾼
    _Cast(
      hair: Color(0xFFF0702E),
      dark: Color(0xFFAC3F1C),
      back: _Back.short,
      fringe: _Fringe.spiky,
      horns: _Horns.broken,
      pose: _Pose.chin,
      lips: _Lips.laugh,
      mark: _Mark.rays,
      outfit: _Outfit.hoodie,
      suit: Color(0xFF3E6E58),
      shirt: Color(0xFFF2B33C),
      tie: Color(0xFFF2B33C),
      skin: Color(0xFFF3C6A0),
      gaze: _Gaze.round,
      iris: Color(0xFF46B07A),
      tilt: -0.09,
      tail: 1,
      size: 0.97,
    ),
    // 도도: 불꽃 뿔과 걸친 코트
    _Cast(
      hair: _night,
      dark: _ink,
      tip: Color(0xFFC22F4A),
      back: _Back.flowing,
      fringe: _Fringe.parted,
      horns: _Horns.flame,
      pose: _Pose.crossed,
      gear: _Gear.coat,
      mark: _Mark.twinkle,
      shirt: Color(0xFFD3304C),
      tie: Color(0xFF3A3156),
      lid: 0.2,
      slant: -0.9,
    ),
  ];

  /// 진상. 넘긴 머리에 색안경을 걸쳤다.
  static const rude = _Cast(
    hair: Color(0xFF5A2A6E),
    dark: Color(0xFF34183F),
    back: _Back.short,
    fringe: _Fringe.slick,
    horns: _Horns.flame,
    pose: _Pose.crossed,
    lips: _Lips.smirk,
    gear: _Gear.shades,
    shirt: Color(0xFFF2B33C),
    suit: Color(0xFF7A2460),
    tie: Color(0xFF34183F),
    skin: Color(0xFFF8D8C4),
    lid: .5,
    slant: -1.3,
    iris: Color(0xFFF2A62E),
  );

  /// 느긋한 할아버지. 수염이 길고 찻잔을 감싼다.
  static const sage = _Cast(
    hair: Color(0xFFF7F6FA),
    dark: Color(0xFFC3C6DC),
    back: _Back.short,
    fringe: _Fringe.slick,
    horns: _Horns.stub,
    pose: _Pose.tea,
    gear: _Gear.beard,
    suit: Color(0xFF3E5A54),
    skin: Color(0xFFFBE3D4),
    lid: 1.2,
    slant: .8,
    outfit: _Outfit.robe,
    tie: Color(0xFFC9B26A),
    iris: Color(0xFF7A8A9A),
  );

  /// 취객. 넥타이를 이마에 둘렀다.
  static const drunk = _Cast(
    hair: Color(0xFF6E4A4E),
    dark: Color(0xFF432A34),
    back: _Back.short,
    fringe: _Fringe.messy,
    horns: _Horns.small,
    pose: _Pose.bottle,
    lips: _Lips.wobble,
    gear: _Gear.headband,
    suit: Color(0xFF46527A),
    skin: Color(0xFFFFD9CC),
    lid: 1.2,
    slant: .7,
    tilt: .09,
    flushed: true,
    iris: Color(0xFF9A6A3A),
  );

  static _Cast of(Customer c) => switch (c.kind) {
    Kind.rude => rude,
    Kind.grandpa => sage,
    Kind.drunk => drunk,
    _ => all[c.look % all.length],
  };
}
