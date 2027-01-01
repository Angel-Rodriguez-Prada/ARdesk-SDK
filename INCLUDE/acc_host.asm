; ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
; MIT License: see the file LICENSE-PROG.
;
; ============================================================
; acc_host.asm - Alojar los accesorios independientes (docs/accesorios.md;
; base/ah_mod.inc), del lado del programa: abrir uno (su módulo y su
; ventana), pasarle los eventos de su ventana y cerrarlo. Lo incluye el marco
; de las aplicaciones (base/marco.asm, con DEFINE APP_ACCESORIOS) y, más
; adelante, DESK.
;
; - ACC_ABRE (A = el accesorio: ACC_NOTAS...): si ya está abierto, sube su
;   ventana; si no, carga su módulo (SIS MOD_CARGA, MOD_ACCESORIO), le pide
;   lo suyo (AC_INFO: el título, que se copia aquí, y lo de dentro) y abre su
;   ventana (ACC_VENTANA: de cada familia, acc_ventana.asm, con la copia
;   ah_copia). Cada uno, como una ventana más: los dos a la vez, si se
;   quiere (Angel, 30-11); uno de cada.
; - ACC_EVENTO, tras cada evento (A = SE_* y lo suyo): carry si era de la
;   ventana de un accesorio (SE_DIBUJA de ella; SE_CERRAR, SE_TECLA, SE_CLIC
;   y SE_TAMANO con ella arriba: el HL de SE_CERRAR es la del sistema) y ya
;   lo ha atendido su módulo; si no, NC y todo como estaba, para el programa
;   (también una tecla que el módulo no usa: los atajos del programa).
;   El botón derecho (SE_CLIC2) en la de uno, arriba: AC_TECLA con AC_K_CTX y
;   DE = ah_ctx, para que abra su menú (ctx_pila.asm); lo elegido en él
;   llega a ACC_EVENTO.ctx_k, que se lo da como una tecla (Cortar, ^X...).
; - ACC_CIERRA: todos (al salir el programa: MARCO_SALIR); cada uno guarda
;   lo suyo (AC_CIERRA), fuera su ventana y su módulo.
; - El Panel de control (ACC_PANEL, con DEFINE ACC_CON_PANEL: DESK) recibe
;   además lo elegido en sus desplegables (SE_MENU con CTL_ELEGIDO, con su
;   ventana arriba: AC_MENU) y, cada 64 imágenes (SE_IMAGEN, SE_NADA),
;   AC_IMAGEN; y puede pedir algo al programa (en B: ACC_PIDE).
; - Lo de cada uno, en ah_tabla (su módulo, su segmento, dónde) y ah_copias
;   (la copia de su ventana); el de ahora (ah_elige), en ah_mod, ah_seg,
;   ah_base, ah_cual y ah_copia.
; - Con DEFINE ACC_DATOS, quien lo aloja da sus datos al Panel, Impresoras
;   y Formatear (ACC_D_DATOS: A, DE, HL y C de AC_INFO) y atiende lo que
;   piden (ACC_PIDE): DESK, en las dos familias. Y lo que dice Notas en B
;   (si hay algo elegido: ACC_ELEGIDO), para apagar Cortar y Copiar.
; - En DESK de la clásica (DEFINE ACC_EN_DESK: clasica/desk_acc.asm), su
;   ventana es una de DESK (V_MODULO, en su tabla) y DESK reparte él los
;   eventos: sin ACC_EVENTO ni los menús; ACC_VENTANA, ACC_D_COPIA (la copia,
;   en su tabla) y ACC_D_SUBE, de DESK.
; - El módulo se llama con las páginas 0 y 1 del programa y su segmento en
;   la página 2 (ah_llama): puede llamar al sistema. Por eso esto y sus
;   variables tienen que estar por debajo de 8000h (ASSERT al final).
; - Con DEFINE ACC_CON_IMP (un programa que imprime: AREDIT, ARCALC),
;   Impresoras (IMPREACC.ARM) en su menú ARdesk: sin los datos de quien lo
;   aloja, lee y guarda él DESK.CFG; lo elegido en su desplegable (los
;   drivers), AC_MENU; y cada 64 imágenes, AC_IMAGEN (los trabajos).
; ============================================================

    IFDEF ACC_CON_PANEL     ; (lo de los desplegables y las franjas: DESK, o
    DEFINE AH_MENU          ; un programa con Impresoras)
    ENDIF
    IFDEF ACC_CON_IMP
    DEFINE AH_MENU
    ENDIF

    IFDEF ACC_CON_VISTA
; ---- ACC_VISTA_PREVIA: HL = la rutina de imprimir del programa (Archivo >
; Imprimir...), DE = la ruta del documento (0 o vacía: sin nombre; para
; proponer el nombre del PDF). La llama con SIS IMP IP_VISTA: el trabajo no
; va a la cola; el programa deja su número (lo que da IP_CIERRA, en HL) en
; ah_dato. Si lo hay, la vista previa (ACC_VISTA_ABRE); si no (cortado, o no
; se ha podido), sin IP_VISTA (IP_CORTA) ----
ACC_VISTA_PREVIA:
    LD (ah_pdf_doc),DE
    PUSH HL
    LD HL,0
    LD (ah_dato),HL
    LD A,IP_VISTA
    SIS IMP
    POP HL
    RET C
    CALL ah_hl
    LD HL,(ah_dato)
    LD A,H
    OR L
    JR NZ,.hay
    LD A,IP_CORTA
    SIS IMP
    RET
.hay:
    CALL ACC_VISTA_ABRE
    RET NC
    LD HL,(ah_dato)         ; (sin la vista previa: el trabajo, fuera)
    LD C,0
    LD A,IP_A_COLA
    SIS IMP
    SCF
    RET
