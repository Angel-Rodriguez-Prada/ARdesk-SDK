@echo off
rem ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
rem MIT License: see the file LICENSE-PROG.
rem
rem Hace otra vez la libreria, de src\ a lib\ (solo si se cambia) / Builds the
rem library again, from src\ to lib\ (only if you change it). SDCC in the PATH.
setlocal
rem (el cd, antes de delayed: con ella, un ! en la ruta se pierde)
cd /d "%~dp0src" || exit /b 1
setlocal enabledelayedexpansion
where sdasz80 >nul 2>nul || goto nosdcc
if not exist ..\lib md ..\lib
if exist ..\lib\ardesk.lib del ..\lib\ardesk.lib
set RELS=
for %%F in (*.s) do (
    sdasz80 -o "..\lib\%%~nF.rel" "%%F" || exit /b 1
    if not "%%~nF"=="crt0" set "RELS=!RELS! %%~nF.rel"
)
cd ..\lib
sdar -rc ardesk.lib %RELS% || exit /b 1
del %RELS%
for %%F in (ardesk.lib) do echo %%F: %%~zF bytes
exit /b 0
:nosdcc
echo SDCC? It must be in the PATH: https://sdcc.sourceforge.net
exit /b 2
