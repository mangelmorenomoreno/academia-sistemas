@echo off
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0herramientas\curso.ps1" -Modo Preparar
exit /b %ERRORLEVEL%