; ---- ACC_VISTA_ABRE: HL = el número del trabajo (SIS IMP, IP_VISTA): la
; vista previa (la de antes, fuera: borra el suyo). Carry si no se ha podido ----
ACC_VISTA_ABRE:
    LD (ah_dato),HL
    LD A,ACC_VISTA
    CALL ah_elige
    CALL ah_cierra
    LD A,ACC_VISTA
    ENDIF
; ---- ACC_ABRE: A = el accesorio. Carry si no se ha podido ----
ACC_ABRE:
    CALL ah_elige
    LD A,(ah_mod)
    OR A
    JR Z,.carga
    IFDEF ACC_EN_DESK
    JP ACC_D_SUBE           ; ya abierto: arriba (DESK: desk_acc.asm)
    ELSE
    LD HL,(ah_copia)        ; ya abierto: arriba. Si estaba tapado (A = 1),
    SIS V_SUBE              ; el sistema deja en blanco lo de dentro
    OR A
    RET Z
    JR .dibuja
    ENDIF
.carga:
    IFDEF ACC_CON_PANEL
    IFNDEF ACC_EN_DESK      ; (en DESK de la clásica, Notas no es un módulo)
    XOR A                   ; (recién abierto: nada elegido)
    LD (ACC_ELEGIDO),A
    ENDIF
    ENDIF
    CALL ah_carga
    RET C
    CALL ACC_VENTANA        ; su ventana (cada familia), con ah_tit y ah_copia
    JR C,.sin_ventana
    IFDEF ACC_EN_DESK
    OR A                    ; (DESK la pinta al abrirla: DESK_DIBUJA)
    ELSE
.dibuja:
    LD A,AC_DIBUJA          ; (SIS V_ABRE la deja en blanco y no siempre da
    CALL ah_llama           ; SE_DIBUJA: lo de dentro, ya)
    OR A
    ENDIF
    RET
.sin_ventana:               ; (no caben más ventanas: fuera el módulo)
    CALL ah_suelta
    SCF
    RET
; (El módulo del de ahora, cargado, y lo suyo (AC_INFO: el título, a ah_tit)
; -> BC = el ancho, DE = el alto de lo de dentro. Carry si no se puede)
ah_carga:
    LD A,(ah_cual)
    ADD A,A
    LD E,A
    LD D,0
    LD HL,ah_nombres
    ADD HL,DE
    LD E,(HL)
    INC HL
    LD D,(HL)
    EX DE,HL
    LD C,MOD_ACCESORIO
    SIS MOD_CARGA
    RET C
    LD (ah_mod),A
    LD B,A
    SIS MOD_DONDE
    LD (ah_seg),A
    LD A,H
    LD (ah_base),A
    CALL ah_guarda
    XOR A                   ; (el Panel: lo que tenga el programa, A, DE
    LD (ah_k),A             ; y HL: acc_mod.inc, AC_INFO; DESK, ACC_D_DATOS)
    IFDEF ACC_DATOS         ; (quien lo aloja da sus datos: DESK, las dos
    LD A,(ah_cual)          ; familias; el Panel, Impresoras y Formatear)
    CP ACC_PANEL
    CALL NC,ACC_D_DATOS
    LD (ah_k),A
    ENDIF
    IFDEF ACC_CON_VISTA     ; (la vista previa: HL = su trabajo)
    LD HL,(ah_dato)
    ENDIF
    LD A,AC_INFO            ; (copia el título: ah_llama)
    CALL ah_llama          ; -> BC = el ancho, DE = el alto
    OR A
    RET

; ---- ACC_CIERRA: todos (cada uno guarda; fuera su ventana y su módulo) ----
ACC_CIERRA:
    LD A,ACC_N-1
.uno:
    PUSH AF
    CALL ah_elige
    CALL ah_cierra
    POP AF
    DEC A
    JP P,.uno
    RET
; (El de ahora: guarda, fuera su ventana y su módulo)
ah_cierra:
    LD A,(ah_mod)
    OR A
    RET Z
    IFDEF APP_ACCESORIOS    ; (L: ¿se sale del programa? DE = su ventana: el
    LD HL,(marco_salir)     ; módulo lo apunta para que DESK la abra,
    LD DE,(ah_copia)        ; acc_apunta.asm)
    ENDIF
    IFDEF ACC_EN_DESK
    LD L,0                  ; (DESK: nada que apuntar)
    ENDIF
    LD A,AC_CIERRA
    CALL ah_llama
    IFNDEF ACC_EN_DESK      ; (DESK quita él su ventana: VENT_CIERRA)
    LD HL,(ah_copia)
    SIS V_QUITA
    ENDIF
ah_suelta:
    LD A,(ah_mod)
    LD B,A
    SIS MOD_SUELTA
    XOR A
    LD (ah_mod),A
; (Lo del de ahora, a su sitio en ah_tabla)
ah_guarda:
    CALL ah_sitio
    EX DE,HL
    LD HL,ah_mod
    LD BC,3
    LDIR
    IFNDEF ACC_EN_DESK      ; (y su marca en el menú ARdesk: abierto, 3)
    LD A,(ah_cual)
    CP AH_MARCAS
    RET NC
    ADD A,A
    ADD A,A
    LD E,A
    LD D,0
    LD HL,ah_lista+3
    ADD HL,DE
    LD (HL),1
    LD A,(ah_mod)
    OR A
    RET Z
    LD (HL),3
    ENDIF
    RET
; (HL = su sitio en ah_tabla: 3 por accesorio)
ah_sitio:
    LD A,(ah_cual)
    LD E,A
    ADD A,A
    ADD A,E
    LD E,A
    LD D,0
    LD HL,ah_tabla
    ADD HL,DE
    RET
