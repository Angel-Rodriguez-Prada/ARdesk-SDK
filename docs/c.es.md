# Programación en C

[ARdesk SDK](../README.es.md) · [English](c.md)

La librería para hacer programas de ARdesk en C, con el compilador SDCC: todas las funciones, sus límites y sus normas.

## Capítulos

1. [Programar para ARdesk en C](#intro)
2. [Compilar un programa](#primero)
3. [El programa](#programa)
4. [La ventana y sus funciones](#ventanas)
5. [Los menús](#menus)
6. [Los controles](#controles)
7. [Listas y pestañas](#listas)
8. [Avisos y diálogos](#avisos)
9. [El programa en otros idiomas](#idiomas)
10. [Deshacer y rehacer](#deshacer)
11. [Dibujar](#dibujar)
12. [Las imágenes](#imagenes)
13. [Los ficheros](#ficheros)
14. [Imprimir](#imprimir)
15. [Portapapeles, sonido y memoria](#datos)
16. [La red](#red)
17. [Un programa para las dos versiones](#dos-versiones)
18. [Solo en ARdesk HD](#solo-hd)
19. [Con otras librerías](#otras)
20. [Normas y límites](#normas)

<a id="intro"></a>

## Programar para ARdesk en C

Este manual describe la librería de C de ARdesk: ventanas, menús, controles, listas, avisos, dibujo, ficheros, portapapeles, impresora, sonido, red y memoria. Está dirigido a quien sabe programar en C; no es necesario conocer el ensamblador del Z80 ni las llamadas del sistema.

El programa describe su ventana y escribe una función para cada cosa: dibujar, un clic, una opción de un menú. La librería abre la ventana, atiende al usuario y llama a cada función cuando corresponde.

Lea antes [Programación: empezar](start.es.md): qué es un programa de ARdesk, qué se necesita, el primer programa, las normas y la licencia.

Un programa hecho con la librería vale para ARdesk y para ARdesk HD con el mismo fichero .ARP (ver [Un programa para las dos versiones](#dos-versiones)).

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

<a id="primero"></a>

## Compilar un programa

<a id="minimo"></a>

### Un programa mínimo

```
#include "ardesk.h"

AR_PROGRAM("Mi programa", AR_CLASSIC + AR_HD);

static void draw(void)
{
    AR_DrawText(16, 16, "Hola");
}

static const AR_Window window = {
    .title = "Mi programa",
    .width = 240,
    .height = 80,
    .draw = draw
};

void main(void)
{
    AR_Run(&window);
}
```

- `AR_PROGRAM` pone el nombre del programa y las versiones de ARdesk para las que es.
- `window` describe la ventana: su título, sus medidas y las funciones del programa. Lo que no se pone, no lo tiene.
- `draw` dibuja lo de dentro de la ventana. ARdesk la llama cada vez que hace falta: al abrir la ventana, o cuando otra deja de taparla.
- `AR_Run` abre la ventana y atiende al usuario hasta que se cierra. Al volver de `main` se vuelve al escritorio.

La ventana se cierra con su cuadro de cierre o con ESC. Para ponerlo en ARdesk, ver [Ponerlo en ARdesk](start.es.md#poner).

<a id="nuevo"></a>

### Desde la línea de órdenes

En la carpeta `C`:

```
arcc.bat MIPROG.ARP uno.c dos.c
sh arcc.sh MIPROG.ARP uno.c dos.c
```

`arcc.bat` es para Windows y `arcc.sh`, para Linux y Mac. Los errores más comunes están en [Si algo falla](#fallos).

- El primer nombre es el del programa; detrás van sus ficheros `.c` y, si las hay, otras librerías (`.rel` o `.lib`).
- La variable `SDCC_FLAGS` añade opciones al compilar (por ejemplo, `-Icarpeta` o `--opt-code-size`), y `SDCC_LINK`, al enlazar.
- Junto al programa queda una carpeta, `tmp-MIPROG`, con lo que hace el compilador. El fichero `.map` indica la dirección de cada función y de cada variable.

Solo entran en el programa las funciones de la librería que se usan.

<a id="tasks"></a>

### El ejemplo tasks

`examples\tasks` es un programa completo, una lista de tareas: menús, un campo para escribir, una lista con casillas, abrir y guardar, el portapapeles y la impresora. Se compila igual que `hello`.

![El ejemplo tasks](img/tasks.png)

*El ejemplo tasks*

<a id="puzzle"></a>

### El ejemplo puzzle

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
| `AR_NO_V9990` | No funciona en la pantalla de una V9990: con ella, ARdesk no lo muestra en su grupo |

Sin `AR_FULLSCREEN`, el programa es una ventana más sobre el escritorio. Es lo recomendado (ver [De ventana o de pantalla entera](start.es.md#ventana-pantalla)).

> **Nota:** Un programa que dibuja solo con la librería funciona con todas las tarjetas: no le ponga `AR_NO_V9990`. Es para el que escribe por su cuenta en la memoria de vídeo del V9938.

<a id="icono"></a>

### El icono

El icono se dibuja en el fuente, con 20 filas de `AR_ROW` y los puntos de 4 en 4. Las letras de cada color están en [El icono](start.es.md#icono). Sin él, el programa sale con el icono general.

```
#include "ardesk_icon.h"

AR_ICON = {
    AR_ROW(____,____,____,____,____,____,____,____),
    AR_ROW(____,XXXX,XXXX,XXXX,XXXX,XXXX,X___,____),
    AR_ROW(____,XOOO,OOOO,OOOO,OOOO,OOOO,XX__,____),
    /* ... hasta 20 filas */
};
```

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

<a id="siguiente"></a>

### Abrir otro programa al terminar

`AR_OpenNext` indica el programa que ARdesk abre cuando termina este, y el fichero que le da:

```
static void edit_notes(void)
{
    if (!AR_OpenNext("APLICAC\\AREDIT.ARP", notes_path))
        AR_Quit();
}
```

El programa se da con su carpeta, desde la de ARdesk; el fichero, con su ruta entera, o 0 si no hay. 79 letras como máximo; con un fichero, 78 entre los dos. `AR_ERR_NAME`: no caben.

<a id="memoria"></a>

### La memoria

- El programa y sus variables ocupan desde 0100h hasta BFFFh: algo menos de 48 KB. Si no cabe, al abrirlo sale un aviso y se vuelve al escritorio.
- Las variables se inicializan: a 0 o con su valor.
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
| 10 | `AR_ERR_NET` | No hay red |
| 11 | `AR_ERR_HOST` | El otro ordenador no contesta |
| 12 | `AR_ERR_CLOSED` | La conexión está cerrada |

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
| `unsigned char AR_GetVersion(void)` | La versión del sistema: 8, ARdesk 2.0; 9 o más, los errores de `AR_ChooseFile` los muestra ARdesk. No dice si un programa se puede minimizar |
| `unsigned char AR_GetLanguage(void)` | El idioma elegido: 0 español, 1 inglés, 2 gallego, 3 euskera, 4 alemán, 5 neerlandés, 6 catalán, 7 francés, 8 portugués |
| `void AR_GetTime(AR_Time *time)` | La fecha y la hora del MSX |
| `unsigned char AR_OpenNext(const char *program, const char *file)` | El programa que se abre al terminar este. Devuelve un error |
| `void AR_Exit(void)` | Vuelve a ARdesk en el momento, desde cualquier sitio del programa. No regresa. Lo normal es `AR_Quit` |

`AR_Time` contiene `year`, `month`, `day`, `weekday` (de 0, domingo, a 6, sábado), `hour`, `minute` y `second`.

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

## La ventana y sus funciones

<a id="describir"></a>

### Describir una ventana

```
static unsigned char points;

static void draw_points(void)
{
    static char text[] = "Puntos: 0";

    text[8] = '0' + points % 10;
    AR_DrawText(16, 16, text);
}

static void add_point(void)
{
    points++;
    AR_Redraw();                    /* dibujar otra vez, ahora */
}

static const AR_Button buttons[] = {
    { "Sumar", add_point },
    { "Salir", AR_Quit },
    { 0, 0 }                        /* el final */
};

static const AR_Window points_window = {
    .title = "Puntos",
    .width = 240,
    .height = 100,
    .draw = draw_points,
    .click = add_point,
    .buttons = buttons,
    .status = "Pulse dentro de la ventana"
};
```

Cada campo se escribe con su nombre, en cualquier orden. Los que no se ponen valen 0: la ventana no tiene esa pieza, o no atiende eso.

| Campo | Contenido |
|---|---|
| `title` | El título |
| `width`, `height` | El ancho y el alto de la ventana entera. El ancho, múltiplo de 8 |
| `x`, `y` | La esquina, en puntos de la pantalla. 0 o sin poner: en el centro. `AR_EDGE`: en el borde. La x, múltiplo de 8 |
| `buttons` | Una fila de botones bajo el título, cada uno con su función |
| `menus` | Los menús: ver [Los menús](#menus) |
| `form` | Los controles: ver [Los controles](#controles) |
| `list`, `tabs` | Una lista y unas pestañas: ver [Listas y pestañas](#listas) |
| `status` | La línea de estado, abajo. `""`: vacía |
| `parts` | Otras piezas, sumadas (más abajo) |
| `background` | El color del fondo. 0: el de las ventanas. `AR_NO_BACKGROUND`: no se rellena, y `draw` lo dibuja todo |
| `min_width`, `min_height` | Lo mínimo, si se puede cambiar de tamaño |
| `v_total`, `v_view`, `v_pos` | La barra vertical: ver [Las barras de desplazamiento](#barras) |
| `h_total`, `h_view`, `h_pos` | La barra horizontal, igual |

Y sus funciones, todas de la forma `void nombre(void)` (el tipo `AR_Function`):

| Campo | Cuándo se llama | Lo que hay en `AR_event` |
|---|---|---|
| `draw` | Hay que dibujar lo de dentro. El fondo ya está rellenado; los controles, las listas y las pestañas se dibujan solos, después |  |
| `click` | El botón izquierdo del ratón, fuera de los controles | `x`, `y`, desde lo de dentro de la ventana; `screen_x`, `screen_y`, en la pantalla |
| `right_click` | El botón derecho, en cualquier sitio de dentro | Lo mismo |
| `key` | Una tecla que no es de un campo ni de un menú | `code`: ver [Las teclas](#teclas) |
| `frame` | Ha pasado una imagen de la pantalla (1/50 o 1/60 de segundo) y no hay nada más que atender: para animar |  |
| `scroll` | El usuario ha movido una barra de desplazamiento | `code`: 0 vertical, 1 horizontal; `value`: la posición nueva |
| `close` | El usuario quiere cerrar la ventana: ver [Cerrar la ventana y terminar](#cerrar) |  |
| `restore` | Un programa con `AR_FULLSCREEN` vuelve de estar minimizado: ver [Minimizar](#minimizar) |  |

`AR_event` es una variable de la librería (del tipo `AR_Event`) que dice qué ha pasado. Se lee en la función a la que ARdesk acaba de llamar.

Las piezas de `parts`:

| Pieza | Significado |
|---|---|
| `AR_W_VSCROLL`, `AR_W_HSCROLL` | Las barras de desplazamiento |
| `AR_W_RESIZE` | El usuario puede cambiar el tamaño |
| `AR_W_FIXED` | El usuario no puede moverla |
| `AR_W_NO_FRAME` | Sin marco |
| `AR_W_BUTTONS`, `AR_W_STATUS`, `AR_W_MENUS` | El sitio para los botones, la línea de estado o los menús, si se ponen después de abrirla. Con `buttons`, `status` o `menus` no hacen falta |

> **Nota:** La ventana, sus textos y sus tablas se quedan en la memoria del programa y se leen cada vez: declárelos fuera de las funciones, o `static`. Si la ventana no es `const`, el programa puede cambiarla mientras está abierta (otra función, otro formulario) y llamar a `AR_Redraw`.

<a id="redibujar"></a>

### Dibujar cuando hace falta

- La función `draw` dibuja siempre todo lo de dentro, con los datos que tenga el programa en ese momento. ARdesk recorta lo que no se ve.
- Cuando los datos cambian, se llama a `AR_Redraw`: rellena el fondo, llama a `draw` y dibuja los controles, en el momento. Si la ventana tiene otra encima, se dibuja en cuanto le toca. Dentro de la propia función `draw` no hace nada.
- Si solo cambia una parte pequeña, se puede dibujar esa parte directamente, desde cualquier función.
- Con `AR_W_RESIZE` y sin barras de desplazamiento, el cuadro para cambiar el tamaño está dentro de la ventana: no dibuje en los 16 x 16 puntos de abajo a la derecha.
- `AR_inside` (del tipo `AR_Rect`) contiene las medidas de lo de dentro de la ventana: `width` y `height`, lo que hay para dibujar, y `x` e `y`, dónde está en la pantalla. Está al día siempre que la ventana es la de arriba, también si el usuario cambia el tamaño.
- Dentro de `draw` solo se dibuja: no abra ventanas ni avisos, ni llame a `AR_Update`, `AR_Working` o `AR_WaitKey`.

<a id="cerrar"></a>

### Cerrar la ventana y terminar

Sin una función `close`, el cuadro de cierre y ESC cierran la ventana. Con ella, decide el programa: puede preguntar antes, con `AR_AskSave` (ver [Avisos y diálogos](#avisos)).

```
static void ask_and_quit(void)          /* .close, y la opción Salir */
{
    if (changed)
        switch (AR_AskSave("NOTAS.TXT")) {
        case AR_SAVE:
            if (!save_document())
                return;                 /* no se ha guardado: seguir */
            break;
        case AR_CANCEL:
            return;
        }
    AR_Quit();
}
```

- `AR_Quit` termina el programa cuando acaba la función que la llama. Se puede poner directamente en un botón o en un menú.
- El programa termina también cuando el usuario cierra la primera ventana, si no tiene función `close`, y cuando se cierra la última.
- Con una función `key`, ESC llega a ella y no cierra la ventana.

<a id="minimizar"></a>

### Minimizar

Un programa se puede minimizar desde ARdesk 2.1, en la versión clásica (ver [Minimizar](start.es.md#minimizar)). Mientras tanto no se ejecuta.

- **Un programa de ventana** (sin `AR_FULLSCREEN`) no tiene que hacer nada: vuelve como estaba.
- **Un programa con `AR_FULLSCREEN`** pierde sus imágenes guardadas (ver [Las imágenes](#imagenes)). Si las usa, las hace otra vez en la función `restore` de la ventana. Los menús y las ventanas los repone la librería, que después llama a `draw`.

```
static unsigned char map;

static void make_map(void)
{
    map = AR_NewPicture(256, 160);
    if (map == AR_FAILED)
        return;
    AR_DrawInto(map);
    AR_FillRect(AR_WHITE, 0, 0, 256, 160);
    AR_FillEllipse(AR_DARK_GRAY, 128, 80, 100, 50);
    AR_DrawInto(AR_THE_WINDOW);
}

static void draw_map(void)
{
    if (map != AR_FAILED)
        AR_DrawPicture(map, 0, 0, 16, 8, 256, 160);
}

static const AR_Window map_window = {
    .title = "Mapa", .width = 496, .height = 190,
    .draw = draw_map,
    .restore = make_map                 /* la misma que al empezar */
};
```

En `restore` no hace falta soltar las imágenes: pídalas de nuevo con `AR_NewPicture`. Puede ejecutarse dentro de `AR_Working`, `AR_Update` o `AR_WaitKey`. Si el programa tiene varias ventanas abiertas, se llama a la de cada una.

En ARdesk 2.0 y en ARdesk HD no se minimiza y `restore` no se ejecuta: el mismo programa vale para todos.

<a id="fun-ventanas"></a>

### Las funciones

| Función | Qué hace |
|---|---|
| `unsigned char AR_Run(const AR_Window *window)` | Abre la ventana y atiende al usuario hasta que el programa termina. 0: con las que ya estén abiertas. Devuelve un error si no se ha podido abrir |
| `void AR_Quit(void)` | Termina el programa, al acabar la función que la llama |
| `void AR_Redraw(void)` | Dibuja otra vez lo de dentro de la ventana, ahora |
| `unsigned char AR_OpenWindow(const AR_Window *window)` | Abre otra ventana, encima, con sus propias funciones. Devuelve su número, de 1 a 8. 0: no se ha podido (`AR_error`) |
| `unsigned char AR_CloseWindow(unsigned char window)` | La cierra. Devuelve un error. Si era la única, el programa termina, salvo que esa misma función abra otra |
| `unsigned char AR_RedrawWindow(unsigned char window)` | Pide que se dibuje otra ventana, cuando le toque. 0: toda la pantalla |
| `unsigned char AR_SetTitle(unsigned char window, const char *title)` | Cambia el título |
| `unsigned char AR_SetButtons(unsigned char window, const AR_Button *buttons)` | Cambia los botones. 0: ninguno |
| `unsigned char AR_SetStatus(const char *text)` | Cambia la línea de estado. 0: vacía. El texto no se copia: tiene que ser `static` o de fuera de las funciones |
| `unsigned char AR_SetScroll(unsigned char window, const AR_Scroll *scroll)` | Cambia las barras de desplazamiento |

En `AR_CloseWindow`, `AR_SetTitle`, `AR_SetButtons`, `AR_SetMenus` y `AR_SetScroll`, la ventana 0 es la de la función que se está ejecutando, también después de abrir otra. Estas funciones, `AR_SetStatus` y `AR_Redraw` se usan con la ventana ya abierta: desde sus funciones, no antes de `AR_Run`.

Las ventanas del programa se cierran solas al terminar.

<a id="barras"></a>

### Las barras de desplazamiento

El programa dice cuánto hay en total, cuánto se ve y en qué posición está, en la unidad que prefiera (filas, por ejemplo). Cuando el usuario mueve la barra, la función `scroll` recibe la posición nueva:

```
static unsigned int first;              /* la primera fila que se ve */

static void draw_rows(void)
{
    static char row[] = "Fila 00";
    unsigned int n;

    for (n = first; n != first + 10; n++) {
        row[5] = '0' + n / 10;
        row[6] = '0' + n % 10;
        AR_DrawText(8, (n - first) * AR_screen.char_height, row);
    }
}

static void move_rows(void)
{
    first = AR_event.value;
    AR_Redraw();
}

static const AR_Window rows_window = {
    .title = "Filas", .width = 160, .height = 180,
    .draw = draw_rows,
    .scroll = move_rows,
    .parts = AR_W_VSCROLL,
    .v_total = 100,                     /* las filas que hay */
    .v_view = 10                        /* las que se ven */
};
```

Si cambia lo que hay, se dicen las medidas nuevas:

```
    static AR_Scroll scroll;

    scroll.v_total = rows;
    scroll.v_view = 10;
    scroll.v_pos = first;
    AR_SetScroll(0, &scroll);
```

<a id="teclas"></a>

### Las teclas

En la función `key`, `AR_event.code` es la letra, o uno de estos valores:

| Nombre | Tecla | Nombre | Tecla |
|---|---|---|---|
| `AR_KEY_ENTER` | RETURN | `AR_KEY_ESC` | ESC |
| `AR_KEY_TAB` | TAB | `AR_KEY_BS` | BS |
| `AR_KEY_DEL` | DEL | `AR_KEY_HOME` | HOME |
| `AR_KEY_UP` | Cursor arriba | `AR_KEY_DOWN` | Cursor abajo |
| `AR_KEY_LEFT` | Cursor izquierda | `AR_KEY_RIGHT` | Cursor derecha |

```
static int px = 40, py = 40;

static void move_point(void)            /* .key */
{
    switch (AR_event.code) {
    case AR_KEY_LEFT:   px -= 4; break;
    case AR_KEY_RIGHT:  px += 4; break;
    case AR_CTRL('E'):  px = 40; break;     /* CTRL+E */
    case AR_KEY_ESC:    AR_Quit(); break;
    }
    AR_Redraw();
}
```

- Los atajos de los menús (`^S`) los atiende la librería: no llegan a `key`.
- En una ventana con controles tampoco llegan TAB, que pasa al siguiente, ni RETURN si hay un botón `AR_CTL_DEFAULT`, que lo pulsa.
- Sin ratón, los cursores con CTRL mueven el puntero, y SELECT es el clic. Los cursores solos llegan al programa.
- Las teclas F1 a F10 escriben su texto, letra a letra: no llegan como una tecla.

<a id="raton"></a>

### El ratón y las teclas pulsadas

| Función | Qué hace |
|---|---|
| `unsigned char AR_GetMouse(AR_Mouse *mouse)` | El ratón en este momento: `buttons` (1 izquierdo, 2 derecho, sumados) y `x`, `y`, desde lo de dentro de la ventana. Devuelve los botones |
| `unsigned char AR_GetModifiers(void)` | Lo que se mantiene pulsado, sumado: 1 SHIFT, 2 CTRL, 4 GRAPH, 16 CODE |

Para seguir el ratón mientras se mantiene pulsado:

```
static void paint(void)                 /* .click */
{
    AR_Mouse m;

    while (AR_GetMouse(&m) & 1)
        AR_FillRect(AR_BLACK, m.x, m.y, 4, 2);
}
```

<a id="cada"></a>

### Cada cierto tiempo

`AR_Every` llama a una función cada tantas décimas de segundo, mientras el usuario no hace otra cosa:

```
static AR_Time now;

static void draw_clock(void)
{
    static char text[] = "00:00:00";

    AR_GetTime(&now);
    text[0] = '0' + now.hour / 10;
    text[1] = '0' + now.hour % 10;
    text[3] = '0' + now.minute / 10;
    text[4] = '0' + now.minute % 10;
    text[6] = '0' + now.second / 10;
    text[7] = '0' + now.second % 10;
    AR_DrawText(16, 16, text);
}

static const AR_Window clock_window = {
    .title = "Reloj", .width = 120, .height = 60, .draw = draw_clock
};

static void clock_program(void)
{
    AR_Every(10, draw_clock);           /* cada segundo */
    AR_Run(&clock_window);
}
```

| Función | Qué hace |
|---|---|
| `unsigned char AR_Every(unsigned int tenths, AR_Function function)` | La función, cada `tenths` décimas de segundo (3000 como máximo). 0: ya no. Cuatro funciones como máximo; con más, `AR_ERR_MEMORY` |

- La función es de la ventana desde la que se llama a `AR_Every`, o de la primera si aún no hay ninguna. Al cerrar esa ventana, se acaba.
- Con un menú abierto, o mientras el usuario mueve una ventana, espera.
- Para una animación, use la función `frame` de la ventana.

<a id="largos"></a>

### Trabajos largos

Mientras se ejecuta una función del programa, ARdesk no atiende a nadie. En un trabajo largo, llame de vez en cuando a `AR_Working`: dibuja lo que haga falta y dice si el usuario quiere dejarlo.

```
static unsigned int step;

static void long_work(void)
{
    AR_Wait(1);                         /* el ratón de espera */
    for (step = 0; step != 1000; step++) {
        work(step);
        if (!AR_Working())              /* ESC, o el cuadro de cierre */
            break;
    }
    AR_Wait(0);
}
```

| Función | Qué hace |
|---|---|
| `unsigned char AR_Working(void)` | 1: seguir. 0: el usuario ha pulsado ESC o el cuadro de cierre. Después sigue dando 0 hasta que acaba la función. Lo demás que pulse mientras tanto se pierde |
| `void AR_Wait(unsigned char on)` | El ratón de espera: 1, lo pone; 0, lo quita. También se quita solo cuando el programa vuelve a esperar al usuario |

La función `draw` puede ejecutarse dentro de `AR_Working`: los datos que dibuja tienen que estar bien en ese momento.

> **Nota:** No llame a `AR_Working` con un fichero a medio grabar. Mientras atiende, el usuario puede minimizar el programa o pasar al escritorio, y el fichero se queda a medias. Lo mismo con `AR_Update`, `AR_WaitKey` y las funciones de [Avisos y diálogos](#avisos). Grabe el fichero entero y ciérrelo antes; para mostrar que trabaja, `AR_Wait(1)`.

<a id="juegos"></a>

### Un programa con su propio bucle

Un juego puede llevar él mismo el bucle. Abre la ventana con `AR_OpenWindow` y llama a `AR_Update` en cada vuelta:

```
static void game(void)
{
    if (!AR_OpenWindow(&points_window))
        return;
    while (AR_Update())
        move_all();
}
```

| Función | Qué hace |
|---|---|
| `unsigned char AR_Update(void)` | Atiende lo que haya pasado, sin esperar, y llama a las funciones de la ventana. 0: hay que terminar |
| `unsigned char AR_WaitKey(void)` | Igual, hasta que se pulse una tecla que no sea de un campo, de un menú ni de la función `key` de la ventana. Devuelve la tecla. 0: hay que terminar |

- `AR_WaitKey` se usa en una ventana sin función `key`: con ella, las teclas son suyas.
- Con un menú abierto, o mientras el usuario mueve una ventana, `AR_Update` no vuelve: el juego queda en pausa.

<a id="menus"></a>

## Los menús

Cada opción de un menú tiene su función:

```
static const AR_MenuItem file_items[] = {
    { "Abrir...", "^O", open_file, 0 },
    { "Guardar", "^S", save_file, AR_SWITCH(0) },
    AR_MENU_LINE,
    { "Salir", 0, AR_Quit, 0 },
    AR_MENU_END
};
static const AR_Menu menus[] = {
    { "Archivo", file_items },
    { 0, 0 }
};

static const AR_Window menu_window = {
    .title = "Con men\243s", .width = 240, .height = 100,
    .menus = menus
};
```

- Cada opción tiene su texto, su atajo (0, sin él), su función y su interruptor (0, siempre se puede elegir).
- El atajo se ve a la derecha. Con `"^S"`, CTRL+S elige la opción: no hay que hacer nada más.
- `AR_MENU_LINE` es una raya y `AR_MENU_END`, el final.
- Como máximo, 8 menús de 14 opciones. Solo una ventana a la vez puede tener menús.

<a id="interruptores"></a>

### Opciones apagadas y marcadas

Hay 16 interruptores, de 0 a 15. Una opción con `AR_SWITCH(n)` sigue el estado del interruptor n. Al empezar, todos están en `AR_ON`.

| Estado | La opción |
|---|---|
| `AR_OFF` | En gris: no se puede elegir, tampoco con su atajo |
| `AR_ON` | Normal |
| `AR_CHECKED` | Con una marca delante |

```
    AR_SetSwitch(0, AR_OFF);        /* Guardar, en gris */
```

<a id="menu-edicion"></a>

### El menú Edición

La librería tiene ya hecho el menú Edición, en el idioma del usuario: Deshacer, Rehacer, Cortar, Copiar y Pegar, con `^Z`, `^Y`, `^X`, `^C` y `^V`. Se pone con `AR_EDIT_MENU`, y el del botón derecho, con `AR_EditMenu`:

```
static char note[41];
static AR_Field note_field = { note, 40 };
static AR_Control note_form[] = {
    AR_FORM,
    AR_CTL_FIELD(16, 16, 200, &note_field, 0),
    AR_FORM_END
};
static const AR_Menu edit_menus[] = {
    { "Archivo", file_items },
    AR_EDIT_MENU,
    { 0, 0 }
};

static const AR_Window note_window = {
    .title = "Nota", .width = 240, .height = 100,
    .menus = edit_menus,
    .form = note_form,
    .right_click = AR_EditMenu
};
```

- Cortar y Copiar toman todo el texto del campo que recibe las teclas; Pegar escribe en su cursor la primera línea de lo copiado, hasta donde quepa.
- Deshacer y Rehacer necesitan `AR_KeepForUndo`: ver [Deshacer y rehacer](#deshacer). Lo que se escribe en un campo no se deshace.
- Un programa que copia y pega otra cosa hace su propio menú, con las mismas teclas.

<a id="menu-lista"></a>

### Una parte que cambia

Una lista de opciones que cambia mientras el programa funciona, como los últimos documentos:

```
static AR_MENU_ENTRIES(recent, 4) = { 0 };      /* 4 como máximo */

static void open_recent(void)
{
    chosen = AR_event.code;                     /* el número de la elegida */
}

static const AR_MenuItem recent_items[] = {
    AR_MENU_LIST(recent, open_recent),
    AR_MENU_END
};
```

```
    recent.entry[0].text = name;
    recent.entry[0].state = AR_ON;
    recent.entry[0].number = 0;
    recent.count = 1;
```

<a id="fun-menus"></a>

### Las funciones

| Función | Qué hace |
|---|---|
| `unsigned char AR_ContextMenu(const AR_MenuItem *items)` | Abre un menú junto al puntero: para la función `right_click` |
| `void AR_SetSwitch(unsigned char n, unsigned char state)` | Cambia un interruptor |
| `unsigned char AR_SetMenus(unsigned char window, const AR_Menu *menus)` | Cambia los menús de la ventana. 0: los quita |
| `void AR_EditMenu(void)` | El menú Edición, junto al puntero |
| `void AR_Cut(void)` | Corta el texto del campo |
| `void AR_Copy(void)` | Lo copia |
| `void AR_Paste(void)` | Pega |

<a id="controles"></a>

## Los controles

Una ventana puede tener hasta 16 controles: textos, botones, casillas, campos. Se ponen en una tabla que empieza por `AR_FORM` y termina con `AR_FORM_END`:

![Controles, una lista, pestañas y dos elipses](img/controls.png)

*Controles, una lista, pestañas y dos elipses*

```
static char user[21];
static AR_Field user_field = { user, 20 };      /* 20 letras y el 0 */
static unsigned char bold;

static void accept(void)
{
    AR_Message(user);
}

static AR_Control form[] = {
    AR_FORM,
    AR_CTL_LABEL(8, 8, "Nombre"),
    AR_CTL_FIELD(72, 8, 160, &user_field, 0),
    AR_CTL_CHECK(72, 32, "Negrita", &bold, AR_Redraw),
    AR_CTL_DEFAULT(72, 56, 0, "Aceptar", accept),
    AR_FORM_END
};

static const AR_Window form_window = {
    .title = "Controles", .width = 280, .height = 120,
    .form = form
};
```

El último dato de cada control es su función (0, ninguna): se llama cuando se pulsa o cambia; en un campo, con cada tecla.

La librería los dibuja y los atiende. Los controles se numeran desde 1, por su orden en la tabla: `form[1]` es el texto «Nombre». Si varios comparten una función, `AR_event.value` dice cuál ha sido.

<a id="tipos"></a>

### Los tipos

| Control | Qué es |
|---|---|
| `AR_CTL_LABEL(x, y, texto)` | Un texto |
| `AR_CTL_BUTTON(x, y, ancho, texto, función)` | Un botón. Ancho 0: el de su texto |
| `AR_CTL_DEFAULT(x, y, ancho, texto, función)` | El botón que se pulsa también con RETURN: uno como máximo |
| `AR_CTL_CHECK(x, y, texto, &valor, función)` | Una casilla: el valor es 0 o 1 |
| `AR_CTL_RADIO(x, y, texto, &valor, n, función)` | Una opción de un grupo: las que comparten el valor. Esta es la número n |
| `AR_CTL_FIELD(x, y, ancho, &campo, función)` | Un campo para escribir (un `AR_Field`) |
| `AR_CTL_CHOICE(x, y, ancho, textos, &valor, n, función)` | Una lista que se despliega. `textos`: una tabla de n textos, 16 como máximo |
| `AR_CTL_SEGMENTS(x, y, ancho, "Uno\0Dos\0Tres", &valor, n, función)` | n botones en fila, uno de ellos elegido. El ancho es el de cada uno, 255 como máximo |

- Los valores son variables `unsigned char` del programa: la librería las cambia, y el programa las lee.
- La x va de 4 en 4. Cada control mide `AR_screen.control_height` de alto.
- En `AR_CTL_SEGMENTS`, si un texto empieza por una cifra se cierran las comillas antes: `"1\0" "2\0" "3"`.

<a id="campos"></a>

### Los campos

Un `AR_Field` tiene el texto, las letras que caben (63 como máximo; el texto ocupa una más, para el 0) y, si se quiere, un filtro: con `AR_DigitsOnly` solo se pueden escribir cifras.

```
static char age[4];
static AR_Field age_field = { age, 3, { 0 }, AR_DigitsOnly };
```

El campo recibe las letras, BS, DEL y los cursores izquierda y derecha. CTRL con una letra, ESC y los cursores arriba y abajo quedan para el programa. El texto se puede cambiar en cualquier momento, sin pasar de las letras que caben; después se llama a `AR_DrawControl`. TAB pasa al control siguiente.

<a id="fun-controles"></a>

### Las funciones

| Función | Qué hace |
|---|---|
| `unsigned char AR_DrawControl(AR_Control *form, unsigned char n)` | Dibuja un control: después de cambiar su valor |
| `unsigned char AR_SetFocus(AR_Control *form, unsigned char n)` | El control que recibe las teclas; 0, ninguno. Al empezar, el primer campo |
| `unsigned char AR_DisableControl(AR_Control *form, unsigned char n, unsigned char off)` | 1: lo apaga; 0: lo enciende |

La posición de un control se puede cambiar en la función `draw`, que va antes de dibujarlos: `form[n].x`, `.y` y `.width`. Un control con `AR_F_HIDDEN` en `.flags` no se ve; con `AR_F_DISABLED` está apagado.

<a id="listas"></a>

## Listas y pestañas

<a id="lista"></a>

### Una lista con columnas

La lista no guarda los datos: pide el texto de cada celda a una función del programa cuando lo necesita.

```
static unsigned char marks[25];

static const char *cell(unsigned int row, unsigned char column) AR_API
{
    return column ? sizes[row] : names[row];
}

static unsigned char check(unsigned int row, unsigned char toggle) AR_API
{
    if (toggle)
        marks[row] ^= 1;
    return marks[row];
}

static void show_name(void)
{
    AR_Message(names[AR_event.value]);
}

static const AR_Column columns[] = {
    { 20, 100, 0, "Nombre" },                   /* x, ancho */
    { 128, 48, AR_RIGHT, "Largo" },             /* a la derecha */
    AR_COLUMNS_END
};

static AR_List list = {
    .x = 8, .y = 8, .width = 216, .height = 80,
    .rows = 25,                                 /* cuántas filas hay */
    .selected = AR_NO_ROW,                      /* ninguna elegida */
    .columns = columns,
    .text = cell,
    .flags = AR_L_TITLES + AR_L_CHECKS,
    .check = check,
    .opened = show_name
};

static const AR_Window list_window = {
    .title = "Una lista", .width = 248, .height = 120,
    .list = &list
};
```

| Campo | Contenido |
|---|---|
| `x`, `y`, `width`, `height` | Dónde está y cuánto mide. La x, de 4 en 4 |
| `rows` | Cuántas filas hay |
| `first`, `selected` | La primera que se ve y la elegida (`AR_NO_ROW`, ninguna) |
| `columns` | Las columnas, 8 como máximo |
| `text` | La función que da el texto de una celda |
| `flags` | `AR_L_TITLES`: con los títulos de las columnas. `AR_L_CHECKS`: con una casilla en cada fila |
| `check` | Con `AR_L_CHECKS`: la función que da el estado de la casilla de una fila, y lo cambia cuando `toggle` es 1 |
| `next` | Otra lista de la misma ventana. Las teclas son de la primera |

Y las funciones que avisan de lo que hace el usuario. La fila está en `AR_event.value`:

| Campo | Cuándo se llama |
|---|---|
| `changed` | Hay otra fila elegida |
| `opened` | Un doble clic en una fila, o RETURN |
| `title` | Un clic en un título: la columna está en `AR_event.code` |
| `checked` | Ha cambiado una casilla |

> **Nota:** Las funciones `text` y `check` llevan `AR_API` y no pueden llamar a la librería. `AR_List` y `AR_Tabs` no pueden ser `const`: el sistema escribe en ellas.

| Función | Qué hace |
|---|---|
| `unsigned char AR_RefreshList(AR_List *list)` | Dibuja las filas otra vez: después de cambiar `rows` o lo que dicen. Si ahora hay menos, `first` y `selected` pasan a filas que existen |
| `unsigned char AR_SelectRow(AR_List *list, unsigned int row)` | Elige una fila (o `AR_NO_ROW`) y la deja a la vista |
| `unsigned char AR_DrawList(AR_List *list)` | Dibuja la lista entera. `AR_Redraw` ya lo hace |

<a id="pestanas"></a>

### Las pestañas

```
static const char * const tab_names[] = { "General", "Color", "Red" };

static AR_Tabs tabs = {
    .width = 312, .count = 3, .names = tab_names,
    .changed = AR_Redraw
};

static void draw_tab(void)
{
    AR_DrawText(16, 32, tab_names[tabs.selected]);
}

static const AR_Window tabs_window = {
    .title = "Pesta\244as", .width = 320, .height = 100,
    .draw = draw_tab,
    .tabs = &tabs
};
```

La función `changed` se llama cuando el usuario elige otra: `selected` es ya la nueva. Las pestañas, 16 como máximo, miden `AR_screen.tab_height` de alto. Con `AR_TABS_CLOSE` en `flags` tienen un cuadro de cierre, que llama a la función `closed` (la pestaña está en `AR_event.value`); con `AR_TABS_DISABLED` están apagadas. `marked` tiene un bit por pestaña, para ponerle una marca.

| Función | Qué hace |
|---|---|
| `unsigned char AR_DrawTabs(AR_Tabs *tabs)` | Dibuja las pestañas: después de cambiar sus datos |
| `unsigned char AR_SelectTab(AR_Tabs *tabs, unsigned char tab)` | Elige una |

<a id="avisos"></a>

## Avisos y diálogos

Estas funciones esperan la respuesta del usuario y vuelven con ella.

```
static void delete_game(void)
{
    static const char * const yes_no[] = { "S\241", "No", 0 };

    if (AR_Alert("\250Borrar la partida?", yes_no) == 0) {
        deleted = 1;
        AR_Message("Borrada.");
    }
}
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

static void new_game(void)
{
    if (AR_ShowDialog(&dialog) == 0)
        games++;
}
```

| Campo | Qué es |
|---|---|
| `AR_DLG_TEXT(etiqueta, texto, max)` | Una línea de texto, de 60 letras como máximo |
| `AR_DLG_FILE_NAME(etiqueta, nombre)` | Un nombre de fichero: 13 bytes |
| `AR_DLG_OPTION(etiqueta, &valor, textos, n)` | Una opción de n |
| `AR_DLG_CHECK(etiqueta, &valor)` | Una casilla |

Con el último botón (o ESC) no se cambia ningún valor, si hay más de un botón.

<a id="idiomas"></a>

## El programa en otros idiomas

El programa se escribe en un idioma, y un fichero de texto tiene los demás. Se puede hacer en un PC (UTF-8) o en el MSX:

```
# Los textos del programa
[en]
Archivo=File
Abrir...=Open...
Uno|Dos|Tres=One|Two|Three
[fr]
Archivo=Fichier
Abrir...=Ouvrir...
```

- Entre corchetes va el idioma de las líneas que siguen, o varios: `[es gl]`. Son `es` español, `en` inglés, `gl` gallego, `eu` euskera, `de` alemán, `nl` neerlandés, `ca` catalán, `fr` francés y `pt` portugués.
- En cada línea, el texto del programa, `=` y la traducción. Un cambio de línea se escribe `\n`. Las líneas que empiezan por `#` son comentarios.
- Para poner en un texto un `=`, o al principio un `#` o un `[`, escriba delante `\`: `1 \= uno`. Una `\`, dos veces: `A:\\`.
- Los textos de `AR_CTL_SEGMENTS` van en una sola línea, separados por `|`, todos en las dos partes.

El fichero se copia en la carpeta del programa y se carga al empezar, antes de abrir la ventana:

```
static char texts[600];                 /* lo que ocupa un idioma */
```

```
    AR_LoadTexts("MIPROG.TXT", texts, sizeof(texts));
```

Desde ese momento, la librería cambia los textos de las ventanas, los menús, los botones, los controles, las columnas, las pestañas, los avisos y los diálogos. Lo que dibuja o escribe el programa se pone con `AR_T`:

```
    AR_DrawText(16, 32, AR_T("Puntos"));
```

| Función | Qué hace |
|---|---|
| `unsigned char AR_LoadTexts(const char *file, char *texts, unsigned int size)` | Carga los textos del idioma del usuario. Sin carpeta, el fichero es el de la carpeta del programa. `AR_ERR_NOT_FOUND`: no está, y el programa sigue en su idioma. `AR_ERR_MEMORY`: no han cabido todos, y los demás salen como están en el programa |
| `const char *AR_T(const char *text)` | La traducción de un texto, o el mismo texto si no la tiene |

- En `texts` tiene que caber un idioma: en cada línea, los dos textos y 4 bytes más; y 2 bytes al final.
- Un texto que no está en el fichero se ve como está en el programa.
- El programa y su fichero de textos se copian juntos. Para dar en varios idiomas el nombre que se ve en el escritorio, consulte [El nombre en varios idiomas](#cabecera).

<a id="deshacer"></a>

## Deshacer y rehacer

Antes de cambiar una variable, se guarda con `AR_KeepForUndo`:

```
static unsigned int total;
static char last[8] = "nada";

static void add_ten(void)
{
    AR_KeepForUndo(&total, sizeof(total));      /* antes de cambiarlas */
    AR_KeepForUndo(last, sizeof(last));
    total += 10;
    last[0] = 'N';
    AR_Redraw();
}
```

`AR_Undo` pone lo que había y dibuja la ventana otra vez; `AR_Redo` vuelve a lo de después. Con `AR_EDIT_MENU` ya están en el menú, con `^Z` y `^Y`: ver [El menú Edición](#menu-edicion).

| Función | Qué hace |
|---|---|
| `unsigned char AR_KeepForUndo(void *data, unsigned int size)` | Guarda `size` bytes de una variable. Con un error, se olvida todo lo guardado: `AR_ERR_MEMORY`, no cabe |
| `void AR_Undo(void)` | Deshace lo último |
| `void AR_Redo(void)` | Lo rehace |
| `void AR_ForgetUndo(void)` | Olvida todo: al abrir otro documento |

- Todo lo que se guarda durante la misma llamada a una función del programa se deshace de una vez.
- Caben 16 KB entre todo; cuando se llenan, se olvida lo más antiguo.
- Vale para las variables del programa, no para lo que está en un bloque, un segmento o una imagen, ni para lo que el usuario escribe en un campo.

<a id="dibujar"></a>

## Dibujar

Se dibuja desde la función `draw` de la ventana, o desde cualquier otra. La x y la y empiezan en la esquina superior izquierda de lo de dentro. Lo que se sale se recorta.

En una ventana que tiene otra encima solo dibuja `draw`: desde sus demás funciones, las de este capítulo devuelven `AR_ERR_SERVICE`. Para cambiar lo que muestra, llame a `AR_Redraw`: se dibuja en cuanto le toca. Los controles, las listas y las pestañas que se cambian también se dibujan entonces.

| Función | Qué hace |
|---|---|
| `unsigned char AR_FillRect(unsigned char color, int x, int y, int width, int height)` | Un rectángulo relleno |
| `unsigned char AR_DrawFrame(unsigned char color, int x, int y, int width, int height)` | Solo el borde |
| `unsigned char AR_DrawLine(unsigned char color, int x1, int y1, int x2, int y2)` | Una línea |
| `unsigned char AR_DrawEllipse(unsigned char color, int x, int y, int rx, int ry)` | Una elipse: el centro, el radio de lado y el de alto, de 0 a 1023 |
| `unsigned char AR_FillEllipse(unsigned char color, int x, int y, int rx, int ry)` | Una elipse rellena |
| `AR_DrawPoint(color, x, y)` | Un punto |
| `unsigned char AR_DrawText(int x, int y, const char *text)` | Un texto en negro sobre el fondo de la ventana. 120 letras como máximo; el carácter 10 pasa a otra línea. Si empieza a la izquierda de la ventana (x negativa), puede salir recortado o no salir |
| `unsigned char AR_DrawTextColor(int x, int y, const char *text, unsigned char ink, unsigned char paper, unsigned char style)` | Un texto con su tinta, su fondo y su estilo (0, o `AR_BOLD`) |
| `unsigned int AR_TextWidth(const char *text)` | Lo que mide de ancho un texto, de 160 letras como máximo |
| `unsigned char AR_DrawFixed(int x, int y, const char *text, unsigned char count, unsigned char ink, unsigned char paper, unsigned char style)` | La letra de 80 columnas del MSX, toda del mismo ancho: `count` letras, 80 como máximo. Estilo: 0, o `AR_UNDERLINE` (subrayada) |
| `unsigned char AR_DrawFixedColors(int x, int y, const char *text, const unsigned char *colors, unsigned char count)` | Lo mismo, con un color por letra: `colors` lleva un byte por letra, `AR_INK_PAPER(tinta, fondo)`, con la tinta de 0 a 15 y el fondo de 0 a 7 (no valen los de la interfaz, como `AR_C_FRAME`), y `+ AR_LETTER_UNDERLINE` si va subrayada. `count`, hasta 255 |
| `unsigned char AR_MoveArea(int x, int y, int width, int height, int to_x, int to_y)` | Copia una zona de la ventana a otro sitio de ella, por ejemplo para desplazar lo dibujado |
| `unsigned char AR_Draw(const unsigned char *orders)` | Una lista de órdenes: ver [Varias órdenes a la vez](#ordenes) |

- Cada letra de `AR_DrawText` tiene su ancho. Para saber lo que ocupa un texto, use siempre `AR_TextWidth`: no multiplique las letras por 8.
- La x de un texto puede ser cualquiera. En ARdesk 2.0 va de 4 en 4. Con `AR_DrawFixed`, en ARdesk, de 2 en 2.
- Con `AR_DrawFixed` vale cualquier código, del 0 al 255. Cada letra mide `AR_screen.fixed_width` por `AR_screen.fixed_height` puntos. En ARdesk HD no se dibujan las letras que no caben enteras de alto.
- `AR_BOLD` no cambia `AR_DrawTextColor` en ARdesk: la letra de sus ventanas ya es gruesa. En ARdesk HD, sí. Para destacar un texto en las dos, cambie su color.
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

Los colores de la interfaz siguen a los que tenga elegidos el usuario. Conviene usarlos para lo que no sea un dibujo:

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

<a id="marcar"></a>

### Marcar un texto, y el cursor

Un programa en el que se escribe fuera de un campo dibuja él mismo su cursor y lo que está marcado, con `AR_Invert`:

```
static const char phrase[] = "Pulse en una letra";

static void draw_phrase(void)
{
    AR_DrawText(16, 16, phrase);
    AR_Invert(16, 16, cursor, AR_screen.char_height);   /* hasta ahí, marcado */
}

static void mark(void)                                  /* .click */
{
    char before[sizeof(phrase)];
    unsigned char i, n = AR_LetterAt(phrase, AR_event.x - 16);

    for (i = 0; i != n; i++)
        before[i] = phrase[i];
    before[n] = 0;
    cursor = AR_TextWidth(before);
    AR_Redraw();
}
```

| Función | Qué hace |
|---|---|
| `unsigned char AR_Invert(int x, int y, int width, int height)` | Cambia los colores de una zona de la ventana. Otra vez, los deja como estaban. En ARdesk, la x y el ancho van de 2 en 2, y en una imagen (`AR_DrawInto`) devuelve `AR_ERR_SERVICE` |
| `unsigned char AR_LetterAt(const char *text, int x)` | El sitio entre dos letras más cercano a `x` puntos del principio de un texto: cuántas letras tiene delante, de 0 a su largo. Es donde va el cursor. 120 letras como máximo |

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

La imagen se crea al empezar el programa y se copia a la ventana en `draw`:

```
static unsigned char picture;

static void draw_picture(void)
{
    AR_DrawPicture(picture, 0, 0, 8, 8, 160, 64);
}

static const AR_Window picture_window = {
    .title = "Una imagen", .width = 200, .height = 104, .draw = draw_picture
};

static void show_picture(void)
{
    picture = AR_NewPicture(160, 64);
    if (picture == AR_FAILED) {
        AR_Message("No hay memoria para la imagen.");
        return;
    }
    AR_DrawInto(picture);                       /* desde aquí, en ella */
    AR_FillRect(AR_CYAN, 0, 0, 160, 64);
    AR_FillEllipse(AR_YELLOW, 80, 32, 40, 20);
    AR_DrawInto(AR_THE_WINDOW);                 /* y otra vez en la ventana */
    AR_Run(&picture_window);
}
```

Una imagen nueva contiene cualquier cosa: hay que dibujarla entera antes de usarla. Mientras se dibuja en ella, la x y la y empiezan en su esquina.

| Función | Qué hace |
|---|---|
| `unsigned char AR_NewPicture(unsigned int width, unsigned int height)` | Pide una imagen. Devuelve su número, o `AR_FAILED` si no hay sitio |
| `unsigned char AR_FreePicture(unsigned char picture)` | La suelta. Al terminar el programa se sueltan solas |
| `unsigned char AR_DrawInto(unsigned char picture)` | Desde ahora, todo lo que dibuja, dibuja en esa imagen. `AR_THE_WINDOW`: otra vez en la ventana. Lo que dibuja `.draw` va siempre a la ventana |
| `unsigned char AR_DrawPicture(unsigned char picture, int from_x, int from_y, int x, int y, int width, int height)` | Copia una parte de la imagen, desde `from_x`, `from_y`, a la posición `x`, `y` |
| `unsigned char AR_DrawFigure(unsigned char picture, int from_x, int from_y, int x, int y, int width, int height)` | Igual, sin los puntos de color `AR_LIGHT_GRAY`: se ve lo que hay detrás |

<a id="sitio-imagenes"></a>

### Cuánto cabe

|  | ARdesk | ARdesk HD |
|---|---|---|
| Imágenes | 8 | 8 |
| La mayor | 512 x 80 | 1022 x 362 |
| Entre todas | 80 líneas; cada imagen ocupa líneas enteras, de 16 en 16 | Lo que dejen libre las ventanas abiertas |

- Las 80 líneas y las 8 imágenes se reparten entre todos los programas abiertos, también los minimizados. Por eso `AR_NewPicture` puede fallar aunque su imagen sea pequeña.
- Con `AR_FULLSCREEN`, en ARdesk hay 208 líneas más, y la imagen mayor es de 512 x 208.
- En ARdesk HD, pida las imágenes grandes antes de abrir la ventana.
- Compruebe siempre si `AR_NewPicture` devuelve `AR_FAILED`. En ese caso, continúe sin la imagen, o muestre un aviso para que el usuario cierre otro programa.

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

El color `AR_LIGHT_GRAY` de una figura es transparente. Para moverla se repone el fondo donde estaba y se dibuja donde va, en la función `frame` de la ventana:

```
static void move_ball(void)                             /* .frame */
{
    AR_DrawPicture(picture, bx, 24, 8 + bx, 32, 24, 16);    /* el fondo, donde estaba */
    if (bx < 120)
        bx += 4;
    AR_DrawFigure(ball, 0, 0, 8 + bx, 32, 24, 16);          /* la figura, donde va */
}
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

Las rutas son las de MSX-DOS 2 y se dan siempre enteras: `"A:\\CARPETA\\NOMBRE.EXT"`. Una ruta ocupa 64 bytes como máximo.

<a id="entero"></a>

### Un fichero entero

```
static char text[4001];
```

```
    size = AR_LoadFile(file_path, text, 4001);
    if (AR_error || size > 4000) {
        AR_Message(AR_error ? "No se ha podido leer."
                            : "El fichero es demasiado largo.");
        size = 0;
        file_path[0] = 0;               /* para no guardar encima */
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

`AR_ChooseFile` abre la ventana de ARdesk para elegir un fichero. Devuelve 1, o 0 si el usuario lo cancela (`AR_error` es 0) o si hay un error.

`unsigned char AR_ChooseFile(unsigned char mode, const char *title, char *path, char *name, const char *types)`

```
static char doc_path[64];                       /* "": por donde esté */
static char doc_name[13] = "NOTAS.TXT";
```

```
    if (AR_ChooseFile(AR_TO_OPEN, "Abrir un texto", doc_path, doc_name, "TXTDOC")) {
        size = AR_LoadFile(doc_path, text, 4001);
        if (AR_error || size > 4000) {
            AR_Message(AR_error ? "No se ha podido leer."
                                : "El fichero es demasiado largo.");
            size = 0;
            doc_path[0] = 0;            /* para no guardar encima */
        }
        text[size] = 0;
    }
```

```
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
| `unsigned char AR_FileExists(const char *path)` | 1 si existe. 0: no existe (`AR_error` es `AR_ERR_NOT_FOUND`), o no se ha podido mirar (otro error) |
| `unsigned char AR_DeleteFile(const char *path)` | Lo borra. También borra una carpeta, si está vacía. Devuelve un error |
| `unsigned char AR_RenameFile(const char *path, const char *name)` | Le cambia el nombre: `name`, sin la carpeta |
| `unsigned char AR_MakeFolder(const char *path)` | Crea una carpeta. `AR_ERR_EXISTS`: ya hay algo con ese nombre |
| `unsigned char AR_FindFirst(const char *pattern, unsigned char attributes, AR_FileInfo *info)` | Busca el primer fichero de una carpeta |
| `unsigned char AR_FindNext(AR_FileInfo *info)` | El siguiente. `AR_ERR_NOT_FOUND`: no hay más |
| `unsigned char AR_GetFolder(char *path)` | La carpeta de ARdesk, con la barra final: 64 bytes |
| `unsigned char AR_GetProgramFolder(char *path)` | La carpeta del programa, con la barra final: 64 bytes. Es el sitio de sus ficheros |
| `unsigned char AR_GetDosError(void)` | El número de MSX-DOS 2 del último error de un fichero. No lo cambian `AR_MakeFolder` ni `AR_OpenNext` |

```
    for (e = AR_FindFirst("A:\\*.TXT", 0, &info); !e; e = AR_FindNext(&info))
        add_name(info.name, info.size);
```

`attributes` indica qué más se busca, además de los ficheros normales: `AR_A_FOLDER` (carpetas), `AR_A_HIDDEN` (ocultos), `AR_A_SYSTEM` (del sistema). En `info` están `name`, `size`, `attributes` (también con `AR_A_READ_ONLY`, solo de lectura), `date` y `time`. La fecha se lee con `AR_DAY(date)`, `AR_MONTH(date)` y `AR_YEAR(date)`, y la hora, con `AR_HOUR(time)` y `AR_MINUTE(time)`. Con `AR_A_FOLDER`, en una subcarpeta salen también `.` (ella misma) y `..` (la de arriba): sálteselas al recorrer carpetas.

<a id="imprimir"></a>

## Imprimir

<a id="impresora"></a>

### Una lista de líneas

Una función del programa escribe el documento línea a línea. ARdesk lo imprime mientras el usuario sigue trabajando, con la impresora que tenga elegida.

```
static unsigned char printed;

static void print_list(void)
{
    printed = 0;
    if (AR_PrintOpen("Lista"))
        return;
    AR_PrintLine("La compra", AR_PRINT_BOLD + AR_PRINT_CENTER);
    if (AR_PrintLine("Pan", 0))
        AR_PrintCancel();                   /* el disco, lleno... */
    else if (!AR_PrintClose())
        printed = 1;
}

static void print_now(void)                 /* la opción Imprimir */
{
    print_list();
    if (!printed)
        AR_Message("No se ha podido imprimir.");
}
```

| Función | Qué hace |
|---|---|
| `unsigned char AR_PrintOpen(const char *name)` | Empieza un trabajo. El nombre es el que se ve en la cola; 0, sin él |
| `unsigned char AR_PrintLine(const char *text, unsigned char format)` | Una línea: 200 letras como máximo |
| `unsigned char AR_PrintPage(void)` | Pasa a otra hoja |
| `unsigned char AR_PrintClose(void)` | Termina, y empieza a imprimirse |
| `unsigned char AR_PrintCancel(void)` | Lo anula: no se imprime nada |

Si una función devuelve un error, anule el trabajo con `AR_PrintCancel`: hasta que se cierra o se anula no se puede empezar otro. Sin un trabajo empezado, las demás devuelven `AR_ERR_SERVICE`.

El formato de una línea es 0 o la suma de `AR_PRINT_BOLD` (negrita), `AR_PRINT_ITALIC` (cursiva), `AR_PRINT_UNDERLINE` (subrayada) y una colocación: `AR_PRINT_CENTER` (centrada), `AR_PRINT_RIGHT` (a la derecha) o `AR_PRINT_JUSTIFY` (justificada).

<a id="imprimir-dibujos"></a>

### Dibujos e imágenes

Se ponen entre las líneas, entre `AR_PrintOpen` y `AR_PrintClose`:

```
static void print_pictures(void)
{
    if (AR_PrintOpen("Dibujos"))
        return;
    AR_PrintLine("El dibujo", 0);
    AR_PrintPicture(picture, 0, 0, 160, 64, 20);    /* una imagen del programa */
    AR_PrintLine("La foto", 0);
    AR_PrintImage(photo_path, 160, 64, 20);         /* la de un fichero */
    AR_PrintClose();
}
```

| Función | Qué hace |
|---|---|
| `unsigned int AR_PrintWidth(void)` | Las columnas que caben a lo ancho del papel. 0: un error |
| `unsigned char AR_PrintPicture(unsigned char picture, unsigned int x, unsigned int y, unsigned int width, unsigned int height, unsigned int left)` | Una parte de una imagen del programa (ver [Las imágenes](#imagenes)), con una columna por punto, a `left` columnas del margen. Lo que no cabe a la derecha del papel se recorta. La parte tiene que estar dentro de la imagen |
| `unsigned char AR_PrintImage(const char *path, unsigned int width, unsigned int height, unsigned int left)` | La imagen de un fichero, ajustada a ese ancho y ese alto. Sale en color en un PDF, en la vista previa y en una impresora Wi-Fi |

Mientras se imprime, `AR_PrintImage` necesita sitio para una imagen de ese tamaño: en ARdesk, 80 líneas como máximo (ver [Cuánto cabe](#sitio-imagenes)). Si no lo hay, devuelve un error y el documento sigue sin ella.

<a id="vista-previa"></a>

### Vista previa, PDF y móvil

La misma función que imprime sirve también para esto:

```
    if (AR_PrintPreview(print_list, "Lista"))
        AR_Message("No se puede ver.");
```

| Función | Qué hace |
|---|---|
| `unsigned char AR_PrintPreview(AR_Function print, const char *name)` | Abre una ventana con las hojas, y con botones para ampliar, imprimir, guardar en PDF o enviar al móvil. `name`: el nombre del documento, para su PDF |
| `unsigned char AR_PrintToPdf(AR_Function print, const char *path)` | Hace un PDF |
| `unsigned char AR_PrintToPhone(AR_Function print, unsigned char paper)` | Envía un PDF al móvil del usuario. `paper` 1: el móvil, además, lo imprime. ARdesk muestra los avisos |

- `AR_PrintPreview` vuelve en cuanto la ventana está abierta. La cierra el usuario.
- La función hace un documento, con un `AR_PrintOpen` y un `AR_PrintClose`. Si no imprime nada, el error es `AR_ERR_FILE`.
- Todo lo de este capítulo necesita que el programa se haya abierto desde el escritorio.

<a id="datos"></a>

## Portapapeles, sonido y memoria

<a id="portapapeles"></a>

### El portapapeles

Guarda un texto, y es el mismo para todos los programas.

| Función | Qué hace |
|---|---|
| `unsigned int AR_ClipboardSize(void)` | Las letras que tiene; 0, vacío |
| `unsigned char AR_SetClipboard(const char *text, unsigned int size)` | Copia un texto: 16381 letras como máximo |
| `unsigned int AR_GetClipboard(char *text, unsigned int max)` | Lo pega en `text`: hasta `max` letras y un 0. Devuelve las letras |

<a id="sonido"></a>

### El sonido

Un sonido cada vez. Baja y se apaga solo, mientras el programa sigue:

```
    AR_Sound(440, 5);               /* un la, medio segundo */
```

| Función | Qué hace |
|---|---|
| `void AR_Sound(unsigned int hertz, unsigned char tenths)` | Una nota: su frecuencia, de 28 en adelante, y cuánto dura, en décimas de segundo (93 como máximo) |
| `void AR_Noise(unsigned char tenths)` | Un ruido: un golpe, una explosión |
| `void AR_Silence(void)` | Silencio, ahora |

Para una música, use otra librería: ver [Con otras librerías](#otras).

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

<a id="red"></a>

## La red

Una conexión TCP a la vez, con la red que tenga el MSX. El programa pone `AR_NETWORK` en `AR_PROGRAM`.

```
static char answer[512];
static unsigned char asking;                /* esperando la respuesta */

static void ask(void)                       /* un botón */
{
    static const char question[] = "GET / HTTP/1.0\r\nHost: example.com\r\n\r\n";

    if (!AR_NetConnect("example.com", 80) &&
        !AR_NetSend(question, sizeof(question) - 1)) {
        asking = 1;
        return;
    }
    AR_Message(AR_error == AR_ERR_NET ? "No hay red." :
               AR_error == AR_ERR_HOST ? "No contesta." : "No se ha podido preguntar.");
}

static void listen(void)                    /* .frame: lo que va llegando */
{
    unsigned int n;

    if (!asking)
        return;
    n = AR_NetReceive(answer, sizeof(answer));
    if (n)
        got += n;
    else if (AR_error == AR_ERR_CLOSED) {   /* ha acabado */
        AR_NetClose();
        asking = 0;
    }
}
```

| Función | Qué hace |
|---|---|
| `unsigned char AR_NetConnect(const char *host, unsigned int port)` | Conecta con un nombre o una IP. Espera la respuesta: normalmente, 10 segundos como máximo; con una tarjeta de red sin cable, hasta unos 25. `AR_ERR_NET`: no hay red. `AR_ERR_HOST`: no contesta, o el nombre tiene más de 63 letras |
| `unsigned char AR_NetListen(unsigned int port)` | Espera a que otro ordenador se conecte. Vuelve en el momento: se mira con `AR_NetStatus` |
| `unsigned char AR_NetStatus(void)` | `AR_NET_WAITING`, esperando; `AR_NET_OPEN`, conectado; `AR_NET_CLOSED`, sin conexión: el otro lado la ha cerrado, aunque puede quedar algo por leer |
| `unsigned char AR_NetSend(const void *data, unsigned int size)` | Envía. Devuelve un error |
| `unsigned int AR_NetReceive(void *buffer, unsigned int max)` | Lo que ha llegado ya, hasta `max` bytes, sin esperar. 0: nada todavía o, si `AR_error` es `AR_ERR_CLOSED`, el otro lado ha cerrado |
| `void AR_NetClose(void)` | Cierra la conexión. Al terminar el programa se cierra sola |
| `unsigned char AR_NetAddress(char *text)` | La IP de este MSX, como texto: 16 bytes |

Los datos pueden llegar en trozos de cualquier tamaño: siga leyendo hasta tener todos los que espera, o hasta `AR_ERR_CLOSED`. No hay conexiones seguras (`https`).

<a id="dos-versiones"></a>

## Un programa para las dos versiones

|  | ARdesk | ARdesk HD |
|---|---|---|
| Pantalla | 512 x 212, puntos el doble de altos que de anchos | 640 x 480, puntos casi cuadrados |
| Colores | 4 (16 con V9968 o V9990) | 16 |
| Letra | 8 puntos de alto; cada letra tiene su ancho | 15 puntos de alto; cada letra tiene su ancho |
| Fondo de la ventana (`AR_C_WINDOW`) | Blanco | Gris |

Para que el mismo programa quede bien en las dos:

1. Ponga `AR_CLASSIC + AR_HD` en `AR_PROGRAM`.
2. Haga la ventana de 512 x 212 como máximo, o elija el tamaño con `AR_IsHD()` antes de abrirla.
3. Coloque los controles y las listas con las medidas de `AR_screen` y de `AR_inside`, no con números fijos.
4. Mida los textos con `AR_TextWidth`.
5. Use los colores de la interfaz, salvo en los dibujos.
6. Elija el tamaño de las imágenes con `AR_IsHD()`: en ARdesk caben menos (ver [Cuánto cabe](#sitio-imagenes)).
7. Lo del capítulo [Solo en ARdesk HD](#solo-hd), solo si `AR_IsHD()` es 1.

![El primer programa en ARdesk HD](img/hellohd.png)

*El primer programa en ARdesk HD*

La función `draw` es el sitio para colocar los controles, porque se dibujan después:

```
static AR_Control ok_form[] = {
    AR_FORM,
    AR_CTL_DEFAULT(8, 0, 80, "Aceptar", AR_Quit),
    AR_FORM_END
};

static void draw_sizes(void)
{
    ok_form[1].y = AR_inside.height - AR_screen.control_height - 8;
    AR_DrawFrame(AR_C_FRAME, 8, 8, AR_inside.width - 16, ok_form[1].y - 16);
}

static AR_Window sizes_window = {               /* (sin const) */
    .title = "A medida", .width = 240, .height = 120,
    .draw = draw_sizes, .form = ok_form
};

static void open_sized(void)
{
    if (AR_IsHD())
        sizes_window.height = 200;
    AR_Run(&sizes_window);
}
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

Se preparan al empezar, antes de abrir la ventana:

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

La función `draw` de la ventana dibuja el fondo y las figuras. Para moverlas, por ejemplo en `frame`, se cambian sus posiciones y se llama una vez:

```
static void draw_ships(void)                    /* .draw */
{
    AR_DrawPicture(field, 0, 0, ships.x, ships.y, 200, 100);
    AR_ShowSprites(field, &ships);
}

static void move_ships(void)                    /* .frame */
{
    ships.sprite[0].x += 2;
    ships.sprite[1].y--;
    AR_DrawSprites(field, &ships);
}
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
- Después de cambiar posiciones, llame a `AR_DrawSprites` en la misma función.
- Para quitar figuras, póngalas en `AR_SPRITE_OFF` y llame a `AR_DrawSprites`; después se puede bajar `count`. Haga lo mismo antes de cambiar `width` o `height` por otros menores.
- Lo que tenga que quedarse en el fondo (un disparo, una ficha comida) se pinta en su imagen con `AR_DrawInto`. Para que se vea en el momento, dibújelo también en la ventana, o llame a `AR_Redraw`.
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

Los colores cambian en toda la pantalla mientras la ventana está arriba, también en el escritorio y en la interfaz. Al pasar a otra ventana o al cerrarla vuelven los de ARdesk. Deje bien visibles `AR_BLACK`, `AR_WHITE` y los grises: con ellos se dibujan las ventanas.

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

En `AR_DrawTextColor` hay además un estilo, `AR_EACH_8`, que se puede sumar a `AR_BOLD`: la letra de las ventanas, cada una en 8 puntos, para que las columnas queden alineadas. Es una sola línea y no pinta el fondo.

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
- `AR_DOUBLE`, sumado al color en `AR_DrawLine` o `AR_DO_LINE`, hace la raya de 2 puntos de alto.

Los iconos: `AR_ICON_PROGRAM`, `AR_ICON_FOLDER`, `AR_ICON_TEXT`, `AR_ICON_HARD_DISK`, `AR_ICON_TRASH`, `AR_ICON_FLOPPY`, `AR_ICON_RAM_DISK`, `AR_ICON_BATCH`, `AR_ICON_PICTURE`, `AR_ICON_ARD`, `AR_ICON_DOCUMENT`, `AR_ICON_ROM`, `AR_ICON_BASIC`, `AR_ICON_DISK_IMAGE`, `AR_ICON_AREDIT`, `AR_ICON_PRINTER`, `AR_ICON_SHEET`, `AR_ICON_ARCALC`, `AR_ICON_APPLICATIONS`, `AR_ICON_INTERNET`, `AR_ICON_GAMES`, `AR_ICON_ARPAINT`, `AR_ICON_ARTERM`, `AR_ICON_MINES`, `AR_ICON_PACMAN`, `AR_ICON_INVADERS`, `AR_ICON_ARIRC`, `AR_ICON_MAIL`, `AR_ICON_FLEET`, `AR_ICON_WEB` y `AR_ICON_UTILITIES`.

<a id="hd-arrastrar"></a>

### Arrastrar algo

Con el botón del ratón pulsado, un contorno sigue al puntero hasta que se suelta:

```
static AR_Rect piece = { 20, 20, 32, 32 };      /* x, y, ancho, alto */

static void draw_piece(void)                    /* .draw */
{
    AR_FillRect(AR_RED, piece.x, piece.y, piece.width, piece.height);
}

static void drag_piece(void)                    /* .click */
{
    if (AR_event.x >= piece.x && AR_event.x < piece.x + piece.width
        && AR_event.y >= piece.y && AR_event.y < piece.y + piece.height
        && AR_DragBox(&piece, 1))
        AR_Redraw();
}
```

| Función | Qué hace |
|---|---|
| `unsigned char AR_DragBox(AR_Rect *rect, unsigned char button)` | Se llama en la función del clic. `button`: 1, el izquierdo; 2, el derecho. Devuelve 1 si se ha movido, y `x` e `y` son ya los nuevos; 0, si solo ha sido un clic |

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
- Entre las dos llamadas no use las funciones que dibujan o abren avisos, ni `AR_Update`, `AR_Working` o `AR_WaitKey`. El teclado se lee con las de la BIOS o con las de otra librería.
- Después de `AR_ReturnScreen`, ARdesk dibuja otra vez las ventanas, con su función `draw`.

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

Un programa cumple las normas de [Normas de un programa](start.es.md#lista-normas) y, en C, también estas:

1. Haga corta cada función del programa: mientras se ejecuta, ARdesk espera. En un trabajo largo, `AR_Working`, pero nunca con un fichero a medio grabar (ver [Trabajos largos](#largos)).
2. No llame a la librería desde las funciones `text` y `check` de una lista.
3. Declare `static` las tablas y los textos largos (ver [La memoria](#memoria)).
4. Si usa el sonido de otra librería, déjelo en silencio antes de terminar.

<a id="limites"></a>

### Límites

|  | Como máximo |
|---|---|
| El programa con sus variables | Algo menos de 48 KB (0100h a BFFFh) |
| Ventanas | 8 |
| Ventanas con menús | 1 a la vez |
| Menús, y opciones en cada uno | 8 y 14 |
| Interruptores de menú | 16 |
| Controles en una ventana | 16 |
| Ancho de cada botón de `AR_CTL_SEGMENTS` | 255 |
| Letras en un campo | 63 |
| Columnas en una lista | 8 |
| Pestañas | 16 |
| Funciones de `AR_Every` | 4, de 3000 décimas de segundo |
| Lo guardado para deshacer | 16 KB |
| Letras en `AR_DrawText` | 120 |
| Letras en `AR_LetterAt` | 120 |
| Letras en `AR_DrawFixed` | 80 |
| Letras en `AR_DrawFixedColors` | 255 |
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
| La ruta de un fichero, o de una carpeta | 63 letras |
| El programa y el fichero de `AR_OpenNext` | 78 letras |
| Letras en `AR_PrintLine` | 200 |
| Portapapeles | 16381 letras |
| Un sonido de `AR_Sound` | 9,3 segundos |
| Conexiones de red | 1 a la vez |

<a id="fallos"></a>

### Si algo falla

| Lo que ocurre | Causa |
|---|---|
| «SDCC? It must be in the PATH», al compilar | El sistema no encuentra el compilador: instale SDCC y añada su carpeta `bin` al PATH. Abra de nuevo la línea de órdenes |
| «too big. The program and its variables must end before C000h», al compilar, o «This program is too big», al abrirlo | El programa y sus variables pasan de BFFFh. Pase las tablas grandes a un bloque |
| «This program needs ARdesk 2.0» | Se ha abierto fuera de ARdesk |
| El programa no sale en el grupo de ARdesk HD | Falta `AR_HD` en `AR_PROGRAM` |
| Se cuelga al entrar en una función | Una tabla grande dentro de ella: declárela `static` |
| Los datos cambian, pero la ventana no | Falta `AR_Redraw` después de cambiarlos |
| Un control no hace nada | Su función es 0, o falta `.form` en la ventana |
| Un texto de una tabla sale mal | Con SDCC 3.6.0, un texto puesto directamente en un campo `void *`: declárelo antes en su propia tabla de letras |
| El compilador rechaza `{ texto[1], 40 }` en un `AR_Field` («pointer types incompatible» o «not a constant expression») | `texto` es una tabla de dos dimensiones: escriba `&texto[1][0]` |
| El enlazador avisa de que faltan `__mulint` u otros nombres parecidos | Falta la librería de SDCC para el Z80: revise su instalación |
| El enlazador avisa de que falta `_sprintf` | La librería de SDCC para el Z80 está modificada (se hace a veces para Fusion-C): añada `fusion.lib` o instale la original. Ver [SDCC y Fusion-C](start.es.md#fusionc) |
| Se ha modificado la librería y nada cambia | Compílela de nuevo con `buildlib.bat` o `buildlib.sh` |
