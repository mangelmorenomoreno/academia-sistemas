@echo off
setlocal
set "ACT=%~1"
if not defined ACT set "ACT=todas"
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0herramientas\curso.ps1" -Modo Verificar -Actividad "%ACT%"
exit /b %ERRORLEVEL%
