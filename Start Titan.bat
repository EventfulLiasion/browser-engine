@echo off
setlocal
cd /d "%~dp0"
if exist "%~dp0Titan.Desktop.exe" (
  start "" "%~dp0Titan.Desktop.exe"
  exit /b 0
)
where dotnet >nul 2>nul
if errorlevel 1 (
  echo The desktop source build requires the .NET 10 SDK.
  echo For a ready-to-run build, download the latest Windows ZIP from the repository Releases page.
  echo The TypeScript demo can be started separately with Run-TitanWeb.bat.
  pause
  exit /b 1
)
dotnet run --project "Titan.Desktop/Titan.Desktop.csproj"
if errorlevel 1 pause
