;; ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
;; MIT License: see the file LICENSE-PROG.
;;
;; undo.s - AR_KeepForUndo, AR_Undo, AR_Redo, AR_ForgetUndo, con la historia
;; del sistema (SIS HISTORIA, src/sis.inc, HI_*). Un paso de la historia es un
;; trozo de memoria del programa: DB 1 si va con el de antes (los que se
;; guardan en la misma llamada a una función del programa se deshacen juntos) /
;; DW dónde / lo que había. Al deshacer se cambia lo que hay por lo guardado, y
;; lo que había se queda en su sitio de la historia, para rehacer: por eso hace
;; falta su segmento (con el búfer que admite el sistema, no).

        .module ar_undo
        .include "ar.inc"
        .globl  _ar_result, _ar_joined, _ar_switches, _AR_Redraw

HI_ABRE         = 0
HI_VACIA        = 2
HI_HAY          = 3
HI_DESHACER     = 6
HI_REHACER      = 7
HI_EMPIEZA      = 8
HI_ANADE        = 9
HI_ACABA        = 10
HI_SLOT         = 1
HI_O            = 12                    ; (dónde sigue el último leído)
HEAD            = 3
EXTRA           = HEAD + 4              ; (lo que ocupa de más cada paso)
ROOM            = 0x4000
PIECE           = 128

        .area   _DATA
history:        .ds     17              ; HI_*
head:           .ds     HEAD
group:          .ds     2               ; lo que ocupa lo guardado en esta función
steps:          .ds     2
left:           .ds     2
where:          .ds     2               ; en el programa
place:          .ds     2               ; en el segmento
copy:           .ds     10              ; MC_*
piece:          .ds     PIECE

        .area   _CODE
        .macro  HI      f
        ld      a, #f
        ld      hl, #history
        SIS     SIS_HISTORIA
        .endm

;; (dónde, cuántos) -> el error
_AR_KeepForUndo::
        ld      a, (history)
        or      a, a
        jr      NZ, 1$
        HI      HI_ABRE
        ld      a, (history)
        or      a, a
        jr      Z, 9$                   ; (sin segmento)
1$:
        ld      hl, #2
        add     hl, sp
        ld      e, (hl)
        inc     hl
        ld      d, (hl)
        inc     hl
        ld      c, (hl)
        inc     hl
        ld      b, (hl)
        ld      (head + 1), de
        ld      hl, #_ar_joined         ; 1: va con lo que ya ha guardado esta
        ld      a, (hl)                 ; función
        ld      (hl), #1
        ld      (head), a
        or      a, a
        ld      hl, #0
        jr      Z, 2$
        ld      hl, (group)
2$:
        add     hl, bc                  ; lo de una función, entero: si no cabe
        jr      C, 9$                   ; con lo suyo, nada
        push    bc
        ld      bc, #EXTRA
        add     hl, bc
        pop     bc
        jr      C, 9$
        ld      (group), hl
        dec     hl
        ld      a, h
        cp      a, #>ROOM
        jr      NC, 9$
        push    bc
        push    de
        HI      HI_EMPIEZA
        ld      de, #head
        ld      bc, #HEAD
        HI      HI_ANADE
        pop     de
        pop     bc
        jr      C, 9$
        HI      HI_ANADE
        jr      C, 9$
        HI      HI_ACABA
        call    switches
        xor     a, a
        jp      _ar_result
9$:                                     ; lo que falta haría incoherente lo de
        ld      hl, #0xFFFF             ; antes: todo olvidado
        ld      (group), hl
        ld      a, (history)
        or      a, a
        jr      Z, 3$
        HI      HI_VACIA
        call    switches
3$:
        ld      a, #E_MEMORY
        scf
        jp      _ar_result

_AR_ForgetUndo::
        ld      a, (history)
        or      a, a
        ret     Z
        HI      HI_VACIA
        jp      switches

_AR_Undo::
        ld      a, (history)
        or      a, a
        ret     Z
        ld      hl, #0                  ; ¿está entero lo de esa función? Lo más
4$:                                     ; viejo se olvida paso a paso
        ld      (steps), hl
        ld      de, #head
        ld      bc, #HEAD
        HI      HI_DESHACER
        jr      NC, 5$
        ld      hl, (steps)
        ld      a, h
        or      a, l
        jp      Z, done                 ; (no hay nada que deshacer)
        HI      HI_VACIA
        jr      done
5$:
        ld      hl, (steps)
        inc     hl
        ld      a, (head)
        or      a, a
        jr      NZ, 4$
6$:
        push    hl
        ld      bc, #0
        HI      HI_REHACER
        pop     hl
        dec     hl
        ld      a, h
        or      a, l
        jr      NZ, 6$
1$:
        ld      de, #head
        ld      bc, #HEAD
        HI      HI_DESHACER
        jr      C, done
        call    swap
        ld      a, (head)
        or      a, a
        jr      NZ, 1$                  ; (iba con el de antes)
        jr      done

_AR_Redo::
        ld      a, (history)
        or      a, a
        ret     Z
        ld      de, #head
        ld      bc, #HEAD
        HI      HI_REHACER
        jr      C, done
1$:
        call    swap
        ld      de, #head               ; ¿el siguiente va con este?
        ld      bc, #HEAD
        HI      HI_REHACER
        jr      C, done
        ld      a, (head)
        or      a, a
        jr      NZ, 1$
        ld      bc, #0                  ; (no: como estaba)
        HI      HI_DESHACER
done:
        xor     a, a                    ; (lo que se guarde ahora, otro paso)
        ld      (_ar_joined), a
        call    switches
        jp      _AR_Redraw

;; Lo del programa (head) por lo del paso (BC bytes, con la cabecera)
swap:
        ld      l, c
        ld      h, b
        ld      bc, #-HEAD
        add     hl, bc
        ld      (left), hl
        ld      hl, (head + 1)
        ld      (where), hl
        ld      hl, (history + HI_O)
        ld      de, #0x8000
        add     hl, de
        ld      (place), hl
1$:
        ld      hl, (left)
        ld      a, h
        or      a, l
        ret     Z
        ld      bc, #PIECE              ; BC = los de esta vez
        or      a, a
        sbc     hl, bc
        jr      NC, 2$
        add     hl, bc
        ld      c, l
        ld      b, h
        ld      hl, #0
2$:
        ld      (left), hl
        ld      (copy + 8), bc
        ld      hl, (history)           ; del segmento, a piece
        ld      (copy + 0), hl
        ld      hl, (place)
        ld      (copy + 2), hl
        ld      hl, #0
        ld      (copy + 4), hl
        ld      hl, #piece
        ld      (copy + 6), hl
        call    3$
        ld      hl, #0                  ; del programa, al segmento
        ld      (copy + 0), hl
        ld      hl, (where)
        ld      (copy + 2), hl
        ld      hl, (history)
        ld      (copy + 4), hl
        ld      hl, (place)
        ld      (copy + 6), hl
        call    3$
        ld      bc, (copy + 8)          ; de piece, al programa
        ld      hl, (place)
        add     hl, bc
        ld      (place), hl
        ld      de, (where)
        ld      hl, #piece
        ldir
        ld      (where), de
        jr      1$
3$:
        ld      hl, #copy
        SIS     SIS_MEM_COPIA
        ret

;; Los interruptores de Deshacer y Rehacer (crt0.s: el 16 y el 17)
switches:
        HI      HI_HAY
        ld      c, a
        and     a, #1
        ld      (_ar_switches + 48 + 1), a
        ld      a, c
        rrca
        and     a, #1
        ld      (_ar_switches + 51 + 1), a
        ret
