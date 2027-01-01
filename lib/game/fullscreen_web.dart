import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:web/web.dart' as web;

bool _asked = false;

/// 휴대폰에서 처음 누를 때 전체 화면으로 바꾸고 가로로 눕힌다.
/// 아이폰처럼 지원하지 않는 브라우저에서는 그대로 둔다.
Future<void> goFullscreen() async {
  if (_asked) return;
  _asked = true;
  try {
    final page = web.document.documentElement;
    if (page == null || !page.has('requestFullscreen')) return;
    await page.requestFullscreen().toDart;
    final turn = web.window.screen.orientation as JSObject;
    if (!turn.has('lock')) return;
    await turn
        .callMethod<JSPromise<JSAny?>>('lock'.toJS, 'landscape'.toJS)
        .toDart;
  } catch (_) {
    // 거절당해도 게임은 그대로 할 수 있다.
  }
}
