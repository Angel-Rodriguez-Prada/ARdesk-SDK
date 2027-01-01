;; ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
;; MIT License: see the file LICENSE-PROG.
;;
;; sound.s - AR_Sound, AR_Noise, AR_Silence: un sonido que se apaga solo, con
;; la envolvente del PSG (The MSX Red Book, registros 7, 8 y 11 a 13: 6991
;; pasos por segundo): no hay que estar pendiente de él. Solo el canal A. Los
;; registros 14 y 15 (el ratón) no se tocan, y en el 7, el bit 7 a 1 y el 6
;; a 0 (docs/guia-programacion.md, 11).

        .module ar_sound

        .area   _ATEXIT
        call    _AR_Silence

        .area   _CODE
;; (la frecuencia, en Hz; las décimas de segundo)
_AR_Sound::
        ld      hl, #2
        add     hl, sp
        ld      e, (hl)
        inc     hl
        ld      d, (hl)
        inc     hl
        ld      a, (hl)
        push    af
        ;; HL = 111861 / DE (1789772,5 / 16), 4095 como mucho
        ld      a, d
        or      a, a
        jr      NZ, 1$
        ld      a, e
        cp      a, #28
        jr      NC, 1$
        ld      e, #28
1$:
        ld      hl, #0xB4F5             ; A:HL = 1B4F5h = 111861
        ld      a, #1
        ld      bc, #0
2$:
        inc     bc
        or      a, a
        sbc     hl, de
        sbc     a, #0
        jr      NC, 2$
        dec     bc
        ld      a, b
        or      a, c
        jr      NZ, 3$
        inc     c
3$:
        ld      e, c                    ; registros 0 y 1
        ld      c, b
        ld      b, #1
        ld      d, #0
        di
        call    psg
        ld      d, #1
        ld      e, c
        call    psg
        ld      e, #0xBE                ; el 7: solo el tono de A
        jr      play

;; (las décimas de segundo)
_AR_Noise::
        ld      hl, #2
        add     hl, sp
        ld      a, (hl)
        push    af
        di
        ld      de, #(6 * 256) + 16     ; el 6: el tono del ruido, el medio
        call    psg
        ld      e, #0xB7                ; el 7: solo el ruido de A
play:
        ld      d, #7
        call    psg
        pop     af                      ; 699 pasos por décima; 93 como mucho
        or      a, a
        jr      NZ, 1$
        inc     a
1$:
        cp      a, #94
        jr      C, 2$
        ld      a, #93
2$:
        ld      b, a
        ld      hl, #0
        ld      de, #699
3$:
        add     hl, de
        djnz    3$
        ld      d, #11
        ld      e, l
        call    psg
        ld      d, #12
        ld      e, h
        call    psg
        ld      de, #(8 * 256) + 16     ; el volumen, el de la envolvente
        call    psg
        ld      de, #(13 * 256) + 0     ; de más a menos, una vez
        call    psg
        ei
        ret

_AR_Silence::
        ld      de, #(8 * 256) + 0
        di
        call    psg
        ld      de, #(7 * 256) + 0xB8   ; (como lo deja la BIOS)
        call    psg
        ei
        ret

psg:                                    ; E, al registro D (con DI)
        ld      a, d
        out     (0xA0), a
        ld      a, e
        out     (0xA1), a
        ret
