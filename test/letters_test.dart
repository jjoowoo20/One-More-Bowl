import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:ramen/art/letters.dart';

void main() {
  test('게임에 나오는 글자를 모두 미리 받는다', () {
    final quoted = RegExp(r"'((?:[^'\\]|\\.)*)'");
    final missing = <String>{};
    for (final f in Directory('lib').listSync(recursive: true)) {
      if (f is! File || !f.path.endsWith('.dart')) continue;
      for (final line in f.readAsLinesSync()) {
        if (line.trimLeft().startsWith('//')) continue;
        for (final m in quoted.allMatches(line)) {
          missing.addAll(
            m[1]!.split('').where((c) {
              return c.codeUnitAt(0) > 127 && !letters.contains(c);
            }),
          );
        }
      }
    }
    expect(missing, isEmpty, reason: 'lib/art/letters.dart에 더해 주세요');
  });
}
