;; ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
;; MIT License: see the file LICENSE-PROG.
;;
;; texts.s - AR_LoadTexts, AR_T: los textos del programa en el idioma del
;; usuario, de un fichero de texto:
;;     [es gl]              los idiomas de lo que sigue
;;     Open...=Abrir...     lo del programa = la traducción
;; Del fichero solo se guarda lo del idioma elegido, en el búfer del programa:
;; DW cuánto ocupa, lo del programa y un 0, la traducción y un 0; al final,
;; DW 0. Lo que hay en las tablas (menús, botones, controles, columnas, avisos)
;; lo cambia la librería en su sitio (trhook.s). El fichero, con las letras del
;; MSX o en UTF-8 (hecho en un PC): se convierte.

        .module ar_texts
        .include "ar.inc"
        .globl  _ar_result, _ar_hook, _ar_folder

PIECE           = 128

        .area   _DATA
path:   .ds     PATH_MAX
file:   .ds     1
ptr:    .ds     2                       ; lo leído del fichero, y cuánto queda
left:   .ds     1
again:  .ds     2                       ; letras devueltas (0: ninguna)
code:   .ds     2                       ; las dos letras del idioma
mine:   .ds     1                       ; lo de ahora es de ese idioma
to:     .ds     2                       ; dónde se guarda, y cuánto cabe
room:   .ds     2
entry:  .ds     2                       ; el principio de lo que se guarda
entry_room: .ds 2
equal:  .ds     1
first:  .ds     2                       ; lo guardado
asked:  .ds     2                       ; (find: el texto; el final de su línea)
limit:  .ds     2
failed: .ds     1                       ; un error al leer
full:   .ds     1
piece:  .ds     PIECE

        .area   _CODE
;; ---- (fichero, búfer, cuánto ocupa) -> el error ----
_AR_LoadTexts::
        ld      hl, #4
        add     hl, sp
        ld      e, (hl)
        inc     hl
        ld      d, (hl)
        inc     hl
        ld      (to), de
        ld      (entry), de
        ld      a, (hl)
        inc     hl
        ld      h, (hl)
        ld      l, a
        ld      bc, #-2                 ; (el DW 0 del final)
        add     hl, bc
        ld      (room), hl
        xor     a, a
        ld      (de), a
        inc     de
        ld      (de), a
        dec     de
        ld      (left), a
        ld      (mine), a
        ld      (full), a
        ld      (failed), a
        ld      l, a
        ld      h, a
        ld      (again), hl
        ld      (first), de
        ld      hl, #hook
        ld      (_ar_hook), hl
        SIS     SIS_I_IDIOMA
        cp      a, #9
        jr      C, 1$
        ld      a, #1
1$:
        ld      e, a
        ld      d, #0
        ld      hl, #codes
        add     hl, de
        add     hl, de
        ld      e, (hl)
        inc     hl
        ld      d, (hl)
        ld      (code), de
        ;; La ruta: sin carpeta, la del programa
        pop     bc
        pop     hl
        push    hl
        push    bc
        push    hl
        ld      de, #path
2$:
        ld      a, (hl)
        inc     hl
        cp      a, #0x3A
        jr      Z, 3$
        cp      a, #0x5C
        jr      Z, 3$
        or      a, a
        jr      NZ, 2$
        push    de
        call    _ar_folder
        pop     hl
        ld      bc, #PATH_MAX
        xor     a, a
        cpir
        dec     hl
        ex      de, hl
3$:
        pop     hl
4$:
        ld      a, e
        cp      a, #<(path + PATH_MAX - 1)
        jr      Z, 5$
        ld      a, (hl)
        ld      (de), a
        inc     hl
        inc     de
        or      a, a
        jr      NZ, 4$
5$:
        xor     a, a
        ld      (path + PATH_MAX - 1), a
        inc     a
        ld      de, #path
        SIS     SIS_F_ABRE
        jp      C, _ar_result
        ld      a, b
        ld      (file), a

;; ---- Línea a línea ----
line:
        call    letter
        jp      C, end
        cp      a, #32
        jr      C, line
        cp      a, #0x23                ; '#': un comentario
        jp      Z, skip
        cp      a, #0x5B                ; '['
        jp      Z, languages
        ld      c, a
        ld      a, (mine)
        or      a, a
        jp      Z, skip
        ld      a, c
        ld      hl, (to)                ; lo que se guarda: DW cuánto (luego)
        ld      (entry), hl
        ld      hl, (room)
        ld      (entry_room), hl
        ld      (equal), a
        push    af
        call    put
        call    put
        xor     a, a
        ld      (equal), a
        pop     af
