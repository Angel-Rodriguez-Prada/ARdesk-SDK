;; ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
;; MIT License: see the file LICENSE-PROG.
;;
;; fblock.s - AR_LoadBlock, AR_SaveBlock: un fichero, a un bloque y de un
;; bloque, a trozos: el DOS no lee ni escribe en un segmento.

        .module ar_fblock
        .include "ar.inc"
        .globl  _ar_result, _ar_block_move, _ar_block_fits
        .globl  _ar_blk, _ar_pos, _ar_buf, _ar_size, _ar_write

PIECE           = 1024                  ; (un divisor de 16384)
E_FIN           = 6

        .area   _DATA
piece:  .ds     PIECE
file:   .ds     1
end:    .ds     4                       ; (guardar) hasta dónde

        .area   _CODE
_AR_LoadBlock::                         ; (ruta, bloque) -> los bytes leídos
        call    begin
        ld      hl, (_ar_blk)           ; (sin memoria: AR_NewBlock no la pidió)
        inc     hl
        ld      a, (hl)
        cp      a, #1
        ld      a, #2                   ; AR_ERR_MEMORY
        jr      C, no_bytes
        xor     a, a
        inc     a                       ; (A = 1: solo leer; al bloque)
        ld      (_ar_write), a
        SIS     SIS_F_ABRE
        jr      C, no_bytes
        ld      a, b
        ld      (file), a
1$:
        ld      hl, (_ar_pos)           ; ¿queda sitio?
        ld      de, (_ar_pos + 2)
        ld      bc, #PIECE
        add     hl, bc
        jr      NC, 2$
        inc     de
2$:
        call    _ar_block_fits
        jr      C, 3$
        call    whole
        ld      a, (file)
        ld      b, a
        ld      de, #piece
        SIS     SIS_F_LEE
        jr      C, 4$
        ld      (_ar_size), hl
        call    _ar_block_move
        jr      NC, 1$
        jr      5$
4$:
        cp      a, #E_FIN
        scf
        jr      NZ, 5$
3$:                                     ; (todo leído, o lleno)
        call    close
        xor     a, a
        call    _ar_result
        ld      hl, (_ar_pos)
        ld      de, (_ar_pos + 2)
        ret
5$:
        call    close                   ; (conserva AF)
no_bytes:
        call    _ar_result
        ld      hl, #0
        ld      e, l
        ld      d, h
        ret

_AR_SaveBlock::                         ; (ruta, bloque, cuántos) -> el error
        ld      hl, #6
        add     hl, sp
        ld      de, #end
        ld      bc, #4
        ldir
        call    begin
        push    de
        ld      hl, (end)
        ld      de, (end + 2)
        call    _ar_block_fits          ; (antes de crear el fichero)
        pop     de
        jp      C, _ar_result
        xor     a, a
        ld      (_ar_write), a
        SIS     SIS_F_CREA
        jp      C, _ar_result
        ld      a, b
        ld      (file), a
1$:
        call    whole
        ld      hl, (end)               ; lo que queda, PIECE como mucho
        ld      de, (_ar_pos)
        or      a, a
        sbc     hl, de
        ex      de, hl                  ; (DE: lo de abajo)
        ld      hl, (end + 2)
        ld      bc, (_ar_pos + 2)
        sbc     hl, bc
        ld      a, h
        or      a, l
        jr      NZ, 2$
        ld      a, d
        or      a, e
        jr      Z, 3$
        ld      hl, #PIECE
        or      a, a
        sbc     hl, de
        jr      C, 2$
        ld      (_ar_size), de
2$:
        ld      hl, (_ar_size)
        push    hl
        call    _ar_block_move
        pop     hl
        jr      C, 4$
        ld      a, (file)
        ld      b, a
        ld      de, #piece
        SIS     SIS_F_ESCRIBE
        jr      NC, 1$
4$:
        call    close
        jp      _ar_result
3$:
        ld      a, (file)               ; (al cerrarlo también puede fallar)
        ld      b, a
        SIS     SIS_F_CIERRA
        jp      _ar_result

;; Los dos primeros parámetros de quien llama: DE = la ruta, y el bloque;
;; desde el principio de él
begin:
        ld      hl, #4
        add     hl, sp
        ld      e, (hl)
        inc     hl
        ld      d, (hl)
        inc     hl
        ld      a, (hl)
        inc     hl
        ld      h, (hl)
        ld      l, a
        ld      (_ar_blk), hl
        ld      hl, #0
        ld      (_ar_pos), hl
        ld      (_ar_pos + 2), hl
        ret
whole:                                  ; PIECE bytes, en piece
        ld      hl, #piece
        ld      (_ar_buf), hl
        ld      hl, #PIECE
        ld      (_ar_size), hl
        ret
close:                                  ; (conserva AF)
        push    af
        ld      a, (file)
        ld      b, a
        SIS     SIS_F_CIERRA
        pop     af
        ret
