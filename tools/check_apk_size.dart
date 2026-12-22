import 'dart:io';

const requiredAbis = ['arm64-v8a', 'armeabi-v7a', 'x86_64'];
const apkLimit = 50000000;

bool checkApks(Directory directory, void Function(String) report) {
  var valid = true;
  for (final abi in requiredAbis) {
    final file = File('${directory.path}/app-$abi-release.apk');
    if (!file.existsSync()) {
      valid = false;
      report('HILANG ${file.path}');
      continue;
    }
    final bytes = file.lengthSync();
    final ok = bytes > 0 && bytes < apkLimit;
    report(
      '${ok ? "OK" : "GAGAL"} ${file.path}  $bytes byte  '
      '${(bytes / 1e6).toStringAsFixed(3)} MB  ${(bytes / 1048576).toStringAsFixed(3)} MiB',
    );
    if (!ok) valid = false;
  }
  return valid;
}

void main() {
  if (!checkApks(Directory('build/app/outputs/flutter-apk'), stdout.writeln)) {
    stderr.writeln(
      'Setiap APK wajib ada dan berukuran 1 sampai ${apkLimit - 1} byte.',
    );
    exitCode = 1;
  }
}
