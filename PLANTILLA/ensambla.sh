#!/bin/sh
# Ensambla PROGRAMA.ASM: sale PROGRAMA.ARP, para copiar al MSX, en la carpeta
# de un grupo de ARdesk (por ejemplo, UTILIDAD). Hace falta sjasmplus
# (https://github.com/z00m128/sjasmplus).
cd "$(dirname "$0")"
sjasmplus --nologo --inc=../INCLUDE --raw=PROGRAMA.ARP --lst=PROGRAMA.LST PROGRAMA.ASM || { rm -f PROGRAMA.ARP; exit 1; }
