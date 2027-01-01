; ARdesk - Copyright (c) 2026 Angel Rodriguez Prada <angel@msxclub.es>
; MIT License: see the file LICENSE-PROG.
;
; ============================================================
; acc_mod.inc - Los accesorios como módulos independientes (docs/accesorios.md):
; lo que comparten el módulo de cada accesorio (NOTAS.ARM...) y quien lo
; aloja (base/acc_host.asm: DESK, un programa de pruebas y, más adelante, el
; sistema).
; - El módulo solo usa el sistema (SIS, CTL) y la librería: nada de la pantalla
;   de una familia. Dibuja con CTL DIBUJA (DO_*, desde lo de dentro de su
;   ventana, de 16 bits) y CTL CURSOR; mide con CTL MEDIDAS. El mismo módulo
;   sirve para la clásica y para la HD.
; - Quien lo aloja abre la ventana (cada familia, la suya: el modelo VA_* es de
;   cada una), le pasa los eventos de ella y lo llama «con la página 1 del
;   programa» (el segmento del módulo en la página 2): el módulo puede llamar
;   al sistema.
; - Sus funciones, en 8020h + 3n (como los demás módulos). Lo que se le pasa,
;   en registros; lo que devuelve, en registros (lo que esté en su segmento,
;   como el título, quien lo aloja lo copia antes de soltar la página 2).
; ============================================================
    IFNDEF ACC_MOD_INC
    DEFINE ACC_MOD_INC

MOD_ACCESORIO   EQU 13      ; el tipo de módulo (base/modulos.asm)

AC_INFO     EQU 0           ; recién cargado (o al abrir otra vez): lee lo suyo
                            ; (el Panel e Impresoras: A = cuántos idiomas, DE =
                            ; sus nombres y HL = los ajustes, si los da el
                            ; programa; A = 0, los lee él: panelacc.asm, PN_INFO)
                            ; -> HL = el título (en su segmento: hasta
                            ; ACC_TIT_MAX letras y el 0), BC = el ancho y DE =
                            ; el alto de lo de dentro (en puntos)
AC_DIBUJA   EQU 1           ; lo de dentro, todo (la ventana ya es la del
                            ; sistema: SE_DIBUJA, o la de arriba)
AC_CLIC     EQU 2           ; un clic en lo de dentro: HL = x, DE = y (desde
                            ; lo de dentro, de 16 bits: desde donde dibuja CTL
                            ; DIBUJA); y en la pantalla, BC = x, IX = y (para
                            ; CTL FORM_CLIC, LISTA_CLIC...)
AC_TECLA    EQU 3           ; A = la tecla -> carry si era suya. AC_K_CTX: el
                            ; botón derecho en lo de dentro: su menú, si lo
                            ; tiene, con DE = lo de quien lo aloja (ACX_*;
                            ; ctx_pila.asm); si no, NC y es del programa
AC_K_CTX    EQU 0FFh
ACX_ACCION  EQU 0           ; (DE) DW la acción (A = la tecla elegida)
ACX_CORTAR  EQU 2           ;      DW los textos: Cortar, Copiar, Pegar y
ACX_COPIAR  EQU 4           ;      Seleccionar todo, en su idioma
ACX_PEGAR   EQU 6
ACX_TODO    EQU 8
AC_CIERRA   EQU 4           ; se va a cerrar: guarda lo suyo (L no 0: porque se
                            ; sale del programa; DE = la copia de su ventana:
                            ; Notas y la Calculadora lo apuntan, acc_apunta.asm)
; (Solo el Panel de control, ACC_PANEL: los demás no tienen estas)
AC_MENU     EQU 5           ; lo elegido en un desplegable suyo (SE_MENU con
                            ; CTL_ELEGIDO): A = cuál (para CTL FORM_ELEGIDO)
AC_IMAGEN   EQU 6           ; cada 64 imágenes, con su ventana abierta (la hora)
AC_HECHO    EQU 7           ; (Formatear) lo que pidió, hecho: A = el resultado
                            ; -> carry: que se pinte otra vez una franja de lo
                            ; de dentro (DE = su y, BC = su alto; todo el ancho:
                            ; SIS V_ZONA, que le da AC_DIBUJA con el recorte)
; (Y el Panel, tras AC_CLIC, AC_TECLA y AC_MENU, en B lo que pide al programa
; (ACC_PIDE: A, y en HL los ajustes, ACA_*): 0, nada. Con ACP_*, los ajustes
; del Panel: D = la trama, E = los colores, H = el doble clic, L = el clic, C
; = el idioma (como en DESK.CFG). El Panel no escribe DESK.CFG: el programa
; los aplica y los guarda (al cerrar el Panel; el idioma, ya), con SIS
; P_AJUSTES. Un disco por clic era más de un segundo en la clásica)
ACP_IDIOMA  EQU 1           ; otro idioma: los textos, otra vez (el título del
                            ; Panel lo pone acc_host)
ACP_AJUSTES EQU 2           ; otra trama, colores, doble clic o clic
; (Impresoras, ACC_IMPRESORAS: con los ajustes de quien lo aloja (AC_INFO, A
; no 0: HL), los cambia allí mismo y lo dice; sin ellos, los suyos)
ACP_IMPRESORA EQU 3         ; otra calidad, letra, golpe, margen o papel
ACP_DRIVER  EQU 4           ; otro driver: que se guarde ya (el sistema lo lee
                            ; de DESK.CFG al imprimir)
