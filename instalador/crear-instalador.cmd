@echo off
rem Compila la version de escritorio y crea Para subir\familink-instalador.exe
chcp 65001 >nul
if not exist R:\app subst R: "%USERPROFILE%\Desktop\RedSocialFamiliar"
cd /d R:\app
call C:\dev\flutter\bin\flutter.bat build windows --release
if errorlevel 1 exit /b 1
powershell -NoProfile -ExecutionPolicy Bypass -File R:\instalador\empaquetar.ps1
if errorlevel 1 exit /b 1
echo INSTALADOR-LISTO
