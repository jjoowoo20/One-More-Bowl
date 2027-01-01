part of 'stall_painter.dart';

enum _Crest {
  none,
  fox,
  bear,
  tiger,
  lop,
  ram,
  bat,
  fin,
  feather,
  antler,
  horn,
}

enum _Extra {
  none,
  leaf,
  snow,
  camellia,
  goggles,
  glasses,
  ribbon,
  shell,
  mask,
  tired,
  stripes,
  pompadour,
  sage,
  tengu,
}

enum _Smile { soft, grin, cat, fang, flat, oh, wavy, smug }

/// 밤 골목에 오는 요괴 손님 한 명.
class _Cast {
  const _Cast({
    required this.root,
    required this.tip,
    required this.iris,
    required this.glow,
    required this.cut,
    required this.back,
    required this.cloth,
    required this.outfit,
    this.crest = _Crest.none,
    this.extra = _Extra.none,
    this.smile = _Smile.soft,
    this.face = 0,
    this.eye = 1,
    this.tilt = 0,
    this.lid = 0,
    this.brow = 0,
    this.slit = false,
    this.skin = const Color(0xFFFFEADC),
  });

  /// 머리 뿌리와 끝의 색, 눈의 짙은 색과 밝은 색.
  final Color root, tip, iris, glow;

  /// 앞머리와 뒷머리 모양.
  final int cut, back;
  final Color cloth, skin;

  /// 0 양복, 1 니트, 2 목도리, 3 코트, 4 후드, 5 조끼, 6 풀어 헤친 깃, 7 기모노
  final int outfit;
  final _Crest crest;
  final _Extra extra;
  final _Smile smile;

  /// 0 둥근 얼굴, 1 갸름한 얼굴, 2 각진 얼굴
  final int face;

  /// 눈의 세로 크기, 눈꼬리, 내려온 눈꺼풀, 눈썹 기울기, 세로 동공
  final double eye, tilt, lid, brow;
  final bool slit;

  static const all = [
    // 여우 하나
    _Cast(
      root: Color(0xFFFFF0DA),
      tip: Color(0xFFF0763C),
      iris: Color(0xFFB0541A),
      glow: Color(0xFFFFD45A),
      cut: 1,
      back: 0,
      cloth: Color(0xFFC8443C),
      outfit: 7,
      crest: _Crest.fox,
      smile: _Smile.cat,
      face: 1,
      eye: .74,
      tilt: -.2,
      slit: true,
    ),
    // 양 모모
    _Cast(
      root: Color(0xFFFBD3DE),
      tip: Color(0xFFEC9ABC),
      iris: Color(0xFF8A5A9A),
      glow: Color(0xFFE3BCF4),
      cut: 7,
      back: 7,
      cloth: Color(0xFFF3E4CC),
      outfit: 1,
      crest: _Crest.ram,
      smile: _Smile.oh,
      eye: .9,
      tilt: .14,
      lid: 2,
      brow: -.25,
    ),
    // 박쥐 쿠로
    _Cast(
      root: Color(0xFF3A3152),
      tip: Color(0xFFA255DC),
      iris: Color(0xFF9A1F3A),
      glow: Color(0xFFFF7A86),
      cut: 6,
      back: 3,
      cloth: Color(0xFF4A3F6E),
      outfit: 4,
      crest: _Crest.bat,
      smile: _Smile.smug,
      face: 2,
      eye: .78,
      tilt: -.16,
      brow: .25,
      slit: true,
      skin: Color(0xFFF9E6E4),
    ),
    // 인어 미오
    _Cast(
      root: Color(0xFF3F86CF),
      tip: Color(0xFF93F2DC),
      iris: Color(0xFF1E7A9A),
      glow: Color(0xFF9CF7F0),
      cut: 2,
      back: 5,
      cloth: Color(0xFF7FC4D8),
      outfit: 3,
      crest: _Crest.fin,
      extra: _Extra.shell,
      face: 1,
      eye: .96,
      tilt: .05,
    ),
    // 너구리 폰타
    _Cast(
      root: Color(0xFF94623E),
      tip: Color(0xFF53301F),
      iris: Color(0xFF4A2A18),
      glow: Color(0xFFD99A4E),
      cut: 3,
      back: 3,
      cloth: Color(0xFF5E8A56),
      outfit: 2,
      crest: _Crest.bear,
      extra: _Extra.leaf,
      smile: _Smile.grin,
      eye: .92,
      skin: Color(0xFFFFDFC4),
    ),
    // 설녀 유키
    _Cast(
      root: Color(0xFFF2F6FF),
      tip: Color(0xFF9CC2F6),
      iris: Color(0xFF4A78C0),
      glow: Color(0xFFC9ECFF),
      cut: 0,
      back: 1,
      cloth: Color(0xFFDCE8F8),
      outfit: 2,
      extra: _Extra.snow,
      smile: _Smile.flat,
      eye: .86,
      lid: 1.4,
      skin: Color(0xFFFFF3F0),
    ),
    // 동백 츠바키
    _Cast(
      root: Color(0xFF55884A),
      tip: Color(0xFFD5E884),
      iris: Color(0xFF2F6B3C),
      glow: Color(0xFFBDF08E),
      cut: 4,
      back: 4,
      cloth: Color(0xFFF0D6A0),
      outfit: 3,
      extra: _Extra.camellia,
      smile: _Smile.grin,
      eye: 1,
      brow: -.1,
    ),
    // 까마귀 소라
    _Cast(
      root: Color(0xFF2B3250),
      tip: Color(0xFF5292E8),
      iris: Color(0xFFB87A10),
      glow: Color(0xFFFFE36A),
      cut: 6,
      back: 3,
      cloth: Color(0xFFC58A3C),
      outfit: 5,
      crest: _Crest.feather,
      extra: _Extra.goggles,
      smile: _Smile.grin,
      face: 2,
      eye: 1.06,
      brow: -.15,
    ),
    // 토끼 루루
    _Cast(
      root: Color(0xFFFFE6D2),
      tip: Color(0xFFF79C9C),
      iris: Color(0xFFB03A5C),
      glow: Color(0xFFFFB0C4),
      cut: 0,
      back: 2,
      cloth: Color(0xFFF2A8B8),
      outfit: 1,
      crest: _Crest.lop,
      extra: _Extra.ribbon,
      smile: _Smile.wavy,
      eye: 1.1,
      tilt: .1,
      brow: -.55,
    ),
    // 사슴 카에데
    _Cast(
      root: Color(0xFFB87848),
      tip: Color(0xFFF6CE7C),
      iris: Color(0xFF6A4A22),
      glow: Color(0xFFD8C070),
      cut: 2,
      back: 6,
      cloth: Color(0xFF8A5A4A),
      outfit: 1,
      crest: _Crest.antler,
      extra: _Extra.glasses,
      face: 1,
      eye: .84,
    ),
    // 외눈 메구루
    _Cast(
      root: Color(0xFF474A64),
      tip: Color(0xFF8C9CC4),
      iris: Color(0xFF3F5A66),
      glow: Color(0xFFA8D8D0),
      cut: 5,
      back: 3,
      cloth: Color(0xFF4A5A80),
      outfit: 0,
      extra: _Extra.tired,
      smile: _Smile.flat,
      face: 2,
      eye: .78,
      lid: 1.8,
      brow: -.2,
      skin: Color(0xFFF7E6DC),
    ),
    // 호랑이 코하루
    _Cast(
      root: Color(0xFFF8C25A),
      tip: Color(0xFF6A3A22),
      iris: Color(0xFF2E7A5A),
      glow: Color(0xFFB4F5A0),
      cut: 4,
      back: 1,
      cloth: Color(0xFF3E7AB8),
      outfit: 4,
      crest: _Crest.tiger,
      extra: _Extra.stripes,
      smile: _Smile.fang,
      eye: 1,
      tilt: -.08,
      brow: .3,
      slit: true,
      skin: Color(0xFFFFE2C8),
    ),
  ];

