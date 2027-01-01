;; ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
;; MIT License: see the file LICENSE-PROG.
;;
;; doserr.s - Un error del DOS 2, como los de la librería (AR_ERR_*).

        .module ar_doserr
        .include "ar.inc"
        .globl  _ar_result

        .area   _CODE
;; El error A del DOS (0, ninguno) -> como los de la librería, y vuelve
_ar_dos_result::
        or      a, a
        jp      Z, _ar_result
        cp      a, #0xF0                ; de F0h a FFh, los del disco
        jr      C, 3$
        ld      a, #7                   ; AR_ERR_DISK
        scf
        jp      _ar_result
3$:
        ld      hl, #errors - 1
1$:
        inc     hl
        ld      b, a
        ld      a, (hl)
        inc     hl
        or      a, a
        jr      Z, 2$
        cp      a, b
        ld      a, b
        jr      NZ, 1$
2$:
        ld      a, (hl)
        scf
        jp      _ar_result
errors: .db     0x9D, 7                                 ; .ABORT (como el sistema)
        .db     0xCB, 8, 0xCC, 8, 0xCD, 8               ; .FILEX .DIRX .SYSX
        .db     0xD4, 5, 0xD5, 5                        ; .DKFUL .DRFUL
        .db     0xD6, 4, 0xD7, 4                        ; .NODIR .NOFIL
        .db     0xD8, 9, 0xD9, 9, 0xDA, 9, 0xDB, 9      ; .PLONG a .IDRV
        .db     0, 3
