#!/bin/sh
# Compila tasks.c: sale TASKS.ARP / Compiles tasks.c: you get TASKS.ARP
cd "$(dirname "$0")"
sh ../../arcc.sh TASKS.ARP tasks.c
