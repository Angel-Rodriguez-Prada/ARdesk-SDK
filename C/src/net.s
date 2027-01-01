;; ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
;; MIT License: see the file LICENSE-PROG.
;;
;; net.s - La red, por RED.ARM (docs/guia-programacion.md, 10): una conexión
;; TCP a la vez. El módulo se carga con la primera función que lo necesita y se
;; queda; al acabar el programa se cierra la conexión y se suelta. Ve las
;; páginas 0 y 3 del programa: lo que se le pasa y lo que da van por la pila.

        .module ar_net
        .include "ar.inc"
        .globl  _ar_result

MOD_RED         = 6
R_INICIA        = 1
R_CONECTA       = 2
R_ENVIA         = 3
R_RECIBE        = 4
R_CIERRA        = 5
R_ESCUCHA       = 11
R_CONEXION      = 12
R_MI_IP         = 13
PIECE           = 256
HOST_MAX        = 64                    ; (el módulo no admite más)

        .area   _DATA
module: .ds     1                       ; 0: sin cargar
got:    .ds     2                       ; (recibir) los que van

        .area   _ATEXIT
        call    drop

        .area   _CODE
;; La función A del módulo, con HL
net:
        push    bc
        push    de
        push    af
        ld      a, (module)
        ld      b, a
        pop     af
        SIS     SIS_MOD_LLAMA
        pop     de
        pop     bc
        ret

;; Cargado y con red; si no, carry y A = el error
begin:
        ld      a, (module)
        or      a, a
        ret     NZ
        ld      hl, #name
        ld      c, #MOD_RED
        SIS     SIS_MOD_CARGA
        ret     C
        ld      (module), a
        ld      a, #R_INICIA
        call    net
        ret     NC
        call    unload
        ld      a, #E_NET
        scf
        ret
drop:
        ld      a, (module)
        or      a, a
        ret     Z
        ld      a, #R_CIERRA            ; (siempre antes de soltarlo)
        call    net
unload:
        ld      hl, #module
        ld      b, (hl)
        ld      (hl), #0
        SIS     SIS_MOD_SUELTA
        ret
name:   .asciz  "RED.ARM"

;; (el nombre o la IP, el puerto) -> el error
_AR_NetConnect::
        push    ix
        ld      ix, #4
        add     ix, sp
        ld      l, 0 (ix)
        ld      h, 1 (ix)
        ld      b, #HOST_MAX
4$:
        ld      a, (hl)
        inc     hl
        or      a, a
        jr      Z, 5$
        djnz    4$
        ld      a, #E_HOST
        scf
        jp      9$
5$:
        ld      a, #1                   ; (puede tardar: el ratón de espera)
        SIS     SIS_ESPERA
        call    begin
        jr      C, 6$
        ld      hl, #-(4 + HOST_MAX)
        add     hl, sp
        ld      sp, hl
        ex      de, hl
        ld      hl, #4
        add     hl, de
        ex      de, hl
        ld      (hl), e
        inc     hl
        ld      (hl), d
        inc     hl
        ld      a, 2 (ix)
        ld      (hl), a
        inc     hl
        ld      a, 3 (ix)
        ld      (hl), a
        ld      l, 0 (ix)
        ld      h, 1 (ix)
        ld      b, #HOST_MAX - 1
1$:
        ld      a, (hl)
        ld      (de), a
        inc     hl
        inc     de
        or      a, a
        jr      Z, 2$
        djnz    1$
        xor     a, a
        ld      (de), a
2$:
        ld      hl, #0
        add     hl, sp
        ld      a, #R_CONECTA
        call    net
        ld      hl, #4 + HOST_MAX       ; (sin tocar el carry)
        ld      a, #E_HOST
        push    af
        pop     bc
        add     hl, sp
        ld      sp, hl
        push    bc
        jr      7$
6$:
        push    af
7$:
        ld      a, #0
        SIS     SIS_ESPERA
        pop     af
9$:
        pop     ix
        jp      _ar_result

;; (el puerto): espera a otro
_AR_NetListen::
        call    begin
        jp      C, _ar_result
        ld      a, #R_CIERRA            ; (la de antes)
        call    net
        ld      hl, #2                  ; (el puerto, ya en la pila)
        add     hl, sp
        ld      a, #R_ESCUCHA
        call    net
        ld      a, #E_HOST
        jp      _ar_result

;; 0, aún no; 1, hecha; 2, cerrada (o no hay)
_AR_NetStatus::
        ld      a, (module)
        or      a, a
        jr      Z, 1$
        ld      a, #R_CONEXION
        call    net
        ld      l, a
        ret     NC
1$:
        ld      l, #2
        ret

_AR_NetClose::
        ld      a, (module)
        or      a, a
        ret     Z
        ld      a, #R_CIERRA
        jp      net

;; (datos, cuántos) -> el error
_AR_NetSend::
        push    ix
        ld      ix, #4
        add     ix, sp
        call    connected
        jr      C, 9$
        ld      hl, #-(4 + PIECE)
        add     hl, sp
        ld      sp, hl
1$:
        ld      c, 2 (ix)               ; BC = lo que queda
        ld      b, 3 (ix)
        ld      a, b
        or      a, c
        jr      Z, 3$                   ; (sin carry)
        ld      a, b
        or      a, a
        jr      Z, 2$
        ld      bc, #PIECE
