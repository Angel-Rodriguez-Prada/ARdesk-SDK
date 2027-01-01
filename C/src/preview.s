;; ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
;; MIT License: see the file LICENSE-PROG.
;;
;; preview.s - AR_PrintPreview: la vista previa de lo que imprime una función,
;; en una ventana (VISTAACC.ARM, un accesorio: src/base/acc_mod.inc). Aquí se
;; aloja como una ventana más del programa, con sus funciones; los botones
;; (otra hoja, ampliar, imprimir, PDF y móvil) los da el módulo.

        .module ar_preview
        .include "ar.inc"
        .globl  _ar_result, _ar_job, _ar_job_drop, _AR_event, _ar_window
        .globl  _AR_OpenWindow, _AR_CloseWindow, _AR_IsHD, _AR_error, _ar_choose

AC_INFO         = 0
AC_DIBUJA       = 1
AC_CLIC         = 2
AC_TECLA        = 3
AC_CIERRA       = 4
AC_PDF          = 5
ACP_CIERRA      = 7
ACP_PDF         = 8
AHP_RUTA        = 7                     ; (el bloque de AC_PDF)
AHP_NOMBRE      = AHP_RUTA + 64
AHP_TEXTO       = AHP_NOMBRE + 13
AHP_TAM         = AHP_TEXTO + 40
DOC             = 64                    ; (y detrás, el nombre del documento)
TITLE           = 24
PUT_P2          = 0x24                  ; (las rutinas del mapper)
HD_TITLE        = 20                    ; (VT_ALTO de la HD)

        .area   _DATA
module: .ds     1                       ; 0: cerrada
segment:.ds     1
base:   .ds     1
number: .ds     2                       ; el trabajo
document: .ds   DOC                     ; el nombre del documento (se usa cuando el
                                        ; usuario pide el PDF)
title:  .ds     TITLE
r_hl:   .ds     2                       ; (call_module)
r_de:   .ds     2
r_bc:   .ds     2
r_entry: .ds    2

        .area   _ATEXIT
        call    drop

        .area   _CODE
window:                                 ; (una AR_Window: todo, hasta el final)
        .dw     title
w_size: .dw     0, 0
        .dw     0, 0
        .dw     draw, click, 0, key, 0, 0, close
        .dw     0, 0, 0, 0, 0, 0, 0     ; restore, buttons, menus, form, list,
                                        ; tabs, status
        .db     0                       ; parts
w_background:
        .db     0
        .ds     16
w_number:
        .db     0

;; ---- (función, nombre del documento o 0) -> el error ----
_AR_PrintPreview::
        ld      hl, #4
        add     hl, sp
        ld      e, (hl)
        inc     hl
        ld      d, (hl)
        ld      hl, #document
        ld      (hl), #0
        ld      a, d
        or      a, e
        jr      Z, 4$
        ld      b, #DOC - 1
3$:
        ld      a, (de)
        ld      (hl), a
        inc     hl
        inc     de
        or      a, a
        jr      Z, 4$
        djnz    3$
        ld      (hl), b
