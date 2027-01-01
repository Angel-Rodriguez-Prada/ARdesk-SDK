@echo off
rem Assembles PROGRAM.ASM: you get PROGRAM.ARP, to copy to the MSX, into the
rem folder of an ARdesk group (for example, UTILIDAD).
rem It needs sjasmplus (https://github.com/z00m128/sjasmplus) in the PATH.
cd /d "%~dp0"
sjasmplus --nologo --inc=..\INCLUDE --raw=PROGRAM.ARP --lst=PROGRAM.LST PROGRAM.ASM
if errorlevel 1 if exist PROGRAM.ARP del PROGRAM.ARP
pause
