@echo off
cd /d "%~dp0"
where godot >nul 2>&1
if not errorlevel 1 (
  godot --path "%~dp0game"
  exit /b
)
for /r "%LOCALAPPDATA%\Microsoft\WinGet\Packages" %%G in (Godot_v*-stable_win64.exe) do (
  "%%~fG" --path "%~dp0game"
  exit /b
)
echo Godot not found. Install with winget install --id GodotEngine.GodotEngine --exact
pause
