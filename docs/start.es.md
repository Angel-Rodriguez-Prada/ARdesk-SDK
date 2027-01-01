# Programación: empezar

[ARdesk SDK](../README.es.md) · [English](start.md)

Lo común a los programas de ARdesk en C y en ensamblador: qué se instala, el primer programa, las normas y la correspondencia entre los dos lenguajes.

## Capítulos

1. [Programar para ARdesk](#intro)
2. [Preparar el ordenador](#preparar)
3. [El primer programa](#primero)
4. [El programa y ARdesk](#arp)
5. [Las normas](#normas)
6. [De C a ensamblador](#tabla)
7. [La licencia](#licencia)

<a id="intro"></a>

## Programar para ARdesk

Este manual describe lo común a los programas de ARdesk en C y en ensamblador del Z80. Está dirigido a quien ya programa en uno de los dos lenguajes. Los otros dos manuales son la referencia de cada uno:

| Manual | Contenido |
|---|---|
| **Programación: empezar** | Este. Lo común a los dos lenguajes |
| **Programación en C** | Todas las funciones de la librería de C |
| **Programación en ensamblador** | Todos los servicios del sistema, los registros y la memoria |

Para aprender desde cero, el curso [Programa para ARdesk en C](http://msxclub.es/cursos/c-ardesk), en msxclub.es.

<a id="que-es"></a>

### Qué es un programa de ARdesk

Un programa es un solo fichero, con la extensión `.ARP`, que contiene también su nombre y su icono. Abre una o varias ventanas, espera los eventos (una tecla, un clic, una opción de un menú) y dibuja el interior de sus ventanas cada vez que ARdesk se lo pide.

ARdesk se encarga del ratón, los menús, los bordes de las ventanas, los botones, las barras de desplazamiento, los avisos y el selector de ficheros.

<a id="versiones"></a>

### ARdesk y ARdesk HD

|  | Pantalla | Colores |
|---|---|---|
| **ARdesk** (la versión clásica) | MSX2, 512 x 212 puntos | 4 (16 con V9968 o V9990) |
| **ARdesk HD** | V9990, 640 x 480 puntos | 16 |

El mismo fichero `.ARP` puede funcionar en las dos, como el primer programa de este manual. Para que se vea bien en ambas, el programa coloca lo que dibuja según las medidas de su ventana.

<a id="dos-uno"></a>

### ARdesk 2.0 y ARdesk 2.1

Con el paquete se hacen programas para ARdesk 2.0 o posterior. Esto solo está desde ARdesk 2.1, en la versión clásica:

- Varios programas abiertos a la vez, y minimizarlos.
- En las ventanas, cada letra con su ancho. En ARdesk 2.0, todas miden 8 puntos. Si el programa mide los textos, queda bien en las dos.

Lo demás que es solo de ARdesk 2.1 está indicado en su sitio, en cada manual.

<a id="elegir"></a>

### C o ensamblador

|  | C | Ensamblador |
|---|---|---|
| Conocimientos previos | C | Ensamblador del Z80 y MSX-DOS 2 |
| Los eventos y la ventana | Lo hace la librería: abre la ventana, atiende al usuario y llama a las funciones del programa | Lo hace el programa, o los ficheros para programar |
| El primer programa, sin el icono | Unas 60 líneas | Unas 180 líneas |
| Tamaño del primer programa | 4 KB | 1 KB |
| Tamaño máximo | Algo menos de 48 KB, y los datos grandes en bloques | 48 KB, y más con bancos |

<a id="preparar"></a>

## Preparar el ordenador

Los programas se escriben y se compilan en un ordenador con Windows, Linux o Mac, y después se copian al MSX.

<a id="paquete"></a>

### El paquete de programación

Descomprima `ARDESK-PROG.ZIP` en una carpeta. Dentro está `ARDESK-PROG`, con:

| Carpeta | Contenido |
|---|---|
| `MANUAL` | Los tres manuales, en español y en inglés |
| `C` | La librería de C, ya compilada, y sus ejemplos |
| `INCLUDE` | Los ficheros del sistema para los programas en ensamblador |
| `PLANTILLA` | El primer programa, en ensamblador |
| `TEMPLATE` | El mismo, en inglés |

Fuera de las carpetas está `PROGRAMA-NUEVO.html`, para empezar un programa propio (ver [Hacerlo con «Programa nuevo»](#nuevo)).

> **Nota:** Use una carpeta sin espacios en el nombre, por ejemplo `C:\MSX`.

<a id="instalar"></a>

### El compilador o el ensamblador

Solo hace falta el del lenguaje elegido:

| Lenguaje | Programa | Dónde está |
|---|---|---|
| C | SDCC 3.6.0 o posterior | [https://sdcc.sourceforge.net](https://sdcc.sourceforge.net) |
| Ensamblador | sjasmplus | [https://github.com/z00m128/sjasmplus](https://github.com/z00m128/sjasmplus) |

Su carpeta debe estar en el PATH del sistema (en SDCC, la carpeta `bin`). Se comprueba en una línea de órdenes nueva, con `sdcc --version` o `sjasmplus --version`.

<a id="fusionc"></a>

### SDCC y Fusion-C

Para programar en C para ARdesk solo hace falta SDCC. Los ejemplos y el código de «Programa nuevo» no usan Fusion-C.

Si Fusion-C está instalada en el mismo ordenador, es posible que a SDCC se le hayan quitado `printf`, `putchar` y `sprintf`, porque Fusion-C tiene las suyas. Entonces, un programa que use `sprintf` no compila, y el enlazador avisa de que falta `_sprintf`. Hay dos soluciones:

- Con SDCC 3.6.0, añadir `fusion.lib` detrás de los `.c`, en `compile.bat` o en `compile.sh`. Su `sprintf` es más sencilla: no admite anchos como `%5d`.
- Instalar la librería original de SDCC: el fichero `z80.lib`, en la carpeta `lib\z80` de SDCC.

Qué se puede usar de Fusion-C en un programa de ARdesk: ver [«MSXgl y Fusion-C», en el manual de C](c.es.md#msxgl).

<a id="probar"></a>

### Dónde probar los programas

En un MSX con ARdesk 2.0 o posterior, o en un emulador con ARdesk instalado.

<a id="primero"></a>

## El primer programa

Es el mismo en los dos lenguajes: una ventana que cuenta los clics, con un menú, un botón y una línea de estado. Está en el paquete, listo para compilar.

![El primer programa, en ARdesk](img/primero.png)

*El primer programa, en ARdesk*

<a id="hacer-c"></a>

### Hacerlo en C

1. En la carpeta `C\examples\hello`, haga doble clic en `compile.bat`. En Linux y Mac, ejecute `sh compile.sh` en esa carpeta.
2. El resultado es `HELLO.ARP`, en la misma carpeta. Sus textos están en inglés.

<a id="hacer-asm"></a>

### Hacerlo en ensamblador

1. En la carpeta `PLANTILLA`, haga doble clic en `ENSAMBLA.BAT`. En Linux y Mac, ejecute `sh ensambla.sh` en esa carpeta.
2. El resultado es `PROGRAMA.ARP`, en la misma carpeta.

Si aparece un error, compruebe que el compilador o el ensamblador está en el PATH (ver [El compilador o el ensamblador](#instalar)).

<a id="poner"></a>

### Ponerlo en ARdesk

1. Copie el fichero `.ARP` a la carpeta de un grupo de ARdesk, por ejemplo `UTILIDAD`.
2. Abra ese grupo en el escritorio. El programa aparece con su nombre y su icono.
3. Haga doble clic en él.

| Grupo | Carpeta |
|---|---|
| Aplicaciones | `APLICAC` |
| Utilidades | `UTILIDAD` |
| Red | `INTERNET` |
| Juegos | `JUEGOS` |

- El nombre del fichero tiene 8 letras como máximo. Cada grupo admite 16 programas.

<a id="listado-c"></a>

### El programa en C

Este es `hello.c`, con los textos y los comentarios en español y sin el icono:

```
#include "ardesk.h"

AR_PROGRAM("Hola C", AR_CLASSIC + AR_HD);

static char count[] = "Clics: 0";

/* Lo de dentro de la ventana: ARdesk la llama cada vez que hace falta */
static void draw(void)
{
    AR_DrawFrame(AR_C_FRAME, 8, 6, 200, 30);
    AR_DrawTextColor(16, 16, count, AR_BLACK, AR_C_WINDOW, AR_BOLD);
}

static void click(void)
{
    char *digit = count + sizeof(count) - 2;    /* la última letra */

    if (*digit == '9')                          /* de 0 a 9 */
        *digit = '0';
    else
        ++*digit;
    AR_Redraw();
}

static void greet(void)
{
    AR_Message("Hola desde un programa de ARdesk.");
}

/* Cada opción del menú: texto, atajo, función, condición */
static const AR_MenuItem file_items[] = {
    { "Saludar", 0, greet, 0 },
    AR_MENU_LINE,
    { "Salir", "ESC", AR_Quit, 0 },
    AR_MENU_END
};

static const AR_Menu menus[] = {
    { "Archivo", file_items },
    { 0, 0 }
};

static const AR_Button buttons[] = {
    { "Saludar", greet },
    { 0, 0 }
};

static const AR_Window window = {
    .title = "Ejemplo",
    .width = 320,
    .height = 140,
    .draw = draw,
    .click = click,
    .buttons = buttons,
    .menus = menus,
    .status = "Haga clic en la ventana"
};

void main(void)
{
    AR_Run(&window);
}
```

- `window` describe la ventana: su título, sus medidas y las funciones del programa.
- `AR_Run` la abre, en el centro de la pantalla, y atiende al usuario hasta que se cierra. Llama a `draw`, a `click` o a la función de la opción elegida cuando corresponde.
- ESC y el cuadro de cierre cierran la ventana sin que el programa haga nada.
- `AR_Message` pone el botón del aviso en el idioma de ARdesk.

<a id="listado-asm"></a>

### El programa en ensamblador

Este es `PROGRAMA.ASM`, sin los comentarios del principio:

```
    INCLUDE "defs.asm"          ; (BDOS, _STROUT, _TERM)
    INCLUDE "sis.inc"           ; las llamadas al sistema
    INCLUDE "arp.inc"           ; la cabecera .ARP

; La cabecera: el nombre (12 letras como mucho) y las banderas (F_SIS:
; un programa de ARdesk; F_HD: también para ARdesk HD)
    ARP_CABECERA "Ejemplo", F_SIS+F_HD

; El icono: 20 filas de 32 puntos (. transparente, # negro, o blanco,
; + gris)
    LUA ALLPASS
    icono {
    "................................",
    "................................",
    "................................",
    ".ooooooooooooooooooooooooooooo..",
    "o#############################o.",
    "o#++++++++++++++++#########++##o",
    "o#+++++++++++++++++++++++++++##o",
    "o#ooooooooooooooooooooooooooo##o",
    "o#o##o##o##o##o##o##o##o##ooo##o",
    "o#ooooooooooooooooooooooooooo##o",
    "o#oo##o##o##o##o##o##o##o##oo##o",
    "o#ooooooooooooooooooooooooooo##o",
    "o#ooo##o##o##o##o##o##o##o##o##o",
    "o#ooooooooooooooooooooooooooo##o",
    "o#ooooooo############ooo###oo##o",
    "o#ooooooooooooooooooooooooooo##o",
    "o##############################o",
    ".o#############################o",
    "..ooooooooooooooooooooooooooooo.",
    "................................",
    }
    ENDLUA

    ORG 0100h                   ; (el programa, detrás de la cabecera)

; Las piezas de una ventana (VP_*), iguales en las dos familias
GP_PIEZAS   EQU 1 + 2 + 16 + 64     ; botones, estado, moverla, menús

empieza:
    LD HL,SIS_BLOQUE            ; ¿está el sistema? "SIS" y su versión
    LD DE,firma
    LD B,3
.firma:
    LD A,(DE)
    CP (HL)
    JP NZ,sin_sistema
    INC HL
    INC DE
    DJNZ .firma
    LD A,(HL)
    CP 8                        ; (la interfaz que se necesita)
    JP C,sin_sistema
    LD A,(SIS_SEG)
    OR A
    JP Z,sin_sistema
    SIS P_ABRE                  ; la pantalla, el ratón y el teclado
    LD DE,medidas               ; ¿la clásica (512 x 212) o la HD (640 x 480)?
    CTL MEDIDAS
    LD HL,(medidas+MD_PANT_H)
    LD A,H
    OR A                        ; (más de 255 líneas: la HD)
    LD HL,ventana_clasica
    JR Z,.abre
    LD HL,ventana_hd
.abre:
    LD DE,ventana               ; la copia: la pone el sistema
    SIS V_ABRE
    JR C,acaba
    LD HL,ventana
    LD DE,menus
    SIS V_MENUS
    CALL dibuja

bucle:
    SIS EV_SIGUIENTE            ; A = el evento
    CP SE_IMAGEN                ; (una imagen sin nada: lo más frecuente)
    JR Z,bucle
    CP SE_CERRAR
    JR Z,acaba
    CP SE_MENU
    JR Z,.accion
    CP SE_BOTON
    JR Z,.accion
    CP SE_CLIC
    JR Z,.clic
    CP SE_DIBUJA
    JR Z,.dibuja
    CP SE_TAMANO
    JR Z,.dibuja
    CP SE_TECLA
    JR NZ,bucle
    LD A,C                      ; la tecla
    CP 27
    JR Z,acaba
    JR bucle
.clic:
    SIS V_EN                    ; ¿en la ventana? (HL = 0: fuera)
    LD A,H
    OR L
    JR Z,bucle
    LD A,(cifra)                ; de 0 a 9
    INC A
    CP '9'+1
    JR C,.pon
    LD A,'0'
.pon:
    LD (cifra),A
.dibuja:
    CALL dibuja
    JR bucle
.accion:                        ; HL = la acción del menú o del botón
    LD DE,bucle
    PUSH DE
    JP (HL)

ac_saluda:
    LD HL,txt_hola
    LD DE,botones_vale
    SIS D_AVISO
    RET
ac_salir:
    POP HL                      ; (la vuelta al bucle)
acaba:
    SIS SALIR                   ; a DESK o al DOS: no vuelve

dibuja:
    LD HL,ordenes
    CTL DIBUJA
    LD HL,txt_estado
    SIS V_ESTADO
    RET

sin_sistema:
    LD DE,txt_sin
    LD C,_STROUT
    CALL BDOS
    LD B,1
    LD C,_TERM
    JP BDOS

; ---- Los datos: en cualquier página ----
firma:      DB "SIS"
txt_sin:    DB "Hace falta ARdesk 2.0",13,10,"$"

; La ventana: la y y el alto, DB en la clásica y DW en la HD
ventana_clasica:
    DW 96                       ; x (de 4 en 4)
    DB 36                       ; y
    DW 320                      ; ancho
    DB 140                      ; alto
    DW txt_titulo
    DB GP_PIEZAS
    DW botones
    DW 0                        ; (lo mínimo: no cambia de tamaño)
    DB 0
    DS 13                       ; (las barras, a 0, y su número)
ventana_hd:
    DW 160                      ; x (de 8 en 8)
    DW 170
    DW 320
    DW 140
    DW txt_titulo
    DB GP_PIEZAS
    DW botones
    DW 0, 0
    DS 13
ventana:    DS 30               ; la copia (27 en la clásica, 30 en la HD)

menus:
    DB 1                        ; un menú
    DW txt_archivo, 16, opciones ; su título, su x y sus opciones
opciones:                       ; texto, atajo, acción, condición
    DW txt_saludar, 0, ac_saluda, 0
    DW 1, 0, 0, 0               ; una raya
    DW txt_salir, txt_esc, ac_salir, 0
    DW 0
botones:
    DW txt_saludar, ac_saluda
    DW 0
botones_vale:
    DW txt_vale, 0

; Lo de dentro: x e y, desde la esquina de dentro de la ventana
ordenes:
    DB DO_RECT, PC_VENTANA
    DW 0, 0, 640, 480           ; (lo que sobra, recortado)
    DB DO_MARCO, PC_MARCO
    DW 8, 6, 200, 30
    DB DO_TEXTO, CO_NEGRO, PC_VENTANA, DT_NEGRITA
    DW 16, 16
    DB "Clics: "
cifra:
    DB "0",0
    DB DO_FIN

txt_titulo:  DB "Ejemplo",0
txt_archivo: DB "Archivo",0
txt_saludar: DB "Saludar",0
txt_salir:   DB "Salir",0
txt_esc:     DB "ESC",0
txt_vale:    DB "Aceptar",0
txt_hola:    DB "Hola desde un programa de ARdesk.",0
txt_estado:  DB "Haga clic en la ventana",0
medidas:     DS MD_TAM
```

1. **Comprueba el sistema** (`empieza`): las letras `SIS` de `SIS_BLOQUE`, la versión 8 o posterior y que `SIS_SEG` no sea 0. Si falla, escribe un mensaje en el DOS y termina.
2. **Abre la pantalla** (`SIS P_ABRE`) y pide las medidas (`CTL MEDIDAS`). Si la pantalla tiene más de 255 líneas, es ARdesk HD.
3. **Abre la ventana** (`SIS V_ABRE`) y pone sus menús (`SIS V_MENUS`). La ventana se describe dos veces, porque la y y el alto ocupan un byte en ARdesk y dos en ARdesk HD.
4. **Espera los eventos** (`bucle`). En un menú o un botón salta a la acción que llega en HL. Con un clic en la ventana, cuenta uno más y dibuja.
5. **Dibuja** (`dibuja`) con una sola lista de órdenes y pone el texto de la línea de estado. El fondo mide 640 x 480 para cubrir cualquier ventana: lo que sobra se recorta.

<a id="partes"></a>

### Las mismas partes, en los dos

| Parte | En C | En ensamblador |
|---|---|---|
| El nombre y las versiones | `AR_PROGRAM` | `ARP_CABECERA` |
| La ventana | `window` | `ventana_clasica` y `ventana_hd` |
| Los menús | `file_items` y `menus` | `opciones` y `menus` |
| El botón | `buttons` | `botones` |
| Esperar al usuario | `AR_Run` | `bucle` |
| El dibujo | `draw` | `dibuja` y `ordenes` |
| El clic | `click` | `.clic` |
| El aviso | `greet` | `ac_saluda` |
| Terminar | `AR_Quit` | `ac_salir` |

<a id="propio"></a>

### Hacer un programa propio

En C:

1. Copie la carpeta `C\examples\hello` con otro nombre, a su lado.
2. En `compile.bat` (o `compile.sh`), cambie `HELLO.ARP` y `hello.c` por los nombres nuevos, y cambie igual el nombre del fichero `.c`.
3. Cambie el nombre en `AR_PROGRAM` y el icono.

En ensamblador:

1. Copie la carpeta `PLANTILLA` con otro nombre, al lado de `INCLUDE`.
2. Cambie el nombre en `ARP_CABECERA` y el icono.
3. Ensamble. `PROGRAMA.ARP` puede renombrarse.

<a id="nuevo"></a>

### Hacerlo con «Programa nuevo»

`PROGRAMA-NUEVO.html` es una página que dibuja la ventana de un programa y escribe su código, en C o en ensamblador. Se abre con un navegador de Internet, sin conexión y sin instalar nada.

1. Abra `PROGRAMA-NUEVO.html` y escriba el nombre del programa y el del fichero. Elija el lenguaje.
2. En **Ventana**, añada los controles, los menús y los botones, y arrástrelos a su sitio. **Probar** los usa como en ARdesk.
3. En **Icono**, dibuje el icono o cargue una imagen.
4. Pulse **Descargar el programa** y descomprima el ZIP en la carpeta `ARDESK-PROG`.
5. Haga doble clic en `compile.bat` o en `ENSAMBLA.BAT`, en la carpeta del programa: `C\examples\` y su nombre en C, o la de su nombre en ensamblador.

Por ejemplo, para el fichero `SOCIOS`:

| Parte | En C | En ensamblador |
|---|---|---|
| La ventana: se escribe en cada descarga | `window.h` | `VENTANA.ASM` |
| Lo que hace el programa: se crea al compilar la primera vez, y no cambia al descargar | `socios.c` | `SOCIOS.ASM` |
| Las funciones de la última descarga | `socios.new` | `SOCIOS.NEW` |
| El diseño, para abrirlo otra vez en la página | `socios.nue` | `SOCIOS.nue` |

- Las acciones de tipo **Una función, para escribirla** quedan vacías en `socios.c` o en `SOCIOS.ASM`, para completarlas.
- La casilla **Dibujo propio**, en las propiedades de la ventana, añade dos funciones a ese fichero:

| Función | En C | En ensamblador |
|---|---|---|
| Dibujar dentro de la ventana. ARdesk la llama cuando hace falta, antes de los controles | `dibujar`; las medidas, en `AR_inside.width` y `AR_inside.height` | `ac_dibujar`; las medidas, en `(dentro+4)` y `(dentro+6)` |
| Un clic fuera de los controles | `clic`; el punto, en `AR_event.x` y `AR_event.y` | `ac_clic`; el punto, en HL (x) y DE (y) |
| Para dibujar otra vez | `AR_Redraw()` | `CALL dibuja` |

- La página enseña ese hueco vacío: el dibujo lo hace el programa.
- Si después añade otra función en la página, cópiela de `socios.new` a `socios.c`, o de `SOCIOS.NEW` a `SOCIOS.ASM`.
- Los cambios hechos a mano en `window.h` o en `VENTANA.ASM` se pierden al descargar otra vez.

<a id="arp"></a>

## El programa y ARdesk

<a id="nombre"></a>

### El nombre

Es el que se ve en el grupo: 12 letras como máximo. Se escribe en `AR_PROGRAM` (C) o en `ARP_CABECERA` (ensamblador). Puede ponerse en varios idiomas, con la cabecera completa: ver [«El nombre en varios idiomas», en el manual de C](c.es.md#cabecera), y [La cabecera](assembly.es.md#cabecera), en el de ensamblador.

<a id="icono"></a>

### El icono

El icono tiene 20 filas de 32 puntos y se dibuja con letras en el propio fuente:

| Color | En C | En ensamblador |
|---|---|---|
| Transparente | `_` | `.` |
| Negro | `X` | `#` |
| Blanco | `O` | `o` |
| Gris | `G` | `+` |

En C, cada fila es un `AR_ROW`, con los puntos de 4 en 4. En ensamblador, cada fila va entre comillas, dentro de `icono {` y `}`; hay que ponerlo siempre, con sus 20 filas. ARdesk HD muestra para estos programas su icono general.

<a id="para"></a>

### Las versiones de ARdesk

El programa indica para qué versiones es. ARdesk HD solo muestra los que la llevan.

| Versión | En C | En ensamblador |
|---|---|---|
| ARdesk | `AR_CLASSIC` (siempre) | `F_SIS` (siempre) |
| También ARdesk HD | `AR_HD` | `F_HD` |

Los valores se suman: `AR_CLASSIC + AR_HD`, `F_SIS+F_HD`.

El programa comprueba además que el sistema es la versión 8 o posterior: 8 es ARdesk 2.0. En C lo hace la librería. En ensamblador, escriba el número 8, como en la plantilla, y no `SIS_INTERFAZ`: con ese nombre, el programa no se abriría en ARdesk 2.0.

<a id="ventana-pantalla"></a>

### De ventana o de pantalla entera

- **Un programa de ventana** es una ventana más sobre el escritorio. Es lo recomendado: se abre antes y, al pulsar fuera de ella, se vuelve al escritorio sin cerrarlo.
- **Un programa de pantalla entera** quita el escritorio mientras está abierto. Se indica con `AR_FULLSCREEN` (C) o `F_MODO` (ensamblador). Es para los que necesitan toda la pantalla o imágenes guardadas grandes.

<a id="minimizar"></a>

### Minimizar

Desde ARdesk 2.1, en la versión clásica, un programa se puede minimizar: queda en la barra de abajo, parado, hasta que se vuelve a él.

- **Uno de ventana** no tiene que hacer nada.
- **Uno de pantalla entera** tiene que hacer de nuevo sus imágenes guardadas al volver. En C, en la función `restore` de la ventana: ver [«Minimizar», en el manual de C](c.es.md#minimizar). En ensamblador, con `F_MINI` y el evento SE_VUELVE: ver [«Minimizar», en el manual de ensamblador](assembly.es.md#minimizar).

<a id="normas"></a>

## Las normas

<a id="lista-normas"></a>

### Normas de un programa

1. **Dibuje solo dentro de su ventana, con lo que da ARdesk.** No escriba en el VDP, la paleta, los sprites ni la memoria de vídeo, ni cambie el modo de pantalla.
2. **El dibujo se repite entero** cada vez que ARdesk lo pide, en cualquier momento, con los datos que haya.
3. **Compruebe siempre los errores.** Puede faltar memoria, sitio en el disco o red: muestre un aviso y continúe.
4. **Pregunte antes de perder cambios** (`AR_AskSave` en C, `SIS D_GUARDAR` en ensamblador).
5. **En un trabajo largo, atienda de vez en cuando al usuario**, para que pueda dejarlo con ESC (`AR_Working`; `SIS EV_MIRA`).
6. **Nunca lo haga con algo a medio grabar**, como un fichero abierto para escribir: el usuario puede minimizar el programa o pasar al escritorio, y el programa queda parado en ese punto.
7. **Al terminar**, deje los ficheros cerrados, la red cerrada y el sonido en silencio.
8. **No llame a ARdesk desde una interrupción.**
9. **Mida los textos** en lugar de contar sus letras (`AR_TextWidth`; `SIS T_ANCHO`).
10. **Ponga los textos juntos**, para poder traducirlos.

Las normas propias de cada lenguaje están en [«Normas y límites», del manual de C](c.es.md#normas), y en [«Normas», del manual de ensamblador](assembly.es.md#normas).

<a id="teclas"></a>

### Las teclas habituales

| Tecla | Qué hace |
|---|---|
| `CTRL+C` | Copiar |
| `CTRL+X` | Cortar |
| `CTRL+V` | Pegar |
| `CTRL+A` | Seleccionar todo |
| `CTRL+Z` | Deshacer |
| `CTRL+Y` | Rehacer |
| `ESC` | Cerrar o cancelar |

En los menús se escriben `^C`, `^X`...

<a id="derecho"></a>

### El botón derecho

En todo programa que copia y pega, el botón derecho abre un menú con Cortar, Copiar y Pegar (en C, `AR_EditMenu`; en ensamblador, ver [El menú del botón derecho](assembly.es.md#contextual)).

<a id="no-hay"></a>

### Lo que no ofrece ARdesk

- Arcos: se dibujan con líneas.
- Líneas en O exclusivo.
- Portapapeles de imágenes.
- Campos de contraseña.
- Figuras que se mueven sin parpadeo en una ventana. Solo las tiene ARdesk HD.

<a id="tabla"></a>

## De C a ensamblador

Cada función de C usa un servicio del sistema. Estas tablas sirven para encontrar en un manual lo que se conoce del otro. Los servicios se dan sin `SIS`; los de `CTL`, con él.

<a id="t-eventos"></a>

### Lo que hace el usuario

En C: [«La ventana y sus funciones»](c.es.md#ventanas). En ensamblador: [Los eventos](assembly.es.md#eventos).

| Qué ocurre | En C, la función de | En ensamblador, el evento |
|---|---|---|
| Hay que dibujar | `.draw` | SE_DIBUJA, SE_TAMANO |
| Un clic | `.click` | SE_CLIC |
| El botón derecho | `.right_click` | SE_CLIC2 |
| Una tecla | `.key` | SE_TECLA |
| Una opción de un menú | La de la opción | SE_MENU |
| Un botón de la ventana | La del botón | SE_BOTON |
| Una barra de desplazamiento | `.scroll` | SE_BARRA |
| El cuadro de cierre | `.close` | SE_CERRAR |
| Nada, para animar | `.frame` | SE_IMAGEN |
| Vuelve de estar minimizado | `.restore` | SE_VUELVE |

<a id="t-ventanas"></a>

### Ventanas y menús

En C: [«La ventana y sus funciones»](c.es.md#ventanas) y [«Los menús»](c.es.md#menus). En ensamblador: [Servicios de ventana](assembly.es.md#servicios-ventana) y [Menús](assembly.es.md#menus).

| Para | En C | En ensamblador |
|---|---|---|
| Abrir una ventana | `AR_Run`, `AR_OpenWindow` | V_ABRE |
| Cerrarla | `AR_CloseWindow` | V_QUITA |
| Dibujarla otra vez | `AR_Redraw`, `AR_RedrawWindow` | V_REDIBUJA |
| Esperar al usuario | `AR_Run` | EV_SIGUIENTE |
| Atenderlo sin esperar | `AR_Update`, `AR_Working` | EV_MIRA |
| Las medidas de la pantalla | `AR_screen` | CTL MEDIDAS |
| Las medidas del interior | `AR_inside` | V_DENTRO_EN |
| El título | `AR_SetTitle` | V_TITULO |
| La línea de estado | `AR_SetStatus` | V_ESTADO |
| Los botones | `AR_SetButtons` | V_BOTONES |
| Las barras de desplazamiento | `AR_SetScroll` | V_BARRAS |
| Los menús | `AR_SetMenus` | V_MENUS |
| El menú del botón derecho | `AR_ContextMenu` | M_CONTEXTUAL |
| El ratón | `AR_GetMouse` | EV_RATON |
| SHIFT, CTRL, GRAPH y CODE | `AR_GetModifiers` | EV_TECLADO |
| El ratón de espera | `AR_Wait` | ESPERA |
| Terminar | `AR_Quit`, `AR_Exit` | SALIR |

<a id="t-avisos"></a>

### Avisos y diálogos

En C: [«Avisos y diálogos»](c.es.md#avisos). En ensamblador: [Avisos y diálogos](assembly.es.md#dialogos).

| Para | En C | En ensamblador |
|---|---|---|
| Un aviso | `AR_Message`, `AR_Alert` | D_AVISO |
| Pedir un texto | `AR_AskText`, `AR_AskFileName` | D_TEXTO |
| Un diálogo con campos | `AR_ShowDialog` | D_DIALOGO |
| Elegir un fichero | `AR_ChooseFile` | D_FICHERO |
| Preguntar al guardar | `AR_AskSave`, `AR_AskReplace` | D_GUARDAR |
| Acerca de | `AR_About` | D_ACERCA |

<a id="t-controles"></a>

### Controles, listas y pestañas

En C: [«Los controles»](c.es.md#controles) y [«Listas y pestañas»](c.es.md#listas). En ensamblador: [Formularios](assembly.es.md#formularios) y [Listas y pestañas](assembly.es.md#listas).

| Para | En C | En ensamblador |
|---|---|---|
| Los controles de una ventana | `.form` | CTL FORM_DIBUJA, FORM_CLIC, FORM_TECLA |
| Dibujar uno | `AR_DrawControl` | CTL FORM_UNO |
| Darle las teclas | `AR_SetFocus` | CTL FORM_FOCO |
| Apagarlo | `AR_DisableControl` | CTL FORM_GRIS |
| Una lista | `.list`, `AR_DrawList` | CTL LISTA_DIBUJA, LISTA_CLIC, LISTA_TECLA |
| Dibujar sus filas | `AR_RefreshList` | CTL LISTA_FILAS |
| Elegir una fila | `AR_SelectRow` | CTL LISTA_VE |
| Las pestañas | `.tabs`, `AR_DrawTabs` | CTL PEST_DIBUJA, PEST_CLIC |
| Elegir una pestaña | `AR_SelectTab` | CTL PEST_ELIGE |

<a id="t-dibujar"></a>

### Dibujar

En C: [«Dibujar»](c.es.md#dibujar). En ensamblador: [Dibujar](assembly.es.md#dibujar) y [Medidas, textos y la letra fija](assembly.es.md#medidas).

| Para | En C | En ensamblador: CTL DIBUJA con |
|---|---|---|
| Un rectángulo | `AR_FillRect` | DO_RECT |
| Un marco | `AR_DrawFrame` | DO_MARCO |
| Una línea | `AR_DrawLine` | DO_RAYA |
| Una elipse | `AR_DrawEllipse`, `AR_FillEllipse` | DO_ELIPSE |
| Un texto | `AR_DrawText`, `AR_DrawTextColor` | DO_TEXTO |
| La letra de 80 columnas | `AR_DrawFixed`, `AR_DrawFixedColors` | DO_FIJA |
| Mover una zona | `AR_MoveArea` | DO_MUEVE |
| Una lista de órdenes | `AR_Draw` | La lista entera |
| Medir un texto | `AR_TextWidth` | T_ANCHO (un servicio aparte) |

<a id="t-imagenes"></a>

### Imágenes

En C: [«Las imágenes»](c.es.md#imagenes). En ensamblador: [Los trozos de VRAM](assembly.es.md#trozos).

| Para | En C | En ensamblador: CTL VRAM con |
|---|---|---|
| Crear una | `AR_NewPicture` | VR_PIDE |
| Soltarla | `AR_FreePicture` | VR_SUELTA |
| Dibujar en ella | `AR_DrawInto` | VR_DESTINO |
| Leer un fichero | `AR_LoadPicture` | VR_FICHERO |
| Las medidas de un fichero | `AR_PictureSize` | VR_MIDE |
| Escribir y leer puntos | `AR_WritePoints`, `AR_ReadPoints` | VR_ESCRIBE, VR_LEE |
| El color de un punto | `AR_GetPoint` | VR_PUNTO |
| Rellenar una zona | `AR_Paint` | VR_PINTA |
| Ponerla en la ventana | `AR_DrawPicture` | CTL DIBUJA, con DO_IMAGEN |
| Lo mismo, con el color 0 transparente | `AR_DrawFigure` | CTL DIBUJA, con DO_FIGURA |

<a id="t-ficheros"></a>

### Ficheros

En C: [«Los ficheros»](c.es.md#ficheros). En ensamblador: [Ficheros](assembly.es.md#ficheros).

| Para | En C | En ensamblador |
|---|---|---|
| Abrir | `AR_OpenFile` | F_ABRE |
| Crear | `AR_CreateFile` | F_CREA |
| Leer y escribir | `AR_ReadFile`, `AR_WriteFile` | F_LEE, F_ESCRIBE |
| Ir a una posición | `AR_SeekFile` | F_POSICION |
| Cerrar | `AR_CloseFile` | F_CIERRA |
| Borrar y cambiar el nombre | `AR_DeleteFile`, `AR_RenameFile` | F_BORRA, F_RENOMBRA |
| Buscar | `AR_FindFirst`, `AR_FindNext` | F_PRIMERO, F_SIGUIENTE |
| El error del DOS | `AR_GetDosError` | F_ERROR |
| La carpeta de ARdesk | `AR_GetFolder` | F_RUTA_ARDESK |
| Crear una carpeta; la fecha y la hora | `AR_MakeFolder`, `AR_GetTime` | Las funciones del DOS |

<a id="t-memoria"></a>

### Memoria, portapapeles y deshacer

En C: [«Portapapeles, sonido y memoria»](c.es.md#datos) y [«Deshacer y rehacer»](c.es.md#deshacer). En ensamblador: [Memoria, portapapeles y deshacer](assembly.es.md#datos).

| Para | En C | En ensamblador |
|---|---|---|
| Pedir memoria | `AR_NewBlock`, `AR_GetSegment` | MEM_PIDE |
| Devolverla | `AR_FreeBlock`, `AR_FreeSegment` | MEM_DEVUELVE |
| Copiar en ella y desde ella | `AR_WriteBlock`, `AR_ReadBlock`, `AR_WriteSegment`, `AR_ReadSegment` | MEM_COPIA |
| La que queda | `AR_SegmentsLeft` | MEM_LIBRES |
| El portapapeles | `AR_SetClipboard`, `AR_GetClipboard`, `AR_ClipboardSize` | C_PON, C_LEE, C_HAY |
| Deshacer y rehacer | `AR_KeepForUndo`, `AR_Undo`, `AR_Redo` | HISTORIA |

<a id="t-imprimir"></a>

### Imprimir

En C: [«Imprimir»](c.es.md#imprimir). En ensamblador: [Imprimir](assembly.es.md#imprimir).

| Para | En C | En ensamblador: IMP con |
|---|---|---|
| Empezar | `AR_PrintOpen` | IP_ABRE |
| Una línea | `AR_PrintLine` | IP_LINEA |
| Un dibujo | `AR_PrintPicture` | IP_GRAFICO |
| La imagen de un fichero | `AR_PrintImage` | IP_IMAGEN |
| Otra página | `AR_PrintPage` | IP_PAGINA |
| El ancho del papel | `AR_PrintWidth` | IP_ANCHO |
| Terminar | `AR_PrintClose` | IP_CIERRA |
| Abandonar | `AR_PrintCancel` | IP_CORTA |
| A PDF y al móvil | `AR_PrintToPdf`, `AR_PrintToPhone` | Los módulos `PDF.ARM` y `ENVIO.ARM` |

<a id="t-red"></a>

### La red

En C: [«La red»](c.es.md#red). En ensamblador: [La red](assembly.es.md#red).

| Para | En C | En ensamblador: `RED.ARM` con |
|---|---|---|
| Conectar | `AR_NetConnect` | CONECTA |
| Esperar una conexión | `AR_NetListen` | ESCUCHA |
| Saber si está hecha | `AR_NetStatus` | CONEXION |
| Enviar y recibir | `AR_NetSend`, `AR_NetReceive` | ENVIA, RECIBE |
| Cerrar | `AR_NetClose` | CIERRA |
| La dirección de este MSX | `AR_NetAddress` | MI_IP |

<a id="t-otros"></a>

### Otros

En C: [«El programa»](c.es.md#programa) y [«El sonido»](c.es.md#sonido). En ensamblador: [Otros servicios](assembly.es.md#otros), [Idiomas](assembly.es.md#idiomas) y [Teclado, mandos y sonido](assembly.es.md#teclado).

| Para | En C | En ensamblador |
|---|---|---|
| La versión del sistema | `AR_GetVersion` | VERSION |
| El idioma | `AR_GetLanguage` | I_IDIOMA |
| Abrir otro programa al terminar | `AR_OpenNext` | La variable `ARDESK_SIGUE` del DOS |
| El sonido | `AR_Sound`, `AR_Noise`, `AR_Silence` | El PSG, directamente |

<a id="t-hd"></a>

### Solo en ARdesk HD

En C: [«Solo en ARdesk HD»](c.es.md#solo-hd). En ensamblador: [Solo en la HD](assembly.es.md#solo-hd).

| Para | En C | En ensamblador |
|---|---|---|
| Un icono del sistema | `AR_DrawSystemIcon` | DO_ICONO |
| Otras letras | `AR_LoadFont`, `AR_DrawFont` | CTL LETRAS, DO_LETRAS |
| Muchos rectángulos | `AR_DrawBoxes` | DO_CAJAS |
| Los colores de la pantalla | `AR_SetPalette` | CTL PALETA |
| El ancho de cada letra | `AR_GetWidths` | T_ANCHOS |
| Figuras sin parpadeo | `AR_ShowSprites`, `AR_DrawSprites` | CTL VRAM, con VR_FIGURAS |

<a id="licencia"></a>

## La licencia

Los ficheros para programar, la librería de C, los ejemplos y estos manuales tienen la **licencia MIT**. Su texto está en `LICENSE-PROG.TXT`, en el paquete. Puede usarlos libremente para hacer programas para ARdesk, gratuitos o de pago. Los programas que haga son suyos.

ARdesk, en cambio, es freeware y no puede modificarse (ver LICENCIA.TXT, en la carpeta ARDESK).
