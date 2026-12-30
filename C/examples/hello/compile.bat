@echo off
rem Compila hello.c: sale HELLO.ARP / Compiles hello.c: you get HELLO.ARP
cd /d "%~dp0"
call ..\..\arcc.bat HELLO.ARP hello.c
pause
