@echo off
title Download Capora Release APK
cd /d "%~dp0"
if not exist "apk" mkdir "apk"
echo Downloading capora-release.apk into "%~dp0apk\capora-release.apk" ...
powershell -NoProfile -Command "Invoke-WebRequest -Uri 'https://github.com/demo-socs/25BIT105/releases/latest/download/capora-release.apk' -OutFile '%~dp0apk\capora-release.apk'"
if %ERRORLEVEL% EQU 0 (
    echo Download complete: %~dp0apk\capora-release.apk
    explorer "%~dp0apk"
) else (
    echo Download failed. Make sure the GitHub Actions workflow 'Build Capora Release APK' has finished successfully.
)
pause