  /// 리젠트 머리 불량배.
  static const rude = _Cast(
    root: Color(0xFF34283E),
    tip: Color(0xFFD03A4A),
    iris: Color(0xFF8A3A10),
    glow: Color(0xFFFFB84A),
    cut: 8,
    back: 3,
    cloth: Color(0xFF97306F),
    outfit: 6,
    crest: _Crest.horn,
    extra: _Extra.pompadour,
    smile: _Smile.smug,
    face: 2,
    eye: .9,
    tilt: -.24,
    brow: .35,
    slit: true,
    skin: Color(0xFFF6CFB0),
  );

  /// 산에서 내려온 신선.
  static const sage = _Cast(
    root: Color(0xFFFAFAFF),
    tip: Color(0xFFC0CBE6),
    iris: Color(0xFF5A6A8A),
    glow: Color(0xFFC8D8F0),
    cut: 8,
    back: 0,
    cloth: Color(0xFF6E8A78),
    outfit: 7,
    extra: _Extra.sage,
    face: 1,
    skin: Color(0xFFFBE3D0),
  );

  /// 거나하게 취한 텐구.
  static const tengu = _Cast(
    root: Color(0xFF4A3438),
    tip: Color(0xFF8A5A4E),
    iris: Color(0xFF6A3020),
    glow: Color(0xFFE8A070),
    cut: 3,
    back: 3,
    cloth: Color(0xFF5E6A88),
    outfit: 3,
    extra: _Extra.tengu,
    smile: _Smile.grin,
    face: 2,
    eye: .8,
    lid: 2.4,
    brow: -.3,
    skin: Color(0xFFFFC9B4),
  );

  static _Cast of(Customer c) => switch (c.kind) {
    Kind.rude => rude,
    Kind.grandpa => sage,
    Kind.drunk => tengu,
    // 가까이 앉은 손님끼리 닮지 않게 띄엄띄엄 고른다.
    _ => all[c.look * 5 % all.length],
  };
}

/// 손님의 머리와 얼굴. 턱이 (0, 90), 정수리가 (0, 55)쯤인 칸에 그린다.
extension _CastArt on StallPainter {
  static const _edge = Color(0xFF9A6258);

  /// 볼이 통통하고 턱이 짧은 얼굴. 갸름하거나 각져도 둥근 티가 난다.
  Path _headShape(int face) {
    final cheek = const [13.4, 12.9, 13.1][face];
    final chin = const [6.4, 5.0, 6.0][face];
    return Path()
      ..moveTo(-12.4, 72)
      ..cubicTo(-cheek - .5, 79, -cheek, 84, -9.6, 87)
      ..quadraticBezierTo(-chin, 89.6, 0, 89.8)
      ..quadraticBezierTo(chin, 89.6, 9.6, 87)
      ..cubicTo(cheek, 84, cheek + .5, 79, 12.4, 72)
      ..cubicTo(11.4, 57, -11.4, 57, -12.4, 72)
      ..close();
  }

