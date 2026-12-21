@echo off
setlocal
cd /d "%~dp0"
call dart tools/bootstrap.dart || goto gagal
call flutter pub get || goto gagal
call dart format lib test integration_test tools || goto gagal
call flutter analyze || goto gagal
call flutter test --coverage || goto gagal
call flutter build apk --debug || goto gagal
echo APK siap di build\app\outputs\flutter-apk\app-debug.apk
pause
exit /b 0
:gagal
echo Periksa log di atas dan jalankan flutter doctor -v
pause
exit /b 1