; (El accesorio A, el de ahora: lo suyo, a ah_mod, ah_seg, ah_base; su
; copia, ah_copia, y su título, ah_tit. Conserva BC, DE y HL)
ah_elige:
    PUSH BC
    PUSH DE
    PUSH HL
    LD (ah_cual),A
    CALL ah_sitio
    LD DE,ah_mod
    LD BC,3
    LDIR
    IFDEF ACC_EN_DESK
    CALL ACC_D_COPIA        ; (DESK: la de su ventana, en su tabla; 0, ninguna)
    ELSE
    LD A,(ah_cual)
    LD HL,ah_copias
    LD DE,VA_TAM
    OR A
    JR Z,.copia
.suma:
    ADD HL,DE
    DEC A
    JR NZ,.suma
.copia:
    ENDIF
    LD (ah_copia),HL
    LD A,(ah_cual)          ; y su título (24 por accesorio)
    IFNDEF ACC_EN_DESK      ; (Notas y la Calculadora, su nombre en el menú, en
    LD HL,txt_acc_notas     ; el idioma puesto: el del módulo, en español)
    OR A
    JR Z,.titulo
    LD HL,txt_acc_calc
    DEC A
    JR Z,.titulo
    ASSERT ACC_NOTAS == 0 && ACC_CALC == 1
    ENDIF
    ADD A,A
    ADD A,A
    ADD A,A
    LD E,A
    ADD A,A
    ADD A,E
    LD E,A
    LD D,0
    IFDEF ACC_EN_DESK
    LD HL,ah_titulos
    ELSE
    LD HL,ah_titulos-(ACC_TIT_MAX+1)    ; (desde el tercero)
    ENDIF
    ADD HL,DE
.titulo:
    LD (ah_tit),HL
    ASSERT ACC_TIT_MAX+1 == 24
    POP HL
    POP DE
    POP BC
    RET
    IFNDEF ACC_EN_DESK      ; (DESK reparte él los eventos: desk_acc.asm)
; (HL = una ventana: el accesorio abierto que la tiene, el de ahora, y NC;
; carry si no es de ninguno. Conserva BC, DE y HL)
ah_de_copia:
    PUSH BC
    PUSH DE
    LD B,ACC_N
.mira:
    LD A,B
    DEC A
    CALL ah_elige
    LD A,(ah_mod)
    OR A
    JR Z,.otro
    LD DE,(ah_copia)
    LD A,L
    CP E
    JR NZ,.otro
    LD A,H
    CP D
    JR Z,.si                ; (NC)
.otro:
    DJNZ .mira
    SCF
.si:
    POP DE
    POP BC
    RET

; ---- ACC_EVENTO: A = el evento (y lo suyo) -> carry si era de un
; accesorio ----
ACC_EVENTO:
    LD (ah_ev),A
    IFDEF ACC_CON_RED       ; (el aviso de la red, «Abrir Red»: ahora, ya con
    PUSH AF                 ; el programa en su bucle)
    PUSH HL
    IFDEF HD                ; (no mientras se dibuja lo que tapaba el aviso: en
    CP SE_DIBUJA            ; la HD, con su recorte puesto, la ventana saldría
    JR Z,.sin_red           ; en blanco)
    ENDIF
    LD HL,red_abre
    LD A,(HL)
    LD (HL),0
    OR A
    JR Z,.sin_red
    PUSH BC
    PUSH DE
    LD A,ACC_RED_CEN
    CALL ACC_ABRE
    POP DE
    POP BC
.sin_red:
    POP HL
    POP AF
    ENDIF
    IFNDEF ACC_CON_PANEL
    CP SE_IMAGEN
    JP Z,ah_senal
    ENDIF
    PUSH HL                 ; (¿alguno abierto? su módulo, el primero de
    PUSH BC                 ; cada uno)
    LD HL,ah_tabla
    LD BC,ACC_N*256
.mira:
    LD A,(HL)
    OR C
    LD C,A
    INC HL
    INC HL
    INC HL
    DJNZ .mira
    OR A
    POP BC
    POP HL
    JR Z,.no
    LD A,(ah_ev)
    IFDEF ACC_CON_PANEL
    CP SE_MENU
    JP Z,.menu
    CP SE_IMAGEN
    JP Z,ah_imagen
    OR A                    ; (SE_NADA)
    JP Z,ah_imagen
    ENDIF
    IFDEF ACC_CON_IMP
    CP SE_MENU
    JP Z,.menu
    ENDIF
    CP SE_DIBUJA
    JR Z,.de_ella
    CP SE_CERRAR            ; (su HL es la del sistema, no la copia: la de
    JR Z,.arriba            ; arriba)
    CP SE_TECLA
    JR Z,.arriba
    CP SE_CLIC
    JR Z,.arriba
    CP SE_TAMANO
    JR Z,.arriba
    CP SE_CLIC2
    JR Z,.arriba
.no:
    LD A,(ah_ev)
    OR A                    ; (NC)
    RET
.de_ella:                   ; (HL = la ventana: ¿la de uno?)
    CALL ah_de_copia
    JR C,.no
    LD A,AC_DIBUJA
    CALL ah_llama
.suyo:
    SCF
    RET
.cierra:
    CALL ah_cierra
    SCF
    RET
; ---- .ctx_k: lo elegido en el menú del botón derecho de un accesorio
; (una acción, SE_MENU: A = la tecla), a él, como esa tecla ----
.ctx_k:
    LD C,A
    LD A,SE_TECLA
    LD (ah_ev),A
