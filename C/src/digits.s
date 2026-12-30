;; ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
;; MIT License: see the file LICENSE-PROG.
;;
;; digits.s - AR_DigitsOnly: el filtro de un campo (AT_FILTRO, src/base/lib/
;; campo.inc): A = la letra -> carry si vale, y A la que se pone.

        .module ar_digits
        .area   _CODE
_AR_DigitsOnly::
        cp      a, #0x30
        ccf
        ret     NC
        cp      a, #0x3A
        ret
