# Programación en C

[ARdesk SDK](../README.es.md) · [English](c.md)

La librería para hacer programas de ARdesk en C, con el compilador SDCC: cómo se empieza, todas las funciones y sus normas.

Para empezar desde cero, el curso [Programa para ARdesk en C](http://msxclub.es/cursos/c-ardesk), en msxclub.es.

## Capítulos

1. [Programar para ARdesk en C](#intro)
2. [El primer programa](#primero)
3. [El programa](#programa)
4. [Las ventanas](#ventanas)
5. [Los eventos](#eventos)
6. [Los menús](#menus)
7. [Los controles](#controles)
8. [Listas y pestañas](#listas)
9. [Avisos y diálogos](#avisos)
10. [Dibujar](#dibujar)
11. [Las imágenes](#imagenes)
12. [Los ficheros](#ficheros)
13. [Portapapeles, impresora y memoria](#datos)
14. [Un programa para las dos versiones](#dos-versiones)
15. [Solo en ARdesk HD](#solo-hd)
16. [Con otras librerías](#otras)
17. [Normas y límites](#normas)

<a id="intro"></a>

## Programar para ARdesk en C

Este manual describe la librería de C de ARdesk: ventanas, menús, controles, listas, avisos, dibujo, ficheros, portapapeles, impresora y memoria. Está dirigido a quien sabe programar en C; no es necesario conocer el ensamblador del Z80 ni las llamadas del sistema.

Un programa hecho con la librería es un solo fichero .ARP que vale para las dos versiones de ARdesk:

| Versión | Pantalla | Colores |
|---|---|---|
| **ARdesk** (la clásica) | MSX2, 512 x 212 puntos | 4 (16 con V9968 o V9990) |
| **ARdesk HD** | V9990, 640 x 480 puntos | 16 |

<a id="necesita"></a>

### Lo que se necesita

- **SDCC**, el compilador de C, versión 3.6.0 o posterior: [https://sdcc.sourceforge.net](https://sdcc.sourceforge.net). La librería está probada con las versiones 3.6.0 y 4.6.0. Sus programas (`sdcc`, `makebin`) deben estar en el PATH.
- **El paquete de programación de ARdesk**, `ARDESK-PROG.ZIP`. La librería está en su carpeta `C`.
- **ARdesk 2.0 o posterior**, en un MSX o en un emulador, para probar el programa.

<a id="carpeta"></a>

### La carpeta C

| Fichero o carpeta | Contenido |
|---|---|
| `include` | `ardesk.h`, con todas las funciones, y `ardesk_icon.h`, para dibujar el icono |
| `lib` | La librería ya compilada: `ardesk.lib` y `crt0.rel` |
| `src` | El fuente de la librería |
| `examples` | Los ejemplos `hello`, `tasks` y `puzzle` |
| `arcc.bat`, `arcc.sh` | Compilan un programa (Windows; Linux y Mac) |
| `buildlib.bat`, `buildlib.sh` | Compilan de nuevo la librería. Solo son necesarios si se modifica |

<a id="nombres"></a>

### Los nombres

Todos los nombres de la librería empiezan por `AR_` (los de uso interno, por `_ar_`), para que no coincidan con los del programa ni con los de otras librerías. Los nombres y los comentarios de `ardesk.h` están en inglés.

<a id="licencia"></a>

### La licencia

La librería y sus ejemplos tienen la licencia MIT (`LICENSE-PROG.TXT`). Los programas hechos con ella son de su autor, gratis o de pago.

<a id="primero"></a>

## El primer programa

<a id="compilar"></a>

### Compilar el ejemplo

En Windows, haga doble clic en `compile.bat`, dentro de `examples\hello`. En Linux y Mac, ejecute `sh compile.sh` en la misma carpeta. El resultado es `HELLO.ARP`. Si aparece un error, consulte [Si algo falla](#fallos).

Para ponerlo en el MSX:

1. Copie `HELLO.ARP` en la carpeta de un grupo de ARdesk: `APLICAC`, `UTILIDAD`, `INTERNET` o `JUEGOS`. El nombre del fichero tiene 8 letras como máximo.
2. Abra ese grupo. El programa aparece con su nombre y su icono.
3. Abra el programa con un doble clic.

![El ejemplo hello en ARdesk](img/hello.png)

*El ejemplo hello en ARdesk*

![El mismo fichero en ARdesk HD](img/hellohd.png)

*El mismo fichero en ARdesk HD*

<a id="minimo"></a>

### Un programa mínimo

```
#include "ardesk.h"

AR_PROGRAM("Mi programa", AR_CLASSIC + AR_HD);

static const AR_Window window = {
    AR_CENTER, AR_CENTER, 240, 80, "Mi programa", AR_W_MOVE
};

static void draw(void)
{
    AR_DrawText(16, 16, "Hola");
}

void main(void)
{
    AR_Event ev;

    if (!AR_OpenWindow(&window))
        return;
    draw();
    for (;;) {
        switch (AR_NextEvent(&ev)) {
        case AR_EV_DRAW:
        case AR_EV_RESIZE:
            draw();
            break;
        case AR_EV_CLOSE:
            return;
        }
    }
}
```

- `AR_PROGRAM` pone el nombre del programa y las versiones de ARdesk para las que es.
- `main` empieza con la pantalla de ARdesk ya abierta. Al volver de `main` se vuelve al escritorio.
- `AR_OpenWindow` abre la ventana. Si no puede, devuelve 0.
- `AR_NextEvent` espera a que ocurra algo y dice qué ha sido: una tecla, un clic, una opción de un menú, la petición de repetir el dibujo.

ARdesk se encarga del ratón, los menús, los bordes de las ventanas y las barras. El programa solo dibuja lo de dentro de su ventana, y debe poder repetir ese dibujo cada vez que ARdesk lo pida.

Para probarlo, guárdelo como `miprog.c` en la carpeta `C`, abra allí la línea de órdenes y compílelo con `arcc.bat MIPROG.ARP miprog.c` (Windows) o `sh arcc.sh MIPROG.ARP miprog.c` (Linux y Mac). Después, copie `MIPROG.ARP` al MSX.

<a id="nuevo"></a>

### Hacer un programa nuevo

1. Copie la carpeta `examples\hello` con otro nombre, al lado de `hello`.
2. En `compile.bat` (o `compile.sh`), cambie `HELLO.ARP` y `hello.c` por los nombres del programa nuevo.
3. Cambie el nombre en `AR_PROGRAM` (12 letras como máximo) y dibuje el icono (ver [El icono](#icono)).

Para compilar desde la línea de órdenes, en la carpeta `C`:

```
arcc.bat MIPROG.ARP uno.c dos.c
sh arcc.sh MIPROG.ARP uno.c dos.c
```

- El primer nombre es el del programa; detrás van sus ficheros `.c` y, si las hay, otras librerías (`.rel` o `.lib`).
- La variable `SDCC_FLAGS` añade opciones al compilar (por ejemplo, `-Icarpeta` o `--opt-code-size`), y `SDCC_LINK`, al enlazar.
- Junto al programa queda una carpeta, `tmp-MIPROG`, con lo que hace el compilador. El fichero `.map` indica la dirección de cada función y de cada variable.

Solo entran en el programa las funciones de la librería que se usan.

<a id="tasks"></a>

### El segundo ejemplo

`examples\tasks` es un programa completo, una lista de tareas: menús, un campo para escribir, una lista con casillas, abrir y guardar, el portapapeles y la impresora. Se compila igual que `hello`.

![El ejemplo tasks](img/tasks.png)

*El ejemplo tasks*

<a id="puzzle"></a>

### El tercer ejemplo

`examples\puzzle` es un puzle con una imagen: la del programa o la de un fichero que elige el usuario. Muestra cómo se guarda una imagen, cómo se dibujan sus partes y cómo se elige el tamaño de la ventana en cada versión.

![El ejemplo puzzle](img/puzzle.png)

*El ejemplo puzzle*

<a id="programa"></a>

## El programa

<a id="nombre"></a>

### El nombre y las versiones

`AR_PROGRAM(nombre, versiones)` se escribe una sola vez, en uno de los ficheros `.c`, fuera de las funciones. El nombre tiene 12 letras como máximo. Las versiones se suman:

| Valor | Significado |
|---|---|
| `AR_CLASSIC` | Para ARdesk. Se pone siempre |
| `AR_HD` | También para ARdesk HD |
| `AR_NETWORK` | Necesita la red |
| `AR_FULLSCREEN` | Se queda con la pantalla entera |

Sin `AR_FULLSCREEN`, el programa es una ventana más sobre el escritorio. Es lo recomendado: se abre antes y, al pulsar fuera de su ventana, se vuelve al escritorio sin cerrarlo.

<a id="icono"></a>

### El icono

El icono tiene 20 filas de 32 puntos. Se dibuja en el fuente, con los puntos de 4 en 4: `_` transparente, `X` negro, `O` blanco y `G` gris. Sin él, el programa sale con el icono general.

```
#include "ardesk_icon.h"

AR_ICON = {
    AR_ROW(____,____,____,____,____,____,____,____),
    AR_ROW(____,XXXX,XXXX,XXXX,XXXX,XXXX,X___,____),
    AR_ROW(____,XOOO,OOOO,OOOO,OOOO,OOOO,XX__,____),
    /* ... hasta 20 filas */
};
```

ARdesk HD usa para estos programas su icono general.

<a id="cabecera"></a>

### El nombre en varios idiomas

Para dar el nombre en varios idiomas, en lugar de `AR_PROGRAM` se escribe la cabecera completa:

```
const __at (0x0000) AR_Info AR_info = {
    { 'A', 'R', 'D', 'P' }, 1,
    AR_CLASSIC + AR_HD,             /* las versiones */
    0,
    0,                              /* memoria, en segmentos de 16 KB */
    128,                            /* su orden en el grupo */
    0, { 0, 0, 0, 0, 0, 0 },
    "",
    { "Tareas", "Tasks", "", "" }   /* español, inglés, gallego, euskera */
};
```

Un nombre vacío en gallego o en euskera deja el español; en los demás idiomas se usa el inglés. El orden va de 0 (el primero) a 255; 128 es lo normal.

<a id="documento"></a>

### El documento

Cuando ARdesk abre el programa con un documento, la ruta del documento está en la dirección 0080h al empezar `main`: un byte con el largo y, detrás, el texto. Se copia antes de llamar a otras funciones:

```
char path[64];              /* la ruta, o "" */

static void get_document(void)
{
    const char *p = (const char *)0x0081;
    unsigned char n = *(const unsigned char *)0x0080, i = 0;

    while (n && *p == ' ') {
        p++;
        n--;
    }
    while (n-- && i != 63)
        path[i++] = *p++;
    path[i] = 0;
}
```

Para que ARdesk abra con el programa los ficheros de un tipo, añada una línea a `ASOCIA.TXT`, un fichero de texto de la carpeta de ARdesk (si no está, créelo): la extensión y el programa, con su ruta:

```
TSK C:\TASKS\TASKS.ARP
```

<a id="memoria"></a>

### La memoria

- El programa y sus variables ocupan desde 0100h hasta BFFFh: algo menos de 48 KB. Si no cabe, al abrirlo sale un aviso y se vuelve al escritorio.
- Las variables empiezan a 0 o con el valor que se les dé, como en cualquier programa de C.
- **La pila es pequeña** (la del sistema, que también la usa). Las tablas y los textos largos se declaran `static` o fuera de las funciones, no dentro.
- No use `malloc`: reserve tablas fijas o use un bloque (ver [Datos grandes: los bloques](#bloques)).

<a id="errores"></a>

### Los errores

Las funciones que «devuelven un error» dan 0 (`AR_OK`) si todo ha ido bien, o uno de estos valores. El de la última función queda además en la variable `AR_error`.

| Valor | Nombre | Significado |
|---|---|---|
| 0 | `AR_OK` | Sin error |
| 1 | `AR_ERR_SERVICE` | Esta versión de ARdesk no lo tiene |
| 2 | `AR_ERR_MEMORY` | No queda memoria, o no cabe |
| 3 | `AR_ERR_FILE` | Otro error del disco, o el fichero no es del tipo esperado |
| 4 | `AR_ERR_NOT_FOUND` | No existe |
| 5 | `AR_ERR_DISK_FULL` | El disco está lleno |
| 6 | `AR_ERR_END` | Final del fichero |
| 7 | `AR_ERR_DISK` | Sin disco, protegido contra escritura... |
| 8 | `AR_ERR_EXISTS` | Ya existe |
| 9 | `AR_ERR_NAME` | El nombre, la ruta o la unidad no son válidos |

<a id="textos"></a>

### Los textos

Los textos terminan en 0 y usan los caracteres del MSX. Las letras con tilde se escriben con su código, en octal, detrás de una barra: `"Informaci\242n"`.

| Letra | Código | Letra | Código | Letra | Código |
|---|---|---|---|---|---|
| á | `\240` | é | `\202` | í | `\241` |
| ó | `\242` | ú | `\243` | ü | `\201` |
| ñ | `\244` | Ñ | `\245` | ç | `\207` |
| ¿ | `\250` | ¡ | `\255` | É | `\220` |

El MSX no tiene las demás mayúsculas con tilde: se escriben sin ella.

<a id="sistema"></a>

### El sistema

| Función | Qué hace |
|---|---|
| `unsigned char AR_IsHD(void)` | 1 en ARdesk HD, 0 en ARdesk |
| `unsigned char AR_GetVersion(void)` | La versión del sistema: 8, ARdesk 2.0; 9, ARdesk 2.1 |
| `unsigned char AR_GetLanguage(void)` | El idioma elegido: 0 español, 1 inglés, 2 gallego, 3 euskera, 4 alemán, 5 neerlandés, 6 catalán, 7 francés, 8 portugués |
| `void AR_Exit(void)` | Vuelve a ARdesk desde cualquier sitio del programa. No regresa |

La variable `AR_screen` contiene las medidas de la pantalla:

| Campo | Contenido |
|---|---|
| `width`, `height` | Ancho y alto de la pantalla |
| `menu_height` | Alto de la barra de menús |
| `control_height` | Alto de un control |
| `row_height` | Alto de una fila de una lista |
| `scroll_width` | Ancho de la barra de una lista |
| `tab_height` | Alto de las pestañas |
| `char_width`, `char_height` | Medidas de una letra |
| `colors` | Colores de la pantalla: 4 o 16 |
| `fixed_width`, `fixed_height` | Medidas de la letra de 80 columnas |

<a id="ventanas"></a>

## Las ventanas

<a id="describir"></a>

### Describir una ventana

```
#define ID_NEW   1
#define ID_QUIT  2

static const AR_Button buttons[] = {
    { "Nuevo", ID_NEW },
    { "Salir", ID_QUIT },
    { 0, 0 }                        /* el final */
};

static const AR_Window window = {
    AR_CENTER, AR_CENTER,           /* x, y */
    320, 130,                       /* ancho y alto, con los bordes */
    "Mi ventana",
    AR_W_BUTTONS + AR_W_STATUS + AR_W_MOVE,
    buttons
};
```

| Campo | Contenido |
|---|---|
| `x`, `y` | La esquina, en puntos de la pantalla. `AR_CENTER`: en el centro. La x, múltiplo de 8 |
| `width`, `height` | El ancho y el alto de la ventana entera. El ancho, múltiplo de 8 |
| `title` | El título; 0, sin él |
| `parts` | Las piezas, sumadas (la tabla siguiente) |
| `buttons` | Los botones; 0, sin ellos |
| `min_width`, `min_height` | Lo mínimo, si se puede cambiar de tamaño |
| `v_total`, `v_view`, `v_pos` | La barra vertical: el total, lo que se ve y la posición |
| `h_total`, `h_view`, `h_pos` | La barra horizontal, igual |

Los campos del final que no se usan se pueden omitir.

| Pieza | Significado |
|---|---|
| `AR_W_BUTTONS` | Una fila de botones bajo el título |
| `AR_W_STATUS` | Una línea de estado, abajo |
| `AR_W_VSCROLL`, `AR_W_HSCROLL` | Las barras de desplazamiento |
| `AR_W_MOVE` | Se puede mover |
| `AR_W_RESIZE` | Se puede cambiar de tamaño |
| `AR_W_MENUS` | Una barra de menús |
| `AR_W_NO_FRAME` | Sin marco |

> **Nota:** El título, los botones y los demás textos se quedan en la memoria del programa: no se pueden borrar ni reutilizar mientras la ventana está abierta. Para cambiarlos, `AR_SetTitle` y `AR_SetButtons`.

<a id="fun-ventanas"></a>

### Las funciones

| Función | Qué hace |
|---|---|
| `unsigned char AR_OpenWindow(const AR_Window *window)` | Abre la ventana y devuelve su número, de 1 a 8. 0: no se ha podido (`AR_error`) |
| `unsigned char AR_CloseWindow(unsigned char window)` | La cierra. Devuelve un error |
| `unsigned char AR_RedrawWindow(unsigned char window)` | Pide que se dibuje otra vez: llega `AR_EV_DRAW`. 0: toda la pantalla |
| `unsigned char AR_SetTitle(unsigned char window, const char *title)` | Cambia el título |
| `unsigned char AR_SetButtons(unsigned char window, const AR_Button *buttons)` | Cambia los botones. 0: ninguno |
| `unsigned char AR_SetStatus(const char *text)` | Escribe la línea de estado de la ventana de arriba. 0: vacía. El texto no se copia: tiene que ser `static` o de fuera de las funciones |
| `unsigned char AR_SetScroll(unsigned char window, const AR_Scroll *scroll)` | Cambia las barras de desplazamiento |
| `unsigned char AR_GetInside(AR_Rect *rect)` | Lo de dentro de la ventana de arriba: `x` e `y`, en la pantalla, y `width` y `height`, lo que hay para dibujar |

Las ventanas del programa se cierran solas al terminar.

<a id="barras"></a>

### Las barras de desplazamiento

El programa dice cuánto hay en total, cuánto se ve y en qué posición está, en la unidad que prefiera (filas, por ejemplo). Cuando el usuario mueve la barra llega `AR_EV_SCROLL` con la posición nueva en `value`, y el programa dibuja desde ahí.

```
    static AR_Scroll scroll;

    scroll.v_total = rows;          /* las filas que hay */
    scroll.v_view = 10;             /* las que caben */
    scroll.v_pos = first;           /* la primera que se ve */
    AR_SetScroll(win, &scroll);
```

<a id="eventos"></a>

## Los eventos

`AR_NextEvent` espera al evento siguiente, lo deja en un `AR_Event` y devuelve su tipo. `AR_PollEvent` hace lo mismo sin esperar: si no hay nada, da `AR_EV_NONE`.

| Evento | Cuándo | Lo que trae |
|---|---|---|
| `AR_EV_NONE` | No ha pasado nada (`AR_PollEvent`), o lo ha usado ya un control |  |
| `AR_EV_KEY` | Una tecla | `code` |
| `AR_EV_CLICK` | El botón izquierdo del ratón | `x`, `y`, `screen_x`, `screen_y`, `window` |
| `AR_EV_RIGHT_CLICK` | El botón derecho | Lo mismo |
| `AR_EV_FRAME` | Ha pasado una imagen de la pantalla (1/50 o 1/60 de segundo) sin nada más: para animar |  |
| `AR_EV_MENU` | Una opción de un menú | `value`, su número |
| `AR_EV_MENU_NONE` | Un menú cerrado sin elegir |  |
| `AR_EV_BUTTON` | Un botón de la ventana | `value`, su número |
| `AR_EV_CLOSE` | El cuadro de cierre | `window` |
| `AR_EV_SCROLL` | Una barra de desplazamiento | `code`: 0 vertical, 1 horizontal; `value`: la posición |
| `AR_EV_RESIZE` | La ventana, movida o con otro tamaño | `window` |
| `AR_EV_DRAW` | Hay que dibujar lo de dentro, que está en blanco | `window` |
| `AR_EV_STATUS` | Reservado: no se usa |  |

- Con `AR_EV_DRAW` y `AR_EV_RESIZE` **se dibuja todo lo de dentro**, también la línea de estado. ARdesk recorta a lo que haga falta.
- `x` e `y` se cuentan desde la esquina de dentro de la ventana, como al dibujar; `screen_x` y `screen_y`, desde la de la pantalla.
- `AR_EV_CLOSE` no cierra nada: el programa decide, y puede preguntar antes si hay cambios sin guardar.

<a id="teclas"></a>

### Las teclas

`code` es la letra, o uno de estos valores:

| Nombre | Tecla | Nombre | Tecla |
|---|---|---|---|
| `AR_KEY_ENTER` | RETURN | `AR_KEY_ESC` | ESC |
| `AR_KEY_TAB` | TAB | `AR_KEY_BS` | BS |
| `AR_KEY_DEL` | DEL | `AR_KEY_HOME` | HOME |
| `AR_KEY_UP` | Cursor arriba | `AR_KEY_DOWN` | Cursor abajo |
| `AR_KEY_LEFT` | Cursor izquierda | `AR_KEY_RIGHT` | Cursor derecha |

- CTRL y una letra se comprueba con `AR_CTRL`: `case AR_CTRL('S'):`.
- Sin ratón, los cursores con CTRL mueven el puntero, y SELECT es el clic. Los cursores solos llegan al programa.
- Las teclas F1 a F10 escriben su texto, letra a letra: no llegan como una tecla.

<a id="raton"></a>

### El ratón y las teclas pulsadas

| Función | Qué hace |
|---|---|
| `unsigned char AR_NextEvent(AR_Event *event)` | Espera al evento siguiente y devuelve su tipo |
| `unsigned char AR_PollEvent(AR_Event *event)` | Igual, sin esperar |
| `unsigned char AR_GetMouse(AR_Mouse *mouse)` | El ratón en este momento: `buttons` (1 izquierdo, 2 derecho, sumados) y `x`, `y`, desde lo de dentro de la ventana. Devuelve los botones |
| `unsigned char AR_GetModifiers(void)` | Lo que se mantiene pulsado, sumado: 1 SHIFT, 2 CTRL, 4 GRAPH, 16 CODE |

Para seguir el ratón mientras se mantiene pulsado:

```
    AR_Mouse m;

    while (AR_GetMouse(&m) & 1) {
        AR_FillRect(AR_BLACK, m.x, m.y, 2, 2);
        AR_PollEvent(&ev);
    }
```

Lo que llega mientras tanto a `ev` no vuelve a llegar: si es `AR_EV_DRAW` o `AR_EV_RESIZE`, el programa tiene que dibujar la ventana al acabar.

<a id="largos"></a>

### Trabajos largos

En un trabajo largo, ponga el ratón de espera con `AR_Wait(1)` y mire de vez en cuando `AR_PollEvent`, para poder interrumpirlo con ESC. Si mientras tanto había que dibujar la ventana, se pide otra vez al acabar:

```
    unsigned char draw = 0;

    AR_Wait(1);
    for (i = 0; i != 1000; i++) {
        work(i);
        AR_PollEvent(&ev);
        if (ev.type == AR_EV_DRAW || ev.type == AR_EV_RESIZE)
            draw = 1;
        if (ev.type == AR_EV_KEY && ev.code == AR_KEY_ESC)
            break;
    }
    AR_Wait(0);
    if (draw)
        AR_RedrawWindow(win);       /* llegará AR_EV_DRAW */
```

<a id="menus"></a>

## Los menús

La ventana necesita la pieza `AR_W_MENUS`. Solo una ventana a la vez puede tener menús.

```
static const AR_MenuItem file_items[] = {
    { "Abrir...", "^O", ID_OPEN, 0 },
    { "Guardar", "^S", ID_SAVE, AR_SWITCH(0) },
    AR_MENU_LINE,
    { "Salir", 0, ID_QUIT, 0 },
    AR_MENU_END
};
static const AR_Menu menus[] = {
    { "Archivo", file_items },
    { 0, 0 }
};
```

```
    AR_SetMenus(win, menus);
```

- Cada opción tiene su texto, el atajo que se ve a la derecha, un número y un interruptor.
- El atajo es solo un texto: la tecla llega como `AR_EV_KEY` y la atiende el programa.
- Al elegir una opción llega `AR_EV_MENU`, con su número en `value`. El número no puede ser 0xFFFE.
- `AR_MENU_LINE` es una raya y `AR_MENU_END`, el final.
- Como máximo, 8 menús de 14 opciones.

<a id="interruptores"></a>

### Opciones apagadas y marcadas

Hay 16 interruptores, de 0 a 15. Una opción con `AR_SWITCH(n)` sigue el estado del interruptor n; con un 0 se puede elegir siempre. Al empezar, todos están en `AR_ON`.

| Estado | La opción |
|---|---|
| `AR_OFF` | En gris: no se puede elegir |
| `AR_ON` | Normal |
| `AR_CHECKED` | Con una marca delante |

```
    AR_SetSwitch(0, AR_OFF);        /* Guardar, en gris */
```

<a id="menu-lista"></a>

### Una parte que cambia

Una lista de opciones que cambia mientras el programa funciona, como los últimos documentos:

```
static AR_MENU_ENTRIES(recent, 4) = { 0 };      /* 4 como máximo */

static const AR_MenuItem recent_items[] = {
    AR_MENU_LIST(recent, ID_RECENT),
    AR_MENU_END
};
```

```
    recent.entry[0].text = name;
    recent.entry[0].state = AR_ON;
    recent.entry[0].number = 0;
    recent.count = 1;
```

Al elegir una, `value` es el número de la lista (`ID_RECENT`) y `code`, el de la opción (`number`).

<a id="fun-menus"></a>

### Las funciones

| Función | Qué hace |
|---|---|
| `unsigned char AR_SetMenus(unsigned char window, const AR_Menu *menus)` | Pone los menús en la ventana. 0: los quita |
| `unsigned char AR_ContextMenu(const AR_MenuItem *items)` | Abre un menú junto al puntero: para `AR_EV_RIGHT_CLICK`. Lo elegido llega como `AR_EV_MENU` |
| `void AR_SetSwitch(unsigned char n, unsigned char state)` | Cambia un interruptor |

En los programas que copian y pegan, el menú del botón derecho tiene Cortar, Copiar, Pegar, una raya y Seleccionar todo, con `^X`, `^C`, `^V` y `^A`.

<a id="controles"></a>

## Los controles

Un formulario es un grupo de controles, hasta 16, en la ventana de arriba: textos, botones, casillas, campos.

![Controles, una lista, pestañas y dos elipses](img/controls.png)

*Controles, una lista, pestañas y dos elipses*

```
static char user[21];
static AR_Field user_field = { user, 20 };      /* 20 letras y el 0 */
static unsigned char bold;

#define C_USER  1
#define C_BOLD  2
#define C_OK    3

static AR_FORM(form, 4) = { 4, C_USER, {
    AR_CTL_LABEL(8, 8, "Nombre"),
    AR_CTL_FIELD(72, 8, 160, &user_field),
    AR_CTL_CHECK(72, 28, "Negrita", &bold),
    AR_CTL_BUTTON(72, 48, 0, "Aceptar", AR_DEFAULT)
} };

static void draw_form(void)                     /* también con AR_EV_DRAW */
{
    AR_FillRect(AR_C_WINDOW, 0, 0, 640, 480);
    AR_DrawForm(&form);
}
```

El 4 es el número de controles, y `C_USER`, el que recibe las teclas al empezar (`AR_NONE`, ninguno). Los controles se numeran desde 0. En el bucle, cada evento se pasa primero al formulario:

```
    AR_NextEvent(&ev);
    switch (AR_FormEvent(&form, &ev)) {
    case C_OK:
        AR_Message(user);
        break;
    }
    switch (ev.type) {              /* los demás eventos */
    case AR_EV_DRAW:
        draw_form();
        break;
    }
```

`AR_FormEvent` devuelve el número del control que se ha pulsado o ha cambiado, o `AR_NONE`. Si el evento era para el formulario, su tipo pasa a ser `AR_EV_NONE`.

<a id="tipos"></a>

### Los tipos

| Control | Qué es |
|---|---|
| `AR_CTL_LABEL(x, y, texto)` | Un texto |
| `AR_CTL_BUTTON(x, y, ancho, texto, def)` | Un botón. Ancho 0: el de su texto. `def`: `AR_DEFAULT`, el que se pulsa con RETURN; 0, los demás |
| `AR_CTL_CHECK(x, y, texto, &valor)` | Una casilla: el valor es 0 o 1 |
| `AR_CTL_RADIO(x, y, texto, &valor, n)` | Una opción de un grupo: las que comparten el valor. Esta es la número n |
| `AR_CTL_FIELD(x, y, ancho, &campo)` | Un campo para escribir (un `AR_Field`) |
| `AR_CTL_CHOICE(x, y, ancho, textos, &valor, n)` | Una lista que se despliega. `textos`: una tabla de n textos, 16 como máximo |
| `AR_CTL_SEGMENTS(x, y, ancho, "Uno\0Dos\0Tres", &valor, n)` | n botones en fila, uno de ellos elegido. El ancho es el de cada uno, 255 como máximo |

- Los valores son variables `unsigned char` del programa: la librería las cambia, y el programa las lee.
- La x va de 4 en 4. Cada control mide `AR_screen.control_height` de alto.
- En `AR_CTL_SEGMENTS`, si un texto empieza por una cifra se cierran las comillas antes: `"1\0" "2\0" "3"`.
- En ARdesk HD los controles son para una ventana gris: antes de dibujarlos se rellena con `AR_C_WINDOW`, como en el ejemplo. En ARdesk ese color es el blanco.

<a id="campos"></a>

### Los campos

Un `AR_Field` tiene el texto, las letras que caben (63 como máximo; el texto ocupa una más, para el 0) y, si se quiere, un filtro: con `AR_DigitsOnly` solo se pueden escribir cifras.

```
static char age[4];
static AR_Field age_field = { age, 3, { 0 }, AR_DigitsOnly };
```

El campo recibe las letras, BS, DEL y los cursores izquierda y derecha. CTRL con una letra, ESC y los cursores arriba y abajo quedan para el programa. El texto se puede cambiar en cualquier momento, sin pasar de las letras que caben; después se llama a `AR_DrawControl`.

<a id="fun-controles"></a>

### Las funciones

| Función | Qué hace |
|---|---|
| `unsigned char AR_DrawForm(void *form)` | Dibuja el formulario entero |
| `unsigned char AR_FormEvent(void *form, AR_Event *event)` | Atiende un evento. Devuelve el control usado, o `AR_NONE` |
| `unsigned char AR_DrawControl(void *form, unsigned char n)` | Dibuja un control: después de cambiar su valor |
| `unsigned char AR_SetFocus(void *form, unsigned char n)` | El control que recibe las teclas, o `AR_NONE` |
| `unsigned char AR_DisableControl(void *form, unsigned char n, unsigned char off)` | 1: lo apaga; 0: lo enciende |

La posición de un control se cambia en `form.control[n].x`, `.y` y `.width`, antes de dibujarlo. Un control con `AR_F_HIDDEN` en `.flags` no se ve; con `AR_F_DISABLED` está apagado.

<a id="listas"></a>

## Listas y pestañas

<a id="lista"></a>

### Una lista con columnas

La lista no guarda los datos: pide el texto de cada celda a una función del programa cuando lo necesita.

```
static const char *cell(unsigned int row, unsigned char column) AR_API
{
    return column ? sizes[row] : names[row];
}

static const AR_Column columns[] = {
    { 4, 100, 0, "Nombre" },                    /* x, ancho */
    { 112, 48, AR_RIGHT, "Largo" },             /* a la derecha */
    AR_COLUMNS_END
};

static AR_List list = {
    8, 8, 200, 80,                              /* x, y, ancho, alto */
    25,                                         /* cuántas filas hay */
    0,                                          /* la primera que se ve */
    AR_NO_ROW,                                  /* la elegida: ninguna */
    columns, cell, AR_L_TITLES
};
```

```
    AR_NextEvent(&ev);
    switch (AR_ListEvent(&list, &ev)) {
    case AR_LIST_DOUBLE:
        AR_Message(names[ev.value]);
        break;
    }
```

- `AR_L_TITLES`: con los títulos de las columnas, 8 como máximo.
- `AR_L_CHECKS`: con una casilla en cada fila. La lista lleva entonces otra función, detrás de las opciones, que da el estado de la casilla y lo cambia cuando `toggle` es 1:

```
static unsigned char check(unsigned int row, unsigned char toggle) AR_API
{
    if (toggle)
        marks[row] ^= 1;
    return marks[row];
}
```

> **Nota:** Las funciones que llama la lista llevan `AR_API` y no pueden llamar a la librería. `AR_List` y `AR_Tabs` no pueden ser `const`: el sistema escribe en ellas.

`AR_ListEvent` devuelve lo que ha ocurrido. La fila está en `event.value`:

| Valor | Qué ha ocurrido |
|---|---|
| `AR_LIST_NONE` | Nada |
| `AR_LIST_ROW` | Hay otra fila elegida |
| `AR_LIST_DOUBLE` | Un doble clic en una fila |
| `AR_LIST_TITLE` | Un clic en un título: la columna está en `event.code` |
| `AR_LIST_CHECK` | Ha cambiado una casilla |

Pásele todos los eventos, también `AR_EV_FRAME`: con él se mueve la lista mientras se mantiene pulsada su barra. Si hay además un formulario, `AR_FormEvent` va antes.

| Función | Qué hace |
|---|---|
| `unsigned char AR_DrawList(AR_List *list)` | Dibuja la lista entera |
| `unsigned char AR_RefreshList(AR_List *list)` | Solo las filas: después de cambiar `rows` o lo que dicen. Si ahora hay menos, `first` y `selected` pasan a filas que existen |
| `unsigned char AR_SelectRow(AR_List *list, unsigned int row)` | Elige una fila (o `AR_NO_ROW`) y la deja a la vista |
| `unsigned char AR_ListEvent(AR_List *list, AR_Event *event)` | Atiende un evento |

<a id="pestanas"></a>

### Las pestañas

```
static const char * const tab_names[] = { "General", "Color", "Red" };
static AR_Tabs tabs = { 0, 0, 312, 3, 0, tab_names };   /* 3; la 0, elegida */
```

```
    if (AR_TabsEvent(&tabs, &ev) == AR_TAB_SELECT)
        draw();                     /* tabs.selected, ya la nueva */
```

Las pestañas, 16 como máximo, miden `AR_screen.tab_height` de alto. Con `AR_TABS_CLOSE` en `flags` tienen un cuadro de cierre; con `AR_TABS_DISABLED` están apagadas. `marked` tiene un bit por pestaña, para ponerle una marca.

| Función | Qué hace |
|---|---|
| `unsigned char AR_DrawTabs(AR_Tabs *tabs)` | Dibuja las pestañas |
| `unsigned char AR_SelectTab(AR_Tabs *tabs, unsigned char tab)` | Elige una |
| `unsigned char AR_TabsEvent(AR_Tabs *tabs, AR_Event *event)` | Atiende un evento: `AR_TAB_NONE`, nada; `AR_TAB_SELECT`, hay otra elegida; `AR_TAB_CLOSE`, el cuadro de cierre de `event.value` |

<a id="avisos"></a>

## Avisos y diálogos

Estas funciones esperan la respuesta del usuario y vuelven con ella.

```
static const char * const yes_no[] = { "S\241", "No", 0 };
```

```
    if (AR_Alert("\250Borrar la partida?", yes_no) == 0)
        AR_Message("Borrada.");
```

| Función | Qué hace |
|---|---|
| `unsigned char AR_Alert(const char *text, const char * const buttons[])` | Un aviso de 160 letras como máximo, con 1 a 3 botones de 20 letras como máximo: una lista de textos acabada en 0. Devuelve el botón, desde 0; con ESC, el último. `AR_FAILED`: no se ha podido mostrar |
| `unsigned char AR_Message(const char *text)` | Un aviso con el botón de aceptar, en el idioma del usuario |
| `unsigned char AR_AskText(const char *question, char *text, unsigned char max)` | Pide una línea de texto. `text` tiene lo que se propone; caben `max` letras (60 como máximo) y un 0. Devuelve 1, aceptado, o 0 |
| `unsigned char AR_AskFileName(const char *question, char *name)` | Pide un nombre de fichero: 13 bytes |
| `unsigned char AR_AskReplace(const char *name)` | «Ya existe»: 1, reemplazarlo; 0, no |
| `unsigned char AR_AskSave(const char *name)` | «Hay cambios sin guardar»: `AR_SAVE`, guardar; `AR_DISCARD`, no guardar; `AR_CANCEL`, seguir en el programa |
| `unsigned char AR_ShowDialog(void *dialog)` | Un diálogo con varios campos. Devuelve el botón, o `AR_FAILED` |
| `unsigned char AR_About(const char *name)` | La ventana «Acerca de» de ARdesk, con el nombre del programa |
| `void AR_Wait(unsigned char on)` | El ratón de espera: 1, lo pone; 0, lo quita. Se quita solo con el siguiente `AR_NextEvent` |

`AR_AskReplace` y `AR_AskSave` salen ya en el idioma del usuario.

<a id="dialogo"></a>

### Un diálogo con campos

De 1 a 6 campos y de 1 a 3 botones:

![Un diálogo](img/dialog.png)

*Un diálogo*

```
static char player[11] = "Ana";
static unsigned char level, sound = 1;
static const char * const levels[] = { "F\240cil", "Dif\241cil" };
static const char * const ok_cancel[] = { "Aceptar", "Cancelar", 0 };

static AR_DIALOG(dialog, 3) = { "Partida nueva", ok_cancel, 3, {
    AR_DLG_TEXT("Nombre", player, 10),
    AR_DLG_OPTION("Nivel", &level, levels, 2),
    AR_DLG_CHECK("Sonido", &sound)
} };
```

```
    if (AR_ShowDialog(&dialog) == 0)
        new_game();
```

| Campo | Qué es |
|---|---|
| `AR_DLG_TEXT(etiqueta, texto, max)` | Una línea de texto, de 60 letras como máximo |
| `AR_DLG_FILE_NAME(etiqueta, nombre)` | Un nombre de fichero: 13 bytes |
| `AR_DLG_OPTION(etiqueta, &valor, textos, n)` | Una opción de n |
| `AR_DLG_CHECK(etiqueta, &valor)` | Una casilla |

Con el último botón (o ESC) no se cambia ningún valor, si hay más de un botón.

<a id="dibujar"></a>

## Dibujar

Se dibuja en la ventana de arriba o, después de `AR_EV_DRAW`, en la que lo ha pedido. La x y la y empiezan en la esquina superior izquierda de lo de dentro. Lo que se sale se recorta.

| Función | Qué hace |
|---|---|
| `unsigned char AR_FillRect(unsigned char color, int x, int y, int width, int height)` | Un rectángulo relleno |
| `unsigned char AR_DrawFrame(unsigned char color, int x, int y, int width, int height)` | Solo el borde |
| `unsigned char AR_DrawLine(unsigned char color, int x1, int y1, int x2, int y2)` | Una línea |
| `unsigned char AR_DrawEllipse(unsigned char color, int x, int y, int rx, int ry)` | Una elipse: el centro, el radio de lado y el de alto, de 0 a 1023 |
| `unsigned char AR_FillEllipse(unsigned char color, int x, int y, int rx, int ry)` | Una elipse rellena |
| `AR_DrawPoint(color, x, y)` | Un punto |
| `unsigned char AR_DrawText(int x, int y, const char *text)` | Un texto en negro sobre el fondo de la ventana. 120 letras como máximo; el carácter 10 pasa a otra línea. Si empieza a la izquierda de la ventana (x negativa), no se dibuja |
| `unsigned char AR_DrawTextColor(int x, int y, const char *text, unsigned char ink, unsigned char paper, unsigned char style)` | Un texto con su tinta, su fondo y su estilo (0, o `AR_BOLD`) |
| `unsigned int AR_TextWidth(const char *text)` | Lo que mide de ancho un texto, de 160 letras como máximo |
| `unsigned char AR_DrawFixed(int x, int y, const char *text, unsigned char count, unsigned char ink, unsigned char paper, unsigned char style)` | La letra de 80 columnas del MSX, toda del mismo ancho: `count` letras, 80 como máximo. Estilo: 0, o `AR_UNDERLINE` (subrayada) |
| `unsigned char AR_DrawFixedColors(int x, int y, const char *text, const unsigned char *colors, unsigned char count)` | Lo mismo, con un color por letra: `colors` lleva un byte por letra, `AR_INK_PAPER(tinta, fondo)`, con la tinta de 0 a 15 y el fondo de 0 a 7 (no valen los del interfaz, como `AR_C_FRAME`), y `+ AR_LETTER_UNDERLINE` si va subrayada. `count`, hasta 255 |
| `unsigned char AR_MoveArea(int x, int y, int width, int height, int to_x, int to_y)` | Copia una zona de la ventana a otro sitio de ella, por ejemplo para desplazar lo dibujado |
| `unsigned char AR_Draw(const unsigned char *orders)` | Una lista de órdenes: ver [Varias órdenes a la vez](#ordenes) |

- En ARdesk, la x de un texto va de 4 en 4; con `AR_DrawFixed`, de 2 en 2.
- Con `AR_DrawFixed` vale cualquier código, del 0 al 255. Cada letra mide `AR_screen.fixed_width` por `AR_screen.fixed_height` puntos. En ARdesk HD no se dibujan las letras que no caben enteras de alto.
- En ARdesk, los puntos son el doble de altos que de anchos: un círculo tiene `rx` igual al doble de `ry`. En ARdesk HD, los dos iguales.

<a id="colores"></a>

### Los colores

| Color | Color | Color | Color |
|---|---|---|---|
| `AR_LIGHT_GRAY` | `AR_BLACK` | `AR_WHITE` | `AR_DARK_GRAY` |
| `AR_YELLOW` | `AR_ORANGE` | `AR_RED` | `AR_MAGENTA` |
| `AR_PURPLE` | `AR_BLUE` | `AR_CYAN` | `AR_GREEN` |
| `AR_DARK_GREEN` | `AR_BROWN` | `AR_TAN` | `AR_MID_GRAY` |

En una pantalla de 4 colores, ARdesk cambia cada uno por el más parecido.

Los colores del interfaz siguen a los que tenga elegidos el usuario. Conviene usarlos para lo que no sea un dibujo:

| Color | Para |
|---|---|
| `AR_C_WINDOW` | El fondo de una ventana |
| `AR_C_FRAME` | Los marcos |
| `AR_C_BUTTON` | Un botón |
| `AR_C_SELECTED`, `AR_C_SELECTED_TEXT` | Lo elegido y sus letras |
| `AR_C_DISABLED` | Lo que no se puede usar |
| `AR_C_ACCENT` | Lo que tiene el foco |
| `AR_C_LINK` | Un enlace |
| `AR_C_WARNING` | Una advertencia |
| `AR_C_HEADER` | Una cabecera |

<a id="ordenes"></a>

### Varias órdenes a la vez

Para un dibujo con muchas partes, `AR_Draw` recibe todas en una lista y es mucho más rápido que llamar a una función por cada una:

```
static const unsigned char orders[] = {
    AR_DO_RECT(AR_C_WINDOW, 0, 0, 640, 480),
    AR_DO_FRAME(AR_C_FRAME, 8, 6, 200, 30),
    AR_DO_LINE(AR_BLACK, 8, 44, 208, 44),
    AR_DO_TEXT(AR_BLACK, AR_C_WINDOW, 0, 16, 14), 'H', 'o', 'l', 'a', 0,
    AR_DO_END
};
```

Detrás de `AR_DO_TEXT` van las letras, una a una, y un 0. Son 120 como máximo: con más, `AR_Draw` se para ahí y devuelve un error. Para poner en una lista un número de 16 bits se usa `AR_WORD`.

También hay órdenes para mover una zona (`AR_DO_MOVE`) y para las imágenes del capítulo siguiente (`AR_DO_PICTURE` y `AR_DO_FIGURE`), con los mismos datos que sus funciones. El número de una imagen no se sabe hasta que se pide: la lista se declara sin `const` y se pone en el segundo byte de la orden.

<a id="imagenes"></a>

## Las imágenes

Una imagen se guarda en la memoria de vídeo sin que se vea. Se dibuja en ella, o se carga de un fichero, y después se copia entera o por partes a la ventana.

<a id="nueva-imagen"></a>

### Crear una imagen

```
static unsigned char picture;
```

```
    picture = AR_NewPicture(160, 64);
    if (picture == AR_FAILED) {
        AR_Message("No hay memoria para la imagen.");
        return;
    }
    AR_DrawInto(picture);                       /* desde aquí, en ella */
    AR_FillRect(AR_CYAN, 0, 0, 160, 64);
    AR_FillEllipse(AR_YELLOW, 80, 32, 40, 20);
    AR_DrawInto(AR_THE_WINDOW);                 /* y otra vez en la ventana */
```

Una imagen nueva contiene cualquier cosa: hay que dibujarla entera antes de usarla. Mientras se dibuja en ella, la x y la y empiezan en su esquina.

Con `AR_EV_DRAW` se copia a la ventana:

```
    AR_DrawPicture(picture, 0, 0, 8, 8, 160, 64);
```

| Función | Qué hace |
|---|---|
| `unsigned char AR_NewPicture(unsigned int width, unsigned int height)` | Pide una imagen. Devuelve su número, o `AR_FAILED` si no hay sitio |
| `unsigned char AR_FreePicture(unsigned char picture)` | La suelta. Al terminar el programa se sueltan solas |
| `unsigned char AR_DrawInto(unsigned char picture)` | Desde ahora, todo lo que dibuja, dibuja en esa imagen. `AR_THE_WINDOW`: otra vez en la ventana |
| `unsigned char AR_DrawPicture(unsigned char picture, int from_x, int from_y, int x, int y, int width, int height)` | Copia una parte de la imagen, desde `from_x`, `from_y`, a la posición `x`, `y` |
| `unsigned char AR_DrawFigure(unsigned char picture, int from_x, int from_y, int x, int y, int width, int height)` | Igual, sin los puntos de color `AR_LIGHT_GRAY`: se ve lo que hay detrás |

<a id="sitio-imagenes"></a>

### Cuánto cabe

|  | ARdesk | ARdesk HD |
|---|---|---|
| Imágenes | 8 | 8 |
| La mayor | 512 x 80 | 1022 x 362 |
| Entre todas | 80 líneas; cada imagen ocupa líneas enteras, de 16 en 16 | Lo que dejen libre las ventanas abiertas |

- Con `AR_FULLSCREEN`, en ARdesk hay 208 líneas más, y la imagen mayor es de 512 x 208.
- En ARdesk HD, pida las imágenes grandes antes de abrir la ventana.
- Compruebe siempre si `AR_NewPicture` devuelve `AR_FAILED`.

<a id="imagen-fichero"></a>

### Una imagen de un fichero

```
    if (AR_PictureSize(image_path, &width, &height) || AR_LoadPicture(picture, image_path))
        AR_Message("No se puede usar esa imagen.");
```

| Función | Qué hace |
|---|---|
| `unsigned char AR_LoadPicture(unsigned char picture, const char *path)` | Carga el fichero en la imagen, ajustado a su tamaño. Devuelve un error; `AR_ERR_FILE`: no es una imagen |
| `unsigned char AR_PictureSize(const char *path, unsigned int *width, unsigned int *height)` | Las medidas de la imagen de un fichero, para no deformarla. Devuelve un error |

Se pueden cargar las imágenes del MSX2 y del MSX2+ (.SC5 a .SC8, .SCA, .SCC...) y los .BMP sin comprimir de 1, 4, 8 o 24 bits. Se pasan a los colores de la pantalla: en ARdesk con 4 colores, a blanco y negro.

Cargar una imagen grande tarda varios segundos: ponga antes `AR_Wait(1)`.

<a id="figuras"></a>

### Figuras que se mueven

El color `AR_LIGHT_GRAY` de una figura es transparente. Para moverla se repone el fondo donde estaba y se dibuja donde va, por ejemplo con cada `AR_EV_FRAME`:

```
    AR_DrawPicture(picture, bx, 24, 8 + bx, 32, 24, 16);    /* el fondo, donde estaba */
    bx += 4;
    AR_DrawFigure(ball, 0, 0, 8 + bx, 32, 24, 16);          /* la figura, donde va */
```

Si parpadea, componga la escena en otra imagen con `AR_DrawInto` y cópiela a la ventana de una vez.

<a id="puntos"></a>

### Los puntos

| Función | Qué hace |
|---|---|
| `unsigned char AR_GetPoint(unsigned char picture, unsigned int x, unsigned int y)` | El color de un punto, o `AR_FAILED` fuera de la imagen. En una pantalla de 4 colores, de 0 a 3 |
| `unsigned char AR_Paint(unsigned char picture, unsigned int x, unsigned int y, unsigned char color, unsigned char border)` | Rellena desde un punto hasta el color del borde. Con `AR_SAME`, todo lo que tenga el color de ese punto. Los colores, de 0 a 15 |
| `unsigned char AR_WritePoints(unsigned char picture, unsigned int line, const void *points)` | Escribe una línea entera de la imagen |
| `unsigned char AR_ReadPoints(unsigned char picture, unsigned int line, void *points)` | Lee una línea entera |

- Estas funciones trabajan con una imagen, no con la ventana.
- Una línea lleva dos puntos en cada byte: el de la izquierda, en los 4 bits altos. Ocupa la mitad del ancho de la imagen; en ARdesk, el ancho se redondea a un múltiplo de 4.
- `AR_Paint` devuelve `AR_ERR_MEMORY` si el dibujo es demasiado complicado; en ese caso queda a medias.

<a id="ficheros"></a>

## Los ficheros

Las rutas son las de MSX-DOS 2 y se dan siempre enteras: `"A:\\CARPETA\\NOMBRE.EXT"` (en C, la barra se escribe dos veces). Una ruta ocupa 64 bytes como máximo.

<a id="entero"></a>

### Un fichero entero

```
static char text[4001];
```

```
    size = AR_LoadFile(file_path, text, 4001);
    if (AR_error)
        AR_Message("No se ha podido leer.");
    if (size > 4000) {
        size = 0;
        AR_Message("El fichero es demasiado largo.");
    }
    text[size] = 0;
```

Caben 4000 letras y un 0. Al pedir un byte más de los que caben se sabe si el fichero es más largo.

```
    if (AR_SaveFile(file_path, text, size))
        AR_Message("No se ha podido guardar.");
```

| Función | Qué hace |
|---|---|
| `unsigned int AR_LoadFile(const char *path, void *buffer, unsigned int max)` | Lee hasta `max` bytes y devuelve los leídos. 0: vacío, o un error (`AR_error`) |
| `unsigned char AR_SaveFile(const char *path, const void *buffer, unsigned int size)` | Crea el fichero, o lo reemplaza. Devuelve un error |

- Si un fichero no se ha podido leer entero, no lo guarde con el mismo nombre: se perdería lo que falta.
- Si `AR_SaveFile` devuelve un error, el fichero puede haber quedado a medias: avise al usuario para que lo guarde en otro sitio.

<a id="partes"></a>

### Por partes

| Función | Qué hace |
|---|---|
| `unsigned char AR_OpenFile(const char *path, unsigned char mode)` | Abre un fichero: `AR_READ`, solo para leer; `AR_READ_WRITE`, también para escribir. Devuelve su número, o `AR_FAILED` |
| `unsigned char AR_CreateFile(const char *path)` | Crea un fichero; si existe, lo vacía. Devuelve su número, o `AR_FAILED` |
| `unsigned char AR_CloseFile(unsigned char file)` | Lo cierra. Devuelve un error |
| `unsigned int AR_ReadFile(unsigned char file, void *buffer, unsigned int size)` | Lee, y devuelve los bytes leídos; 0 con un error. Al final del fichero, `AR_error` es `AR_ERR_END` |
| `unsigned int AR_WriteFile(unsigned char file, const void *buffer, unsigned int size)` | Escribe, y devuelve los bytes escritos |
| `long AR_SeekFile(unsigned char file, long offset, unsigned char from)` | Cambia la posición, desde el principio (`AR_FROM_START`), desde la actual (`AR_FROM_HERE`) o desde el final (`AR_FROM_END`). Devuelve la nueva, o -1 |

El tamaño de un fichero es `AR_SeekFile(f, 0, AR_FROM_END)`.

<a id="elegir"></a>

### Elegir un fichero

`AR_ChooseFile` abre la ventana de ARdesk para elegir un fichero. Devuelve 1, o 0 si se cancela.

`unsigned char AR_ChooseFile(unsigned char mode, const char *title, char *path, char *name, const char *types)`

```
static char doc_path[64];                       /* "": por donde esté */
static char doc_name[13] = "NOTAS.TXT";
```

```
    if (AR_ChooseFile(AR_TO_OPEN, "Abrir un texto", doc_path, doc_name, "TXTDOC")) {
        size = AR_LoadFile(doc_path, text, 4000);
        if (AR_error)
            AR_Message("No se ha podido leer.");
    }

    if (AR_ChooseFile(AR_TO_SAVE, "Guardar el texto", doc_path, doc_name, 0))
        if (!AR_FileExists(doc_path) || AR_AskReplace(doc_name))
            if (AR_SaveFile(doc_path, text, size))
                AR_Message("No se ha podido guardar.");
```

- `title` tiene 40 letras como máximo.

- `path` tiene 64 bytes: al llamar, por dónde se empieza; al volver, la ruta entera del fichero elegido.
- `name` tiene 13 bytes: al guardar, el nombre que se propone; al volver, el elegido.
- `types` son extensiones de 3 letras seguidas (`"TXTDOC"`): el usuario puede ver solo esas. 16 como máximo. 0: sin esa lista.

<a id="otras-ficheros"></a>

### Otras operaciones

| Función | Qué hace |
|---|---|
| `unsigned char AR_FileExists(const char *path)` | 1 si existe. 0: no existe, o no se ha podido mirar (`AR_error`) |
| `unsigned char AR_DeleteFile(const char *path)` | Lo borra. Devuelve un error |
| `unsigned char AR_RenameFile(const char *path, const char *name)` | Le cambia el nombre: `name`, sin la carpeta |
| `unsigned char AR_FindFirst(const char *pattern, unsigned char attributes, AR_FileInfo *info)` | Busca el primer fichero de una carpeta |
| `unsigned char AR_FindNext(AR_FileInfo *info)` | El siguiente. `AR_ERR_NOT_FOUND`: no hay más |
| `unsigned char AR_GetFolder(char *path)` | La carpeta de ARdesk, con la barra final: 64 bytes |
| `unsigned char AR_GetDosError(void)` | El número de MSX-DOS 2 del último error |

```
    for (e = AR_FindFirst("A:\\*.TXT", 0, &info); !e; e = AR_FindNext(&info))
        add_name(info.name, info.size);
```

`attributes` indica qué más se busca, además de los ficheros normales: `AR_A_FOLDER` (carpetas), `AR_A_HIDDEN` (ocultos), `AR_A_SYSTEM` (del sistema). En `info` están `name`, `size`, `attributes` (también con `AR_A_READ_ONLY`, solo de lectura), `date` y `time`. La fecha se lee con `AR_DAY(date)`, `AR_MONTH(date)` y `AR_YEAR(date)`, y la hora, con `AR_HOUR(time)` y `AR_MINUTE(time)`.

<a id="datos"></a>

## Portapapeles, impresora y memoria

<a id="portapapeles"></a>

### El portapapeles

Guarda un texto, y es el mismo para todos los programas.

| Función | Qué hace |
|---|---|
| `unsigned int AR_ClipboardSize(void)` | Las letras que tiene; 0, vacío |
| `unsigned char AR_SetClipboard(const char *text, unsigned int size)` | Copia un texto: 16381 letras como máximo |
| `unsigned int AR_GetClipboard(char *text, unsigned int max)` | Lo pega en `text`: hasta `max` letras y un 0. Devuelve las letras |

<a id="impresora"></a>

### La impresora

Se escribe línea a línea, y ARdesk imprime mientras el usuario sigue trabajando, con la impresora que tenga elegida.

```
    if (!AR_PrintOpen("Lista")) {
        AR_PrintLine("La compra", AR_PRINT_BOLD + AR_PRINT_CENTER);
        AR_PrintLine("Pan", 0);
        AR_PrintClose();
    }
    if (AR_error)
        AR_Message("No se ha podido imprimir.");
```

| Función | Qué hace |
|---|---|
| `unsigned char AR_PrintOpen(const char *name)` | Empieza un trabajo. El nombre es el que se ve en la cola; 0, sin él |
| `unsigned char AR_PrintLine(const char *text, unsigned char format)` | Una línea: 200 letras como máximo |
| `unsigned char AR_PrintPage(void)` | Pasa a otra hoja |
| `unsigned char AR_PrintClose(void)` | Termina, y empieza a imprimirse |
| `unsigned char AR_PrintCancel(void)` | Lo anula: no se imprime nada |

El formato de una línea es 0 o la suma de `AR_PRINT_BOLD` (negrita), `AR_PRINT_ITALIC` (cursiva), `AR_PRINT_UNDERLINE` (subrayada) y una colocación: `AR_PRINT_CENTER` (centrada), `AR_PRINT_RIGHT` (a la derecha) o `AR_PRINT_JUSTIFY` (justificada).

<a id="bloques"></a>

### Datos grandes: los bloques

Los datos que no caben en el programa se guardan en un bloque, del tamaño que se necesite. La librería lo reparte por la memoria que da ARdesk, y el programa lo usa como si fuera seguido.

```
typedef struct {
    char name[20];
    unsigned int age;
} Person;

static Person person;
static AR_BLOCK(people, 100);                   /* 100 KB */
```

```
    if (AR_NewBlock(&people)) {
        AR_Message("No hay memoria.");
        return;
    }
    AR_ClearBlock(&people);                     /* todo a 0 */

    AR_WriteRecord(&people, 350, &person, sizeof(person));
    AR_ReadRecord(&people, 350, &person, sizeof(person));
```

| Función | Qué hace |
|---|---|
| `AR_BLOCK(nombre, kilobytes)` | Declara un bloque, fuera de las funciones. 4080 KB como máximo |
| `unsigned char AR_NewBlock(void *block)` | Pide su memoria. `AR_ERR_MEMORY`: no hay bastante, y no se queda nada |
| `unsigned char AR_FreeBlock(void *block)` | La devuelve. Al terminar el programa se devuelve sola |
| `unsigned char AR_ClearBlock(void *block)` | Pone todo a 0 |
| `unsigned char AR_ReadRecord(void *block, unsigned int n, void *record, unsigned int size)` | Lee la ficha `n`, contando desde 0. Todas tienen el mismo tamaño |
| `unsigned char AR_WriteRecord(void *block, unsigned int n, const void *record, unsigned int size)` | La escribe |
| `unsigned char AR_ReadBlock(void *block, unsigned long position, void *buffer, unsigned int size)` | Lee `size` bytes desde una posición |
| `unsigned char AR_WriteBlock(void *block, unsigned long position, const void *buffer, unsigned int size)` | Los escribe |

- La memoria se pide de 16 en 16 KB: un bloque de 100 KB ocupa 112.
- Un bloque nuevo contiene cualquier cosa: use `AR_ClearBlock` si hace falta.
- Fuera del bloque, las funciones devuelven `AR_ERR_MEMORY` y no copian nada.

Un bloque se guarda en un fichero, y se carga de él, con una sola función:

```
static unsigned long bytes;
```

```
    if (AR_SaveBlock(people_path, &people, 1000 * (unsigned long)sizeof(person)))
        AR_Message("No se ha podido guardar.");
```

```
    bytes = AR_LoadBlock(people_path, &people);
    if (AR_error)
        AR_Message("No se ha podido leer.");
```

| Función | Qué hace |
|---|---|
| `unsigned long AR_LoadBlock(const char *path, void *block)` | Lee un fichero, hasta lo que quepa, y devuelve los bytes leídos. 0: vacío, o un error (`AR_error`) |
| `unsigned char AR_SaveBlock(const char *path, void *block, unsigned long size)` | Guarda los primeros `size` bytes. Devuelve un error |

<a id="segmentos"></a>

### Los segmentos

Los bloques están hechos de segmentos de 16 KB, que también se pueden usar sueltos. Se copian a una tabla del programa para usarlos.

```
    segment = AR_GetSegment();
    if (segment) {
        AR_WriteSegment(segment, 0, table, 1000);   /* guardar */
        AR_ReadSegment(segment, 0, table, 1000);    /* recuperar */
    }
```

| Función | Qué hace |
|---|---|
| `unsigned int AR_GetSegment(void)` | Pide un segmento. 0: no queda ninguno |
| `unsigned char AR_FreeSegment(unsigned int segment)` | Lo devuelve |
| `unsigned char AR_SegmentsLeft(void)` | Cuántos quedan |
| `unsigned char AR_ReadSegment(unsigned int segment, unsigned int offset, void *buffer, unsigned int size)` | Copia del segmento al programa |
| `unsigned char AR_WriteSegment(unsigned int segment, unsigned int offset, const void *buffer, unsigned int size)` | Copia del programa al segmento |

`offset` va de 0 a 16383, y `offset + size` no puede pasar de 16384. Los segmentos se devuelven solos al terminar el programa.

<a id="dos-versiones"></a>

## Un programa para las dos versiones

|  | ARdesk | ARdesk HD |
|---|---|---|
| Pantalla | 512 x 212, puntos el doble de altos que de anchos | 640 x 480, puntos casi cuadrados |
| Colores | 4 (16 con V9968 o V9990) | 16 |
| Letra | 8 x 8 puntos | 15 puntos de alto; cada letra tiene su ancho |
| Fondo de la ventana (`AR_C_WINDOW`) | Blanco | Gris |

Para que el mismo programa quede bien en las dos:

1. Ponga `AR_CLASSIC + AR_HD` en `AR_PROGRAM`.
2. Haga la ventana de 512 x 212 como máximo, o elija el tamaño con `AR_IsHD()` antes de abrirla.
3. Coloque los controles y las listas con las medidas de `AR_screen` y de `AR_GetInside`, no con números fijos.
4. Mida los textos con `AR_TextWidth`.
5. Rellene el fondo con `AR_C_WINDOW` antes de dibujar.
6. Use los colores del interfaz, salvo en los dibujos.
7. Elija el tamaño de las imágenes con `AR_IsHD()`: en ARdesk caben menos (ver [Cuánto cabe](#sitio-imagenes)).
8. Lo del capítulo [Solo en ARdesk HD](#solo-hd), solo si `AR_IsHD()` es 1.

```
    AR_Rect r;

    AR_GetInside(&r);
    AR_FillRect(AR_C_WINDOW, 0, 0, r.width, r.height);
    form.control[C_OK].y = r.height - AR_screen.control_height - 8;
    list.height = form.control[C_OK].y - 16;
```

<a id="solo-hd"></a>

## Solo en ARdesk HD

Las funciones de este capítulo usan lo que solo tiene ARdesk HD. En ARdesk no hacen nada y dan el error `AR_ERR_SERVICE`: lo devuelven, o está en `AR_error` con las que devuelven otra cosa (`AR_DragBox`, `AR_FontWidth`). El mismo programa funciona en los dos si antes de usarlas mira `AR_IsHD()` y, cuando es 0, hace el trabajo con las funciones de los demás capítulos.

<a id="hd-figuras"></a>

### Figuras sin parpadeo

ARdesk HD mueve hasta 16 figuras sobre un fondo con una sola llamada. El fondo es una imagen (ver [Crear una imagen](#nueva-imagen)); los dibujos de las figuras están en otra, y hace falta una tercera, de 64 x 64 por lo menos, para trabajar.

```
static AR_SPRITES(ships, 2);
```

```
    field = AR_NewPicture(200, 100);            /* el fondo */
    drawings = AR_NewPicture(64, 32);           /* los dibujos */
    ships.work = AR_NewPicture(64, 64);
    if (field == AR_FAILED || drawings == AR_FAILED || ships.work == AR_FAILED)
        return;
    AR_DrawInto(field);
    AR_FillRect(AR_BLUE, 0, 0, 200, 100);
    AR_DrawInto(drawings);
    AR_FillRect(AR_LIGHT_GRAY, 0, 0, 64, 32);   /* transparente */
    AR_FillEllipse(AR_RED, 8, 8, 7, 7);
    AR_FillEllipse(AR_YELLOW, 40, 8, 7, 7);
    AR_DrawInto(AR_THE_WINDOW);

    ships.x = 8;                                /* el fondo, en la ventana */
    ships.y = 8;
    for (i = 0; i < 2; i++) {                   /* las dos, en el fondo */
        ships.sprite[i].picture = drawings;
        ships.sprite[i].width = 16;
        ships.sprite[i].height = 16;
        ships.sprite[i].x = 10 + 90 * i;
        ships.sprite[i].y = 40;
    }
    ships.sprite[1].from_x = 32;                /* el otro dibujo */
```

Con `AR_EV_DRAW` se dibujan el fondo y las figuras:

```
    AR_DrawPicture(field, 0, 0, ships.x, ships.y, 200, 100);
    AR_ShowSprites(field, &ships);
```

Y para moverlas, por ejemplo con `AR_EV_FRAME`, se cambian sus posiciones y se llama una vez:

```
    ships.sprite[0].x += 2;
    ships.sprite[1].y--;
    AR_DrawSprites(field, &ships);
```

| Función | Qué hace |
|---|---|
| `unsigned char AR_ShowSprites(unsigned char background, void *sprites)` | Dibuja todas las figuras: la primera vez, y cada vez que se dibuja el fondo otra vez |
| `unsigned char AR_DrawSprites(unsigned char background, void *sprites)` | Dibuja las que han cambiado, después de cambiar su sitio o su dibujo |

De cada figura (`AR_Sprite`) el programa pone:

| Campo | Qué es |
|---|---|
| `picture` | La imagen donde está su dibujo. Con `+ AR_SPRITE_SAME`, el dibujo es el mismo que en la llamada anterior, y si tampoco se mueve no se vuelve a dibujar: más rápido |
| `width`, `height` | Sus medidas, de 1 a 32 |
| `from_x`, `from_y` | Dónde está su dibujo en la imagen |
| `x`, `y` | Dónde va, desde la esquina del fondo. Con `AR_SPRITE_OFF` en `x`, no se ve |

`old_x` y `old_y` son de la librería. Además:

- La primera de la tabla es la que queda más abajo. El color `AR_LIGHT_GRAY` es transparente.
- `AR_SPRITES(nombre, 16)` es lo máximo. `count` dice cuántas se usan.
- Después de cambiar posiciones, llame a `AR_DrawSprites` antes de pedir otro evento.
- Para quitar figuras, póngalas en `AR_SPRITE_OFF` y llame a `AR_DrawSprites`; después se puede bajar `count`. Haga lo mismo antes de cambiar `width` o `height` por otros menores.
- Lo que tenga que quedarse en el fondo (un disparo, una ficha comida) se pinta en su imagen con `AR_DrawInto`. Para que se vea en el momento, dibújelo también en la ventana, o repita lo de `AR_EV_DRAW`.
- La ventana no puede llevar `AR_W_RESIZE`.
- Devuelven `AR_ERR_NOT_FOUND` si falta la imagen del fondo o la de trabajo, o esta es pequeña.

<a id="hd-colores"></a>

### Los colores

La ventana de arriba puede cambiar los 16 colores (de `AR_LIGHT_GRAY` a `AR_MID_GRAY`). De cada uno se dan el rojo, el verde y el azul, de 0 a 31:

```
static unsigned char palette[48] = {
    24, 24, 24,  0, 0, 0,  31, 31, 31,  10, 10, 10,     /* gris claro, negro, blanco, gris oscuro */
    31, 31, 0,  31, 12, 0,  27, 0, 0,  31, 0, 16,
    10, 0, 20,  0, 0, 27,  0, 20, 31,  4, 23, 2,
    0, 12, 2,  11, 5, 0,  18, 14, 7,  16, 16, 16
};
```

```
    palette[9 * 3 + 2] = 15;                    /* AR_BLUE, más oscuro */
    AR_SetPalette(palette);
```

| Función | Qué hace |
|---|---|
| `unsigned char AR_SetPalette(const unsigned char *colors)` | Los colores de la ventana de arriba, que tiene que estar ya abierta: 48 bytes. 0: los de ARdesk |

Los colores cambian en toda la pantalla mientras la ventana está arriba, también en el escritorio y en el interfaz. Al pasar a otra ventana o al cerrarla vuelven los de ARdesk. Deje bien visibles `AR_BLACK`, `AR_WHITE` y los grises: con ellos se dibujan las ventanas.

<a id="hd-letras"></a>

### Más letras

```
static AR_Font title_font, small_font;
```

Las letras se cargan al empezar, antes de abrir la ventana:

```
    if (AR_LoadFont(&title_font, AR_FONT_TITLE) || AR_LoadFont(&small_font, AR_FONT_CONDENSED))
        AR_Message("No hay sitio para las letras.");
```

Y después se escribe con ellas:

```
    AR_FillRect(AR_WHITE, 0, 0, 300, 60);
    AR_DrawFont(&title_font, 8, 4, "Puntos", AR_RED, 0);
    AR_DrawFont(&small_font, 8, 36, "Los diez mejores", AR_BLACK, 0);
```

| Función | Qué hace |
|---|---|
| `unsigned char AR_LoadFont(AR_Font *font, unsigned char which)` | Prepara una letra de ARdesk. Devuelve un error |
| `unsigned char AR_LoadFontFile(AR_Font *font, const char *path, unsigned char set)` | Una de las letras de un fichero .LHD: `set`, de 0 a 7. `AR_ERR_DISK`: no es un fichero de letras, o no tiene esa |
| `unsigned char AR_DrawFont(const AR_Font *font, int x, int y, const char *text, unsigned char ink, unsigned char style)` | Escribe con ella. Estilo: 0, `AR_BOLD` (negrita), `AR_ITALIC` (cursiva) o los dos sumados |
| `unsigned int AR_FontWidth(const AR_Font *font, const char *text, unsigned char style)` | Lo que mide un texto |
| `unsigned char AR_GetWidths(unsigned char *widths)` | Lo que mide cada una de las 256 letras de `AR_DrawText`: 256 bytes. `AR_TextWidth` suma 1 a cada una |

Las letras de ARdesk:

| Letra | Cuál es |
|---|---|
| `AR_FONT_TEXT` | La de AREDIT; cada letra tiene su ancho |
| `AR_FONT_PICA` | 6 puntos cada letra |
| `AR_FONT_ELITE` | 5 puntos |
| `AR_FONT_CONDENSED` | 4 puntos |
| `AR_FONT_WIDE` | Sumada a una de las anteriores, el doble de ancha |
| `AR_FONT_TITLE` | Grande, de 28 puntos de alto |

- Un `AR_Font` ocupa 164 bytes: declárelo fuera de las funciones, o `static`.
- `font.height` es el sitio que necesita de alto: 18 puntos, o 32 en la de títulos (la letra mide 28).
- `AR_DrawFont` no pinta el fondo: rellénelo antes con `AR_FillRect`. No parte el texto en líneas.
- Una letra que no cabe entera no se dibuja. Deje 5 puntos libres a la derecha del texto (8 con los títulos en cursiva), también en una imagen: sin ellos falta la última letra.
- Valen los códigos del 32 al 191. Los demás no se dibujan ni ocupan sitio.
- Un programa puede tener 8 letras cargadas; `AR_FONT_TITLE` cuenta como 2, y cargar otra vez la misma no cuenta. Se sueltan solas al terminar.
- Las letras, las imágenes y las ventanas abiertas comparten la memoria de vídeo. Cargue primero las letras y luego las imágenes, y compruebe el error de `AR_LoadFont`: `AR_ERR_MEMORY` si no hay sitio.
- Con una letra que no se ha cargado, `AR_DrawFont` no dibuja nada y devuelve `AR_ERR_SERVICE`.

En `AR_DrawTextColor` hay además un estilo, `AR_EACH_8`, que se puede sumar a `AR_BOLD`: la letra de las ventanas, cada una en 8 puntos, para que las columnas queden alineadas. Es una sola línea y no pinta el fondo. En ARdesk el estilo no hace falta: su letra ya es así.

<a id="hd-lhd"></a>

#### Un fichero de letras

Un fichero .LHD lleva de 1 a 8 letras distintas:

| Bytes | Qué es |
|---|---|
| 0 a 3 | `DLHD` |
| 4 | 1 |
| 5 | Cuántas letras distintas lleva |
| 6 a 15 | 0 |
| 16... | 8 bytes por cada una: 18; 1 o 2 (bytes por fila); 5 o 6 (5 si es 1 byte por fila); 32; cuántos dibujos tiene, un múltiplo de 4, 160 como máximo; 0; y, en dos bytes, dónde empiezan en el fichero |

Los dibujos van seguidos, desde el código 32. Cada uno ocupa 32 bytes (64 con 2 bytes por fila): sus 18 filas de arriba abajo, con el punto de la izquierda en el bit más alto, y el resto a 0. La librería mide cada dibujo y deja un punto de separación. Para dejar otra, cambie `font.widths[código - 32]` después de cargarla.

Si carga dos ficheros, póngales nombres bien distintos: ARdesk HD puede confundir dos nombres con las mismas letras en otro orden (`LETRA12.LHD` y `LETRA21.LHD`).

<a id="hd-dibujo"></a>

### Iconos, y muchos rectángulos

```
static const AR_Box bars[] = {
    { AR_BLUE, 10, 60, 12, 40 },                /* color, x, y, ancho, alto */
    { AR_RED, 26, 70, 12, 30 },
    { AR_GREEN, 42, 50, 12, 50 }
};
static const unsigned char hd_orders[] = {
    AR_DO_ICON(AR_ICON_PRINTER, 0, 8, 110),
    AR_DO_BOXES(2, 60, 110, 40, 20),
    AR_DO_RECT(AR_YELLOW, 60, 110, 16, 20),
    AR_DO_RECT(AR_ORANGE, 84, 110, 16, 20),
    AR_DO_LINE(AR_BLACK + AR_DOUBLE, 8, 150, 100, 150),
    AR_DO_END
};
```

```
    AR_DrawSystemIcon(AR_ICON_FOLDER, 8, 8, 0);
    AR_DrawBoxes(10, 50, 44, 50, bars, 3);
    AR_Draw(hd_orders);
```

| Función | Qué hace |
|---|---|
| `unsigned char AR_DrawSystemIcon(unsigned char icon, int x, int y, unsigned char selected)` | Un icono de ARdesk, de 32 x 32. `selected`: 1, como cuando está elegido |
| `unsigned char AR_DrawBoxes(int x, int y, int width, int height, const AR_Box *boxes, unsigned int count)` | Muchos rectángulos rellenos: más rápido que uno a uno. Los cuatro primeros datos son la zona donde están todos |

- En las listas de `AR_Draw`: `AR_DO_ICON` y `AR_DO_BOXES`. Detrás de `AR_DO_BOXES` van los `AR_DO_RECT`, tantos como se ha dicho, 255 como máximo.
- `AR_DOUBLE`, sumado al color en `AR_DrawLine` o `AR_DO_LINE`, hace la raya de 2 puntos de alto. Si no cabe entera, sale de 1.

Los iconos: `AR_ICON_PROGRAM`, `AR_ICON_FOLDER`, `AR_ICON_TEXT`, `AR_ICON_HARD_DISK`, `AR_ICON_TRASH`, `AR_ICON_FLOPPY`, `AR_ICON_RAM_DISK`, `AR_ICON_BATCH`, `AR_ICON_PICTURE`, `AR_ICON_ARD`, `AR_ICON_DOCUMENT`, `AR_ICON_ROM`, `AR_ICON_BASIC`, `AR_ICON_DISK_IMAGE`, `AR_ICON_AREDIT`, `AR_ICON_PRINTER`, `AR_ICON_SHEET`, `AR_ICON_ARCALC`, `AR_ICON_APPLICATIONS`, `AR_ICON_INTERNET`, `AR_ICON_GAMES`, `AR_ICON_ARPAINT`, `AR_ICON_ARTERM`, `AR_ICON_MINES`, `AR_ICON_PACMAN`, `AR_ICON_INVADERS`, `AR_ICON_ARIRC`, `AR_ICON_MAIL`, `AR_ICON_FLEET`, `AR_ICON_WEB` y `AR_ICON_UTILITIES`.

<a id="hd-arrastrar"></a>

### Arrastrar algo

Con el botón del ratón pulsado, un contorno sigue al puntero hasta que se suelta:

```
static AR_Rect piece = { 20, 20, 32, 32 };      /* x, y, ancho, alto */
```

```
    if (ev.type == AR_EV_CLICK && ev.x >= piece.x && ev.x < piece.x + piece.width
        && ev.y >= piece.y && ev.y < piece.y + piece.height && AR_DragBox(&piece, 1)) {
        AR_FillRect(AR_C_WINDOW, 0, 0, 300, 200);
        AR_FillRect(AR_RED, piece.x, piece.y, piece.width, piece.height);
    }
```

| Función | Qué hace |
|---|---|
| `unsigned char AR_DragBox(AR_Rect *rect, unsigned char button)` | Se llama al recibir el clic. `button`: 1, el izquierdo; 2, el derecho. Devuelve 1 si se ha movido, y `x` e `y` son ya los nuevos; 0, si solo ha sido un clic |

- El rectángulo mide 127 x 255 como máximo. Con uno mayor devuelve 0 y pone `AR_ERR_SERVICE` en `AR_error`.
- El contorno se puede llevar a cualquier sitio de la pantalla: compruebe si ha quedado dentro de la ventana.

<a id="hd-pantalla"></a>

### La pantalla entera

Un programa puede quedarse un rato con la pantalla entera y dibujar en la V9990 por sus puertos, con sus propias rutinas o con las de otra librería. Después vuelven las ventanas.

```
    if (AR_TakeScreen() == AR_OK) {
        my_picture();                           /* pone el modo, dibuja y espera */
        AR_ReturnScreen();
    }
```

| Función | Qué hace |
|---|---|
| `unsigned char AR_TakeScreen(void)` | Quita el puntero y apaga la imagen: la V9990 es del programa. `AR_ERR_MEMORY`: no queda un segmento libre |
| `unsigned char AR_ReturnScreen(void)` | La pantalla de ARdesk otra vez, con sus ventanas |

- El programa pone todos los registros que necesite, también los colores y el del borde (R#15, que queda en 1), y enciende la imagen (R#8). Al empezar, la pantalla tiene el modo de ARdesk HD: B6, 640 x 480 y 16 colores, con 512 bytes por línea.
- Escriba solo en lo que se ve en ese modo: las líneas 0 a 479, de 512 bytes cada una, y en ellas los 320 primeros bytes. En lo demás están las letras, los iconos y las imágenes de las ventanas. Un modo que use otra parte de la memoria de vídeo las estropea.
- Entre las dos llamadas no use las funciones que dibujan, abren avisos o esperan eventos. El teclado se lee con las de la BIOS o con las de otra librería.
- Después de `AR_ReturnScreen` la ventana puede recibir `AR_EV_DRAW`, como siempre.

<a id="otras"></a>

## Con otras librerías

<a id="sdcc"></a>

### La librería de SDCC

Las funciones de C que trabajan con textos y con números (`string.h`, `stdlib.h`, `sprintf`) se pueden usar. Las que escriben en la pantalla o leen el teclado (`printf`, `getchar`) no: el texto se prepara con `sprintf` y se dibuja con `AR_DrawText`.

<a id="msxgl"></a>

### MSXgl y Fusion-C

La librería se puede usar en el mismo programa que MSXgl o Fusion-C. Sus nombres no coinciden y no contiene código de ellas. Sus ficheros `.rel` o `.lib` se ponen detrás de los `.c` al compilar.

| Librería | SDCC | Cómo |
|---|---|---|
| MSXgl 1.5.0 | 4.6.0 | Se compilan los módulos que se usen (`TARGET_DOS2`, `MSX_2`) y se añaden sus `.rel` |
| Fusion-C 1.2 | 3.6.0 | Se añade `fusion.lib` |

- El arranque es el de ARdesk, no el de la otra librería. Si se usa su reserva de memoria, el programa define la variable que ponía su arranque: `u16 g_HeapStartAddress;` en MSXgl o `unsigned char *heap_top;` en Fusion-C, apuntando a una tabla del programa.
- **Se pueden usar** los textos, los números, las cuentas, el azar, los ficheros, el reloj, el teclado y el sonido (PSG).
- **No se pueden usar** las funciones que dibujan, cambian el modo de pantalla, los colores o los sprites, ni las que se instalan en la interrupción: trabajan con la pantalla entera, sin saber de ventanas. En su lugar, use las de [Dibujar](#dibujar) y las de [Las imágenes](#imagenes).
- Con Fusion-C 1.2, llame una vez a `GetOSVersion()` antes de abrir un fichero con sus funciones. No use `CharToUpper`, `CharToLower`, `GetKeyMatrix` ni `GetSound`.

<a id="normas"></a>

## Normas y límites

<a id="lista-normas"></a>

### Normas de un programa

1. **Solo dentro de la ventana y con las funciones de la librería.** No escriba en el VDP, la paleta, los sprites ni la memoria de vídeo, ni cambie el modo de pantalla.
2. **Repetir el dibujo** con `AR_EV_DRAW` y `AR_EV_RESIZE`, en cualquier momento.
3. **Comprobar los errores.** Puede faltar memoria o sitio en el disco: se indica con un aviso y se continúa.
4. Preguntar antes de perder cambios: `AR_AskSave`.
5. No llamar a la librería desde una interrupción, ni desde las funciones que llama una lista.
6. Cerrar los ficheros y dejar el sonido en silencio antes de terminar.
7. Las teclas habituales: `^C` copiar, `^X` cortar, `^V` pegar, `^A` seleccionar todo, `^Z` deshacer.

<a id="limites"></a>

### Límites

|  | Como máximo |
|---|---|
| El programa con sus variables | Algo menos de 48 KB (0100h a BFFFh) |
| Ventanas | 8 |
| Ventanas con menús | 1 a la vez |
| Menús, y opciones en cada uno | 8 y 14 |
| Interruptores de menú | 16 |
| Controles en un formulario | 16 |
| Ancho de cada botón de `AR_CTL_SEGMENTS` | 255 |
| Letras en un campo | 63 |
| Columnas en una lista | 8 |
| Pestañas | 16 |
| Letras en `AR_DrawText` | 120 |
| Letras en `AR_DrawFixed` | 80 |
| Letras cargadas con `AR_LoadFont` | 8 (la de títulos, 2) |
| Figuras de `AR_SPRITES` | 16, de 32 x 32 |
| Rectángulo de `AR_DragBox` | 127 x 255 |
| Letras en `AR_TextWidth` | 160 |
| Radio de una elipse | 1023 |
| Imágenes | 8 (ver [Cuánto cabe](#sitio-imagenes)) |
| Un bloque | 4080 KB, si los hay |
| Letras en un aviso | 160 |
| Botones en un aviso o un diálogo | 3, de 20 letras |
| Campos en un diálogo | 6 |
| Letras en `AR_AskText` y `AR_DLG_TEXT` | 60 |
| Letras del nombre en `AR_AskSave` y `AR_AskReplace` | 40 |
| Letras del título en `AR_ChooseFile`, y extensiones | 40 y 16 |
| Portapapeles | 16381 letras |

La librería no tiene funciones para crear carpetas, usar la red ni deshacer.

<a id="fallos"></a>

### Si algo falla

| Lo que ocurre | Causa |
|---|---|
| «SDCC? It must be in the PATH», al compilar | El sistema no encuentra el compilador: instale SDCC y añada su carpeta `bin` al PATH. Abra de nuevo la línea de órdenes |
| «This program is too big», al compilar o al abrirlo | El programa y sus variables pasan de BFFFh. Pase las tablas grandes a un bloque |
| «This program needs ARdesk 2.0» | Se ha abierto fuera de ARdesk |
| El programa no sale en el grupo de ARdesk HD | Falta `AR_HD` en `AR_PROGRAM` |
| Se cuelga al entrar en una función | Una tabla grande dentro de ella: declárela `static` |
| Un texto de una tabla sale mal | Con SDCC 3.6.0, un texto puesto directamente en un campo `void *`: declárelo antes en su propia tabla de letras |
| El enlazador avisa de que faltan `__mulint` u otros nombres parecidos | Falta la librería de SDCC para el Z80: revise su instalación |
| El enlazador avisa de que falta `_sprintf` | La librería de SDCC para el Z80 está modificada (se hace a veces para Fusion-C): instale la original |
| Se ha modificado la librería y nada cambia | Compílela de nuevo con `buildlib.bat` o `buildlib.sh` |
