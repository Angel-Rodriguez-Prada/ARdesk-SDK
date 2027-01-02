# Programming: getting started

[ARdesk SDK](../README.md) · [Español](start.es.md)

What ARdesk programs in C and in assembly language have in common: what to install, the first program, the rules and the correspondence between the two languages.

## Chapters

1. [Programming for ARdesk](#intro)
2. [Preparing the computer](#preparar)
3. [The first program](#primero)
4. [The program and ARdesk](#arp)
5. [The rules](#normas)
6. [From C to assembly language](#tabla)
7. [The licence](#licencia)

<a id="intro"></a>

## Programming for ARdesk

This manual describes what ARdesk programs in C and in Z80 assembly language have in common. It is intended for those who already program in one of the two languages. The other two manuals are the reference for each one:

| Manual | Contents |
|---|---|
| **Programming: getting started** | This one. What the two languages have in common |
| **Programming in C** | Every function of the C library |
| **Programming in assembly language** | Every system service, the registers and the memory |

To learn from scratch, the course [Program for ARdesk in C, from scratch](http://msxclub.es/en/cursos/c-ardesk), at msxclub.es.

<a id="que-es"></a>

### What an ARdesk program is

A program is a single file, with the extension `.ARP`, which also contains its name and its icon. It opens one or more windows, waits for the events (a key, a click, a menu option) and draws the inside of its windows each time ARdesk asks for it.

ARdesk takes care of the mouse, the menus, the window frames, the buttons, the scroll bars, the alerts and the file selector.

<a id="versiones"></a>

### ARdesk and ARdesk HD

|  | Screen | Colours |
|---|---|---|
| **ARdesk** (the classic version) | MSX2, 512 x 212 dots | 4 (16 with a V9968 or V9990) |
| **ARdesk HD** | V9990, 640 x 480 dots | 16 |

The same `.ARP` file can work on both, like the first program of this manual. To look right on both, the program places what it draws according to the size of its window.

<a id="dos-uno"></a>

### ARdesk 2.0 and ARdesk 2.1

The kit makes programs for ARdesk 2.0 or later. This is only available since ARdesk 2.1, in the classic version:

- Several programs open at the same time, and minimizing them.
- In the windows, each letter with its own width. On ARdesk 2.0, all of them are 8 dots wide. If the program measures its texts, it looks right on both.

Anything else that is only in ARdesk 2.1 is marked in its place, in each manual.

<a id="elegir"></a>

### C or assembly language

|  | C | Assembly language |
|---|---|---|
| Previous knowledge | C | Z80 assembly language and MSX-DOS 2 |
| The events and the window | Done by the library: it opens the window, attends to the user and calls the functions of the program | Done by the program, or by the programming files |
| The first program, without the icon | About 60 lines | About 180 lines |
| Size of the first program | 4 KB | 1 KB |
| Maximum size | A little under 48 KB, with large data in blocks | 48 KB, and more with banks |

<a id="preparar"></a>

## Preparing the computer

The programs are written and compiled on a computer with Windows, Linux or Mac, and then copied to the MSX.

<a id="paquete"></a>

### The programming kit

Unzip `ARDESK-PROG.ZIP` into a folder. Inside is `ARDESK-PROG`, with:

| Folder | Contents |
|---|---|
| `MANUAL` | The three manuals, in English and in Spanish |
| `C` | The C library, already compiled, and its examples |
| `INCLUDE` | The system files for programs in assembly language |
| `TEMPLATE` | The first program, in assembly language |
| `PLANTILLA` | The same one, in Spanish |

Outside the folders is `NEW-PROGRAM.html`, to start a program of your own (see [Making it with "New program"](#nuevo)).

> **Note:** Use a folder without spaces in its name, for example `C:\MSX`.

<a id="instalar"></a>

### The compiler or the assembler

Only the one for the chosen language is needed:

| Language | Program | Where it is |
|---|---|---|
| C | SDCC 3.6.0 or later | [https://sdcc.sourceforge.net](https://sdcc.sourceforge.net) |
| Assembly language | sjasmplus | [https://github.com/z00m128/sjasmplus](https://github.com/z00m128/sjasmplus) |

Its folder must be in the system PATH (for SDCC, the `bin` folder). To check it, in a new command line: `sdcc --version` or `sjasmplus --version`.

<a id="fusionc"></a>

### SDCC and Fusion-C

To write C programs for ARdesk, only SDCC is needed. The examples and the code of "New program" do not use Fusion-C.

If Fusion-C is installed on the same computer, `printf`, `putchar` and `sprintf` may have been removed from SDCC, because Fusion-C has its own. Then a program that uses `sprintf` does not compile, and the linker says that `_sprintf` is missing. There are two solutions:

- With SDCC 3.6.0, add `fusion.lib` after the `.c` files, in `compile.bat` or in `compile.sh`. Its `sprintf` is simpler: it does not accept widths such as `%5d`.
- Install the original SDCC library: the file `z80.lib`, in the `lib\z80` folder of SDCC.

What an ARdesk program can use from Fusion-C: see ["MSXgl and Fusion-C", in the C manual](c.md#msxgl).

<a id="probar"></a>

### Where to try the programs

On an MSX with ARdesk 2.0 or later, or on an emulator with ARdesk installed.

<a id="primero"></a>

## The first program

It is the same one in the two languages: a window that counts the clicks, with a menu, a button and a status line. It is in the kit, ready to compile.

![The first program, on ARdesk](img/first.png)

*The first program, on ARdesk*

<a id="hacer-c"></a>

### Making it in C

1. In the `C\examples\hello` folder, double-click `compile.bat`. On Linux and Mac, run `sh compile.sh` in that folder.
2. The result is `HELLO.ARP`, in the same folder.

<a id="hacer-asm"></a>

### Making it in assembly language

1. In the `TEMPLATE` folder, double-click `ASSEMBLE.BAT`. On Linux and Mac, run `sh assemble.sh` in that folder.
2. The result is `PROGRAM.ARP`, in the same folder.

If there is an error, check that the compiler or the assembler is in the PATH (see [The compiler or the assembler](#instalar)).

<a id="poner"></a>

### Putting it on ARdesk

1. Copy the `.ARP` file into the folder of an ARdesk group, for example `UTILIDAD`.
2. Open that group on the desktop. The program appears with its name and its icon.
3. Open it with a double click.

| Group | Folder |
|---|---|
| Applications | `APLICAC` |
| Utilities | `UTILIDAD` |
| Network | `INTERNET` |
| Games | `JUEGOS` |

- The file name has 8 letters at most. Each group accepts 16 programs.

<a id="listado-c"></a>

### The program in C

This is `hello.c`, without the icon:

```
#include "ardesk.h"

AR_PROGRAM("Hello C", AR_CLASSIC + AR_HD);

static char count[] = "Clicks: 0";

/* What is inside the window: ARdesk calls it each time it is needed */
static void draw(void)
{
    AR_DrawFrame(AR_C_FRAME, 8, 6, 200, 30);
    AR_DrawTextColor(16, 16, count, AR_BLACK, AR_C_WINDOW, AR_BOLD);
}

static void click(void)
{
    char *digit = count + sizeof(count) - 2;    /* the last letter */

    if (*digit == '9')                          /* from 0 to 9 */
        *digit = '0';
    else
        ++*digit;
    AR_Redraw();
}

static void greet(void)
{
    AR_Message("Hello from an ARdesk program.");
}

/* Each option of the menu: text, shortcut, function, condition */
static const AR_MenuItem file_items[] = {
    { "Say hello", 0, greet, 0 },
    AR_MENU_LINE,
    { "Quit", "ESC", AR_Quit, 0 },
    AR_MENU_END
};

static const AR_Menu menus[] = {
    { "File", file_items },
    { 0, 0 }
};

static const AR_Button buttons[] = {
    { "Say hello", greet },
    { 0, 0 }
};

static const AR_Window window = {
    .title = "Example",
    .width = 320,
    .height = 140,
    .draw = draw,
    .click = click,
    .buttons = buttons,
    .menus = menus,
    .status = "Click in the window"
};

void main(void)
{
    AR_Run(&window);
}
```

- `window` describes the window: its title, its size and the functions of the program.
- `AR_Run` opens it, in the middle of the screen, and attends to the user until it is closed. It calls `draw`, `click` or the function of the chosen option when it is their turn.
- ESC and the close box close the window without the program doing anything.
- `AR_Message` puts the button of the alert in the language of ARdesk.

<a id="listado-asm"></a>

### The program in assembly language

This is `PROGRAM.ASM`, without the comments at the top. They explain the system names, which are in Spanish.

```
    INCLUDE "defs.asm"          ; (BDOS, _STROUT, _TERM)
    INCLUDE "sis.inc"           ; the system calls
    INCLUDE "arp.inc"           ; the .ARP header

; The header: the name (12 letters at most) and the flags (F_SIS: an
; ARdesk program; F_HD: for ARdesk HD too)
    ARP_CABECERA "Example", F_SIS+F_HD

; The icon: 20 rows of 32 dots (. transparent, # black, o white,
; + grey)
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

    ORG 0100h                   ; (the program, after the header)

; The parts of a window (VP_*), the same on ARdesk and ARdesk HD
WIN_PARTS   EQU 1 + 2 + 16 + 64 ; buttons, status, movable, menus

start:
    LD HL,SIS_BLOQUE            ; is the system there? "SIS" and its version
    LD DE,signature
    LD B,3
.check:
    LD A,(DE)
    CP (HL)
    JP NZ,no_system
    INC HL
    INC DE
    DJNZ .check
    LD A,(HL)
    CP 8                        ; (the interface version needed)
    JP C,no_system
    LD A,(SIS_SEG)
    OR A
    JP Z,no_system
    SIS P_ABRE                  ; the screen, the mouse and the keyboard
    LD DE,sizes                 ; classic (512 x 212) or HD (640 x 480)?
    CTL MEDIDAS
    LD HL,(sizes+MD_PANT_H)
    LD A,H
    OR A                        ; (more than 255 lines: the HD)
    LD HL,window_classic
    JR Z,.open
    LD HL,window_hd
.open:
    LD DE,window                ; the copy: the system fills it in
    SIS V_ABRE
    JR C,finish
    LD HL,window
    LD DE,menus
    SIS V_MENUS
    CALL draw

loop:
    SIS EV_SIGUIENTE            ; A = the event
    CP SE_IMAGEN                ; (a frame with nothing to do: the usual case)
    JR Z,loop
    CP SE_CERRAR
    JR Z,finish
    CP SE_MENU
    JR Z,.action
    CP SE_BOTON
    JR Z,.action
    CP SE_CLIC
    JR Z,.click
    CP SE_DIBUJA
    JR Z,.redraw
    CP SE_TAMANO
    JR Z,.redraw
    CP SE_TECLA
    JR NZ,loop
    LD A,C                      ; the key
    CP 27
    JR Z,finish
    JR loop
.click:
    SIS V_EN                    ; in the window? (HL = 0: outside)
    LD A,H
    OR L
    JR Z,loop
    LD A,(digit)                ; from 0 to 9
    INC A
    CP '9'+1
    JR C,.store
    LD A,'0'
.store:
    LD (digit),A
.redraw:
    CALL draw
    JR loop
.action:                        ; HL = the action of the menu or the button
    LD DE,loop
    PUSH DE
    JP (HL)

ac_greet:
    LD HL,txt_hello
    LD DE,buttons_ok
    SIS D_AVISO
    RET
ac_quit:
    POP HL                      ; (the return address to the loop)
finish:
    SIS SALIR                   ; to DESK or to DOS: it does not return

draw:
    LD HL,commands
    CTL DIBUJA
    LD HL,txt_status
    SIS V_ESTADO
    RET

no_system:
    LD DE,txt_none
    LD C,_STROUT
    CALL BDOS
    LD B,1
    LD C,_TERM
    JP BDOS

; ---- The data: in any page ----
signature:      DB "SIS"
txt_none:       DB "ARdesk 2.0 is needed",13,10,"$"

; The window: y and height are DB on the classic one and DW on the HD
window_classic:
    DW 96                       ; x (a multiple of 4)
    DB 36                       ; y
    DW 320                      ; width
    DB 140                      ; height
    DW txt_title
    DB WIN_PARTS
    DW buttons
    DW 0                        ; (the minimum size: it cannot be resized)
    DB 0
    DS 13                       ; (the scroll bars, 0, and its number)
window_hd:
    DW 160                      ; x (a multiple of 8)
    DW 170
    DW 320
    DW 140
    DW txt_title
    DB WIN_PARTS
    DW buttons
    DW 0, 0
    DS 13
window:         DS 30           ; the copy (27 on the classic one, 30 on the HD)

menus:
    DB 1                        ; one menu
    DW txt_file, 16, options    ; its title, its x and its options
options:                        ; text, shortcut, action, condition
    DW txt_greet, 0, ac_greet, 0
    DW 1, 0, 0, 0               ; a separator
    DW txt_quit, txt_esc, ac_quit, 0
    DW 0
buttons:
    DW txt_greet, ac_greet
    DW 0
buttons_ok:
    DW txt_ok, 0

; The contents: x and y, from the inner corner of the window
commands:
    DB DO_RECT, PC_VENTANA
    DW 0, 0, 640, 480           ; (anything outside is clipped)
    DB DO_MARCO, PC_MARCO
    DW 8, 6, 200, 30
    DB DO_TEXTO, CO_NEGRO, PC_VENTANA, DT_NEGRITA
    DW 16, 16
    DB "Clicks: "
digit:
    DB "0",0
    DB DO_FIN

txt_title:      DB "Example",0
txt_file:       DB "File",0
txt_greet:      DB "Say hello",0
txt_quit:       DB "Quit",0
txt_esc:        DB "ESC",0
txt_ok:         DB "OK",0
txt_hello:      DB "Hello from an ARdesk program.",0
txt_status:     DB "Click in the window",0
sizes:          DS MD_TAM
```

1. **It checks the system** (`start`): the letters `SIS` at `SIS_BLOQUE`, version 8 or later, and that `SIS_SEG` is not 0. If it fails, it writes a message in DOS and ends.
2. **It opens the screen** (`SIS P_ABRE`) and asks for the sizes (`CTL MEDIDAS`). If the screen has more than 255 lines, it is ARdesk HD.
3. **It opens the window** (`SIS V_ABRE`) and sets its menus (`SIS V_MENUS`). The window is described twice, because the y and the height take one byte on ARdesk and two on ARdesk HD.
4. **It waits for the events** (`loop`). With a menu or a button it jumps to the action that arrives in HL. With a click in the window, it counts one more and draws.
5. **It draws** (`draw`) with a single list of commands and sets the text of the status line. The background is 640 x 480 to cover any window: the excess is clipped.

<a id="partes"></a>

### The same parts, in both

| Part | In C | In assembly language |
|---|---|---|
| The name and the versions | `AR_PROGRAM` | `ARP_CABECERA` |
| The window | `window` | `window_classic` and `window_hd` |
| The menus | `file_items` and `menus` | `options` and `menus` |
| The button | `buttons` | `buttons` |
| Waiting for the user | `AR_Run` | `loop` |
| The drawing | `draw` | `draw` and `commands` |
| The click | `click` | `.click` |
| The alert | `greet` | `ac_greet` |
| Ending | `AR_Quit` | `ac_quit` |

<a id="propio"></a>

### Making your own program

In C:

1. Copy the `C\examples\hello` folder under another name, next to it.
2. In `compile.bat` (or `compile.sh`), change `HELLO.ARP` and `hello.c` to the new names, and rename the `.c` file in the same way.
3. Change the name in `AR_PROGRAM` and the icon.

In assembly language:

1. Copy the `TEMPLATE` folder under another name, next to `INCLUDE`.
2. Change the name in `ARP_CABECERA` and the icon.
3. Assemble. `PROGRAM.ARP` can be renamed.

<a id="nuevo"></a>

### Making it with "New program"

`NEW-PROGRAM.html` is a page that draws the window of a program and writes its code, in C or in assembly language. It opens in a web browser, with no connection and nothing to install.

1. Open `NEW-PROGRAM.html` and type the name of the program and that of the file. Choose the language.
2. In **Window**, add the controls, the menus and the buttons, and drag them into place. **Try it** uses them as on ARdesk.
3. In **Icon**, draw the icon or load an image.
4. Press **Download the program** and unzip the ZIP into the `ARDESK-PROG` folder.
5. Double-click `compile.bat` or `ASSEMBLE.BAT`, in the folder of the program: `C\examples\` and its name in C, or the one with its name in assembly language.

For example, for the file `MEMBERS`:

| Part | In C | In assembly language |
|---|---|---|
| The window: every download writes it again | `window.h` | `WINDOW.ASM` |
| What the program does: made the first time you compile, and not changed by a download | `members.c` | `MEMBERS.ASM` |
| The functions of the last download | `members.new` | `MEMBERS.NEW` |
| The design, to open it again in the page | `members.nue` | `MEMBERS.nue` |

- The actions of the type **A function, for you to write** are left empty in `members.c` or in `MEMBERS.ASM`, to be completed.
- The **Own drawing** box, in the properties of the window, adds two functions to that file:

| Function | In C | In assembly language |
|---|---|---|
| Draw inside the window. ARdesk calls it when needed, before the controls | `paint`; the size, in `AR_inside.width` and `AR_inside.height` | `ac_paint`; the size, in `(inside+4)` and `(inside+6)` |
| A click that is not on a control | `click`; the point, in `AR_event.x` and `AR_event.y` | `ac_click`; the point, in HL (x) and DE (y) |
| To draw again | `AR_Redraw()` | `CALL draw` |

- The page shows that space empty: the program does the drawing.
- If you later add another function in the page, copy it from `members.new` to `members.c`, or from `MEMBERS.NEW` to `MEMBERS.ASM`.
- Changes made by hand in `window.h` or in `WINDOW.ASM` are lost when downloading again.

<a id="arp"></a>

## The program and ARdesk

<a id="nombre"></a>

### The name

It is the one shown in the group: 12 letters at most. It is written in `AR_PROGRAM` (C) or in `ARP_CABECERA` (assembly language). It can be given in several languages, with the complete header: see ["The name in several languages", in the C manual](c.md#cabecera), and [The header](assembly.md#cabecera), in the assembly language one.

<a id="icono"></a>

### The icon

The icon has 20 rows of 32 dots and is drawn with letters in the source itself:

| Colour | In C | In assembly language |
|---|---|---|
| Transparent | `_` | `.` |
| Black | `X` | `#` |
| White | `O` | `o` |
| Grey | `G` | `+` |

In C, each row is an `AR_ROW`, with the dots in fours. In assembly language, each row goes in quotation marks, between `icono {` and `}`; it must always be there, with its 20 rows. ARdesk HD shows its general icon for these programs.

<a id="para"></a>

### The versions of ARdesk

The program says which versions it is for. ARdesk HD only shows those that include it.

| Version | In C | In assembly language |
|---|---|---|
| ARdesk | `AR_CLASSIC` (always) | `F_SIS` (always) |
| ARdesk HD too | `AR_HD` | `F_HD` |

The values are added together: `AR_CLASSIC + AR_HD`, `F_SIS+F_HD`.

The program also checks that the system is version 8 or later: 8 is ARdesk 2.0. In C, the library does it. In assembly language, write the number 8, as in the template, and not `SIS_INTERFAZ`: with that name, the program would not open on ARdesk 2.0.

<a id="ventana-pantalla"></a>

### Window or full screen

- **A window program** is one more window on the desktop. It is the recommended kind: it opens sooner and, on clicking outside it, control returns to the desktop without closing it.
- **A full-screen program** removes the desktop while it is open. It is set with `AR_FULLSCREEN` (C) or `F_MODO` (assembly language). It is for those that need the whole screen or large stored pictures.

<a id="minimizar"></a>

### Minimizing

Since ARdesk 2.1, in the classic version, a program can be minimized: it stays in the bar at the bottom, stopped, until the user returns to it.

- **A window program** does not have to do anything.
- **A full-screen program** has to make its stored pictures again on returning. In C, in the `restore` function of the window: see ["Minimizing", in the C manual](c.md#minimizar). In assembly language, with `F_MINI` and the SE_VUELVE event: see ["Minimizing", in the assembly language manual](assembly.md#minimizar).

<a id="normas"></a>

## The rules

<a id="lista-normas"></a>

### Rules for a program

1. **Draw only inside your window, with what ARdesk provides.** Do not write to the VDP, the palette, the sprites or the video memory, and do not change the screen mode.
2. **The whole drawing is repeated** each time ARdesk asks for it, at any time, with the data there is.
3. **Always check the errors.** Memory, disk space or the network may be lacking: show an alert and continue.
4. **Ask before losing changes** (`AR_AskSave` in C, `SIS D_GUARDAR` in assembly language).
5. **In a long job, attend to the user from time to time**, so that it can be abandoned with ESC (`AR_Working`; `SIS EV_MIRA`).
6. **Never do so with something half written**, such as a file open for writing: the user may minimize the program or go to the desktop, and the program stays stopped at that point.
7. **On ending**, leave the files closed, the network closed and the sound silent.
8. **Do not call ARdesk from an interrupt.**
9. **Measure the texts** instead of counting their letters (`AR_TextWidth`; `SIS T_ANCHO`).
10. **Keep the texts together**, so that they can be translated.

The rules of each language are in ["Rules and limits", in the C manual](c.md#normas), and in ["Rules", in the assembly language manual](assembly.md#normas).

<a id="teclas"></a>

### The usual keys

| Key | What it does |
|---|---|
| `CTRL+C` | Copy |
| `CTRL+X` | Cut |
| `CTRL+V` | Paste |
| `CTRL+A` | Select all |
| `CTRL+Z` | Undo |
| `CTRL+Y` | Redo |
| `ESC` | Close or cancel |

In the menus they are written `^C`, `^X`...

<a id="derecho"></a>

### The right button

In every program that copies and pastes, the right button opens a menu with Cut, Copy and Paste (in C, `AR_EditMenu`; in assembly language, see [The right-button menu](assembly.md#contextual)).

<a id="no-hay"></a>

### What ARdesk does not provide

- Arcs: they are drawn with lines.
- Exclusive-OR lines.
- An image clipboard.
- Password fields.
- Figures that move without flicker in a window. Only ARdesk HD has them.

<a id="tabla"></a>

## From C to assembly language

Each C function uses a system service. These tables help to find in one manual what is known from the other. The services are given without `SIS`; those of `CTL`, with it.

<a id="t-eventos"></a>

### What the user does

In C: ["The window and its functions"](c.md#ventanas). In assembly language: [Events](assembly.md#eventos).

| What happens | In C, the function of | In assembly language, the event |
|---|---|---|
| It must be drawn | `.draw` | SE_DIBUJA, SE_TAMANO |
| A click | `.click` | SE_CLIC |
| The right button | `.right_click` | SE_CLIC2 |
| A key | `.key` | SE_TECLA |
| A menu option | That of the option | SE_MENU |
| A button of the window | That of the button | SE_BOTON |
| A scroll bar | `.scroll` | SE_BARRA |
| The close box | `.close` | SE_CERRAR |
| Nothing, to animate | `.frame` | SE_IMAGEN |
| It comes back from being minimized | `.restore` | SE_VUELVE |

<a id="t-ventanas"></a>

### Windows and menus

In C: ["The window and its functions"](c.md#ventanas) and ["Menus"](c.md#menus). In assembly language: [Window services](assembly.md#servicios-ventana) and [Menus](assembly.md#menus).

| To | In C | In assembly language |
|---|---|---|
| Open a window | `AR_Run`, `AR_OpenWindow` | V_ABRE |
| Close it | `AR_CloseWindow` | V_QUITA |
| Draw it again | `AR_Redraw`, `AR_RedrawWindow` | V_REDIBUJA |
| Wait for the user | `AR_Run` | EV_SIGUIENTE |
| Attend to the user without waiting | `AR_Update`, `AR_Working` | EV_MIRA |
| The size of the screen | `AR_screen` | CTL MEDIDAS |
| The size of the inside | `AR_inside` | V_DENTRO_EN |
| The title | `AR_SetTitle` | V_TITULO |
| The status line | `AR_SetStatus` | V_ESTADO |
| The buttons | `AR_SetButtons` | V_BOTONES |
| The scroll bars | `AR_SetScroll` | V_BARRAS |
| The menus | `AR_SetMenus` | V_MENUS |
| The right button menu | `AR_ContextMenu` | M_CONTEXTUAL |
| The mouse | `AR_GetMouse` | EV_RATON |
| SHIFT, CTRL, GRAPH and CODE | `AR_GetModifiers` | EV_TECLADO |
| The waiting mouse pointer | `AR_Wait` | ESPERA |
| End | `AR_Quit`, `AR_Exit` | SALIR |

<a id="t-avisos"></a>

### Alerts and dialogs

In C: ["Alerts and dialogs"](c.md#avisos). In assembly language: [Alerts and dialogs](assembly.md#dialogos).

| To | In C | In assembly language |
|---|---|---|
| Show an alert | `AR_Message`, `AR_Alert` | D_AVISO |
| Ask for a text | `AR_AskText`, `AR_AskFileName` | D_TEXTO |
| Show a dialog with fields | `AR_ShowDialog` | D_DIALOGO |
| Choose a file | `AR_ChooseFile` | D_FICHERO |
| Ask on saving | `AR_AskSave`, `AR_AskReplace` | D_GUARDAR |
| Show the About box | `AR_About` | D_ACERCA |

<a id="t-controles"></a>

### Controls, lists and tabs

In C: ["Controls"](c.md#controles) and ["Lists and tabs"](c.md#listas). In assembly language: [Forms](assembly.md#formularios) and [Lists and tabs](assembly.md#listas).

| To | In C | In assembly language |
|---|---|---|
| Have controls in a window | `.form` | CTL FORM_DIBUJA, FORM_CLIC, FORM_TECLA |
| Draw one | `AR_DrawControl` | CTL FORM_UNO |
| Give it the keys | `AR_SetFocus` | CTL FORM_FOCO |
| Disable it | `AR_DisableControl` | CTL FORM_GRIS |
| Have a list | `.list`, `AR_DrawList` | CTL LISTA_DIBUJA, LISTA_CLIC, LISTA_TECLA |
| Draw its rows | `AR_RefreshList` | CTL LISTA_FILAS |
| Select a row | `AR_SelectRow` | CTL LISTA_VE |
| Have tabs | `.tabs`, `AR_DrawTabs` | CTL PEST_DIBUJA, PEST_CLIC |
| Select a tab | `AR_SelectTab` | CTL PEST_ELIGE |

<a id="t-dibujar"></a>

### Drawing

In C: ["Drawing"](c.md#dibujar). In assembly language: [Drawing](assembly.md#dibujar) and [Measurements, texts and the fixed font](assembly.md#medidas).

| To draw | In C | In assembly language: CTL DIBUJA with |
|---|---|---|
| A rectangle | `AR_FillRect` | DO_RECT |
| A frame | `AR_DrawFrame` | DO_MARCO |
| A line | `AR_DrawLine` | DO_RAYA |
| An ellipse | `AR_DrawEllipse`, `AR_FillEllipse` | DO_ELIPSE |
| A text | `AR_DrawText`, `AR_DrawTextColor` | DO_TEXTO |
| The 80-column letters | `AR_DrawFixed`, `AR_DrawFixedColors` | DO_FIJA |
| A moved area | `AR_MoveArea` | DO_MUEVE |
| A list of commands | `AR_Draw` | The whole list |
| Nothing: to measure a text | `AR_TextWidth` | T_ANCHO (a separate service) |

<a id="t-imagenes"></a>

### Pictures

In C: ["Pictures"](c.md#imagenes). In assembly language: [VRAM blocks](assembly.md#trozos).

| To | In C | In assembly language: CTL VRAM with |
|---|---|---|
| Create one | `AR_NewPicture` | VR_PIDE |
| Release it | `AR_FreePicture` | VR_SUELTA |
| Draw in it | `AR_DrawInto` | VR_DESTINO |
| Read a file | `AR_LoadPicture` | VR_FICHERO |
| Get the size of a file | `AR_PictureSize` | VR_MIDE |
| Write and read dots | `AR_WritePoints`, `AR_ReadPoints` | VR_ESCRIBE, VR_LEE |
| Get the colour of a dot | `AR_GetPoint` | VR_PUNTO |
| Fill an area | `AR_Paint` | VR_PINTA |
| Put it in the window | `AR_DrawPicture` | CTL DIBUJA, with DO_IMAGEN |
| The same, with colour 0 transparent | `AR_DrawFigure` | CTL DIBUJA, with DO_FIGURA |

<a id="t-ficheros"></a>

### Files

In C: ["Files"](c.md#ficheros). In assembly language: [Files](assembly.md#ficheros).

| To | In C | In assembly language |
|---|---|---|
| Open | `AR_OpenFile` | F_ABRE |
| Create | `AR_CreateFile` | F_CREA |
| Read and write | `AR_ReadFile`, `AR_WriteFile` | F_LEE, F_ESCRIBE |
| Go to a position | `AR_SeekFile` | F_POSICION |
| Close | `AR_CloseFile` | F_CIERRA |
| Delete and rename | `AR_DeleteFile`, `AR_RenameFile` | F_BORRA, F_RENOMBRA |
| Search | `AR_FindFirst`, `AR_FindNext` | F_PRIMERO, F_SIGUIENTE |
| Get the DOS error | `AR_GetDosError` | F_ERROR |
| Get the ARdesk folder | `AR_GetFolder` | F_RUTA_ARDESK |
| Create a folder; get the date and time | `AR_MakeFolder`, `AR_GetTime` | The DOS functions |

<a id="t-memoria"></a>

### Memory, clipboard and undo

In C: ["Clipboard, sound and memory"](c.md#datos) and ["Undo and redo"](c.md#deshacer). In assembly language: [Memory, clipboard and undo](assembly.md#datos).

| To | In C | In assembly language |
|---|---|---|
| Ask for memory | `AR_NewBlock`, `AR_GetSegment` | MEM_PIDE |
| Give it back | `AR_FreeBlock`, `AR_FreeSegment` | MEM_DEVUELVE |
| Copy to it and from it | `AR_WriteBlock`, `AR_ReadBlock`, `AR_WriteSegment`, `AR_ReadSegment` | MEM_COPIA |
| Know how much is left | `AR_SegmentsLeft` | MEM_LIBRES |
| Use the clipboard | `AR_SetClipboard`, `AR_GetClipboard`, `AR_ClipboardSize` | C_PON, C_LEE, C_HAY |
| Undo and redo | `AR_KeepForUndo`, `AR_Undo`, `AR_Redo` | HISTORIA |

<a id="t-imprimir"></a>

### Printing

In C: ["Printing"](c.md#imprimir). In assembly language: [Printing](assembly.md#imprimir).

| To | In C | In assembly language: IMP with |
|---|---|---|
| Start | `AR_PrintOpen` | IP_ABRE |
| Print a line | `AR_PrintLine` | IP_LINEA |
| Print a picture | `AR_PrintPicture` | IP_GRAFICO |
| Print the image of a file | `AR_PrintImage` | IP_IMAGEN |
| Start another page | `AR_PrintPage` | IP_PAGINA |
| Get the width of the paper | `AR_PrintWidth` | IP_ANCHO |
| Finish | `AR_PrintClose` | IP_CIERRA |
| Abandon | `AR_PrintCancel` | IP_CORTA |
| Print to PDF and to the phone | `AR_PrintToPdf`, `AR_PrintToPhone` | The modules `PDF.ARM` and `ENVIO.ARM` |

<a id="t-red"></a>

### The network

In C: ["The network"](c.md#red). In assembly language: [The network](assembly.md#red).

| To | In C | In assembly language: `RED.ARM` with |
|---|---|---|
| Connect | `AR_NetConnect` | CONECTA |
| Wait for a connection | `AR_NetListen` | ESCUCHA |
| Know whether it is made | `AR_NetStatus` | CONEXION |
| Send and receive | `AR_NetSend`, `AR_NetReceive` | ENVIA, RECIBE |
| Close | `AR_NetClose` | CIERRA |
| Get the address of this MSX | `AR_NetAddress` | MI_IP |

<a id="t-otros"></a>

### Others

In C: ["The program"](c.md#programa) and ["Sound"](c.md#sonido). In assembly language: [Other services](assembly.md#otros), [Languages](assembly.md#idiomas) and [Keyboard, joysticks and sound](assembly.md#teclado).

| To | In C | In assembly language |
|---|---|---|
| Get the system version | `AR_GetVersion` | VERSION |
| Get the language | `AR_GetLanguage` | I_IDIOMA |
| Open another program on ending | `AR_OpenNext` | The DOS variable `ARDESK_SIGUE` |
| Make sound | `AR_Sound`, `AR_Noise`, `AR_Silence` | The PSG, directly |

<a id="t-hd"></a>

### Only on ARdesk HD

In C: ["Only on ARdesk HD"](c.md#solo-hd). In assembly language: [HD only](assembly.md#solo-hd).

| To | In C | In assembly language |
|---|---|---|
| Draw a system icon | `AR_DrawSystemIcon` | DO_ICONO |
| Use other letters | `AR_LoadFont`, `AR_DrawFont` | CTL LETRAS, DO_LETRAS |
| Draw many rectangles | `AR_DrawBoxes` | DO_CAJAS |
| Change the colours of the screen | `AR_SetPalette` | CTL PALETA |
| Get the width of each letter | `AR_GetWidths` | T_ANCHOS |
| Have figures without flicker | `AR_ShowSprites`, `AR_DrawSprites` | CTL VRAM, with VR_FIGURAS |

<a id="licencia"></a>

## The licence

The programming files, the C library, the examples and these manuals are under the **MIT licence**. Its text is in `LICENSE-PROG.TXT`, in the kit. You may use them freely to make programs for ARdesk, free or commercial. The programs you make are yours.

ARdesk itself, however, is freeware and may not be modified (see LICENSE.TXT, in the ARDESK folder).