  /// 오른쪽부터 왼쪽으로 끝과 골을 이어 만든 앞머리.
  Path _fringe(int cut) {
    if (cut == 7) {
      // 몽글몽글한 양털
      final p = Path();
      for (final (x, y, r) in const [
        (-13.0, 72.0, 4.6),
        (-12.0, 65.0, 5.2),
        (-7.0, 59.6, 5.6),
        (-.6, 57.6, 6.0), //
        (6.0, 59.0, 5.8),
        (11.6, 64.0, 5.4),
        (13.2, 71.6, 4.6),
        (-7.6, 69.0, 4.6),
        (-1.4, 67.6, 4.9), (5.0, 68.6, 4.7), (9.6, 70.6, 3.8),
      ]) {
        p.addOval(Rect.fromCircle(center: Offset(x, y), radius: r));
      }
      return p;
    }
    if (cut == 8) {
      // 이마를 드러내고 뒤로 넘긴 머리
      return Path()
        ..moveTo(-13.4, 76)
        ..cubicTo(-16, 50, 16, 50, 13.4, 76)
        ..quadraticBezierTo(12.4, 70, 10.2, 67)
        ..quadraticBezierTo(5, 63, 0, 65.4)
        ..quadraticBezierTo(-5, 63, -10.2, 67)
        ..quadraticBezierTo(-12.4, 70, -13.4, 76)
        ..close();
    }
    final (tips, dips) = switch (cut) {
      0 => (
        const [
          (12.2, 80.0),
          (7.8, 76.2),
          (3.0, 75.4),
          (-2.2, 75.8),
          (-7.2, 75.6),
          (-12.2, 80.0),
        ],
        const [
          (10.2, 70.0),
          (5.4, 69.0),
          (.4, 69.2),
          (-4.8, 69.0),
          (-10.0, 70.0),
        ],
      ),
      1 => (
        const [
          (13.0, 84.0),
          (9.4, 77.0),
          (5.2, 73.4),
          (-4.0, 73.4),
          (-9.0, 77.4),
          (-13.0, 84.0),
        ],
        const [
          (11.2, 71.0),
          (7.4, 68.0),
          (.6, 61.5),
          (-6.4, 68.0),
          (-11.0, 71.0),
        ],
      ),
      2 => (
        const [
          (13.0, 82.0),
          (9.6, 74.0),
          (-.6, 75.8),
          (-5.4, 77.4),
          (-9.4, 77.0),
          (-13.0, 83.0),
        ],
        const [
          (11.0, 68.0),
          (6.0, 62.0),
          (-3.0, 70.5),
          (-7.4, 71.5),
          (-11.0, 72.0),
        ],
      ),
      3 => (
        const [
          (13.0, 77.0),
          (8.8, 73.6),
          (4.6, 76.4),
          (-.2, 73.4),
          (-5.0, 76.8),
          (-9.2, 73.6),
          (-13.0, 77.4),
        ],
        const [
          (10.8, 68.5),
          (6.8, 68.0),
          (2.2, 68.0),
          (-2.6, 68.2),
          (-7.2, 68.5),
          (-11.0, 69.0),
        ],
      ),
      4 => (
        const [
          (13.0, 81.0),
          (8.8, 75.0),
          (4.6, 72.6),
          (.4, 80.0),
          (-4.4, 72.6),
          (-9.0, 75.0),
          (-13.0, 81.0),
        ],
        const [
          (11.0, 69.0),
          (6.8, 66.5),
          (2.6, 66.5),
          (-2.4, 66.5),
          (-6.8, 66.5),
          (-11.0, 69.0),
        ],
      ),
      5 => (
        const [
          (13.4, 87.0),
          (9.0, 88.0),
          (4.2, 85.4),
          (-2.0, 74.6),
          (-6.6, 76.0),
          (-12.6, 80.0),
        ],
        const [
          (11.6, 78.0),
          (6.8, 76.0),
          (1.2, 68.5),
          (-4.4, 68.8),
          (-10.2, 69.5),
        ],
      ),
      _ => (
        const [
          (13.2, 74.0),
          (9.6, 69.4),
          (6.0, 71.6),
          (2.2, 68.0),
          (-1.8, 71.8),
          (-6.0, 68.2),
          (-9.8, 70.6),
          (-13.2, 74.0),
        ],
        const [
          (11.4, 65.5),
          (7.8, 64.8),
          (4.0, 64.6),
          (.2, 64.6),
          (-4.0, 64.8),
          (-8.0, 65.2),
          (-11.6, 66.0),
        ],
      ),
    };
    final p = Path()..moveTo(-13.8, 74);
    if (cut == 3 || cut == 6) {
      final k = cut == 6 ? 1.0 : 0.0;
      for (final (x, y) in [
        (-17.6, 68.0),
        (-14.6, 64.5),
        (-18.0 - k, 58.5 - k),
        (-12.2, 58.0),
        (-11.6 - k, 51.5 - k * 3), //
        (-5.2, 55.0),
        (-1.6, 49.6 - k * 3),
        (3.2, 54.4),
        (9.4 + k, 50.6 - k * 3),
        (10.8, 57.4),
        (17.4 + k, 57.0 - k), (14.6, 64.0), (17.6, 68.4),
      ]) {
        p.lineTo(x, y);
      }
      p.lineTo(13.8, 74);
    } else {
      p.cubicTo(-17, 48.5, 17, 48.5, 13.8, 74);
    }
    for (var i = 0; i < tips.length; i++) {
      final (x, y) = tips[i];
      if (i == 0) {
        p.quadraticBezierTo(14, y - 2, x, y);
      } else {
        final (dx, dy) = dips[i - 1];
        final (px, py) = tips[i - 1];
        p.quadraticBezierTo(px - 1.5, py - 4, dx, dy);
        p.quadraticBezierTo(dx - .2, y - 3.6, x, y);
      }
    }
    return p
      ..quadraticBezierTo(-14, 79, -13.8, 74)
      ..close();
  }

  Path _nape(int back) {
    final p = Path();
    Path blob(List<(double, double, double)> dots) {
      for (final (x, y, r) in dots) {
        p.addOval(Rect.fromCircle(center: Offset(x, y), radius: r));
      }
      return p;
    }

    switch (back) {
      case 0 || 1 || 2 || 3:
        return _People.backHair(back);
      case 4: // 땋은 머리
        p.addOval(
          Rect.fromCenter(center: const Offset(0, 71), width: 29.5, height: 32),
        );
        for (final s in [-1, 1]) {
          for (var i = 0; i < 5; i++) {
            p.addOval(
              Rect.fromCenter(
                center: Offset(s * (14.5 + i * .9), 84.0 + i * 5.6),
                width: 7.8 - i * .5,
                height: 7,
              ),
            );
          }
          p
            ..moveTo(s * 16.0, 108)
            ..lineTo(s * 21.5, 108)
            ..lineTo(s * 19.8, 116)
            ..close();
        }
      case 5: // 물결치는 긴 머리
        p
          ..moveTo(-14.4, 70)
          ..cubicTo(-22, 78, -14, 86, -21, 94)
          ..cubicTo(-26, 102, -17, 106, -23, 115)
          ..lineTo(23, 115)
          ..cubicTo(17, 106, 26, 102, 21, 94)
          ..cubicTo(14, 86, 22, 78, 14.4, 70)
          ..cubicTo(14.4, 48, -14.4, 48, -14.4, 70)
          ..close();
      case 6: // 앞으로 넘긴 낮은 묶음머리
        p
          ..addOval(
            Rect.fromCenter(
              center: const Offset(0, 71),
              width: 29.5,
              height: 33,
            ),
          )
          ..moveTo(10, 84)
          ..cubicTo(19, 86, 21, 96, 17, 104)
          ..quadraticBezierTo(15, 110, 17.5, 115)
          ..quadraticBezierTo(9.5, 112, 9, 102)
          ..quadraticBezierTo(9, 92, 6, 87)
          ..close();
      default: // 양털
        return blob(const [
          (0.0, 66.0, 14.0),
          (-13.5, 66.0, 6.4),
          (13.5, 66.0, 6.4),
          (-16.0, 75.0, 6.6), //
          (16.0, 75.0, 6.6),
          (-15.6, 84.0, 6.8),
          (15.6, 84.0, 6.8),
          (-12.0, 92.0, 6.6),
          (12.0, 92.0, 6.6), (-4.0, 93.0, 7.0), (4.0, 93.0, 7.0),
        ]);
    }
    return p;
  }

  /// 머리색을 머금은 부드러운 갈색 선.
  Color _lineOf(Color c) =>
      Color.lerp(_People._deep(c, .45), const Color(0xFF5E3A36), .55)!;

  Paint _dye(Color root, Color tip, double from, double to) => Paint()
    ..shader = ui.Gradient.linear(Offset(0, from), Offset(0, to), [root, tip]);

  /// 뿌리에서 끝으로 물드는 머리카락 한 덩이. 선은 얇고 머리색을 따른다.
  void _hair(
    Path p,
    _Cast k,
    double from,
    double to, {
    double shade = 0,
    bool fluffy = false,
  }) {
    // 동글동글 겹친 덩어리는 바깥 선만 남긴다.
    final edge = _line(_lineOf(k.root), fluffy ? 1.4 : .75);
    if (fluffy) _c.drawPath(p, edge);
    _c.drawPath(
      p,
      _dye(_People._deep(k.root, shade), _People._deep(k.tip, shade), from, to),
    );
    if (!fluffy) _c.drawPath(p, edge);
  }

