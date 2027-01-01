@echo off
rem ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
rem MIT License: see the file LICENSE-PROG.
rem
rem Compila un programa de ARdesk en C / Compiles an ARdesk program in C:
rem     arcc.bat PROGRAM.ARP one.c [two.c ...] [other.rel] [other.lib]
rem SDCC, en el PATH / SDCC must be in the PATH. SDCC_FLAGS y SDCC_LINK:
rem opciones de mas / more options, to compile and to link.
setlocal
set "HERE=%~dp0"
set "LIBDIR=%HERE%lib"
if not "%ARDESK_LIB%"=="" set "LIBDIR=%ARDESK_LIB%"
if "%~2"=="" goto usage
rem (el primero se borra antes de hacerlo otra vez: que no sea un fuente)
if /i not "%~x1"==".arp" goto usage
if not exist "%LIBDIR%\ardesk.lib" goto nolib
where sdcc >nul 2>nul || goto nosdcc
set "ARP=%~f1"
set "NAME=%~n1"
set "WORK=%~dp1tmp-%~n1"
if exist "%ARP%" del "%ARP%"
if exist "%WORK%" rd /s /q "%WORK%"
md "%WORK%" || exit /b 1
set RELS=
set NUM=0
:next
shift
if "%~1"=="" goto link
if /i "%~x1"==".c" goto compile
set RELS=%RELS% "%~1"
goto next
:compile
set /a NUM+=1
set "REL=%WORK%\%~n1.rel"
if exist "%REL%" set "REL=%WORK%\%NUM%-%~n1.rel"
sdcc -mz80 %SDCC_FLAGS% -I"%HERE%include" -c -o "%REL%" "%~1" || exit /b 1
set RELS=%RELS% "%REL%"
goto next
:link
sdcc -mz80 %SDCC_LINK% --no-std-crt0 --code-loc 0x0100 --data-loc 0 -o "%WORK%\%NAME%.ihx" "%LIBDIR%\crt0.rel" %RELS% "%LIBDIR%\ardesk.lib" || exit /b 1
rem Cabe? El programa y sus variables, hasta C000h. Con SDCC 3.6.0, las
rem direcciones del mapa vuelven a empezar en 64 KB: las variables de los
rem .rel, tambien sumadas
set END=
for /f "usebackq tokens=1,2" %%A in ("%WORK%\%NAME%.map") do (
    if "%%B"=="s__HEAP" set /a END=0x%%A
    if "%%B"=="s__DATA" set /a DATA=0x%%A
)
set VARS=0
for %%R in (%RELS%) do if /i "%%~xR"==".rel" for /f "usebackq tokens=1,2,4" %%A in (%%R) do (
    if "%%A %%B"=="A _DATA" set /a VARS+=0x%%C
    if "%%A %%B"=="A _INITIALIZED" set /a VARS+=0x%%C
)
if %VARS% gtr 49152 goto toobig
if %END% gtr 49152 goto toobig
if %END% lss %DATA% goto toobig
makebin -p -s 65536 "%WORK%\%NAME%.ihx" "%ARP%" || exit /b 1
for %%F in ("%ARP%") do echo %%~nxF: %%~zF bytes
exit /b 0
:toobig
echo %ARP%: too big. The program and its variables must end before C000h
exit /b 1
:usage
echo arcc.bat PROGRAM.ARP one.c [two.c ...] [other.rel] [other.lib]
exit /b 2
:nolib
echo lib\ardesk.lib? Run buildlib.bat
exit /b 2
:nosdcc
echo SDCC? It must be in the PATH: https://sdcc.sourceforge.net
exit /b 2
