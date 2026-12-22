@echo off
setlocal
cd /d "%~dp0" || exit /b 1
call dart tools\bootstrap.dart
if errorlevel 1 goto gagal
pushd packages\azurium_ui
call flutter pub get
if errorlevel 1 goto gagal
pushd example
call flutter pub get
if errorlevel 1 goto gagal
popd
call flutter analyze --no-pub
if errorlevel 1 goto gagal
call flutter test --no-pub
if errorlevel 1 goto gagal
popd
call flutter pub get
if errorlevel 1 goto gagal
call dart format --output=none --set-exit-if-changed lib test tools integration_test packages/azurium_ui/lib packages/azurium_ui/test packages/azurium_ui/example/lib
if errorlevel 1 goto gagal
call flutter analyze
if errorlevel 1 goto gagal
call run_tests.bat
if errorlevel 1 goto gagal
call python tools\check_audio.py
if errorlevel 1 goto gagal
echo Pemeriksaan selesai.
exit /b 0
:gagal
set "code=%errorlevel%"
echo Pemeriksaan gagal. Periksa pesan di atas dan jalankan flutter doctor -v. 1>&2
exit /b %code%