  // ---- 귀와 뿔

  List<Path> _crestShapes(_Crest crest) => [
    for (final s in const [-1, 1])
      switch (crest) {
        _Crest.fox =>
          Path()
            ..moveTo(s * 2.8, 58)
            ..quadraticBezierTo(s * 7, 48, s * 13.6, 44.6)
            ..quadraticBezierTo(s * 18.4, 55, s * 15, 68)
            ..close(),
        _Crest.bear || _Crest.tiger =>
          Path()..addOval(
            Rect.fromCircle(center: Offset(s * 11.6, 57.4), radius: 5.2),
          ),
        _Crest.lop =>
          Path()
            ..moveTo(s * 5, 56)
            ..cubicTo(s * 12, 48, s * 22, 54, s * 22.5, 68)
            ..cubicTo(s * 23, 78, s * 19.5, 84, s * 16.5, 81)
            ..cubicTo(s * 14, 77, s * 16.5, 66, s * 10.5, 61)
            ..close(),
        _Crest.bat =>
          Path()
            ..moveTo(s * 9, 60)
            ..quadraticBezierTo(s * 13, 51, s * 22.5, 48.6)
            ..quadraticBezierTo(s * 20.6, 53, s * 22.4, 57)
            ..quadraticBezierTo(s * 18.6, 57, s * 18.4, 61.6)
            ..quadraticBezierTo(s * 15, 60.6, s * 12.6, 65)
            ..close(),
        _Crest.fin =>
          Path()
            ..moveTo(s * 11.4, 72)
            ..quadraticBezierTo(s * 16, 67, s * 23.5, 65)
            ..lineTo(s * 20.4, 71.4)
            ..lineTo(s * 23.4, 76)
            ..lineTo(s * 19, 78)
            ..lineTo(s * 19.4, 83.4)
            ..quadraticBezierTo(s * 14, 83, s * 11.4, 80)
            ..close(),
        _Crest.feather =>
          Path()
            ..moveTo(s * 11, 66)
            ..quadraticBezierTo(s * 17, 60, s * 23, 60.4)
            ..quadraticBezierTo(s * 19, 64, s * 21.5, 67)
            ..quadraticBezierTo(s * 17.4, 67.6, s * 19, 72)
            ..quadraticBezierTo(s * 14, 71.6, s * 11, 74)
            ..close(),
        _Crest.antler =>
          Path()
            ..moveTo(s * 6, 58)
            ..quadraticBezierTo(s * 7.6, 52, s * 7, 46.6)
            ..lineTo(s * 9.4, 50.6)
            ..quadraticBezierTo(s * 12.6, 48.6, s * 15, 44.6)
            ..quadraticBezierTo(s * 14.6, 50.6, s * 11, 53.6)
            ..lineTo(s * 16.6, 52.6)
            ..quadraticBezierTo(s * 13.6, 57, s * 10, 59)
            ..close(),
        _Crest.horn =>
          Path()
            ..moveTo(s * 7.4, 58.6)
            ..quadraticBezierTo(s * 9.6, 52.6, s * 14, 49.6)
            ..quadraticBezierTo(s * 14.4, 56, s * 12, 62)
            ..close(),
        _ =>
          Path()
            ..addOval(Rect.fromCircle(center: Offset(s * 15, 66), radius: 6.6)),
      },
  ];

  void _drawCrest(_Cast k) {
    if (k.crest == _Crest.none) return;
    final shapes = _crestShapes(k.crest);
    for (final (i, p) in shapes.indexed) {
      final s = i == 0 ? -1 : 1;
      switch (k.crest) {
        case _Crest.fox:
          _hair(p, k, 72, 48);
          _c.drawPath(
            Path()
              ..moveTo(s * 7, 58.4)
              ..quadraticBezierTo(s * 9, 53, s * 12.6, 50.4)
              ..quadraticBezierTo(s * 14.8, 56, s * 13.2, 63)
              ..close(),
            _fill(const Color(0xFFFFC9BC)),
          );
          for (final d in [0.0, 1.8]) {
            _c.drawLine(
              Offset(s * (8 + d), 60),
              Offset(s * (9.6 + d), 55.6),
              _line(const Color(0xCCFFFFFF), .9),
            );
          }
        case _Crest.bear || _Crest.tiger:
          _hair(p, k, 50, 74);
          _c.drawCircle(
            Offset(s * 11.6, 57.8),
            3,
            _fill(
              k.crest == _Crest.tiger
                  ? const Color(0xFFFFF0DC)
                  : const Color(0xFFE8B48C),
            ),
          );
        case _Crest.lop:
          _hair(p, k, 52, 86);
          _c.drawPath(
            Path()
              ..moveTo(s * 11, 56.6)
              ..cubicTo(s * 18, 54, s * 20.4, 64, s * 19.6, 74)
              ..quadraticBezierTo(s * 17.6, 64, s * 11, 56.6)
              ..close(),
            _fill(const Color(0xFFFFC2C4)),
          );
        case _Crest.ram:
          const horn = Color(0xFFD9B48A);
          _c.drawPath(p, _fill(horn));
          _c.drawPath(p, _line(const Color(0xFF8A5E40), .7));
          _c.drawArc(
            Rect.fromCircle(center: Offset(s * 15, 66), radius: 3.6),
            s > 0 ? 2.6 : -2.6,
            s * 4.4,
            false,
            _line(const Color(0xFF8A5E40), 1.1),
          );
          for (var n = 0; n < 6; n++) {
            final a = n * 1.05;
            _c.drawLine(
              Offset(s * 15 + math.cos(a) * 4.6, 66 + math.sin(a) * 4.6),
              Offset(s * 15 + math.cos(a) * 6.4, 66 + math.sin(a) * 6.4),
              _line(const Color(0x998A5E40), .7),
            );
          }
        case _Crest.bat:
          _c.drawPath(p, _dye(const Color(0xFF6A4A98), k.root, 48, 66));
          _c.drawPath(p, _line(const Color(0xFF2A2040), .7));
        case _Crest.fin:
          _c.drawPath(
            p,
            _dye(const Color(0xFFBFF7EE), const Color(0xFF57B8D8), 64, 84),
          );
          _c.drawPath(p, _line(const Color(0xFF2F7FA0), .6));
          for (final y in [69.0, 75.0, 80.0]) {
            _c.drawLine(
              Offset(s * 12.6, 75),
              Offset(s * 19, y),
              _line(const Color(0x992F7FA0), .6),
            );
          }
        case _Crest.feather:
          _hair(p, k, 58, 74);
        case _Crest.antler:
          _c.drawPath(
            p,
            _dye(const Color(0xFFF7E3BC), const Color(0xFFA87448), 45, 60),
          );
          _c.drawPath(p, _line(const Color(0xFF7A4E30), .6));
        case _Crest.horn:
          _c.drawPath(
            p,
            _dye(const Color(0xFFFFE8B8), const Color(0xFF8E2E34), 50, 62),
          );
          _c.drawPath(p, _line(const Color(0xFF5A1A22), .6));
        case _Crest.none:
          break;
      }
    }
  }

