;; ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
;; MIT License: see the file LICENSE-PROG.
;;
;; info.s - AR_info, la cabecera .ARP de serie («Program», para la clásica y
;; la HD): entra solo si el programa no pone la suya (AR_PROGRAM). El fichero
;; que sale del enlazador, desde la dirección 0, ya es el .ARP: 256 bytes de
;; cabecera y el programa en 0100h.

        .module ar_info
        .area   _HEADER_INFO (ABS)
        .org    0x0000
_AR_info::
        .ascii  "ARDP"
        .db     1, 12, 0, 0, 128, 0     ; F_SIS + F_HD; sin orden en el grupo
        .ds     22
        .asciz  "Program"
        .ds     56
