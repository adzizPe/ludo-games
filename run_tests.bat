@echo off
setlocal
cd /d "%~dp0" || exit /b 1
call flutter test --coverage
if errorlevel 1 goto gagal
call dart tools\stress.dart 300
if errorlevel 1 goto gagal
echo Cakupan di "%CD%\coverage\lcov.info"
exit /b 0
:gagal
set "code=%errorlevel%"
echo Pemeriksaan gagal. Periksa pesan di atas dan jalankan flutter doctor -v. 1>&2
exit /b %code%