.arriba:                    ; (¿la de uno, arriba?)
    PUSH HL
    PUSH DE
    PUSH BC
    SIS V_ACTIVA
    CALL ah_de_copia
    POP BC
    POP DE
    POP HL
    JR C,.no
    LD A,(ah_ev)
    CP SE_TAMANO
    JR Z,.suyo              ; (movida: el sistema ya la ha copiado)
    CP SE_CERRAR
    JR Z,.cierra
    CP SE_TECLA
    IFDEF HD
    IFDEF ACC_CON_PANEL
    JP Z,.tecla             ; (DESK HD: el bloque del clic, .fuera)
    ELSE
    JR Z,.tecla
    ENDIF
    ELSE
    IFDEF ACC_DELANTE
    JP Z,.tecla             ; (con el menú ARdesk delante: más lejos)
    ELSE
    IFDEF ACC_CON_IMP
    JP Z,.tecla             ; (con el desplegable de Impresoras: más lejos)
    ELSE
    JR Z,.tecla
    ENDIF
    ENDIF
    ENDIF
    CP SE_CLIC2
    JR NZ,.izquierdo
    LD C,AC_K_CTX           ; (el botón derecho: su menú, con lo de ah_ctx)
    LD DE,ah_ctx
    JR .tecla
.izquierdo:
    IFNDEF HD
    LD D,0                  ; (la clásica: la y, en E)
    ENDIF
    LD (ah_px),HL           ; un clic: desde lo de dentro (desde donde dibuja:
    LD (ah_py),DE           ; CTL DIBUJA) y, en BC e IX, en la pantalla
    LD DE,ah_dentro
    LD HL,(ah_copia)
    SIS V_DENTRO_EN
    IFNDEF HD
    LD HL,(ah_dentro)       ; (la clásica: las órdenes, desde x + 3, de 4 en 4:
    INC HL                  ; clasica/sis3.asm, c3_origen)
    INC HL
    INC HL
    LD A,L
    AND 0FCh
    LD L,A
    LD (ah_dentro),HL
    ENDIF
    LD HL,(ah_px)
    LD DE,(ah_dentro)       ; x
    OR A
    SBC HL,DE
    PUSH HL
    LD HL,(ah_py)
    LD DE,(ah_dentro+2)     ; y
    OR A
    SBC HL,DE
    EX DE,HL
    POP HL
    IFDEF HD
    IFDEF ACC_CON_PANEL     ; (DESK HD: el único con el Panel que reparte aquí)
    LD BC,(ah_dentro+4)     ; ¿dentro de lo suyo? Si no, del programa: en
    OR A                    ; DESK HD, el escritorio también llega como
    SBC HL,BC               ; SE_CLIC, y con un accesorio arriba no se
    ADD HL,BC               ; podía abrir ningún icono (Angel, 6-12). En
    JR NC,.fuera            ; los programas, el sistema solo da los de
    EX DE,HL                ; dentro de la de arriba; DESK clásico reparte
    LD BC,(ah_dentro+6)     ; él (desk_acc.asm). Sin signo: a la izquierda
    OR A                    ; o encima, muy grande. (Así, sin AREDIT: no
    SBC HL,BC               ; cabía.)
    ADD HL,BC
    EX DE,HL
    JR NC,.fuera
    ENDIF
    ENDIF
    LD BC,(ah_px)
    LD IX,(ah_py)
    LD A,AC_CLIC
    CALL ah_llama
    IFDEF ACC_CON_PANEL
    CALL ah_pide_de
    ENDIF
    IFDEF ACC_CON_VISTA
    CALL ah_vista_cierra
    ENDIF
    IFDEF ACC_CON_RED
    CALL ah_red_cierra
    ENDIF
    SCF
    RET
    IFDEF HD
    IFDEF ACC_CON_PANEL
.fuera:                     ; (el clic, al programa, como ha llegado)
    LD HL,(ah_px)
    LD DE,(ah_py)
    JP .no
    ENDIF
    ENDIF
    IFDEF AH_MENU
.menu:                      ; (lo elegido en un desplegable: el del Panel, o
    PUSH HL                 ; Impresoras, arriba)
    LD DE,CTL_ELEGIDO
    OR A
    SBC HL,DE
    POP HL
    JP NZ,.no
    PUSH HL
    PUSH BC
    SIS V_ACTIVA
    CALL ah_de_copia
    POP BC
    POP HL
    JP C,.no
    LD A,(ah_cual)
    IFDEF ACC_CON_PANEL
    CP ACC_PANEL
    IFDEF HD                ; (el Panel, Impresoras y Formatear: los tres
    JP C,.no                ; tienen desplegables; como la clásica, ACC_D_MENU)
    ELSE
    JP NZ,.no
    ENDIF
    ELSE
    CP ACC_IMPRESORAS       ; (un programa: solo Impresoras)
    JP NZ,.no
    ENDIF
    LD A,C
    LD (ah_k),A
    LD A,AC_MENU
    CALL ah_llama
    IFDEF ACC_CON_PANEL
    CALL ah_pide_de
    ENDIF
    SCF
    RET
    ENDIF
.tecla:
    LD A,C
    LD (ah_k),A
    LD A,AC_TECLA
    CALL ah_llama
    IFDEF ACC_CON_PANEL
    CALL ah_pide_de
    ENDIF
    IFDEF ACC_CON_VISTA
    CALL C,ah_vista_cierra
    ENDIF
    IFDEF ACC_CON_RED
    CALL C,ah_red_cierra
    ENDIF
    RET C                   ; (suya)
    LD A,(ah_k)             ; (las que no usa, para el programa: los atajos,
    LD C,A                  ; como ^W)
    LD A,(ah_ev)
    OR A
    RET

    ENDIF
    IFNDEF ACC_CON_PANEL
; (SE_IMAGEN: la ventanita junto a «ARdesk», en la barra de menús (Angel,
; 16-12): está si Notas o la Calculadora siguen abiertas detrás del
; programa (la ventana de arriba no es de un accesorio); si cambia, la barra
; otra vez. No con un menú abierto o arrastrando algo. Para el programa: NC,
; como estaba)
ah_senal:
    PUSH HL
    PUSH DE
    PUSH BC
    IFDEF ACC_CON_IMP
    CALL ah_imp_imagen
    ENDIF
    LD A,(ah_tabla)         ; (sus módulos: ACC_NOTAS, ACC_CALC)
    LD HL,ah_tabla+3
    OR (HL)
    JR Z,.pon
    SIS V_ACTIVA
    OR A
    JR NZ,.fin
    CALL ah_de_copia
    LD A,0
    JR NC,.pon
    LD A,AH_VENTANITA
