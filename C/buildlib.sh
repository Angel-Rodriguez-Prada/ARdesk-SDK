#!/bin/sh
# ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
# MIT License: see the file LICENSE-PROG.
#
# Compila la librería (crt0.rel y ardesk.lib) / Builds the library again:
#     sh buildlib.sh [carpeta / folder]
# En / Into: lib/ (en el repositorio, build/sdk-c/lib). SDCC (sdasz80, sdar),
# en el PATH / must be in the PATH.
set -e
AQUI=$(cd "$(dirname "$0")" && pwd)
SAL=$AQUI/../build/sdk-c/lib
[ -d "$AQUI/lib" ] && SAL=$AQUI/lib
SAL=${1:-$SAL}
mkdir -p "$SAL"
SAL=$(cd "$SAL" && pwd)
cd "$AQUI/src"
rm -f "$SAL"/*.rel "$SAL/ardesk.lib"
RELS=
for f in *.s; do
    n=${f%.s}
    sdasz80 -o "$SAL/$n.rel" "$f"
    [ "$n" = crt0 ] || RELS="$RELS $n.rel"
done
cd "$SAL"
sdar -rc ardesk.lib $RELS
rm -f $RELS
echo "ardesk.lib: $(wc -c < ardesk.lib) bytes"
