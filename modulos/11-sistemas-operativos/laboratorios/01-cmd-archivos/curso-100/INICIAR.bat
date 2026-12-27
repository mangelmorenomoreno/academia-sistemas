@echo off
setlocal
call "%~dp0PREPARAR.bat"
if errorlevel 1 (
  echo No se pudo preparar el curso.
  pause
  exit /b 2
)
set "CMD_CURSO=%~dp0"
set "PATH=%~dp0;%PATH%"
start "" "%~dp0index.html"
cd /d "%~dp0trabajo\001"
echo.
echo ACADEMIA SISTEMAS -- Curso CMD
echo Usa VERIFICAR 001 para comprobar la primera actividad.
echo Escribe IR 003 para abrir la actividad 003.
echo IR y VERIFICAR son ayudas del curso, no comandos propios de Windows.
echo.
cmd.exe /k
