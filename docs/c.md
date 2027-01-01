# Programming in C

[ARdesk SDK](../README.md) · [Español](c.es.md)

The library for making ARdesk programs in C, with the SDCC compiler: every function, its limits and its rules.

## Chapters

1. [Programming ARdesk in C](#intro)
2. [Compiling a program](#primero)
3. [The program](#programa)
4. [The window and its functions](#ventanas)
5. [The menus](#menus)
6. [The controls](#controles)
7. [Lists and tabs](#listas)
8. [Alerts and dialogs](#avisos)
9. [The program in other languages](#idiomas)
10. [Undo and redo](#deshacer)
11. [Drawing](#dibujar)
12. [The pictures](#imagenes)
13. [The files](#ficheros)
14. [Printing](#imprimir)
15. [Clipboard, sound and memory](#datos)
16. [The network](#red)
17. [One program for both versions](#dos-versiones)
18. [Only on ARdesk HD](#solo-hd)
19. [With other libraries](#otras)
20. [Rules and limits](#normas)

<a id="intro"></a>

## Programming ARdesk in C

This manual describes the ARdesk C library: windows, menus, controls, lists, alerts, drawing, files, clipboard, printer, sound, network and memory. It is intended for people who can program in C; no knowledge of Z80 assembly language or of the system calls is needed.

The program describes its window and has a function for each thing: drawing, a click, a menu option. The library opens the window, attends to the user and calls each function when it is its turn.

Read [Programming: getting started](start.md) first: what an ARdesk program is, what is needed, the first program, the rules and the licence.

A program made with the library works on ARdesk and on ARdesk HD with the same .ARP file (see [One program for both versions](#dos-versiones)).

<a id="carpeta"></a>

### The C folder

| File or folder | Contents |
|---|---|
| `include` | `ardesk.h`, with every function, and `ardesk_icon.h`, to draw the icon |
| `lib` | The compiled library: `ardesk.lib` and `crt0.rel` |
| `src` | The source of the library |
| `examples` | The examples, `hello`, `tasks` and `puzzle` |
| `arcc.bat`, `arcc.sh` | They compile a program (Windows; Linux and Mac) |
| `buildlib.bat`, `buildlib.sh` | They compile the library again. Only needed after changing it |

<a id="nombres"></a>

### The names

Every name in the library starts with `AR_` (the internal ones, with `_ar_`), so that they do not clash with those of the program or of other libraries.

<a id="primero"></a>

## Compiling a program

<a id="minimo"></a>

### A minimal program

```
#include "ardesk.h"

AR_PROGRAM("My program", AR_CLASSIC + AR_HD);

static void draw(void)
{
    AR_DrawText(16, 16, "Hello");
}

static const AR_Window window = {
    .title = "My program",
    .width = 240,
    .height = 80,
    .draw = draw
};

void main(void)
{
    AR_Run(&window);
}
```

- `AR_PROGRAM` sets the name of the program and the versions of ARdesk it is for.
- `window` describes the window: its title, its size and the functions of the program. It does not have what is left out.
- `draw` draws the inside of the window. ARdesk calls it whenever it is needed: when the window opens, or when another one stops covering it.
- `AR_Run` opens the window and attends to the user until it is closed. Returning from `main` goes back to the desktop.

The window is closed with its close box or with ESC. To put it on ARdesk, see [Putting it on ARdesk](start.md#poner).

<a id="nuevo"></a>

### From the command line

In the `C` folder:

```
arcc.bat MYPROG.ARP one.c two.c
sh arcc.sh MYPROG.ARP one.c two.c
```

`arcc.bat` is for Windows and `arcc.sh`, for Linux and Mac. The most common errors are in [If something fails](#fallos).

- The first name is that of the program; after it come its `.c` files and, if there are any, other libraries (`.rel` or `.lib`).
- The `SDCC_FLAGS` variable adds options when compiling (for example, `-Ifolder` or `--opt-code-size`), and `SDCC_LINK`, when linking.
- A folder is left next to the program, `tmp-MYPROG`, with what the compiler makes. The `.map` file gives the address of each function and each variable.

Only the functions of the library that are used go into the program.

<a id="tasks"></a>

### The tasks example

`examples\tasks` is a complete program, a to-do list: menus, a field to write in, a list with check boxes, open and save, the clipboard and the printer. It is compiled in the same way as `hello`.

![The tasks example](img/tasks.png)

*The tasks example*

<a id="puzzle"></a>

### The puzzle example

`examples\puzzle` is a puzzle with a picture: the one of the program, or a file that the user chooses. It shows how to keep a picture, how to draw its parts and how to choose the size of the window in each version.

![The puzzle example](img/puzzle.png)

*The puzzle example*

<a id="programa"></a>

## The program

<a id="nombre"></a>

### The name and the versions

`AR_PROGRAM(name, versions)` is written only once, in one of the `.c` files, outside the functions. The name has 12 letters at most. The versions are added together:

| Value | Meaning |
|---|---|
| `AR_CLASSIC` | For ARdesk. Always present |
| `AR_HD` | Also for ARdesk HD |
| `AR_NETWORK` | It needs the network |
| `AR_FULLSCREEN` | It takes over the whole screen |
| `AR_NO_V9990` | It does not work on the screen of a V9990: with one, ARdesk does not show it in its group |

Without `AR_FULLSCREEN`, the program is one more window on the desktop. This is recommended (see [Window or full screen](start.md#ventana-pantalla)).

> **Note:** A program that draws only with the library works with every card: do not give it `AR_NO_V9990`. It is for one that writes by itself in the video memory of the V9938.

<a id="icono"></a>

### The icon

The icon is drawn in the source, with 20 rows of `AR_ROW` and the dots in groups of 4. The letters for each colour are in [The icon](start.md#icono). Without it, the program appears with the general icon.

```
#include "ardesk_icon.h"

AR_ICON = {
    AR_ROW(____,____,____,____,____,____,____,____),
    AR_ROW(____,XXXX,XXXX,XXXX,XXXX,XXXX,X___,____),
    AR_ROW(____,XOOO,OOOO,OOOO,OOOO,OOOO,XX__,____),
    /* ... up to 20 rows */
};
```

<a id="cabecera"></a>

### The name in several languages

To give the name in several languages, the complete header is written instead of `AR_PROGRAM`:

```
const __at (0x0000) AR_Info AR_info = {
    { 'A', 'R', 'D', 'P' }, 1,
    AR_CLASSIC + AR_HD,             /* the versions */
    0,
    0,                              /* memory, in 16 KB segments */
    128,                            /* its place in the group */
    0, { 0, 0, 0, 0, 0, 0 },
    "",
    { "Tareas", "Tasks", "", "" }   /* Spanish, English, Galician, Basque */
};
```

An empty name in Galician or Basque leaves the Spanish one; the other languages use the English one. The place goes from 0 (the first) to 255; 128 is the usual one.

<a id="documento"></a>

### The document

When ARdesk opens the program with a document, the path of the document is at address 0080h when `main` starts: a byte with its length and then the text. Copy it before calling other functions:

```
char path[64];              /* the path, or "" */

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

For ARdesk to open the files of a type with the program, add a line to `ASOCIA.TXT`, a text file in ARdesk's folder (if it is not there, create it): the extension and the program, with its path:

```
TSK C:\TASKS\TASKS.ARP
```

<a id="siguiente"></a>

### Opening another program at the end

`AR_OpenNext` tells which program ARdesk opens when this one ends, and the file it gives it:

```
static void edit_notes(void)
{
    if (!AR_OpenNext("APLICAC\\AREDIT.ARP", notes_path))
        AR_Quit();
}
```

The program is given with its folder, starting from ARdesk's; the file, with its complete path, or 0 if there is none. 79 letters at most; with a file, 78 between the two. `AR_ERR_NAME`: they do not fit.

<a id="memoria"></a>

### The memory

- The program and its variables take from 0100h to BFFFh: a little less than 48 KB. If it does not fit, an alert is shown when opening it and the desktop comes back.
- The variables are initialized: to 0 or with their value.
- **The stack is small** (it is the system's, which uses it too). Arrays and long texts are declared `static` or outside the functions, not inside them.
- Do not use `malloc`: use fixed arrays or a block (see [Big data: the blocks](#bloques)).

<a id="errores"></a>

### The errors

The functions that "return an error" give 0 (`AR_OK`) if everything went well, or one of these values. That of the last function is also in the variable `AR_error`.

| Value | Name | Meaning |
|---|---|---|
| 0 | `AR_OK` | No error |
| 1 | `AR_ERR_SERVICE` | This version of ARdesk does not have it |
| 2 | `AR_ERR_MEMORY` | No memory left, or it does not fit |
| 3 | `AR_ERR_FILE` | Another disk error, or the file is not of the expected type |
| 4 | `AR_ERR_NOT_FOUND` | It does not exist |
| 5 | `AR_ERR_DISK_FULL` | The disk is full |
| 6 | `AR_ERR_END` | End of the file |
| 7 | `AR_ERR_DISK` | No disk, write protected... |
| 8 | `AR_ERR_EXISTS` | It already exists |
| 9 | `AR_ERR_NAME` | The name, the path or the drive is not valid |
| 10 | `AR_ERR_NET` | There is no network |
| 11 | `AR_ERR_HOST` | The other computer does not answer |
| 12 | `AR_ERR_CLOSED` | The connection is closed |

<a id="textos"></a>

### The texts

The texts end with 0 and use the MSX characters. Accented letters are written with their code, in octal, after a backslash: `"Informaci\242n"`.

| Letter | Code | Letter | Code | Letter | Code |
|---|---|---|---|---|---|
| á | `\240` | é | `\202` | í | `\241` |
| ó | `\242` | ú | `\243` | ü | `\201` |
| ñ | `\244` | Ñ | `\245` | ç | `\207` |
| ¿ | `\250` | ¡ | `\255` | É | `\220` |

The MSX does not have the other accented capital letters: they are written without the accent.

<a id="sistema"></a>

### The system

| Function | What it does |
|---|---|
| `unsigned char AR_IsHD(void)` | 1 on ARdesk HD, 0 on ARdesk |
| `unsigned char AR_GetVersion(void)` | The version of the system: 8, ARdesk 2.0; 9 or more, ARdesk shows the errors of `AR_ChooseFile`. It does not tell whether a program can be minimized |
| `unsigned char AR_GetLanguage(void)` | The language chosen: 0 Spanish, 1 English, 2 Galician, 3 Basque, 4 German, 5 Dutch, 6 Catalan, 7 French, 8 Portuguese |
| `void AR_GetTime(AR_Time *time)` | The date and the time of the MSX |
| `unsigned char AR_OpenNext(const char *program, const char *file)` | The program that is opened when this one ends. It returns an error |
| `void AR_Exit(void)` | Goes back to ARdesk at once, from anywhere in the program. It does not return. The usual way is `AR_Quit` |

`AR_Time` has `year`, `month`, `day`, `weekday` (from 0, Sunday, to 6, Saturday), `hour`, `minute` and `second`.

The variable `AR_screen` has the measures of the screen:

| Field | Contents |
|---|---|
| `width`, `height` | Width and height of the screen |
| `menu_height` | Height of the menu bar |
| `control_height` | Height of a control |
| `row_height` | Height of a row of a list |
| `scroll_width` | Width of the scroll bar of a list |
| `tab_height` | Height of the tabs |
| `char_width`, `char_height` | Measures of a letter |
| `colors` | Colours of the screen: 4 or 16 |
| `fixed_width`, `fixed_height` | Measures of the 80-column letter |

<a id="ventanas"></a>

## The window and its functions

<a id="describir"></a>

### Describing a window

```
static unsigned char points;

static void draw_points(void)
{
    static char text[] = "Points: 0";

    text[8] = '0' + points % 10;
    AR_DrawText(16, 16, text);
}

static void add_point(void)
{
    points++;
    AR_Redraw();                    /* draw again, now */
}

static const AR_Button buttons[] = {
    { "Add", add_point },
    { "Quit", AR_Quit },
    { 0, 0 }                        /* the end */
};

static const AR_Window points_window = {
    .title = "Points",
    .width = 240,
    .height = 100,
    .draw = draw_points,
    .click = add_point,
    .buttons = buttons,
    .status = "Click inside the window"
};
```

Each field is written with its name, in any order. Those left out are 0: the window does not have that part, or does not attend to that.

| Field | Contents |
|---|---|
| `title` | The title |
| `width`, `height` | The width and height of the whole window. The width is a multiple of 8 |
| `x`, `y` | The corner, in dots of the screen. 0 or left out: in the middle. `AR_EDGE`: at the edge. x is a multiple of 8 |
| `buttons` | A row of buttons under the title, each one with its function |
| `menus` | The menus: see [The menus](#menus) |
| `form` | The controls: see [The controls](#controles) |
| `list`, `tabs` | A list and some tabs: see [Lists and tabs](#listas) |
| `status` | The status line, at the bottom. `""`: empty |
| `parts` | Other parts, added together (below) |
| `background` | The colour of the background. 0: that of the windows. `AR_NO_BACKGROUND`: it is not filled, and `draw` draws all of it |
| `min_width`, `min_height` | The smallest size, if it can be resized |
| `v_total`, `v_view`, `v_pos` | The vertical bar: see [The scroll bars](#barras) |
| `h_total`, `h_view`, `h_pos` | The horizontal bar, in the same way |

And its functions, all of the form `void name(void)` (the type `AR_Function`):

| Field | When it is called | What is in `AR_event` |
|---|---|---|
| `draw` | The inside has to be drawn. The background is already filled; the controls, the lists and the tabs are drawn by themselves, afterwards |  |
| `click` | The left button of the mouse, outside the controls | `x`, `y`, from the inside of the window; `screen_x`, `screen_y`, on the screen |
| `right_click` | The right button, anywhere inside | The same |
| `key` | A key that is not for a field or a menu | `code`: see [The keys](#teclas) |
| `frame` | A frame of the screen has passed (1/50 or 1/60 of a second) and there is nothing else to attend to: to animate |  |
| `scroll` | The user has moved a scroll bar | `code`: 0 vertical, 1 horizontal; `value`: the new position |
| `close` | The user wants to close the window: see [Closing the window and ending](#cerrar) |  |
| `restore` | A program with `AR_FULLSCREEN` comes back from being minimized: see [Minimizing](#minimizar) |  |

`AR_event` is a variable of the library (of the type `AR_Event`) that tells what has happened. Read it in the function that ARdesk has just called.

The parts for `parts`:

| Part | Meaning |
|---|---|
| `AR_W_VSCROLL`, `AR_W_HSCROLL` | The scroll bars |
| `AR_W_RESIZE` | The user can resize it |
| `AR_W_FIXED` | The user cannot move it |
| `AR_W_NO_FRAME` | Without a frame |
| `AR_W_BUTTONS`, `AR_W_STATUS`, `AR_W_MENUS` | The room for the buttons, the status line or the menus, if they are added after opening it. With `buttons`, `status` or `menus` they are not needed |

> **Note:** The window, its texts and its arrays stay in the memory of the program and are read each time: declare them outside the functions, or `static`. If the window is not `const`, the program can change it while it is open (another function, another form) and call `AR_Redraw`.

<a id="redibujar"></a>

### Drawing when it is needed

- The function `draw` always draws the whole inside, with the data that the program has at that moment. ARdesk cuts what is not seen.
- When the data change, call `AR_Redraw`: it fills the background, calls `draw` and draws the controls, at once. If the window has another one on top, it is drawn as soon as it is its turn. Inside the `draw` function itself it does nothing.
- If only a small part changes, that part can be drawn directly, from any function.
- With `AR_W_RESIZE` and no scroll bars, the resize box is inside the window: do not draw in the 16 x 16 dots at the bottom right.
- `AR_inside` (of the type `AR_Rect`) has the measures of the inside of the window: `width` and `height`, what there is to draw in, and `x` and `y`, where it is on the screen. It is up to date whenever the window is the top one, also when the user changes the size.
- Inside `draw`, only draw: do not open windows or alerts, and do not call `AR_Update`, `AR_Working` or `AR_WaitKey`.

<a id="cerrar"></a>

### Closing the window and ending

Without a `close` function, the close box and ESC close the window. With it, the program decides: it can ask first, with `AR_AskSave` (see [Alerts and dialogs](#avisos)).

```
static void ask_and_quit(void)          /* .close, and the Quit option */
{
    if (changed)
        switch (AR_AskSave("NOTES.TXT")) {
        case AR_SAVE:
            if (!save_document())
                return;                 /* it has not been saved: go on */
            break;
        case AR_CANCEL:
            return;
        }
    AR_Quit();
}
```

- `AR_Quit` ends the program when the function that calls it is over. It can be put directly in a button or a menu.
- The program also ends when the user closes the first window, if it has no `close` function, and when the last one is closed.
- With a `key` function, ESC goes to it and does not close the window.

<a id="minimizar"></a>

### Minimizing

A program can be minimized since ARdesk 2.1, in the classic version (see [Minimizing](start.md#minimizar)). Meanwhile it does not run.

- **A program in a window** (without `AR_FULLSCREEN`) does not have to do anything: it comes back as it was.
- **A program with `AR_FULLSCREEN`** loses the pictures it keeps (see [The pictures](#imagenes)). If it uses them, it makes them again in the `restore` function of the window. The library puts back the menus and the windows, and then calls `draw`.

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
    .title = "Map", .width = 496, .height = 190,
    .draw = draw_map,
    .restore = make_map                 /* the same one as at the start */
};
```

In `restore` there is no need to free the pictures: ask for them again with `AR_NewPicture`. It may run inside `AR_Working`, `AR_Update` or `AR_WaitKey`. If the program has several windows open, that of each one is called.

On ARdesk 2.0 and on ARdesk HD there is no minimizing and `restore` does not run: the same program is good for all of them.

<a id="fun-ventanas"></a>

### The functions

| Function | What it does |
|---|---|
| `unsigned char AR_Run(const AR_Window *window)` | Opens the window and attends to the user until the program ends. 0: with those that are already open. It returns an error if it could not be opened |
| `void AR_Quit(void)` | Ends the program, when the function that calls it is over |
| `void AR_Redraw(void)` | Draws the inside of the window again, now |
| `unsigned char AR_OpenWindow(const AR_Window *window)` | Opens another window, on top, with its own functions. It returns its number, from 1 to 8. 0: it could not be opened (`AR_error`) |
| `unsigned char AR_CloseWindow(unsigned char window)` | Closes it. It returns an error. If it was the only one, the program ends, unless the same function opens another |
| `unsigned char AR_RedrawWindow(unsigned char window)` | Asks to draw another window, when it is its turn. 0: the whole screen |
| `unsigned char AR_SetTitle(unsigned char window, const char *title)` | Changes the title |
| `unsigned char AR_SetButtons(unsigned char window, const AR_Button *buttons)` | Changes the buttons. 0: none |
| `unsigned char AR_SetStatus(const char *text)` | Changes the status line. 0: empty. The text is not copied: it has to be `static` or outside the functions |
| `unsigned char AR_SetScroll(unsigned char window, const AR_Scroll *scroll)` | Changes the scroll bars |

In `AR_CloseWindow`, `AR_SetTitle`, `AR_SetButtons`, `AR_SetMenus` and `AR_SetScroll`, window 0 is the one whose function is running, also after opening another one. Use these functions, `AR_SetStatus` and `AR_Redraw` with the window already open: from its functions, not before `AR_Run`.

The windows of the program are closed when it ends.

<a id="barras"></a>

### The scroll bars

The program tells how much there is in total, how much is seen and the position, in the unit it prefers (rows, for example). When the user moves the bar, the `scroll` function gets the new position:

```
static unsigned int first;              /* the first row that is seen */

static void draw_rows(void)
{
    static char row[] = "Line 00";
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
    .title = "Rows", .width = 160, .height = 180,
    .draw = draw_rows,
    .scroll = move_rows,
    .parts = AR_W_VSCROLL,
    .v_total = 100,                     /* the rows there are */
    .v_view = 10                        /* those that are seen */
};
```

If what there is changes, give the new measures:

```
    static AR_Scroll scroll;

    scroll.v_total = rows;
    scroll.v_view = 10;
    scroll.v_pos = first;
    AR_SetScroll(0, &scroll);
```

<a id="teclas"></a>

### The keys

In the `key` function, `AR_event.code` is the letter, or one of these values:

| Name | Key | Name | Key |
|---|---|---|---|
| `AR_KEY_ENTER` | RETURN | `AR_KEY_ESC` | ESC |
| `AR_KEY_TAB` | TAB | `AR_KEY_BS` | BS |
| `AR_KEY_DEL` | DEL | `AR_KEY_HOME` | HOME |
| `AR_KEY_UP` | Cursor up | `AR_KEY_DOWN` | Cursor down |
| `AR_KEY_LEFT` | Cursor left | `AR_KEY_RIGHT` | Cursor right |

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

- The library attends to the shortcuts of the menus (`^S`): they do not reach `key`.
- In a window with controls, TAB, that goes to the next one, and RETURN when there is an `AR_CTL_DEFAULT` button, that presses it, do not reach it either.
- Without a mouse, the cursor keys with CTRL move the pointer, and SELECT is the click. The cursor keys on their own reach the program.
- The keys F1 to F10 write their text, letter by letter: they do not come as a key.

<a id="raton"></a>

### The mouse and the keys held down

| Function | What it does |
|---|---|
| `unsigned char AR_GetMouse(AR_Mouse *mouse)` | The mouse at this moment: `buttons` (1 left, 2 right, added together) and `x`, `y`, from the inside of the window. It returns the buttons |
| `unsigned char AR_GetModifiers(void)` | What is held down, added together: 1 SHIFT, 2 CTRL, 4 GRAPH, 16 CODE |

To follow the mouse while its button is held down:

```
static void paint(void)                 /* .click */
{
    AR_Mouse m;

    while (AR_GetMouse(&m) & 1)
        AR_FillRect(AR_BLACK, m.x, m.y, 4, 2);
}
```

<a id="cada"></a>

### From time to time

`AR_Every` calls a function every so many tenths of a second, while the user is not doing anything else:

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
    .title = "Clock", .width = 120, .height = 60, .draw = draw_clock
};

static void clock_program(void)
{
    AR_Every(10, draw_clock);           /* every second */
    AR_Run(&clock_window);
}
```

| Function | What it does |
|---|---|
| `unsigned char AR_Every(unsigned int tenths, AR_Function function)` | The function, every `tenths` tenths of a second (3000 at most). 0: not any more. Four functions at most; with more, `AR_ERR_MEMORY` |

- The function belongs to the window from which `AR_Every` is called, or to the first one if there is none yet. When that window is closed, it is over.
- With a menu open, or while the user moves a window, it waits.
- For an animation, use the `frame` function of the window.

<a id="largos"></a>

### Long work

While a function of the program is running, ARdesk attends to nobody. In long work, call `AR_Working` from time to time: it draws what is needed and tells whether the user wants to stop.

```
static unsigned int step;

static void long_work(void)
{
    AR_Wait(1);                         /* the wait pointer */
    for (step = 0; step != 1000; step++) {
        work(step);
        if (!AR_Working())              /* ESC, or the close box */
            break;
    }
    AR_Wait(0);
}
```

| Function | What it does |
|---|---|
| `unsigned char AR_Working(void)` | 1: go on. 0: the user has pressed ESC or the close box. After that it keeps giving 0 until the function is over. Anything else pressed meanwhile is lost |
| `void AR_Wait(unsigned char on)` | The wait pointer: 1, on; 0, off. It also goes away by itself when the program waits for the user again |

The function `draw` may run inside `AR_Working`: the data it draws have to be right at that moment.

> **Note:** Do not call `AR_Working` with a file half written. While it attends, the user can minimize the program or go back to the desktop, and the file is left unfinished. The same goes for `AR_Update`, `AR_WaitKey` and the functions of [Alerts and dialogs](#avisos). Write the whole file and close it first; to show that the program is working, `AR_Wait(1)`.

<a id="juegos"></a>

### A program with its own loop

A game can run the loop itself. Open the window with `AR_OpenWindow` and call `AR_Update` each time round:

```
static void game(void)
{
    if (!AR_OpenWindow(&points_window))
        return;
    while (AR_Update())
        move_all();
}
```

| Function | What it does |
|---|---|
| `unsigned char AR_Update(void)` | Attends to what has happened, without waiting, and calls the functions of the window. 0: the program has to end |
| `unsigned char AR_WaitKey(void)` | The same, until a key is pressed that is not for a field, a menu or the `key` function of the window. It returns the key. 0: the program has to end |

- Use `AR_WaitKey` in a window without a `key` function: with it, the keys belong to it.
- With a menu open, or while the user moves a window, `AR_Update` does not return: the game is paused.

<a id="menus"></a>

## The menus

Each option of a menu has its function:

```
static const AR_MenuItem file_items[] = {
    { "Open...", "^O", open_file, 0 },
    { "Save", "^S", save_file, AR_SWITCH(0) },
    AR_MENU_LINE,
    { "Quit", 0, AR_Quit, 0 },
    AR_MENU_END
};
static const AR_Menu menus[] = {
    { "File", file_items },
    { 0, 0 }
};

static const AR_Window menu_window = {
    .title = "With menus", .width = 240, .height = 100,
    .menus = menus
};
```

- Each option has its text, its shortcut (0, none), its function and its switch (0, it can always be chosen).
- The shortcut is shown at the right. With `"^S"`, CTRL+S chooses the option: nothing else is needed.
- `AR_MENU_LINE` is a line and `AR_MENU_END`, the end.
- At most, 8 menus of 14 options. Only one window at a time can have menus.

<a id="interruptores"></a>

### Options turned off and checked

There are 16 switches, from 0 to 15. An option with `AR_SWITCH(n)` follows the state of switch n. At the start, all of them are `AR_ON`.

| State | The option |
|---|---|
| `AR_OFF` | In grey: it cannot be chosen, not even with its shortcut |
| `AR_ON` | Normal |
| `AR_CHECKED` | With a mark in front |

```
    AR_SetSwitch(0, AR_OFF);        /* Save, in grey */
```

<a id="menu-edicion"></a>

### The Edit menu

The library has the Edit menu already made, in the user's language: Undo, Redo, Cut, Copy and Paste, with `^Z`, `^Y`, `^X`, `^C` and `^V`. It is added with `AR_EDIT_MENU`, and the one of the right button, with `AR_EditMenu`:

```
static char note[41];
static AR_Field note_field = { note, 40 };
static AR_Control note_form[] = {
    AR_FORM,
    AR_CTL_FIELD(16, 16, 200, &note_field, 0),
    AR_FORM_END
};
static const AR_Menu edit_menus[] = {
    { "File", file_items },
    AR_EDIT_MENU,
    { 0, 0 }
};

static const AR_Window note_window = {
    .title = "Note", .width = 240, .height = 100,
    .menus = edit_menus,
    .form = note_form,
    .right_click = AR_EditMenu
};
```

- Cut and Copy take the whole text of the field that gets the keys; Paste writes at its cursor the first line of what was copied, as much as fits.
- Undo and Redo need `AR_KeepForUndo`: see [Undo and redo](#deshacer). What is written in a field is not undone.
- A program that copies and pastes something else makes its own menu, with the same keys.

<a id="menu-lista"></a>

### A part that changes

A list of options that changes while the program runs, such as the latest documents:

```
static AR_MENU_ENTRIES(recent, 4) = { 0 };      /* 4 at most */

static void open_recent(void)
{
    chosen = AR_event.code;                     /* the number of the one chosen */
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

### The functions

| Function | What it does |
|---|---|
| `unsigned char AR_ContextMenu(const AR_MenuItem *items)` | Opens a menu next to the pointer: for the `right_click` function |
| `void AR_SetSwitch(unsigned char n, unsigned char state)` | Changes a switch |
| `unsigned char AR_SetMenus(unsigned char window, const AR_Menu *menus)` | Changes the menus of the window. 0: takes them away |
| `void AR_EditMenu(void)` | The Edit menu, next to the pointer |
| `void AR_Cut(void)` | Cuts the text of the field |
| `void AR_Copy(void)` | Copies it |
| `void AR_Paste(void)` | Pastes |

<a id="controles"></a>

## The controls

A window can have up to 16 controls: texts, buttons, check boxes, fields. They go in an array that starts with `AR_FORM` and ends with `AR_FORM_END`:

![Controls, a list, tabs and two ellipses](img/controls.png)

*Controls, a list, tabs and two ellipses*

```
static char user[21];
static AR_Field user_field = { user, 20 };      /* 20 letters and the 0 */
static unsigned char bold;

static void accept(void)
{
    AR_Message(user);
}

static AR_Control form[] = {
    AR_FORM,
    AR_CTL_LABEL(8, 8, "Name"),
    AR_CTL_FIELD(72, 8, 160, &user_field, 0),
    AR_CTL_CHECK(72, 32, "Bold", &bold, AR_Redraw),
    AR_CTL_DEFAULT(72, 56, 0, "OK", accept),
    AR_FORM_END
};

static const AR_Window form_window = {
    .title = "Controls", .width = 280, .height = 120,
    .form = form
};
```

The last thing of each control is its function (0, none): it is called when the control is pressed or changes; in a field, with each key.

The library draws them and attends to them. The controls are numbered from 1, by their order in the array: `form[1]` is the text "Name". If several share a function, `AR_event.value` tells which one it was.

<a id="tipos"></a>

### The types

| Control | What it is |
|---|---|
| `AR_CTL_LABEL(x, y, text)` | A text |
| `AR_CTL_BUTTON(x, y, width, text, function)` | A button. Width 0: that of its text |
| `AR_CTL_DEFAULT(x, y, width, text, function)` | The button that is also pressed with RETURN: one at most |
| `AR_CTL_CHECK(x, y, text, &value, function)` | A check box: the value is 0 or 1 |
| `AR_CTL_RADIO(x, y, text, &value, n, function)` | An option of a group: those that share the value. This is number n |
| `AR_CTL_FIELD(x, y, width, &field, function)` | A field to write in (an `AR_Field`) |
| `AR_CTL_CHOICE(x, y, width, texts, &value, n, function)` | A list that drops down. `texts`: an array of n texts, 16 at most |
| `AR_CTL_SEGMENTS(x, y, width, "One\0Two\0Three", &value, n, function)` | n buttons in a row, one of them selected. The width is that of each one, 255 at most |

- The values are `unsigned char` variables of the program: the library changes them, and the program reads them.
- x goes 4 by 4. Each control is `AR_screen.control_height` high.
- In `AR_CTL_SEGMENTS`, if a text starts with a digit, close the quotes before it: `"1\0" "2\0" "3"`.

<a id="campos"></a>

### The fields

An `AR_Field` has the text, the letters that fit (63 at most; the text takes one more, for the 0) and, if wanted, a filter: with `AR_DigitsOnly` only digits can be written.

```
static char age[4];
static AR_Field age_field = { age, 3, { 0 }, AR_DigitsOnly };
```

The field gets the letters, BS, DEL and the left and right cursor keys. CTRL with a letter, ESC and the up and down cursor keys are left for the program. The text can be changed at any time, within the letters that fit; after that, call `AR_DrawControl`. TAB goes to the next control.

<a id="fun-controles"></a>

### The functions

| Function | What it does |
|---|---|
| `unsigned char AR_DrawControl(AR_Control *form, unsigned char n)` | Draws a control: after changing its value |
| `unsigned char AR_SetFocus(AR_Control *form, unsigned char n)` | The control that gets the keys; 0, none. At the start, the first field |
| `unsigned char AR_DisableControl(AR_Control *form, unsigned char n, unsigned char off)` | 1: turns it off; 0: turns it on |

The place of a control can be changed in the `draw` function, which runs before they are drawn: `form[n].x`, `.y` and `.width`. A control with `AR_F_HIDDEN` in `.flags` is not seen; with `AR_F_DISABLED` it is turned off.

<a id="listas"></a>

## Lists and tabs

<a id="lista"></a>

### A list with columns

The list does not keep the data: it asks a function of the program for the text of each cell when it needs it.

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
    { 20, 100, 0, "Name" },                     /* x, width */
    { 128, 48, AR_RIGHT, "Size" },              /* to the right */
    AR_COLUMNS_END
};

static AR_List list = {
    .x = 8, .y = 8, .width = 216, .height = 80,
    .rows = 25,                                 /* how many rows there are */
    .selected = AR_NO_ROW,                      /* none selected */
    .columns = columns,
    .text = cell,
    .flags = AR_L_TITLES + AR_L_CHECKS,
    .check = check,
    .opened = show_name
};

static const AR_Window list_window = {
    .title = "A list", .width = 248, .height = 120,
    .list = &list
};
```

| Field | Contents |
|---|---|
| `x`, `y`, `width`, `height` | Where it is and its size. x goes 4 by 4 |
| `rows` | How many rows there are |
| `first`, `selected` | The first one that is seen and the selected one (`AR_NO_ROW`, none) |
| `columns` | The columns, 8 at most |
| `text` | The function that gives the text of a cell |
| `flags` | `AR_L_TITLES`: with the titles of the columns. `AR_L_CHECKS`: with a check box in each row |
| `check` | With `AR_L_CHECKS`: the function that gives the state of the check box of a row, and changes it when `toggle` is 1 |
| `next` | Another list in the same window. The keys are for the first one |

And the functions that tell what the user does. The row is in `AR_event.value`:

| Field | When it is called |
|---|---|
| `changed` | Another row is selected |
| `opened` | A double click on a row, or RETURN |
| `title` | A click on a title: the column is in `AR_event.code` |
| `checked` | A check box has changed |

> **Note:** The functions `text` and `check` have `AR_API` and cannot call the library. `AR_List` and `AR_Tabs` cannot be `const`: the system writes in them.

| Function | What it does |
|---|---|
| `unsigned char AR_RefreshList(AR_List *list)` | Draws the rows again: after changing `rows` or what they say. If there are fewer now, `first` and `selected` go to rows that exist |
| `unsigned char AR_SelectRow(AR_List *list, unsigned int row)` | Selects a row (or `AR_NO_ROW`) and leaves it in view |
| `unsigned char AR_DrawList(AR_List *list)` | Draws the whole list. `AR_Redraw` already does it |

<a id="pestanas"></a>

### The tabs

```
static const char * const tab_names[] = { "General", "Colour", "Network" };

static AR_Tabs tabs = {
    .width = 312, .count = 3, .names = tab_names,
    .changed = AR_Redraw
};

static void draw_tab(void)
{
    AR_DrawText(16, 32, tab_names[tabs.selected]);
}

static const AR_Window tabs_window = {
    .title = "Tabs", .width = 320, .height = 100,
    .draw = draw_tab,
    .tabs = &tabs
};
```

The `changed` function is called when the user chooses another one: `selected` is already the new one. The tabs, 16 at most, are `AR_screen.tab_height` high. With `AR_TABS_CLOSE` in `flags` they have a close box, which calls the `closed` function (the tab is in `AR_event.value`); with `AR_TABS_DISABLED` they are turned off. `marked` has a bit for each tab, to put a mark on it.

| Function | What it does |
|---|---|
| `unsigned char AR_DrawTabs(AR_Tabs *tabs)` | Draws the tabs: after changing their data |
| `unsigned char AR_SelectTab(AR_Tabs *tabs, unsigned char tab)` | Selects one |

<a id="avisos"></a>

## Alerts and dialogs

These functions wait for the user's answer and return with it.

```
static void delete_game(void)
{
    static const char * const yes_no[] = { "Yes", "No", 0 };

    if (AR_Alert("Delete the game?", yes_no) == 0) {
        deleted = 1;
        AR_Message("Deleted.");
    }
}
```

| Function | What it does |
|---|---|
| `unsigned char AR_Alert(const char *text, const char * const buttons[])` | An alert of 160 letters at most, with 1 to 3 buttons of 20 letters at most: a list of texts ending in 0. It returns the button, from 0; with ESC, the last one. `AR_FAILED`: it could not be shown |
| `unsigned char AR_Message(const char *text)` | An alert with an OK button, in the user's language |
| `unsigned char AR_AskText(const char *question, char *text, unsigned char max)` | Asks for a line of text. `text` has what is offered; `max` letters (60 at most) and a 0 fit in it. It returns 1, accepted, or 0 |
| `unsigned char AR_AskFileName(const char *question, char *name)` | Asks for a file name: 13 bytes |
| `unsigned char AR_AskReplace(const char *name)` | "It already exists": 1, replace it; 0, do not |
| `unsigned char AR_AskSave(const char *name)` | "There are unsaved changes": `AR_SAVE`, save; `AR_DISCARD`, do not save; `AR_CANCEL`, stay in the program |
| `unsigned char AR_ShowDialog(void *dialog)` | A dialog with several fields. It returns the button, or `AR_FAILED` |
| `unsigned char AR_About(const char *name)` | ARdesk's "About" window, with the name of the program |

`AR_AskReplace` and `AR_AskSave` are already in the user's language.

<a id="dialogo"></a>

### A dialog with fields

From 1 to 6 fields and from 1 to 3 buttons:

![A dialog](img/dialogen.png)

*A dialog*

```
static char player[11] = "Ana";
static unsigned char level, sound = 1;
static const char * const levels[] = { "Easy", "Hard" };
static const char * const ok_cancel[] = { "OK", "Cancel", 0 };

static AR_DIALOG(dialog, 3) = { "New game", ok_cancel, 3, {
    AR_DLG_TEXT("Name", player, 10),
    AR_DLG_OPTION("Level", &level, levels, 2),
    AR_DLG_CHECK("Sound", &sound)
} };

static void new_game(void)
{
    if (AR_ShowDialog(&dialog) == 0)
        games++;
}
```

| Field | What it is |
|---|---|
| `AR_DLG_TEXT(label, text, max)` | A line of text, of 60 letters at most |
| `AR_DLG_FILE_NAME(label, name)` | A file name: 13 bytes |
| `AR_DLG_OPTION(label, &value, texts, n)` | One option of n |
| `AR_DLG_CHECK(label, &value)` | A check box |

With the last button (or ESC) no value changes, if there is more than one button.

<a id="idiomas"></a>

## The program in other languages

The program is written in one language, and a text file has the others. It can be made on a PC (UTF-8) or on the MSX:

```
# The texts of the program
[es]
File=Archivo
Open...=Abrir...
One|Two|Three=Uno|Dos|Tres
[fr]
File=Fichier
Open...=Ouvrir...
```

- In square brackets goes the language of the lines that follow, or several: `[es gl]`. They are `es` Spanish, `en` English, `gl` Galician, `eu` Basque, `de` German, `nl` Dutch, `ca` Catalan, `fr` French and `pt` Portuguese.
- In each line, the text of the program, `=` and the translation. A new line is written `\n`. The lines that start with `#` are comments.
- To put an `=` in a text, or a `#` or a `[` at its beginning, write `\` before it: `1 \= one`. A `\`, twice: `A:\\`.
- The texts of `AR_CTL_SEGMENTS` go in a single line, separated by `|`, all of them in both parts.

The file is copied into the folder of the program and is loaded at the start, before opening the window:

```
static char texts[600];                 /* what one language takes */
```

```
    AR_LoadTexts("MYPROG.TXT", texts, sizeof(texts));
```

From then on, the library changes the texts of the windows, the menus, the buttons, the controls, the columns, the tabs, the alerts and the dialogs. What the program draws or writes goes through `AR_T`:

```
    AR_DrawText(16, 32, AR_T("Points"));
```

| Function | What it does |
|---|---|
| `unsigned char AR_LoadTexts(const char *file, char *texts, unsigned int size)` | Loads the texts of the user's language. Without a folder, the file is the one in the folder of the program. `AR_ERR_NOT_FOUND`: it is not there, and the program goes on in its language. `AR_ERR_MEMORY`: they did not all fit, and the others are shown as they are in the program |
| `const char *AR_T(const char *text)` | The translation of a text, or the same text if it has none |

- One language has to fit in `texts`: for each line, both texts and 4 more bytes; and 2 bytes at the end.
- A text that is not in the file is seen as it is in the program.
- The program and its text file are copied together. To give in several languages the name seen on the desktop, see [The name in several languages](#cabecera).

<a id="deshacer"></a>

## Undo and redo

Before changing a variable, keep it with `AR_KeepForUndo`:

```
static unsigned int total;
static char last[8] = "none";

static void add_ten(void)
{
    AR_KeepForUndo(&total, sizeof(total));      /* before changing them */
    AR_KeepForUndo(last, sizeof(last));
    total += 10;
    last[0] = 'N';
    AR_Redraw();
}
```

`AR_Undo` puts back what there was and draws the window again; `AR_Redo` goes back to what came later. With `AR_EDIT_MENU` they are already in the menu, with `^Z` and `^Y`: see [The Edit menu](#menu-edicion).

| Function | What it does |
|---|---|
| `unsigned char AR_KeepForUndo(void *data, unsigned int size)` | Keeps `size` bytes of a variable. With an error, all that was kept is forgotten: `AR_ERR_MEMORY`, it does not fit |
| `void AR_Undo(void)` | Undoes the last thing |
| `void AR_Redo(void)` | Does it again |
| `void AR_ForgetUndo(void)` | Forgets everything: when opening another document |

- All that is kept during the same call to a function of the program is undone at once.
- 16 KB fit in all; when they are full, the oldest is forgotten.
- It is for the variables of the program, not for what is in a block, a segment or a picture, or for what the user writes in a field.

<a id="dibujar"></a>

## Drawing

Drawing is done from the `draw` function of the window, or from any other. x and y start at the top left corner of the inside. What goes beyond it is cut.

In a window with another one on top, only `draw` can draw: from its other functions, those of this chapter return `AR_ERR_SERVICE`. To change what it shows, call `AR_Redraw`: it is drawn as soon as it is its turn. The controls, the lists and the tabs that are changed are also drawn then.

| Function | What it does |
|---|---|
| `unsigned char AR_FillRect(unsigned char color, int x, int y, int width, int height)` | A filled rectangle |
| `unsigned char AR_DrawFrame(unsigned char color, int x, int y, int width, int height)` | Only the border |
| `unsigned char AR_DrawLine(unsigned char color, int x1, int y1, int x2, int y2)` | A line |
| `unsigned char AR_DrawEllipse(unsigned char color, int x, int y, int rx, int ry)` | An ellipse: the centre, the radius across and the radius down, 0 to 1023 |
| `unsigned char AR_FillEllipse(unsigned char color, int x, int y, int rx, int ry)` | A filled ellipse |
| `AR_DrawPoint(color, x, y)` | A point |
| `unsigned char AR_DrawText(int x, int y, const char *text)` | A text in black on the background of the window. 120 letters at most; character 10 goes to another line. If it starts to the left of the window (a negative x), it can be cut, or not be drawn at all |
| `unsigned char AR_DrawTextColor(int x, int y, const char *text, unsigned char ink, unsigned char paper, unsigned char style)` | A text with its ink, its background and its style (0, or `AR_BOLD`) |
| `unsigned int AR_TextWidth(const char *text)` | How wide a text is, of 160 letters at most |
| `unsigned char AR_DrawFixed(int x, int y, const char *text, unsigned char count, unsigned char ink, unsigned char paper, unsigned char style)` | The 80 column font of the MSX, all the letters with the same width: `count` letters, 80 at most. Style: 0, or `AR_UNDERLINE` |
| `unsigned char AR_DrawFixedColors(int x, int y, const char *text, const unsigned char *colors, unsigned char count)` | The same, with a colour for each letter: `colors` has a byte per letter, `AR_INK_PAPER(ink, paper)`, with the ink from 0 to 15 and the paper from 0 to 7 (not those of the interface, like `AR_C_FRAME`), and `+ AR_LETTER_UNDERLINE` if it is underlined. `count`, up to 255 |
| `unsigned char AR_MoveArea(int x, int y, int width, int height, int to_x, int to_y)` | Copies an area of the window to another place in it, for example to scroll what is drawn |
| `unsigned char AR_Draw(const unsigned char *orders)` | A list of orders: see [Several orders at once](#ordenes) |

- Each letter of `AR_DrawText` has its own width. To know what a text takes, always use `AR_TextWidth`: do not multiply the letters by 8.
- The x of a text can be any. On ARdesk 2.0 it goes 4 by 4. With `AR_DrawFixed`, on ARdesk, 2 by 2.
- `AR_DrawFixed` takes any code, from 0 to 255. Each letter measures `AR_screen.fixed_width` by `AR_screen.fixed_height` dots. On ARdesk HD, letters whose full height does not fit are not drawn.
- `AR_BOLD` does not change `AR_DrawTextColor` on ARdesk: the font of its windows is already bold. On ARdesk HD, it does. To highlight a text on both, change its colour.
- On ARdesk, the dots are twice as high as wide: a circle has `rx` equal to twice `ry`. On ARdesk HD, both are equal.

<a id="colores"></a>

### The colours

| Colour | Colour | Colour | Colour |
|---|---|---|---|
| `AR_LIGHT_GRAY` | `AR_BLACK` | `AR_WHITE` | `AR_DARK_GRAY` |
| `AR_YELLOW` | `AR_ORANGE` | `AR_RED` | `AR_MAGENTA` |
| `AR_PURPLE` | `AR_BLUE` | `AR_CYAN` | `AR_GREEN` |
| `AR_DARK_GREEN` | `AR_BROWN` | `AR_TAN` | `AR_MID_GRAY` |

On a screen of 4 colours, ARdesk changes each one to the most similar.

The colours of the interface follow those that the user has chosen. Use them for whatever is not a picture:

| Colour | For |
|---|---|
| `AR_C_WINDOW` | The background of a window |
| `AR_C_FRAME` | The frames |
| `AR_C_BUTTON` | A button |
| `AR_C_SELECTED`, `AR_C_SELECTED_TEXT` | What is selected and its letters |
| `AR_C_DISABLED` | What cannot be used |
| `AR_C_ACCENT` | What has the focus |
| `AR_C_LINK` | A link |
| `AR_C_WARNING` | A warning |
| `AR_C_HEADER` | A header |

<a id="marcar"></a>

### Marking a text, and the cursor

A program where the user writes outside a field draws its cursor and what is selected itself, with `AR_Invert`:

```
static const char phrase[] = "Click on a letter";

static void draw_phrase(void)
{
    AR_DrawText(16, 16, phrase);
    AR_Invert(16, 16, cursor, AR_screen.char_height);   /* up to there, marked */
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

| Function | What it does |
|---|---|
| `unsigned char AR_Invert(int x, int y, int width, int height)` | Changes the colours of an area of the window. Again, it leaves them as they were. On ARdesk, x and the width go 2 by 2, and in a picture (`AR_DrawInto`) it returns `AR_ERR_SERVICE` |
| `unsigned char AR_LetterAt(const char *text, int x)` | The place between two letters that is closest to `x` dots from the beginning of a text: how many letters it has before it, from 0 to its length. It is where the cursor goes. 120 letters at most |

<a id="ordenes"></a>

### Several orders at once

For a drawing with many parts, `AR_Draw` gets all of them in a list, and it is much faster than calling a function for each one:

```
static const unsigned char orders[] = {
    AR_DO_RECT(AR_C_WINDOW, 0, 0, 640, 480),
    AR_DO_FRAME(AR_C_FRAME, 8, 6, 200, 30),
    AR_DO_LINE(AR_BLACK, 8, 44, 208, 44),
    AR_DO_TEXT(AR_BLACK, AR_C_WINDOW, 0, 16, 14), 'T', 'e', 'x', 't', 0,
    AR_DO_END
};
```

After `AR_DO_TEXT` come the letters, one by one, and a 0. 120 at most: with more, `AR_Draw` stops there and returns an error. To put a 16-bit number in a list, use `AR_WORD`.

There are also orders to move an area (`AR_DO_MOVE`) and for the pictures of the next chapter (`AR_DO_PICTURE` and `AR_DO_FIGURE`), with the same data as their functions. The number of a picture is not known until it is made: declare the list without `const` and put it in the second byte of the order.

<a id="imagenes"></a>

## The pictures

A picture is kept in the video memory and is not seen. The program draws in it, or loads it from a file, and then copies all of it, or a part, to the window.

<a id="nueva-imagen"></a>

### Making a picture

The picture is made when the program starts and is copied to the window in `draw`:

```
static unsigned char picture;

static void draw_picture(void)
{
    AR_DrawPicture(picture, 0, 0, 8, 8, 160, 64);
}

static const AR_Window picture_window = {
    .title = "A picture", .width = 200, .height = 104, .draw = draw_picture
};

static void show_picture(void)
{
    picture = AR_NewPicture(160, 64);
    if (picture == AR_FAILED) {
        AR_Message("There is no memory for the picture.");
        return;
    }
    AR_DrawInto(picture);                       /* from here on, in it */
    AR_FillRect(AR_CYAN, 0, 0, 160, 64);
    AR_FillEllipse(AR_YELLOW, 80, 32, 40, 20);
    AR_DrawInto(AR_THE_WINDOW);                 /* and in the window again */
    AR_Run(&picture_window);
}
```

A new picture has anything in it: draw all of it before using it. While drawing in it, x and y start at its corner.

| Function | What it does |
|---|---|
| `unsigned char AR_NewPicture(unsigned int width, unsigned int height)` | Asks for a picture. It returns its number, or `AR_FAILED` if there is no room |
| `unsigned char AR_FreePicture(unsigned char picture)` | Frees it. When the program ends, they are all freed |
| `unsigned char AR_DrawInto(unsigned char picture)` | From now on, everything that draws, draws in that picture. `AR_THE_WINDOW`: in the window again. What `.draw` draws always goes to the window |
| `unsigned char AR_DrawPicture(unsigned char picture, int from_x, int from_y, int x, int y, int width, int height)` | Copies a part of the picture, from `from_x`, `from_y`, to the position `x`, `y` |
| `unsigned char AR_DrawFigure(unsigned char picture, int from_x, int from_y, int x, int y, int width, int height)` | The same, without the points of colour `AR_LIGHT_GRAY`: what is behind is seen |

<a id="sitio-imagenes"></a>

### How much fits

|  | ARdesk | ARdesk HD |
|---|---|---|
| Pictures | 8 | 8 |
| The largest one | 512 x 80 | 1022 x 362 |
| All of them | 80 lines; each picture takes whole lines, 16 by 16 | What the open windows leave free |

- The 80 lines and the 8 pictures are shared by all the programs that are open, also the minimized ones. That is why `AR_NewPicture` can fail even if your picture is small.
- With `AR_FULLSCREEN`, ARdesk has 208 more lines, and the largest picture is 512 x 208.
- On ARdesk HD, ask for the large pictures before opening the window.
- Always check whether `AR_NewPicture` returns `AR_FAILED`. In that case, go on without the picture, or show an alert for the user to close another program.

<a id="imagen-fichero"></a>

### A picture from a file

```
    if (AR_PictureSize(image_path, &width, &height) || AR_LoadPicture(picture, image_path))
        AR_Message("This picture cannot be used.");
```

| Function | What it does |
|---|---|
| `unsigned char AR_LoadPicture(unsigned char picture, const char *path)` | Loads the file into the picture, fitted to its size. It returns an error; `AR_ERR_FILE`: it is not a picture |
| `unsigned char AR_PictureSize(const char *path, unsigned int *width, unsigned int *height)` | The size of the picture of a file, so as not to distort it. It returns an error |

The pictures of the MSX2 and the MSX2+ (.SC5 to .SC8, .SCA, .SCC...) and uncompressed .BMP files of 1, 4, 8 or 24 bits can be loaded. They are changed to the colours of the screen: on ARdesk with 4 colours, to black and white.

Loading a large picture takes several seconds: call `AR_Wait(1)` first.

<a id="figuras"></a>

### Figures that move

The colour `AR_LIGHT_GRAY` of a figure is transparent. To move it, put back the background where it was and draw it where it goes, in the `frame` function of the window:

```
static void move_ball(void)                             /* .frame */
{
    AR_DrawPicture(picture, bx, 24, 8 + bx, 32, 24, 16);    /* the background, where it was */
    if (bx < 120)
        bx += 4;
    AR_DrawFigure(ball, 0, 0, 8 + bx, 32, 24, 16);          /* the figure, where it goes */
}
```

If it flickers, compose the scene in another picture with `AR_DrawInto` and copy it to the window at once.

<a id="puntos"></a>

### The points

| Function | What it does |
|---|---|
| `unsigned char AR_GetPoint(unsigned char picture, unsigned int x, unsigned int y)` | The colour of a point, or `AR_FAILED` outside the picture. On a screen of 4 colours, from 0 to 3 |
| `unsigned char AR_Paint(unsigned char picture, unsigned int x, unsigned int y, unsigned char color, unsigned char border)` | Fills from a point up to the colour of the border. With `AR_SAME`, all that has the colour of that point. The colours, 0 to 15 |
| `unsigned char AR_WritePoints(unsigned char picture, unsigned int line, const void *points)` | Writes a whole line of the picture |
| `unsigned char AR_ReadPoints(unsigned char picture, unsigned int line, void *points)` | Reads a whole line |

- These functions work with a picture, not with the window.
- A line has two points in each byte: the left one, in the 4 high bits. It takes half the width of the picture; on ARdesk, the width is rounded up to a multiple of 4.
- `AR_Paint` returns `AR_ERR_MEMORY` if the drawing is too complicated; it is then left half done.

<a id="ficheros"></a>

## The files

The paths are those of MSX-DOS 2 and are always complete: `"A:\\FOLDER\\NAME.EXT"`. A path takes 64 bytes at most.

<a id="entero"></a>

### A whole file

```
static char text[4001];
```

```
    size = AR_LoadFile(file_path, text, 4001);
    if (AR_error || size > 4000) {
        AR_Message(AR_error ? "It could not be read."
                            : "The file is too long.");
        size = 0;
        file_path[0] = 0;               /* not to save over it */
    }
    text[size] = 0;
```

4000 letters and a 0 fit. By asking for one byte more than those that fit, you know whether the file is longer.

```
    if (AR_SaveFile(file_path, text, size))
        AR_Message("It could not be saved.");
```

| Function | What it does |
|---|---|
| `unsigned int AR_LoadFile(const char *path, void *buffer, unsigned int max)` | Reads up to `max` bytes and returns those read. 0: empty, or an error (`AR_error`) |
| `unsigned char AR_SaveFile(const char *path, const void *buffer, unsigned int size)` | Creates the file, or replaces it. It returns an error |

- If a file could not be read whole, do not save it with the same name: what is missing would be lost.
- If `AR_SaveFile` returns an error, the file may be half written: tell the user, so that it can be saved somewhere else.

<a id="partes"></a>

### In parts

| Function | What it does |
|---|---|
| `unsigned char AR_OpenFile(const char *path, unsigned char mode)` | Opens a file: `AR_READ`, only to read; `AR_READ_WRITE`, also to write. It returns its number, or `AR_FAILED` |
| `unsigned char AR_CreateFile(const char *path)` | Creates a file; if it exists, it is emptied. It returns its number, or `AR_FAILED` |
| `unsigned char AR_CloseFile(unsigned char file)` | Closes it. It returns an error |
| `unsigned int AR_ReadFile(unsigned char file, void *buffer, unsigned int size)` | Reads, and returns the bytes read; 0 with an error. At the end of the file, `AR_error` is `AR_ERR_END` |
| `unsigned int AR_WriteFile(unsigned char file, const void *buffer, unsigned int size)` | Writes, and returns the bytes written |
| `long AR_SeekFile(unsigned char file, long offset, unsigned char from)` | Changes the position, from the start (`AR_FROM_START`), from the current one (`AR_FROM_HERE`) or from the end (`AR_FROM_END`). It returns the new one, or -1 |

The size of a file is `AR_SeekFile(f, 0, AR_FROM_END)`.

<a id="elegir"></a>

### Choosing a file

`AR_ChooseFile` opens ARdesk's window for choosing a file. It returns 1, or 0 if the user cancels it (`AR_error` is 0) or if there is an error.

`unsigned char AR_ChooseFile(unsigned char mode, const char *title, char *path, char *name, const char *types)`

```
static char doc_path[64];                       /* "": the current folder */
static char doc_name[13] = "NOTES.TXT";
```

```
    if (AR_ChooseFile(AR_TO_OPEN, "Open a text", doc_path, doc_name, "TXTDOC")) {
        size = AR_LoadFile(doc_path, text, 4001);
        if (AR_error || size > 4000) {
            AR_Message(AR_error ? "It could not be read."
                                : "The file is too long.");
            size = 0;
            doc_path[0] = 0;            /* not to save over it */
        }
        text[size] = 0;
    }
```

```
    if (AR_ChooseFile(AR_TO_SAVE, "Save the text", doc_path, doc_name, 0))
        if (!AR_FileExists(doc_path) || AR_AskReplace(doc_name))
            if (AR_SaveFile(doc_path, text, size))
                AR_Message("It could not be saved.");
```

- `title` has 40 letters at most.
- `path` has 64 bytes: when calling, where to start; on return, the complete path of the file chosen.
- `name` has 13 bytes: when saving, the name that is offered; on return, the one chosen.
- `types` are extensions of 3 letters in a row (`"TXTDOC"`): the user can choose to see only those. 16 at most. 0: without that list.

<a id="otras-ficheros"></a>

### Other operations

| Function | What it does |
|---|---|
| `unsigned char AR_FileExists(const char *path)` | 1 if it exists. 0: it does not (`AR_error` is `AR_ERR_NOT_FOUND`), or it could not be checked (another error) |
| `unsigned char AR_DeleteFile(const char *path)` | Deletes it. It also deletes a folder, if it is empty. It returns an error |
| `unsigned char AR_RenameFile(const char *path, const char *name)` | Changes its name: `name`, without the folder |
| `unsigned char AR_MakeFolder(const char *path)` | Creates a folder. `AR_ERR_EXISTS`: there is already something with that name |
| `unsigned char AR_FindFirst(const char *pattern, unsigned char attributes, AR_FileInfo *info)` | Finds the first file of a folder |
| `unsigned char AR_FindNext(AR_FileInfo *info)` | The next one. `AR_ERR_NOT_FOUND`: there are no more |
| `unsigned char AR_GetFolder(char *path)` | ARdesk's folder, with the last backslash: 64 bytes |
| `unsigned char AR_GetProgramFolder(char *path)` | The program's folder, with the last backslash: 64 bytes. It is the place for its files |
| `unsigned char AR_GetDosError(void)` | The MSX-DOS 2 number of the last error of a file. `AR_MakeFolder` and `AR_OpenNext` do not change it |

```
    for (e = AR_FindFirst("A:\\*.TXT", 0, &info); !e; e = AR_FindNext(&info))
        add_name(info.name, info.size);
```

`attributes` tells what else to find, besides the usual files: `AR_A_FOLDER` (folders), `AR_A_HIDDEN` (hidden ones), `AR_A_SYSTEM` (those of the system). `info` has `name`, `size`, `attributes` (also with `AR_A_READ_ONLY`, read only), `date` and `time`. The date is read with `AR_DAY(date)`, `AR_MONTH(date)` and `AR_YEAR(date)`, and the time, with `AR_HOUR(time)` and `AR_MINUTE(time)`. With `AR_A_FOLDER`, in a subfolder you also get `.` (itself) and `..` (the one above): skip them when going through folders.

<a id="imprimir"></a>

## Printing

<a id="impresora"></a>

### A list of lines

A function of the program writes the document line by line. ARdesk prints it while the user goes on working, on the printer chosen by the user.

```
static unsigned char printed;

static void print_list(void)
{
    printed = 0;
    if (AR_PrintOpen("List"))
        return;
    AR_PrintLine("Shopping", AR_PRINT_BOLD + AR_PRINT_CENTER);
    if (AR_PrintLine("Bread", 0))
        AR_PrintCancel();                   /* the disk is full... */
    else if (!AR_PrintClose())
        printed = 1;
}

static void print_now(void)                 /* the Print option */
{
    print_list();
    if (!printed)
        AR_Message("It could not be printed.");
}
```

| Function | What it does |
|---|---|
| `unsigned char AR_PrintOpen(const char *name)` | Starts a job. The name is the one seen in the queue; 0, none |
| `unsigned char AR_PrintLine(const char *text, unsigned char format)` | A line: 200 letters at most |
| `unsigned char AR_PrintPage(void)` | Goes to another page |
| `unsigned char AR_PrintClose(void)` | Ends it, and it starts printing |
| `unsigned char AR_PrintCancel(void)` | Cancels it: nothing is printed |

If a function returns an error, cancel the job with `AR_PrintCancel`: another one cannot be started until it is closed or cancelled. Without a job started, the others return `AR_ERR_SERVICE`.

The format of a line is 0 or the sum of `AR_PRINT_BOLD`, `AR_PRINT_ITALIC`, `AR_PRINT_UNDERLINE` and one alignment: `AR_PRINT_CENTER`, `AR_PRINT_RIGHT` or `AR_PRINT_JUSTIFY`.

<a id="imprimir-dibujos"></a>

### Pictures

They go among the lines, between `AR_PrintOpen` and `AR_PrintClose`:

```
static void print_pictures(void)
{
    if (AR_PrintOpen("Pictures"))
        return;
    AR_PrintLine("The drawing", 0);
    AR_PrintPicture(picture, 0, 0, 160, 64, 20);    /* a picture of the program */
    AR_PrintLine("The photo", 0);
    AR_PrintImage(photo_path, 160, 64, 20);         /* that of a file */
    AR_PrintClose();
}
```

| Function | What it does |
|---|---|
| `unsigned int AR_PrintWidth(void)` | The columns that fit across the paper. 0: an error |
| `unsigned char AR_PrintPicture(unsigned char picture, unsigned int x, unsigned int y, unsigned int width, unsigned int height, unsigned int left)` | A part of a picture of the program (see [The pictures](#imagenes)), with one column for each point, `left` columns from the margin. What does not fit on the right of the paper is cut. The part has to be inside the picture |
| `unsigned char AR_PrintImage(const char *path, unsigned int width, unsigned int height, unsigned int left)` | The picture of a file, fitted to that width and height. It is in colour in a PDF, in the preview and on a Wi-Fi printer |

While it prints, `AR_PrintImage` needs room for a picture of that size: on ARdesk, 80 lines at most (see [How much fits](#sitio-imagenes)). If there is none, it returns an error and the document goes on without it.

<a id="vista-previa"></a>

### Preview, PDF and phone

The same function that prints is also used for this:

```
    if (AR_PrintPreview(print_list, "List"))
        AR_Message("It cannot be shown.");
```

| Function | What it does |
|---|---|
| `unsigned char AR_PrintPreview(AR_Function print, const char *name)` | Opens a window with the pages, and with buttons to enlarge, print, save as a PDF or send to the phone. `name`: the name of the document, for its PDF |
| `unsigned char AR_PrintToPdf(AR_Function print, const char *path)` | Makes a PDF |
| `unsigned char AR_PrintToPhone(AR_Function print, unsigned char paper)` | Sends a PDF to the user's phone. `paper` 1: the phone also prints it. ARdesk shows the messages |

- `AR_PrintPreview` returns as soon as the window is open. The user closes it.
- The function makes one document, with an `AR_PrintOpen` and an `AR_PrintClose`. If it prints nothing, the error is `AR_ERR_FILE`.
- Everything in this chapter needs the program to have been opened from the desktop.

<a id="datos"></a>

## Clipboard, sound and memory

<a id="portapapeles"></a>

### The clipboard

It keeps a text, and it is the same for all the programs.

| Function | What it does |
|---|---|
| `unsigned int AR_ClipboardSize(void)` | The letters it has; 0, empty |
| `unsigned char AR_SetClipboard(const char *text, unsigned int size)` | Copies a text: 16381 letters at most |
| `unsigned int AR_GetClipboard(char *text, unsigned int max)` | Pastes it into `text`: up to `max` letters and a 0. It returns the letters |

<a id="sonido"></a>

### The sound

One sound at a time. It fades and stops by itself, while the program goes on:

```
    AR_Sound(440, 5);               /* an A, half a second */
```

| Function | What it does |
|---|---|
| `void AR_Sound(unsigned int hertz, unsigned char tenths)` | A note: its frequency, 28 or more, and how long it lasts, in tenths of a second (93 at most) |
| `void AR_Noise(unsigned char tenths)` | A noise: a knock, an explosion |
| `void AR_Silence(void)` | Silence, now |

For music, use another library: see [With other libraries](#otras).

<a id="bloques"></a>

### Big data: the blocks

The data that do not fit in the program are kept in a block, as big as needed. The library shares it out among the memory that ARdesk gives, and the program uses it as one piece.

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
        AR_Message("There is no memory.");
        return;
    }
    AR_ClearBlock(&people);                     /* all 0 */

    AR_WriteRecord(&people, 350, &person, sizeof(person));
    AR_ReadRecord(&people, 350, &person, sizeof(person));
```

| Function | What it does |
|---|---|
| `AR_BLOCK(name, kilobytes)` | Declares a block, outside the functions. 4080 KB at most |
| `unsigned char AR_NewBlock(void *block)` | Asks for its memory. `AR_ERR_MEMORY`: there is not enough, and nothing is kept |
| `unsigned char AR_FreeBlock(void *block)` | Gives it back. When the program ends, it is given back by itself |
| `unsigned char AR_ClearBlock(void *block)` | Sets it all to 0 |
| `unsigned char AR_ReadRecord(void *block, unsigned int n, void *record, unsigned int size)` | Reads record `n`, counting from 0. All of them have the same size |
| `unsigned char AR_WriteRecord(void *block, unsigned int n, const void *record, unsigned int size)` | Writes it |
| `unsigned char AR_ReadBlock(void *block, unsigned long position, void *buffer, unsigned int size)` | Reads `size` bytes from a position |
| `unsigned char AR_WriteBlock(void *block, unsigned long position, const void *buffer, unsigned int size)` | Writes them |

- Memory is given 16 KB at a time: a block of 100 KB takes 112.
- A new block has anything in it: use `AR_ClearBlock` if needed.
- Outside the block, the functions return `AR_ERR_MEMORY` and copy nothing.

A block is saved to a file, and loaded from it, with a single function:

```
static unsigned long bytes;
```

```
    if (AR_SaveBlock(people_path, &people, 1000 * (unsigned long)sizeof(person)))
        AR_Message("It could not be saved.");
```

```
    bytes = AR_LoadBlock(people_path, &people);
    if (AR_error)
        AR_Message("It could not be read.");
```

| Function | What it does |
|---|---|
| `unsigned long AR_LoadBlock(const char *path, void *block)` | Reads a file, up to what fits, and returns the bytes read. 0: empty, or an error (`AR_error`) |
| `unsigned char AR_SaveBlock(const char *path, void *block, unsigned long size)` | Saves the first `size` bytes. It returns an error |

<a id="segmentos"></a>

### The segments

The blocks are made of segments of 16 KB, which can also be used on their own. They are copied to an array of the program to use them.

```
    segment = AR_GetSegment();
    if (segment) {
        AR_WriteSegment(segment, 0, table, 1000);   /* keep */
        AR_ReadSegment(segment, 0, table, 1000);    /* get back */
    }
```

| Function | What it does |
|---|---|
| `unsigned int AR_GetSegment(void)` | Asks for a segment. 0: there are none left |
| `unsigned char AR_FreeSegment(unsigned int segment)` | Gives it back |
| `unsigned char AR_SegmentsLeft(void)` | How many are left |
| `unsigned char AR_ReadSegment(unsigned int segment, unsigned int offset, void *buffer, unsigned int size)` | Copies from the segment to the program |
| `unsigned char AR_WriteSegment(unsigned int segment, unsigned int offset, const void *buffer, unsigned int size)` | Copies from the program to the segment |

`offset` goes from 0 to 16383, and `offset + size` cannot be more than 16384. The segments are given back when the program ends.

<a id="red"></a>

## The network

One TCP connection at a time, with whatever network the MSX has. The program puts `AR_NETWORK` in `AR_PROGRAM`.

```
static char answer[512];
static unsigned char asking;                /* waiting for the answer */

static void ask(void)                       /* a button */
{
    static const char question[] = "GET / HTTP/1.0\r\nHost: example.com\r\n\r\n";

    if (!AR_NetConnect("example.com", 80) &&
        !AR_NetSend(question, sizeof(question) - 1)) {
        asking = 1;
        return;
    }
    AR_Message(AR_error == AR_ERR_NET ? "There is no network." :
               AR_error == AR_ERR_HOST ? "No answer." : "It could not be asked.");
}

static void listen(void)                    /* .frame: what is arriving */
{
    unsigned int n;

    if (!asking)
        return;
    n = AR_NetReceive(answer, sizeof(answer));
    if (n)
        got += n;
    else if (AR_error == AR_ERR_CLOSED) {   /* it is over */
        AR_NetClose();
        asking = 0;
    }
}
```

| Function | What it does |
|---|---|
| `unsigned char AR_NetConnect(const char *host, unsigned int port)` | Connects to a name or an IP. It waits for the answer: usually, 10 seconds at most; with a network card without its cable, up to about 25. `AR_ERR_NET`: there is no network. `AR_ERR_HOST`: no answer, or the name has more than 63 letters |
| `unsigned char AR_NetListen(unsigned int port)` | Waits for another computer to connect. It returns at once: look at `AR_NetStatus` |
| `unsigned char AR_NetStatus(void)` | `AR_NET_WAITING`, waiting; `AR_NET_OPEN`, connected; `AR_NET_CLOSED`, no connection: the other side has closed it, although there may be something left to read |
| `unsigned char AR_NetSend(const void *data, unsigned int size)` | Sends. It returns an error |
| `unsigned int AR_NetReceive(void *buffer, unsigned int max)` | What has already arrived, up to `max` bytes, without waiting. 0: nothing yet or, if `AR_error` is `AR_ERR_CLOSED`, the other side has closed |
| `void AR_NetClose(void)` | Closes the connection. When the program ends, it closes by itself |
| `unsigned char AR_NetAddress(char *text)` | The IP of this MSX, as a text: 16 bytes |

The data may arrive in pieces of any size: go on reading until all that is expected is there, or until `AR_ERR_CLOSED`. There are no secure connections (`https`).

<a id="dos-versiones"></a>

## One program for both versions

|  | ARdesk | ARdesk HD |
|---|---|---|
| Screen | 512 x 212, dots twice as high as wide | 640 x 480, almost square dots |
| Colours | 4 (16 with a V9968 or V9990) | 16 |
| Letter | 8 dots high; each letter has its own width | 15 dots high; each letter has its own width |
| Background of the window (`AR_C_WINDOW`) | White | Grey |

For the same program to look right on both:

1. Put `AR_CLASSIC + AR_HD` in `AR_PROGRAM`.
2. Make the window 512 x 212 at most, or choose its size with `AR_IsHD()` before opening it.
3. Place the controls and the lists with the measures of `AR_screen` and `AR_inside`, not with fixed numbers.
4. Measure the texts with `AR_TextWidth`.
5. Use the colours of the interface, except in pictures.
6. Choose the size of the pictures with `AR_IsHD()`: on ARdesk there is less room (see [How much fits](#sitio-imagenes)).
7. What is in the chapter [Only on ARdesk HD](#solo-hd), only if `AR_IsHD()` is 1.

![The first program on ARdesk HD](img/hellohd.png)

*The first program on ARdesk HD*

The `draw` function is the place to put the controls where they go, because they are drawn after it:

```
static AR_Control ok_form[] = {
    AR_FORM,
    AR_CTL_DEFAULT(8, 0, 80, "OK", AR_Quit),
    AR_FORM_END
};

static void draw_sizes(void)
{
    ok_form[1].y = AR_inside.height - AR_screen.control_height - 8;
    AR_DrawFrame(AR_C_FRAME, 8, 8, AR_inside.width - 16, ok_form[1].y - 16);
}

static AR_Window sizes_window = {               /* (without const) */
    .title = "To measure", .width = 240, .height = 120,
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

## Only on ARdesk HD

The functions of this chapter use what only ARdesk HD has. On ARdesk they do nothing and give the error `AR_ERR_SERVICE`: they return it, or it is in `AR_error` with those that return something else (`AR_DragBox`, `AR_FontWidth`). The same program works on both if it looks at `AR_IsHD()` before using them and, when it is 0, does the work with the functions of the other chapters.

<a id="hd-figuras"></a>

### Sprites without flicker

ARdesk HD moves up to 16 sprites over a background with only one call. The background is a picture (see [Making a picture](#nueva-imagen)); the drawings of the sprites are in another one, and a third one, at least 64 x 64, is needed to work with.

```
static AR_SPRITES(ships, 2);
```

Get them ready at the start, before opening the window:

```
    field = AR_NewPicture(200, 100);            /* the background */
    drawings = AR_NewPicture(64, 32);           /* the drawings */
    ships.work = AR_NewPicture(64, 64);
    if (field == AR_FAILED || drawings == AR_FAILED || ships.work == AR_FAILED)
        return;
    AR_DrawInto(field);
    AR_FillRect(AR_BLUE, 0, 0, 200, 100);
    AR_DrawInto(drawings);
    AR_FillRect(AR_LIGHT_GRAY, 0, 0, 64, 32);   /* transparent */
    AR_FillEllipse(AR_RED, 8, 8, 7, 7);
    AR_FillEllipse(AR_YELLOW, 40, 8, 7, 7);
    AR_DrawInto(AR_THE_WINDOW);

    ships.x = 8;                                /* the background, in the window */
    ships.y = 8;
    for (i = 0; i < 2; i++) {                   /* both, on the background */
        ships.sprite[i].picture = drawings;
        ships.sprite[i].width = 16;
        ships.sprite[i].height = 16;
        ships.sprite[i].x = 10 + 90 * i;
        ships.sprite[i].y = 40;
    }
    ships.sprite[1].from_x = 32;                /* the other drawing */
```

The `draw` function of the window draws the background and the sprites. To move them, for example in `frame`, change their positions and make one call:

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

| Function | What it does |
|---|---|
| `unsigned char AR_ShowSprites(unsigned char background, void *sprites)` | Draws all the sprites: the first time, and each time the background is drawn again |
| `unsigned char AR_DrawSprites(unsigned char background, void *sprites)` | Draws the ones that have changed, after changing their place or their drawing |

For each sprite (`AR_Sprite`) the program sets:

| Field | What it is |
|---|---|
| `picture` | The picture where its drawing is. With `+ AR_SPRITE_SAME`, the drawing is the same as in the last call, and if it does not move either it is not drawn again: faster |
| `width`, `height` | Its size, 1 to 32 |
| `from_x`, `from_y` | Where its drawing is in the picture |
| `x`, `y` | Where it goes, from the corner of the background. With `AR_SPRITE_OFF` in `x`, it is not seen |

`old_x` and `old_y` belong to the library. Also:

- The first one of the table is the one at the bottom. The colour `AR_LIGHT_GRAY` is transparent.
- `AR_SPRITES(name, 16)` is the maximum. `count` says how many are used.
- After changing positions, call `AR_DrawSprites` in the same function.
- To take sprites away, set them to `AR_SPRITE_OFF` and call `AR_DrawSprites`; then `count` can be lowered. Do the same before changing `width` or `height` to smaller ones.
- What has to stay on the background (a shot, an eaten piece) is painted in its picture with `AR_DrawInto`. To see it at once, draw it in the window too, or call `AR_Redraw`.
- The window cannot have `AR_W_RESIZE`.
- They return `AR_ERR_NOT_FOUND` if the picture of the background or the one to work with is missing, or the latter is small.

<a id="hd-colores"></a>

### The colours

The window on top can change the 16 colours (from `AR_LIGHT_GRAY` to `AR_MID_GRAY`). For each one, give the red, the green and the blue, 0 to 31:

```
static unsigned char palette[48] = {
    24, 24, 24,  0, 0, 0,  31, 31, 31,  10, 10, 10,     /* light gray, black, white, dark gray */
    31, 31, 0,  31, 12, 0,  27, 0, 0,  31, 0, 16,
    10, 0, 20,  0, 0, 27,  0, 20, 31,  4, 23, 2,
    0, 12, 2,  11, 5, 0,  18, 14, 7,  16, 16, 16
};
```

```
    palette[9 * 3 + 2] = 15;                    /* AR_BLUE, darker */
    AR_SetPalette(palette);
```

| Function | What it does |
|---|---|
| `unsigned char AR_SetPalette(const unsigned char *colors)` | The colours of the window on top, which must be already open: 48 bytes. 0: ARdesk's |

The colours change on the whole screen while the window is on top, on the desktop and in the interface too. ARdesk's come back when another window goes on top or the window is closed. Keep `AR_BLACK`, `AR_WHITE` and the greys easy to see: the windows are drawn with them.

<a id="hd-letras"></a>

### More fonts

```
static AR_Font title_font, small_font;
```

Load the fonts at the start, before opening the window:

```
    if (AR_LoadFont(&title_font, AR_FONT_TITLE) || AR_LoadFont(&small_font, AR_FONT_CONDENSED))
        AR_Message("There is no room for the fonts.");
```

And then write with them:

```
    AR_FillRect(AR_WHITE, 0, 0, 300, 60);
    AR_DrawFont(&title_font, 8, 4, "Points", AR_RED, 0);
    AR_DrawFont(&small_font, 8, 36, "The ten best", AR_BLACK, 0);
```

| Function | What it does |
|---|---|
| `unsigned char AR_LoadFont(AR_Font *font, unsigned char which)` | Gets a font of ARdesk ready. It returns an error |
| `unsigned char AR_LoadFontFile(AR_Font *font, const char *path, unsigned char set)` | One of the fonts of a .LHD file: `set`, 0 to 7. `AR_ERR_DISK`: it is not a font file, or it does not have that one |
| `unsigned char AR_DrawFont(const AR_Font *font, int x, int y, const char *text, unsigned char ink, unsigned char style)` | Writes with it. Style: 0, `AR_BOLD`, `AR_ITALIC`, or both added together |
| `unsigned int AR_FontWidth(const AR_Font *font, const char *text, unsigned char style)` | How wide a text is |
| `unsigned char AR_GetWidths(unsigned char *widths)` | How wide each one of the 256 letters of `AR_DrawText` is: 256 bytes. `AR_TextWidth` adds 1 to each one |

The fonts of ARdesk:

| Font | What it is |
|---|---|
| `AR_FONT_TEXT` | AREDIT's; each letter has its width |
| `AR_FONT_PICA` | 6 points each letter |
| `AR_FONT_ELITE` | 5 points |
| `AR_FONT_CONDENSED` | 4 points |
| `AR_FONT_WIDE` | Added to one of those, twice as wide |
| `AR_FONT_TITLE` | Big, 28 points high |

- An `AR_Font` takes 164 bytes: declare it outside the functions, or `static`.
- `font.height` is the height it needs: 18 points, or 32 in the title font (its letters are 28 high).
- `AR_DrawFont` does not paint the background: fill it first with `AR_FillRect`. It does not break the text into lines.
- A letter that does not fit whole is not drawn. Leave 5 free points to the right of the text (8 with titles in italics), in a picture too: without them the last letter is missing.
- The codes from 32 to 191 can be used. The others are not drawn and take no room.
- A program can have 8 fonts loaded; `AR_FONT_TITLE` counts as 2, and loading the same one again does not count. They are freed when the program ends.
- The fonts, the pictures and the open windows share the video memory. Load the fonts first and then the pictures, and check the error of `AR_LoadFont`: `AR_ERR_MEMORY` if there is no room.
- With a font that has not been loaded, `AR_DrawFont` draws nothing and returns `AR_ERR_SERVICE`.

There is also a style for `AR_DrawTextColor`, `AR_EACH_8`, that can be added to `AR_BOLD`: the font of the windows, each letter in 8 points, so that columns are aligned. It is only one line and does not paint the background.

<a id="hd-lhd"></a>

#### A font file

A .LHD file has 1 to 8 different fonts:

| Bytes | What it is |
|---|---|
| 0 to 3 | `DLHD` |
| 4 | 1 |
| 5 | How many fonts it has |
| 6 to 15 | 0 |
| 16... | 8 bytes for each one: 18; 1 or 2 (bytes in a row); 5 or 6 (5 with 1 byte in a row); 32; how many drawings it has, a multiple of 4, 160 at most; 0; and, in two bytes, where they start in the file |

The drawings follow one another, from the code 32 on. Each one takes 32 bytes (64 with 2 bytes in a row): its 18 rows from top to bottom, with the left point in the highest bit, and the rest 0. The library measures each drawing and leaves one point between letters. To leave more, change `font.widths[code - 32]` after loading it.

<a id="hd-dibujo"></a>

### Icons, and many rectangles

```
static const AR_Box bars[] = {
    { AR_BLUE, 10, 60, 12, 40 },                /* colour, x, y, width, height */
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

| Function | What it does |
|---|---|
| `unsigned char AR_DrawSystemIcon(unsigned char icon, int x, int y, unsigned char selected)` | An icon of ARdesk, 32 x 32. `selected`: 1, as when it is selected |
| `unsigned char AR_DrawBoxes(int x, int y, int width, int height, const AR_Box *boxes, unsigned int count)` | Many filled rectangles: faster than one by one. The first four data are the area where all of them are |

- In the lists of `AR_Draw`: `AR_DO_ICON` and `AR_DO_BOXES`. After `AR_DO_BOXES` come the `AR_DO_RECT`, as many as it says, 255 at most.
- `AR_DOUBLE`, added to the colour in `AR_DrawLine` or `AR_DO_LINE`, makes the line 2 points high.

The icons: `AR_ICON_PROGRAM`, `AR_ICON_FOLDER`, `AR_ICON_TEXT`, `AR_ICON_HARD_DISK`, `AR_ICON_TRASH`, `AR_ICON_FLOPPY`, `AR_ICON_RAM_DISK`, `AR_ICON_BATCH`, `AR_ICON_PICTURE`, `AR_ICON_ARD`, `AR_ICON_DOCUMENT`, `AR_ICON_ROM`, `AR_ICON_BASIC`, `AR_ICON_DISK_IMAGE`, `AR_ICON_AREDIT`, `AR_ICON_PRINTER`, `AR_ICON_SHEET`, `AR_ICON_ARCALC`, `AR_ICON_APPLICATIONS`, `AR_ICON_INTERNET`, `AR_ICON_GAMES`, `AR_ICON_ARPAINT`, `AR_ICON_ARTERM`, `AR_ICON_MINES`, `AR_ICON_PACMAN`, `AR_ICON_INVADERS`, `AR_ICON_ARIRC`, `AR_ICON_MAIL`, `AR_ICON_FLEET`, `AR_ICON_WEB` and `AR_ICON_UTILITIES`.

<a id="hd-arrastrar"></a>

### Dragging something

While the mouse button is held down, an outline follows the pointer until it is released:

```
static AR_Rect piece = { 20, 20, 32, 32 };      /* x, y, width, height */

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

| Function | What it does |
|---|---|
| `unsigned char AR_DragBox(AR_Rect *rect, unsigned char button)` | Call it in the function of the click. `button`: 1, the left one; 2, the right one. It returns 1 if it has moved, and `x` and `y` are already the new ones; 0, if it was only a click |

- The rectangle is 127 x 255 at most. With a larger one it returns 0 and puts `AR_ERR_SERVICE` in `AR_error`.
- The outline can be taken anywhere on the screen: check whether it has been left inside the window.

<a id="hd-pantalla"></a>

### The whole screen

A program can have the whole screen for a while and draw on the V9990 through its ports, with its own routines or with those of another library. Then the windows come back.

```
    if (AR_TakeScreen() == AR_OK) {
        my_picture();                           /* sets the mode, draws and waits */
        AR_ReturnScreen();
    }
```

| Function | What it does |
|---|---|
| `unsigned char AR_TakeScreen(void)` | Takes the pointer away and turns the picture off: the V9990 belongs to the program. `AR_ERR_MEMORY`: there is no free segment |
| `unsigned char AR_ReturnScreen(void)` | ARdesk's screen again, with its windows |

- The program sets all the registers it needs, the colours and the border one (R#15, which is left at 1) too, and turns the picture on (R#8). At the start, the screen has the mode of ARdesk HD: B6, 640 x 480 and 16 colours, with 512 bytes in each line.
- Write only in what is seen in that mode: lines 0 to 479, of 512 bytes each, and in them the first 320 bytes. The fonts, the icons and the pictures of the windows are in the rest. A mode that uses another part of the video memory damages them.
- Between the two calls, do not use the functions that draw or open alerts, or `AR_Update`, `AR_Working` or `AR_WaitKey`. Read the keyboard with the BIOS or with another library.
- After `AR_ReturnScreen`, ARdesk draws the windows again, with their `draw` function.

<a id="otras"></a>

## With other libraries

<a id="sdcc"></a>

### The SDCC library

The C functions that work with texts and numbers (`string.h`, `stdlib.h`, `sprintf`) can be used. Those that write on the screen or read the keyboard (`printf`, `getchar`) cannot: the text is prepared with `sprintf` and drawn with `AR_DrawText`.

<a id="msxgl"></a>

### MSXgl and Fusion-C

The library can be used in the same program as MSXgl or Fusion-C. Their names do not clash and it contains no code from them. Their `.rel` or `.lib` files go after the `.c` files when compiling.

| Library | SDCC | How |
|---|---|---|
| MSXgl 1.5.0 | 4.6.0 | Compile the modules that are used (`TARGET_DOS2`, `MSX_2`) and add their `.rel` files |
| Fusion-C 1.2 | 3.6.0 | Add `fusion.lib` |

- The start-up code is ARdesk's, not that of the other library. If its memory allocation is used, the program defines the variable that its start-up code set: `u16 g_HeapStartAddress;` in MSXgl or `unsigned char *heap_top;` in Fusion-C, pointing to an array of the program.
- **These can be used**: texts, numbers, arithmetic, random numbers, files, the clock, the keyboard and the sound (PSG).
- **These cannot be used**: the functions that draw, that change the screen mode, the colours or the sprites, or that are installed in the interrupt. They work with the whole screen and know nothing about windows. Use those of [Drawing](#dibujar) and [The pictures](#imagenes) instead.
- With Fusion-C 1.2, call `GetOSVersion()` once before opening a file with its functions. Do not use `CharToUpper`, `CharToLower`, `GetKeyMatrix` or `GetSound`.

<a id="normas"></a>

## Rules and limits

<a id="lista-normas"></a>

### Rules of a program

A program follows the rules of [Rules for a program](start.md#lista-normas) and, in C, these as well:

1. Keep each function of the program short: while it runs, ARdesk waits. In a long job, `AR_Working`, but never with a file half written (see [Long work](#largos)).
2. Do not call the library from the functions `text` and `check` of a list.
3. Declare long tables and texts `static` (see [The memory](#memoria)).
4. If you use the sound of another library, silence it before ending.

<a id="limites"></a>

### Limits

|  | At most |
|---|---|
| The program with its variables | A little less than 48 KB (0100h to BFFFh) |
| Windows | 8 |
| Windows with menus | 1 at a time |
| Menus, and options in each one | 8 and 14 |
| Menu switches | 16 |
| Controls in a window | 16 |
| Width of each button of `AR_CTL_SEGMENTS` | 255 |
| Letters in a field | 63 |
| Columns in a list | 8 |
| Tabs | 16 |
| Functions of `AR_Every` | 4, of 3000 tenths of a second |
| What is kept to undo | 16 KB |
| Letters in `AR_DrawText` | 120 |
| Letters in `AR_LetterAt` | 120 |
| Letters in `AR_DrawFixed` | 80 |
| Letters in `AR_DrawFixedColors` | 255 |
| Fonts loaded with `AR_LoadFont` | 8 (the title one, 2) |
| Sprites in `AR_SPRITES` | 16, of 32 x 32 |
| Rectangle of `AR_DragBox` | 127 x 255 |
| Letters in `AR_TextWidth` | 160 |
| Radius of an ellipse | 1023 |
| Pictures | 8 (see [How much fits](#sitio-imagenes)) |
| A block | 4080 KB, if there is that much memory |
| Letters in an alert | 160 |
| Buttons in an alert or a dialog | 3, of 20 letters |
| Fields in a dialog | 6 |
| Letters in `AR_AskText` and `AR_DLG_TEXT` | 60 |
| Letters of the name in `AR_AskSave` and `AR_AskReplace` | 40 |
| Letters of the title in `AR_ChooseFile`, and extensions | 40 and 16 |
| The path of a file, or of a folder | 63 letters |
| The program and the file of `AR_OpenNext` | 78 letters |
| Letters in `AR_PrintLine` | 200 |
| Clipboard | 16381 letters |
| A sound of `AR_Sound` | 9.3 seconds |
| Network connections | 1 at a time |

<a id="fallos"></a>

### If something fails

| What happens | Cause |
|---|---|
| "SDCC? It must be in the PATH", when compiling | The system does not find the compiler: install SDCC and add its `bin` folder to the PATH. Open the command line again |
| "too big. The program and its variables must end before C000h", when compiling, or "This program is too big", when opening it | The program and its variables go beyond BFFFh. Move the large arrays to a block |
| "This program needs ARdesk 2.0" | It has been opened outside ARdesk |
| The program does not appear in the group on ARdesk HD | `AR_HD` is missing in `AR_PROGRAM` |
| It hangs when entering a function | A large array inside it: declare it `static` |
| The data change, but the window does not | `AR_Redraw` is missing after changing them |
| A control does nothing | Its function is 0, or `.form` is missing in the window |
| A text of an array is wrong | With SDCC 3.6.0, a text put directly in a `void *` field: declare it first in its own array of letters |
| The compiler rejects `{ text[1], 40 }` in an `AR_Field` ("pointer types incompatible" or "not a constant expression") | `text` is an array of two dimensions: write `&text[1][0]` |
| The linker says that `__mulint` or similar names are missing | The SDCC library for the Z80 is missing: check its installation |
| The linker says that `_sprintf` is missing | The SDCC library for the Z80 has been modified (this is sometimes done for Fusion-C): add `fusion.lib` or install the original one. See [SDCC and Fusion-C](start.md#fusionc) |
| The library has been changed and nothing changes | Compile it again with `buildlib.bat` or `buildlib.sh` |
