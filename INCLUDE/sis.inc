; ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
; MIT License: see the file LICENSE-PROG.
;
; ============================================================
; sis.inc - La interfaz del sistema de ARdesk (SIS: docs/sistema-ardesk.md)
; para las aplicaciones: la macro SIS, los números de los servicios (SIS_*),
; los errores (E_*) y los eventos (SE_*). Lo incluyen las aplicaciones,
; DESK, ARRUN y el propio sistema (sis.asm). (Los S_* de servicios.inc son
; otra cosa: lo que un programa da a sus módulos.)
;
; - Una llamada:  SIS D_AVISO   (CALL SIS_ENTRA / DB SIS_D_AVISO). Carry:
;   no se ha podido, y A = el error (E_*). Lo que no devuelve el servicio,
;   como estaba (también IX e IY).
; - Lo que se le pasa (textos, estructuras, búferes, y lo que apuntan), en
;   cualquier página: durante la llamada, la página 1 es la del sistema, que
;   llega a la del programa por su segmento (docs/reglas-ardesk.md, S3).
; - Los números no cambian nunca: los servicios nuevos, al final. (Hasta
;   que salga la versión 2.0 de ARdesk, la interfaz 1 aún se puede
;   retocar: solo la usan las pruebas.)
; ============================================================

    MACRO SIS servicio
    CALL SIS_ENTRA
    DB SIS_servicio
    ENDM

; ---- El bloque del sistema en la página 3 (C010h-C0FFh), junto a las
; entradas de ARLANZA (C000h-C00Fh). Lo pone quien carga el sistema (DESK o
; ARRUN: sis_carga.asm), copiado del propio segmento del sistema.
; El reparto, fijo (docs/reglas-ardesk.md, I2b; 1-11-2026): lo que lee un
; programa sin llamar al sistema no cambia nunca de sitio; lo nuevo, en lo
; reservado.
;   C010h  "SIS" y la versión de la interfaz              (público)
;   C014h  la entrada, SIS_ENTRA                          (público)
;   C014h-C0DFh  detrás de la entrada, lo suyo: sis_gancho, s_hl...
;          (interno: puede cambiar; hasta C0DFh como mucho)
;   C0E0h  SIS_ABRE_VDP                                   (público)
;   C0E1h  SIS_RELOJ                                      (público)
;   C0E2h  SIS_CONVIVE, C0E3h SIS_CAMBIO                  (DESK y ARLANZA)
;   C0E4h-C0E7h  reservado (4 bytes, a 0)
;   C0E8h  SIS_JUEGOS_N, C0E9h-C0F0h SIS_JUEGOS            (público)
;   C0F1h-C0F2h  reservado (2 bytes, a 0)
;   C0F3h-C0FFh  lo del cargador y el estado               (público)
SIS_BLOQUE  EQU 0C010h      ; "SIS" y la versión de la interfaz
SIS_ENTRA   EQU 0C014h      ; la entrada (la macro SIS)
SIS_BLOQUE_TAM EQU 0F0h     ; (hasta C0FFh)
    IFDEF HD                ; (la HD: su driver no va en la página 3, sino en
                            ; ARDESK.SIS. Tras el bloque, 256 bytes para el
                            ; sistema, siempre a la vista (C100h-C1FFh: en
                            ; ARDESK.SIS, detrás del bloque); los programas,
                            ; desde C200h: arlanza.asm, AL_P3. Angel, 26-11.
SIS_RESERVA_P3 EQU 256      ; La clásica: SIS_IMAGEN_TAM, en drivers/vid.inc)
SIS_IMAGEN_TAM EQU SIS_BLOQUE_TAM + SIS_RESERVA_P3 ; (el cargador y ARLANZA
    ENDIF                   ; copian esto a la página 3)
SIS_ABRE_VDP EQU 0C0E0h     ; 1: el siguiente SIS_P_ABRE (lanzado por DESK)
                            ; no toca el modo del VDP ni enciende la
                            ; pantalla: DESK ya los ha puesto (al arrancar,
                            ; apagada hasta dibujarlo todo). Lo pone a 0
SIS_RELOJ   EQU 0C0E1h      ; 1: el sistema lleva el reloj de la barra de
                            ; menús de arriba (la de DESK: "14/10 12:34"),
                            ; mientras la aplicación está delante. Lo pone
                            ; DESK al lanzar un programa que se queda su
                            ; barra; SIS_M_PON lo quita (otra barra)
SIS_CONVIVE EQU 0C0E2h      ; DESK y la aplicación, a la vez (docs/
                            ; convivencia.md): el segmento donde se guarda
                            ; lo de la aplicación mientras está congelada
                            ; (lo pone DESK al lanzar una ligera; 0, no
                            ; convive: con DESK delante, también). Un clic
                            ; fuera de sus ventanas pasa a DESK
SIS_CAMBIO  EQU 0C0E3h      ; 1: el sistema pide a ARLANZA (por C003h) que
                            ; congele la aplicación y pase a DESK; 2: DESK,
                            ; al reanudarla, que acabe (SE_CERRAR); 3: que
                            ; le llegue el clic con el que se vuelve a ella.
                            ; (Su imagen, al volver, la pone DESK: el sistema
                            ; no la redibuja)
SIS_FONDO   EQU 0C0E4h      ; (docs/convivencia.md) bit 0: en la página 1 no
                            ; está lo de DESK (la aplicación convive; DESK, al
                            ; volver a ella): el hueco de una ventana suya,
                            ; sin pintar, y bit 1 (lo pinta DESK: sv_ev_lee,
                            ; sv_repinta); 4: DESK, a pintarlo y otra vez a ella
                            ; (bit 0, solo la clásica: su página 1; el bit 1 y
                            ; el 4, las dos familias: en la HD, una ventana de
                            ; DESK dormida, sin imagen, por pintar)
SIS_NEXTOR  EQU 0C0E5h      ; la versión de Nextor (2, 3...; 0: no es Nextor, o
                            ; arrancado con MSXDOS2.SYS); la mira el cargador
                            ; (sis_carga.asm) con _DOSVER y sus números
SIS_AVISOS  EQU 0C0E6h      ; el segmento de los avisos del programa que
                            ; funciona (docs/avisos.md; 0: no hay). Lo pone
                            ; el sistema (SIS I_TEXTOS); DESK guarda el suyo
                            ; mientras funciona lo lanzado y lo repone
                            ; (arlanza_desk.asm: ARLANZA ya no tiene sitio)
SIS_RESERVA EQU 0C0E7h      ; (1 byte reservado: lo público que venga)
SIS_ANIMA   EQU 0C0F1h      ; 1: el ratón de la carga en marcha (DESK,
                            ; anima.asm; lo mueve la interrupción de
                            ; ARLANZA): el sistema lo quita al abrir la
                            ; pantalla o leer el primer evento (S2_ANIMA)
SIS_RESERVA2 EQU 0C0F2h     ; (y 1 más)
SIS_JUEGOS_N EQU 0C0E8h     ; los juegos de letras de la VRAM: cuántos y la
SIS_JUEGOS  EQU 0C0E9h      ; clave de cada uno (sitio para 8; hoy, 2: negro sobre blanco, normal y negrita); los genera el sistema, y
                            ; la librería los mira en cada texto
                            ; (lib/texto_sis.asm, JUEGO_BUSCA)
SIS_TPA2    EQU 0C0F3h      ; (el segmento del TPA en la página 2; lo pone
                            ; el cargador, como los tres de detrás)
SIS_MAP_RUT EQU 0C0F4h      ; (DW: las rutinas del mapper, EXTBIO 0402h)
SIS_MAP_VAR EQU 0C0F6h      ; (DW: su tabla de variables, EXTBIO 0401h)
SIS_PUT1    EQU 0C0F8h      ; (JP: PUT_P1 del DOS; lo pone el cargador)
SIS_GET1    EQU 0C0FBh      ; (JP: GET_P1)
SIS_SEG     EQU 0C0FEh      ; el segmento del sistema
SIS_LANZADO EQU 0C0FFh      ; 1: la aplicación la ha lanzado DESK
SIS_INTERFAZ EQU 9          ; la versión de esta interfaz (9, la 2.1: el aviso de
                            ; SIS_D_FICHERO lo da el sistema; 8: IP_VISTA, IP_A_COLA; 7: SIS_IMP, IP_PICA; 2: varias
                            ; ventanas, SIS_V_QUITA...; 3: los juegos de
                            ; letras, los programas ligeros, SIS_P_FORMAS;
                            ; 4: la VRAM que se pide, SIS_P_VRAM_PIDE; 5: la
                            ; barra de menús en la ventana, SIS_V_MENUS)
                            ; (Quien no carga el sistema, o lo quita, pone
                            ; SIS_SEG a 0 y borra la "S" de la firma: lo
                            ; que queda en la página 3 de otra vez no vale.
                            ; Con SIS_SEG basta para saber si está)
SIS_EN_SEG  EQU 0100h       ; (dónde está el bloque en el segmento, detrás
                            ; de la tabla: 4100h en la página 1, 8100h en la
                            ; 2; detrás, el código: el fichero, lo que ocupa)
SIS_ORG     EQU 4000h       ; (el segmento, en la página 1)
SIS_CARGADOR EQU 0C400h     ; (sis_carga.asm: el cargador, un momento, en
                            ; la página 3, detrás del driver de pantalla)

    INCLUDE "vid.inc"           ; (el driver de pantalla: drivers/vid.inc)

; ---- Los servicios (SIS nombre: el número, SIS_nombre). Cambian A y las
; banderas y, si lo dicen, los registros en los que devuelven algo; IX e IY,
; nunca ----
SIS_VERSION     EQU 0       ; -> A = la versión de la interfaz (SIS_INTERFAZ)
SIS_SALIR       EQU 1       ; acaba la aplicación: a DESK, si la ha lanzado
                            ; él, o al DOS (en el modo de texto). No vuelve
SIS_P_ABRE      EQU 2       ; la pantalla de ARdesk (SCREEN 6, la paleta, la
                            ; letra, el ratón), sin apagarla si viene de DESK
SIS_P_RECT      EQU 3       ; rellena: HL = x, E = y, BC = ancho, D = alto,
                            ; A = el color (0-3)
SIS_T_TEXTO     EQU 4       ; el texto HL (acabado en 0; 10, otra línea), con
                            ; la letra del sistema (8 de alto; de ancho, cada
                            ; letra el suyo: SIS_T_ANCHO), en x = DE, y = A,
                            ; con el estilo B (ST_*)
