@echo off
rem Ensambla PROGRAMA.ASM: sale PROGRAMA.ARP, para copiar al MSX, en la
rem carpeta de un grupo de ARdesk (por ejemplo, UTILIDAD).
rem Hace falta sjasmplus (https://github.com/z00m128/sjasmplus), en el PATH.
cd /d "%~dp0"
sjasmplus --nologo --inc=..\INCLUDE --raw=PROGRAMA.ARP --lst=PROGRAMA.LST PROGRAMA.ASM
if errorlevel 1 if exist PROGRAMA.ARP del PROGRAMA.ARP
pause