  // ---- 눈과 입

  void _eye(
    int s,
    _Cast k, {
    required bool closed,
    required bool sad,
    required bool angry,
  }) {
    _c.save();
    _c.translate(s * 6.9, 80.8);
    _softEye(
      s,
      iris: k.iris,
      glow: k.glow,
      skin: k.skin,
      slit: k.slit,
      size: k.eye.clamp(.84, 1.06),
      tilt: k.tilt * .45,
      // 화나면 노려보는 대신 눈을 반쯤 감고 삐친다.
      lid: angry ? 2.4 : k.lid * .6,
      closed: closed,
      sad: sad,
    );
    _c.restore();
  }

  /// 눈동자가 꽉 찬 동그란 눈. 원점이 눈 한가운데다.
  void _softEye(
    int s, {
    required Color iris,
    required Color glow,
    required Color skin,
    bool slit = false,
    double size = 1,
    double tilt = 0,
    double lid = 0,
    bool closed = false,
    bool sad = false,
  }) {
    const lash = Color(0xFF54342F);
    _c.save();
    _c.scale(s.toDouble(), 1);
    _c.rotate(tilt);
    if (closed) {
      final up = sad ? -1.0 : 1.0;
      _c.drawPath(
        Path()
          ..moveTo(-3.3, .9 * up)
          ..quadraticBezierTo(0, -2.9 * up, 3.5, 1.1 * up),
        _line(lash, 1.25),
      );
      if (!sad) {
        _c.drawLine(
          const Offset(3.3, .9),
          const Offset(4.4, 1),
          _line(lash, .8),
        );
      }
      _c.restore();
      return;
    }
    final h = 3.75 * size;
    const w = 3.35;
    final eye = Path()
      ..moveTo(-w, .4)
      ..cubicTo(-w, -h * 1.18, w, -h * 1.22, w, .2)
      ..cubicTo(w, h * .86, 1.9, h, 0, h)
      ..cubicTo(-1.9, h, -w, h * .86, -w, .4)
      ..close();
    _c.drawPath(eye, _fill(const Color(0xFFFFFBF6)));
    _c.save();
    _c.clipPath(eye);
    final ball = Rect.fromCenter(
      center: const Offset(.1, .1),
      width: 6.1,
      height: h * 2.1,
    );
    _c.drawOval(
      ball,
      _shade(ball, [
        _People._deep(iris, .12),
        Color.lerp(iris, glow, .6)!,
        glow,
      ]),
    );
    _c.drawOval(ball, _line(_People._deep(iris, .3).withValues(alpha: .8), .5));
    final pupil = _fill(_People._deep(iris, .58));
    if (slit) {
      _oval(.1, .1, .8, h * .5, pupil);
    } else {
      _oval(.1, 0, 1.45, h * .42, pupil);
    }
    // 아래쪽에 고인 밝은 빛과 위쪽의 옅은 그늘
    _oval(.1, h * .7, 2, h * .2, _fill(const Color(0x77FFFFFF)));
    _c.drawRect(
      Rect.fromLTRB(-5, -7, 5, -h * .58 + lid),
      _fill(const Color(0x33553040)),
    );
    if (lid > 0) {
      _c.drawRect(Rect.fromLTRB(-5, -7, 5, -h + lid), _fill(skin));
    }
    _c.restore();
    final top = -h + lid;
    _c.drawCircle(
      Offset(.1 - 1.25 * s, math.max(-h * .38, top + 1.3)),
      1.15,
      _fill(const Color(0xFFFFFFFF)),
    );
    _c.drawCircle(
      Offset(.1 + 1.2 * s, h * .42),
      .55,
      _fill(const Color(0xCCFFFFFF)),
    );
    if (lid > 1.2) {
      // 반쯤 감은 눈꺼풀
      _c.drawPath(
        Path()
          ..moveTo(-3.7, top + .5)
          ..quadraticBezierTo(0, top - .5, 4, top + .2),
        _line(lash, 1),
      );
    } else {
      _c.drawPath(
        Path()
          ..moveTo(-3.5, .3)
          ..cubicTo(-3.4, -h * 1.16 + lid, 3.2, -h * 1.24 + lid, 3.6, -.2)
          ..lineTo(4.2, -.9)
          ..cubicTo(3.5, -h * 1.62 + lid, -3.3, -h * 1.5 + lid, -3.5, .3)
          ..close(),
        _fill(lash),
      );
    }
    _c.restore();
  }

  void _castMouth(_Smile smile) {
    const lip = Color(0xFF8E4A46), inside = Color(0xFFE0787C);
    const tongue = Color(0xFFF7A6A4);
    void curve(double w, double y, double bend) => _c.drawPath(
      Path()
        ..moveTo(-w, y)
        ..quadraticBezierTo(0, y + bend, w, y),
      _line(lip, .85),
    );
    // 위쪽은 고양이 입술, 아래는 동그랗게 벌린 입
    void open(double w, double h, {bool fangs = false}) {
      const y = 84.2;
      final p = Path()
        ..moveTo(-w, y)
        ..quadraticBezierTo(-w * .5, y + 1.5, 0, y + .5)
        ..quadraticBezierTo(w * .5, y + 1.5, w, y)
        ..cubicTo(w * .96, y + h, -w * .96, y + h, -w, y)
        ..close();
      _c.drawPath(p, _fill(inside));
      _c.save();
      _c.clipPath(p);
      _oval(0, y + h * .82, w * .66, h * .34, _fill(tongue));
      _c.restore();
      _c.drawPath(p, _line(lip, .7));
      if (!fangs) return;
      for (final s in [-1, 1]) {
        _c.drawPath(
          Path()
            ..moveTo(s * w * .78, y + .6)
            ..lineTo(s * w * .36, y + 1.1)
            ..lineTo(s * w * .58, y + 2)
            ..close(),
          _fill(const Color(0xFFFFFFFF)),
        );
      }
    }

    switch (smile) {
      case _Smile.soft:
        curve(1.7, 85.2, 1.5);
      case _Smile.grin:
        open(2.9, 4.6);
      case _Smile.fang:
        open(3, 4.6, fangs: true);
      case _Smile.smug:
        open(2.4, 3.2, fangs: true);
      case _Smile.cat:
        for (final s in [-1, 1]) {
          _c.drawPath(
            Path()
              ..moveTo(0, 84.8)
              ..quadraticBezierTo(s * 1.3, 86.7, s * 2.7, 84.6),
            _line(lip, .85),
          );
        }
      case _Smile.flat:
        curve(1.2, 85.6, -.5);
      case _Smile.oh:
        _oval(0, 85.9, 1.2, 1.3, _fill(inside));
        _oval(0, 85.9, 1.2, 1.3, _line(lip, .65));
      case _Smile.wavy:
        _c.drawPath(
          Path()
            ..moveTo(-2, 85.7)
            ..quadraticBezierTo(-1, 84.5, 0, 85.5)
            ..quadraticBezierTo(1, 86.5, 2, 85.4),
          _line(lip, .85),
        );
    }
  }

