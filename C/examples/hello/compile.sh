#!/bin/sh
# Compila hello.c: sale HELLO.ARP / Compiles hello.c: you get HELLO.ARP
cd "$(dirname "$0")"
sh ../../arcc.sh HELLO.ARP hello.c
