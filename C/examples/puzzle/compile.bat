@echo off
rem Compila puzzle.c: sale PUZZLE.ARP / Compiles puzzle.c: you get PUZZLE.ARP
cd /d "%~dp0"
call ..\..\arcc.bat PUZZLE.ARP puzzle.c
pause