  // ---- 조립

  void _rear(Customer c) {
    final k = _Cast.of(c);
    // 밤 배경에서 떠 보이게 얇은 흰 테두리만 두른다.
    final halo = _line(const Color(0xE6FFFFFF), 2.2);
    final nape = _nape(k.back), fringe = _fringe(k.cut);
    _headSpace(0);
    for (final p in [
      nape,
      fringe,
      _headShape(k.face),
      if (k.crest != _Crest.none) ..._crestShapes(k.crest),
      if (k.extra == _Extra.pompadour) _pompadour(),
      if (k.extra == _Extra.sage) _topknot(),
    ]) {
      _c.drawPath(p, halo);
    }
    if (k.extra == _Extra.sage) _hair(_topknot(), k, 44, 60);
    _hair(
      nape,
      k,
      62,
      k.back == 1 || k.back == 3 ? 92 : 112,
      shade: .13,
      fluffy: k.back == 7,
    );
    // 안쪽은 그늘
    _c.save();
    _c.clipPath(nape);
    _oval(0, 84, 13, 15, _fill(const Color(0x26603040)));
    if (k.back == 5 || k.back == 0) {
      for (final s in [-1, 1]) {
        for (final d in [0.0, 3.4]) {
          _c.drawPath(
            Path()
              ..moveTo(s * (13 + d * .4), 76)
              ..cubicTo(
                s * (17 + d),
                86,
                s * (12.5 + d),
                95,
                s * (16 + d),
                112,
              ),
            _line(_People._deep(k.root, .4).withValues(alpha: .45), .55),
          );
        }
      }
    }
    _c.restore();
  }

  Path _pompadour() => Path()
    ..moveTo(-12, 66)
    ..cubicTo(-19, 58, -15, 45, -2, 45)
    ..cubicTo(12, 44, 18, 54, 13, 63)
    ..cubicTo(10, 68, 3, 64, 0, 66)
    ..cubicTo(-4, 69, -9, 69, -12, 66)
    ..close();

  Path _topknot() => Path()
    ..addOval(
      Rect.fromCenter(center: const Offset(0, 50.5), width: 11, height: 10),
    );

  void _head(
    Customer c, {
    required bool eating,
    required bool happy,
    required bool angry,
    required bool blink,
    required bool wide,
  }) {
    final k = _Cast.of(c);
    final face = _headShape(k.face), fringe = _fringe(k.cut);
    _c.save();
    _headSpace(0);
    final behind = k.crest == _Crest.lop || k.crest == _Crest.ram;
    if (!behind) _drawCrest(k);
    if (k.face == 2 || k.cut == 8) {
      for (final s in [-1, 1]) {
        _oval(s * 12, 78.6, 2.1, 3.1, _fill(k.skin));
        _oval(s * 12, 78.6, 2.1, 3.1, _line(_edge, .5));
      }
    }
    _c.drawPath(face, _fill(k.skin));
    _c.save();
    _c.clipPath(face);
    _c.drawPath(
      fringe.shift(const Offset(0, 1.3)),
      _fill(const Color(0x30E0808A)),
    );
    if (k.extra == _Extra.mask || k.crest == _Crest.bear) {
      // 너구리 눈가의 짙은 털
      for (final s in [-1, 1]) {
        _oval(s * 6.8, 79.6, 5, 4.9, _fill(const Color(0x3DB87A54)));
      }
    }
    final drunk = k.extra == _Extra.tengu;
    for (final s in [-1, 1]) {
      _oval(
        s * 9.6,
        85,
        drunk ? 4 : 3.2,
        drunk ? 2.6 : 1.9,
        _fill(Color(drunk ? 0xBBFF7A70 : 0x66FF9AA0)),
      );
      for (final d in [-1.2, .2, 1.6]) {
        _c.drawLine(
          Offset(s * 9.6 + d, 84.2),
          Offset(s * 9.6 + d - .5, 85.6),
          _line(const Color(0x88F07A84), .5),
        );
      }
    }
    _c.restore();
    _c.drawPath(face, _line(_edge, .75));
    if (k.extra == _Extra.camellia) {
      for (final (x, y) in [
        (-3.0, 82.8),
        (-1.4, 83.8),
        (1.6, 83.0),
        (3.2, 83.8),
      ]) {
        _c.drawCircle(Offset(x, y), .4, _fill(const Color(0xFFD08A68)));
      }
    }

    // 입
    if (eating) {
      _oval(
        0,
        86,
        wide ? 1.9 : 1.2,
        wide ? 1.9 : 1,
        _fill(const Color(0xFFC2525A)),
      );
    } else if (angry) {
      _c.drawPath(
        Path()
          ..moveTo(-1.5, 86.2)
          ..quadraticBezierTo(0, 84.8, 1.5, 86.2),
        _line(const Color(0xFF8E4A46), .9),
      );
      final puff = Path();
      for (final (x, y, q) in [
        (16.6, 86.6, 1.9),
        (19.2, 85.4, 2.1),
        (19.6, 88.0, 1.7),
      ]) {
        puff.addOval(Rect.fromCircle(center: Offset(x, y), radius: q));
      }
      _c.drawPath(puff, _line(const Color(0xFF9A6258), 1.5));
      _c.drawPath(puff, _fill(const Color(0xFFFFFFFF)));
    } else {
      _castMouth(k.smile);
    }

    // 눈
    final still = k.extra == _Extra.sage;
    for (final s in [-1, 1]) {
      _eye(
        s,
        k,
        closed: eating || blink || still && !angry,
        sad: eating && !happy || blink,
        angry: angry,
      );
    }
    if (k.extra == _Extra.tired) {
      _c.drawPath(
        Path()
          ..moveTo(-8.6, 84)
          ..quadraticBezierTo(-6.4, 85, -4.2, 84.1),
        _line(const Color(0x998A6A8A), .7),
      );
    }
    if (drunk) {
      // 기다란 빨간 코
      final nose = Path()
        ..moveTo(-1.8, 79.6)
        ..quadraticBezierTo(-3.2, 84.4, 0, 85.2)
        ..quadraticBezierTo(3.2, 84.4, 1.8, 79.6)
        ..close();
      _c.drawPath(nose, _dye(k.skin, const Color(0xFFEE4A40), 78, 84));
      _c.drawPath(nose, _line(const Color(0xFFB04038), .5));
      _oval(-.8, 82.6, .7, .9, _fill(const Color(0x99FFFFFF)));
    } else {
      _c.drawLine(
        const Offset(.3, 82.7),
        const Offset(-.2, 83.2),
        _line(const Color(0xFFDDA090), .6),
      );
    }

    if (behind) _drawCrest(k);
    _hair(fringe, k, 64, 92, fluffy: k.cut == 7);
    if (k.cut == 7) {
      for (final (x, y, a) in const [
        (-11.4, 65.0, 2.6),
        (-5.6, 60.6, 3.0),
        (1.0, 58.8, 3.4),
        (7.4, 61.0, 3.8),
        (11.8, 67.0, 4.2),
        (-5.0, 68.4, 2.8),
        (2.4, 67.4, 3.6),
      ]) {
        _c.drawArc(
          Rect.fromCircle(center: Offset(x, y), radius: 2.9),
          a,
          3.6,
          false,
          _line(_People._deep(k.tip, .28).withValues(alpha: .6), .8),
        );
      }
    }
    _shine(fringe, k);
    _castBrows(k, angry);
    _extras(c, k);
    _c.restore();
    if (c.group != null) {
      _headSpace(0);
      _headband(0, 0);
    }
  }