.pon:
    LD HL,ah_titulo+6
    CP (HL)
    JR Z,.fin
    LD (HL),A
    LD HL,(ah_menus)
    LD A,H
    OR L
    JR Z,.fin
    SIS M_PON
.fin:
    POP BC
    POP DE
    POP HL
    LD A,(ah_ev)
    OR A                    ; (NC)
    RET
    ENDIF
    IFDEF ACC_CON_PANEL
    IFNDEF ACC_EN_DESK
; (SE_IMAGEN, SE_NADA: cada 64 imágenes, AC_IMAGEN a las Impresoras (los
; trabajos) y al Panel (la hora), los que estén abiertos (su módulo,
; cargado; si no, no se le llama), como DESK de la clásica (ACC_D_IMAGEN).
; Para el programa: NC, como estaba)
ah_imagen:
    PUSH HL
    PUSH DE
    PUSH BC
    LD A,(JIFFY)
    AND 0C0h
    LD HL,ah_tick
    CP (HL)
    JR Z,.fin
    LD (HL),A
    LD A,(ah_cual)          ; (el de ahora, como estaba al acabar)
    PUSH AF
    LD A,ACC_IMPRESORAS
    CALL .uno
    LD A,ACC_PANEL
    CALL .uno
    POP AF
    CALL ah_elige
.fin:
    POP BC
    POP DE
    POP HL
    LD A,(ah_ev)
    OR A                    ; (NC)
    RET
.uno:                       ; (el accesorio A, si está: AC_IMAGEN; si ha
    CALL ah_elige           ; cambiado, su franja otra vez)
    LD A,(ah_mod)
    OR A
    RET Z
    LD A,AC_IMAGEN
    CALL ah_llama
    RET NC
    JP ah_franja
    ENDIF
    ENDIF
    IFDEF ACC_CON_IMP
; (Impresoras en un programa: desde ah_senal, cada 64 imágenes, AC_IMAGEN
; (los trabajos), si está abierta; si han cambiado, su franja otra vez. El
; de ahora, como estaba)
ah_imp_imagen:
    LD A,(JIFFY)
    AND 0C0h
    LD HL,ah_tick
    CP (HL)
    RET Z
    LD (HL),A
    LD A,(ah_cual)
    PUSH AF
    LD A,ACC_IMPRESORAS
    CALL ah_elige
    LD A,(ah_mod)
    OR A
    LD A,AC_IMAGEN
    CALL NZ,ah_llama
    CALL C,ah_franja
    POP AF
    JP ah_elige
    ENDIF
    IFDEF AH_MENU
; (La franja de lo de dentro del de ahora: DE = su y, BC = su alto; todo el
; ancho, otra vez: SIS V_ZONA)
ah_franja:
    PUSH DE
    PUSH BC
    IFDEF ACC_EN_DESK       ; (DESK: puede estar debajo de otra; V_DENTRO_EN
    LD HL,(ah_copia)        ; da la de arriba)
    XOR A
    SIS V_MEDIDAS
    LD (ah_dentro),HL
    LD (ah_dentro+4),BC
    LD D,0
    LD (ah_dentro+2),DE
    ELSE
    LD DE,ah_dentro
    LD HL,(ah_copia)
    SIS V_DENTRO_EN
    ENDIF
    LD HL,(ah_dentro)       ; x, x final
    LD (ah_zona),HL
    LD DE,(ah_dentro+4)
    ADD HL,DE
    LD (ah_zona+2),HL
    POP BC
    POP DE
    LD HL,(ah_dentro+2)     ; y, y final
    ADD HL,DE
    LD (ah_zona+4),HL
    ADD HL,BC
    LD (ah_zona+6),HL
    LD DE,ah_zona
    SIS V_ZONA
    RET
ah_zona:    DS 8
ah_tick:    DB 0
    ENDIF
    IFDEF ACC_CON_PANEL
; (Tras AC_CLIC, AC_TECLA o AC_MENU: si es el Panel, lo que pide (B), a
; ah_pide; con ACP_IDIOMA, su título otra vez (AC_INFO lo copia). Conserva
; AF y lo demás)
ah_pide_de:
    PUSH AF
    LD A,(ah_cual)          ; (el Panel e Impresoras)
    CP ACC_PANEL
    IFDEF ACC_EN_DESK
    JR C,.fin
    ELSE
    JR NC,.panel
    OR A                    ; (Notas, ACC_NOTAS: en B, si hay algo elegido;
    JR NZ,.fin              ; para Cortar y Copiar: ACC_ELEGIDO)
    LD A,B
    LD (ACC_ELEGIDO),A
    JR .fin
.panel:
    ENDIF
    LD A,B
    OR A
    JR Z,.fin
    LD (ah_pide),A
    LD A,D                  ; (los ajustes: ah_ajustes)
    LD (ah_ajustes+ACA_TRAMA),A
    LD A,E
    LD (ah_ajustes+ACA_COLOR),A
    LD A,H
    LD (ah_ajustes+ACA_DOBLE),A
    LD A,L
    LD (ah_ajustes+ACA_CLIC),A
    LD A,C
    LD (ah_ajustes+ACA_IDIOMA),A
    LD A,B
    CP ACP_IDIOMA
    JR NZ,.fin
    PUSH BC
    PUSH DE
    PUSH HL
    LD A,AC_INFO
    CALL ah_llama
    LD HL,(ah_copia)
    LD DE,(ah_tit)
    SIS V_TITULO
    POP HL
    POP DE
    POP BC
.fin:
    POP AF
    RET
