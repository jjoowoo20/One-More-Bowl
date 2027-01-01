// 라멘 그릇 로고를 아이콘 파일로 굽는다.
// 실행: flutter test tool/make_icons.dart
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:ramen/art/stall_painter.dart';

void main() {
  testWidgets('아이콘 굽기', (tester) async {
    Future<Uint8List> bake(
      int size, {
      bool back = true,
      bool full = false,
    }) async {
      final recorder = ui.PictureRecorder();
      paintLogo(ui.Canvas(recorder), size.toDouble(), back: back, full: full);
      final image = await recorder.endRecording().toImage(size, size);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      return data!.buffer.asUint8List();
    }

    await tester.runAsync(() async {
      Future<void> save(String path, Future<Uint8List> png) async =>
          File(path).writeAsBytesSync(await png);
      await save('web/favicon.png', bake(64, back: false));
      for (final size in [192, 512]) {
        await save('web/icons/Icon-$size.png', bake(size));
        await save('web/icons/Icon-maskable-$size.png', bake(size, full: true));
      }
      // ico는 머리말 뒤에 png를 그대로 붙이면 된다.
      final png = await bake(256);
      final head = ByteData(22)
        ..setUint16(2, 1, Endian.little)
        ..setUint16(4, 1, Endian.little)
        ..setUint16(10, 1, Endian.little)
        ..setUint16(12, 32, Endian.little)
        ..setUint32(14, png.length, Endian.little)
        ..setUint32(18, 22, Endian.little);
      File(
        'windows/runner/resources/app_icon.ico',
      ).writeAsBytesSync([...head.buffer.asUint8List(), ...png]);
    });
  });
}