  /// 정수리의 작은 빛 조각과 결 몇 가닥.
  void _shine(Path fringe, _Cast k) {
    _c.save();
    _c.clipPath(fringe);
    final strand = _line(_People._deep(k.root, .42).withValues(alpha: .5), .5);
    for (final (x, y) in [
      (-6.0, 72.0),
      (-2.4, 73.0),
      (3.4, 73.0),
      (7.4, 72.0),
    ]) {
      _c.drawPath(
        Path()
          ..moveTo(x * .34, 56)
          ..quadraticBezierTo(x * 1.06, 62, x, y),
        strand,
      );
    }
    final light = _line(
      Color.lerp(
        k.root,
        const Color(0xFFFFFFFF),
        .16 + k.root.computeLuminance() * .5,
      )!.withValues(alpha: .8),
      2.3,
    );
    for (final x
        in k.cut == 7 ? const <double>[] : const [-8.6, -5.4, -2.0, 3.2, 6.6]) {
      final y = 60.4 + x * x * .045;
      _c.drawLine(Offset(x, y), Offset(x * 1.16, y + 2.4), light);
    }
    if (k.extra == _Extra.stripes) {
      for (final (x, a) in [(-8.0, -.4), (-3.0, -.15), (3.0, .15), (8.0, .4)]) {
        _c.save();
        _c.translate(x, 57.6 + x.abs() * .32);
        _c.rotate(a);
        _c.drawPath(
          Path()
            ..moveTo(-1.5, -4)
            ..lineTo(1.5, -4)
            ..lineTo(0, 5)
            ..close(),
          _fill(const Color(0xFF6A3A22)),
        );
        _c.restore();
      }
    }
    _c.restore();
  }

  void _castBrows(_Cast k, bool angry) {
    final tilt = angry ? .3 : k.brow.clamp(-.5, .35);
    final sage = k.extra == _Extra.sage;
    final color = _lineOf(k.root).withValues(alpha: sage ? 0 : .85);
    for (final s in [-1, 1]) {
      // 양수면 안쪽이 내려간 씩씩한 눈썹, 음수면 처진 눈썹
      final inner = 74.2 + tilt * 1.8, outer = 74.4 - tilt * 1.6;
      _c.drawPath(
        Path()
          ..moveTo(s * 4.8, inner)
          ..quadraticBezierTo(s * 7, (inner + outer) / 2 - 1, s * 9.2, outer),
        _line(color, k.crest == _Crest.tiger ? 1.2 : .8),
      );
    }
  }

