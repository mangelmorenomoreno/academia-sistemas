@echo off
setlocal EnableExtensions DisableDelayedExpansion
set "n=%~1"
if not defined n goto uso
if not "%n:~3,1%"=="" goto uso
for /f "delims=0123456789" %%a in ("%n%") do goto uso
set "id=00%n%"
set "id=%id:~-3%"
set /a numero=1%id%-1000 >nul
if errorlevel 1 goto uso
if %numero% LSS 1 goto uso
if %numero% GTR 100 goto uso
set "dest=%id%"
if %numero% GEQ 91 set "dest=proyecto"
if not exist "%~dp0trabajo\%dest%\" (
    echo No existe la carpeta de trabajo. Abre INICIAR.bat primero.
    exit /b 2
)
endlocal & cd /d "%~dp0trabajo\%dest%" && echo Actividad %id% - Carpeta preparada.
exit /b %ERRORLEVEL%
:uso
echo Uso: IR 003   ^(actividad del 001 al 100^)
exit /b 2
