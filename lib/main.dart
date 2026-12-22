import 'package:azurium_ui/azurium_ui.dart' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app/game.dart';
export 'app/game.dart' show Game;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final preferences = SharedPreferences.getInstance();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(
    MaterialApp(
      title: 'Ludo Games',
      theme: ThemeData(fontFamily: ui.family, colorSchemeSeed: ui.ocean),
      debugShowCheckedModeBanner: false,
      home: Game(await preferences,
          dailyLogin: true,
          adsEnabled:
              kReleaseMode && defaultTargetPlatform == TargetPlatform.android,
          checkUpdate: () => const MethodChannel('com.games.ludogames/play')
              .invokeMethod<bool>('available'),
          openStore: () => const MethodChannel('com.games.ludogames/play')
              .invokeMethod<bool>('store')),
    ),
  );
}
