import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import '../tools/check_apk_size.dart';

void main() {
  test('Missing, empty, below budget and exact limit', () {
    final dir = Directory.systemTemp.createTempSync('ludo_size');
    addTearDown(() => dir.deleteSync(recursive: true));
    final lines = <String>[];
    bool check() => checkApks(dir, lines.add);
    expect(check(), isFalse);
    for (final abi in requiredAbis) {
      File('${dir.path}/app-$abi-release.apk').writeAsBytesSync([1]);
    }
    final apk = File(
      '${dir.path}/app-arm64-v8a-release.apk',
    ).openSync(mode: FileMode.write);
    try {
      expect(check(), isFalse);
      apk.truncateSync(49999999);
      expect(check(), isTrue);
      apk.truncateSync(50000000);
      expect(check(), isFalse);
      expect(lines.join(), contains('50000000 byte'));
    } finally {
      apk.closeSync();
    }
  });
}
