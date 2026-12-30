#!/bin/sh
# Compila puzzle.c: sale PUZZLE.ARP / Compiles puzzle.c: you get PUZZLE.ARP
cd "$(dirname "$0")"
sh ../../arcc.sh PUZZLE.ARP puzzle.c
