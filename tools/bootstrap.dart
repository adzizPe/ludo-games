import 'dart:io';

const applicationId = 'com.games.ludogames';
const launcherName = 'Ludo Games';

void validateHost(String root) {
  final gradle = [
    for (final suffix in ['.kts', '']) File('$root/app/build.gradle$suffix'),
  ].singleWhere((file) => file.existsSync()).readAsStringSync();
  final activity = File(
    '$root/app/src/main/kotlin/com/games/ludogames/MainActivity.kt',
  );
  final manifest = File('$root/app/src/main/AndroidManifest.xml');
  for (final key in ['applicationId', 'namespace']) {
    if (!RegExp(
      '$key\\s*(?:=\\s*)?"${RegExp.escape(applicationId)}"',
    ).hasMatch(gradle)) {
      throw StateError('$key harus $applicationId');
    }
  }
  if (!activity.readAsLinesSync().contains('package $applicationId') ||
      !manifest.readAsStringSync().contains('android:label="$launcherName"')) {
    throw StateError('Periksa MainActivity dan label peluncur.');
  }
}

void installLauncher(String root) {
  final main = '$root/app/src/main';
  final manifest = File('$main/AndroidManifest.xml');
  var xml = manifest.readAsStringSync();
  if (!xml.contains('android:icon="@mipmap/ic_launcher"')) {
    throw StateError('Periksa android:icon di manifest.');
  }
  if (!xml.contains('android:roundIcon=')) {
    xml = xml.replaceFirst('android:icon=',
        'android:roundIcon="@mipmap/ic_launcher"\n        android:icon=');
  }
  manifest.writeAsStringSync(xml);
  for (final density in ['mdpi', 'hdpi', 'xhdpi', 'xxhdpi', 'xxxhdpi']) {
    final path = 'mipmap-$density/ic_launcher.png';
    final target = File('$main/res/$path');
    target.parent.createSync(recursive: true);
    File('packages/azurium_ui/launcher/res/$path').copySync(target.path);
  }
  for (final folder in ['drawable', 'drawable-v21']) {
    File('$main/res/$folder/launch_background.xml').writeAsStringSync(
        '<shape xmlns:android="http://schemas.android.com/apk/res/android">\n'
        '    <solid android:color="@color/launch_blue" />\n'
        '</shape>\n');
  }
  File('$main/res/values/launch_colors.xml').writeAsStringSync('''
<resources>
    <color name="launch_blue">#062694</color>
</resources>
''');
  final adaptive = File('$main/res/mipmap-anydpi-v26/ic_launcher.xml');
  adaptive.parent.createSync(recursive: true);
  adaptive.writeAsStringSync('''
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@color/launch_blue" />
    <foreground>
        <inset android:drawable="@drawable/launcher_art" android:inset="15%" />
    </foreground>
</adaptive-icon>
''');
  final art = File('$main/res/drawable-xxxhdpi/launcher_art.png');
  art.parent.createSync(recursive: true);
  File('packages/azurium_ui/launcher/master.png').copySync(art.path);
  final splashIcon = File('$main/res/drawable-v31/launch_icon.xml');
  splashIcon.parent.createSync(recursive: true);
  splashIcon.writeAsStringSync('''
<inset xmlns:android="http://schemas.android.com/apk/res/android"
    android:inset="15%" android:drawable="@mipmap/ic_launcher" />
''');
  for (final variant in ['values', 'values-night']) {
    final styles = File('$main/res/$variant/styles.xml');
    final base = styles
        .readAsStringSync()
        .replaceAll('?android:colorBackground', '@color/launch_blue');
    styles.writeAsStringSync(base);
    final modern = File('$main/res/$variant-v31/styles.xml');
    modern.parent.createSync(recursive: true);
    modern.writeAsStringSync(base.replaceFirst(
        '@drawable/launch_background</item>',
        '''@drawable/launch_background</item>
        <item name="android:windowSplashScreenBackground">@color/launch_blue</item>
        <item name="android:windowSplashScreenIconBackgroundColor">@color/launch_blue</item>
        <item name="android:windowSplashScreenAnimatedIcon">@drawable/launch_icon</item>'''));
  }
}

void main() {
  if (!File('lib/main.dart').existsSync()) {
    throw StateError('Jalankan dari root ludo-games.');
  }
  if (Directory('android').existsSync()) {
    validateHost('android');
    installLauncher('android');
    return;
  }
  final temp = Directory.systemTemp.createTempSync('azurium_');
  try {
    final output = Process.runSync(
        'flutter',
        [
          'create',
          '--platforms=android',
          '--no-pub',
          '--org',
          'com.games',
          '--project-name',
          'ludogames',
          '--android-language',
          'kotlin',
          temp.path,
        ],
        runInShell: Platform.isWindows);
    stdout.write(output.stdout);
    stderr.write(output.stderr);
    if (output.exitCode != 0) throw StateError('flutter create gagal');
    final source = Directory('${temp.path}/android');
    final manifest = File('${source.path}/app/src/main/AndroidManifest.xml');
    manifest.writeAsStringSync(
      manifest
          .readAsStringSync()
          .replaceFirst(
            'android:label="ludogames"',
            'android:label="$launcherName" android:usesCleartextTraffic="false"',
          )
          .replaceFirst(
              '<activity', '<activity android:screenOrientation="portrait"'),
    );
    validateHost(source.path);
    installLauncher(source.path);
    for (final entry in source.listSync(recursive: true, followLinks: false)) {
      if (entry is! File) continue;
      final destination = File(
        'android${entry.path.substring(source.path.length)}',
      );
      destination.parent.createSync(recursive: true);
      entry.copySync(destination.path);
    }
    if (!Platform.isWindows && File('android/gradlew').existsSync()) {
      Process.runSync('chmod', ['+x', 'android/gradlew']);
    }
  } finally {
    temp.deleteSync(recursive: true);
  }
}