1$:
        cp      a, #0x5C                ; \n: otra línea
        jr      NZ, 11$
        call    letter
        jr      C, 3$
        call    is_end
        jr      Z, 3$                   ; (sin carry)
        cp      a, #0x6E
        jr      NZ, 2$
        ld      a, #10
        jr      2$
11$:
        ld      hl, #equal
        bit     0, (hl)
        jr      NZ, 2$
        cp      a, #0x3D                ; '=', el primero
        jr      NZ, 2$
        inc     (hl)
        xor     a, a
2$:
        call    put
        call    letter
        jr      C, 3$
        call    is_end
        jr      NZ, 1$
3$:
        push    af
        xor     a, a
        call    put
        ld      a, (full)
        ld      hl, #equal
        dec     (hl)
        or      a, (hl)                 ; (no cabe, o no tiene =: fuera)
        jr      NZ, 4$
        ld      hl, (to)                ; (y sin traducir todavía, también)
        dec     hl
        dec     hl
        or      a, (hl)
        jr      Z, 4$
        ld      hl, (to)
        ld      de, (entry)
        or      a, a
        sbc     hl, de
        ex      de, hl
        ld      (hl), e
        inc     hl
        ld      (hl), d
        jr      5$
4$:
        ld      hl, (entry)
        ld      (to), hl
        ld      hl, (entry_room)
        ld      (room), hl
5$:
        pop     af
        jr      C, end
        ld      a, (full)
        or      a, a
        jp      Z, line
        jr      end

skip:
        call    letter
        jr      C, end
        call    is_end
        jr      NZ, skip
        jp      line

is_end:                                 ; Z: el final de la línea (sin carry)
        cp      a, #13
        ret     Z
        cp      a, #10
        ret     Z
        or      a, a                    ; (NZ: no es 0)
        ret

languages:                              ; dos letras seguidas, las del elegido
        ld      c, #0
        ld      hl, #mine
        ld      (hl), c
1$:
        call    letter
        jr      C, end
        cp      a, #32
        jp      C, line
        cp      a, #0x5D                ; ']'
        jr      Z, skip
        or      a, #32
        ld      hl, (code)
        ld      b, a
        cp      a, h
        jr      NZ, 2$
        ld      a, c
        cp      a, l
        jr      NZ, 2$
        ld      a, #1
        ld      (mine), a
2$:
        ld      c, b
        jr      1$

end:
        ld      hl, (to)
        xor     a, a
        ld      (hl), a
        inc     hl
        ld      (hl), a
        ld      a, (file)
        ld      b, a
        SIS     SIS_F_CIERRA
        ld      a, (full)
        or      a, a
        ld      a, #E_MEMORY
        scf
        jp      NZ, _ar_result
        ld      a, (failed)             ; (un error al leer)
        or      a, a
        jp      Z, _ar_result
        scf
        jp      _ar_result

put:                                    ; A, si cabe
        ld      hl, (room)
        inc     h
        dec     h
        jp      M, 2$
        jr      NZ, 1$
        inc     l
        dec     l
        jr      Z, 2$
1$:
        dec     hl
        ld      (room), hl
        ld      hl, (to)
        ld      (hl), a
        inc     hl
        ld      (to), hl
        ret
2$:
        ld      a, #1
        ld      (full), a
        ret

;; ---- La letra siguiente, en las del MSX -> A. Carry: no hay más. Conserva
;; BC ----
letter:
        call    byte
        ret     C
        cp      a, #0xC2                ; UTF-8: de A0h a FFh
        jr      Z, 1$
        cp      a, #0xC3
        jr      Z, 1$
        cp      a, #0xE2                ; las comillas, las rayas y el euro
        jr      Z, 4$
        cp      a, #0xEF                ; (el principio de un fichero: EF BB BF)
        jr      Z, 6$
        or      a, a
        ret
6$:
        ld      e, a
        call    byte
        jr      C, 3$
        cp      a, #0xBB
        jr      NZ, 2$
        call    byte
        jr      letter
1$:
        ld      e, a
        call    byte
        jr      C, 3$
        ld      d, a                    ; (C2: A0 a BF; C3: 80 a BF)
        cp      a, #0xC0
        jr      NC, 2$
        cp      a, #0x80
        jr      C, 2$
        ld      a, e
        rrca                            ; (carry: C3)
        ld      a, d
        jr      C, 11$
        cp      a, #0xA0
        jr      C, 2$
        sub     a, #0xA0
        jr      12$
