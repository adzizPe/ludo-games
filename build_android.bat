@echo off
setlocal
cd /d "%~dp0" || exit /b 1
call dart tools\bootstrap.dart
if errorlevel 1 goto gagal
call flutter pub get
if errorlevel 1 goto gagal
call dart format lib test integration_test tools
if errorlevel 1 goto gagal
call flutter analyze
if errorlevel 1 goto gagal
call flutter test --coverage
if errorlevel 1 goto gagal
call flutter build apk --debug
if errorlevel 1 goto gagal
echo APK di "%CD%\build\app\outputs\flutter-apk\app-debug.apk"
exit /b 0
:gagal
set "code=%errorlevel%"
echo Pemeriksaan gagal. Periksa pesan di atas dan jalankan flutter doctor -v. 1>&2
exit /b %code%
