@echo off
setlocal
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0herramientas\laboratorio.ps1" -Modo Preparar
exit /b %ERRORLEVEL%