  void _extras(Customer c, _Cast k) {
    switch (k.extra) {
      case _Extra.none || _Extra.tired || _Extra.mask || _Extra.stripes:
        break;
      case _Extra.leaf:
        final leaf = Path()
          ..moveTo(-1, 54)
          ..cubicTo(-9, 50, -6, 42.5, 3, 43)
          ..cubicTo(8, 45, 6, 53, -1, 54)
          ..close();
        _c.drawPath(leaf, _fill(const Color(0xFF8CC65A)));
        _c.drawPath(leaf, _line(const Color(0xFF4A7A30), .6));
        _c.drawLine(
          const Offset(-1, 54),
          const Offset(3, 45),
          _line(const Color(0xFF4A7A30), .6),
        );
      case _Extra.snow:
        for (var i = 0; i < 3; i++) {
          final a = i * math.pi / 3;
          final d = Offset(math.cos(a), math.sin(a)) * 3.6;
          _c.drawLine(
            const Offset(9.4, 69) - d,
            const Offset(9.4, 69) + d,
            _line(const Color(0xFF5E9AE0), 1.9),
          );
          _c.drawLine(
            const Offset(9.4, 69) - d,
            const Offset(9.4, 69) + d,
            _line(const Color(0xFFFFFFFF), .9),
          );
        }
      case _Extra.camellia:
        for (var i = 0; i < 5; i++) {
          final a = i * math.pi * .4 - 1.2;
          final at = Offset(
            -10.4 + math.cos(a) * 2.9,
            66.6 + math.sin(a) * 2.9,
          );
          _c.drawCircle(at, 2.7, _fill(const Color(0xFFE8455A)));
          _c.drawCircle(at, 2.7, _line(const Color(0xFF9A2034), .45));
        }
        _c.drawCircle(const Offset(-10.4, 66.6), 1.7, _fill(_gold));
      case _Extra.goggles:
        _c.drawPath(
          Path()
            ..moveTo(-14.4, 65)
            ..quadraticBezierTo(0, 57.6, 14.4, 65),
          _line(const Color(0xFF5A3A28), 2.6),
        );
        for (final s in [-1, 1]) {
          final at = Offset(s * 5.4, 62);
          _c.drawCircle(at, 4.6, _fill(const Color(0xFFD9A24A)));
          _c.drawCircle(at, 3.4, _fill(const Color(0xFF7AD0E8)));
          _c.drawCircle(at, 4.6, _line(const Color(0xFF6A4020), .6));
          _c.drawLine(
            at + const Offset(-1.8, .4),
            at + const Offset(.6, -2),
            _line(const Color(0xDDFFFFFF), 1),
          );
        }
      case _Extra.glasses:
        for (final s in [-1, 1]) {
          final r = Rect.fromCenter(
            center: Offset(s * 6.9, 81.2),
            width: 10.6,
            height: 8.8,
          );
          _round(r, 3.6, _fill(const Color(0x22D8F2FF)));
          _round(r, 3.6, _line(const Color(0xFF7A3E2A), .75));
        }
        _c.drawLine(
          const Offset(-1.6, 80.6),
          const Offset(1.6, 80.6),
          _line(const Color(0xFF7A3E2A), .75),
        );
      case _Extra.ribbon:
        for (final s in [-1, 1]) {
          _ribbon(s * 13.8, 64.5, .85, const Color(0xFFE8607A));
        }
        // 그렁그렁한 눈물
        for (final s in [-1, 1]) {
          _oval(s * 10.2, 83.6, 1, 1.3, _fill(const Color(0xCCBDEBFF)));
        }
      case _Extra.shell:
        final shell = Path()
          ..moveTo(-10.4, 72)
          ..cubicTo(-16, 68, -12, 63, -9.6, 64)
          ..cubicTo(-6, 63, -4.6, 69, -10.4, 72)
          ..close();
        _c.drawPath(shell, _fill(const Color(0xFFFFD0DC)));
        _c.drawPath(shell, _line(const Color(0xFFC87A94), .6));
        for (final x in [-12.0, -9.8, -7.8]) {
          _c.drawLine(
            const Offset(-10.4, 71.6),
            Offset(x, 65.4),
            _line(const Color(0xFFC87A94), .45),
          );
        }
      case _Extra.pompadour:
        final p = _pompadour();
        _hair(p, k, 50, 72);
        _c.save();
        _c.clipPath(p);
        for (final d in [0.0, 4.0, 8.0]) {
          _c.drawPath(
            Path()
              ..moveTo(-13 + d, 65)
              ..cubicTo(-15 + d, 54 + d * .4, -2, 48 + d * .7, 12, 54 + d * .8),
            _line(_People._deep(k.root, .5).withValues(alpha: .6), .7),
          );
        }
        _oval(-3, 49.4, 7, 1.5, _fill(const Color(0x88FFFFFF)));
        _c.restore();
        // 뺨의 반창고와 귀걸이
        _c.save();
        _c.translate(-8.4, 84);
        _c.rotate(-.5);
        _round(
          Rect.fromCenter(center: Offset.zero, width: 6, height: 2.4),
          1,
          _fill(const Color(0xFFF7E0B8)),
        );
        _c.drawLine(
          const Offset(-.9, -1),
          const Offset(-.9, 1),
          _line(const Color(0xFFC89A68), .5),
        );
        _c.restore();
        _c.drawCircle(const Offset(12.6, 82.4), 1.2, _fill(_gold));
      case _Extra.sage:
        const white = Color(0xFFFBFBFF), edge = Color(0xFF9AA6C6);
        _round(const Rect.fromLTWH(-4.6, 53.4, 9.2, 2.2), 1, _fill(_red));
        void tuft(Path p) {
          _c.drawPath(p, _dye(white, k.tip, 82, 108));
          _c.drawPath(p, _line(edge, .5));
        }
        tuft(
          Path()
            ..moveTo(-5, 88)
            ..cubicTo(-5, 97, -2, 104, .6, 109)
            ..cubicTo(3, 103, 5, 96, 5, 88)
            ..quadraticBezierTo(0, 90.6, -5, 88)
            ..close(),
        );
        for (final s in [-1, 1]) {
          // 길게 늘어진 눈썹과 콧수염
          tuft(
            Path()
              ..moveTo(s * 3, 73)
              ..quadraticBezierTo(s * 9, 69.6, s * 13, 75)
              ..quadraticBezierTo(s * 15, 80, s * 13.4, 86)
              ..quadraticBezierTo(s * 12.6, 78, s * 9.6, 75)
              ..quadraticBezierTo(s * 6, 73, s * 3, 75)
              ..close(),
          );
          tuft(
            Path()
              ..moveTo(0, 84)
              ..quadraticBezierTo(s * 4, 82.6, s * 7, 86)
              ..quadraticBezierTo(s * 9, 90, s * 8.4, 95)
              ..quadraticBezierTo(s * 6, 88, 0, 85.6)
              ..close(),
          );
        }
      case _Extra.tengu:
        // 머리에 묶은 넥타이
        final band = Path()
          ..moveTo(-14.2, 69)
          ..quadraticBezierTo(0, 61.6, 14.2, 69);
        _c.drawPath(band, _line(const Color(0xFF3A4A8A), 3.7));
        _c.drawPath(band, _line(const Color(0xFF6A84D8), 2.7));
        final tail = Path()
          ..moveTo(13, 68)
          ..lineTo(18.5, 73.6)
          ..lineTo(17, 83.6)
          ..lineTo(13.4, 80)
          ..close();
        _c.drawPath(tail, _fill(const Color(0xFF6A84D8)));
        _c.drawPath(tail, _line(const Color(0xFF3A4A8A), .6));
    }
  }

  // ---- 기모노

  void _kimono(Color cloth) {
    final inner = Path()
      ..moveTo(-6.6, 89.5)
      ..lineTo(0, 104)
      ..lineTo(6.6, 89.5)
      ..quadraticBezierTo(0, 95, -6.6, 89.5)
      ..close();
    _c.drawPath(inner, _fill(const Color(0xFFFFF6EA)));
    void collar(int s, Color color) {
      final p = Path()
        ..moveTo(s * 5.4, 88.4)
        ..lineTo(s * 9.6, 91)
        ..lineTo(s * -3.4, 112)
        ..lineTo(s * -6, 108)
        ..close();
      _c.drawPath(p, _fill(color));
      _c.drawPath(p, _line(_People._deep(cloth, .5), .5));
    }

    collar(-1, _People._deep(cloth, .22));
    collar(1, _People._up(cloth, .3));
    final obi = Path()
      ..moveTo(-15, 110.5)
      ..lineTo(15, 110.5)
      ..lineTo(16, 121)
      ..lineTo(-16, 121)
      ..close();
    _c.drawPath(obi, _fill(const Color(0xFFF3CF7A)));
    _c.drawPath(obi, _line(const Color(0xFFA87434), .6));
    _c.drawLine(
      const Offset(-15.4, 115.5),
      const Offset(15.4, 115.5),
      _line(_red, 1.3),
    );
    for (final (x, y) in [(-15.0, 102.0), (14.6, 100.0), (12.0, 107.0)]) {
      _star(Offset(x, y), 2.2, const Color(0xAAFFF2D0));
    }
  }
}