11$:
        sub     a, #0x80 - 32
        cp      a, #32
        jr      C, 2$
12$:
        ld      hl, #latin
        ld      e, a
        ld      d, #0
        add     hl, de
        ld      a, (hl)
        or      a, a
        ret
2$:                                     ; no lo era: las dos, como son
        ld      a, d
        ld      (again), a
3$:
        ld      a, e
        or      a, a
        ret
4$:
        ld      e, a
        call    byte
        jr      C, 3$
        ld      d, a
        cp      a, #0x82
        jr      Z, 5$
        cp      a, #0x80
        jr      NZ, 2$
        call    byte
        ld      hl, #marks
        ld      e, a
41$:
        ld      a, (hl)
        inc     hl
        cp      a, e
        ld      a, (hl)
        inc     hl
        jr      Z, 42$
        cp      a, #0x3F                ; (la última: '?')
        jr      NZ, 41$
42$:
        or      a, a
        ret
5$:
        call    byte
        ld      a, #0x45                ; 'E'
        or      a, a
        ret

byte:                                   ; un byte del fichero -> A (D, igual)
        ld      hl, #again
        ld      a, (hl)
        ld      (hl), #0
        ld      d, a
        or      a, a
        ret     NZ
        ld      hl, #left
        ld      a, (hl)
        or      a, a
        jr      NZ, 1$
        push    bc
        push    de
        ld      a, (file)
        ld      b, a
        ld      de, #piece
        ld      hl, #PIECE
        SIS     SIS_F_LEE
        pop     de
        pop     bc
        jr      C, 3$
        ld      a, l
        or      a, a
        jr      Z, 2$
        ld      (left), a
        ld      hl, #piece
        ld      (ptr), hl
        ld      hl, #left
1$:
        dec     (hl)
        ld      hl, (ptr)
        ld      a, (hl)
        inc     hl
        ld      (ptr), hl
        ld      d, a
        cp      a, #0x1A                ; (el final de un texto del DOS)
        jr      Z, 2$
        or      a, a
        ret     NZ
        jr      byte
3$:
        cp      a, #6                   ; (AR_ERR_END: el final)
        jr      Z, 2$
        ld      (failed), a
2$:
        scf
        ret

codes:  .ascii  "esengleudenlcafrpt"
marks:  .db     0x98, 0x27, 0x99, 0x27, 0x9C, 0x22, 0x9D, 0x22
        .db     0x93, 0x2D, 0x94, 0x2D, 0xA6, 0x2E, 0, 0x3F
latin:
        .db     0x20, 0xAD, 0x9B, 0x9C, 0x3F, 0x9D, 0x7C, 0xBF
        .db     0x22, 0x63, 0xA6, 0xAE, 0xAA, 0x2D, 0x72, 0x2D
        .db     0xF8, 0xF1, 0xFD, 0x33, 0x27, 0xE6, 0xBE, 0xFA
        .db     0x2C, 0x31, 0xA7, 0xAF, 0xAC, 0xAB, 0xBA, 0xA8
        .db     0x41, 0x41, 0x41, 0xB0, 0x8E, 0x8F, 0x92, 0x80
        .db     0x45, 0x90, 0x45, 0x45, 0x49, 0x49, 0x49, 0x49
        .db     0x44, 0xA5, 0x4F, 0x4F, 0x4F, 0xB4, 0x99, 0x78
        .db     0x4F, 0x55, 0x55, 0x55, 0x9A, 0x59, 0x3F, 0xE1
        .db     0x85, 0xA0, 0x83, 0xB1, 0x84, 0x86, 0x91, 0x87
        .db     0x8A, 0x82, 0x88, 0x89, 0x8D, 0xA1, 0x8C, 0x8B
        .db     0x64, 0xA4, 0x95, 0xA2, 0x93, 0xB5, 0x94, 0xF6
        .db     0x6F, 0x97, 0xA3, 0x96, 0x81, 0x79, 0x3F, 0x98

;; ---- (texto) -> su traducción, o él ----
_AR_T::
        pop     bc
        pop     hl
        push    hl
        push    bc
        ld      a, (_ar_hook + 1)
        or      a, a
        ret     Z
        ld      c, #1
