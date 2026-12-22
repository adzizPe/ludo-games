@echo off
setlocal
cd /d "%~dp0" || exit /b 1
call check_quality.bat
if errorlevel 1 goto gagal
call dart tools\stress.dart 10000
if errorlevel 1 goto gagal
call flutter build apk --release --split-per-abi
if errorlevel 1 goto gagal
call dart tools\check_apk_size.dart
if errorlevel 1 goto gagal
call python tools\inspect_apk.py
if errorlevel 1 goto gagal
echo APK internal di "%CD%\build\app\outputs\flutter-apk"
exit /b 0
:gagal
set "code=%errorlevel%"
echo Pemeriksaan gagal. Periksa pesan di atas dan jalankan flutter doctor -v. 1>&2
exit /b %code%
