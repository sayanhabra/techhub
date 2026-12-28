@echo off
setlocal
cd /d "%~dp0..\flutter_app"
echo [TechHub+ Beta] Running INTERNAL Tester Debug Build...
call flutter run --flavor internal --dart-define=INTERNAL_TESTING=true
exit /b %errorlevel%