2$:
        ld      hl, #0
        add     hl, sp
        ex      de, hl
        ld      hl, #4
        add     hl, de
        ex      de, hl                  ; HL = DW datos, DW cuántos; DE = aquí
        ld      (hl), e
        inc     hl
        ld      (hl), d
        inc     hl
        ld      (hl), c
        inc     hl
        ld      (hl), b
        ld      l, 2 (ix)
        ld      h, 3 (ix)
        or      a, a
        sbc     hl, bc
        ld      2 (ix), l
        ld      3 (ix), h
        ld      l, 0 (ix)
        ld      h, 1 (ix)
        ldir
        ld      0 (ix), l
        ld      1 (ix), h
        ld      hl, #0
        add     hl, sp
        ld      a, #R_ENVIA
        call    net
        jr      NC, 1$
3$:
        ld      a, #E_CLOSED
        push    af
        pop     bc
        ld      hl, #4 + PIECE
        add     hl, sp
        ld      sp, hl
        push    bc
        pop     af
9$:
        pop     ix
        jp      _ar_result

;; (sin red pedida: como cerrada)
connected:
        ld      a, (module)
        cp      a, #1
        ld      a, #E_CLOSED
        ret

;; (búfer, cuántos como mucho) -> los que han llegado, sin esperar
_AR_NetReceive::
        push    ix
        ld      ix, #4
        add     ix, sp
        ld      hl, #0
        ld      (got), hl
        call    connected
        jp      C, 9$
        ld      hl, #-(6 + PIECE)
        add     hl, sp
        ld      sp, hl
1$:
        ld      c, 2 (ix)
        ld      b, 3 (ix)
        ld      a, b
        or      a, c
        jr      Z, 3$
        ld      a, b
        or      a, a
        jr      Z, 2$
        ld      bc, #PIECE
2$:
        ld      hl, #0
        add     hl, sp
        ex      de, hl
        ld      hl, #6
        add     hl, de
        ex      de, hl
        ld      (hl), e
        inc     hl
        ld      (hl), d
        inc     hl
        ld      (hl), c
        inc     hl
        ld      (hl), b
        inc     hl
        xor     a, a
        ld      (hl), a
        inc     hl
        ld      (hl), a
        ld      hl, #0
        add     hl, sp
        push    bc
        ld      a, #R_RECIBE
        call    net
        pop     de                      ; DE = los pedidos
        jr      C, 4$
        ld      hl, #4
        add     hl, sp
        ld      c, (hl)
        inc     hl
        ld      b, (hl)                 ; BC = los que han llegado
        inc     hl
        ld      a, b
        or      a, c
        jr      Z, 3$
        push    de
        push    bc
        ld      e, 0 (ix)
        ld      d, 1 (ix)
        ldir
        ld      0 (ix), e
        ld      1 (ix), d
        pop     bc
        ld      hl, (got)
        add     hl, bc
        ld      (got), hl
        ld      l, 2 (ix)
        ld      h, 3 (ix)
        or      a, a
        sbc     hl, bc
        ld      2 (ix), l
        ld      3 (ix), h
        pop     hl                      ; ¿todos los pedidos? Puede haber más
        or      a, a
        sbc     hl, bc
        jr      Z, 1$
3$:
        xor     a, a
        jr      5$
4$:                                     ; cerrada: si ha llegado algo, eso
        ld      hl, (got)
        ld      a, h
        or      a, l
        jr      NZ, 3$
        ld      a, #R_CONEXION          ; (o esperando aún al otro: nada)
        call    net
        jr      NC, 3$
5$:
        ld      a, #E_CLOSED
        push    af
        pop     bc
        ld      hl, #6 + PIECE
        add     hl, sp
        ld      sp, hl
        push    bc
        pop     af
9$:
        pop     ix
        call    _ar_result
        ld      hl, (got)
        ret

;; (16 letras) -> el error: la IP de este MSX, "192.168.1.20"
_AR_NetAddress::
        pop     bc
        pop     de
        push    de
        push    bc
        xor     a, a
        ld      (de), a
        push    de
        call    begin
        pop     de
        jp      C, _ar_result
        push    de
        push    hl                      ; (los 4 bytes, en la pila)
        push    hl
        ld      hl, #0
        add     hl, sp
        ld      a, #R_MI_IP
        call    net
        pop     bc
        pop     hl
        pop     de
        ld      a, #E_NET
        jp      C, _ar_result
        push    hl
        ld      a, c
        call    number
        call    dot
        ld      a, b
        call    number
        call    dot
        pop     hl
        push    hl
        ld      a, l
        call    number
        call    dot
        pop     hl
        ld      a, h
        call    number
        xor     a, a
        ld      (de), a
        jp      _ar_result
dot:
        ld      a, #0x2E
        jr      letter
;; A en texto, a DE. Conserva BC
number:
        ld      h, #0                   ; (H: ya ha salido una cifra)
        ld      l, #100
        call    digit
        ld      l, #10
        call    digit
        add     a, #0x30
letter:
        ld      (de), a
        inc     de
        ret
digit:
        push    bc
        ld      b, #0xFF
1$:
        inc     b
        sub     a, l
        jr      NC, 1$
        add     a, l
        ld      c, a
        ld      a, b
        or      a, h
        jr      Z, 2$
        ld      h, #0x80
        ld      a, b
        add     a, #0x30
        ld      (de), a
        inc     de
2$:
        ld      a, c
        pop     bc
        ret