SIS_EV_SIGUIENTE EQU 5      ; -> el siguiente evento (espera a que haya uno
                            ; o a la siguiente imagen): A = SE_*; con
                            ; SE_TECLA, C = la tecla; con SE_CLIC y SE_CLIC2,
                            ; HL = x, E = y; con SE_MENU, HL = la acción.
                            ; Con una ventana abierta, los clics de fuera
                            ; de lo de dentro son del sistema (SE_CERRAR,
                            ; SE_BOTON, SE_BARRA).
                            ; Cambia BC, DE y HL. (Los menús, los lleva el
                            ; sistema: los clics en la barra, ESC con uno
                            ; abierto...)
SIS_EV_MIRA     EQU 6       ; como SIS_EV_SIGUIENTE, sin esperar (SE_NADA)
SIS_D_AVISO     EQU 7       ; aviso: HL = el texto, DE = los botones (DW
                            ; texto, ...; DW 0) -> A = el botón (0, el
                            ; primero; ESC, el último). HL de 1 a 255: un
                            ; aviso del .IDI (docs/avisos.md); con él, BC =
                            ; un texto (0: ninguno) que va donde el aviso
                            ; lleva un % (un nombre de fichero...)
SIS_T_ANCHO     EQU 8       ; el texto HL -> BC = lo que ocupa a lo ancho (su
                            ; línea más larga) y A = sus líneas
SIS_P_MARCO     EQU 9       ; un marco de un punto: como SIS_P_RECT
SIS_P_INVIERTE  EQU 10      ; invierte los colores: HL = x, E = y, BC =
                            ; ancho, D = alto
SIS_P_COPIA     EQU 11      ; copia una zona de la VRAM a otra: HL = la
                            ; copia (DW x origen, y origen, x destino, y
                            ; destino, ancho, alto: las y, de 0 a 1023, en
                            ; las 4 páginas de la VRAM)
SIS_P_PUNTERO   EQU 12      ; A = 0: esconde el puntero (vuelve al mover el
                            ; ratón; mientras, sin sprites: el VDP dibuja más
                            ; deprisa); 2: lo aparta (igual, pero con los
                            ; sprites: los juegos); 1: lo pone
SIS_EV_RATON    EQU 13      ; -> el ratón ahora: HL = x, E = y, A = los
                            ; botones (bit 0, el izquierdo; bit 1, el
                            ; derecho)
SIS_EV_TECLADO  EQU 14      ; -> A = las teclas que se mantienen pulsadas
                            ; ahora: bit 0, MAYÚS; 1, CTRL; 2, GRAPH; 4,
                            ; CODE
SIS_D_TEXTO     EQU 15      ; un aviso con un campo para escribir: HL = el
                            ; aviso (DT_*) -> A = el botón (como SIS_D_AVISO),
                            ; y en el búfer lo escrito
; (en los menús, una opción DW 5, la lista, la acción, 0: las de una lista
; que la aplicación tiene al día: DB cuántas; por cada una, DW su texto, DB
; 1 (3: con marca) y DB su argumento, C con SE_MENU: menus.asm, MC_LISTA;
; DW 6, la lista, la acción, el atajo: lo mismo, con ese atajo en todas)
SIS_M_PON       EQU 16      ; la barra de menús de la aplicación: HL = sus
                            ; menús (DB cuántos; y por menú, DW título, x del
                            ; título, opciones); la dibuja. HL = 0: sin
                            ; menús. Elegir una opción da SE_MENU
SIS_M_CONTEXTUAL EQU 17     ; un menú contextual junto al puntero: HL = sus
                            ; opciones (como las de un menú). Lo elegido,
                            ; también SE_MENU
SIS_MEM_PIDE    EQU 18      ; -> un segmento nuevo: A = el segmento, B = su
                            ; slot (los 2 bytes que lo nombran). Carry si no
                            ; queda. (Es de la aplicación: el DOS lo
                            ; devuelve al acabar)
SIS_MEM_DEVUELVE EQU 19     ; devuelve el segmento A del slot B
SIS_MEM_VER     EQU 20      ; pone el segmento A del slot B en la página 2
                            ; (0, 0: el del TPA)
SIS_MEM_LIBRES  EQU 21      ; -> A = los segmentos libres, ahora
SIS_MEM_COPIA   EQU 22      ; copia según la copia HL (MC_*). Deja la página 2
                            ; como estaba. Carry si un slot no es el
                            ; principal. (La pila, en la página 3)
; (los ficheros: el DOS 2; las rutas, las fichas y los búferes, en
; cualquier página; con error, carry y A = E_*: SIS_F_ERROR, el del DOS)
SIS_F_ABRE      EQU 23      ; abre el fichero DE (A = 0: leer y escribir; 1:
                            ; solo leer) -> B = el fichero
SIS_F_CREA      EQU 24      ; crea el fichero DE (si ya está, vacío) -> B =
                            ; el fichero
SIS_F_LEE       EQU 25      ; lee del fichero B, HL bytes, a DE -> HL = los
                            ; leídos (al final, 0 y E_FIN). El búfer, también
                            ; en la página 1
SIS_F_ESCRIBE   EQU 26      ; escribe en el fichero B, HL bytes, de DE -> HL
                            ; = los escritos. El búfer, también en la página 1
SIS_F_CIERRA    EQU 27      ; cierra el fichero B
SIS_F_POSICION  EQU 28      ; mueve el fichero B: DE:HL bytes desde A (0: el
                            ; principio; 1: donde está; 2: el final) -> DE:HL
                            ; = dónde queda
SIS_F_BORRA     EQU 29      ; borra el fichero DE
SIS_F_RENOMBRA  EQU 30      ; al fichero DE, el nombre HL
                            ; (los dos, en el disco ya al volver: como
                            ; cerrar un fichero)
SIS_F_PRIMERO   EQU 31      ; el primero que cumple DE (con * y ?; con
                            ; atributos B: 10h, también carpetas), en la
                            ; ficha HL (la del DOS, 64 bytes: +1 el nombre,
                            ; +14 los atributos, +21 el tamaño; E_NO_ESTA si
                            ; no hay)
SIS_F_SIGUIENTE EQU 32      ; el siguiente, en la ficha HL (E_NO_ESTA: no hay
                            ; más)