4$:
        call    close                   ; (la de antes)
        pop     bc
        pop     hl
        push    hl
        push    bc
        call    _ar_job
        jp      C, _ar_result
        ld      (number), hl
        ld      hl, #name
        ld      c, #13                  ; (MOD_ACCESORIO)
        SIS     SIS_MOD_CARGA
        jr      C, no
        ld      (module), a
        ld      b, a
        SIS     SIS_MOD_DONDE
        ld      (segment), a
        ld      a, h
        ld      (base), a
        ld      hl, (number)
        ld      a, #AC_INFO
        call    call_module             ; HL = el título, BC = el ancho, DE = el
        push    de                      ; alto
        push    bc
        call    copy_title
        pop     bc
        ld      hl, #8 + 7              ; la ventana entera: en la clásica, 8 y
        add     hl, bc                  ; 14 más; en la HD, 2 y HD_TITLE + 1
        ld      a, l                    ; (el ancho, de 8 en 8)
        and     a, #0xF8
        ld      l, a
        ld      (w_size), hl
        call    _AR_IsHD
        ld      a, l
        or      a, a
        ld      a, #255                 ; (dibuja él todo lo de dentro)
        ld      hl, #14
        jr      Z, 1$
        xor     a, a                    ; (la HD: el ancho puede no ser múltiplo
        ld      hl, #HD_TITLE + 1       ; de 8, y a la derecha queda un poco)
1$:
        ld      (w_background), a
        pop     de
        add     hl, de
        ld      (w_size + 2), hl
        ld      hl, #window
        push    hl
        call    _AR_OpenWindow
        pop     af
        ld      a, l
        ld      (w_number), a
        or      a, a
        ld      l, a
        jr      Z, 2$
        ld      l, #0
        ret
2$:
        ld      a, (_AR_error)
        push    af
        call    drop
        pop     af
        scf
        jp      _ar_result
no:
        ld      hl, (number)
        call    _ar_job_drop
        jp      _ar_result
name:   .asciz  "VISTAACC.ARM"

;; Fuera: el módulo borra el trabajo si no se ha impreso
drop:
        ld      a, (module)
        or      a, a
        ret     Z
        ld      hl, #0
        ld      a, #AC_CIERRA
        call    call_module
        ld      hl, #module
        ld      b, (hl)
        ld      (hl), #0
        SIS     SIS_MOD_SUELTA
        ret

;; ---- Las funciones de su ventana ----
close:
        ld      a, (module)
        or      a, a
        ret     Z
        call    drop
        ld      a, (w_number)
        ld      b, a
        push    bc
        inc     sp
        call    _AR_CloseWindow
        inc     sp
        ret
draw:
        ld      a, #AC_DIBUJA
        jp      call_module
click:
        ld      hl, (_AR_event + EVO_X)
        ld      de, (_AR_event + EVO_Y)
        ld      a, #AC_CLIC
        jr      asks
key:
        ld      a, #AC_TECLA
asks:
        call    call_module
        ret     NC
        ld      a, b                    ; lo que pide
        cp      a, #ACP_CIERRA
        jr      Z, close
        cp      a, #ACP_PDF
        ret     NZ
;; El PDF: el bloque, en la pila (la página 3), lo prepara el módulo (AC_PDF
;; con C = 0): el selector para guardar, su título y el nombre; y luego lo
;; escribe (C = 1), o deja ahí el aviso
        ld      hl, #-(AHP_TAM + DOC)
        add     hl, sp
        ld      sp, hl
        push    hl
        ld      de, #AHP_TAM
        add     hl, de
        ex      de, hl
        push    de
        ld      hl, #document
        ld      bc, #DOC
        ldir
        pop     de
        pop     hl
        ld      c, #0
        ld      a, #AC_PDF
        call    call_module
        ld      hl, #0
        add     hl, sp
        call    _ar_choose              ; (choose.s: L = 1, elegido)
        dec     l
        jr      NZ, 9$
        ld      hl, #AHP_RUTA           ; ¿ya está?
        add     hl, sp
        ex      de, hl
        ld      a, #1
        SIS     SIS_F_ABRE
        jr      C, 1$
        SIS     SIS_F_CIERRA
        ld      hl, #AHP_NOMBRE
        add     hl, sp
        ld      c, #0
        SIS     SIS_D_GUARDAR
        or      a, a
        jr      NZ, 9$
1$:
        ld      hl, #AHP_RUTA
        add     hl, sp
        ld      c, #1
        ld      a, #AC_PDF
        call    call_module
        or      a, a
        jr      Z, 9$
        ld      hl, #AHP_TEXTO
        add     hl, sp
        ld      de, #buttons
        SIS     SIS_D_AVISO
9$:
        ld      hl, #AHP_TAM + DOC
        add     hl, sp
        ld      sp, hl
        ret
buttons:
        .dw     ok, 0
ok:     .asciz  "OK"

;; ---- La función A del módulo, con HL, DE y C (y en A, la tecla). Su segmento
;; se pone en la página 2 desde un trozo de código en la pila, porque esto y las
;; variables pueden estar en ella. Deja lo que ella deje ----
call_module:
        ld      (r_hl), hl
        ld      b, a                    ; 8020h + 3 * A, desde donde esté
        add     a, a
        add     a, b
        add     a, #0x20
        ld      l, a
        ld      a, (base)
        ld      h, a
        ld      (r_entry), hl
        ld      b, #0
        ld      (r_bc), bc
run_stub:                               ; r_entry, r_hl, DE, r_bc
        ld      (r_de), de
        push    ix
        ld      hl, #-STUB
        add     hl, sp
        ld      sp, hl
        push    hl
        ex      de, hl
        ld      hl, #stub
        ld      bc, #STUB
        ldir
        pop     ix
        ld      a, (segment)
        ld      s_seg - stub (ix), a
        ld      a, (_AR_event + EVO_CODE)
        ld      s_a - stub (ix), a
        ld      hl, (r_hl)
        ld      s_hl - stub (ix), l
        ld      s_hl + 1 - stub (ix), h
        ld      hl, (r_de)
        ld      s_de - stub (ix), l
        ld      s_de + 1 - stub (ix), h
        ld      hl, (r_bc)
        ld      s_bc - stub (ix), l
        ld      s_bc + 1 - stub (ix), h
        ld      hl, (r_entry)
        ld      s_entry - stub (ix), l
        ld      s_entry + 1 - stub (ix), h
        ld      hl, (SIS_MAP_RUT)
        ld      de, #PUT_P2
        add     hl, de
        ld      s_put1 - stub (ix), l
        ld      s_put1 + 1 - stub (ix), h
        ld      s_put2 - stub (ix), l
        ld      s_put2 + 1 - stub (ix), h
        inc     hl
        inc     hl
        inc     hl                      ; (GET_P2)
        ld      s_get - stub (ix), l
        ld      s_get + 1 - stub (ix), h
        call    1$
        ld      (r_hl), hl
        push    af
        pop     hl
        ld      (r_bc), hl
        ld      hl, #STUB
        add     hl, sp
        ld      sp, hl
        pop     ix
        ld      hl, (r_bc)
        push    hl
        ld      hl, (r_hl)
        pop     af
        ret
1$:
        jp      (ix)

stub:
        .db     0xCD                    ; CALL GET_P2
s_get:  .dw     0
        push    af
        .db     0x3E                    ; LD A,el segmento
s_seg:  .db     0
        .db     0xCD                    ; CALL PUT_P2
s_put1: .dw     0
        .db     0x21                    ; LD HL
s_hl:   .dw     0
        .db     0x11                    ; LD DE
s_de:   .dw     0
        .db     0x01                    ; LD BC
s_bc:   .dw     0
        .db     0x3E                    ; LD A
s_a:    .db     0
        .db     0xCD                    ; la función
s_entry:
        .dw     0
        ex      (sp), hl
        push    af
        ld      a, h
        .db     0xCD                    ; CALL PUT_P2: la de antes
s_put2: .dw     0
        pop     af
        pop     hl
        ret
stub_end:
STUB            = stub_end - stub

;; El título del módulo (HL, en su segmento), a title: LDIR y RET, y adonde
;; copian, en la pila
copy_title:
        ld      (r_hl), hl
        ld      hl, #-TITLE
        add     hl, sp
        ld      sp, hl
        ex      de, hl
        ld      hl, #0x00C9
        push    hl
        ld      hl, #0xB0ED
        push    hl
        ld      hl, #0
        add     hl, sp
        ld      (r_entry), hl
        ld      hl, #TITLE - 1
        ld      (r_bc), hl
        call    run_stub
        pop     hl
        pop     hl
        ld      hl, #0
        add     hl, sp
        ld      de, #title
        ld      bc, #TITLE - 1
        ldir
        inc     hl
        ld      sp, hl
        xor     a, a
        ld      (de), a
        ret
