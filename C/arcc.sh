#!/bin/sh
# ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
# MIT License: see the file LICENSE-PROG.
#
# Compila un programa de ARdesk en C / Compiles an ARdesk program in C:
#     sh arcc.sh PROGRAM.ARP one.c [two.c ...] [other.rel] [other.lib]
# SDCC, en el PATH / SDCC must be in the PATH. SDCC_FLAGS y SDCC_LINK:
# opciones de más / more options, to compile and to link. Lo de en medio
# (.asm, .map...), en / What the compiler makes, in: tmp-PROGRAM/
set -e
HERE=$(cd "$(dirname "$0")" && pwd)
LIB=$HERE/lib                           # (en el paquete, lib/; en el
[ -f "$LIB/ardesk.lib" ] || LIB=$HERE/../build/sdk-c/lib    # repositorio, build/)
LIB=${ARDESK_LIB:-$LIB}
usage() { echo "arcc.sh PROGRAM.ARP one.c [two.c ...] [other.rel] [other.lib]" >&2; exit 2; }
[ $# -ge 2 ] || usage
# (el primero se borra antes de hacerlo otra vez: que no sea un fuente)
case "$1" in *.[Aa][Rr][Pp]) ;; *) usage ;; esac
[ -f "$LIB/ardesk.lib" ] || { echo "lib/ardesk.lib? Run buildlib.sh" >&2; exit 2; }
command -v sdcc >/dev/null || { echo "SDCC? It must be in the PATH: https://sdcc.sourceforge.net" >&2; exit 2; }
ARP=$1; shift
N=$(basename "$ARP"); N=${N%.*}
T=$(dirname "$ARP")/tmp-$N
rm -rf "$T"; rm -f "$ARP"; mkdir -p "$T"
k=$#                                    # cada .c, compilado, en su sitio
while [ $k -gt 0 ]; do
    f=$1; shift
    case "$f" in
    *.c) r="$T/$(basename "$f" .c).rel"
         [ ! -f "$r" ] || r="$T/$k-$(basename "$r")"    # (dos con el mismo nombre)
         sdcc -mz80 $SDCC_FLAGS -I"$HERE/include" -c -o "$r" "$f"
         f=$r ;;
    esac
    set -- "$@" "$f"
    k=$((k - 1))
done
# (crt0, el primero: el programa empieza en 0100h; las variables, detrás del
# código. La cabecera está en la dirección 0: el binario entero es el .ARP)
sdcc -mz80 $SDCC_LINK --no-std-crt0 --code-loc 0x0100 --data-loc 0 -o "$T/$N.ihx" "$LIB/crt0.rel" "$@" "$LIB/ardesk.lib"
# ¿Cabe? El programa y sus variables, hasta C000h. Con SDCC 3.6.0, las
# direcciones del mapa vuelven a empezar en 64 KB: las variables de los .rel,
# también sumadas
hex() { echo $((0x$(tr -d '\r' < "$T/$N.map" | awk -v s="$1" '$2 == s { print $1; exit }'))); }
END=$(($(hex s__HEAP) + $(hex l__HEAP)))
VARS=0
for f in "$@"; do
    case "$f" in *.rel)
        for v in $(tr -d '\r' < "$f" | awk '$1 == "A" && ($2 == "_DATA" || $2 == "_INITIALIZED") { print $4 }'); do
            VARS=$((VARS + 0x$v))
        done ;;
    esac
done
if [ $VARS -gt 49152 ] || [ $END -gt 49152 ] || [ $END -lt $(hex s__DATA) ]; then
    echo "$ARP: too big. The program and its variables must end before C000h" >&2
    exit 1
fi
makebin -p -s 65536 "$T/$N.ihx" "$ARP"
echo "$ARP: $(wc -c < "$ARP") bytes"
