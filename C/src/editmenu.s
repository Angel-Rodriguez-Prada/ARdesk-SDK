;; ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
;; MIT License: see the file LICENSE-PROG.
;;
;; editmenu.s - El menú Edición ya hecho (AR_EDIT_MENU) y el del botón
;; derecho (AR_EditMenu), en el idioma del usuario: Deshacer, Rehacer, Cortar,
;; Copiar y Pegar. Los tres últimos, en el campo que tiene el foco: Cortar y
;; Copiar, todo su texto; Pegar, en el cursor, letra a letra como si se
;; escribiera (su filtro y su límite los mira el sistema). Los textos,
;; los de idiomas/comun.txt y aredit.txt.

        .module ar_editmenu
        .include "ar.inc"
        .globl  _ar_words, _AR_Undo, _AR_Redo, _ar_switches, _AR_ContextMenu
        .globl  _AR_SetClipboard, _AR_GetClipboard, _ar_field, _ar_form, _AR_event
        .globl  _AR_DrawControl

CT_VALOR        = 9
CT_ACCION       = 12
AT_CURSOR       = 4
MAX             = 63

        .area   _ATSTART
        call    texts

        .area   _DATA
text:           .ds     MAX + 1
event:          .ds     EVO_SIZE

        .area   _CODE
_ar_edit_items::
items:
        .dw     0, k_undo, _AR_Undo, _ar_switches + 48
        .dw     0, k_redo, _AR_Redo, _ar_switches + 51
        .dw     1, 0, 0, 0
        .dw     0, k_cut, _AR_Cut, 0
        .dw     0, k_copy, _AR_Copy, 0
        .dw     0, k_paste, _AR_Paste, 0
        .dw     0, 0, 0, 0
k_undo: .asciz  "^Z"
k_redo: .asciz  "^Y"
k_cut:  .asciz  "^X"
k_copy: .asciz  "^C"
k_paste: .asciz "^V"

;; Los textos, al empezar el programa
texts:
        ld      hl, #words
        ld      de, #_ar_edit_title
        call    one                     ; HL = el texto
        ld      bc, #11
        ldir
        ld      de, #items
        ld      b, #5
1$:
        push    bc
        push    de
        ld      a, #5
        sub     a, b
        inc     a
        ld      c, a                    ; HL = words + 18 * cuál
        add     a, a
        add     a, a
        add     a, a
        add     a, c
        add     a, a
        ld      c, a
        ld      b, #0
        ld      hl, #words
        add     hl, bc
        call    one
        pop     de
        ld      a, l
        ld      (de), a
        inc     de
        ld      a, h
        ld      (de), a
        ld      hl, #7
        pop     bc
        ld      a, b
        cp      a, #4                   ; (detrás del segundo, la raya)
        jr      NZ, 2$
        ld      l, #15
2$:
        add     hl, de
        ex      de, hl
        djnz    1$
        ret
one:
        push    de
        call    _ar_words
        pop     de
        ret
_ar_edit_title::
        .ds     12
words:
        .dw     t0, t1, t0, t2, t3, t4, t5, t6, t7     ; edit
        .dw     t8, t9, t10, t11, t12, t13, t14, t15, t16     ; undo
        .dw     t17, t18, t19, t20, t21, t22, t23, t24, t25     ; redo
        .dw     t26, t27, t26, t28, t29, t30, t31, t32, t26     ; cut
        .dw     t33, t34, t33, t35, t36, t36, t37, t38, t33     ; copy
        .dw     t39, t40, t39, t41, t42, t43, t44, t45, t46     ; paste
t0:     .ascii  "Edici"
        .db     0xA2
        .ascii  "n"
        .db     0
t1:     .ascii  "Edit"
        .db     0
t2:     .ascii  "Edizioa"
        .db     0
t3:     .ascii  "Bearb."
        .db     0
t4:     .ascii  "Bewerk"
        .db     0
t5:     .ascii  "Edici"
        .db     0xA2
        .db     0
t6:     .db     0x90
        .ascii  "dition"
        .db     0
t7:     .ascii  "Editar"
        .db     0
t8:     .ascii  "Deshacer"
        .db     0
t9:     .ascii  "Undo"
        .db     0
t10:    .ascii  "Desfacer"
        .db     0
t11:    .ascii  "Desegin"
        .db     0
t12:    .ascii  "Widerruf"
        .db     0
t13:    .ascii  "Herstel"
        .db     0
t14:    .ascii  "Desf"
        .db     0x82
        .ascii  "s"
        .db     0
t15:    .ascii  "Annuler"
        .db     0
t16:    .ascii  "Desfazer"
        .db     0
t17:    .ascii  "Rehacer"
        .db     0
t18:    .ascii  "Redo"
        .db     0
