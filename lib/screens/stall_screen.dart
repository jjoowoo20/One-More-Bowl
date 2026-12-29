import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../art/layout.dart';
import '../art/stall_painter.dart';
import '../game/ramen_day.dart';

class StallScreen extends StatefulWidget {
  const StallScreen({super.key, required this.day, this.speed = 1});

  final RamenDay day;
  final double speed;

  @override
  State<StallScreen> createState() => _StallScreenState();
}

class _StallScreenState extends State<StallScreen>
    with SingleTickerProviderStateMixin {
  final _hand = Hand();
  final _frame = ValueNotifier(0);
  late final Ticker _ticker;
  Duration _last = Duration.zero;
  int? _pointer;
  double _scale = 1;

  RamenDay get _day => widget.day;

  @override
  void initState() {
    super.initState();
    PaintingBinding.instance.systemFonts.addListener(StallPainter.forgetText);
    _ticker = createTicker((now) {
      final dt = (now - _last).inMicroseconds / 1e6;
      _last = now;
      // 창이 가려졌다 돌아와도 그동안의 시간은 흐르지 않는다.
      _day.tick(math.min(dt, .1) * widget.speed);
      if (_day.phase == Phase.over) _hand.held = Held.nothing;
      _frame.value++;
    })
      ..start();
  }

  @override
  void dispose() {
    PaintingBinding.instance.systemFonts
        .removeListener(StallPainter.forgetText);
    _ticker.dispose();
    _frame.dispose();
    super.dispose();
  }

  void _down(PointerDownEvent e) {
    if (_pointer != null) return;
    _pointer = e.pointer;
    final at = _hand.at = e.localPosition / _scale;
    if (_day.phase != Phase.open) {
      if (Stall.button.contains(at)) _day.start();
      return;
    }
    if (Stall.noodles.contains(at)) {
      _hand.held = Held.rawNoodles;
    } else if (Stall.bowl.contains(at)) {
      if (!_day.bowl.isEmpty) _hand.held = Held.bowl;
    } else if (Stall.broth.contains(at)) {
      _day.pouring = true;
    } else if (Stall.scallion.contains(at)) {
      _day.addScallion();
    } else {
      final pot = _potAt(at);
      if (pot != null && _day.lift(pot, at.dy)) _hand.held = Held.strainer;
    }
  }

  void _move(PointerMoveEvent e) {
    if (e.pointer != _pointer) return;
    _hand.at = e.localPosition / _scale;
    _day.strainer?.moveTo(_hand.at.dy);
  }

  void _up(PointerUpEvent e) {
    if (e.pointer != _pointer) return;
    final at = e.localPosition / _scale;
    switch (_hand.held) {
      case Held.nothing:
        break;
      case Held.rawNoodles:
        final pot = _potAt(at);
        if (pot != null) _day.addNoodles(pot);
      case Held.strainer:
        if (Stall.bowl.contains(at)) {
          _day.dropInBowl();
        } else if (Stall.trash.contains(at)) {
          _day.tossNoodles();
        } else {
          _day.putBack();
        }
      case Held.bowl:
        if (Stall.trash.contains(at)) {
          _day.tossBowl();
        } else {
          for (var i = 0; i < _day.seats.length; i++) {
            if (Stall.seat(i).contains(at)) _day.serve(i);
          }
        }
    }
    _release();
  }

  void _cancel(PointerCancelEvent e) {
    if (e.pointer != _pointer) return;
    _day.putBack();
    _release();
  }

  void _release() {
    _day.pouring = false;
    _hand.held = Held.nothing;
    _pointer = null;
  }

  int? _potAt(Offset at) {
    for (var i = 0; i < _day.pots.length; i++) {
      if (Stall.pot(i, _day.pots.length).contains(at)) return i;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final ratio = MediaQuery.devicePixelRatioOf(context);
    return Scaffold(
      backgroundColor: Colors.black,
      body: LayoutBuilder(
        builder: (context, box) {
          final fit = math.min(
              box.maxWidth / Stall.width, box.maxHeight / Stall.height);
          // 도트 크기가 고르도록 실제 픽셀의 정수배로 맞춘다.
          final whole = (fit * ratio).floor() / ratio;
          _scale = whole > 0 ? whole : fit;
          return Center(
            child: Listener(
              behavior: HitTestBehavior.opaque,
              onPointerDown: _down,
              onPointerMove: _move,
              onPointerUp: _up,
              onPointerCancel: _cancel,
              child: CustomPaint(
                key: const Key('stall'),
                size: Size(Stall.width, Stall.height) * _scale,
                painter: StallPainter(_day, _hand, _frame),
              ),
            ),
          );
        },
      ),
    );
  }
}
