import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

import '../art/fx.dart';
import '../art/layout.dart';
import '../art/portraits.dart';
import '../art/stall_painter.dart';
import '../game/balance.dart';
import '../game/campaign.dart';
import '../game/ramen_day.dart';
import '../game/snack_day.dart';
import '../game/fullscreen.dart';
import '../game/sound.dart';

class StallScreen extends StatefulWidget {
  const StallScreen({
    super.key,
    required this.game,
    this.speed = 1,
    this.sound,
  });

  final Campaign game;
  final double speed;
  final StallSound? sound;

  @override
  State<StallScreen> createState() => _StallScreenState();
}

class _StallScreenState extends State<StallScreen>
    with SingleTickerProviderStateMixin {
  final _hand = Hand();
  late final _fx = Fx(widget.sound ?? StallSound());
  final _frame = ValueNotifier(0);
  late final Ticker _ticker;
  late final AppLifecycleListener _life;
  Duration _last = Duration.zero;
  int? _pointer;

  /// 불판의 차슈를 누른 곳. 그대로 떼면 뒤집고, 끌면 집는다.
  Offset? _meatPress;
  double _scale = 1;

  /// 도전 모드에서 불 위를 문지르는 중인 손.
  Offset? _stroke;
  Shaker? _shaker;
  bool _stroked = false;

  Campaign get _game => widget.game;
  RamenDay get _day => _game.day;

  @override
  void initState() {
    super.initState();
    Portraits.load();
    StallPainter.loadLetters();
    PaintingBinding.instance.systemFonts.addListener(StallPainter.forgetText);
    // 다른 탭이나 창으로 가면 음악도 쉰다.
    _life = AppLifecycleListener(onHide: _fx.sound.hush);
    HardwareKeyboard.instance.addHandler(_key);
    _ticker = createTicker((now) {
      final dt = (now - _last).inMicroseconds / 1e6;
      _last = now;
      // 창이 가려졌다 돌아와도 그동안의 시간은 흐르지 않는다.
      _game.tick(math.min(dt, .1) * widget.speed);
      _fx.tick(math.min(dt, .1), _game);
      if (_game.stage != Stage.day || _day.finished) _hand.held = Held.nothing;
      _frame.value++;
    })..start();
  }

  @override
  void dispose() {
    PaintingBinding.instance.systemFonts.removeListener(
      StallPainter.forgetText,
    );
    HardwareKeyboard.instance.removeHandler(_key);
    _life.dispose();
    _ticker.dispose();
    _frame.dispose();
    super.dispose();
  }

  /// Esc로도 나갈지 묻는 창을 여닫는다.
  bool _key(KeyEvent e) {
    if (e is! KeyDownEvent || e.logicalKey != LogicalKeyboardKey.escape) {
      return false;
    }
    if (_game.stage == Stage.chapters || _game.stage == Stage.challengeMenu) {
      _game.toTitle();
    } else {
      _game.leaving ? _game.stay() : _game.askLeave();
    }
    return true;
  }

  void _hover(PointerHoverEvent e) => _hand
    ..at = e.localPosition / _scale
    ..mouse = true;

  void _down(PointerDownEvent e) {
    _hand.mouse = e.kind == PointerDeviceKind.mouse;
    if (_pointer != null) return;
    _pointer = e.pointer;
    final at = _hand.at = e.localPosition / _scale;
    if (Stall.speaker.contains(at)) {
      _fx.sound.muted = !_fx.sound.muted;
      return;
    }
    if (_game.leaving) {
      if (Stall.stayButton.contains(at)) _game.stay();
      if (Stall.leaveButton.contains(at)) _game.toTitle();
      return;
    }
    if (_game.canLeave && Stall.home.contains(at)) return _game.askLeave();
    if (_game.stage == Stage.challenge) return _snackDown(at);
    if (_game.stage != Stage.day) return _menu(at);
    if (_day.finished) return;
    if (Stall.fever.contains(at)) {
      _day.startFever();
      return;
    }
    final r = _day.runner;
    if (r != null) {
      final spot = Stall.runner(r.seat, _day.seats.length, r.k);
      if (Rect.fromCenter(
        center: spot,
        width: _hand.mouse ? 58 : 76,
        height: _hand.mouse ? 66 : 82,
      ).contains(at)) {
        _day.catchRunner();
        return;
      }
    }
    final count = _day.seats.length;
    if (at.dy < 111) {
      for (var i = 0; i < count; i++) {
        if (Stall.seat(i, count).contains(at) && _day.talk(i)) return;
      }
      if (Stall.cat(count).contains(at)) _day.callIn();
      return;
    }
    final grill = _day.rules.chashu;
    if (grill && Stall.grill.contains(at)) {
      if (!_day.placeMeat()) _meatPress = at;
    } else if (Stall.noodles(grill: grill).contains(at)) {
      _hand.held = Held.rawNoodles;
    } else if (Stall.bowl.contains(at)) {
      if (!_day.bowl.isEmpty) _hand.held = Held.bowl;
    } else if (Stall.pour.contains(at)) {
      _day.pouring = true;
    } else if (Stall.broth.contains(at)) {
      _day.addSauce(
        _day.rules.miso && Stall.miso.contains(at) ? Soup.miso : Soup.shoyu,
      );
    } else if (_day.rules.egg && Stall.egg.contains(at)) {
      _day.addEgg();
    } else if (Stall.scallion.contains(at)) {
      _day.addScallion();
    } else {
      final pot = _potAt(at);
      if (pot != null && _day.lift(pot, at.dy)) _hand.held = Held.strainer;
    }
  }

  // ---- 도전 모드

  void _snackDown(Offset at) {
    final s = _game.fight!;
    if (Stall.surface.contains(at)) {
      _stroke = at;
      _stroked = false;
      _shaker = switch (s.food) {
        Food.friedRice => Shaker(7, at.dy),
        Food.okonomiyaki => Shaker(12, at.dx),
        Food.takoyaki => null,
      };
      return;
    }
    if (at.dy < Stall.counterTop && Stall.boss.contains(at)) {
      s.parry();
      return;
    }
    if (Stall.snackTrash.contains(at)) return s.throwAway();
    for (final (i, item) in s.food.left.indexed) {
      if (Stall.snackLeft(i).contains(at)) s.add(item);
    }
    for (final (i, item) in s.food.right.indexed) {
      if (Stall.snackRight(i).contains(at)) s.add(item);
    }
  }

  void _snackMove(Offset at) {
    final s = _game.fight, from = _stroke;
    if (s == null || from == null) return;
    _stroke = at;
    if ((at - from).distance > .5) {
      _stroked = _stroked || (at - from).distance > 3;
    }
    // 불 위로 끌어 올리면 접시를 든다. 다시 내리면 놓는다.
    _hand.carrying = s.dish.canServe && at.dy < Stall.counterTop - 8;
    if (_hand.carrying) return;
    switch (s.food) {
      case Food.friedRice:
        if (_shaker!.moveTo(at.dy)) {
          _stroked = true;
          s.toss();
        }
      case Food.okonomiyaki:
        if (!s.dish.poured && _shaker!.moveTo(at.dx)) {
          _stroked = true;
          s.stir();
        }
      case Food.takoyaki:
        for (var i = 0; i < 6; i++) {
          if (_near(Stall.hole(i), from, at) < 13) s.flip(i);
        }
    }
  }

  /// 점에서 손이 지나간 선분까지의 거리.
  static double _near(Offset p, Offset a, Offset b) {
    final d = b - a, n = d.distanceSquared;
    final k = n == 0
        ? 0.0
        : (((p - a).dx * d.dx + (p - a).dy * d.dy) / n).clamp(0.0, 1.0);
    return (p - (a + d * k)).distance;
  }

  void _snackUp(Offset at) {
    final s = _game.fight!;
    if (_hand.carrying) {
      if (Stall.boss.contains(at) || Stall.boss.contains(_hand.shown)) {
        s.serve();
      }
    } else if (_stroke != null && !_stroked) {
      // 가볍게 누르면 뒤집는다.
      if (s.food == Food.okonomiyaki) s.flip(0);
      if (s.food == Food.takoyaki) {
        for (var i = 0; i < 6; i++) {
          if ((Stall.hole(i) - at).distance < 15) s.flip(i);
        }
      }
    }
  }

  void _menu(Offset at) {
    final left = Stall.leftButton.contains(at);
    final right = Stall.rightButton.contains(at);
    switch (_game.stage) {
      case Stage.title:
        if (Stall.titleMain.contains(at)) return _game.openChapters();
        if (Stall.titleChallenge.contains(at)) _game.openChallenge();
      case Stage.chapters:
        if (Stall.menuBack.contains(at)) return _game.toTitle();
        for (var n = 1; n <= Balance.lastDay; n++) {
          if (Stall.chapter(n).contains(at)) return _game.startChapter(n);
        }
      case Stage.night:
        if (Stall.nextButton.contains(at)) _game.nextDay();
        for (final (i, g) in _game.offers.indexed) {
          if (Stall.shopRow(i).contains(at)) _game.buy(g);
        }
      case Stage.failed:
        if (left) _game.retry();
        if (right) _game.newGame();
      case Stage.ending:
        if (Stall.button.contains(at)) _game.toTitle();
      case Stage.challengeMenu:
        if (Stall.menuBack.contains(at)) return _game.toTitle();
        for (final food in Food.values) {
          if (Stall.foodCard(food.index).contains(at)) _game.startFight(food);
        }
      case Stage.challengeOver:
        if (left) _game.startFight(_game.fight!.food);
        if (right) _game.openChallenge();
      case Stage.day || Stage.challenge:
        break;
    }
  }

  void _move(PointerMoveEvent e) {
    if (e.pointer != _pointer) return;
    _hand.at = e.localPosition / _scale;
    if (_game.stage == Stage.challenge) return _snackMove(_hand.at);
    _day.strainer?.moveTo(_hand.at.dy);
    final press = _meatPress;
    if (press != null && (_hand.at - press).distance > 5) {
      _meatPress = null;
      if (_day.liftMeat()) _hand.held = Held.meat;
    }
  }

  void _up(PointerUpEvent e) {
    if (e.pointer != _pointer) return;
    final at = _hand.at = e.localPosition / _scale;
    // 손가락은 손끝이나, 그 위에 그려진 물건 중 하나만 닿아도 놓는다.
    bool over(Rect r) => r.contains(at) || r.contains(_hand.shown);
    if (!_hand.mouse) goFullscreen();
    if (_game.stage == Stage.challenge) {
      _snackUp(at);
      return _release();
    }
    switch (_hand.held) {
      case Held.nothing:
        if (_meatPress != null) _day.flipMeat();
      case Held.meat:
        if (over(Stall.bowl)) {
          _day.dropMeatInBowl();
        } else if (over(Stall.trash)) {
          _day.tossMeat();
        } else {
          _day.putBackMeat();
        }
      case Held.rawNoodles:
        final pot = _potAt(at) ?? _potAt(_hand.shown);
        if (pot != null) _day.addNoodles(pot);
      case Held.strainer:
        if (over(Stall.bowl)) {
          _day.dropInBowl();
        } else if (over(Stall.trash)) {
          _day.tossNoodles();
        } else {
          _day.putBack();
        }
      case Held.bowl:
        if (over(Stall.trash)) {
          _day.tossBowl();
        } else {
          for (var i = 0; i < _day.seats.length; i++) {
            if (over(Stall.seat(i, _day.seats.length))) _day.serve(i);
          }
        }
    }
    _release();
  }

  void _cancel(PointerCancelEvent e) {
    if (e.pointer != _pointer) return;
    _day
      ..putBack()
      ..putBackMeat();
    _release();
  }

  void _release() {
    _game.fight?.pouring = false;
    _stroke = null;
    _hand.carrying = false;
    _day.pouring = false;
    _hand.held = Held.nothing;
    _pointer = null;
    _meatPress = null;
  }

  int? _potAt(Offset at) {
    for (var i = 0; i < _day.pots.length; i++) {
      if (Stall.pot(i, _day.pots.length).contains(at)) return i;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: LayoutBuilder(
        builder: (context, box) {
          // 휴대폰을 세로로 들면 화면을 눕혀서 꽉 채운다.
          final phone =
              defaultTargetPlatform == TargetPlatform.android ||
              defaultTargetPlatform == TargetPlatform.iOS;
          final sideways = phone && box.maxHeight > box.maxWidth;
          if (sideways) box = box.flipped;
          _scale = math.min(
            box.maxWidth / Stall.width,
            box.maxHeight / Stall.height,
          );
          final stall = Center(
            child: Listener(
              behavior: HitTestBehavior.opaque,
              onPointerHover: _hover,
              onPointerDown: _down,
              onPointerMove: _move,
              onPointerUp: _up,
              onPointerCancel: _cancel,
              child: CustomPaint(
                key: const Key('stall'),
                size: Size(Stall.width, Stall.height) * _scale,
                painter: StallPainter(_game, _hand, _fx, _frame),
              ),
            ),
          );
          return sideways ? RotatedBox(quarterTurns: 1, child: stall) : stall;
        },
      ),
    );
  }
}