t19:    .ascii  "Refacer"
        .db     0
t20:    .ascii  "Berriro"
        .db     0
t21:    .ascii  "Wieder"
        .db     0
t22:    .ascii  "Opnieuw"
        .db     0
t23:    .ascii  "Ref"
        .db     0x82
        .ascii  "s"
        .db     0
t24:    .ascii  "Refaire"
        .db     0
t25:    .ascii  "Refazer"
        .db     0
t26:    .ascii  "Cortar"
        .db     0
t27:    .ascii  "Cut"
        .db     0
t28:    .ascii  "Ebaki"
        .db     0
t29:    .ascii  "Aussch"
        .db     0
t30:    .ascii  "Knip"
        .db     0
t31:    .ascii  "Talla"
        .db     0
t32:    .ascii  "Couper"
        .db     0
t33:    .ascii  "Copiar"
        .db     0
t34:    .ascii  "Copy"
        .db     0
t35:    .ascii  "Kopia"
        .db     0
t36:    .ascii  "Kopie"
        .db     0
t37:    .ascii  "Copia"
        .db     0
t38:    .ascii  "Copier"
        .db     0
t39:    .ascii  "Pegar"
        .db     0
t40:    .ascii  "Paste"
        .db     0
t41:    .ascii  "Jarri"
        .db     0
t42:    .ascii  "Einf."
        .db     0
t43:    .ascii  "Plak"
        .db     0
t44:    .ascii  "Pega"
        .db     0
t45:    .ascii  "Coll."
        .db     0
t46:    .ascii  "Colar"
        .db     0

;; Para .right_click
_AR_EditMenu::
        ld      hl, #items
        push    hl
        call    _AR_ContextMenu
        pop     hl
        ret

_AR_Cut::
        push    ix
        call    copy_it
        jr      NC, out
        ld      l, CT_VALOR (ix)        ; vacío, y el cursor, al principio
        ld      h, CT_VALOR + 1 (ix)
        ld      e, (hl)
        inc     hl
        ld      d, (hl)
        ld      a, (de)
        or      a, a
        jr      Z, out
        xor     a, a
        ld      (de), a
        ld      de, #AT_CURSOR - 1
        add     hl, de
        ld      (hl), a
        inc     hl
        ld      (hl), a
        ld      a, (_AR_event + EVO_VALUE)
        ld      b, a
        push    bc
        inc     sp
        call    _ar_field
        push    de
        call    _AR_DrawControl
        pop     af
        inc     sp
        ld      l, CT_ACCION (ix)
        ld      h, CT_ACCION + 1 (ix)
        jr      tell
_AR_Copy::
        push    ix
        call    copy_it
out:
        pop     ix
        ret

;; Lo escrito en el campo del foco, al portapapeles. Carry: hay campo (IX)
copy_it:
        call    _ar_field
        ret     NC
        ld      (_AR_event + EVO_VALUE), a
        xor     a, a
        ld      (_AR_event + EVO_VALUE + 1), a
        ld      l, CT_VALOR (ix)
        ld      h, CT_VALOR + 1 (ix)
        ld      e, (hl)
        inc     hl
        ld      d, (hl)
        ld      l, e
        ld      h, d
        ld      bc, #0xFFFF
1$:
        inc     bc
        ld      a, (hl)
        inc     hl
        or      a, a
        jr      NZ, 1$
        ld      a, b
        or      a, c
        jr      Z, 2$                   ; (vacío: lo copiado antes se queda)
        push    bc
        push    de
        call    _AR_SetClipboard
        pop     de
        pop     bc
        ld      a, l                    ; (no se ha podido: no se borra)
        or      a, a
        ret     NZ
2$:
        scf
        ret

_AR_Paste::
        push    ix
        call    _ar_field
        jr      NC, out
        ld      hl, #MAX
        push    hl
        ld      hl, #text
        push    hl
        call    _AR_GetClipboard
        pop     af
        pop     af
        ld      hl, #text
        ld      de, #0                  ; DE = la función del campo
1$:
        ld      a, (hl)
        cp      a, #32                  ; (una línea: hasta el final de ella)
        jr      C, 2$
        cp      a, #127                 ; (sería la tecla SUPR)
        jr      Z, 3$
        push    hl
        push    de
        ld      (_AR_event + EVO_CODE), a
        ld      a, #EV_KEY
        ld      (_AR_event), a
        call    _ar_field
        ex      de, hl                  ; HL = el formulario
        call    _ar_form
        pop     de
        ex      de, hl
        pop     hl
3$:
        inc     hl
        jr      1$
2$:
        ex      de, hl
tell:                                   ; la función del campo, como al escribir
        pop     ix
        ld      a, h
        or      a, l
        ret     Z
        jp      (hl)
