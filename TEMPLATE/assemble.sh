#!/bin/sh
# Assembles PROGRAM.ASM: you get PROGRAM.ARP, to copy to the MSX, into the
# folder of an ARdesk group (for example, UTILIDAD). It needs sjasmplus
# (https://github.com/z00m128/sjasmplus).
cd "$(dirname "$0")"
sjasmplus --nologo --inc=../INCLUDE --raw=PROGRAM.ARP --lst=PROGRAM.LST PROGRAM.ASM || { rm -f PROGRAM.ARP; exit 1; }