; (Formatear, ACC_FORMATEAR: la unidad, su letra, en C con AC_INFO)
ACP_FORMATEA EQU 5          ; el formateo completo (búfer: un segmento en la
                            ; página 2): C = el formato, D = la unidad (1 =
                            ; A:); y luego AC_HECHO con A = el error del DOS
ACP_FORMATEADO EQU 6        ; formateado (o no): su espacio libre, olvidado
; (La vista previa, ACC_VISTA: tras AC_CLIC y AC_TECLA, en B)
ACP_CIERRA  EQU 7           ; que se cierre (Imprimir, ESC)
ACP_ABRE    EQU 9           ; (Red, en DESK: «Avanzado...») que se cierre y se
                            ; abra Estado de red (ACC_REDEST)
ACP_RED     EQU 10          ; (El tiempo, el Calendario: «Abrir Red») que se
                            ; cierre y se abra Red (ACC_RED_CEN)
ACP_VE_IMP  EQU 11          ; (el Panel, sus iconos) que se abra Impresoras
ACP_VE_RED  EQU 12          ; (ACC_IMPRESORAS) o Red (ACC_RED_CEN), encima
ACP_PDF     EQU 8           ; «PDF...»: el selector (Guardar) en el programa
                            ; (el módulo, en la página 2, no puede: el
                            ; selector va ahí) y, si se elige, AC_PDF
AC_PDF      EQU 5           ; (solo la vista previa) el PDF, con un bloque
                            ; AHP_* en la pila del programa: C = 0, que lo
                            ; prepare (HL = el bloque, DE = la ruta del
                            ; documento, 0 o vacía: el selector, su título,
                            ; la ruta y el nombre con .PDF); C = 1, que lo
                            ; escriba (HL = la ruta elegida, en el bloque) ->
                            ; A = 0, hecho; 1, no se ha podido (y el aviso,
                            ; en AHP_TEXTO)
AHP_RUTA    EQU DF_TAM      ; (el bloque: primero, lo del selector, DF_*)
AHP_NOMBRE  EQU AHP_RUTA + RUTA_MAX
AHP_TEXTO   EQU AHP_NOMBRE + 13 ; (el título del selector; o el aviso)
AHP_TEXTO_MAX EQU 40
AHP_TAM     EQU AHP_TEXTO + AHP_TEXTO_MAX
ACA_TRAMA   EQU 0           ; (los ajustes de ACC_PIDE, en HL: como en DESK.CFG)
ACA_COLOR   EQU 1
ACA_DOBLE   EQU 2
ACA_CLIC    EQU 3
ACA_IDIOMA  EQU 4
ACA_UNIDAD  EQU ACA_TRAMA   ; (ACP_FORMATEA, en ah_ajustes: D y C)
ACA_FORMATO EQU ACA_IDIOMA

ACC_TIT_MAX EQU 23          ; (el título, como mucho: «Panel de control», 16)

ACC_NOTAS   EQU 0           ; los accesorios, por su número (SIS_ACC_ABRE,
ACC_CALC    EQU 1           ; acc_nombres)
ACC_PANEL   EQU 2           ; (el Panel de control: solo DESK, con DEFINE
                            ; ACC_CON_PANEL; docs/panel-comun.md)
                            ; (Impresoras, el 3: también; IMPREACC.ARM)
ACC_FORMATEAR EQU 4         ; (Formatear: también; FORMAACC.ARM)
ACC_ESTEMSX EQU 5           ; (Este MSX: también; ESTEACC.ARM. Antes,
                            ; ESTEMSX.ARP: esteacc.asm)
ACC_REDEST  EQU 6           ; (Estado de red, El tiempo y Calendario: también;
ACC_REDTIEM EQU 7           ; REDEST.ARM, REDTIEM.ARM y REDCAL.ARM: red.asm
ACC_REDCAL  EQU 8           ; con RED_ACC, red_acc.asm. Antes, ESTRED.ARP...
                            ; Al acabar su cuadro piden cerrarse: B =
                            ; ACP_CIERRA, como la vista previa)
    IFDEF ACC_CON_PANEL
ACC_IMPRESORAS EQU 3
ACC_RED_CEN EQU 9           ; (Red: la ventana de la red, docs/red-central.md;
ACC_N0      EQU 10          ; REDCEN.ARM). (Cuántos aloja quien lo incluye)
    ELSE
    IFDEF ACC_CON_IMP       ; (un programa que imprime: «Impresoras...» en su
ACC_IMPRESORAS EQU 2        ; menú ARdesk, tras Notas y Calculadora; Angel,
ACC_N1      EQU 3           ; 17-12)
    ELSE
ACC_N1      EQU 2
    ENDIF
    IFDEF ACC_CON_RED       ; (un programa de la red: «Abrir Red»,
ACC_RED_CEN EQU ACC_N1      ; red_avisa.asm)
ACC_N0      EQU ACC_N1 + 1
    ELSE
ACC_N0      EQU ACC_N1
    ENDIF
    ENDIF
    IFDEF ACC_CON_VISTA     ; (la vista previa de impresión: VISTAACC.ARM,
ACC_VISTA   EQU ACC_N0      ; con ACC_VISTA_ABRE; docs/vista-previa-pdf.md)
ACC_N       EQU ACC_N0 + 1
    ELSE
ACC_N       EQU ACC_N0
    ENDIF

    ENDIF
