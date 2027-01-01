;; ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
;; MIT License: see the file LICENSE-PROG.
;;
;; memory.s - Los segmentos de 16 KB del mapper (SIS MEM_*). Un segmento es
;; un número de 16 bits: el segmento y, arriba, su slot. Se leen y se escriben
;; por copias: nunca se pone uno a la vista (el programa puede llegar a la
;; página 2).

        .module ar_memory
        .include "ar.inc"
        .globl  _ar_result

        .area   _DATA
copy:   .ds     10                      ; MC_*: origen, destino, cuántos

        .area   _CODE
_AR_GetSegment::
        SIS     SIS_MEM_PIDE
        push    af
        push    bc
        call    _ar_result
        pop     bc
        pop     af
        ld      hl, #0
        ret     C
        ld      l, a
        ld      h, b
        ret
_AR_FreeSegment::
        pop     hl
        pop     bc
        push    bc
        push    hl
        ld      a, c
        SIS     SIS_MEM_DEVUELVE
        jp      _ar_result
_AR_SegmentsLeft::
        SIS     SIS_MEM_LIBRES
        ld      l, a
        ret

;; (segmento, desplazamiento, búfer, cuántos)
_AR_ReadSegment::
        ld      bc, #copy + 0           ; el segmento, el origen
        ld      de, #copy + 4
        jr      move
_AR_WriteSegment::
        ld      bc, #copy + 4
        ld      de, #copy + 0
move:
        push    de
        ld      hl, #4
        add     hl, sp
        ld      a, (hl)                 ; (0: AR_GetSegment no lo dio; para el
        or      a, a                    ; sistema, 0 es la memoria del programa)
        jr      NZ, 7$
        pop     de
        ld      a, #E_MEMORY
        scf
        jp      _ar_result
7$:
        ld      e, c
        ld      d, b
        ld      bc, #3
        ldir                            ; el segmento, el slot, lo de abajo
        ld      a, (hl)
        or      a, #0x80                ; (en la página 2: 8000h)
        ld      (de), a
        inc     hl
        pop     de
        xor     a, a                    ; lo del programa: 0, 0
        ld      (de), a
        inc     de
        ld      (de), a
        inc     de
        ld      c, #2                   ; (B = 0)
        ldir
        ld      de, #copy + 8
        ld      c, #2
        ldir
        ld      hl, #copy
        SIS     SIS_MEM_COPIA
        jr      C, 1$
        jp      _ar_result
1$:
        ld      a, #2                   ; AR_ERR_MEMORY
        jp      _ar_result