; ---- ACC_PIDE: lo que ha pedido el Panel al programa (A: ACP_*; 0, nada),
; y ya no; HL = sus ajustes (ACA_*). Conserva lo demás ----
ACC_PIDE:
    LD HL,ah_ajustes
    LD A,(ah_pide)
    PUSH AF
    XOR A
    LD (ah_pide),A
    POP AF
    RET
ah_pide:    DB 0
; (Notas: tras AC_CLIC y AC_TECLA, en B, 0 si no hay nada elegido; si no, 1.
; Lo miran las condiciones de Cortar y Copiar de quien lo aloja)
    IFNDEF ACC_EN_DESK
ACC_ELEGIDO: DB 0
    ENDIF
ah_ajustes: DS 5
    ENDIF

; La función A del módulo, con HL, DE (y en A, ah_k): el segmento del módulo
; en la página 2 y, al acabar, la de antes. Vuelve con lo que deje (AF, BC,
; DE, HL). Con AC_INFO, el título (HL, en su segmento), a ah_tit (el suyo)
ah_llama:
    LD (ah_f),A
    PUSH HL
    PUSH DE
    LD L,A                  ; (8020h + 3A, desde donde esté)
    ADD A,A
    ADD A,L
    ADD A,20h
    LD (ah_dir),A
    LD A,(ah_base)
    LD (ah_dir+1),A
    CALL ah_get2
    LD (ah_p2),A
    LD A,(ah_seg)
    CALL ah_put2
    POP DE
    POP HL
    LD A,(ah_k)
    CALL ah_salta
    PUSH AF
    PUSH HL
    LD A,(ah_f)
    CP AC_INFO
    JR NZ,.sin_titulo
    IFNDEF ACC_EN_DESK      ; (Notas y la Calculadora: ah_elige)
    LD A,(ah_cual)
    CP 2
    JR C,.sin_titulo
    ENDIF
    PUSH DE
    PUSH BC
    LD DE,(ah_tit)
    LD B,ACC_TIT_MAX
.letra:
    LD A,(HL)
    LD (DE),A
    OR A
    JR Z,.titulo
    INC HL
    INC DE
    DJNZ .letra
    XOR A
    LD (DE),A
.titulo:
    POP BC
    POP DE
.sin_titulo:
    LD A,(ah_p2)
    CALL ah_put2
    POP HL
    POP AF
    RET
ah_salta:
    PUSH HL
    LD HL,(ah_dir)
    EX (SP),HL
    RET

; Las páginas: las rutinas del mapper del DOS (SIS_MAP_RUT: PUT_P2 +24h,
; GET_P2 +27h). Conservan BC, DE y HL
ah_put2:
    PUSH HL
    PUSH DE
    LD DE,24h
    JR ah_mapper
ah_get2:
    PUSH HL
    PUSH DE
    LD DE,27h
ah_mapper:
    LD HL,(SIS_MAP_RUT)
    ADD HL,DE
    CALL ah_hl
    POP DE
    POP HL
    RET
ah_hl:
    JP (HL)

    IFNDEF ACC_EN_DESK      ; (DESK: su menú ARdesk, el suyo)
; ---- El menú «ARdesk», delante de los del programa: ACC_M_PON (HL = sus
; menús, como SIS M_PON). Sus menús, a ah_barra con el de ARdesk primero (en la x del
; primero suyo) y los suyos corridos a la derecha lo que ocupa su título (6
; letras de la letra del sistema y 16 puntos). Sin menús (0) o con
; ACC_MENUS_MAX, tal cual ----
ACC_M_PON:
    CALL ah_menus_junta
    LD (ah_menus),HL
    SIS M_PON
    RET
ah_menus_junta:
    LD A,H
    OR L
    RET Z
    PUSH DE
    PUSH BC
    PUSH HL                 ; ¿su primer menú ya es «ARdesk»? (todos los del
    INC HL                  ; marco tienen el suyo, con su «Acerca de»)
    LD E,(HL)
    INC HL
    LD D,(HL)
    LD HL,txt_acc_menu
    CALL ah_igual
    POP HL
    JP Z,ah_menus_suyo
    IFDEF ACC_DELANTE       ; (solo ACCPRU: el de ARdesk, delante)
    LD A,(HL)
    CP ACC_MENUS_MAX
    JR NC,ah_menus_tal
    PUSH HL
    LD DE,ah_md            ; (lo que ocupa una letra: aquí, en la página 1)
    CTL MEDIDAS
    LD A,(ah_md+MD_LETRA_W)
    LD B,A                  ; ancho del título: 6 letras y 16
    ADD A,A
    ADD A,B
    ADD A,A
    ADD A,16
    LD (ah_m_ancho),A
    POP HL
    LD A,(HL)               ; cuántos, uno más
    INC A
    LD (ah_barra),A
    INC HL
    LD DE,ah_barra+1       ; el de ARdesk, en la x del primero
    LD BC,ah_titulo
    LD A,C
    LD (DE),A
    INC DE
    LD A,B
    LD (DE),A
    INC DE
    INC HL
    INC HL
    LD A,(HL)
    LD (DE),A
    INC HL
    INC DE
    LD A,(HL)
    LD (DE),A
    INC DE
    DEC HL
    DEC HL
    DEC HL
    LD BC,ah_op
    LD A,C
    LD (DE),A
    INC DE
    LD A,B
    LD (DE),A
    INC DE
    LD A,(ah_barra)        ; los suyos, con la x corrida
    DEC A
    LD B,A
.menu:
    PUSH BC
    LDI                     ; el título
    LDI
    LD C,(HL)               ; la x + lo que ocupa el de ARdesk
    INC HL
    LD B,(HL)
    INC HL
    LD A,(ah_m_ancho)
    ADD A,C
    LD (DE),A
    INC DE
    LD A,0
    ADC A,B
    LD (DE),A
    INC DE
    LDI                     ; las opciones
    LDI
    POP BC
    DJNZ .menu
    POP BC
    POP DE
    LD HL,ah_barra
    RET
    ENDIF
