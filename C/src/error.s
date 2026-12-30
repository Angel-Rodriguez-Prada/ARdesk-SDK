;; ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
;; MIT License: see the file LICENSE-PROG.
;;
;; error.s - AR_error, y cómo acaba una función que devuelve un error: con
;; el carry y A de la llamada al sistema.

        .module ar_error
        .area   _DATA
_AR_error::
        .ds     1

        .area   _CODE
_ar_result::
        jr      C, 1$
        xor     a, a
1$:
        ld      (_AR_error), a
        ld      l, a
        ret