SIS_F_ERROR     EQU 33      ; -> A = el error del DOS del último que falló
SIS_F_RUTA_ARDESK EQU 34    ; -> en DE (64 bytes), la carpeta de ARdesk
                            ; ("C:\ARDESK\", con la barra del final)
; (el portapapeles: un texto, compartido por todos los programas, también
; con DESK; se queda al volver a él)
SIS_C_HAY       EQU 35      ; -> BC = el largo del texto (0: vacío)
SIS_C_PON       EQU 36      ; el texto de la copia HL (DB segmento, slot: 0,
                            ; 0 la memoria que se ve; DW la dirección; DW el
                            ; largo, hasta 16381). Carry: sin memoria
SIS_C_LEE       EQU 37      ; el texto, a la copia HL (DB segmento, slot; DW
                            ; la dirección; DW cuántos, como mucho) -> BC =
                            ; los copiados
SIS_C_VACIA     EQU 38      ; el portapapeles, vacío
; (las ventanas de la aplicación, con las piezas que pida: del sistema.
; "La ventana", en HL: su número (1-8) o su copia, si la tiene: la dirección
; que dio al abrirla, donde el sistema tiene al día lo suyo (VA_*, también
; VA_NUM); el programa no la escribe. Los eventos y la rutina de dibujo la
; dan igual: su copia, o su número)
SIS_V_ABRE      EQU 39      ; abre una ventana como el modelo HL (VA_*), con
                            ; su copia en DE (0: sin ella) -> A = su número;
                            ; la dibuja, arriba; lo de dentro, en blanco.
                            ; Carry si no caben más
SIS_V_CIERRA    EQU 40      ; sin ventana (lo que se ve, como esté)
SIS_V_DENTRO    EQU 41      ; -> lo de dentro: HL = x, E = y, BC = ancho, D
                            ; = alto. La HD: HL = x, BC = ancho, DE = alto,
                            ; sin la y (igual en las dos: SIS_V_DENTRO_EN)
SIS_V_TITULO    EQU 42      ; el título de la ventana HL, ahora DE (VA_TITULO)
SIS_V_BOTONES   EQU 43      ; sus botones, ahora DE (VA_BOTONES)
SIS_V_BARRAS    EQU 44      ; sus barras, ahora las 12 bytes de DE (VA_V_*,
                            ; VA_H_*); si es la de arriba, otra vez
SIS_V_ESTADO    EQU 45      ; el texto HL en la línea de estado (0: nada;
                            ; lo que quepa); solo se pinta desde la primera
                            ; letra que cambia
SIS_P_FONDO     EQU 46      ; la trama del escritorio en HL = x, E = y, BC =
                            ; ancho, D = alto (para una ventana que no ocupa
                            ; toda la pantalla: lo de alrededor)
SIS_D_FICHERO   EQU 47      ; el selector de ficheros (abrir o guardar): HL
                            ; = DF_* -> A = 0, aceptado (en los búferes, la
                            ; ruta y el nombre elegidos); 1, cancelado.
                            ; Carry: sin el módulo o sin memoria (E_*), y el
                            ; aviso ya lo ha dado el sistema (desde la
                            ; interfaz 9; antes, nadie)
SIS_D_ACERCA    EQU 48      ; el Acerca de de ARdesk (0: el de ARdesk), con el nombre HL de la
                            ; aplicación; hasta una tecla o un clic
; (los módulos, .ARM: modulos.asm. En la carpeta de ARdesk, se cargan en
; segmentos del sistema y se quedan en su caché los que pueden; si falta
; memoria, se sueltan los que nadie usa. Mientras se ejecuta uno, la página
; 2 es la suya: lo que se le pasa a él, en las páginas 0 o 3)
SIS_MOD_CARGA   EQU 49      ; el módulo HL (su nombre), de tipo C -> A = el
                            ; módulo (para los de abajo). Carry: E_NO_ESTA,
                            ; E_MEMORIA, E_FICHERO (no es de ese tipo).
                            ; Con C + MOD_PROPIO: el
                            ; módulo ya está en la página 2 de la aplicación
                            ; (en 8000h: lo lleva ella; no se lee)
SIS_MOD_LLAMA   EQU 50      ; la función A del módulo B, con C, DE y HL -> lo
                            ; que deje la función (AF, BC, DE, HL)
SIS_MOD_SUELTA  EQU 51      ; suelta el módulo B
SIS_MOD_SERVICIOS EQU 52    ; -> HL = los servicios para los módulos (los S_*
                            ; de servicios.inc), para sus parámetros: solo
                            ; valen mientras se ejecuta (SIS_MOD_LLAMA)
SIS_MOD_VACIA   EQU 53      ; fuera de la caché los módulos que nadie usa
                            ; y el segundo segmento del sistema (se carga
                            ; otra vez al pedirlo), si no tiene la cola de
                            ; impresión a medias; con C = 1, también así
                            ; (DESK, al acabar); con C = 2, los del sistema,
                            ; no (DESK, sin memoria) (sus segmentos, libres) ->
                            ; A = cuántos
; (los idiomas: el elegido en el Panel de control, DESK.CFG)
SIS_I_IDIOMA    EQU 54      ; -> A = el idioma (su número en los .IDI;
                            ; 0, español)
SIS_I_TEXTOS    EQU 55      ; los textos de la aplicación en ese idioma: HL
                            ; = IT_*. Carry si no se puede (se quedan los
                            ; suyos, en español)
; (varias ventanas a la vez: sis_ventanas.asm. La de arriba, la activa: a
; ella van los demás SIS_V_*; dibujar en una de debajo, solo con SE_DIBUJA)
SIS_V_QUITA     EQU 56      ; quita la ventana HL; lo de debajo, otra vez
                            ; (SE_DIBUJA). Con A = V_QUITA_SOLO (la clásica),
                            ; sin repintar nada: quien la quita repone lo de
                            ; debajo (SELFICH.ARM, de la página 3 de la VRAM)
V_QUITA_SOLO    EQU 0A5h    ; (SIS_V_QUITA: un valor que no se da sin querer)
SIS_V_REDIBUJA  EQU 57      ; la ventana HL otra vez (0: toda la pantalla),
                            ; con lo que tenga encima (SE_DIBUJA). (Solo la
                            ; HD) HL = FFFFh: la siguiente de DESK dormida por
                            ; pintar, con SE_DIBUJA y su recorte; Z si no
                            ; queda ninguna (DESK_REANUDA; docs/hd-desk.md, 70)
SIS_V_EN       EQU 58      ; HL = x, E = y -> HL = la ventana de más arriba
                            ; en ese punto (0: el escritorio)
SIS_V_ACTIVA    EQU 59      ; -> HL = la de arriba (0: ninguna); A: no 0 con un
                            ; menú abierto o arrastrando algo
SIS_V_ESCRITORIO EQU 60     ; A = 1: la aplicación dibuja el escritorio
                            ; (SE_DIBUJA con HL = 0); 2: todo él, sin la
                            ; trama del sistema
SIS_MOD_DONDE   EQU 61      ; el módulo B -> A = su segmento, H = dónde (la
                            ; parte alta, 80h-BFh): para llamarlo uno mismo
                            ; (DESK, con su página 1). Los que DESK está
                            ; usando al lanzar una aplicación, siguen al
                            ; acabar ella
SIS_EV_CRUDO    EQU 62      ; el siguiente evento, sin los menús ni las
                            ; ventanas, sin esperar: carry si hay (A =
                            ; EV_*, C = su dato). Para los módulos de quien
                            ; dibuja él (DESK: el S_EVENTO de sus servicios)
SIS_D_QUITA     EQU 63      ; el aviso sin botones (SIS_D_AVISO con DE en un
                            ; 0: "Copiando..."), fuera
SIS_M_CONTEXTUAL_EN EQU 64  ; como SIS_M_CONTEXTUAL, en DE = x, BC = y, y con
                            ; el botón aún pulsado: al soltarlo sobre una
                            ; opción, se elige (una lista que se despliega
                            ; desde una casilla). La clásica lee solo C; la
                            ; HD, BC (hasta 479): B = 0 sirve en las dos
SIS_V_LISTA     EQU 65      ; HL = la tabla de las copias de las ventanas de
                            ; la aplicación (de abajo arriba), B = cuántas, DE
                            ; = lo que ocupa cada una: el orden, el de ella,
                            ; sin dibujar (si la aplicación lleva las suyas:
                            ; DESK). Cada una, la de su VA_NUM; las que no
                            ; tienen ventana, una nueva (con lo que haya: al
                            ; volver de un programa); las que no salen, fuera
SIS_V_RECORTE   EQU 66      ; DE = 9 bytes: el recorte de ahora (x, x final,
                            ; y, y final, DW cada uno; y DB 1 si lo hay), para
                            ; lo que la aplicación dibuje con lo suyo
SIS_V_MEDIDAS   EQU 67      ; HL = una ventana -> lo de dentro de ella, como
                            ; SIS_V_DENTRO (HL = x, E = y, BC = ancho, D = alto).
                            ; Con A = V_MEDIDAS_QUEDA (la clásica), el origen de
                            ; CTL DIBUJA se queda en ella (hasta otra cosa del
                            ; sistema: DESK, para pintar un accesorio módulo
                            ; debajo de otra ventana)
V_MEDIDAS_QUEDA EQU 0A5h
SIS_V_CLIC      EQU 68      ; el clic de ahora, en el marco de la de arriba
                            ; (como en SIS_EV_SIGUIENTE) -> A = el evento
                            ; (SE_NADA: de lo de dentro, o nada); para la
                            ; aplicación que sube ella sus ventanas
SIS_V_DIBUJO    EQU 69      ; HL = la rutina de la aplicación que dibuja lo de
                            ; dentro de la ventana IX (0: el escritorio), con
                            ; el recorte de ahora (SIS_V_RECORTE): el
                            ; redibujo, de una vez (HL = 0: con SE_DIBUJA)
SIS_V_ZONA      EQU 70      ; DE = una zona (x, x final, y, y final: DW cada
                            ; uno), otra vez, con lo que haya (SE_DIBUJA)
SIS_V_SUBE      EQU 71      ; sube la ventana HL: si se veía entera, solo su
                            ; título y sus barras (A = 0); si no, entera (A =
                            ; 1: lo de dentro, de la aplicación)
SIS_T_JUEGO     EQU 72      ; A = una clave (negrita * 128 + tinta * 4 + fondo)
                            ; -> A = su juego de letras, el de negro sobre blanco (lo genera si no está
                            ; en SIS_JUEGOS: lib/texto_sis.asm, JUEGO_BUSCA)
SIS_T_LETRA     EQU 73      ; (ya no hace nada: las letras extra, en códigos
                            ; fijos, lib/texto_sis.asm, GLIFO_ORIGEN)
SIS_V_DEBAJO    EQU 74      ; la de arriba, como una de debajo (su título
                            ; sin rayas ni cuadro de cierre): DESK, antes de
                            ; lanzar un programa que se queda su pantalla
SIS_V_ARRIBA    EQU 75      ; y otra vez como la de arriba (al volver)
SIS_V_USADA     EQU 76      ; DE = 8 bytes: la zona de la pantalla que ha
                            ; usado el programa desde SIS_P_ABRE (como
                            ; SIS_V_ZONA: lo que han ocupado sus ventanas;
                            ; si ha dibujado el escritorio, toda) -> A: bit
                            ; 0, esa zona (si no, DE sin tocar); bit 1, ha
                            ; puesto su barra de menús (SIS_M_PON)
SIS_P_AJUSTES   EQU 77      ; los ajustes (DESK.CFG) han cambiado: el
                            ; siguiente SIS_P_ABRE los lee otra vez (si no,
                            ; lanzado desde DESK, solo una vez: DESK, al
                            ; arrancar y al guardarlos)
SIS_P_FORMAS    EQU 78      ; un dibujo de rectángulos, de una vez: HL = la
                            ; lista (de cualquier página: DB x, y, ancho,
                            ; alto, color por cada uno; 0FFh al final),
                            ; desplazada a x = DE, y = A
SIS_P_VRAM_PIDE EQU 79      ; A = las líneas de VRAM que pide el programa,
                            ; fuera de la pantalla (de 16 en 16; 80 como
                            ; mucho) -> HL = la primera (la Y de las órdenes
                            ; del VDP); carry, A = E_MEMORIA, si no hay
                            ; (docs/reglas-ardesk.md, V4). Lo que pide un
                            ; programa lanzado por DESK se devuelve solo al
                            ; volver a DESK
SIS_P_VRAM_DEVUELVE EQU 80  ; HL = lo que dio SIS_P_VRAM_PIDE (0FFFDh a 0FFFFh:
                            ; ARLANZA, empieza y acaba un programa; en la
                            ; clásica, con A = de quién: programas.asm; y
                            ; 0FFFCh, sis_vram.asm)
SIS_V_MENUS     EQU 81      ; los menús DE (como los de SIS_M_PON; 0: ninguno)
                            ; de la ventana HL, en su barra de menús
                            ; (VP_MENUS: la misma rutina que la de arriba,
                            ; menus.asm); la dibuja. Lo elegido, SE_MENU. Una
                            ; ventana con menús, como mucho (la última que
                            ; los pide)
SIS_D_DIALOGO   EQU 82      ; el diálogo HL (DG_*: un texto, de 1 a 6 campos
                            ; y sus botones) -> A = el botón (como
                            ; SIS_D_AVISO); lo escrito y lo elegido, en sus
                            ; búferes (no con el último, si hay más de uno:
                            ; Cancelar)
SIS_D_GUARDAR   EQU 83      ; las preguntas al guardar, sobre el nombre HL
                            ; (40 letras como mucho), en el idioma elegido:
                            ; C = DGG_EXISTE, "Ya existe X. ¿Reemplazarlo?"
                            ; -> A = 0, Reemplazar; 1, Cancelar (quien
                            ; guarda lo mira antes: F_PRIMERO). C =
                            ; DGG_CAMBIOS, "Hay cambios sin guardar en X."
                            ; -> A = 0, Guardar; 1, No guardar; 2, Cancelar
SIS_HISTORIA    EQU 84      ; deshacer y rehacer: A = HI_*, HL = la historia
                            ; (HI_*, de la aplicación, en cualquier página:
                            ; todo lo suyo), DE = los datos de un paso, BC
                            ; = cuántos (sis_historia.asm). Carry: E_*.
                            ; Cambia BC, DE y HL
SIS_V_ESTADO_ZONA EQU 85    ; -> la línea de estado de la de arriba (abajo o
                            ; en la fila de los botones): HL = la x de la
                            ; primera letra, E = la y de las letras (la HD:
                            ; DE, de 16 bits), BC = el ancho hasta su
                            ; final. Carry si no tiene. Lo
                            ; que se pinta en ella, de la aplicación (con
                            ; SE_DIBUJA, en blanco; lib/estado.asm)
SIS_IMP         EQU 86      ; imprimir: A = IM_* (sis_imprime.asm). Cambia
                            ; BC, DE y HL
SIS_CTL         EQU 87      ; los controles (el tercer segmento: sis3.asm),
                            ; con la macro CTL: la función, en el byte de
                            ; detrás (CTL_*). A, BC, DE, HL e IX, como los
                            ; deje el programa; lo que devuelve, en AF, BC,
                            ; DE y HL (docs/interfaz-pantalla.md, 11)
SIS_V_DENTRO_EN EQU 88      ; lo de dentro, como SIS_V_DENTRO, en DE (8 bytes
                            ; del programa): DW x, y, ancho, alto (de 16 bits:
                            ; igual en las dos familias)
SIS_P_ICONOS    EQU 89      ; los iconos del escritorio, los pinta el sistema
                            ; (solo la HD; la clásica: carry, E_SERVICIO, y
                            ; DESK pinta los suyos). HL = la tabla, en la
                            ; memoria del programa: DB n (0 a 16) y n entradas
                            ; de 18 bytes: DW x, DW y (la esquina del icono),
                            ; DB el dibujo (TIPO_*), DB el estado (b0:
                            ; elegido), DS 12 el nombre (con su 0 si es más
                            ; corto). Se guarda y se pinta al recomponer el
                            ; escritorio; otra vez, solo los que cambian. Con
                            ; n = 0, ninguno. Cambia AF
SIS_V_DUERME    EQU 90      ; las ventanas que haya, dormidas o despiertas
                            ; (solo la HD; la clásica: carry, E_SERVICIO).
                            ; A = 1: DESK, justo antes de lanzar; las que
                            ; haya se duermen (sin eventos; el programa no
                            ; las ve y nada toca su copia). A = 0: DESK, al
                            ; volver; fuera las que haya dejado el programa
                            ; y las dormidas, otra vez despiertas (sin nada
                            ; dormido, nada)
SIS_ARRASTRA    EQU 91      ; arrastrar algo de la pantalla (solo la HD; la
                            ; clásica: carry, E_SERVICIO). HL = x, DE = y de
                            ; su esquina; B = el ancho (b7: con el botón
                            ; derecho), C = el alto. Con el botón pulsado, si
                            ; el puntero se mueve más de 4 puntos, un contorno
                            ; de B x C (en O exclusivo) lo sigue; al soltar,
                            ; fuera. A = 0 si no se ha movido (un clic), 1 si
                            ; sí; HL, DE = el puntero al soltar. Cambia AF, BC
SIS_P_TEXTO     EQU 92      ; la pantalla, para un programa que no es de
                            ; ARdesk (DESK, justo antes de lanzarlo; solo la
                            ; HD; la clásica: carry, E_SERVICIO, y DESK lo
                            ; hace con MODO_TEXTO). HD: el puntero fuera y la
                            ; V9990 apagada. Al despertar las ventanas
                            ; dormidas (SIS_V_DUERME, A = 0), la tarjeta se
                            ; empieza otra vez entera (el modo, las letras,
                            ; los iconos, el escritorio), los marcos se pintan
                            ; otra vez y cada ventana recibe SE_DIBUJA.
                            ; A = 1: un programa del DOS; 2: el BASIC; 3: uno
                            ; de la HD a pantalla entera (ARPAINT HD: la
                            ; imagen apagada, el puntero del sistema fuera;
                            ; al volver, DESK repinta sin leer letras ni
                            ; iconos); 4: uno que enseña un rato una imagen a
                            ; pantalla entera («Mi móvil»): después, SIS P_ABRE
                            ; devuelve la de ARdesk
SIS_T_ANCHOS    EQU 93      ; la tabla de los anchos de la letra del sistema
                            ; (la fina: 256 bytes, el de cada letra, sin el
                            ; punto de detrás), a HL del programa: así mide
                            ; él sus textos sin llamar al sistema por cada
                            ; uno (cada letra, su ancho y 1, como
                            ; SIS_T_ANCHO). Solo la HD (norma 10: DESK HD,
                            ; los nombres de una carpeta); la clásica,
                            ; carry y E_SERVICIO (SIS_T_ANCHO, letra a letra)
SIS_ESPERA      EQU 94      ; el ratón de espera (el de la carga, animado,
                            ; en el centro: docs/raton-espera.md) para un
                            ; proceso largo: A = 1, en marcha; A = 0, fuera.
                            ; Se va solo cuando el programa vuelve a esperar
                            ; al usuario (SIS_EV_SIGUIENTE), con un aviso o
                            ; un diálogo, o al abrir la pantalla; no con
                            ; SIS_EV_MIRA ni SIS_EV_CRUDO (mirar si hay ESC).
                            ; IP_ABRE lo pone solo. Sin él (desde el DOS, sin
                            ; RATON.SPR, o su VRAM usada por el programa),
                            ; nada. Cambia AF y C. En las dos (la HD, desde
                            ; dd2161a3; antes, carry y E_SERVICIO)
SIS_P_FIJA      EQU 95      ; la letra de 80 columnas en la pantalla, para un
                            ; programa sin ventana (el marco: ARTERM): HL =
                            ; una orden DO_FIJA (de cualquier página), con la
                            ; x y la y de la pantalla, recortada a ella. Carry
                            ; y E_SERVICIO: una orden mala. Solo la clásica
                            ; (docs/estudio-tres-chips.md, fase 2)
SIS_T_PINTA     EQU 96      ; (la clásica, desde la 2.1: lib/texto_desk.asm) el texto HL
                            ; con las variables de DE (TP_TAM bytes: clip_* y
                            ; t_*, lib/dibujo_datos.inc y texto_datos.inc),
                            ; proporcional o en casillas (t_negrita, DT_*); A =
                            ; TP_*. HL = la x de delante y DE = la de detrás
                            ; (TP_MIDE: DE = lo que ocupa)
TP_PINTA        EQU 0
TP_CENTRO       EQU 1       ; t_x, su centro (de una línea, proporcional)
TP_MIDE         EQU 2
TP_LINEA        EQU 3       ; E = las letras de su primera línea, en t_cols * 8
                            ; puntos (como la parte TP_PINTA)
TP_CABEN        EQU 4       ; E = las letras que caben en t_x puntos
TP_TAM          EQU 9 + 11
SIS_N           EQU 97      ; (cuántos números hay; la tabla de cada familia
                            ; puede tener menos: SIS_TABLA_N, y los de
                            ; detrás vuelven con E_SERVICIO)

; ---- Los controles: CTL nombre (CALL SIS_ENTRA / DB SIS_CTL / DB CTL_nombre;
; docs/interfaz-pantalla.md, 11 y 17). Lo del programa (la estructura en IX,
; sus textos, sus tablas), de cualquier página; sus rutinas (LS_TEXTO...), las
; llama el sistema con las páginas 1 y 2 del programa ----
    MACRO CTL funcion
    CALL SIS_ENTRA
    DB SIS_CTL, CTL_funcion
    ENDM
CTL_VERSION     EQU 0       ; -> A = la versión de los controles (CTL_INTERFAZ)
; La lista (IX = la suya, LS_*: lib/lista.inc; lo mismo que lib/lista.asm):
CTL_LISTA_DIBUJA EQU 1      ; toda
CTL_LISTA_FILAS EQU 2       ; las filas y la barra (los datos han cambiado)
CTL_LISTA_VE    EQU 3       ; la elegida, a la vista (sin dibujar)
CTL_LISTA_CLIC  EQU 4       ; HL = x, la y como llega en el evento (E; la
                            ; HD, DE) -> NC: fuera; carry, B = LSC_*
CTL_LISTA_TECLA EQU 5       ; A = la tecla -> carry si es suya (B, HL)
CTL_LISTA_IMAGEN EQU 6      ; en cada imagen (lo pulsado, otra vez)
; Las pestañas (IX = las suyas, PS_*: lib/pestanas.inc; lo mismo que
; lib/pestanas.asm, PESTANAS_*):
CTL_PEST_DIBUJA EQU 7       ; la tira entera
CTL_PEST_CLIC   EQU 8       ; HL = x, la y como llega (E; la HD, DE) -> NC:
                            ; fuera; carry, A y B
CTL_PEST_ELIGE  EQU 9       ; la elegida, A, y la tira otra vez
CTL_PEST_SIGUIENTE EQU 10   ; la de al lado -> A = la elegida
CTL_PEST_ANTERIOR EQU 11
; El formulario (IX = el suyo, FM_* y CT_*: lib/controles.inc; lo mismo que
; lib/controles.asm, FORM_*; sus campos, AT_*: lib/campo.inc):
CTL_FORM_DIBUJA EQU 12      ; todos
CTL_FORM_UNO    EQU 13      ; el control A
CTL_FORM_FOCO   EQU 14      ; el foco, al control A (FFh: ninguno)
CTL_FORM_GRIS   EQU 15      ; el control A, C = 1 en gris (0: no)
CTL_FORM_CLIC   EQU 16      ; HL = x, la y como llega (E; la HD, DE) ->
                            ; carry si era de uno (A)
CTL_FORM_TECLA  EQU 17      ; A = la tecla -> carry si es suya
CTL_FORM_ELEGIDO EQU 18     ; lo elegido, A, en una lista desplegada (lo
                            ; llama el marco: SE_MENU con CTL_ELEGIDO)
; Las medidas (docs/interfaz-pantalla.md, 11.3): para colocar los controles
; sin suponer nada de la pantalla (la clásica, la HD)
CTL_MEDIDAS     EQU 19      ; DE = dónde -> la tabla de las medidas (MD_TAM)
; Las órdenes de dibujo (docs/interfaz-pantalla.md, 18.15): x e y desde lo de
; dentro de la ventana, de 16 bits y con signo; recortadas a lo de dentro (y
; al recorte de un redibujo); los colores, CO_* y PC_*
CTL_DIBUJA      EQU 20      ; HL = una lista de órdenes (DO_*), de cualquier
                            ; página -> carry, A = E_SERVICIO: una orden mala
CTL_MARCA       EQU 21      ; lo elegido: HL = x, DE = y, BC = ancho, IX = alto
                            ; -> NC: marcado (la clásica: invierte); carry:
                            ; repíntalo tú, con PC_ELEGIDO y PC_LETRA_ELEGIDO
CTL_CURSOR      EQU 22      ; el cursor de escribir (como CTL_MARCA): invierte
CTL_N           EQU 23      ; (cuántas hay)
C3_HI           EQU CTL_N   ; (en el tercer segmento, detrás: SIS_HISTORIA,
                            ; C3_HI + HI_*: sis_historia.asm)
CTL_ELEGIDO     EQU 0FFFEh  ; (la acción de la opción de una lista desplegada
                            ; de un formulario del sistema: base/marco.asm)
CTL_INTERFAZ    EQU 3       ; (2: x e y desde lo de dentro, de 16 bits; MEDIDAS;
                            ; 3: DIBUJA, MARCA, CURSOR, MD_COLORES)
; La tabla de CTL_MEDIDAS:
MD_PANT_W       EQU 0       ; DW el ancho de la pantalla
MD_PANT_H       EQU 2       ; DW su alto
MD_MENU_H       EQU 4       ; DB la barra de menús
MD_CTL_H        EQU 5       ; DB un control del formulario (desde su y)
MD_FILA_H       EQU 6       ; DB una fila de una lista
MD_BARRA_W      EQU 7       ; DB la barra de una lista (el ascensor)
MD_PEST_H       EQU 8       ; DB la tira de las pestañas
MD_LETRA_W      EQU 9       ; DB una letra de los controles: ancho
MD_LETRA_H      EQU 10      ; DB y alto
MD_COLORES      EQU 11      ; DB cuántos colores se ven (4 con el V9938; 16
                            ; con el V9968, la V9990 y en la HD; la familia
                            ; no: MD_PANT_H, 212 en la clásica y 480 en la HD)
MD_FIJA_W       EQU 12      ; DB la letra de 80 columnas (DO_FIJA): ancho
MD_FIJA_H       EQU 13      ; DB y alto
MD_TAM          EQU 14
; La lista de CTL_DIBUJA: cada orden, su byte y sus datos (las x, y, anchos
; y altos, DW); acaba con DO_FIN
DO_FIN          EQU 0
DO_RECT         EQU 1       ; DB color / DW x, y, ancho, alto: rellena
DO_MARCO        EQU 2       ; DB color / DW x, y, ancho, alto: un marco de un punto
DO_RAYA         EQU 3       ; DB color / DW x1, y1, x2, y2: una raya
DO_RAYA_DOBLE   EQU 80h     ; (la HD, en el color de DO_RAYA: en dos filas, y
                            ; e y + 1: la tarta de ARCALC)
DO_TEXTO        EQU 4       ; DB tinta, fondo, estilo (DT_*) / DW x, y / el texto
                            ; (acabado en 0; 10, otra línea; hasta DO_TXT_MAX
                            ; letras); la letra del sistema (cada letra, su
                            ; ancho: SIS_T_ANCHO)
DO_MUEVE        EQU 5       ; DW x, y, ancho, alto, x e y de destino: mueve
                            ; una zona de lo de dentro
DO_ICONO        EQU 6       ; DB el dibujo (TIPO_*), el estado (b0: elegido)
                            ; / DW x, y: un icono de los del sistema (solo la
                            ; HD; la clásica no los tiene: la lista acaba ahí,
                            ; con carry y E_SERVICIO)
DO_LETRAS       EQU 7       ; DB el juego (CTL_LETRAS), la tinta, el estilo
                            ; (b0 negrita, b1 cursiva) / DW x, y (arriba de
                            ; la letra) / DB cuántas (DO_LT_MAX como mucho)
                            ; / por cada una, DB su código y DB su avance.
                            ; Sin fondo; solo las letras enteras. Solo la HD
DO_LT_MAX       EQU 120
DO_IMAGEN       EQU 8       ; DB el trozo (CTL_VRAM) / DW sx, sy (dentro del
                            ; trozo), x, y, ancho, alto: un trozo de la VRAM
                            ; pedida, a lo de dentro (una imagen del
                            ; programa: AREDIT)
DO_CAJAS        EQU 9       ; DB cuántas (n) / DW x, y, ancho, alto: lo que
                            ; ocupan todas / n órdenes DO_RECT seguidas (DB
                            ; DO_RECT, color / DW x, y, ancho, alto). Todas
                            ; tienen que caber en ese rectángulo: si cabe
                            ; entero en lo de dentro, no se recorta cada una
                            ; (la que no quepa en él, sí: nunca se pinta
                            ; fuera); si no, como DO_RECT. n = 0: nada. Solo
                            ; la HD (el pintor de ARCALC, hd_hoja_pinta.asm)
DO_ELIPSE       EQU 10      ; DB color / DW x, y (el centro), el radio de lado,
                            ; el de alto (de 0 a 1023; si no, carry y
                            ; E_SERVICIO): un círculo o una elipse, el borde;
                            ; con DO_LLENA en el color, rellena. Radio 0: un
                            ; punto o una raya. (En la clásica un punto es el
                            ; doble de alto que de ancho: para verlo redondo,
                            ; el radio de lado, el doble que el de alto)
DO_LLENA        EQU 80h
DO_FIGURA       EQU 11      ; como DO_IMAGEN, sin pintar los puntos de color 0
                            ; del trozo: se ve lo de debajo (una figura que se
                            ; mueve sobre un fondo)
DO_FIJA         EQU 12      ; DB tinta, fondo, estilo (DF_*) / DW x, y (arriba
                            ; de la letra) / DB cuántas (de 0 a DO_FJ_MAX) /
                            ; sus códigos (todos valen, del 0 al 255): la
                            ; letra de 80 columnas (la de la ROM del MSX, como
                            ; SCREEN 0 WIDTH 80), fija, con su fondo; cada
                            ; una, MD_FIJA_W de ancho y MD_FIJA_H de alto (la
                            ; clásica, 6 x 8; la HD, 8 x 16). Para una fila de colores
                            ; distintos, una orden por tramo, en la misma
                            ; lista. La clásica: la x, de 2 en 2 (impar: un
                            ; punto a la izquierda); FIJA.ARM (Angel, 12-12)
DO_FJ_MAX       EQU 80
DF_SUBRAYA      EQU 1       ; (el estilo de DO_FIJA) subrayada: su última
                            ; línea, entera de la tinta
DF_COLORES      EQU 2       ; (el estilo) un color por letra: «cuántas» cuenta
                            ; bytes (las letras y, detrás, un byte por letra:
                            ; bits 0-3 la tinta, CO_ 0-15; 4-6 el fondo, CO_
                            ; 0-7; 7, subrayada), hasta DO_FJ_COL letras; la
                            ; tinta, el fondo y DF_SUBRAYA de la orden no
                            ; cuentan. Una fila de 80, dos órdenes
DF_FONDO16      EQU 4       ; (el estilo, con DF_COLORES) el byte de cada
                            ; letra: la tinta en los bits 0-3 y el fondo en
                            ; los 4-7 (CO_ 0-15), sin subrayar (ARTERM con
                            ; VID_COLORES = 16; la clásica; la HD no lo usa)
DO_FJ_COL       EQU 40
DO_FJ_BYTES     EQU 2 * DO_FJ_COL   ; (lo que copia el sistema de una orden)
DO_N            EQU 13      ; (cuántas hay; la tabla de cada familia puede
                            ; tener menos: DO_TABLA_N)
DT_NEGRITA      EQU 1       ; (el estilo de DO_TEXTO)
DT_FIJA         EQU 2       ; la letra del sistema (fina, o gruesa con DT_NEGRITA),
                            ; cada una en una casilla de 8, centrada; la primera
                            ; línea; sin fondo (quien la usa borra antes). No es
                            ; una letra nueva (Angel a la HD, 30-11). En las
                            ; dos familias, solo para quien necesite columnas
DO_TXT_MAX      EQU 120

    INCLUDE "colores.inc"   ; (los colores: CO_*, PC_*)

; ---- Las funciones del segundo segmento del sistema (ARDESK2.SIS: sis2.asm) ----
S2_AJUSTES      EQU 0       ; los ajustes: DESK.CFG (C = 1: los leídos, olvidados)
S2_LETRA        EQU 1       ; la letra del sistema: DESK.FNT, a la VRAM
S2_TEXTOS       EQU 2       ; SIS_I_TEXTOS
S2_FONDO        EQU 3       ; la trama del escritorio, en la página 1 de la VRAM
S2_TEXTO        EQU 4       ; SIS_D_TEXTO
S2_AVISO        EQU 5       ; SIS_D_AVISO
S2_QUITA        EQU 6       ; SIS_D_QUITA
S2_JUEGO        EQU 7       ; un juego de letras: B = su número, C = su clave
S2_FORMAS       EQU 8       ; SIS_P_FORMAS (C = la y)
S2_USADA        EQU 9       ; SIS_V_USADA
S2_TITULO       EQU 10      ; SIS_V_DEBAJO, SIS_V_ARRIBA (C = 1, 0: sw_inactiva)
S2_ACERCA       EQU 11      ; SIS_D_ACERCA (el nombre, en sac_nombre: sis_acerca.asm)
S2_VRAM         EQU 12      ; SIS_P_VRAM_PIDE (C = 0, B = los trozos) y
                            ; SIS_P_VRAM_DEVUELVE (C = 1): sis_vram.asm
S2_APARTA       EQU 13      ; SIS_P_PUNTERO con A = 2
S2_RELOJ        EQU 15      ; el reloj de la barra (SIS_RELOJ): sis_menus_v.asm
S2_SIN_MARCO    EQU 16      ; vg_calcula, con VP_SIN_MARCO: lo de dentro, toda ella
S2_EN_MENU      EQU 17      ; MENU_SIGUE: carry si el puntero está en el
                            ; desplegable (menus_caja.inc)
S2_TAPA         EQU 18      ; el redibujo: el recorte, sin lo que tapan las de
                            ; encima (C, la primera); carry: nada (sis_tapa.asm)
S2_VB_CLIC      EQU 19      ; un clic en las barras de desplazamiento (sis_mover.asm)
S2_VB_SIGUE     EQU 20      ; una barra pulsada, cada imagen
S2_MOVER        EQU 21      ; moverla: el contorno (A = 1, movida)
S2_TAMANO       EQU 22      ; cambiarle el tamaño: el contorno (A = 0, 1, 2)
S2_BOTONES      EQU 23      ; la barra de botones de la ventana HL (sis_botones.asm)
S2_BOTON        EQU 24      ; un clic en ella: carry, HL = la acción
S2_PIEZA        EQU 25      ; SIS_V_TITULO, V_BOTONES, V_BARRAS (sv_pieza)
S2_DIALOGO      EQU 26      ; SIS_D_DIALOGO (sis_dialogo.asm)
S2_GUARDAR      EQU 27      ; SIS_D_GUARDAR
S2_SOBRE        EQU 28      ; el puntero en un botón con dibujo: su nombre en
                            ; la línea de estado (sis_botones.asm)
S2_HI           EQU 29      ; (29 a 29+HI_N-1: antes SIS_HISTORIA, que se fue al
                            ; sis3: C3_HI. En la clásica, huecos; los usa la HD
                            ; para lo suyo, así ningún número es dos cosas:
                            ; docs/decisiones-hd.md, C10)
S2_ICONOS       EQU S2_HI   ; (la HD) ICONOS.HD a la VRAM
S2_ARRASTRA     EQU S2_HI+1 ; (la HD) SIS_ARRASTRA
S2_ESCRITORIO   EQU S2_HI+2 ; (la HD) los iconos del escritorio
S2_ABRE         EQU S2_HI+3 ; (la HD) SIS_P_ABRE
S2_REDIBUJA     EQU S2_HI+4 ; (la HD) SIS_V_REDIBUJA
S2_DUERME       EQU S2_HI+5 ; (la HD) las ventanas de DESK, dormidas
S2_BASIC        EQU S2_HI+6 ; (la HD) el BASIC
S2_ESTADO       EQU S2_HI+HI_N ; SIS_V_ESTADO (sis_botones.asm)
S2_ARRIBA       EQU S2_ESTADO+1 ; la ventana HL: A = 1, la línea de estado arriba
S2_ESTADO_ZONA  EQU S2_ESTADO+2 ; SIS_V_ESTADO_ZONA
S2_ESTADO_CLIC  EQU S2_ESTADO+3 ; un clic en ella: A = SE_ESTADO (Z: no)
S2_IMP          EQU S2_ESTADO+4 ; SIS_IMP: S2_IMP + IM_*
S2_COLA         EQU S2_IMP+IP_N ; un poco de la cola de impresión
S2_ANIMA        EQU S2_COLA+1   ; el ratón de la carga, fuera (sis_anima.asm)
S2_OCUPADO      EQU S2_ANIMA+1  ; NZ: la cola, a medias (no puede salir de la caché)
S2_DENTRO_EN    EQU S2_OCUPADO+1 ; SIS_V_DENTRO_EN (sis_botones.asm)
S2_ESPERA       EQU S2_DENTRO_EN+1 ; (la clásica) SIS_ESPERA, C = A
S2_TRAMA        EQU S2_ESPERA+1 ; (la clásica) la trama, de FONDO_TIRA (sis_vram.asm)
S2_MUSICA       EQU S2_TRAMA+1 ; (la clásica) la música del programa al congelarlo y al volver (sis_musica.asm)
S2_FIJA         EQU S2_MUSICA+1 ; (la clásica) SIS_P_FIJA
S2_VTITULO      EQU S2_FIJA+1 ; (la clásica) la barra de título (sis_titulo.asm)
                            ; (sis_anima.asm)
S2_MENUS        EQU 14      ; la barra de menús en una ventana (C = 0, dibujarla;
                            ; 1, el clic; 2, SIS_V_MENUS): sis_menus_v.asm

; ---- SIS_IMP (A): imprimir por detrás (sis_imprime.asm; lo prepara el driver
; de Impresoras..., y va a la cola). Carry: no se puede, o se corta ----
IP_ABRE     EQU 0           ; un trabajo: HL = el nombre del documento (0: sin él);
                            ; DE = sus tabuladores (8 bytes, de 8 en 8 puntos; 0:
                            ; los de siempre)
IP_LINEA    EQU 1           ; HL, BC bytes: una línea (imp_msx.asm, LINEA)
IP_GRAFICO  EQU 2           ; HL, BC bytes: una franja (imp_msx.asm, GRAFICO)
IP_PAGINA   EQU 3           ; salto de página
IP_ANCHO    EQU 4           ; -> HL = los puntos de ancho (60 por pulgada), B =
                            ; las líneas de una página (sin los márgenes)
IP_CIERRA   EQU 5           ; acaba: a la cola
IP_CORTA    EQU 6           ; lo deja: no se imprime nada
IP_LISTA    EQU 7           ; HL = sitio para B trabajos (IP_E_TAM bytes cada uno:
                            ; DW su número y su nombre), en orden -> B = cuántos
                            ; hay en total (mira el disco)
IP_ESTADO   EQU 8           ; -> B: bit 0 en pausa, bit 1 imprimiendo; C = cuánto
                            ; lleva (%); HL cambia si cambia la lista (sin disco)
IP_PAUSA    EQU 9           ; C = 1 pausa; 0 sigue (también lo dejado de antes)
IP_QUITA    EQU 10          ; HL = el número de un trabajo: fuera
IP_INICIO   EQU 11          ; al arrancar: los que quedaron a medias, fuera -> B
                            ; = cuántos hay por imprimir (no empieza con ellos)
IP_BORRA    EQU 12          ; todos fuera
IP_PICA     EQU 13          ; el siguiente IP_ABRE, en pica, sea cual sea la letra de
                            ; Impresoras (lo que va por columnas: una hoja)
IP_VISTA    EQU 14          ; el siguiente trabajo, para la vista previa: IP_CIERRA
                            ; no lo pone en la cola, lo deja en COLA\nnn.TMP ->
                            ; HL = nnn (para IP_A_COLA). Sin la cola (sin
                            ; ARLANZA), IP_ABRE da carry y E_SERVICIO
                            ; (docs/vista-previa-pdf.md)
IP_A_COLA   EQU 15          ; HL = el número de un trabajo de IP_VISTA; C = 1: a la
                            ; cola (se imprime); 0: fuera. Carry si no se puede
IP_IMAGEN   EQU 16          ; HL = DW x, DW ancho (columnas de 1/60", desde el área
                            ; de impresión), DW alto (líneas de la franja: 4 por
                            ; franja) y la ruta de la imagen, acabada en 0: las
                            ; franjas que vienen son esa imagen; el PDF y la vista
                            ; previa la dan en color (docs/imagenes-color.md).
                            ; Sin ruta (un 0, k: de '0' a '9', y sitio para 64
                            ; bytes): el gráfico k del trabajo; deja ahí la ruta
                            ; del fichero en que el programa lo da en color
                            ; (COLA\nnnGk.SR7: se borra con el trabajo;
                            ; clasica/grafico_color.asm); si sigue con el 0, no hay
IP_N        EQU 17
IP_E_TAM    EQU 18

; (La ventana, VA_* y VP_*, y los estilos del texto, ST_*: en la pantalla
; clásica, clasica/sis_pantalla.inc, que incluye quien dibuja tras sis.inc)

; ---- El selector de ficheros (SIS_D_FICHERO: HL), en cualquier página ----
DF_MODO     EQU 0           ; DB 0: abrir; 1: guardar. DF_TIPOS: con unos tipos
DF_TIPOS    EQU 40h         ; (al abrir: DF_FILTRO)
DF_TITULO   EQU 1           ; DW el título (hasta 40 letras)
DF_RUTA     EQU 3           ; DW el búfer de la ruta (RUTA_MAX): al entrar, un
                            ; fichero o una carpeta (de ahí se parte); al
                            ; salir, la elegida (la carpeta y el nombre)
DF_NOMBRE   EQU 5           ; DW el búfer del nombre (13): al guardar, el que
                            ; se propone; al salir, el elegido
DF_TAM      EQU 7
DF_FILTRO   EQU 7           ; (con DF_TIPOS) DW los tipos que se pueden elegir: de 3
                            ; en 3 letras, en mayúsculas, acabado en 0 ("ARDTXT";
                            ; "WS "); hasta SDF_FILTRO_MAX

; ---- Los textos de la aplicación (SIS_I_TEXTOS: HL), en cualquier página
; (también los textos). La aplicación los lleva en español, en un bloque (tools/idiomas.py) ----
IT_FICHERO  EQU 0           ; DW el fichero de los idiomas ("ARTERM.IDI": de
                            ; tools/idiomas.py, idiomas_fichero), junto a su
                            ; .ARP (la variable PROGRAM) o en la carpeta de
                            ; ARdesk
IT_PROGRAMA EQU 2           ; DB el número de la aplicación en él (0: la
                            ; única; el formato admite 4). Bit 7: con avisos
                            ; (docs/avisos.md); en la HD, bit 6 (IT_SIEMPRE):
                            ; también en español (para volver a él tras otro
                            ; idioma: DESK HD, desde el Panel de control)
IT_SIEMPRE  EQU 40h
IT_TEXTOS   EQU 3           ; DW dónde están sus textos
IT_TAM      EQU 5           ; DW cuánto ocupan (el fichero, lo mismo)
IT_BLOQUE   EQU 7

; ---- La copia de SIS_MEM_COPIA (como la de SG_COPIA: segmentos.asm) ----
MC_ORIGEN   EQU 0           ; DB segmento, DB slot (0, 0: la memoria que se
                            ; ve, el TPA), DW la dirección
MC_DESTINO  EQU 4           ; lo mismo
MC_BYTES    EQU 8           ; DW cuántos (hacia delante: si se pisan, el
                            ; destino antes que el origen)
MC_TAM      EQU 10

; ---- Los menús (SIS_M_PON, SIS_M_CONTEXTUAL), en cualquier página, mientras
; estén puestos (el sistema los lee cuando le hacen falta). Cada opción: DW texto (0: fin; 1: una raya), DW
; atajo (un texto, a la derecha; 0: sin él; la tecla, la atiende la
; aplicación), DW acción (lo que da SE_MENU en HL: una rutina de la
; aplicación, o lo que quiera), DW condición (0: siempre activa; si no,
; una rutina de la aplicación que deja A = 1 si está activa, 0 si no: la
; llama el sistema con la página 1 de la aplicación; no puede llamar al
; sistema y puede cambiar todos los registros) ----

; ---- El aviso con campo (SIS_D_TEXTO: HL), en cualquier página ----
DT_TEXTO    EQU 0           ; DW el texto del aviso
DT_BOTONES  EQU 2           ; DW los botones (como SIS_D_AVISO)
DT_BUFER    EQU 4           ; DW el búfer: lo que se propone, y lo escrito
                            ; (acabado en 0)
DT_MAX      EQU 6           ; DB las letras, como mucho (el búfer, una más;
                            ; hasta 60)
DT_TIPO     EQU 7           ; DB DT_LIBRE: cualquier letra; DT_NOMBRE: un
                            ; nombre de fichero (8.3, en mayúsculas; el
                            ; búfer, de 13)
DT_TAM      EQU 8
DT_LIBRE    EQU 0
DT_NOMBRE   EQU 1

; ---- El diálogo (SIS_D_DIALOGO: HL), en cualquier página: arriba, un texto
; (dos líneas como mucho); los campos, uno debajo de otro, con su etiqueta a
; la izquierda; los botones, abajo. TAB, MAYÚS+TAB, arriba y abajo, o un
; clic: de un campo a otro; ENTER, el primer botón; ESC, el último ----
DG_TEXTO    EQU 0           ; DW el texto de arriba (0: sin él)
DG_BOTONES  EQU 2           ; DW los botones (como SIS_D_AVISO: de 1 a 3)
DG_N        EQU 4           ; DB los campos (de 1 a DG_MAX)
DG_CAMPOS   EQU 5           ; y cada uno (DGC_TAM bytes):
DGC_TIPO    EQU 0           ;   DB DGT_*
DGC_ETIQ    EQU 1           ;   DW su etiqueta (0: sin ella)
DGC_DATO    EQU 3           ;   DW un texto: el búfer (lo propuesto y lo
                            ;   escrito, acabado en 0); una opción: DB la
                            ;   elegida (desde 0); una casilla: DB 0 o 1
DGC_MAX     EQU 5           ;   DB un texto: las letras, como mucho (hasta
                            ;   60; el búfer, una más); una opción: cuántas
DGC_OPC     EQU 6           ;   DW una opción: sus textos (DW uno, otro...)
DGC_TAM     EQU 8
DG_MAX      EQU 6
DGT_TEXTO   EQU 0           ; cualquier letra
DGT_NOMBRE  EQU 1           ; un nombre de fichero (8.3, en mayúsculas;
                            ; el búfer, de 13)
DGT_OPCION  EQU 2           ; una de una lista: izquierda y derecha, espacio,
                            ; o un clic en sus mitades
DGT_CASILLA EQU 3           ; sí o no: espacio o un clic

; ---- Deshacer y rehacer (SIS_HISTORIA: A). Un paso: los bytes que diga la
; aplicación (lo de antes, lo de después, el cursor...), de una vez o por
; partes; el sistema los guarda en orden en un segmento (HI_ABRE lo pide;
; un paso, hasta 16 KB menos 4) o, si no queda, en el búfer HI_BASE, HI_K
; de la aplicación (caben menos; al menos el último, si cabe); lleno,
; olvida los más viejos. DE, en la página 2: del segmento HI_DSEG ----
HI_ABRE     EQU 0           ; empieza (vacía): un segmento, o el búfer (con
                            ; HI_SEG = FFh, solo el búfer)
HI_CIERRA   EQU 1           ; acaba: el segmento, devuelto
HI_VACIA    EQU 2           ; sin pasos (p. ej., otro documento)
HI_HAY      EQU 3           ; -> A: bit 0, hay que deshacer; bit 1, rehacer
HI_PON      EQU 4           ; un paso nuevo, DE (BC bytes); olvida lo deshecho
HI_CAMBIA   EQU 5           ; el paso DE en lugar del último (lo escrito
                            ; seguido: un paso)
HI_DESHACER EQU 6           ; atrás un paso -> BC = sus bytes; los BC
                            ; primeros (como mucho; 0: ninguno), a DE.
                            ; Carry si no hay
HI_REHACER  EQU 7           ; adelante un paso, igual
HI_EMPIEZA  EQU 8           ; un paso nuevo, por partes (olvida lo deshecho)
HI_ANADE    EQU 9           ; DE (BC bytes), detrás de lo del paso
HI_ACABA    EQU 10          ; el paso, hecho. (Carry en las tres si no cabe:
                            ; el paso, olvidado)
HI_LEE      EQU 11          ; lo siguiente del último deshecho o rehecho, BC
                            ; como mucho, a DE -> BC = lo leído (0: nada)
HI_LEE_ATRAS EQU 12         ; lo mismo, desde el final hacia atrás
HI_N        EQU 13
; El ratón de la carga (B16: en el tercer segmento de cada familia; la
; clásica, clasica/sis3_anima.asm), con la macro CTL:
CTL_ANIMA_CARGA EQU C3_HI + HI_N ; (DESK, al empezar) su dibujo, a su sitio:
                            ; sin carry si hay ratón
CTL_ANIMA_EMPIEZA EQU C3_HI + HI_N + 1 ; (al lanzar un programa del sistema)
                            ; en marcha; lo quita el sistema: S2_ANIMA
C3_AN_N     EQU 2
; Las letras de un programa (docs/aredit-hd.md, 2.1; detrás, para no mover
; los números de antes):
CTL_LETRAS  EQU C3_HI + HI_N + C3_AN_N ; HL = el nombre de un fichero .LHD
                            ; (de cualquier página; como lo abre el DOS), A =
                            ; uno de sus juegos -> A = el número para
                            ; DO_LETRAS; carry, A = E_*, si no se puede (sin
                            ; VRAM, sin fichero). Se suelta al volver a DESK.
                            ; La clásica no lo tiene (carry y E_SERVICIO)
CTL_VRAM    EQU CTL_LETRAS + 1 ; VRAM para un programa (sus imágenes y lo que
                            ; no quiera pintar dos veces), B = VR_*. Se suelta
                            ; toda al volver a DESK. Lo que hay: en la clásica,
                            ; 80 líneas entre todos (cada trozo, de 16 en 16,
                            ; y las líneas enteras) y, si el programa se queda
                            ; la pantalla (F_MODO en su .ARP), 208 más, que
                            ; caben seguidas; el ancho, de 4 en 4 hasta 512
                            ; (sis3_trozos.asm). En las dos, hasta 8 trozos
                            ; (docs/aredit-hd.md, 4). Al pedirlo, lo que haya:
                            ; píntalo antes de enseñarlo
VR_PIDE     EQU 0           ; HL = ancho, DE = alto (en puntos) -> A = el
                            ; número del trozo (para VR_* y DO_IMAGEN);
                            ; carry, A = E_*, si no cabe
VR_SUELTA   EQU 1           ; A = el trozo: fuera
VR_ESCRIBE  EQU 2           ; A = el trozo, DE = su línea, HL = sus puntos (de
                            ; cualquier página; 4 bits por punto, el de la
                            ; izquierda arriba; el ancho del trozo / 2 bytes.
                            ; También en la clásica desde el 18-12: un color
                            ; de ARdesk, CO_* 0-15; con el V9938, cada uno se
                            ; guarda como el suyo de los 4, VID_COL)
VR_LEE      EQU 3           ; lo mismo, al revés: A = el trozo, DE = su línea,
                            ; HL = adónde (de cualquier página): sus puntos,
                            ; el ancho del trozo / 2 bytes (lo que se ha
                            ; pintado en él con VR_DESTINO, para imprimirlo:
                            ; AREDIT, docs/aredit-hd.md, 4c)
VR_DESTINO  EQU 4           ; A = un trozo: CTL_DIBUJA pinta en él (x e y
                            ; desde su esquina; recortado a él; no se ve);
                            ; A = 0FFh: otra vez en lo de dentro de la
                            ; ventana. Si el trozo se suelta, también
VR_FICHERO  EQU 5           ; A = un trozo, HL = la ruta de una imagen (de
                            ; cualquier página): al trozo entero, sea cual sea
                            ; su tamaño (en la clásica, en blanco y negro con
                            ; trama). Carry: E_NO_ESTA, no se puede leer;
                            ; E_FICHERO, no es una imagen
VR_MIDE     EQU 6           ; HL = la ruta de una imagen -> HL = su ancho, DE =
                            ; su alto, en sus puntos (para no deformarla);
                            ; carry, como VR_FICHERO
VR_PUNTO    EQU 7           ; A = un trozo, HL = x, DE = y -> A = el color de ese
                            ; punto (0 a 15; en la clásica con el V9938, el de
                            ; los 4 que se ve, 0 a 3).
                            ; Carry y E_NO_ESTA: fuera del trozo, o no lo hay
VR_PINTA    EQU 8           ; A = un trozo, HL = DW x, y / DB el color, el del
                            ; borde: rellena desde ese punto hasta el borde
                            ; (como PAINT); con 0FFh de borde, lo que tenga
                            ; el color del punto. Lo que ya sea del color de
                            ; relleno corta también. Carry: E_NO_ESTA, el
                            ; punto está fuera; E_MEMORIA, una figura muy
                            ; enrevesada (queda a medias)
VR_FIGURAS  EQU 9           ; (solo la HD; en la clásica, E_SERVICIO) las
                            ; figuras que se mueven sobre un fondo, todas en
                            ; una llamada y sin parpadeo. A = el trozo del
                            ; fondo, HL = la tabla (de cualquier página):
                            ; DB cuántas (FG_MAX como mucho), el trozo de
                            ; trabajo (FG_ZONA de lado, por lo menos: lo que
                            ; tenga se pierde) / DW x, y del fondo en lo de
                            ; dentro de la ventana; y FG_TAM bytes por figura,
                            ; de la de más abajo a la de más arriba (FG_*). El
                            ; fondo no cambia: pinta en él lo que deba quedarse.
                            ; Se recorta al fondo y a lo de dentro de la
                            ; ventana. Detrás, el programa pasa FG_X e FG_Y a
                            ; FG_XA y FG_YA. Carry, E_NO_ESTA: no están el fondo
                            ; o el de trabajo, o son demasiadas
VR_N        EQU 10
FG_MAX      EQU 16          ; (figuras en una llamada)
FG_ZONA     EQU 64          ; (el lado del trozo de trabajo)
FG_CABECERA EQU 6
FG_TROZO    EQU 0           ; DB el trozo de su dibujo (el color 0, transparente);
                            ; + FG_IGUAL: no ha cambiado (se pinta solo si otra
                            ; que cambia le toca)
FG_W        EQU 1           ; DB ancho y alto (de 1 a 32)
FG_H        EQU 2
FG_SX       EQU 3           ; DW dónde está su dibujo en el trozo
FG_SY       EQU 5
FG_X        EQU 7           ; DW dónde va, desde la esquina del fondo, con signo
FG_Y        EQU 9           ; (x = FG_NADA: ya no está)
FG_XA       EQU 11          ; DW dónde estaba (x = FG_NADA: no estaba)
FG_YA       EQU 13
FG_TAM      EQU 15
FG_IGUAL    EQU 80h
FG_NADA     EQU 8000h
CTL_PALETA  EQU 98          ; la paleta del programa (ARTERM: los 16 de ANSI;
                            ; docs/arterm-hd.md, 4): HL = 16 x 3 bytes (rojo,
                            ; verde y azul, de 0 a 31: las entradas de CO_*),
                            ; de cualquier página; 0, la del sistema. Es de
                            ; la ventana de arriba al llamar: puesta mientras
                            ; está arriba; con otra arriba, la del sistema.
                            ; Al cerrarse esa ventana o salir el programa,
                            ; olvidada. Solo la HD (detrás de todas, en el
                            ; cuarto segmento: C4_PALETA; 98 desde el 18-12,
                            ; con IP_IMAGEN: antes, 97); la clásica, carry
                            ; y E_SERVICIO
C3_LT_N     EQU 2
    IFNDEF HD
C3_AN_ESPERA EQU CTL_VRAM + 1 ; (solo del sistema: SIS_ESPERA, A = 1; la
                            ; clásica, sis3_anima.asm)
C3_MENU     EQU C3_AN_ESPERA + 1 ; (solo del sistema) dibuja el desplegable
                            ; mb_* (menus.asm; sis3_menu.asm)
C3_CUADROS  EQU C3_MENU + 1 ; (ídem) los cuadros del título (sis3_cuadros.asm)
C3_MINIMIZA EQU C3_CUADROS + 1 ; (ídem) ¿un clic en el de minimizar?
CV_TITULO   EQU 0A000h      ; (en el segmento SIS_CONVIVE: sv_estado) el título
CV_TITULO_MAX EQU 12        ; de la ventana de un programa que se minimiza
    ENDIF
    IFDEF HD
; ---- Los números del tercer segmento de la HD (sv_s3), tras los de
; SIS_HISTORIA (C3_HI + HI_*), que la HD no tiene, para no ser dos cosas.
; Solo de la HD: en la clásica no hay nada aquí (docs/decisiones-hd.md, C3) ----
C3_COMPONE_HD EQU C3_HI + HI_N + C3_AN_N + C3_LT_N ; COMPONE (hd_compone.asm; antes, el
                            ; ratón de la carga: CTL_ANIMA_*)
C3_REDIBUJA_HD EQU C3_COMPONE_HD + 1 ; SIS_V_REDIBUJA (hd_redibuja.asm;
                            ; S2_REDIBUJA lo pasa)
C3_MUEVE_HD EQU C3_COMPONE_HD + 2 ; una ventana movida, a la pantalla
                            ; (hd_mueve.asm)
C3_VE_HD    EQU C3_COMPONE_HD + 3 ; ¿la ventana HL se ve entera? (hd_mueve.asm)
C3_CRUZA_HD EQU C3_COMPONE_HD + 4 ; cz_*, cruzada con rd_zona: el título de
                            ; una ventana de debajo (hd_redibuja.asm)
C3_RECTOS_HD EQU C3_COMPONE_HD + 5 ; B rectángulos (HL), del color de la orden
                            ; (DO_ELIPSE: hd_elipse.asm)
C3_REPINTA_HD EQU C3_COMPONE_HD + 6 ; sv_repinta: a DESK un momento, que
                            ; pinta sus dormidas (hd_redibuja.asm)
C3_RECORTE_HD EQU C3_COMPONE_HD + 7 ; SIS_V_RECORTE: rd_zona, a cz_copia
                            ; (hd_redibuja.asm)
C3_ARRASTRA_HD EQU C3_COMPONE_HD + 8 ; mover la ventana HL por el título, con
                            ; el ratón (vn_arrastra, hd_mover_s3.asm: la
                            ; llama C3_CLIC_HD, desde el cuarto segmento)
C3_SW_CLIC_HD EQU C3_COMPONE_HD + 9 ; un clic con ventanas: lo común, SW_CLIC
                            ; (base/sis_sw_clic.asm, C7; hd_sw_clic.asm)
C3_MARCO_HD EQU C3_COMPONE_HD + 10 ; el marco negro de la ventana HL: cuatro
                            ; rayas (vn_cuerpo; hd_redibuja.asm, C3_MARCO_HD_F)
C3_HD_N     EQU 11
; ---- Los del cuarto segmento de la HD (ARDESK4.SIS, hd_sis4.asm): sv_s3 los
; manda allí, desde C4_BASE (la barra de botones y la línea de estado: C3,
; hd_botones.asm). Los números, seguidos de los del tercero ----
C4_BASE     EQU C3_COMPONE_HD + C3_HD_N
C3_CLIC_HD  EQU C4_BASE     ; el clic en el marco de la de arriba: el
                            ; título (cerrar, moverla), los botones, la línea
                            ; de estado (hd_botones.asm) -> NZ y un evento, o Z
C3_BOTONES_HD EQU C4_BASE + 1 ; la barra de botones de la ventana HL,
                            ; donde dibuja (vn_al: vn_pinta)
C3_V_BOTONES_HD EQU C4_BASE + 2 ; SIS_V_BOTONES (SC_PIEZA)
C3_V_ESTADO_HD EQU C4_BASE + 3 ; SIS_V_ESTADO (SX_ESTADO)
C3_ESTADO_ZONA_HD EQU C4_BASE + 4 ; SIS_V_ESTADO_ZONA (SC_ESTADO_ZONA:
                            ; la y, en DE)
C3_SOBRE_HD EQU C4_BASE + 5 ; S2_SOBRE (SC_SOBRE, cada 4 imágenes)
C3_ARRIBA_HD EQU C4_BASE + 6 ; la ventana HL: A = 1, la línea de
                            ; estado en la fila de los botones (SC_ARRIBA)
C4_BARRA_Y  EQU C4_BASE + 7 ; la ventana HL -> HL = la y de su barra de
                            ; botones (vg_bt: para hd_redibuja.asm)
C4_IMP      EQU C4_BASE + 8 ; SIS_IMP: C4_IMP + IP_* (lo común,
                            ; sis_imprime.asm; en la clásica, S2_IMP)
C4_COLA     EQU C4_IMP + IP_N ; un poco de la cola de impresión (S2_COLA de
                            ; la clásica: sv_ev_lee, sis_eventos.asm)
C4_LT_CARGA EQU C4_COLA + 1 ; CTL_LETRAS (hd_letras_prog.asm)
C4_LT_SUELTA EQU C4_COLA + 2 ; las de los programas, fuera (SIS_P_VRAM_DEVUELVE)
C4_LT_DATOS EQU C4_COLA + 3 ; el juego C -> HL = su primera línea de la
                            ; VRAM, DE = el byte de la línea donde empieza,
                            ; B = bytes por fila, C = cuántas letras (desde
                            ; la 32); carry si no está
C4_HI       EQU C4_LT_DATOS + 1 ; SIS_HISTORIA: C4_HI + HI_* (lo común,
                            ; sis_historia.asm; en la clásica, en el tercero,
                            ; C3_HI)
C4_VR       EQU C4_HI + HI_N ; CTL_VRAM (hd_vram_prog.asm): B = VR_*, C = A
C4_VR_DATOS EQU C4_VR + 1   ; el trozo C -> HL = su x, DE = su y, BC = su
                            ; ancho (en la VRAM); carry si no está
C4_VR_ALTO  EQU C4_VR + 2   ; el trozo C -> HL = su alto; carry si no está
                            ; (VR_DESTINO: hd_do_imagen.asm)
C4_AN_EMPIEZA EQU C4_VR + 3 ; CTL_ANIMA_EMPIEZA (hd_anima_s4.asm; desde el
                            ; tercero, que mira si hay pantalla)
C4_BAJO_MENU EQU C4_VR + 4  ; lo de debajo de un desplegable: C = 0, a la
                            ; VRAM que no se ve; C = 1, otra vez a su sitio
                            ; (hd_bajo_menu.asm; en el tercero hasta el 5-12)
C4_PALETA   EQU C4_VR + 5  ; CTL_PALETA (hd_paleta.asm)
C4_ELIPSE   EQU C4_VR + 6  ; DO_ELIPSE: HL = la orden (hd_elipse.asm)
C4_FIGURA   EQU C4_VR + 7  ; DO_IMAGEN y DO_FIGURA: HL = la orden, DE y BC =
                            ; x e y recortados (hd_vram_pinta.asm)
C4_N        EQU 8 + IP_N + 1 + 3 + HI_N + 8
    ASSERT CTL_PALETA == C4_PALETA
    ENDIF
HI_SEG      EQU 0           ; (la historia) DB el segmento (0: el búfer)
HI_SLOT     EQU 1           ; DB su slot
HI_BASE     EQU 2           ; DW dónde (sin segmento: el búfer, lo pone la
                            ; aplicación)
HI_K        EQU 4           ; DW cuánto (sin segmento: lo del búfer; 0: nada)
HI_P        EQU 6           ; DW dónde se está (lo de antes, para deshacer)
HI_E        EQU 8           ; DW dónde acaba (de P a E, para rehacer)
HI_INI      EQU 10          ; DW el paso a medias (FFFFh: ninguno)
HI_O        EQU 12          ; DW lo que queda por leer del último deshecho
HI_Q        EQU 14          ; o rehecho: dónde y cuánto
HI_DSEG     EQU 16          ; DB el segmento de DE si está en la página 2 (0:
                            ; el del TPA): lo pone la aplicación
HI_TAM      EQU 17

; ---- Las preguntas al guardar (SIS_D_GUARDAR: C) ----
DGG_EXISTE  EQU 0
DGG_CAMBIOS EQU 1

; ---- Los eventos (SIS_EV_SIGUIENTE, SIS_EV_MIRA: A) ----
SE_NADA     EQU 0
SE_TECLA    EQU 1
SE_CLIC     EQU 2
SE_CLIC2    EQU 3           ; (el botón derecho)
SE_IMAGEN   EQU 4           ; (ha pasado una imagen sin nada más)
SE_MENU     EQU 5           ; una opción de un menú: HL = su acción
SE_CERRAR   EQU 6           ; el cuadro de cierre de la ventana
SE_BOTON    EQU 7           ; un botón de la ventana: HL = su acción
SE_TAMANO   EQU 9           ; la ventana, movida o de otro tamaño (por el
                            ; usuario): la estructura, ya con lo nuevo; la
                            ; ventana, otra vez, con lo de dentro en blanco
                            ; (la aplicación lo vuelve a dibujar)
SE_BARRA    EQU 8           ; una barra de desplazamiento movida: C = cuál
                            ; (0 la vertical, 1 la horizontal), HL = desde
                            ; dónde (ya en la estructura)
SE_ESTADO   EQU 12          ; la línea de estado (SIS_V_ESTADO_ZONA): C = 1,
                            ; un clic en ella (HL = x, E = y); C = 0, otra
                            ; vez entera (lo de ella, tapado un momento: el
                            ; nombre de un botón con dibujo)
SE_MENU_NADA EQU 11         ; un menú, cerrado sin elegir nada (DESK: si
                            ; se abrió desde la aplicación congelada, a ella)
SE_VUELVE   EQU 13          ; (la clásica, desde la 2.1) se vuelve de haberlo minimizado: uno
                            ; que se queda la pantalla (F_MINI: AREDIT, ARCALC)
                            ; pide y pone otra vez su VRAM, su barra de menús y
                            ; su pantalla (SIS_V_REDIBUJA); los demás, nada
SE_DIBUJA   EQU 10          ; lo de dentro de la ventana HL, otra vez (HL =
                            ; 0: el escritorio, con SIS_V_ESCRITORIO): el
                            ; sistema ya ha dibujado su marco (lo de dentro,
                            ; en blanco) y recorta lo que se dibuje hasta el
                            ; siguiente SIS_EV_SIGUIENTE. Llega al quitar o
                            ; mover una ventana, al subir una de debajo (con
                            ; un clic: el clic no llega) y con
                            ; SIS_V_REDIBUJA

; ---- Los errores (con carry: A) ----
E_SERVICIO  EQU 1           ; no hay ese servicio (un sistema más viejo)
E_MEMORIA   EQU 2
E_FICHERO   EQU 3           ; (otro error del DOS: SIS_F_ERROR)
E_NO_ESTA   EQU 4           ; no está (el fichero, la carpeta)
E_LLENO     EQU 5           ; el disco, o su raíz, lleno
E_FIN       EQU 6           ; el final del fichero
E_DISCO     EQU 7           ; un error del disco (sin disco, protegido...)
E_EXISTE    EQU 8           ; ya existe
E_NOMBRE    EQU 9           ; el nombre, la ruta o la unidad no valen

MOD_PROPIO  EQU 40h         ; (SIS_MOD_CARGA: C + MOD_PROPIO)

