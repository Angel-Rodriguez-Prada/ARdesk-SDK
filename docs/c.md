# Programming in C

[ARdesk SDK](../README.md) · [Español](c.es.md)

The library for writing ARdesk programs in C with the SDCC compiler: how to start, every function and the rules.

To start from scratch, the course [Programa para ARdesk en C](http://msxclub.es/cursos/c-ardesk), at msxclub.es (in Spanish).

## Chapters

1. [Programming ARdesk in C](#intro)
2. [The first program](#primero)
3. [The program](#programa)
4. [The windows](#ventanas)
5. [The events](#eventos)
6. [The menus](#menus)
7. [The controls](#controles)
8. [Lists and tabs](#listas)
9. [Alerts and dialogs](#avisos)
10. [Drawing](#dibujar)
11. [The pictures](#imagenes)
12. [The files](#ficheros)
13. [Clipboard, printer and memory](#datos)
14. [One program for both versions](#dos-versiones)
15. [Only on ARdesk HD](#solo-hd)
16. [With other libraries](#otras)
17. [Rules and limits](#normas)

<a id="intro"></a>

## Programming ARdesk in C

This manual describes the ARdesk C library: windows, menus, controls, lists, alerts, drawing, files, clipboard, printer and memory. It is intended for people who can program in C; no knowledge of Z80 assembly language or of the system calls is needed.

A program made with the library is a single .ARP file that works on both versions of ARdesk:

| Version | Screen | Colours |
|---|---|---|
| **ARdesk** (the classic one) | MSX2, 512 x 212 dots | 4 (16 with a V9968 or V9990) |
| **ARdesk HD** | V9990, 640 x 480 dots | 16 |

<a id="necesita"></a>

### What is needed

- **SDCC**, the C compiler, version 3.6.0 or later: [https://sdcc.sourceforge.net](https://sdcc.sourceforge.net). The library has been tested with versions 3.6.0 and 4.6.0. Its programs (`sdcc`, `makebin`) must be in the PATH.
- **The ARdesk programming kit**, `ARDESK-PROG.ZIP`. The library is in its `C` folder.
- **ARdesk 2.0 or later**, on an MSX or an emulator, to try the program.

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

<a id="licencia"></a>

### The licence

The library and its examples are under the MIT licence (`LICENSE-PROG.TXT`). The programs made with it belong to their author, free or commercial.

<a id="primero"></a>

## The first program

<a id="compilar"></a>

### Compiling the example

On Windows, double-click `compile.bat`, inside `examples\hello`. On Linux and Mac, run `sh compile.sh` in the same folder. The result is `HELLO.ARP`. If there is an error, see [If something fails](#fallos).

To put it on the MSX:

1. Copy `HELLO.ARP` into the folder of an ARdesk group: `APLICAC`, `UTILIDAD`, `INTERNET` or `JUEGOS`. The file name has 8 letters at most.
2. Open that group. The program appears with its name and its icon.
3. Open it with a double click.

![The hello example on ARdesk](img/hello.png)

*The hello example on ARdesk*

![The same file on ARdesk HD](img/hellohd.png)

*The same file on ARdesk HD*

<a id="minimo"></a>

### A minimal program

```
#include "ardesk.h"

AR_PROGRAM("My program", AR_CLASSIC + AR_HD);

static const AR_Window window = {
    AR_CENTER, AR_CENTER, 240, 80, "My program", AR_W_MOVE
};

static void draw(void)
{
    AR_DrawText(16, 16, "Hello");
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

- `AR_PROGRAM` sets the name of the program and the versions of ARdesk it is for.
- `main` starts with ARdesk's screen already open. Returning from `main` goes back to the desktop.
- `AR_OpenWindow` opens the window. If it cannot, it returns 0.
- `AR_NextEvent` waits until something happens and tells what it was: a key, a click, a menu option, a request to draw again.

ARdesk takes care of the mouse, the menus, the window frames and the scroll bars. The program only draws the inside of its window, and must be able to repeat that drawing whenever ARdesk asks for it.

To try it, save it as `myprog.c` in the `C` folder, open the command line there and compile it with `arcc.bat MYPROG.ARP myprog.c` (Windows) or `sh arcc.sh MYPROG.ARP myprog.c` (Linux and Mac). Then copy `MYPROG.ARP` to the MSX.

<a id="nuevo"></a>

### Making a new program

1. Copy the `examples\hello` folder under another name, next to `hello`.
2. In `compile.bat` (or `compile.sh`), change `HELLO.ARP` and `hello.c` to the names of the new program.
3. Change the name in `AR_PROGRAM` (12 letters at most) and draw the icon (see [The icon](#icono)).

To compile from the command line, in the `C` folder:

```
arcc.bat MYPROG.ARP one.c two.c
sh arcc.sh MYPROG.ARP one.c two.c
```

- The first name is that of the program; after it come its `.c` files and, if there are any, other libraries (`.rel` or `.lib`).
- The `SDCC_FLAGS` variable adds options when compiling (for example, `-Ifolder` or `--opt-code-size`), and `SDCC_LINK`, when linking.
- A folder is left next to the program, `tmp-MYPROG`, with what the compiler makes. The `.map` file gives the address of each function and each variable.

Only the functions of the library that are used go into the program.

<a id="tasks"></a>

### The second example

`examples\tasks` is a complete program, a to-do list: menus, a field to write in, a list with check boxes, open and save, the clipboard and the printer. It is compiled in the same way as `hello`.

![The tasks example](img/tasks.png)

*The tasks example*

<a id="puzzle"></a>

### The third example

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

Without `AR_FULLSCREEN`, the program is one more window on the desktop. This is recommended: it opens faster and, by clicking outside its window, the user goes back to the desktop without closing it.

<a id="icono"></a>

### The icon

The icon has 20 rows of 32 dots. It is drawn in the source, with the dots in groups of 4: `_` transparent, `X` black, `O` white and `G` grey. Without it, the program appears with the general icon.

```
#include "ardesk_icon.h"

AR_ICON = {
    AR_ROW(____,____,____,____,____,____,____,____),
    AR_ROW(____,XXXX,XXXX,XXXX,XXXX,XXXX,X___,____),
    AR_ROW(____,XOOO,OOOO,OOOO,OOOO,OOOO,XX__,____),
    /* ... up to 20 rows */
};
```

ARdesk HD uses its general icon for these programs.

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

<a id="memoria"></a>

### The memory

- The program and its variables take from 0100h to BFFFh: a little less than 48 KB. If it does not fit, an alert is shown when opening it and the desktop comes back.
- The variables start as 0 or with the value they are given, as in any C program.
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
| `unsigned char AR_GetVersion(void)` | The version of the system: 8, ARdesk 2.0; 9, ARdesk 2.1 |
| `unsigned char AR_GetLanguage(void)` | The language chosen: 0 Spanish, 1 English, 2 Galician, 3 Basque, 4 German, 5 Dutch, 6 Catalan, 7 French, 8 Portuguese |
| `void AR_Exit(void)` | Goes back to ARdesk from anywhere in the program. It does not return |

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

## The windows

<a id="describir"></a>

### Describing a window

```
#define ID_NEW   1
#define ID_QUIT  2

static const AR_Button buttons[] = {
    { "New", ID_NEW },
    { "Quit", ID_QUIT },
    { 0, 0 }                        /* the end */
};

static const AR_Window window = {
    AR_CENTER, AR_CENTER,           /* x, y */
    320, 130,                       /* width and height, with the frame */
    "My window",
    AR_W_BUTTONS + AR_W_STATUS + AR_W_MOVE,
    buttons
};
```

| Field | Contents |
|---|---|
| `x`, `y` | The corner, in dots of the screen. `AR_CENTER`: in the middle. x is a multiple of 8 |
| `width`, `height` | The width and height of the whole window. The width is a multiple of 8 |
| `title` | The title; 0, none |
| `parts` | The parts, added together (the next table) |
| `buttons` | The buttons; 0, none |
| `min_width`, `min_height` | The smallest size, if it can be resized |
| `v_total`, `v_view`, `v_pos` | The vertical bar: the total, what is seen and the position |
| `h_total`, `h_view`, `h_pos` | The horizontal bar, in the same way |

The fields at the end that are not used can be left out.

| Part | Meaning |
|---|---|
| `AR_W_BUTTONS` | A row of buttons under the title |
| `AR_W_STATUS` | A status line, at the bottom |
| `AR_W_VSCROLL`, `AR_W_HSCROLL` | The scroll bars |
| `AR_W_MOVE` | It can be moved |
| `AR_W_RESIZE` | It can be resized |
| `AR_W_MENUS` | A menu bar |
| `AR_W_NO_FRAME` | Without a frame |

> **Note:** The title, the buttons and the other texts stay in the memory of the program: they cannot be erased or reused while the window is open. To change them, use `AR_SetTitle` and `AR_SetButtons`.

<a id="fun-ventanas"></a>

### The functions

| Function | What it does |
|---|---|
| `unsigned char AR_OpenWindow(const AR_Window *window)` | Opens the window and returns its number, from 1 to 8. 0: it could not be opened (`AR_error`) |
| `unsigned char AR_CloseWindow(unsigned char window)` | Closes it. It returns an error |
| `unsigned char AR_RedrawWindow(unsigned char window)` | Asks to draw it again: `AR_EV_DRAW` comes. 0: the whole screen |
| `unsigned char AR_SetTitle(unsigned char window, const char *title)` | Changes the title |
| `unsigned char AR_SetButtons(unsigned char window, const AR_Button *buttons)` | Changes the buttons. 0: none |
| `unsigned char AR_SetStatus(const char *text)` | Writes the status line of the top window. 0: empty. The text is not copied: it has to be `static` or outside the functions |
| `unsigned char AR_SetScroll(unsigned char window, const AR_Scroll *scroll)` | Changes the scroll bars |
| `unsigned char AR_GetInside(AR_Rect *rect)` | The inside of the top window: `x` and `y`, on the screen, and `width` and `height`, what there is to draw in |

The windows of the program are closed when it ends.

<a id="barras"></a>

### The scroll bars

The program tells how much there is in total, how much is seen and the position, in the unit it prefers (rows, for example). When the user moves the bar, `AR_EV_SCROLL` comes with the new position in `value`, and the program draws from there.

```
    static AR_Scroll scroll;

    scroll.v_total = rows;          /* the rows there are */
    scroll.v_view = 10;             /* those that fit */
    scroll.v_pos = first;           /* the first one seen */
    AR_SetScroll(win, &scroll);
```

<a id="eventos"></a>

## The events

`AR_NextEvent` waits for the next event, leaves it in an `AR_Event` and returns its type. `AR_PollEvent` does the same without waiting: if there is nothing, it gives `AR_EV_NONE`.

| Event | When | What it brings |
|---|---|---|
| `AR_EV_NONE` | Nothing has happened (`AR_PollEvent`), or a control has already used it |  |
| `AR_EV_KEY` | A key | `code` |
| `AR_EV_CLICK` | The left button of the mouse | `x`, `y`, `screen_x`, `screen_y`, `window` |
| `AR_EV_RIGHT_CLICK` | The right button | The same |
| `AR_EV_FRAME` | A frame of the screen has passed (1/50 or 1/60 of a second) with nothing else: to animate |  |
| `AR_EV_MENU` | A menu option | `value`, its number |
| `AR_EV_MENU_NONE` | A menu closed without choosing |  |
| `AR_EV_BUTTON` | A button of the window | `value`, its number |
| `AR_EV_CLOSE` | The close box | `window` |
| `AR_EV_SCROLL` | A scroll bar | `code`: 0 vertical, 1 horizontal; `value`: the position |
| `AR_EV_RESIZE` | The window, moved or with another size | `window` |
| `AR_EV_DRAW` | The inside has to be drawn: it is blank | `window` |
| `AR_EV_STATUS` | Reserved: not used |  |

- With `AR_EV_DRAW` and `AR_EV_RESIZE`, **the whole inside is drawn**, the status line too. ARdesk cuts it to what is needed.
- `x` and `y` are counted from the corner of the inside of the window, as when drawing; `screen_x` and `screen_y`, from that of the screen.
- `AR_EV_CLOSE` does not close anything: the program decides, and it can ask first if there are unsaved changes.

<a id="teclas"></a>

### The keys

`code` is the letter, or one of these values:

| Name | Key | Name | Key |
|---|---|---|---|
| `AR_KEY_ENTER` | RETURN | `AR_KEY_ESC` | ESC |
| `AR_KEY_TAB` | TAB | `AR_KEY_BS` | BS |
| `AR_KEY_DEL` | DEL | `AR_KEY_HOME` | HOME |
| `AR_KEY_UP` | Cursor up | `AR_KEY_DOWN` | Cursor down |
| `AR_KEY_LEFT` | Cursor left | `AR_KEY_RIGHT` | Cursor right |

- CTRL and a letter are checked with `AR_CTRL`: `case AR_CTRL('S'):`.
- Without a mouse, the cursor keys with CTRL move the pointer, and SELECT is the click. The cursor keys on their own reach the program.
- The keys F1 to F10 write their text, letter by letter: they do not come as a key.

<a id="raton"></a>

### The mouse and the keys held down

| Function | What it does |
|---|---|
| `unsigned char AR_NextEvent(AR_Event *event)` | Waits for the next event and returns its type |
| `unsigned char AR_PollEvent(AR_Event *event)` | The same, without waiting |
| `unsigned char AR_GetMouse(AR_Mouse *mouse)` | The mouse at this moment: `buttons` (1 left, 2 right, added together) and `x`, `y`, from the inside of the window. It returns the buttons |
| `unsigned char AR_GetModifiers(void)` | What is held down, added together: 1 SHIFT, 2 CTRL, 4 GRAPH, 16 CODE |

To follow the mouse while its button is held down:

```
    AR_Mouse m;

    while (AR_GetMouse(&m) & 1) {
        AR_FillRect(AR_BLACK, m.x, m.y, 2, 2);
        AR_PollEvent(&ev);
    }
```

What comes to `ev` meanwhile does not come again: if it is `AR_EV_DRAW` or `AR_EV_RESIZE`, the program has to draw the window at the end.

<a id="largos"></a>

### Long work

For long work, set the wait pointer with `AR_Wait(1)` and look at `AR_PollEvent` from time to time, so that it can be stopped with ESC. If the window had to be drawn meanwhile, ask for it again at the end:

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
        AR_RedrawWindow(win);       /* AR_EV_DRAW will come */
```

<a id="menus"></a>

## The menus

The window needs the part `AR_W_MENUS`. Only one window at a time can have menus.

```
static const AR_MenuItem file_items[] = {
    { "Open...", "^O", ID_OPEN, 0 },
    { "Save", "^S", ID_SAVE, AR_SWITCH(0) },
    AR_MENU_LINE,
    { "Quit", 0, ID_QUIT, 0 },
    AR_MENU_END
};
static const AR_Menu menus[] = {
    { "File", file_items },
    { 0, 0 }
};
```

```
    AR_SetMenus(win, menus);
```

- Each option has its text, the shortcut shown at the right, a number and a switch.
- The shortcut is only a text: the key comes as `AR_EV_KEY` and the program attends to it.
- When an option is chosen, `AR_EV_MENU` comes with its number in `value`. The number cannot be 0xFFFE.
- `AR_MENU_LINE` is a line and `AR_MENU_END`, the end.
- At most, 8 menus of 14 options.

<a id="interruptores"></a>

### Options turned off and checked

There are 16 switches, from 0 to 15. An option with `AR_SWITCH(n)` follows the state of switch n; with a 0 it can always be chosen. At the start, all of them are `AR_ON`.

| State | The option |
|---|---|
| `AR_OFF` | In grey: it cannot be chosen |
| `AR_ON` | Normal |
| `AR_CHECKED` | With a mark in front |

```
    AR_SetSwitch(0, AR_OFF);        /* Save, in grey */
```

<a id="menu-lista"></a>

### A part that changes

A list of options that changes while the program runs, such as the latest documents:

```
static AR_MENU_ENTRIES(recent, 4) = { 0 };      /* 4 at most */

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

When one is chosen, `value` is the number of the list (`ID_RECENT`) and `code`, that of the option (`number`).

<a id="fun-menus"></a>

### The functions

| Function | What it does |
|---|---|
| `unsigned char AR_SetMenus(unsigned char window, const AR_Menu *menus)` | Puts the menus in the window. 0: takes them away |
| `unsigned char AR_ContextMenu(const AR_MenuItem *items)` | Opens a menu next to the pointer: for `AR_EV_RIGHT_CLICK`. What is chosen comes as `AR_EV_MENU` |
| `void AR_SetSwitch(unsigned char n, unsigned char state)` | Changes a switch |

In the programs that copy and paste, the menu of the right button has Cut, Copy, Paste, a line and Select all, with `^X`, `^C`, `^V` and `^A`.

<a id="controles"></a>

## The controls

A form is a group of controls, up to 16, in the top window: texts, buttons, check boxes, fields.

![Controls, a list, tabs and two ellipses](img/controls.png)

*Controls, a list, tabs and two ellipses*

```
static char user[21];
static AR_Field user_field = { user, 20 };      /* 20 letters and the 0 */
static unsigned char bold;

#define C_USER  1
#define C_BOLD  2
#define C_OK    3

static AR_FORM(form, 4) = { 4, C_USER, {
    AR_CTL_LABEL(8, 8, "Name"),
    AR_CTL_FIELD(72, 8, 160, &user_field),
    AR_CTL_CHECK(72, 28, "Bold", &bold),
    AR_CTL_BUTTON(72, 48, 0, "OK", AR_DEFAULT)
} };

static void draw_form(void)                     /* also with AR_EV_DRAW */
{
    AR_FillRect(AR_C_WINDOW, 0, 0, 640, 480);
    AR_DrawForm(&form);
}
```

The 4 is the number of controls, and `C_USER`, the one that gets the keys at the start (`AR_NONE`, none). The controls are numbered from 0. In the loop, each event is given to the form first:

```
    AR_NextEvent(&ev);
    switch (AR_FormEvent(&form, &ev)) {
    case C_OK:
        AR_Message(user);
        break;
    }
    switch (ev.type) {              /* the other events */
    case AR_EV_DRAW:
        draw_form();
        break;
    }
```

`AR_FormEvent` returns the number of the control that has been pressed or changed, or `AR_NONE`. If the event was for the form, its type becomes `AR_EV_NONE`.

<a id="tipos"></a>

### The types

| Control | What it is |
|---|---|
| `AR_CTL_LABEL(x, y, text)` | A text |
| `AR_CTL_BUTTON(x, y, width, text, def)` | A button. Width 0: that of its text. `def`: `AR_DEFAULT`, the one pressed with RETURN; 0, the others |
| `AR_CTL_CHECK(x, y, text, &value)` | A check box: the value is 0 or 1 |
| `AR_CTL_RADIO(x, y, text, &value, n)` | An option of a group: those that share the value. This is number n |
| `AR_CTL_FIELD(x, y, width, &field)` | A field to write in (an `AR_Field`) |
| `AR_CTL_CHOICE(x, y, width, texts, &value, n)` | A list that drops down. `texts`: an array of n texts, 16 at most |
| `AR_CTL_SEGMENTS(x, y, width, "One\0Two\0Three", &value, n)` | n buttons in a row, one of them selected. The width is that of each one, 255 at most |

- The values are `unsigned char` variables of the program: the library changes them, and the program reads them.
- x goes 4 by 4. Each control is `AR_screen.control_height` high.
- In `AR_CTL_SEGMENTS`, if a text starts with a digit, close the quotes before it: `"1\0" "2\0" "3"`.
- On ARdesk HD the controls are for a grey window: before drawing them, it is filled with `AR_C_WINDOW`, as in the example. On ARdesk that colour is white.

<a id="campos"></a>

### The fields

An `AR_Field` has the text, the letters that fit (63 at most; the text takes one more, for the 0) and, if wanted, a filter: with `AR_DigitsOnly` only digits can be written.

```
static char age[4];
static AR_Field age_field = { age, 3, { 0 }, AR_DigitsOnly };
```

The field gets the letters, BS, DEL and the left and right cursor keys. CTRL with a letter, ESC and the up and down cursor keys are left for the program. The text can be changed at any time, within the letters that fit; after that, call `AR_DrawControl`.

<a id="fun-controles"></a>

### The functions

| Function | What it does |
|---|---|
| `unsigned char AR_DrawForm(void *form)` | Draws the whole form |
| `unsigned char AR_FormEvent(void *form, AR_Event *event)` | Attends to an event. It returns the control used, or `AR_NONE` |
| `unsigned char AR_DrawControl(void *form, unsigned char n)` | Draws a control: after changing its value |
| `unsigned char AR_SetFocus(void *form, unsigned char n)` | The control that gets the keys, or `AR_NONE` |
| `unsigned char AR_DisableControl(void *form, unsigned char n, unsigned char off)` | 1: turns it off; 0: turns it on |

The place of a control is changed in `form.control[n].x`, `.y` and `.width`, before drawing it. A control with `AR_F_HIDDEN` in `.flags` is not seen; with `AR_F_DISABLED` it is turned off.

<a id="listas"></a>

## Lists and tabs

<a id="lista"></a>

### A list with columns

The list does not keep the data: it asks a function of the program for the text of each cell when it needs it.

```
static const char *cell(unsigned int row, unsigned char column) AR_API
{
    return column ? sizes[row] : names[row];
}

static const AR_Column columns[] = {
    { 4, 100, 0, "Name" },                      /* x, width */
    { 112, 48, AR_RIGHT, "Size" },              /* to the right */
    AR_COLUMNS_END
};

static AR_List list = {
    8, 8, 200, 80,                              /* x, y, width, height */
    25,                                         /* how many rows */
    0,                                          /* the first one seen */
    AR_NO_ROW,                                  /* the selected one: none */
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

- `AR_L_TITLES`: with the titles of the columns, 8 at most.
- `AR_L_CHECKS`: with a check box in each row. The list then has another function, after the flags, which gives the state of the check box and changes it when `toggle` is 1:

```
static unsigned char check(unsigned int row, unsigned char toggle) AR_API
{
    if (toggle)
        marks[row] ^= 1;
    return marks[row];
}
```

> **Note:** The functions that the list calls have `AR_API` and cannot call the library. `AR_List` and `AR_Tabs` cannot be `const`: the system writes in them.

`AR_ListEvent` returns what has happened. The row is in `event.value`:

| Value | What has happened |
|---|---|
| `AR_LIST_NONE` | Nothing |
| `AR_LIST_ROW` | Another row is selected |
| `AR_LIST_DOUBLE` | A double click on a row |
| `AR_LIST_TITLE` | A click on a title: the column is in `event.code` |
| `AR_LIST_CHECK` | A check box has changed |

Give it every event, `AR_EV_FRAME` too: with it, the list moves while its bar is held down. If there is also a form, `AR_FormEvent` goes first.

| Function | What it does |
|---|---|
| `unsigned char AR_DrawList(AR_List *list)` | Draws the whole list |
| `unsigned char AR_RefreshList(AR_List *list)` | Only the rows: after changing `rows` or what they say. If there are fewer now, `first` and `selected` go to rows that exist |
| `unsigned char AR_SelectRow(AR_List *list, unsigned int row)` | Selects a row (or `AR_NO_ROW`) and leaves it in view |
| `unsigned char AR_ListEvent(AR_List *list, AR_Event *event)` | Attends to an event |

<a id="pestanas"></a>

### The tabs

```
static const char * const tab_names[] = { "General", "Colour", "Network" };
static AR_Tabs tabs = { 0, 0, 312, 3, 0, tab_names };   /* 3; 0 is selected */
```

```
    if (AR_TabsEvent(&tabs, &ev) == AR_TAB_SELECT)
        draw();                     /* tabs.selected is already the new one */
```

The tabs, 16 at most, are `AR_screen.tab_height` high. With `AR_TABS_CLOSE` in `flags` they have a close box; with `AR_TABS_DISABLED` they are turned off. `marked` has a bit for each tab, to put a mark on it.

| Function | What it does |
|---|---|
| `unsigned char AR_DrawTabs(AR_Tabs *tabs)` | Draws the tabs |
| `unsigned char AR_SelectTab(AR_Tabs *tabs, unsigned char tab)` | Selects one |
| `unsigned char AR_TabsEvent(AR_Tabs *tabs, AR_Event *event)` | Attends to an event: `AR_TAB_NONE`, nothing; `AR_TAB_SELECT`, another one is selected; `AR_TAB_CLOSE`, the close box of `event.value` |

<a id="avisos"></a>

## Alerts and dialogs

These functions wait for the user's answer and return with it.

```
static const char * const yes_no[] = { "Yes", "No", 0 };
```

```
    if (AR_Alert("Delete the game?", yes_no) == 0)
        AR_Message("Deleted.");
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
| `void AR_Wait(unsigned char on)` | The wait pointer: 1, on; 0, off. It goes away with the next `AR_NextEvent` |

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
```

```
    if (AR_ShowDialog(&dialog) == 0)
        new_game();
```

| Field | What it is |
|---|---|
| `AR_DLG_TEXT(label, text, max)` | A line of text, of 60 letters at most |
| `AR_DLG_FILE_NAME(label, name)` | A file name: 13 bytes |
| `AR_DLG_OPTION(label, &value, texts, n)` | One option of n |
| `AR_DLG_CHECK(label, &value)` | A check box |

With the last button (or ESC) no value changes, if there is more than one button.

<a id="dibujar"></a>

## Drawing

Drawing goes to the top window or, after `AR_EV_DRAW`, to the one that asked for it. x and y start at the top left corner of the inside. What goes beyond it is cut.

| Function | What it does |
|---|---|
| `unsigned char AR_FillRect(unsigned char color, int x, int y, int width, int height)` | A filled rectangle |
| `unsigned char AR_DrawFrame(unsigned char color, int x, int y, int width, int height)` | Only the border |
| `unsigned char AR_DrawLine(unsigned char color, int x1, int y1, int x2, int y2)` | A line |
| `unsigned char AR_DrawEllipse(unsigned char color, int x, int y, int rx, int ry)` | An ellipse: the centre, the radius across and the radius down, 0 to 1023 |
| `unsigned char AR_FillEllipse(unsigned char color, int x, int y, int rx, int ry)` | A filled ellipse |
| `AR_DrawPoint(color, x, y)` | A point |
| `unsigned char AR_DrawText(int x, int y, const char *text)` | A text in black on the background of the window. 120 letters at most; character 10 goes to another line. If it starts to the left of the window (a negative x), it is not drawn |
| `unsigned char AR_DrawTextColor(int x, int y, const char *text, unsigned char ink, unsigned char paper, unsigned char style)` | A text with its ink, its background and its style (0, or `AR_BOLD`) |
| `unsigned int AR_TextWidth(const char *text)` | How wide a text is, of 160 letters at most |
| `unsigned char AR_DrawFixed(int x, int y, const char *text, unsigned char count, unsigned char ink, unsigned char paper, unsigned char style)` | The 80 column font of the MSX, all the letters as wide: `count` letters, 80 at most. Style: 0, or `AR_UNDERLINE` |
| `unsigned char AR_DrawFixedColors(int x, int y, const char *text, const unsigned char *colors, unsigned char count)` | The same, with a colour for each letter: `colors` has a byte per letter, `AR_INK_PAPER(ink, paper)`, with the ink from 0 to 15 and the paper from 0 to 7 (not those of the interface, like `AR_C_FRAME`), and `+ AR_LETTER_UNDERLINE` if it is underlined. `count`, up to 255 |
| `unsigned char AR_MoveArea(int x, int y, int width, int height, int to_x, int to_y)` | Copies an area of the window to another place in it, for example to scroll what is drawn |
| `unsigned char AR_Draw(const unsigned char *orders)` | A list of orders: see [Several orders at once](#ordenes) |

- On ARdesk, the x of a text goes 4 by 4; with `AR_DrawFixed`, 2 by 2.
- `AR_DrawFixed` takes any code, from 0 to 255. Each letter measures `AR_screen.fixed_width` by `AR_screen.fixed_height` dots. On ARdesk HD, letters whose full height does not fit are not drawn.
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

```
static unsigned char picture;
```

```
    picture = AR_NewPicture(160, 64);
    if (picture == AR_FAILED) {
        AR_Message("There is no memory for the picture.");
        return;
    }
    AR_DrawInto(picture);                       /* from here on, in it */
    AR_FillRect(AR_CYAN, 0, 0, 160, 64);
    AR_FillEllipse(AR_YELLOW, 80, 32, 40, 20);
    AR_DrawInto(AR_THE_WINDOW);                 /* and in the window again */
```

A new picture has anything in it: draw all of it before using it. While drawing in it, x and y start at its corner.

With `AR_EV_DRAW` it is copied to the window:

```
    AR_DrawPicture(picture, 0, 0, 8, 8, 160, 64);
```

| Function | What it does |
|---|---|
| `unsigned char AR_NewPicture(unsigned int width, unsigned int height)` | Asks for a picture. It returns its number, or `AR_FAILED` if there is no room |
| `unsigned char AR_FreePicture(unsigned char picture)` | Frees it. When the program ends, they are all freed |
| `unsigned char AR_DrawInto(unsigned char picture)` | From now on, everything that draws, draws in that picture. `AR_THE_WINDOW`: in the window again |
| `unsigned char AR_DrawPicture(unsigned char picture, int from_x, int from_y, int x, int y, int width, int height)` | Copies a part of the picture, from `from_x`, `from_y`, to the position `x`, `y` |
| `unsigned char AR_DrawFigure(unsigned char picture, int from_x, int from_y, int x, int y, int width, int height)` | The same, without the points of colour `AR_LIGHT_GRAY`: what is behind is seen |

<a id="sitio-imagenes"></a>

### How much fits

|  | ARdesk | ARdesk HD |
|---|---|---|
| Pictures | 8 | 8 |
| The largest one | 512 x 80 | 1022 x 362 |
| All of them | 80 lines; each picture takes whole lines, 16 by 16 | What the open windows leave free |

- With `AR_FULLSCREEN`, ARdesk has 208 more lines, and the largest picture is 512 x 208.
- On ARdesk HD, ask for the large pictures before opening the window.
- Always check whether `AR_NewPicture` returns `AR_FAILED`.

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

The colour `AR_LIGHT_GRAY` of a figure is transparent. To move it, put back the background where it was and draw it where it goes, for example with each `AR_EV_FRAME`:

```
    AR_DrawPicture(picture, bx, 24, 8 + bx, 32, 24, 16);    /* the background, where it was */
    bx += 4;
    AR_DrawFigure(ball, 0, 0, 8 + bx, 32, 24, 16);          /* the figure, where it goes */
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

The paths are those of MSX-DOS 2 and are always complete: `"A:\\FOLDER\\NAME.EXT"` (in C, the backslash is written twice). A path takes 64 bytes at most.

<a id="entero"></a>

### A whole file

```
static char text[4001];
```

```
    size = AR_LoadFile(file_path, text, 4001);
    if (AR_error)
        AR_Message("It could not be read.");
    if (size > 4000) {
        size = 0;
        AR_Message("The file is too long.");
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

`AR_ChooseFile` opens ARdesk's window for choosing a file. It returns 1, or 0 if it is cancelled.

`unsigned char AR_ChooseFile(unsigned char mode, const char *title, char *path, char *name, const char *types)`

```
static char doc_path[64];                       /* "": the current folder */
static char doc_name[13] = "NOTES.TXT";
```

```
    if (AR_ChooseFile(AR_TO_OPEN, "Open a text", doc_path, doc_name, "TXTDOC")) {
        size = AR_LoadFile(doc_path, text, 4000);
        if (AR_error)
            AR_Message("It could not be read.");
    }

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
| `unsigned char AR_FileExists(const char *path)` | 1 if it exists. 0: it does not, or it could not be checked (`AR_error`) |
| `unsigned char AR_DeleteFile(const char *path)` | Deletes it. It returns an error |
| `unsigned char AR_RenameFile(const char *path, const char *name)` | Changes its name: `name`, without the folder |
| `unsigned char AR_FindFirst(const char *pattern, unsigned char attributes, AR_FileInfo *info)` | Finds the first file of a folder |
| `unsigned char AR_FindNext(AR_FileInfo *info)` | The next one. `AR_ERR_NOT_FOUND`: there are no more |
| `unsigned char AR_GetFolder(char *path)` | ARdesk's folder, with the last backslash: 64 bytes |
| `unsigned char AR_GetDosError(void)` | The MSX-DOS 2 number of the last error |

```
    for (e = AR_FindFirst("A:\\*.TXT", 0, &info); !e; e = AR_FindNext(&info))
        add_name(info.name, info.size);
```

`attributes` tells what else to find, besides the usual files: `AR_A_FOLDER` (folders), `AR_A_HIDDEN` (hidden ones), `AR_A_SYSTEM` (those of the system). `info` has `name`, `size`, `attributes` (also with `AR_A_READ_ONLY`, read only), `date` and `time`. The date is read with `AR_DAY(date)`, `AR_MONTH(date)` and `AR_YEAR(date)`, and the time, with `AR_HOUR(time)` and `AR_MINUTE(time)`.

<a id="datos"></a>

## Clipboard, printer and memory

<a id="portapapeles"></a>

### The clipboard

It keeps a text, and it is the same for all the programs.

| Function | What it does |
|---|---|
| `unsigned int AR_ClipboardSize(void)` | The letters it has; 0, empty |
| `unsigned char AR_SetClipboard(const char *text, unsigned int size)` | Copies a text: 16381 letters at most |
| `unsigned int AR_GetClipboard(char *text, unsigned int max)` | Pastes it into `text`: up to `max` letters and a 0. It returns the letters |

<a id="impresora"></a>

### The printer

It is written line by line, and ARdesk prints while the user goes on working, on the printer chosen by the user.

```
    if (!AR_PrintOpen("List")) {
        AR_PrintLine("Shopping", AR_PRINT_BOLD + AR_PRINT_CENTER);
        AR_PrintLine("Bread", 0);
        AR_PrintClose();
    }
    if (AR_error)
        AR_Message("It could not be printed.");
```

| Function | What it does |
|---|---|
| `unsigned char AR_PrintOpen(const char *name)` | Starts a job. The name is the one seen in the queue; 0, none |
| `unsigned char AR_PrintLine(const char *text, unsigned char format)` | A line: 200 letters at most |
| `unsigned char AR_PrintPage(void)` | Goes to another page |
| `unsigned char AR_PrintClose(void)` | Ends it, and it starts printing |
| `unsigned char AR_PrintCancel(void)` | Cancels it: nothing is printed |

The format of a line is 0 or the sum of `AR_PRINT_BOLD`, `AR_PRINT_ITALIC`, `AR_PRINT_UNDERLINE` and one alignment: `AR_PRINT_CENTER`, `AR_PRINT_RIGHT` or `AR_PRINT_JUSTIFY`.

<a id="bloques"></a>

### Big data: the blocks

The data that do not fit in the program are kept in a block, as big as needed. The library shares it out in the memory that ARdesk gives, and the program uses it as one piece.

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

<a id="dos-versiones"></a>

## One program for both versions

|  | ARdesk | ARdesk HD |
|---|---|---|
| Screen | 512 x 212, dots twice as high as wide | 640 x 480, almost square dots |
| Colours | 4 (16 with a V9968 or V9990) | 16 |
| Letter | 8 x 8 dots | 15 dots high; each letter has its own width |
| Background of the window (`AR_C_WINDOW`) | White | Grey |

For the same program to look right on both:

1. Put `AR_CLASSIC + AR_HD` in `AR_PROGRAM`.
2. Make the window 512 x 212 at most, or choose its size with `AR_IsHD()` before opening it.
3. Place the controls and the lists with the measures of `AR_screen` and `AR_GetInside`, not with fixed numbers.
4. Measure the texts with `AR_TextWidth`.
5. Fill the background with `AR_C_WINDOW` before drawing.
6. Use the colours of the interface, except in pictures.
7. Choose the size of the pictures with `AR_IsHD()`: on ARdesk there is less room (see [How much fits](#sitio-imagenes)).
8. What is in the chapter [Only on ARdesk HD](#solo-hd), only if `AR_IsHD()` is 1.

```
    AR_Rect r;

    AR_GetInside(&r);
    AR_FillRect(AR_C_WINDOW, 0, 0, r.width, r.height);
    form.control[C_OK].y = r.height - AR_screen.control_height - 8;
    list.height = form.control[C_OK].y - 16;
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

With `AR_EV_DRAW` the background and the sprites are drawn:

```
    AR_DrawPicture(field, 0, 0, ships.x, ships.y, 200, 100);
    AR_ShowSprites(field, &ships);
```

And to move them, for example with `AR_EV_FRAME`, change their positions and make one call:

```
    ships.sprite[0].x += 2;
    ships.sprite[1].y--;
    AR_DrawSprites(field, &ships);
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
- After changing positions, call `AR_DrawSprites` before asking for another event.
- To take sprites away, set them to `AR_SPRITE_OFF` and call `AR_DrawSprites`; then `count` can be lowered. Do the same before changing `width` or `height` to smaller ones.
- What has to stay on the background (a shot, an eaten piece) is painted in its picture with `AR_DrawInto`. To see it at once, draw it in the window too, or do again what is done with `AR_EV_DRAW`.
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

The colours change on the whole screen while the window is on top, on the desktop and in the interface too. ARdesk's come back when another window goes on top or the window is closed. Keep `AR_BLACK`, `AR_WHITE` and the grays easy to see: the windows are drawn with them.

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

There is also a style for `AR_DrawTextColor`, `AR_EACH_8`, that can be added to `AR_BOLD`: the font of the windows, each letter in 8 points, so that columns are aligned. It is only one line and does not paint the background. On ARdesk the style is not needed: its font is already like that.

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

To load two files, give them quite different names: ARdesk HD can confuse two names with the same letters in another order (`FONT12.LHD` and `FONT21.LHD`).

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
- `AR_DOUBLE`, added to the colour in `AR_DrawLine` or `AR_DO_LINE`, makes the line 2 points high. If it does not fit whole, it is 1 point high.

The icons: `AR_ICON_PROGRAM`, `AR_ICON_FOLDER`, `AR_ICON_TEXT`, `AR_ICON_HARD_DISK`, `AR_ICON_TRASH`, `AR_ICON_FLOPPY`, `AR_ICON_RAM_DISK`, `AR_ICON_BATCH`, `AR_ICON_PICTURE`, `AR_ICON_ARD`, `AR_ICON_DOCUMENT`, `AR_ICON_ROM`, `AR_ICON_BASIC`, `AR_ICON_DISK_IMAGE`, `AR_ICON_AREDIT`, `AR_ICON_PRINTER`, `AR_ICON_SHEET`, `AR_ICON_ARCALC`, `AR_ICON_APPLICATIONS`, `AR_ICON_INTERNET`, `AR_ICON_GAMES`, `AR_ICON_ARPAINT`, `AR_ICON_ARTERM`, `AR_ICON_MINES`, `AR_ICON_PACMAN`, `AR_ICON_INVADERS`, `AR_ICON_ARIRC`, `AR_ICON_MAIL`, `AR_ICON_FLEET`, `AR_ICON_WEB` and `AR_ICON_UTILITIES`.

<a id="hd-arrastrar"></a>

### Dragging something

While the mouse button is held down, an outline follows the pointer until it is released:

```
static AR_Rect piece = { 20, 20, 32, 32 };      /* x, y, width, height */
```

```
    if (ev.type == AR_EV_CLICK && ev.x >= piece.x && ev.x < piece.x + piece.width
        && ev.y >= piece.y && ev.y < piece.y + piece.height && AR_DragBox(&piece, 1)) {
        AR_FillRect(AR_C_WINDOW, 0, 0, 300, 200);
        AR_FillRect(AR_RED, piece.x, piece.y, piece.width, piece.height);
    }
```

| Function | What it does |
|---|---|
| `unsigned char AR_DragBox(AR_Rect *rect, unsigned char button)` | Call it when the click arrives. `button`: 1, the left one; 2, the right one. It returns 1 if it has moved, and `x` and `y` are already the new ones; 0, if it was only a click |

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
- Between the two calls, do not use the functions that draw, open alerts or wait for events. Read the keyboard with the BIOS or with another library.
- After `AR_ReturnScreen` the window may receive `AR_EV_DRAW`, as always.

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

1. **Only inside the window and with the functions of the library.** Do not write to the VDP, the palette, the sprites or the video memory, and do not change the screen mode.
2. **Repeat the drawing** with `AR_EV_DRAW` and `AR_EV_RESIZE`, at any moment.
3. **Check the errors.** Memory or disk space may run out: show an alert and go on.
4. Ask before losing changes: `AR_AskSave`.
5. Do not call the library from an interrupt, or from the functions that a list calls.
6. Close the files and silence the sound before ending.
7. The usual keys: `^C` copy, `^X` cut, `^V` paste, `^A` select all, `^Z` undo.

<a id="limites"></a>

### Limits

|  | At most |
|---|---|
| The program with its variables | A little less than 48 KB (0100h to BFFFh) |
| Windows | 8 |
| Windows with menus | 1 at a time |
| Menus, and options in each one | 8 and 14 |
| Menu switches | 16 |
| Controls in a form | 16 |
| Width of each button of `AR_CTL_SEGMENTS` | 255 |
| Letters in a field | 63 |
| Columns in a list | 8 |
| Tabs | 16 |
| Letters in `AR_DrawText` | 120 |
| Letters in `AR_DrawFixed` | 80 |
| Fonts loaded with `AR_LoadFont` | 8 (the title one, 2) |
| Sprites in `AR_SPRITES` | 16, of 32 x 32 |
| Rectangle of `AR_DragBox` | 127 x 255 |
| Letters in `AR_TextWidth` | 160 |
| Radius of an ellipse | 1023 |
| Pictures | 8 (see [How much fits](#sitio-imagenes)) |
| A block | 4080 KB, if there are |
| Letters in an alert | 160 |
| Buttons in an alert or a dialog | 3, of 20 letters |
| Fields in a dialog | 6 |
| Letters in `AR_AskText` and `AR_DLG_TEXT` | 60 |
| Letters of the name in `AR_AskSave` and `AR_AskReplace` | 40 |
| Letters of the title in `AR_ChooseFile`, and extensions | 40 and 16 |
| Clipboard | 16381 letters |

The library has no functions to create folders, use the network or undo.

<a id="fallos"></a>

### If something fails

| What happens | Cause |
|---|---|
| "SDCC? It must be in the PATH", when compiling | The system does not find the compiler: install SDCC and add its `bin` folder to the PATH. Open the command line again |
| "This program is too big", when compiling or opening it | The program and its variables go beyond BFFFh. Move the large arrays to a block |
| "This program needs ARdesk 2.0" | It has been opened outside ARdesk |
| The program does not appear in the group on ARdesk HD | `AR_HD` is missing in `AR_PROGRAM` |
| It hangs when entering a function | A large array inside it: declare it `static` |
| A text of an array is wrong | With SDCC 3.6.0, a text put directly in a `void *` field: declare it first in its own array of letters |
| The linker says that `__mulint` or similar names are missing | The SDCC library for the Z80 is missing: check its installation |
| The linker says that `_sprintf` is missing | The SDCC library for the Z80 has been modified (this is sometimes done for Fusion-C): install the original one |
| The library has been changed and nothing changes | Compile it again with `buildlib.bat` or `buildlib.sh` |
