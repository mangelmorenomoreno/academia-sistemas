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
echo Para cambiar de actividad, usa la ruta indicada en la pagina.
echo.
cmd.exe /k
