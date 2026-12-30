@echo off
rem Compila tasks.c: sale TASKS.ARP / Compiles tasks.c: you get TASKS.ARP
cd /d "%~dp0"
call ..\..\arcc.bat TASKS.ARP tasks.c
pause