;; HL = un texto -> HL = su traducción (carry), o él. C = 1; en unos botones
;; seguidos ("Uno\0Dos"), cuántos son: en el fichero, "One|Two=Uno|Dos".
;; Conserva DE
find:
        push    de
        ld      de, (to)                ; (ya traducido: está en el búfer)
        or      a, a
        sbc     hl, de
        add     hl, de
        ld      de, (first)
        jr      NC, 1$
        or      a, a
        sbc     hl, de
        add     hl, de
        jr      NC, 9$
1$:
        ld      a, (de)
        inc     de
        ld      b, a
        ld      a, (de)
        or      a, b
        jr      Z, 9$
        push    bc
        push    de
        push    hl
        inc     de
2$:
        ld      a, (hl)
        or      a, a
        jr      NZ, 3$
        dec     c
        jr      Z, 3$                   ; (el final: los dos)
        ld      a, #0x7C                ; '|'
3$:
        ex      de, hl
        cp      a, (hl)
        ex      de, hl
        jr      NZ, 4$
        inc     hl
        inc     de
        or      a, a
        jr      NZ, 2$
        pop     hl                      ; esta: DE = la traducción
        ld      (asked), hl
        pop     hl
        ld      b, (hl)                 ; el 0 con el que acaba
        dec     hl
        ld      c, (hl)
        add     hl, bc
        dec     hl
        ld      (limit), hl
        pop     bc
        ex      de, hl
        ld      a, c
        dec     a
        scf
        call    NZ, split
        pop     de
        ret     C
        ld      hl, (asked)             ; (le faltan |: como sin traducir)
        ret
4$:
        pop     hl
        pop     de
        pop     bc
        push    hl                      ; la siguiente: DE - 1 + cuánto ocupa
        ld      h, d
        ld      l, e
        ld      a, (hl)
        dec     hl
        ld      d, a
        ld      e, (hl)
        add     hl, de
        ex      de, hl
        pop     hl
        jr      1$
9$:
        pop     de
        or      a, a
        ret
split:                                  ; las A | de HL, un 0. Carry: las tiene
        push    hl
        ld      b, a
1$:
        ld      de, (limit)
        or      a, a
        sbc     hl, de
        add     hl, de
        jr      NC, 4$
        ld      a, (hl)
        or      a, a
        jr      Z, 2$                   ; (ya cambiada)
        cp      a, #0x7C
        jr      NZ, 3$
        ld      (hl), #0
2$:
        djnz    3$
        scf
        pop     hl
        ret
3$:
        inc     hl
        jr      1$
4$:
        pop     hl
        or      a, a
        ret

;; ---- Lo que pide la librería (trhook.s) ----
hook:
        cp      a, #TR_TEXT
        jr      Z, text
        push    ix
        push    hl
        push    de
        push    bc
        call    1$
        pop     bc
        pop     de
        pop     hl
        pop     ix
        ret
1$:
        or      a, a
        jp      Z, window
        dec     a
        jr      Z, word
        dec     a
        jr      Z, buttons
        dec     a
        jr      Z, menus
        dec     a
        jr      Z, items
        dec     a
        dec     a
        jr      Z, pointers
        jp      dialog

text:                                   ; TR_TEXT: HL -> HL
        ld      a, h
        or      a, a
        ret     Z                       ; (0, o un número)
        push    bc
        ld      c, #1
        call    find
        pop     bc
        ret

word:                                   ; TR_WORD: el puntero que hay en HL
        ld      c, #1
word_c:
        push    hl
        ld      e, (hl)
        inc     hl
        ld      d, (hl)
        ex      de, hl
        inc     h
        dec     h
        scf
        ccf
        call    NZ, find
        ex      de, hl
        pop     hl
        ret     NC
        ld      (hl), e
        inc     hl
        ld      (hl), d
        dec     hl
        ret

;; HL = una tabla de fichas de BC bytes que empiezan por el texto; 0, el final
buttons:                                ; TR_BUTTONS
        ld      bc, #4
        jr      records
items:                                  ; TR_ITEMS
        ld      bc, #8
        jr      records
pointers:                               ; TR_POINTERS
        ld      bc, #2
records:
        ld      a, h
        or      a, l
        ret     Z
1$:
        ld      a, (hl)
        inc     hl
        or      a, (hl)
        dec     hl
        ret     Z
        push    bc
        call    word
        pop     bc
        add     hl, bc
        jr      1$

menus:                                  ; TR_MENUS
        ld      a, h
        or      a, l
        ret     Z
