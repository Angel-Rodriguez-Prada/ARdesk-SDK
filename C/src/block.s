;; ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
;; MIT License: see the file LICENSE-PROG.
;;
;; block.s - Los datos grandes: un bloque (AR_BLOCK) son varios segmentos de
;; 16 KB que se ven como uno seguido. Su tabla, en el programa: DB cuántos
;; segmentos como mucho, DB cuántos tiene / DW cada uno (el segmento y su
;; slot, como en memory.s).

        .module ar_block
        .include "ar.inc"
        .globl  _ar_result

E_MEMORIA       = 2

        .area   _DATA
_ar_blk::       .ds     2               ; el bloque (este orden, el de los
_ar_pos::       .ds     4               ; parámetros), desde dónde, el búfer y
_ar_buf::       .ds     2               ; cuántos
_ar_size::      .ds     2
_ar_write::     .ds     1               ; 1: del búfer al bloque
side:           .ds     4               ; lo de esta vez, en el segmento
copy:           .ds     10              ; MC_*: origen, destino, cuántos

        .area   _CODE
_AR_NewBlock::
        pop     bc
        pop     hl
        push    hl
        push    bc
        ld      c, (hl)                 ; los que tiene que haber
        inc     hl
        ld      a, (hl)                 ; (¿ya los tiene?)
        cp      a, c
        jr      Z, ok
        ld      (hl), #0
        ld      e, l
        ld      d, h                    ; DE = la cuenta
        inc     hl
1$:
        push    bc
        push    de
        push    hl
        SIS     SIS_MEM_PIDE
        pop     hl
        pop     de
        jr      C, none
        ld      (hl), a
        inc     hl
        ld      (hl), b
        inc     hl
        pop     bc
        ex      de, hl
        inc     (hl)
        ld      a, (hl)
        ex      de, hl
        cp      a, c
        jr      NZ, 1$
ok:
        xor     a, a
        jp      _ar_result
none:                                   ; (no hay tantos: ninguno)
        pop     bc
        ex      de, hl
        dec     hl
        call    free
        ld      a, #E_MEMORIA
        scf
        jp      _ar_result

_AR_FreeBlock::
        pop     bc
        pop     hl
        push    hl
        push    bc
        call    free
        jr      ok

free:                                   ; HL = el bloque: sin segmentos
        inc     hl
        ld      c, (hl)
        ld      (hl), #0
        inc     hl
        inc     c
1$:
        dec     c
        ret     Z
        ld      a, (hl)
        inc     hl
        ld      b, (hl)
        inc     hl
        push    bc
        push    hl
        SIS     SIS_MEM_DEVUELVE
        pop     hl
        pop     bc
        jr      1$

;; ---- (bloque, posición, búfer, cuántos) ----
_AR_ReadBlock::
        xor     a, a
        jr      params
_AR_WriteBlock::
        ld      a, #1
params:
        ld      (_ar_write), a
        ld      hl, #2
        add     hl, sp
        ld      de, #_ar_blk
        ld      bc, #10
        ldir
        call    _ar_block_move
        jp      _ar_result

;; Copia lo que dicen _ar_*. Carry, A = el error: se sale del bloque (y no
;; copia nada). Deja _ar_pos detrás de lo copiado
_ar_block_move::
        ld      hl, (_ar_pos)
        ld      bc, (_ar_size)
        ld      de, (_ar_pos + 2)
        add     hl, bc
        jr      NC, 1$
        inc     de
        ld      a, d
        or      a, e
        jp      Z, too_far
1$:
        call    _ar_block_fits
        ret     C
next:
        ld      bc, (_ar_size)
        ld      a, b
        or      a, c
        ret     Z                       ; (NC)
        ;; El segmento (la posición / 16384) y el sitio en él
        ld      hl, (_ar_pos)
        ld      a, (_ar_pos + 2)
        add     a, a
        add     a, a
        ld      e, a
        ld      a, h
        rlca
        rlca
        and     a, #3
        or      a, e
        ld      e, a
        ld      a, h
        and     a, #0x3F
        ld      h, a
        push    hl
        ld      d, #0
        ld      hl, (_ar_blk)
        inc     hl
        inc     hl
        add     hl, de
        add     hl, de
        ld      e, (hl)
        inc     hl
        ld      d, (hl)
        ld      (side), de
        pop     de                      ; DE = el sitio
        ld      a, d
        or      a, #0x80                ; (en la página 2)
        ld      h, a
        ld      l, e
        ld      (side + 2), hl
        ld      hl, #0x4000             ; lo que queda del segmento
        or      a, a
        sbc     hl, de
        or      a, a
        sbc     hl, bc
        jr      NC, 2$                  ; (cabe todo: BC)
        add     hl, bc
        ld      b, h
        ld      c, l
2$:
        ld      (copy + 8), bc
        push    bc
        ld      de, #copy               ; leer: el segmento, el origen
        ld      hl, #copy + 4
        ld      a, (_ar_write)
        or      a, a
        jr      Z, 3$
        ex      de, hl
3$:
        ld      (hl), #0                ; lo del programa: 0, 0
        inc     hl
        ld      (hl), #0
        inc     hl
        ld      a, (_ar_buf)
        ld      (hl), a
        inc     hl
        ld      a, (_ar_buf + 1)
        ld      (hl), a
        ld      hl, #side
        ld      bc, #4
        ldir
        ld      hl, #copy
        SIS     SIS_MEM_COPIA
        pop     bc
        jp      C, too_far
        ;; Lo siguiente
        ld      hl, (_ar_buf)
        add     hl, bc
        ld      (_ar_buf), hl
        ld      hl, (_ar_size)
        or      a, a
        sbc     hl, bc
        ld      (_ar_size), hl
        ld      hl, (_ar_pos)
        add     hl, bc
        ld      (_ar_pos), hl
        jp      NC, next
        ld      hl, (_ar_pos + 2)
        inc     hl
        ld      (_ar_pos + 2), hl
        jp      next

;; ¿Llega el bloque _ar_blk hasta DE:HL (sin contarlo)? Carry, A =
;; E_MEMORIA: no. Conserva DE y HL
_ar_block_fits::
        push    hl
        push    de
        ld      a, d
        or      a, a
        jr      NZ, 1$
        push    hl
        ld      hl, (_ar_blk)
        inc     hl
        ld      a, (hl)                 ; los segmentos: C:B:00 = lo que hay
        pop     hl
        ld      b, #0
        srl     a
        rr      b
        srl     a
        rr      b
        ld      c, a
        xor     a, a
        sub     a, l
        ld      a, b
        sbc     a, h
        ld      a, c
        sbc     a, e
        jr      C, 1$
        pop     de
        pop     hl
        ret
1$:
        pop     de
        pop     hl
too_far:
        ld      a, #E_MEMORIA
        scf
        ret