ah_menus_tal:
    POP BC
    POP DE
    RET


; (su primer menú ya es «ARdesk»: en su tabla, su título pasa a ser ah_titulo
; (con sitio para la ventanita: ah_senal) y las opciones del primero, ah_ops:
; las suyas y detrás una raya, Notas y Calculadora; nada se corre. Si ya lo
; es, nada)
ah_menus_suyo:
    PUSH HL
    INC HL
    LD (HL),LOW ah_titulo
    INC HL
    LD (HL),HIGH ah_titulo
    INC HL
    INC HL
    INC HL                  ; las opciones del primero
    LD E,(HL)
    LD (HL),LOW ah_ops
    INC HL
    LD D,(HL)
    LD (HL),HIGH ah_ops
    LD HL,ah_ops
    OR A
    SBC HL,DE
    JR Z,.ya
    EX DE,HL
    LD DE,ah_ops
    LD B,ACC_OPS_MAX
.op:
    LD A,(HL)               ; (DW 0: el final; una raya es DW 1)
    INC HL
    OR (HL)
    DEC HL
    JR Z,.mas
    PUSH BC
    LD BC,8
    LDIR
    POP BC
    DJNZ .op
.mas:
    LD HL,ah_op_mas         ; la raya, Notas, Calculadora y el final
    LD BC,2*8+2
    LDIR
.ya:
    POP HL
    POP BC
    POP DE
    RET
; (Z si el texto de DE empieza como el de HL: detrás puede ir la ventanita)
ah_igual:
    LD A,(HL)
    OR A
    RET Z
    LD A,(DE)
    CP (HL)
    RET NZ
    INC HL
    INC DE
    JR ah_igual

    IFDEF ACC_DELANTE
ah_m_acerca:
    LD HL,0
    SIS D_ACERCA
    RET
    ENDIF

    IFDEF ACC_DELANTE
ah_op:
    DW txt_acc_acerca, 0, ah_m_acerca, 0
    ENDIF
ah_op_mas:
    DW 1, 0, 0, 0
    DW 5, ah_lista, ACC_ABRE, 0 ; (la lista, con las marcas: ah_guarda)
    DW 0
ah_lista:   DB AH_MARCAS        ; (por cada una: 1, o 3 con marca, y A)
    DW txt_acc_notas
    DB 1, ACC_NOTAS
    DW txt_acc_calc
    DB 1, ACC_CALC
    IFDEF ACC_CON_IMP
    DW txt_acc_impre
    DB 1, ACC_IMPRESORAS
AH_MARCAS   EQU 3
    ASSERT ACC_IMPRESORAS == 2  ; (su marca: ah_guarda)
    ELSE
AH_MARCAS   EQU 2
    ENDIF
; (para el menú del botón derecho de los accesorios: ctx_pila.asm, CTX_ACC)
ah_ctx:     DW ACC_EVENTO.ctx_k, mx_cortar, mx_copiar, mx_pegar, mx_todo
AH_VENTANITA EQU 0FFh           ; (el signo, en DESK.FNT: tools/recursos.py)
ah_titulo:  DB "ARdesk",0,0     ; (con él detrás, si hay algo: ah_senal)
ah_menus:   DW 0                ; (los de ACC_M_PON)
txt_acc_menu:   DB "ARdesk",0   ; (Notas y Calculadora, en cada idioma:
    IFDEF ACC_DELANTE           ; los del programa, idiomas/comun.txt;
txt_acc_acerca: DB "Acerca de ARdesk...",0 ; ACCPRU, de pruebas, aquí)
txt_acc_notas:  DB "Notas",0
txt_acc_calc:   DB "Calculadora",0
mx_cortar:      DB "Cortar",0
mx_copiar:      DB "Copiar",0
mx_pegar:       DB "Pegar",0
mx_todo:        DB "Seleccionar todo",0
    ENDIF
ACC_MENUS_MAX   EQU 8
ACC_OPS_MAX     EQU 4       ; (las opciones de su menú ARdesk, como mucho)
    ENDIF

    IFDEF ACC_CON_RED
; (Tras AC_CLIC y AC_TECLA: si «Red» pide cerrarse (ESC), fuera. Conserva el
; acarreo)
ah_red_cierra:
    PUSH AF
    LD A,(ah_cual)
    SUB ACC_RED_CEN
    JR NZ,.no
    LD A,B
    CP ACP_CIERRA
    CALL Z,ah_cierra
.no:
    POP AF
    RET

; ---- Falta la red o el proxy: el aviso HL, con Abrir Red y Cancelar
; (docs/red-central.md). La ventana «Red» se abre al volver al bucle
; (ACC_EVENTO) ----
RED_AVISA:
    LD DE,red_avisa_bt
    SIS D_AVISO
    OR A
    RET NZ
    INC A
    LD (red_abre),A
    RET
red_avisa_bt: DW bt_abrir_red, bt_cancelar, 0
red_abre:   DB 0
    ENDIF

    IFDEF ACC_CON_VISTA
; (Tras AC_CLIC y AC_TECLA: si la vista previa pide cerrarse (B =
; ACP_CIERRA), fuera; si pide el PDF (ACP_PDF), el selector y AC_PDF.
; Conserva el acarreo)
ah_vista_cierra:
    PUSH AF
    LD A,(ah_cual)
    CP ACC_VISTA
    JR NZ,.no
    LD A,B
    CP ACP_CIERRA
    JR Z,.cierra
    CP ACP_PDF
    CALL Z,ah_vista_pdf
    JR .no
.cierra:
    CALL ah_cierra
.no:
    POP AF
    RET
