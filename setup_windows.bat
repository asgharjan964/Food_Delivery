@echo off
cd /d "%~dp0"
where flutter >nul 2>&1
if errorlevel 1 (echo Flutter SDK not found on PATH. Install Flutter first. & exit /b 1)
if not exist android\gradlew.bat (
  call flutter create --platforms=android,web --project-name foodrush .
  if errorlevel 1 exit /b 1
)
call flutter pub get
if errorlevel 1 exit /b 1
echo Setup complete. Run flutter run to start demo mode.