1$:
        ld      a, (hl)
        inc     hl
        or      a, (hl)
        dec     hl
        ret     Z
        call    word
        inc     hl
        inc     hl
        ld      e, (hl)
        inc     hl
        ld      d, (hl)
        inc     hl
        push    hl
        ex      de, hl
        call    items
        pop     hl
        jr      1$

window:                                 ; TR_WINDOW: HL = la AR_Window
        push    hl
        pop     ix
        call    word
        ld      bc, #W_STATUS
        push    hl
        add     hl, bc
        call    word
        pop     hl
        ld      l, W_BUTTONS (ix)
        ld      h, W_BUTTONS + 1 (ix)
        call    buttons
        ld      l, W_FORM (ix)
        ld      h, W_FORM + 1 (ix)
        call    form
        ld      l, W_TABS (ix)
        ld      h, W_TABS + 1 (ix)
        ld      a, h
        or      a, l
        jr      Z, 1$
        ld      bc, #6                  ; DB cuántas, la elegida / DW nombres
        add     hl, bc
        ld      b, (hl)
        inc     hl
        inc     hl
        call    array
1$:
        ld      l, W_LIST (ix)
        ld      h, W_LIST + 1 (ix)
2$:                                     ; las listas: sus columnas
        ld      a, h
        or      a, l
        ret     Z
        push    hl
        ld      bc, #14
        add     hl, bc
        ld      e, (hl)
        inc     hl
        ld      d, (hl)
        ex      de, hl
        ld      b, #8
3$:                                     ; DW x, ancho / DB lado / DW título
        ld      a, (hl)
        inc     hl
        and     a, (hl)
        inc     a
        jr      Z, 4$
        inc     hl
        inc     hl
        inc     hl
        inc     hl
        push    bc
        call    word
        pop     bc
        inc     hl
        inc     hl
        djnz    3$
4$:
        pop     hl
        ld      bc, #L_NEXT
        add     hl, bc
        ld      a, (hl)
        inc     hl
        ld      h, (hl)
        ld      l, a
        jr      2$
L_NEXT          = 38

;; HL = donde está la dirección de una tabla de B punteros
array:
        ld      a, (hl)
        inc     hl
        ld      h, (hl)
        ld      l, a
        or      a, h
        ret     Z
        inc     b
        dec     b
        ret     Z
1$:
        push    bc
        call    word
        pop     bc
        inc     hl
        inc     hl
        djnz    1$
        ret

form:                                   ; HL = los controles (AR_FORM...)
        ld      a, h
        or      a, l
        ret     Z
        push    ix
        push    hl
        pop     ix
        ld      b, #16
1$:
        ld      de, #15
        add     ix, de
        ld      a, 0 (ix)
        cp      a, #6                   ; (AR_T_SEGMENTS)
        jr      Z, 2$
        jr      NC, 5$                  ; (AR_FORM_END)
        push    ix
        pop     hl
        ld      de, #7
        add     hl, de
        cp      a, #4                   ; (AR_T_FIELD)
        jr      Z, 4$
        push    bc
        jr      NC, 3$
        call    word
        pop     bc
        jr      4$
3$:                                     ; (AR_T_CHOICE)
        ld      b, 11 (ix)
        call    array
        pop     bc
        jr      4$
2$:
        push    ix
        pop     hl
        ld      de, #7
        add     hl, de
        push    bc
        ld      c, 11 (ix)
        call    word_c
        pop     bc
4$:
        djnz    1$
5$:
        pop     ix
        ret

dialog:                                 ; TR_DIALOG: DW texto, botones / DB
        call    word                    ; cuántos / 8 bytes cada campo
        inc     hl
        inc     hl
        ld      e, (hl)
        inc     hl
        ld      d, (hl)
        inc     hl
        push    hl
        ex      de, hl
        call    pointers
        pop     hl
        ld      b, (hl)
        inc     hl
1$:
        ld      a, (hl)                 ; DB tipo / DW rótulo, valor / DB cuántas /
        inc     hl                      ; DW las opciones
        push    bc
        push    af
        call    word
        pop     af
        inc     hl
        inc     hl
        inc     hl
        inc     hl
        ld      b, (hl)
        inc     hl
        push    hl
        cp      a, #2                   ; (AR_DLG_OPTION)
        call    Z, array
        pop     hl
        inc     hl
        inc     hl
        pop     bc
        djnz    1$
        ret
