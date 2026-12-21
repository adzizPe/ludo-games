import 'dart:io';

void main() {
  if (!File('lib/main.dart').existsSync()) {
    throw StateError('Jalankan dari root ludo-games.');
  }
  if (Directory('android').existsSync()) {
    if (!File('android/app/src/main/AndroidManifest.xml').existsSync()) {
      throw StateError('Folder android tidak lengkap. Periksa sebelum melanjutkan.');
    }
    return;
  }
  final temp = Directory.systemTemp.createTempSync('azurium_');
  try {
    final output = Process.runSync('flutter', [
      'create', '--platforms=android', '--no-pub',
      '--org', 'com.azuriumdigitalstudio', '--project-name', 'ludo_azurium',
      temp.path,
    ], runInShell: Platform.isWindows);
    stdout.write(output.stdout);
    stderr.write(output.stderr);
    if (output.exitCode != 0) throw StateError('flutter create gagal');
    final source = Directory('${temp.path}/android');
    for (final entry in source.listSync(recursive: true, followLinks: false)) {
      if (entry is! File) continue;
      final destination = File('android${entry.path.substring(source.path.length)}');
      destination.parent.createSync(recursive: true);
      entry.copySync(destination.path);
    }
    if (!Platform.isWindows && File('android/gradlew').existsSync()) {
      Process.runSync('chmod', ['+x', 'android/gradlew']);
    }
    final manifest = File('android/app/src/main/AndroidManifest.xml');
    manifest.writeAsStringSync(manifest.readAsStringSync().replaceAll(
      'android:label="ludo_azurium"', 'android:label="Ludo Games"'));
  } finally {
    temp.deleteSync(recursive: true);
  }
}
