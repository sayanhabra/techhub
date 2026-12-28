@echo off
setlocal
cd /d "%~dp0..\flutter_app"
if not defined JAVA_TOOL_OPTIONS (
  set "TMP_DIR=%~dp0..\.gradle_tmp"
  if not exist "%TMP_DIR%" mkdir "%TMP_DIR%"
  set "TEMP=%TMP_DIR%"
  set "TMP=%TMP_DIR%"
  set "JAVA_TOOL_OPTIONS=-Djava.io.tmpdir=%TMP_DIR%"
)
echo [TechHub+] Building PRODUCTION Release AAB...
call flutter build appbundle --release --flavor production --dart-define=INTERNAL_TESTING=false
if errorlevel 1 exit /b %errorlevel%
echo [TechHub+] Output: flutter_app\build\app\outputs\bundle\productionRelease\app-production-release.aab
exit /b 0
