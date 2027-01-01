; ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
; MIT License: see the file LICENSE-PROG.
;
; ============================================================
; arp.inc - La cabecera .ARP, escrita en el propio fuente: al ensamblar
; (sjasmplus, con --raw), sale el .ARP entero, sin otra herramienta (el
; paquete de programación, la plantilla: tools/kit.py). Va antes de
; «ORG 0100h»:
;
;       ARP_CABECERA "Mi programa", F_SIS+F_HD
;       LUA ALLPASS
;       icono {
;       "................................",    ; 20 filas de 32 puntos:
;       ...                                     ; . transparente, # negro,
;       }                                       ; o blanco, + gris
;       ENDLUA
;       ORG 0100h
;
; La cabecera (manual de programación, «El fichero .ARP»): ARDP, la versión
; 1, las banderas, sin acción (0), la memoria que haya (0), su sitio en el
; grupo (128: detrás de los de ARdesk), el dibujo de la HD (0: el de un
; programa); el nombre, de 12 letras como mucho, en el sitio del español
; (los demás idiomas, vacíos: el español también); el icono, 32 x 20 con 2
; bits por punto (los bytes 96 a 255).
; ============================================================

; Las banderas (byte 5; las mismas que base/arp_defs.inc)
    IFNDEF F_SIS
F_MODO      EQU 1           ; cambia el modo de pantalla (no es ligero)
F_RED       EQU 2           ; necesita la red
F_SIS       EQU 4           ; un programa de ARdesk (usa el sistema)
F_HD        EQU 8           ; también para ARdesk HD
F_NO_V9990  EQU 64          ; (la clásica: no funciona en la pantalla de la
                            ; V9990)
F_MINI      EQU 128         ; (la clásica, desde la 2.1) con F_MODO: se puede minimizar
    ENDIF

    MACRO ARP_CABECERA nombre?, banderas?
    ORG 0
    DB "ARDP", 1, banderas?, 0, 0, 128, 0, 0
    BLOCK 32 - $, 0
    DB nombre?
    ASSERT $ <= 32 + 12         ; (el nombre: 12 letras como mucho)
    BLOCK 96 - $, 0
    ENDM

    LUA ALLPASS
    function icono(filas)
        local color = { ['.'] = 0, ['#'] = 1, ['o'] = 2, ['+'] = 3 }
        if sj.current_address ~= 96 then
            sj.error("arp.inc: el icono va justo detras de ARP_CABECERA")
        end
        if #filas ~= 20 then
            sj.error("arp.inc: el icono tiene 20 filas", #filas)
        end
        for n, f in ipairs(filas) do
            if #f ~= 32 then
                sj.error("arp.inc: cada fila del icono tiene 32 puntos; la fila", n)
            end
            for i = 1, 32, 4 do
                local b = 0
                for k = 0, 3 do
                    local c = color[f:sub(i + k, i + k)]
                    if c == nil then
                        sj.error("arp.inc: en el icono solo valen . # o +; la fila", n)
                        c = 0
                    end
                    b = b * 4 + c
                end
                sj.add_byte(b)
            end
        end
    end
    ENDLUA