; (El PDF: un bloque en la pila (la página 3: la ven el módulo y el
; selector); el módulo lo prepara (AC_PDF con C = 0: el selector, Guardar,
; con su título, la carpeta del documento y el nombre con .PDF); el selector;
; si ya está, la pregunta; y el módulo lo escribe (AC_PDF con C = 1, HL = la
; ruta). Si no ha podido, en el bloque deja el aviso)
ah_vista_pdf:
    LD HL,-AHP_TAM
    ADD HL,SP
    LD SP,HL                ; (el bloque: SP, también tras cada llamada)
    LD DE,(ah_pdf_doc)
    LD C,0
    LD A,AC_PDF
    CALL ah_llama
    LD HL,0
    ADD HL,SP
    CALL MARCO_FICHERO
    JR C,.fin
    OR A
    JR NZ,.fin
    LD HL,AHP_RUTA          ; ¿ya está?
    ADD HL,SP
    EX DE,HL
    LD A,1
    SIS F_ABRE
    JR C,.escribe
    SIS F_CIERRA
    LD HL,AHP_NOMBRE
    ADD HL,SP
    LD C,DGG_EXISTE
    SIS D_GUARDAR
    OR A
    JR NZ,.fin
.escribe:
    LD A,ACC_VISTA          ; (al redibujar, el de ahora puede ser otro)
    CALL ah_elige
    LD HL,AHP_RUTA
    ADD HL,SP
    LD C,1
    LD A,AC_PDF
    CALL ah_llama
    OR A
    JR Z,.fin
    LD HL,0
    ADD HL,SP
    LD DE,AHP_TEXTO
    ADD HL,DE
    LD DE,ah_pdf_bt
    SIS D_AVISO
.fin:
    LD HL,AHP_TAM
    ADD HL,SP
    LD SP,HL
    RET
ah_pdf_bt:  DW bt_aceptar, 0
ah_pdf_doc: DW 0            ; (ACC_VISTA_PREVIA: la ruta del documento)
ah_dato:    DW 0            ; (ACC_VISTA_ABRE: el trabajo)
    ENDIF

; Los módulos de los accesorios, por su número (ACC_NOTAS...)
ah_nombres:    DW ah_n_notas, ah_n_calc
    IFDEF ACC_CON_PANEL
               DW ah_n_panel, ah_n_impre, ah_n_forma, ah_n_este
               DW ah_n_redest, ah_n_redtiem, ah_n_redcal, ah_n_redcen
    ELSE
    IFDEF ACC_CON_IMP
               DW ah_n_impre
    ENDIF
    IFDEF ACC_CON_RED
               DW ah_n_redcen
    ENDIF
    ENDIF
    IFDEF ACC_CON_VISTA
               DW ah_n_vista
ah_n_vista:    DB "VISTAACC.ARM",0
    ENDIF
    IFDEF ACC_CON_PANEL
ah_n_panel:    DB "PANELACC.ARM",0
ah_n_impre:    DB "IMPREACC.ARM",0
ah_n_forma:    DB "FORMAACC.ARM",0
ah_n_este:     DB "ESTEACC.ARM",0
ah_n_redest:   DB "REDEST.ARM",0
ah_n_redtiem:  DB "REDTIEM.ARM",0
ah_n_redcal:   DB "REDCAL.ARM",0
ah_n_redcen:   DB "REDCEN.ARM",0
    ELSE
    IFDEF ACC_CON_IMP
ah_n_impre:    DB "IMPREACC.ARM",0
    ENDIF
    IFDEF ACC_CON_RED
ah_n_redcen:   DB "REDCEN.ARM",0
    ENDIF
    ENDIF
ah_n_notas:    DB "NOTASACC.ARM",0
ah_n_calc:     DB "CALCACC.ARM",0

; ---- Variables ----
ah_mod:    DB 0            ; el de ahora (ah_elige): su módulo (0: cerrado),
ah_seg:    DB 0            ; su segmento
ah_base:   DB 0            ; y dónde está en él (la parte alta) (los 3, seguidos)
ah_cual:   DB 0            ; qué accesorio es
ah_copia:  DW 0            ; la copia de su ventana
ah_tabla:  DS 3*ACC_N      ; lo de cada uno (como ah_mod, ah_seg, ah_base)
    IFNDEF ACC_EN_DESK      ; (DESK: en su tabla de ventanas)
ah_copias: DS VA_TAM*ACC_N ; la copia de la ventana de cada uno
    ENDIF
ah_ev:     DB 0
ah_k:      DB 0
ah_f:      DB 0
ah_p2:     DB 0
ah_dir:    DW 0
ah_dentro: DS 8            ; (SIS V_DENTRO_EN: x, y, ancho, alto)
ah_px:      DW 0            ; (el clic, en la pantalla)
ah_py:      DW 0
ah_tit:     DW 0            ; el título del de ahora (la ventana lo lee de aquí)
    IFDEF ACC_EN_DESK
ah_titulos: DS (ACC_TIT_MAX+1)*ACC_N ; (uno por accesorio)
    ELSE
ah_titulos: DS (ACC_TIT_MAX+1)*(ACC_N-2) ; (sin Notas ni la Calculadora)
    ENDIF
    IFDEF ACC_DELANTE
ah_m_ancho: DB 0
ah_md:     DS MD_TAM
ah_barra:  DS 1 + 6*ACC_MENUS_MAX  ; (los menús juntos: SIS M_PON los lee mientras estén)
    ENDIF
    IFNDEF ACC_EN_DESK
ah_ops:    DS 8*ACC_OPS_MAX + 2*8+2   ; (su menú ARdesk con los accesorios)
    IFDEF HD                    ; (de cada familia: ACC_VENTANA, con ah_copia;
    INCLUDE "acc_ventana_hd.asm" ; DESK, la suya: desk_acc.asm. Con nombres
    ELSE                        ; distintos: con el mismo, la clásica cogía el
    INCLUDE "acc_ventana.asm"   ; de src/hd, que se busca antes)
    ENDIF
    ENDIF
    ASSERT $ <= 8000h       ; (con el módulo en la página 2: ah_llama)
