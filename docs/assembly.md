# Programming

[ARdesk SDK](../README.md) · [Español](assembly.es.md)

System services, rules and an example for writing ARdesk programs in assembly language.

## Chapters

1. [ARdesk programming](#intro)
2. [System calls](#llamadas)
3. [The .ARP file](#arp)
4. [Memory](#memoria)
5. [The MSX ROM](#rom)
6. [Events](#eventos)
7. [Windows](#ventanas)
8. [Window services](#servicios-ventana)
9. [Menus](#menus)
10. [Alerts and dialogs](#dialogos)
11. [Drawing](#dibujar)
12. [Measurements, texts and the fixed font](#medidas)
13. [VRAM blocks](#trozos)
14. [Figures and BASIC equivalents](#figuras)
15. [Forms](#formularios)
16. [Lists and tabs](#listas)
17. [Files](#ficheros)
18. [Memory, clipboard and undo](#datos)
19. [Printing](#imprimir)
20. [Modules, network and languages](#modulos)
21. [Keyboard, joysticks and sound](#teclado)
22. [Other services](#otros)
23. [The classic family and the HD](#familias)
24. [The libraries](#librerias)
25. [Rules](#normas)
26. [Complete example](#ejemplo)

<a id="intro"></a>

## ARdesk programming

This manual describes how to write a program for ARdesk 2.0: the system services, their parameters, the data structures and the rules that the program must follow. It is intended for programmers who know Z80 assembly language and MSX-DOS 2.

<a id="que-es"></a>

### What an ARdesk program is

ARdesk is an event-driven window system. An ARdesk program:

1. checks that the system is loaded;
2. opens the screen (`SIS P_ABRE`) and a window (`SIS V_ABRE`);
3. requests events in a loop (`SIS EV_SIGUIENTE`): a key, a click, a menu option, a request to redraw;
4. ends with `SIS SALIR`, which does not return.

The system takes care of the mouse, the menus, the window frames, the scroll bars, the alert boxes and the file selector. The program draws only the interior of its window and must be able to repeat that drawing whenever the system requests it.

<a id="familias-intro"></a>

### The two families

ARdesk 2.0 has two families:

| Family | Screen | Colours |
|---|---|---|
| **Classic** | MSX2, 512 x 212 dots | 4 (16 with a V9968 or V9990) |
| **HD** | V9990, 640 x 480 dots | 16 |

Each program is written for one of the two. Almost all the services are the same in both; the differences are described in [The classic family and the HD](#familias). With the precautions of that chapter, the same binary can work in both, like the example in [Complete example](#ejemplo).

<a id="necesita"></a>

### What is needed

- A Z80 assembler that supports macros. The examples in this manual follow the sjasmplus syntax.
- The system definitions file, `SIS.INC`, and the files it includes (`VID.INC` and `COLORES.INC`). They contain the `SIS` and `CTL` macros and the names of the system's services, events, errors and constants. The names of the fields of windows and controls are in other programming files (see [The libraries](#librerias)). In case of doubt, the values in `SIS.INC` take precedence over those in this manual.
- A means of generating the header of the .ARP file, described byte by byte in [The .ARP file](#arp). `ARP.INC`, from the programming kit, generates it when assembling (see [Starting with the template](#plantilla)).

The program is assembled with its origin at `0100h`, like a DOS .COM file, and the 256-byte .ARP header is placed in front of it.

<a id="plantilla"></a>

### Starting with the template

The programming kit, `ARDESK-PROG.ZIP`, contains everything needed to start:

| Folder | Contents |
|---|---|
| `MANUAL` | This manual and the one for the C library, in Spanish and in English |
| `INCLUDE` | The programming files (see [The libraries](#librerias)) and `ARP.INC`, which generates the .ARP header |
| `TEMPLATE` | `PROGRAM.ASM`, the complete example of [Complete example](#ejemplo), and the scripts to assemble it: `ASSEMBLE.BAT` (Windows) and `assemble.sh` (Linux and Mac) |
| `PLANTILLA` | The same template, in Spanish: `PROGRAMA.ASM`, `ENSAMBLA.BAT` and `ensambla.sh` |
| `C` | The library for programming in C, with the SDCC compiler. It has its own manual, `clib-en.html`, in `MANUAL` |

To make a new program:

1. Install the sjasmplus assembler and add its folder to the system PATH.
2. Copy the `TEMPLATE` folder under another name (for example, `MYPROG`), in the same folder as `INCLUDE`.
3. In `PROGRAM.ASM`, change the name of the program in the line `ARP_CABECERA "Example", F_SIS+F_HD` (12 letters at most) and, if desired, the icon.
4. Assemble with `ASSEMBLE.BAT` or `assemble.sh`. The result is `PROGRAM.ARP`, which may be renamed (8 letters at most).
5. Copy the .ARP into the folder of an ARdesk group: `APLICAC`, `UTILIDAD`, `INTERNET` or `JUEGOS`. The program appears in that group, with its icon.

The program is then written starting from the label `start:`.

**The icon** is drawn in the source itself, immediately after `ARP_CABECERA`: 20 rows of 32 characters in quotation marks, inside `LUA ALLPASS`, `icono {` ... `}` and `ENDLUA`. Each character is one dot:

| Character | Colour |
|---|---|
| `.` | Transparent (light grey) |
| `#` | Black |
| `o` | White |
| `+` | Dark grey |

```
    ARP_CABECERA "My program", F_SIS+F_HD
    LUA ALLPASS
    icono {
    "................................",
    ...                              ; (20 rows in all)
    }
    ENDLUA
    ORG 0100h
```

<a id="licencia-prog"></a>

### Licence

`SIS.INC`, `MARCO.ASM` and the other programming files, the guide and the examples are distributed under the **MIT licence**, whose text comes with them. They may be used freely to write programs for ARdesk, free or commercial. The programs that each author writes belong to that author.

ARdesk itself, however, is freeware and may not be modified (see LICENSE.TXT, in the ARDESK folder).

<a id="lanzar"></a>

### How it is launched

- From the desktop: with a double click on its icon, inside the folder of its group.
- From DOS: with `ARRUN PROGRAMA`.

If it is launched with an argument, for example the path of a document, it arrives at `0080h`, as in DOS, as it is: without being converted to upper case.

A DOS program that is not an ARdesk program (a `.COM` opened from DESK or launched with `AL_EJECUTA`, see [Launching another program](#otro-programa)) receives everything as from DOS (DOS2-PIS, sections 2.3 and 3.5): the line at `0080h` in upper case, the variable `PARAMETERS` as it is, `PROGRAM`, `LOAD_FLAG` (0037h) other than 0 and the FCBs at 005Ch and 006Ch without a name, because the path contains folders.

<a id="llamadas"></a>

## System calls

<a id="forma"></a>

### Form of the calls

The services are called with two macros from `SIS.INC`:

```
SIS D_AVISO        ; CALL 0C014h / DB 7
CTL DIBUJA         ; CALL 0C014h / DB 87, 20
```

- `SIS name` is equivalent to `CALL 0C014h` followed by a byte with the service number.
- `CTL name` is equivalent to the same with two bytes: 87 and the number of the controls function.

<a id="registros"></a>

### Registers

- **Carry** on return indicates that the operation could not be carried out; `A` then contains the error code.
- IX and IY never change.
- `A` and the flags always change. The other registers change only if the service says so.
- Texts end in 0 and use the MSX character set.
- 16-bit numbers are stored with the low byte first.
- Each call costs about 140 microseconds, plus the time taken by the service. To draw many elements, a single long list with `CTL DIBUJA` is preferable to many calls.

> **Note:** The system is never called from an interrupt or from the condition routine of a menu.

<a id="errores"></a>

### Error codes

| A | Name | Meaning |
|---|---|---|
| 1 | E_SERVICIO | The service (or the command) does not exist in this version |
| 2 | E_MEMORIA | No memory left, or it does not fit |
| 3 | E_FICHERO | Another DOS error (consulted with `SIS F_ERROR`), or the file is not of the expected type |
| 4 | E_NO_ESTA | It does not exist (the file, the folder) |
| 5 | E_LLENO | The disk, or its root, is full |
| 6 | E_FIN | End of file |
| 7 | E_DISCO | Disk error (no disk, write-protected) |
| 8 | E_EXISTE | It already exists |
| 9 | E_NOMBRE | The name, the path or the drive is not valid |

<a id="comprobar"></a>

### Checking the system

Before the first call, the program checks that the system is loaded:

1. The letters `SIS` must be at `0C010h`.
2. The interface version is at `0C013h`: it must be at least **8** for what is described in this manual. The `SIS VERSION` service (0) also returns it in `A`.
3. The byte at `0C0FEh` must be other than 0.

The version of the controls is returned in `A` by `CTL VERSION` (0): the one described in this manual is **3**.

If any condition fails, the program reports it in DOS and ends. The example in [Complete example](#ejemplo) shows this check.

Other system data that the program can read:

| Address | Contents |
|---|---|
| `0C0E5h` | The Nextor version (2, 3...); 0 if it is not Nextor |
| `0C0FFh` | 1 if the program was launched by DESK |

Service numbers never change: new ones are added at the end. A system that lacks a service replies with carry and E_SERVICIO, even if its interface version is the same.

<a id="arp"></a>

## The .ARP file

An ARdesk program is an .ARP file: a 256-byte header followed by the program, which is loaded at `0100h`.

> **Note:** With `ARP.INC` there is no need to write the header by hand: `ARP_CABECERA` sets the letters `ARDP`, version 1, the flags, order 128 and the name in the Spanish position, and `icono { }` sets the icon (see [Starting with the template](#plantilla)). F_MODO, F_SIS and F_HD are defined in `ARP.INC`.

<a id="cabecera"></a>

### The header

| Bytes | Contents |
|---|---|
| 0-3 | The letters `ARDP` |
| 4 | 1, the header version |
| 5 | Flags (see below) |
| 6 | 0 |
| 7 | Minimum memory, in 16 KB segments (0, whatever is available) |
| 8 | Order within its group, from lowest to highest (128, no order) |
| 9 | (HD) Its icon in ICONOS.HD plus 1; 0, the generic program icon |
| 10 | 0 |
| 11-31 | 0 |
| 32-95 | Its name in Spanish, English, Galician and Basque: 16 bytes each, up to 12 letters and a 0 |
| 96-255 | Its icon: 32 x 20 dots, 2 bits per dot |

- **The name**: with Spanish, English, Galician or Basque, the name in that language is shown; with any other language, the English one. If the corresponding name is empty, the Spanish one is shown.
- **The icon**: 160 bytes, 8 per row and 20 rows. Each byte contains 4 dots; the leftmost, in bits 7 and 6. Each dot is a colour from 0 to 3 (0 light grey, 1 black, 2 white, 3 dark grey).

<a id="indicadores"></a>

### The flags

| Value | Name | Meaning |
|---|---|---|
| 1 | F_MODO | The program takes over the whole screen |
| 2 | F_RED | It needs the network |
| 4 | F_SIS | It uses the system. It must always be set |
| 8 | F_HD | It is for the HD. DESK HD launches only the programs that carry it |

The values are added together.

<a id="ligero"></a>

### Light or with F_MODO

Without F_MODO, the program is **light**: one more window on the desktop. It opens sooner and, if the user clicks outside it, control returns to DESK without closing it.

With F_MODO, the program occupies the screen. In the classic family, it must also draw the desktop (`SIS V_ESCRITORIO`) or open a window that occupies the whole screen; otherwise, whatever was there before remains visible.

Programs should preferably be light, unless they need the whole screen or, in the classic family, a stored drawing the size of the window (see [VRAM blocks](#trozos)).

<a id="instalar"></a>

### Where it is installed

The program is copied into the folder of its group, inside the ARdesk folder: `APLICAC`, `INTERNET`, `JUEGOS` or `UTILIDAD`. Each group accepts 16 programs.

<a id="memoria"></a>

## Memory

<a id="reparto"></a>

### Memory map

| Address | Use |
|---|---|
| 0000h-00FFh | DOS; at 0080h, the argument |
| 0100h-BFFFh | The program (if it does not fit, in banks) |
| C000h-C3FFh (classic), C000h-C1FFh (HD) | System: not to be modified |
| From C400h (classic) or C200h (HD) | Program, up to the page indicated by `(0006h)` |
| From the page of `(0006h)` (CC00h at least) | The launcher and DOS: not to be modified |

<a id="normas-memoria"></a>

### Memory rules

- **The stack is always in page 3 and with sufficient room** (1 KB is adequate): the system copies texts and other data into it. When the program starts, the stack is already in page 3.
- Data passed to the system may be in any page. Exception: the parameters of a module (`SIS MOD_LLAMA`) must be in pages 0 or 3.
- The routines that the program hands to the system (that of a list, that of a control) are called with the program's pages selected.
- Code that does not fit between 0100h and BFFFh is organised in banks in page 1.

<a id="mas-memoria"></a>

### Additional memory

The program can request 16 KB segments (`SIS MEM_PIDE`), which are seen in page 2 (`SIS MEM_VER`). ARdesk 2.0 requires at least 512 KB; the free segments are given by `SIS MEM_LIBRES`. The segments are returned automatically when the program ends. The services are described in [Memory, clipboard and undo](#datos).

> **Note:** DOS does not read or write a segment selected in page 2. Data pass through a buffer in pages 0 or 1; `SIS MEM_COPIA` copies between segments without changing what is seen.

<a id="variables"></a>

### MSX variables that require care

| Variable | Address | Rule |
|---|---|---|
| `H.TIMI` | FD9Fh | Used by the print queue and the busy pointer. See [Sound effects](#sonido) |
| `KEYBUF`, `GETPNT`, `PUTPNT` | FBF0h, F3FAh, F3F8h | Consulted by the system. Not to be modified |
| `JIFFY` | FC9Eh | Read; not written |
| `CLIKSW` | F3DBh | If changed, restored on exit |
| `FNKSTR` | F87Fh | Function key texts: if changed, restored on exit |

<a id="rom"></a>

## The MSX ROM

A program may use the calculation routines of the BASIC ROM (the MATH-PACK), with the ROM selected in pages 0 and 1 or by means of `CALSLT`. These rules must be followed:

1. The routine that changes the pages, and the stack, must be in **page 3**. Interrupts may remain enabled.
2. **Before calling the system or DOS, the program must be back in pages 0 and 1.**
3. `CALSLT` is simpler, but leaves interrupts disabled: `EI` must be executed afterwards.
4. Only the calculation routines of the ROM are used. Nothing that writes to the screen, waits for a key or changes the mode.
5. `DAC` (F7F6h), `ARG` (F847h) and `VALTYP` (F663h) **are not preserved between system calls**. Values that must be kept are stored in the program's memory.
6. A calculation error (division by 0, overflow) jumps to the BASIC interpreter, which is not available. The program must check the operands before calling.

The slot of the ROM is found in `EXPTBL` (FCC1h).

<a id="eventos"></a>

## Events

<a id="pedir"></a>

### Requesting events

| No. | Service | Description |
|---|---|---|
| 5 | EV_SIGUIENTE | Waits for the next event |
| 6 | EV_MIRA | Does not wait: returns SE_NADA if there is none |

Both return the event in `A` and change BC, DE and HL.

| A | Event | Data | Meaning |
|---|---|---|---|
| 0 | SE_NADA |  | No event (only with EV_MIRA) |
| 1 | SE_TECLA | C = the key | A key |
| 2 | SE_CLIC | HL = x; y in E (classic) or DE (HD) | A click, in screen dots |
| 3 | SE_CLIC2 | Same as SE_CLIC | A click with the right button |
| 4 | SE_IMAGEN |  | A frame has passed with no other event: useful for animation |
| 5 | SE_MENU | HL = the action, C = the argument | A menu option |
| 6 | SE_CERRAR | HL = the window | The close box: quit, or ask first |
| 7 | SE_BOTON | HL = the action | A window button |
| 8 | SE_BARRA | C = 0 vertical, 1 horizontal; HL = the position | A scroll bar has been moved: draw from that position |
| 9 | SE_TAMANO | HL = the window; C = 1 if it has only been moved | Measure again and draw |
| 10 | SE_DIBUJA | HL = the window (0, the desktop) | Draw the interior, which is blank |
| 11 | SE_MENU_NADA |  | A menu closed without a selection |
| 12 | SE_ESTADO | C; HL = x; y in E (classic) or DE (HD) | Only if the program paints its own status line (see [Windows](#ventanas)) |

<a id="tratar"></a>

### Handling events

- With SE_DIBUJA, **the whole** interior is drawn: the system clips to the necessary area until the next event.
- With SE_TAMANO, in the HD, if the window has only been moved, the system copies its contents and does not notify: before its coordinates are used, they are consulted with `V_DENTRO_EN`.
- To convert a click into interior coordinates, subtract the corner given by `SIS V_DENTRO_EN`. The system controls receive the click exactly as it arrives.
- With a window open, clicks outside the interior belong to the system and arrive as SE_CERRAR, SE_BOTON or SE_BARRA.
- SE_ESTADO: with C = 1, a click on the status line (HL = x; y in E in the classic family or DE in the HD); with C = 0, the whole line must be painted again.

<a id="teclas"></a>

### Keys

| Key | Code |
|---|---|
| Letters and signs | Their code |
| ENTER | 13 |
| ESC | 27 |
| TAB | 9 |
| BS | 8 |
| SUPR (DEL) | 127 |
| HOME | 11 |
| Cursor right | 28 |
| Cursor left | 29 |
| Cursor up | 30 |
| Cursor down | 31 |
| CTRL and a letter | From 1 to 26 |

- The cursor keys reach the program as keys. Without a mouse, CTRL and a cursor key move the pointer and do not reach it.
- **F1 to F10** do not arrive as a key: the MSX enters into the keyboard, letter by letter, the text assigned to them. To use them, the program reads the keyboard directly (see [Keyboard, joysticks and sound](#teclado)) or empties their texts and restores them on exit.
- **CTRL+STOP** is not an event. DOS checks it in its calls and ends the program. To detect it earlier, the program reads the keyboard.

<a id="raton"></a>

### The mouse and the keys held down

| No. | Service | Returns |
|---|---|---|
| 13 | EV_RATON | HL = x; y in E (classic) or DE (HD); A = the buttons (bit 0 left, bit 1 right) |
| 14 | EV_TECLADO | A = the keys held down: bit 0 SHIFT, bit 1 CTRL, bit 2 GRAPH, bit 4 CODE |

<a id="ventanas"></a>

## Windows

<a id="abrir-ventana"></a>

### Opening a window

`SIS V_ABRE` (39): HL = the window model, DE = the location of a copy (0, no copy). Returns its number, from 1 to 8, in `A`; carry if no more fit. The window is drawn on top, with a blank interior.

The system keeps the copy up to date: the program reads it, but does not write it. In the other services, «the window» is its number or the address of its copy.

<a id="modelo"></a>

### The window model

The position of each field depends on the family:

| Field | Classic (27 bytes) | HD (30 bytes) |
|---|---|---|
| x | DW at 0, multiple of 4 | DW at 0, multiple of 8 |
| y | **DB** at 2 | **DW** at 2 |
| Width | DW at 3 | DW at 4, multiple of 8 |
| Height | **DB** at 5 | **DW** at 6 |
| Title (0, no title) | DW at 6 | DW at 8 |
| Parts | DB at 8 | DB at 10 |
| Buttons | DW at 9 | DW at 11 |
| Minimum size: width, height | DW at 11, DB at 13 | DW at 13, DW at 15 |
| Vertical bar: total, view, position | DW at 14, 16, 18 | DW at 17, 19, 21 |
| Horizontal bar: total, view, position | DW at 20, 22, 24 | DW at 23, 25, 27 |
| Its number (set by the system) | DB at 26 | DB at 29 |

**The parts** are added together:

| Value | Part |
|---|---|
| 1 | Button bar |
| 2 | Status line |
| 4 | Vertical scroll bar |
| 8 | Horizontal scroll bar |
| 16 | Can be moved |
| 32 | Can be resized (not below 96 x 48; in the HD, 96 x 64) |
| 64 | Menu bar |
| 128 | No frame |

**The buttons**: `DW text, action` for each one and `DW 0` at the end. When one is pressed, SE_BOTON arrives with the action in HL.

- **A button with a drawing**: instead of the text, `DB 1`, `DW` the drawing (24 x 10 dots, 2 bits per dot: 10 rows of 6 bytes) and its name, which appears in the status line when the pointer passes over it.
- **A text FFFFh** (with action 0) places the status line (piece 2) at that point of the row of buttons, up to the right-hand side.

**Full-screen window**: in the classic family, x 0, y 11, 512 x 201; in the HD, x 0, y 18, 640 x 462.

<a id="barras"></a>

### Scroll bars

The program indicates, in the units it prefers (rows, for example), the total, the visible part and the position, with `V_BARRAS` or in the model. The system moves the bar and notifies with SE_BARRA.

<a id="servicios-ventana"></a>

## Window services

| No. | Service | Input | Output |
|---|---|---|---|
| 39 | V_ABRE | HL model, DE copy or 0 | A = number; carry if no more fit |
| 56 | V_QUITA | HL window (A other than A5h) | What was underneath arrives with SE_DIBUJA |
| 41 | V_DENTRO |  | The interior of the top one: HL = x, E = y, BC = width, D = height. **In the HD**: HL = x, BC = width, DE = height, without the y |
| 88 | V_DENTRO_EN | DE = 8 bytes | The same in DW x, y, width, height: **identical in both families** |
| 67 | V_MEDIDAS | HL window (A other than A5h) | Like V_DENTRO, for that window |
| 42 | V_TITULO | HL window, DE title |  |
| 43 | V_BOTONES | HL window, DE buttons |  |
| 44 | V_BARRAS | HL window, DE = 12 bytes: both bars |  |
| 45 | V_ESTADO | HL text (0, nothing) | Writes on the status line |
| 81 | V_MENUS | HL window, DE menus (0, none) | In its menu bar (part 64) |
| 57 | V_REDIBUJA | HL window (0, the whole screen) | SE_DIBUJA arrives |
| 70 | V_ZONA (classic) | DE = DW x, final x, y, final y | That area, again (SE_DIBUJA) |
| 71 | V_SUBE | HL window | A = 1: the interior must be drawn |
| 59 | V_ACTIVA |  | HL = the top one (0, none); A other than 0 with a menu open or while dragging something |
| 58 | V_EN | HL = x; y in E (HD: DE) | HL = the window at that point (0, the desktop) |
| 60 | V_ESCRITORIO (classic) | A = 1: the program draws on the desktop; 2: everything, without the pattern | SE_DIBUJA with HL = 0 |
| 69 | V_DIBUJO (classic) | HL = a routine (0, none) | The system calls it instead of sending SE_DIBUJA; IX = the window |
| 66 | V_RECORTE | DE = 9 bytes | The current clipping area: DW x, final x, y, final y; DB 1 if there is one |
| 85 | V_ESTADO_ZONA |  | Position of the status line: HL = x, E = y (HD: DE), BC = width; carry if there is none |
| 40 | V_CIERRA |  | No window, no repainting |

- `V_QUITA` and `V_MEDIDAS` reserve the value A5h in `A` for the system: the program must call them with another value.
- `V_ESTADO` paints only from the first letter that changes.
- For a program to work in both families, `V_DENTRO_EN` is recommended, as it always gives the measurements in 16 bits.

<a id="menus"></a>

## Menus

<a id="estructura-menus"></a>

### Menu structure

```
menus:    DB 1                          ; cuántos menús
          DW txt_archivo, 8, opciones   ; título, su x, sus opciones
opciones: DW txt_abrir, txt_ca, ac_abrir, 0   ; texto, atajo, acción, condición
          DW 1, 0, 0, 0                 ; una raya
          DW 5, lista, ac_lista, 0      ; una lista que cambia
          DW 0                          ; fin
lista:    DB 2                          ; cuántas
          DW txt_uno                    ; su texto
          DB 1, 0                       ; 1 (3: con marca), y su argumento (C con SE_MENU)
          DW txt_dos
          DB 3, 1
```

Each option occupies four words: text, shortcut, action and condition.

- **Text**: 0 indicates the end; 1, a separator line.
- **Shortcut**: only the text that appears on the right (0, none). The key is handled by the program.
- **Action**: what arrives in HL with SE_MENU; normally, a routine of the program.
- **Condition**: 0, always enabled; or a routine that leaves A = 1 (enabled) or 0 (greyed out). The routine **does not call the system**; it only reads data from pages 0 and 1 and may change all the registers.
- `DW 5, list, action, 0`: a list of options that the program keeps up to date. The list: DB how many and, for each one, DW its text, DB 1 (3, with a check mark) and DB its argument, which arrives in C with SE_MENU.
- `DW 6, list, action, shortcut`: like `DW 5`, with that shortcut on all the options of the list.

> **Note:** The menus must remain in memory while they are set: the system reads them when it needs them.

<a id="servicios-menu"></a>

### Menu services

| No. | Service | Input | Description |
|---|---|---|---|
| 81 | V_MENUS | HL window, DE menus | In the menu bar of the window (the usual case). Only one window has menus: the last one to request them |
| 16 | M_PON | HL menus (0, none) | In the top bar of the screen |
| 17 | M_CONTEXTUAL | HL options | A menu next to the pointer |
| 64 | M_CONTEXTUAL_EN | HL options, DE = x, BC = y | With the button still held down: releasing it over an option selects it. The classic family reads only C; with B = 0 it works in both |

The selection arrives as SE_MENU.

<a id="contextual"></a>

### The right-button menu

All programs that copy and paste show the same context menu with SE_CLIC2:

1. Cut (`^X`)
2. Copy (`^C`)
3. Paste (`^V`)
4. A separator line
5. Select all (`^A`)

Cut and Copy are greyed out if nothing is selected; Paste, if the clipboard is empty. `M_CONTEXTUAL` reads the options when it opens and not afterwards, so they can be built on the stack.

<a id="dialogos"></a>

## Alerts and dialogs

<a id="servicios-dialogo"></a>

### Services

| No. | Service | Input | Output |
|---|---|---|---|
| 7 | D_AVISO | HL text, DE buttons (`DW text`..., `DW 0`) | A = the button, from 0; ESC, the last one |
| 63 | D_QUITA |  | Removes an alert without buttons |
| 15 | D_TEXTO | HL = DT structure | A = the button; the text typed, in the buffer |
| 82 | D_DIALOGO | HL = DG structure | A = the button; what was typed and selected, in its place |
| 47 | D_FICHERO | HL = DF structure | A = 0 accepted, 1 cancelled |
| 83 | D_GUARDAR | HL name, C = 0 or 1 | See below |
| 48 | D_ACERCA | HL = program name (0, ARdesk) | Until a key or a click |

<a id="aviso"></a>

### D_AVISO

- With DE pointing to a 0 (no buttons), the alert does not wait: it stays on the screen until `SIS D_QUITA`. It is useful for messages such as «Copying...».

<a id="d-texto"></a>

### D_TEXTO: alert with a field

| Byte | Contents |
|---|---|
| 0 | DW the alert text |
| 2 | DW the buttons (as in D_AVISO) |
| 4 | DW the buffer: the proposed text and the text typed, terminated by 0 |
| 6 | DB maximum number of letters (up to 60; the buffer, one more) |
| 7 | DB type: 0 any letter; 1 a file name (8.3, in capitals, 13-byte buffer) |

<a id="d-dialogo"></a>

### D_DIALOGO: dialog with fields

| Byte | Contents |
|---|---|
| 0 | DW the upper text (0, none; two lines at most) |
| 2 | DW the buttons (from 1 to 3) |
| 4 | DB how many fields (from 1 to 6) |
| 5 | Each field, 8 bytes |

Each field:

| Byte | Contents |
|---|---|
| 0 | DB type: 0 text, 1 file name, 2 an option, 3 a check box |
| 1 | DW its label (0, none) |
| 3 | DW the data: in a text, the buffer; in an option, a byte with the selected one (from 0); in a check box, a byte with 0 or 1 |
| 5 | DB in a text, maximum number of letters (up to 60; the buffer, one more); in an option, how many there are |
| 6 | DW in an option, its texts (`DW` for each one) |

- TAB, SHIFT+TAB, the up and down cursor keys or a click move from one field to another. ENTER presses the first button; ESC, the last one.
- An option is changed with the left and right cursor keys, with the space bar or with a click on either half. A check box, with the space bar or a click.
- If there is more than one button, the last one changes nothing (it is equivalent to Cancel).

<a id="d-fichero"></a>

### D_FICHERO: the file selector

| Byte | Contents |
|---|---|
| 0 | DB mode: 0 open, 1 save; plus 40h, with a list of types |
| 1 | DW the title (up to 40 letters) |
| 3 | DW the path buffer (64 bytes): on entry, a file or a folder to start from; on exit, the one selected |
| 5 | DW the name buffer (13 bytes): when saving, the proposed name; on exit, the one selected |
| 7 | (with 40h) DW the types: 3 letters each, in capitals, terminated by 0 (`"ARDTXT",0`) |

Returns carry if the selector module is missing or there is no memory.

<a id="d-guardar"></a>

### D_GUARDAR: questions when saving

HL = the name (40 letters at most). The texts appear in the selected language.

| C | Question | Answer in A |
|---|---|---|
| 0 | «X already exists. Replace it?» | 0 Replace, 1 Cancel |
| 1 | «There are unsaved changes in X.» | 0 Save, 1 Don't save, 2 Cancel |

With C = 0, the program first checks whether the file exists (for example, with `F_PRIMERO`).

<a id="dibujar"></a>

## Drawing

<a id="ctl-dibuja"></a>

### CTL DIBUJA

`CTL DIBUJA` (20): HL = a list of commands, in any page. It works in the same way in both families. The x and y are counted from the corner of the interior of the window, in signed 16 bits; whatever extends beyond is clipped.

| Command | Data, after the command byte |
|---|---|
| 0 DO_FIN | Ends the list |
| 1 DO_RECT | DB colour / DW x, y, width, height: filled rectangle |
| 2 DO_MARCO | DB colour / DW x, y, width, height: only the border, one dot wide |
| 3 DO_RAYA | DB colour / DW x1, y1, x2, y2: a line in any direction. In the HD, the colour plus 80h draws it double, at y and y + 1 |
| 4 DO_TEXTO | DB ink, background, style / DW x, y / the text and a 0 (120 letters; 10, new line). In the classic family, x a multiple of 4 |
| 5 DO_MUEVE | DW x, y, width, height, destination x and y: copies an area of the interior |
| 8 DO_IMAGEN | DB block / DW sx, sy, x, y, width, height: from a block to the window |
| 10 DO_ELIPSE | DB colour (plus 80h, filled) / DW centre x, y, horizontal radius, vertical radius (from 0 to 1023) |
| 11 DO_FIGURA | Like DO_IMAGEN, without painting the colour 0 dots of the block |
| 12 DO_FIJA | DB ink, background, style / DW x, y / DB how many (0 to 80) / their codes (0 to 255): the 80-column font, with background. In the classic family, x a multiple of 2 |

In the HD only, there are also 6 DO_ICONO, 7 DO_LETRAS and 9 DO_CAJAS (see [The classic family and the HD](#familias)).

- A command that does not exist cuts the list at that point and returns carry with E_SERVICIO; what came before has already been painted.
- The DO_TEXTO style: 1 (DT_NEGRITA), bold. In the HD, 2 (DT_FIJA) places each letter in an 8-dot cell, without background, and paints only the first line; the classic family ignores it.
- **A single dot**: DO_RECT of 1 x 1. For many dots, they are written into a block line by line with VR_ESCRIBE (see [VRAM blocks](#trozos)).
- **A circle in the classic family**: the dots are twice as tall as they are wide; for it to look round, the horizontal radius must be twice the vertical one. With radius 0 a dot or a line is obtained.
- **DO_FIGURA**: only colour 0 (light grey) is transparent.

<a id="colores"></a>

### Colours

| Colour | Name | Colour | Name |
|---|---|---|---|
| 0 | Light grey | 8 | Purple |
| 1 | Black | 9 | Blue |
| 2 | White | 10 | Cyan |
| 3 | Dark grey | 11 | Green |
| 4 | Yellow | 12 | Dark green |
| 5 | Orange | 13 | Brown |
| 6 | Red | 14 | Tan |
| 7 | Magenta | 15 | Medium grey |

In `COLORES.INC` they are called `CO_GRIS_CLARO`, `CO_NEGRO`, etc. From 16 onwards are the interface colours, which should be used so that the program looks the same as the system:

| Colour | Name | Use |
|---|---|---|
| 16 | PC_VENTANA | Background of the window and of forms |
| 17 | PC_MARCO | Frames and lines |
| 18 | PC_BOTON | Face of a button |
| 19 | PC_LUZ | Relief, light part |
| 20 | PC_SOMBRA | Relief, dark part |
| 21 | PC_ELEGIDO | Background of the selection |
| 22 | PC_LETRA_ELEGIDO | Letters of the selection |
| 23 | PC_GRIS | What cannot be used |
| 24 | PC_ACENTO | The focus, the default button |
| 25 | PC_ENLACE | A link |
| 26 | PC_AVISO | An error, a warning |
| 27 | PC_TITULO | Title bar of the front window |
| 28 | PC_TITULO_INACTIVA | Title bar of those behind |
| 29 | PC_ESCRITORIO | Desktop background |
| 30 | PC_CABECERA | List headings and tab strip |
| 31 | PC_VISOR | Background of a display, such as that of the Calculator |
| 32 | PC_LETRA_VISOR | Letters of a display |

When the screen has 4 colours, the system converts each colour into one of the 4.

<a id="medidas"></a>

## Measurements, texts and the fixed font

<a id="ctl-medidas"></a>

### CTL MEDIDAS

`CTL MEDIDAS` (19): DE = a 14-byte area, where it leaves:

| Byte | Name | Contents |
|---|---|---|
| 0 | MD_PANT_W | DW screen width |
| 2 | MD_PANT_H | DW screen height |
| 4 | MD_MENU_H | DB menu bar height |
| 5 | MD_CTL_H | DB height of a form control |
| 6 | MD_FILA_H | DB height of a list row |
| 7 | MD_BARRA_W | DB width of the bar of a list |
| 8 | MD_PEST_H | DB height of the tab strip |
| 9 | MD_LETRA_W | DB width of a letter |
| 10 | MD_LETRA_H | DB height of a letter |
| 11 | MD_COLORES | DB how many colours are shown: 4 with the V9938; 16 with the V9968, the V9990 and in the HD |
| 12 | MD_FIJA_W | DB width of the 80-column font |
| 13 | MD_FIJA_H | DB height of the 80-column font |

<a id="otros-dibujo"></a>

### Other drawing services

| Service | Input | Output |
|---|---|---|
| SIS T_ANCHO (8) | HL = a text | BC = its width (the longest line), A = its number of lines |
| CTL MARCA (21) | HL = x, DE = y, BC = width, IX = height | Marks the selection. With carry, the program repaints it with colours 21 and 22 |
| CTL CURSOR (22) | Like CTL MARCA | The text cursor |
| SIS P_PUNTERO (12) | A = 0 hides it, 1 shows it, 2 moves it aside | In the HD, 2 is equivalent to 1 |

<a id="fija"></a>

### The 80-column font (DO_FIJA)

- In the classic family it is the font of the MSX ROM, that of `SCREEN 0: WIDTH 80`; in the HD, the system font, centred in its cell. In both, with all the MSX codes (the graphic characters 0 to 31 as well; there are no control codes).
- Each letter occupies `MD_FIJA_W` x `MD_FIJA_H`: 6 x 8 in the classic family and 8 x 16 in the HD.
- For a row with several colours, one command per segment is issued in the same list; reverse video is obtained by exchanging ink and background.
- A row of 80 columns is 480 dots wide in the classic family and 640 in the HD.

DO_FIJA styles:

| Value | Name | Effect |
|---|---|---|
| 1 | DF_SUBRAYA | Underlined: the last line, entirely in the ink colour |
| 2 | DF_COLORES | One colour per letter |
| 4 | DF_FONDO16 | With DF_COLORES: 16-colour background (classic family only) |

**One colour per letter (DF_COLORES):** the «how many» byte counts bytes: the letters and, after them, one byte per letter (bits 0-3 the ink; bits 4-6 the background, from the first 8 colours; bit 7, underlined), up to 40 letters per command (`DO_FJ_COL`). The ink, background and underlining of the command are not used. A row of 80 letters requires two commands. With `DF_COLORES + DF_FONDO16`, the byte of each letter carries the ink in bits 0-3 and the background in bits 4-7 (16 colours), without underlining. DF_FONDO16 exists only in the classic family and is used when the screen has 16 colours.

**Programs without a window** (whole screen, no window): they cannot use `CTL DIBUJA`, which paints in the interior of the window. For the fixed font they use `SIS P_FIJA` (95): HL = a DO_FIJA command with screen x and y, clipped to the screen. Classic family only; 23 rows fit on the full screen.

<a id="trozos"></a>

## VRAM blocks

A **block** is a drawing stored in video memory, outside the screen. A program that draws only once does all its drawing in a block and, with each SE_DIBUJA, copies it to the window with DO_IMAGEN. With the destination in a block, the whole scene is composed without being seen and is copied in one go.

<a id="ctl-vram"></a>

### CTL VRAM

`CTL VRAM` (39): B = the function, A = the block.

| B | Function | Input | Output |
|---|---|---|---|
| 0 | VR_PIDE | HL width, DE height | A = the block. It contains whatever was there: it must be painted before it is shown |
| 1 | VR_SUELTA | A = the block | Releases it |
| 2 | VR_ESCRIBE | DE line, HL its dots | Writes the whole line |
| 3 | VR_LEE | DE line, HL destination | Reads the whole line |
| 4 | VR_DESTINO | A = a block, or 0FFh the window | `CTL DIBUJA` paints there from then on |
| 5 | VR_FICHERO | HL = the path of a picture | Puts it in the block, fitted to its size |
| 6 | VR_MIDE | HL = the path (A does not matter) | HL = width, DE = height |
| 7 | VR_PUNTO | HL = x, DE = y | A = the colour; E_NO_ESTA if it is outside |
| 8 | VR_PINTA | HL = DW x, y / DB colour, border | Fills from that point up to the border |
| 9 | VR_FIGURAS | A = the background, HL = the table | HD only: figures that move over the background |

<a id="detalles-trozos"></a>

### Details

- **The dots of a line**: 2 per byte in both families (4 bits per dot, a colour from 0 to 15); the leftmost, in the high bits. In the classic family with the V9938, each colour is stored as the corresponding one of the 4 that are shown (when read back, from 0 to 3); with the V9968 and the V9990, all 16. The width is rounded up: to a multiple of 4 in the classic family and of 2 in the HD.
- **VR_DESTINO** remains set: when finished, it is returned to 0FFh. Releasing the block also does so.
- **VR_PINTA** is equivalent to PAINT. The colours are those of the block, from 0 to 15 (not the interface colours). With border 0FFh it fills whatever has the colour of the point. Anything already in the fill colour also acts as a limit. It can have 90 segments pending at a time (340 in the HD): with a background of many isolated dots this may not be enough; it then returns E_MEMORIA and is left half done. E_NO_ESTA if the point is outside.
- **VR_FICHERO**: in the classic family, MSX2 pictures (SC5 to SC8 and their cut-outs), MSX2+ pictures and uncompressed BMP files, in black and white with dithering. In the HD, the same ones, in the 16 system colours with dithering. BMP files may be 1, 4, 8 or 24-bit; a 16-bit one gives E_FICHERO. In the HD it uses the program's stack: half the width of the block plus about 300 bytes. Errors: E_NO_ESTA, it cannot be read; E_FICHERO, it is not a picture.
- Blocks are released automatically on returning to DESK.

<a id="capacidad"></a>

### Capacity

**Classic**: 8 blocks and, among all of them, 80 lines, in multiples of 16, up to 512 dots wide. A program with **F_MODO** (or launched from DOS) has 208 more lines available, which may go in a single block: a full window. A light program receives E_MEMORIA. Two blocks placed side by side use the lines of both.

**HD**: 8 blocks, in two areas of 1024 x 362 and 384 x 352, shared with the images of the open windows (that of the program and the DESK folders). A block measures 1022 x 362 at most: **a block for the full window (640 x 462) does not fit** and must be split into several. With a folder open in DESK, about 616 x 362 remain before the program's window is opened. Large blocks are requested before opening the window, checking the carry.

<a id="figuras"></a>

## Figures and BASIC equivalents

<a id="vr-figuras"></a>

### VR_FIGURAS (HD)

Moves several figures over a background in a single call and without flicker. A = the background block; HL = the table, in any page. In the classic family it returns E_SERVICIO.

Table header (6 bytes):

| Byte | Contents |
|---|---|
| 0 | DB how many figures (16 at most) |
| 1 | DB the work block (at least 64 x 64; its contents are lost) |
| 2 | DW x of the background in the interior of the window |
| 4 | DW y of the background |

Then 15 bytes per figure, from the lowest to the topmost:

| Byte | Contents |
|---|---|
| 0 | DB the block of its drawing (colour 0, transparent); plus 80h, it has not changed (it is painted only if another one that changes overlaps it) |
| 1 | DB width (from 1 to 32) |
| 2 | DB height (from 1 to 32) |
| 3 | DW x of its drawing in the block |
| 5 | DW y of its drawing in the block |
| 7 | DW destination x, from the corner of the background, signed (8000h: no longer present) |
| 9 | DW destination y |
| 11 | DW previous x (8000h: it was not present) |
| 13 | DW previous y |

- The background does not change: whatever must remain is painted on it.
- Clipping is to the background and to the interior of the window.
- After each call, the program copies bytes 7 and 9 of each figure to bytes 11 and 13.
- Carry with E_NO_ESTA: the background or the work block are missing, or there are too many figures.

<a id="basic"></a>

### BASIC equivalents

| BASIC | ARdesk |
|---|---|
| PSET, LINE, CIRCLE, PRINT | `CTL DIBUJA`, with VR_DESTINO set to the block |
| PAINT, POINT | VR_PINTA, VR_PUNTO |
| PUT of a figure | DO_IMAGEN, or DO_FIGURA if it has transparency |
| GET of an area | VR_LEE of its lines, or a copy between blocks: VR_DESTINO on the second and DO_IMAGEN from the first |
| BLOAD of a picture | VR_FICHERO |
| Moving a figure | In the same list: DO_IMAGEN of the background where it was and DO_FIGURA where it goes |
| Filled circle or rectangle | DO_ELIPSE with 80h, or DO_RECT: much faster than PAINT |

<a id="formularios"></a>

## Forms

The controls are drawn and managed by the system. The program passes its structure in IX. The x and y are counted from the interior of the window; clicks are passed exactly as they arrive.

<a id="estructura-form"></a>

### Structure

A form: DB how many controls (up to 16), DB the one that has the focus (0FFh, none) and each control, 15 bytes:

| Byte | Contents |
|---|---|
| 0 | DB type: 0 label, 1 button, 2 check box, 3 option, 4 field, 5 drop-down list, 6 adjoining buttons |
| 1 | DW x (multiple of 4) |
| 3 | DW y |
| 5 | DW width (field, list, button; a button with 0, that of its text) |
| 7 | DW text (in a list, a table with one `DW` per text) |
| 9 | DW where its value is: a byte; in a field, its structure |
| 11 | DB in an option, which one it is; in a list, how many there are; in a button, 1 if it is the ENTER one |
| 12 | DW its routine, called after a change (A = the value); 0, none |
| 14 | DB 1 greyed out, 2 hidden |

- The options of the same group share their value byte.
- **Adjoining buttons** (type 6): a row of buttons of which one is selected. In DW width, the low byte is the width of each button and the high byte how many fit per row (0, all in one); DW text points to their texts, one after another, each with its 0; the value is a byte with the selected one; byte 11 indicates how many there are.
- **Byte 14**: 1 greyed out, 2 hidden; in a drop-down list, plus 4 (CTF_CAJA) shows it like the adjoining buttons, without an arrow, with the selected option in the centre.
- A text or a field accepts 63 letters at most.
- **A field**, 18 bytes: DW the text, DW how many letters fit, 12 bytes set to 0 (for the system) and DW the filter.
- **The filter** of a field (for example, for numbers or dates): a routine of the program that receives A = the letter and returns with carry if it is valid and A = the letter to be entered. 0, any letter.

<a id="funciones-form"></a>

### Functions

| CTL | Function | Input | Output |
|---|---|---|---|
| 12 | FORM_DIBUJA |  | Draws them all |
| 13 | FORM_UNO | A = which | Draws that one again |
| 14 | FORM_FOCO | A = which (0FFh, none) |  |
| 15 | FORM_GRIS | A = which, C = 1 greyed out, 0 not |  |
| 16 | FORM_CLIC | HL = x, the y as it arrives | Carry: it was for the form, A = which |
| 17 | FORM_TECLA | A = the key | Carry: it was for the form |
| 18 | FORM_ELEGIDO | A = the C of SE_MENU | When SE_MENU arrives with HL = 0FFFEh (a drop-down list) |

<a id="normas-form"></a>

### Rules

- **There is no event when the focus changes**, but it can be detected by comparing byte 1 of the form before and after FORM_CLIC and FORM_TECLA. That is the moment to check what has been typed.
- In the routine of a control, neither an alert nor the file selector is opened: the fact is noted and done on returning from the call.
- **There are no password fields** (with asterisks).

<a id="listas"></a>

## Lists and tabs

<a id="lista"></a>

### Lists with columns

30-byte structure:

| Byte | Contents |
|---|---|
| 0 | DW x |
| 2 | DW y |
| 4 | DW width |
| 6 | DW height |
| 8 | DW how many rows |
| 10 | DW the first visible one |
| 12 | DW the selected one (0FFFFh, none) |
| 14 | DW the columns |
| 16 | DW the texts routine |
| 18 | DB 1 with headings, 2 with check boxes |
| 19 | DW the check boxes routine |
| 21 | 7 bytes set to 0 (for the system) |
| 28 | DW the routine for the program's own drawing of each row (0, none) |

- **The columns** (9 at most; the x of the list, a multiple of 4): for each one, DW x (from the list, multiple of 4), DW width, DB 1 if right-aligned, DW heading; at the end, `DW 0FFFFh`.
- **The texts routine**: receives HL = the row, A = the column; returns HL = the text (0, nothing).
- **The check boxes routine**: receives HL = the row, C = 0 (is it checked?) or 1 (toggle it); returns A = 0 or 1.

| CTL | Function | Description |
|---|---|---|
| 1 | LISTA_DIBUJA | The whole list |
| 2 | LISTA_FILAS | The rows and the bar (the data have changed) |
| 3 | LISTA_VE | Scrolls the list so that the selected one is visible; does not draw |
| 4 | LISTA_CLIC | HL = x, the y as it arrives. Returns carry: it was for the list. B = 0 nothing, 1 a row, 2 double click, 3 a heading (A = the column), 4 a check box; HL = the row |
| 5 | LISTA_TECLA | A = the key. Returns carry: it was for the list; B = 1 and HL if the selected one changes |
| 6 | LISTA_IMAGEN | With each SE_IMAGEN, for the bar held down |

<a id="pestanas"></a>

### Tabs

14-byte structure:

| Byte | Contents |
|---|---|
| 0 | DW x |
| 2 | DW y |
| 4 | DW width |
| 6 | DB how many (up to 16) |
| 7 | DB the selected one |
| 8 | DW their names |
| 10 | DB 1 with a close box, 2 greyed out |
| 11 | DW the marked ones, one bit per tab |
| 13 | DB the first visible one |

| CTL | Function | Description |
|---|---|---|
| 7 | PEST_DIBUJA | The whole strip |
| 8 | PEST_CLIC | HL = x, the y as it arrives. Returns carry: A = the tab; B = 0 on it, 1 on close, 2 on the arrows |
| 9 | PEST_ELIGE | A = which. The click does not select it: this function does |
| 10 | PEST_SIGUIENTE | Moves to the next one; returns A = the selected one |
| 11 | PEST_ANTERIOR | Moves to the previous one |

<a id="ficheros"></a>

## Files

<a id="servicios-ficheros"></a>

### File services

| No. | Service | Input | Output |
|---|---|---|---|
| 23 | F_ABRE | DE path, A = 0 read and write, 1 read only | B = the file |
| 24 | F_CREA | DE path (if it already exists, it is emptied) | B = the file |
| 25 | F_LEE | B, DE buffer, HL how many | HL = the bytes read; at the end, 0 and E_FIN |
| 26 | F_ESCRIBE | B, DE buffer, HL how many | HL = the bytes written |
| 27 | F_CIERRA | B |  |
| 28 | F_POSICION | B; A = 0 from the start, 1 from the current position, 2 from the end; DE:HL | DE:HL = the final position |
| 29 | F_BORRA | DE path |  |
| 30 | F_RENOMBRA | DE path, HL new name |  |
| 31 | F_PRIMERO | DE path with `*` and `?`, B = 10h to include folders, HL 64-byte entry | In the entry: +1 name, +14 attributes, +21 size; E_NO_ESTA if there is none |
| 32 | F_SIGUIENTE | HL the entry | E_NO_ESTA: there are no more |
| 33 | F_ERROR |  | A = the DOS error of the last one that failed |
| 34 | F_RUTA_ARDESK | DE = 64 bytes | The ARdesk folder, with the final backslash |

- Paths, entries and buffers may be in any page.
- After `F_RENOMBRA`, the changes are already on the disk, as when a file is closed.

<a id="dos"></a>

### DOS directly

The program may call DOS (`CALL 5`). This is necessary for folders, free space, the date and the time. Rules:

- Paths and buffers in the program's memory, not in a segment selected in page 2.
- Paths complete and with their drive.
- The program installs its own error and abort routines (DOS functions 64h and 63h), so that a disk error returns as an error.
- Nothing that writes to the screen or waits for a key.

<a id="datos"></a>

## Memory, clipboard and undo

<a id="segmentos"></a>

### Memory segments

| No. | Service | Input | Output |
|---|---|---|---|
| 18 | MEM_PIDE |  | A = segment, B = its slot; carry if none left |
| 19 | MEM_DEVUELVE | A, B |  |
| 20 | MEM_VER | A, B (0, 0: the program's own) | In page 2 |
| 21 | MEM_LIBRES |  | A = how many segments remain |
| 22 | MEM_COPIA | HL = the copy (10 bytes) | Leaves page 2 as it was |

The `MEM_COPIA` copy:

| Byte | Contents |
|---|---|
| 0 | Source: DB segment, DB slot, DW address |
| 4 | Destination: the same |
| 8 | DW how many bytes |

Segment 0 and slot 0 indicate the memory that is seen. The copy is made forwards: if source and destination overlap, the destination must be before the source. Returns carry if a slot is not the main one. The stack must be in page 3.

<a id="portapapeles"></a>

### The clipboard

The clipboard holds text and is common to all programs, DESK included. There is no image clipboard.

| No. | Service | Input | Output |
|---|---|---|---|
| 35 | C_HAY |  | BC = the length of the text (0, empty) |
| 36 | C_PON | HL = DB segment, slot, DW address, DW length (up to 16381) | Carry: no memory |
| 37 | C_LEE | HL = the same, with DW maximum number | BC = the bytes copied |
| 38 | C_VACIA |  |  |

<a id="historia"></a>

### Undo and redo

`SIS HISTORIA` (84): A = the function, HL = the history structure (17 bytes, belonging to the program, in any page), DE = the data of a step, BC = how many bytes. The contents of a step are decided by the program (the state before, the state after, the cursor...). Changes BC, DE and HL.

| A | Function | Description |
|---|---|---|
| 0 | HI_ABRE | Starts, empty |
| 1 | HI_CIERRA | Ends and returns the segment |
| 2 | HI_VACIA | No steps (for example, another document) |
| 3 | HI_HAY | A: bit 0, there is something to undo; bit 1, there is something to redo |
| 4 | HI_PON | A new step, DE (BC bytes); forgets what was undone |
| 5 | HI_CAMBIA | The step DE in place of the last one (continuous typing, a single step) |
| 6 | HI_DESHACER | One step back; returns BC = its bytes; the first BC (at most), to DE. Carry if there is none |
| 7 | HI_REHACER | One step forward, in the same way |
| 8 | HI_EMPIEZA | A new step, in parts (forgets what was undone) |
| 9 | HI_ANADE | DE (BC bytes), after the contents of the step |
| 10 | HI_ACABA | The step, finished |
| 11 | HI_LEE | The next part of the last step undone or redone, BC at most, to DE; returns BC = the amount read (0, nothing) |
| 12 | HI_LEE_ATRAS | The same, from the end backwards |

In HI_EMPIEZA, HI_ANADE and HI_ACABA, carry indicates that the step does not fit and is forgotten.

The history structure is set to 0 before HI_ABRE. Fields that the program may fill in:

| Byte | Name | Contents |
|---|---|---|
| 0 | HI_SEG | DB the segment (set by the system). 0FFh before HI_ABRE: use the buffer only |
| 2 | HI_BASE | DW the program's buffer, if there is no segment |
| 4 | HI_K | DW the size of that buffer (0, none) |
| 16 | HI_DSEG | DB the segment of DE if the data are in page 2 (0, the program's own) |

The system stores the steps in a segment (one step, up to 16 KB minus 4) or, if no memory is left, in the program's buffer, where fewer fit. When it is full, it forgets the oldest ones.

<a id="imprimir"></a>

## Printing

`SIS IMP` (86), with A = the function. The job goes to a queue, which is printed while work continues. The printer is selected by the user in Printers. Changes BC, DE and HL; carry indicates that it is not possible or that the job has been cancelled.

| A | Function | Input | Output |
|---|---|---|---|
| 0 | IP_ABRE | HL document name (or 0), DE = 8 tab stops (or 0) |  |
| 1 | IP_LINEA | HL, BC bytes | A line |
| 2 | IP_GRAFICO | HL, BC bytes: DW n and n columns of 8 dots (bit 0, at the top) | A strip |
| 3 | IP_PAGINA |  | Page break |
| 4 | IP_ANCHO |  | HL = dots of width (60 per inch), B = lines per page |
| 5 | IP_CIERRA |  | Ends: to the queue |
| 6 | IP_CORTA |  | Abandons: nothing is printed |
| 13 | IP_PICA |  | The next IP_ABRE, in pica, whatever font is selected in Printers |
| 14 | IP_VISTA |  | The next job is for a print preview: IP_CIERRA does not put it in the queue but in `ARDESK\COLA\nnn.TMP`, and returns HL = nnn |
| 15 | IP_A_COLA | HL = the nnn from IP_VISTA; C = 1 print it, 0 discard it | Carry if it is not possible |
| 16 | IP_IMAGEN | HL = DW x, DW width, DW height and the path of the picture, with a 0 |  |

Functions 7 to 12 belong to the Printers window: a program does not use them.

<a id="linea"></a>

### Format of a line

A line is not just its text:

1. DB format: bits 0 to 2, the style; bits 3 and 4, the alignment; bits 5 to 7, the indentation (0, normal).
2. DB 1 if it ends the paragraph.
3. The text.
4. A 0.

BC counts all the bytes. Within the text, codes 10h to 17h change the style: add to 10h 1 for bold, 2 for italics and 4 for underlining. Codes 18h, 19h and 1Bh select the normal position, superscript and subscript. Code 9 is a tab, which jumps to the positions given in IP_ABRE.

<a id="imp-imagen"></a>

### Pictures

To print a picture from a file, IP_IMAGEN is called before its strips (IP_GRAFICO, in black dots) with its file and its position: x and width in columns of 1/60 inch, from the printing area; height in lines, 4 per strip. The printer receives the strips; the PDF and the Impresora Wifi produce it in colour from the file.

<a id="modulos"></a>

## Modules, network and languages

<a id="mod"></a>

### Modules

A module (.ARM) is code that is loaded into page 2 while it is in use.

| No. | Service | Input | Output |
|---|---|---|---|
| 49 | MOD_CARGA | HL = its name, C = its type | A = the module. Carry: E_NO_ESTA, E_MEMORIA, E_FICHERO (not of that type) |
| 50 | MOD_LLAMA | A = the function, B = the module; C, DE and HL, for the function | Whatever the function leaves (AF, BC, DE, HL) |
| 51 | MOD_SUELTA | B = the module |  |

The parameters passed to a module go in pages 0 or 3.

With C plus 40h (MOD_PROPIO), the module is already in page 2 of the program, from 8000h, and the system does not read it from disk.

<a id="red"></a>

### The network

The network is the `RED.ARM` module, of type 6. It is loaded once and remains loaded while it is in use. It supports one connection at a time.

| A | Function | Input | Output |
|---|---|---|---|
| 1 | INICIA |  | Carry: no network |
| 2 | CONECTA | HL = DW the name or the IP, DW the port | Carry: it was not possible; waits up to 10 s |
| 3 | ENVIA | HL = DW the data, DW how many | Carry: it was not possible |
| 4 | RECIBE | HL = DW the buffer, DW maximum number (512), DW the bytes received (filled in by the function) | Does not wait; carry: closed and no more data |
| 5 | CIERRA |  | Always, before releasing the module |
| 11 | ESCUCHA | HL = DW the port | Waits for a connection from another computer |
| 12 | CONEXION |  | A = 1 made, 0 not yet; carry: there is none |
| 13 | MI_IP | HL = 4 bytes | The IP of this MSX |

<a id="pdf"></a>

### Printing to PDF and to the phone

**To PDF**: the `PDF.ARM` module, of type 20, the same in both families. Function 0, PDF_HAZ: HL = DW the path of the job (`ARDESK\COLA\nnn.TMP` or `.PRN`), DW that of the PDF (both in pages 0 or 3). Returns A = 0 done; 1, the job could not be read; 2, the PDF could not be written (what was done is deleted).

**To the phone**: the `ENVIO.ARM` module, of type 21. Function 0, ENV_HAZ: HL = DW the path of the job (in pages 0 or 3; 0, all the `nnn.WIF` files in the queue), DB 1 to print it on the phone or 0 just to leave it there. Returns A = 0 done; 1, not done. The module displays the alert in both cases.

To print on the «Impresora Wifi», the program does nothing special: it prints as usual and the system calls the module when the job is closed.

<a id="idiomas"></a>

### Languages

`SIS I_IDIOMA` (54) returns the selected language in A:

| A | Language | A | Language |
|---|---|---|---|
| 0 | Spanish | 5 | Dutch |
| 1 | English | 6 | Catalan |
| 2 | Galician | 7 | French |
| 3 | Basque | 8 | Portuguese |
| 4 | German |  |  |

The program carries its own texts. If it has them in several languages, it selects the appropriate ones according to the value of `SIS I_IDIOMA`.

<a id="teclado"></a>

## Keyboard, joysticks and sound

There are no services for these functions: the MSX routines are used.

<a id="mandos"></a>

### Keys held down and joysticks

- They are read with `SNSMAT` (0141h), `GTSTCK` (00D5h) and `GTTRIG` (00D8h), by means of `CALSLT` and with `EI` afterwards.
- The keys continue to arrive as SE_TECLA as well.
- The port where the mouse is connected is not read as a joystick: the value it gives is not valid.

<a id="sonido"></a>

### Sound effects

- The PSG is written through ports A0h and A1h. The selection of the register and its writing always go between `DI` and `EI`.
- In register 7, bit 7 set to 1 and bit 6 set to 0.
- **Registers 14 and 15 are not modified**: they are those of the mouse.
- On exit, the PSG is left silent.

<a id="musica"></a>

### Background music

The music is hooked to `H.TIMI`:

1. If `(0C0FFh)` is 1 (the program was launched by DESK), before hooking in, the address contained in `(0C00Eh)` is called: it sets the printing hook, which thus remains underneath.
2. The 5 bytes of `H.TIMI` are saved and a `JP` to a routine located in **page 3**, below `(0006h)`, is set.
3. The routine saves A and, when finished, restores it and continues with the 5 saved bytes.
4. Within the routine, neither the system nor DOS is called.
5. **While the music is playing, nothing is printed, the busy pointer is not used and no DOS program is launched** (`SIS IMP`, `SIS ESPERA`, `AL_EJECUTA`): the music is removed before and set again afterwards. During `AL_EJECUTA`, the launched program uses page 3 of the application.
6. The hook is always removed before `SIS SALIR`.

In a light program of the classic family, when the user clicks outside it, the system removes its routine and silences the PSG; on returning, it leaves everything as it was. Other sound chips are not silenced by the system. In the HD, clicking outside does not stop the program.

<a id="otros"></a>

## Other services

<a id="otro-programa"></a>

### Launching another program

- **Another .ARP**: the environment variable `ARDESK_SIGUE` (DOS function 6Ch) is set to the program, relative to the ARdesk folder, optionally followed by a space and the path of a file (79 letters at most), for example `JUEGOS\OTRO.ARP C:\DATOS\A.TXT`. Then `SIS SALIR` is called: DESK opens it on return, once. Anything that must be passed from one program to the other goes in a file.
- **Retouching a picture in ARPAINT and returning** (classic): in addition to `ARDESK_SIGUE` = `APLICAC\ARPAINT.ARP /V`, `ARDESK_IMAGEN` is set to the path of the picture and `ARDESK_VUELVE` to the program to be opened afterwards (and its file). On return, `ARDESK_IMAGEN` indicates where the picture has been left: it is read and deleted.
- **A DOS program and returning**: with `AL_EJECUTA` (`CALL 0C00Bh`), which runs a `.COM` or a `.BAT` and returns to the program with its memory unchanged (for example, a compiler). It is available if C006h holds the signature `ARLZ` and C00Ah holds 2 or more.

| Register | Contents |
|---|---|
| HL | Full path of the program |
| DE | Argument, text ending in 0; 0, no argument |
| BC | Full path of the file for the standard output and the error output (it is created); 0, to the text screen, and at the end it waits for a key to be pressed; 1 (C00Ah 7 or more), the same but without waiting: the program reads the text screen before setting its own |
| A (on return) | 0 if all went well; otherwise, the DOS error or the code with which the launched program ended |

The full command goes in 0081h-00FEh: 126 letters at most, which the program must check. The text screen comes out with the width of `LINL40`; for 80 columns, it is set beforehand and restored on return. On return, no abort or error routines remain installed.

> **Note:** While it runs, `AL_EJECUTA` needs 4 free mapper segments (64 KB) to save the memory of the program. If there are not enough, it runs nothing and returns with A = 0DEh (.NORAM).

> **Note:** With BC = 0 or 1, it returns with the screen in text mode (SCREEN 0) and the program must set its own again. ARdesk does not modify the VRAM of pages 1 to 3, but the launched program may do so. With the output to a file, the screen mode does not change.

<a id="generales"></a>

### General services

| No. | Service | Description |
|---|---|---|
| 0 | VERSION | A = the interface version |
| 1 | SALIR | Ends: to DESK or to DOS. Does not return |
| 2 | P_ABRE | Opens the ARdesk screen, the mouse and the keyboard |
| 12 | P_PUNTERO | A = 0 hides the pointer, 1 shows it, 2 moves it aside (in the HD, the same as 1) |
| 94 | ESPERA | A = 1: the busy pointer for a long job; it is removed automatically when an event is next requested with EV_SIGUIENTE. If it returns carry, it is not available and work continues |

<a id="reservados"></a>

### Reserved services

Services 53, 61, 62, 65, 68, 72 to 77 and 89 to 92 belong to the system and to DESK: a program does not use them.

<a id="familias"></a>

## The classic family and the HD

<a id="diferencias"></a>

### Differences

|  | Classic | HD |
|---|---|---|
| Screen | 512 x 212, dots twice as tall as they are wide | 640 x 480 |
| Colours | 4 (16 with a V9968 or V9990) | 16 |
| Window model | 27 bytes; y and height in one byte | 30 bytes; everything in two |
| y of a click | E | DE |
| x of a window | Multiple of 4 | Multiple of 8 |
| Program memory in page 3, from | C400h | C200h |
| Dots of a block | 2 per byte (with the V9938, 4 colours) | 2 per byte |
| Font | 8 x 8 dots | 15 high, each letter with its own width: measured with T_ANCHO |
| 80-column font (DO_FIJA) | 6 x 8 | 8 x 16 |
| y in V_DENTRO, V_MEDIDAS, V_EN, V_ESTADO_ZONA, EV_RATON | In one byte (E) | In DE; V_DENTRO and V_MEDIDAS do not give it |
| Minimum size of a window | 96 x 48 | 96 x 64 |
| Blocks | 80 lines; with F_MODO, 208 more | 1024 x 362 and 384 x 352, shared with the windows |
| VR_PUNTO and VR_PINTA | Colours 0 to 15 (with the V9938, VR_PUNTO gives 0 to 3) | Colours 0 to 15 |

Services that a family does not have return with carry and E_SERVICIO.

<a id="solo-clasica"></a>

### Classic family only

3 P_RECT, 4 T_TEXTO, 9 P_MARCO, 10 P_INVIERTE, 11 P_COPIA, 46 P_FONDO, 78 P_FORMAS, 79 P_VRAM_PIDE, 80 P_VRAM_DEVUELVE, 52 MOD_SERVICIOS, 60 V_ESCRITORIO, 70 V_ZONA, 69 V_DIBUJO and 95 P_FIJA.

The services P_RECT, T_TEXTO, P_MARCO, P_INVIERTE, P_COPIA, P_FONDO and P_FORMAS paint in screen coordinates. For a new program, `CTL DIBUJA` is used.

<a id="solo-hd"></a>

### HD only

| Service | Description |
|---|---|
| DO_ICONO (command 6) | DB the drawing, DB the state (bit 0, selected) / DW x, y: one of the system icons. The drawing: 0 program, 1 folder, 2 text, 3 hard disk, 4 wastebasket, 5 floppy disk, 6 RAM disk, 7 .BAT, 8 picture, 9 .ARD document, 10 other document, 11 .ROM, 12 .BAS, 13 .DSK, 15 printer, 16 spreadsheet; the rest, reserved |
| DO_LETRAS (command 7) | DB the font set (from CTL LETRAS), the ink, the style (bit 0 bold, bit 1 italics) / DW x, y (top of the letter) / DB how many (120 at most) / for each one, DB its code and DB its advance. No background |
| DO_CAJAS (command 9) | DB how many (n) / DW x, y, width, height: the area they all occupy / n consecutive DO_RECT commands. They must all fit within that rectangle. n = 0: nothing |
| CTL LETRAS (38) | HL = the name of an .LHD file, A = one of its font sets; returns A = the number for DO_LETRAS; carry and A = error if it is not possible. It is released on returning to DESK |
| CTL PALETA (98) | HL = 16 colours of 3 bytes (red, green and blue, from 0 to 31); 0, the system palette. Valid while the window is on top; it is forgotten when the window is closed or on exit |
| SIS T_ANCHOS (93) | Copies to HL the 256-byte table with the width of each letter of the system font, to measure texts without calling the system. The table gives the width of each letter without the separating dot: when measuring a text, 1 is added per letter |
| VR_FIGURAS | See [VR_FIGURAS (HD)](#vr-figuras) |

With another palette (CTL PALETA), pictures loaded with VR_FICHERO appear with altered colours.

<a id="mismo-fuente"></a>

### A single source for both

For the same source code to work almost entirely in both families:

1. Draw with `CTL DIBUJA`.
2. Measure with `V_DENTRO_EN` and `CTL MEDIDAS`.
3. Position the controls according to those measurements.
4. Use the interface colours (16 onwards).
5. Determine the family at startup with `CTL MEDIDAS` (screen height greater than 255: the HD) and open the window with the corresponding model.

<a id="librerias"></a>

## The libraries

Together with `SIS.INC`, a set of source files is supplied which gives names to the system structures and solves the work common to all programs: the startup and the event loop, the accessories, programs larger than 48 KB and the measurements of the controls. They are distributed under the MIT licence (see [Licence](#licencia-prog)).

<a id="lib-ficheros"></a>

### The files

| Group | Files | Purpose |
|---|---|---|
| Definitions | `DEFS.ASM` | The DOS functions (`_OPEN`, `_READ`...), the BIOS routines, the MSX variables and `RUTA_MAX` (64, a path with its 0) |
|  | `SIS.INC` | The `SIS` and `CTL` macros and the names of the services, events, errors and structures. It includes `VID.INC` and `COLORES.INC` |
|  | `VID.INC` | The interface of the screen driver. It is used by the system; a program does not call the driver (see [Rules for a program](#lista-normas)) |
|  | `COLORES.INC` | The `CO_*` colours and the `PC_*` interface colours (see [Colours](#colores)) |
|  | `VENTANA.INC` | The names of the window model, `VA_*`, and of its pieces, `VP_*` |
| The framework | `MARCO.ASM` | The startup, the event loop and the dispatching of each event to a routine of the program |
|  | `ACC_MOD.INC`, `ACC_HOST.ASM`, `ACC_VENTANA.ASM` (in the HD, `ACC_VENTANA_HD.ASM`) | The accessories: Notes and Calculator within the program. They are included by `MARCO.ASM` |
| The banks | `BANCO_MAC.INC`, `BANCO_MARCO.ASM`, `BANCO.ASM`, `BANCO_INIT.ASM`, `BANCO_APP.ASM`, `APP_SIS.ASM` | Programs with code in banks in page 1 |
| The screen | `PANTALLA_DEFS.INC`, `SIS_PANTALLA.INC` | The measurements of the classic family's screen, the full-screen window and the `T_TEXTO` styles |
| The controls | `LISTA.INC`, `PESTANAS.INC`, `CONTROLES.INC`, `CAMPO.INC` | The names of the structures in [Forms](#formularios) and [Lists and tabs](#listas) and the measurements of the controls |

<a id="lib-incluir"></a>

### What is included

The files include one another by name, without a folder: all the folders that contain them must be in the assembler's search path (in sjasmplus, one `--inc` option per folder).

| File | Includes |
|---|---|
| `SIS.INC` | `VID.INC` and `COLORES.INC` |
| `PANTALLA_DEFS.INC` | `COLORES.INC` |
| `SIS_PANTALLA.INC` | `VENTANA.INC` |
| `MARCO.ASM`, with `APP_ACCESORIOS` | `ACC_MOD.INC` and `ACC_HOST.ASM`, which includes `ACC_VENTANA.ASM` (or `ACC_VENTANA_HD.ASM`) |
| `BANCO_MARCO.ASM` | `BANCO.ASM`, `BANCO_INIT.ASM` and `BANCO_APP.ASM` |

`COLORES.INC` may be included more than once. The beginning of a program for the classic family that uses the framework:

```
    ORG 0100h
    INCLUDE "defs.asm"
    INCLUDE "pantalla_defs.inc"
    INCLUDE "sis.inc"
    INCLUDE "sis_pantalla.inc"
    JP MARCO_ARRANCA
```

- **In the HD**, instead of `PANTALLA_DEFS.INC` and `SIS_PANTALLA.INC`, `HD_DEFS.INC` and `HD_VENTANA.INC` are included, which give the same names with the measurements of the HD. The source is assembled with the symbol `HD` defined (in sjasmplus, `-DHD`): `LISTA.INC`, `PESTANAS.INC`, `CONTROLES.INC`, `MARCO.ASM` and `ACC_HOST.ASM` use it to choose what belongs to each family.
- `LISTA.INC`, `PESTANAS.INC`, `CONTROLES.INC` and `CAMPO.INC` are included only if the program uses those structures, anywhere in the source: they contain only constants.
- A program without the framework, such as the one in [Complete example](#ejemplo), needs only `SIS.INC` and the DOS definitions it uses.

<a id="marco"></a>

### The program framework

`MARCO.ASM` contains the startup and the event loop of a program. It checks the system, opens the screen, requests the events and, with each one, calls a routine of the program: a **hook**. The program writes only its hooks.

The source is arranged as follows:

1. The optional definitions (`DEFINE`, see [Framework options](#marco-opciones)), before including `MARCO.ASM`.
2. `ORG 0100h` and the `INCLUDE` lines of [What is included](#lib-incluir).
3. `JP MARCO_ARRANCA`, the first instruction.
4. `APP_SIS_MIN EQU n`: the minimum version of the system interface (see [Checking the system](#comprobar)).
5. The program's code and its hooks.
6. `INCLUDE "marco.asm"`.
7. The data.

`MARCO_ARRANCA` checks the letters `SIS`, the interface version (at least `APP_SIS_MIN`) and the system segment. If anything fails, it writes `ARDESK.SIS is missing.` in DOS and ends. Otherwise, it calls `SIS P_ABRE`, `APP_INICIO` and `APP_DIBUJA`, and enters the loop.

> **Note:** MARCO.ASM uses BDOS, \_STROUT and \_TERM: the program includes DEFS.ASM beforehand.

<a id="marco-ganchos"></a>

### The framework hooks

They must all exist; one that does nothing is a `RET`. They may change all the registers. On return, the framework requests the next event.

| Hook | When | Registers |
|---|---|---|
| APP_INICIO | At startup, with the screen already open |  |
| APP_DIBUJA | At startup, after APP_INICIO |  |
| APP_TECLA | SE_TECLA | C = the key |
| APP_CLIC | SE_CLIC | HL = x; y in E (HD: DE) |
| APP_CLIC2 | SE_CLIC2, the right button | Like APP_CLIC |
| APP_CERRAR | SE_CERRAR | HL = the window |
| APP_BARRA | SE_BARRA | C = 0 the vertical one, 1 the horizontal one; HL = the position |
| APP_TAMANO | SE_TAMANO and, without `APP_VENTANAS`, SE_DIBUJA of a window | HL = the window; C = 1 if it has only been moved (with SE_DIBUJA, C = 0) |
| APP_IMAGEN | SE_IMAGEN and the other events that have no hook | A = the event |

- **Menus and buttons**: the framework jumps to the action of the option or the button (the one that arrives in HL), with A = the argument of the option (the C of SE_MENU) or A = 0 for a button. The action ends with `RET`.
- **SE_DIBUJA of the desktop** (HL = 0) is ignored, except with `APP_VENTANAS`.
- **Quitting**: `CALL MARCO_SALIR` from a hook or an action. The program ends on returning to the framework: the accessories are closed and `SIS SALIR` is called. To quit from a menu, it is enough to set `MARCO_SALIR` as the action.

The most frequently used keys have names in `MARCO.ASM`:

| Name | Code | Name | Code |
|---|---|---|---|
| T_BS | 8 | T_DERECHA | 1Ch |
| T_TAB | 9 | T_IZQUIERDA | 1Dh |
| T_ENTER | 13 | T_ARRIBA | 1Eh |
| T_ESC | 27 | T_ABAJO | 1Fh |

<a id="marco-opciones"></a>

### Framework options

They are activated with `DEFINE name` before `INCLUDE "marco.asm"`.

| DEFINE | Effect |
|---|---|
| APP_ACCESORIOS | The accessories (see [The accessories](#accesorios)) |
| APP_ESTADO_ZONAS | SE_ESTADO calls the APP_ESTADO hook: C = 1, a click on the status line (HL = x; y in E, in the HD in DE); C = 0, the whole line must be painted again |
| APP_VENTANAS | For programs with several windows: SE_DIBUJA calls the APP_DIBUJA_V hook, with HL = the window (0, the desktop) |
| APP_VUELTA | After each event, the APP_VUELTA_F hook is called |
| APP_ANTES | Before the action of a menu or a button, the APP_ANTES_F hook is called, which must preserve HL and BC |
| FORM_SIS | The item chosen in a form's drop-down list (SE_MENU with HL = 0FFFEh) is passed to `CTL FORM_ELEGIDO`. IX must point to the form |
| MARCO_SIN_FICHERO | Without the MARCO_FICHERO routine |
| BANCOS | The code in banks (see [The banks](#bancos)) |

<a id="marco-rutinas"></a>

### Framework routines

| Routine | Use |
|---|---|
| MARCO_ARRANCA | The startup: `JP MARCO_ARRANCA` at the beginning of the program |
| MARCO_SALIR | Ends the program on returning to the framework |
| MARCO_FICHERO | Like `SIS D_FICHERO` (HL = the structure; returns the same). In the classic family, on return, whatever the selector covered has already been drawn again, through APP_TAMANO or APP_DIBUJA_V |
| ACC_ABRE, ACC_M_PON | With `APP_ACCESORIOS` (see [The accessories](#accesorios)) |
| BANCO_PON | With `BANCOS` (see [The banks](#bancos)) |

<a id="marco-ejemplo"></a>

### A program with the framework

The program opens a window with a status line, places two menus in the top bar and writes a text. ESC, the close box or the menu option Archivo &gt; Salir (the texts of the example are in Spanish) end it; CTRL+N opens Notes.

```
    DEFINE APP_ACCESORIOS       ; (Notas y Calculadora en el menú ARdesk)
    ORG 0100h
    INCLUDE "defs.asm"
    INCLUDE "pantalla_defs.inc"
    INCLUDE "sis.inc"
    INCLUDE "sis_pantalla.inc"
    JP MARCO_ARRANCA

APP_SIS_MIN EQU 8               ; (la interfaz que necesita)

; ---- Los ganchos ----
APP_INICIO:                     ; (la pantalla ya está abierta)
    LD HL,menus
    CALL ACC_M_PON              ; (los menús, con Notas y Calculadora)
    LD HL,ventana
    LD DE,copia
    SIS V_ABRE
    JP C,MARCO_SALIR            ; (no caben más ventanas)
    RET

APP_DIBUJA:                     ; (al empezar)
APP_TAMANO:                     ; (SE_TAMANO y SE_DIBUJA de su ventana)
    LD HL,ordenes
    CTL DIBUJA
    LD HL,txt_estado
    SIS V_ESTADO
    RET

APP_TECLA:                      ; C = la tecla
    LD A,C
    CP T_ESC
    JP Z,MARCO_SALIR
    CP 14                       ; (CTRL+N: Notas)
    RET NZ
    LD A,ACC_NOTAS
    JP ACC_ABRE

APP_CERRAR:
    JP MARCO_SALIR

APP_CLIC:
APP_CLIC2:
APP_BARRA:
APP_IMAGEN:
    RET

; ---- Las acciones de los menús ----
ac_acerca:
    LD HL,txt_titulo
    SIS D_ACERCA
    RET

    INCLUDE "marco.asm"

; ---- Los datos ----
ventana:
    DW 96                       ; x
    DB 40                       ; y
    DW 320                      ; ancho
    DB 120                      ; alto
    DW txt_titulo
    DB VP_MOVER+VP_ESTADO
    DW 0                        ; (sin botones)
    DW 0                        ; (tamaño mínimo: no cambia de tamaño)
    DB 0
    DS VA_TAM-VA_V_TOTAL        ; (las barras y su número)
copia:      DS VA_TAM

menus:
    DB 2
    DW txt_ardesk, 8, op_ardesk
    DW txt_archivo, 64, op_archivo
op_ardesk:                      ; (hasta 4 opciones)
    DW txt_acerca, 0, ac_acerca, 0
    DW 0
op_archivo:
    DW txt_salir, txt_esc, MARCO_SALIR, 0
    DW 0

ordenes:
    DB DO_RECT, PC_VENTANA
    DW 0, 0, 640, 480
    DB DO_TEXTO, CO_NEGRO, PC_VENTANA, 0
    DW 16, 16
    DB "Hola",0
    DB DO_FIN

txt_titulo:     DB "Ejemplo",0
txt_ardesk:     DB "ARdesk",0
txt_acerca:     DB "Acerca de Ejemplo...",0
txt_archivo:    DB "Archivo",0
txt_salir:      DB "Salir",0
txt_esc:        DB "ESC",0
txt_estado:     DB "CTRL+N: Notas",0
txt_acc_notas:  DB "Notas",0    ; (los textos de los accesorios)
txt_acc_calc:   DB "Calculadora",0
mx_cortar:      DB "Cortar",0
mx_copiar:      DB "Copiar",0
mx_pegar:       DB "Pegar",0
mx_todo:        DB "Seleccionar todo",0
```

<a id="accesorios"></a>

### The accessories

The Notes and Calculator accessories can be opened from any program that uses the framework. Each one is a module (`NOTASACC.ARM`, `CALCACC.ARM`) with its own window, which is added to those of the program. The same module serves both families.

**What the program needs:**

1. `DEFINE APP_ACCESORIOS` before including `MARCO.ASM`.
2. The texts, in the program's language: `txt_acc_notas` and `txt_acc_calc` (the menu options) and `mx_cortar`, `mx_copiar`, `mx_pegar` and `mx_todo` (the right-button menu of an accessory).
3. `MARCO.ASM` below 8000h: the module is called with its segment in page 2.

The framework passes each accessory the events of its window; the keys that the accessory does not use reach the program. On exit, each accessory saves its own data and closes.

**The routines:**

| Routine | Input | Output |
|---|---|---|
| ACC_ABRE | A = ACC_NOTAS (0) or ACC_CALC (1) | Carry if it has not been possible (no module, no memory or no room for another window). If it is already open, its window is brought to the front |
| ACC_M_PON | HL = the menus, as for `SIS M_PON` | Places them in the top bar and adds the accessories to the ARdesk menu |

**The ARdesk menu**: if the program's first menu is titled `ARdesk`, `ACC_M_PON` adds to its options a separator line, Notes and Calculator, which call `ACC_ABRE`; a check mark indicates those that are open. That first menu accepts 4 options at most, and the menu table must be in the program's memory, because it is modified. If the first menu has another title, the menus are set unchanged and the accessories are opened only with `ACC_ABRE`.

With `DEFINE ACC_CON_IMP`, the ARdesk menu also adds Printers, with the text `txt_acc_impre`.

<a id="bancos"></a>

### The banks

The code of a program occupies at most 0100h to BFFFh. A larger program divides its code into **banks**: 16 KB segments that are placed, one at a time, in page 1 (4000h-7FFFh). Nothing is copied when the bank is changed. The memory is laid out as follows:

- **The core**: from 0100h to 3FFFh, always visible. It contains the framework, `APP_SIS.ASM`, `BANCO_MARCO.ASM` and everything that the system calls.
- **The common area** (optional): from 4000h to `BANCO_DIR`. At startup it is copied from bank 0 to all the others, so its code is in all of them. A variable in that area that changes is different in each bank: the variables that the banks share go in the core or in page 3.
- **The banks**: each one is assembled at `BANCO_DIR` and occupies at most up to 7FFFh. Bank 0 is page 1 of the program; for each of the others, the framework requests a segment from the system.
- **Page 2** receives nothing on loading: it is left for data.

<a id="bancos-necesita"></a>

### Programming with banks

1. `DEFINE BANCOS` before including `MARCO.ASM`, and `INCLUDE "banco_mac.inc"` before using its macros.
2. After `INCLUDE "marco.asm"`, in the core: `INCLUDE "app_sis.asm"` and `INCLUDE "banco_marco.asm"`.
3. These definitions:

| Name | Contents |
|---|---|
| BANCO_N | How many banks, counting bank 0 |
| BANCO_DIR | Where the code of the banks begins (4000h, without a common area) |
| bancos_tab | `DW` the size of each bank, in order, from bank 0 |
| fin_com | The end of the core: it cannot go beyond `BANCO_DIR` |
| ovl_imagen | `EQU` the end of the code that is used only at startup; without it, the same as `fin_com` |
| txt_app_arp | The program's .ARP, from the ARdesk folder: `DB "UTILIDAD",5Ch,"X.ARP",0` |
| txt_sin_bancos | The alert shown if there is no memory or the .ARP cannot be read |
| bt_aceptar, bt_cancelar | The texts of those buttons |

At startup, after `SIS P_ABRE` and before `APP_INICIO`, the framework reads the banks from the .ARP, puts them in place and copies the common area. If this fails, it shows `txt_sin_bancos` and ends. Before `SIS SALIR` it sets bank 0 again.

<a id="bancos-macros"></a>

### The bank macros

| Macro or routine | Use |
|---|---|
| `BANCO "file"` | Begins a bank: what follows is assembled at `BANCO_DIR` and written to that file |
| `FIN_BANCO label` | Ends the bank; the label receives its size |
| `name: LEJOS bank, routine` | An entry to a routine in another bank. It is called with `CALL name` from any bank or from the core: it sets the bank, calls the routine and restores the previous bank. All the registers are passed on the way there and back, A and the flags as well |
| `BANCO_PON` | A = the bank: sets it in page 1. Preserves everything except AF |

Rules:

- Whatever the system calls (the hooks, the actions of menus and buttons, the menu conditions and the routines of lists, controls and filters) is in the core or is a `LEJOS` entry.
- The `LEJOS` entries go in the core.
- The system can be called from any bank: the service returns with the same bank set, and the data passed to it may be in that bank.

<a id="bancos-arp"></a>

### The .ARP with banks

Each bank is written to its own file. The .ARP is assembled as follows:

1. The 256-byte header (see [The header](#cabecera)).
2. The core, from 0100h to `fin_com`. Thus each byte occupies the position in the file equal to its address.
3. Bank 0, bank 1 and the following ones, one after another and in order, each with the exact size given by `bancos_tab`.

The program reads itself from the path in `txt_app_arp`: it must be installed in that folder and with that name.

<a id="app-sis"></a>

### Other routines in APP_SIS.ASM

Besides what the banks need, `APP_SIS.ASM` contains routines related to the system that any program can use. Those that are not used are not assembled.

| Routine | Input | Output |
|---|---|---|
| RUTA_PREPARA |  | `ruta_buf` = the ARdesk folder, with the final backslash |
| RUTA_DESK | HL = a name | `ruta_buf` = the ARdesk folder and the name (after RUTA_PREPARA) |
| RECURSO_ABRE | HL = a name, from the ARdesk folder | Opens it for reading; carry if it is not possible |
| RECURSO_LEE | DE = the buffer, HL = how many | Carry if it fails or reads less |
| RECURSO_CABECERA | DE = 4 letters | Reads 16 bytes into `rec_cab`; carry if they do not begin with those letters |
| RECURSO_CIERRA |  | Closes the file |
| CREA_RUTA |  | Creates (or empties) the file in `ruta_buf`: B = the file; NZ if it is not possible |
| ALERTA | HL = the text, DE = the buttons | Like `SIS D_AVISO` |
| ALERTA_TEXTO | HL = the text | An alert with a field, `al_libre`, of `AL_LIBRE_MAX` letters (defined by the program). Z if it is accepted and not empty |
| AL_TEXTO | HL, DE, BC = three texts | HL = `al_texto`, the three one after another (128 bytes at most) |
| CADENA_IGUAL | HL, DE = two texts | Z if they are equal |
| SYS_ERROR | DE = a text | Shows it in an alert and ends the program |
| MEM_PIDE |  | A = a new segment; carry if none is left |
| MEM_DEVUELVE | A = the segment |  |
| MEM_VER | A = a segment (0, the program's own) | Sets it in page 2 |
| MEM_TPA |  | The program's own, in page 2 |

`botones_aceptar` is the list of buttons with only OK.

<a id="nombres-ventana"></a>

### The window names

The structures are described byte by byte in the chapters on each service; the library files give a name to each field, valid in both families. `VENTANA.INC` gives those of the window model, whose positions in the classic family and in the HD are in [The window model](#modelo).

| Name | Field |
|---|---|
| VA_X, VA_Y | x, y |
| VA_ANCHO, VA_ALTO | Width, height |
| VA_TITULO | The title |
| VA_PIEZAS | The pieces (VP\_*) |
| VA_BOTONES | The buttons |
| VA_MIN_ANCHO, VA_MIN_ALTO | The minimum size |
| VA_V_TOTAL, VA_V_VISTA, VA_V_POS | The vertical bar |
| VA_H_TOTAL, VA_H_VISTA, VA_H_POS | The horizontal bar |
| VA_NUM | Its number |
| VA_TAM | Its size: 27 in the classic family, 30 in the HD |
| VA_YTAM | The size of the y and the heights: 1 in the classic family, 2 in the HD |

| Name | Piece | Name | Piece |
|---|---|---|---|
| VP_BOTONES | 1 | VP_MOVER | 16 |
| VP_ESTADO | 2 | VP_TAMANO | 32 |
| VP_VERTICAL | 4 | VP_MENUS | 64 |
| VP_HORIZONTAL | 8 | VP_SIN_MARCO | 128 |

The end of a model (the bars and the number) is filled with zeros with `DS VA_TAM-VA_V_TOTAL`, as in [A program with the framework](#marco-ejemplo).

<a id="nombres-form"></a>

### The form names

`CONTROLES.INC` and `CAMPO.INC` give the names of the structure in [Structure](#estructura-form).

| Name | Field | Name | Value |
|---|---|---|---|
| FM_N | How many controls | CTT_ETIQUETA | 0 |
| FM_FOCO | The one with the focus | CTT_BOTON | 1 |
| FM_CTL | The first control | CTT_CASILLA | 2 |
| CT_TIPO | The type (CTT\_*) | CTT_OPCION | 3 |
| CT_X, CT_Y | x, y | CTT_CAMPO | 4 |
| CT_ANCHO | Width | CTT_LISTA | 5 |
| CT_TEXTO | The text | CTT_SEGUIDOS | 6 |
| CT_DATO | Its value | CTB_DEFECTO | 1, the ENTER button (in CT_ARG) |
| CT_ARG | Option, list or button | CTF_GRIS | 1 (in CT_FLAGS) |
| CT_ACCION | Its routine | CTF_OCULTO | 2 |
| CT_FLAGS | Greyed out, hidden | CTF_CAJA | 4: the list, without an arrow, looking like the adjoining buttons |
| CT_TAM | 15 | FM_LISTA_MAX | 16, the options of a list |

**Adjoining buttons** (CTT_SEGUIDOS): a row of buttons of which one is selected. In CT_ANCHO, the low byte is the width of each one and the high byte how many fit per row (0, all in one); CT_TEXTO, their texts one after another, each with its 0 (or, with a value below 256, boxes drawn by the system: SG_TRAMAS, 0, the desktop patterns; SG_COLORES, 1, the colours); CT_DATO, the byte of the selected one; CT_ARG, how many there are. They are separated by SG_HUECO (4) dots.

The field:

| Name | Field |
|---|---|
| AT_TEXTO | DW the text |
| AT_MAX | DW how many letters fit |
| AT_CURSOR to AT_FLAGS | For the system |
| AT_FILTRO | DW the filter (0, any letter) |
| AT_TAM | 18 |

In AT_FLAGS, the system sets AT_CAMBIO (2) when the text changes. `CAMPO.INC` also gives names to the keys: AT_K_BS, AT_K_TAB, AT_K_ENTER, AT_K_ESC, AT_K_SUPR (7Fh) and the cursor keys AT_K_DER, AT_K_IZQ, AT_K_ARRIBA and AT_K_ABAJO.

<a id="nombres-listas"></a>

### The names of lists and tabs

`LISTA.INC` and `PESTANAS.INC` give the names of the structures in [Lists with columns](#lista) and [Tabs](#pestanas).

| Name | Field | Name | Field |
|---|---|---|---|
| LS_X, LS_Y | x, y | PS_X, PS_Y | x, y |
| LS_ANCHO, LS_ALTO | Width (with the bar), height | PS_ANCHO | Width |
| LS_N | How many rows | PS_N | How many |
| LS_PRIMERA | The first visible one | PS_ELEGIDA | The selected one |
| LS_ELEGIDA | The selected one | PS_TEXTOS | Their names |
| LS_COLS | The columns | PS_FLAGS | PSF_CERRAR (1), PSF_GRIS (2) |
| LS_TEXTO | The texts routine | PS_MARCAS | The marked ones |
| LS_FLAGS | LSF_TITULOS (1), LSF_CASILLAS (2) | PS_PRIMERA | The first visible one |
| LS_CASILLA | The check boxes routine | PS_TAM | 14 |
| LS_PINTA | The routine for the program's own drawing of each row |  |  |
| LS_TAM | 30 |  |  |

- LS_NINGUNA (0FFFFh): no row selected. LC_DERECHA (1): a right-aligned column.
- What `LISTA_CLIC` returns in B: LSC_NADA (0), LSC_FILA (1), LSC_DOBLE (2), LSC_TITULO (3), LSC_CASILLA (4).
- The fields from 21 to 27 (LS_ESTADO, LS_CUENTA, LS_AGARRE, LS_ULTIMA, LS_T) and the LSE\_* names belong to the system.

<a id="nombres-medidas"></a>

### The measurements of the controls

| Name | Classic | HD | Measurement |
|---|---|---|---|
| CT_ALTO | 11 | 22 | Height of a form control |
| SG_ALTO | 14 | 22 | Height of the adjoining buttons |
| LS_FILA_H | 10 | 18 | Height of a list row |
| LS_BARRA_W | 16 | 16 | Width of a list's bar |
| LS_FLECHA_H | 11 | 16 | Height of each arrow of the bar |
| LS_ASC_H | 8 | 16 | Minimum height of the bar's scroll box |
| LS_CASILLA_W | 13 | 18 | Width of the check box of each row |
| PS_ALTO | 12 | 22 | Height of the tab strip |
| PS_CERRAR_W | 12 | 16 | Width of a tab's close box |
| PS_FLECHAS | 32 | 32 | Width of the arrows of the strip |

A source that serves both families takes the measurements from `CTL MEDIDAS` (see [CTL MEDIDAS](#ctl-medidas)) at run time, instead of these constants.

<a id="pantalla-clasica"></a>

### The classic family's screen

`PANTALLA_DEFS.INC` and `SIS_PANTALLA.INC` give the measurements of the classic family's screen. They are needed by every program of the classic family that uses the `VA_*` names or the framework. In the HD, their equivalents are `HD_DEFS.INC` and `HD_VENTANA.INC` (see [What is included](#lib-incluir)).

| Name | Value | Contents |
|---|---|---|
| PANT_ANCHO, PANT_ALTO | 512, 212 | The screen |
| MENU_ALTO | 12 | The menu bar, with its line |
| C_GRIS_CLARO, C_NEGRO, C_BLANCO, C_GRIS | 0 to 3 | The four colours of the screen |
| VA_COMPLETA_Y, VA_COMPLETA_ALTO | 11, 201 | The y and the height of a full-screen window, from x 0 and 512 wide |
| ST_NORMAL, ST_BLANCO |  | Styles of `SIS T_TEXTO` (in B): black on white, white on black. In general, the ink times 4 plus the background |
| ST_NEGRITA | 80h | Added to the style, bold |

The other names in `PANTALLA_DEFS.INC` (the VDP ports and the allocation of video memory) describe the system's use of the screen: a program does not use them (see [Rules for a program](#lista-normas)).

<a id="normas"></a>

## Rules

<a id="lista-normas"></a>

### Rules for a program

1. **Only within the window and with the services.** The VDP, the palette, the sprites or the video memory are not accessed directly, and the screen mode is not changed.
2. **Be able to repeat the drawing** with SE_DIBUJA and SE_TAMANO, at any time.
3. **Always check the carry.** Memory, disk space or the network may be lacking: report it with an alert and continue.
4. The stack in page 3. Also that of anything that runs from an interrupt.
5. **Always exit with the SALIR service** (`SIS SALIR`), with the files closed, the hooks restored, the sound silenced and the network closed.
6. Do not use system addresses that do not appear in this manual, nor rely on whatever was in memory.
7. In a long job, `SIS ESPERA` and, from time to time, `SIS EV_MIRA`, so that it can be interrupted with ESC.
8. Ask before losing changes (`SIS D_GUARDAR`).
9. Texts outside the code, so that they can be translated.
10. The usual keys: `^C` copy, `^X` cut, `^V` paste, `^Z` undo.

<a id="no-hay"></a>

### What the system does not provide

- Arcs (they are drawn with DO_RAYA).
- Exclusive-OR lines.
- An image clipboard.
- Password fields.
- Sprites in a window.
- Sound services.
- Launching a DOS program and returning.

<a id="ejemplo"></a>

## Complete example

The example opens a window with a menu, a button and a status line, and counts the clicks made in it. It works in both families with the same binary.

<a id="ejemplo-pasos"></a>

### How it works

1. **System check** (`start`): compares the letters `SIS` at `SIS_BLOQUE` (0C010h), requires interface version 8 and that `SIS_SEG` (0C0FEh) is not 0. If this fails, it jumps to `no_system`, which writes a message with the DOS `_STROUT` function and ends with `_TERM`.
2. **Screen and family**: `SIS P_ABRE` opens the screen; `CTL MEDIDAS` fills the `sizes` table. If the high byte of the screen height (`MD_PANT_H`) is other than 0, it is the HD and `window_hd` is used; otherwise, `window_classic`.
3. **The window**: `SIS V_ABRE` opens it with the copy in `window` (30 bytes, enough room in both families). `SIS V_MENUS` gives it the menu bar. Then the interior is drawn.
4. **The event loop** (`loop`): SE_IMAGEN is ignored; SE_CERRAR and the ESC key end the program; SE_MENU and SE_BOTON jump to the action that arrives in HL, with the return to `loop` on the stack; SE_CLIC increments the digit and redraws; SE_DIBUJA and SE_TAMANO redraw.
5. **The actions**: `ac_greet` shows an alert with `SIS D_AVISO`; `ac_quit` removes the return address from the stack and ends with `SIS SALIR`.
6. **The drawing** (`draw`): a single list of commands with `CTL DIBUJA` (a background covering the whole interior, clipped by the system; a frame; a text with the digit) and the text of the status line with `SIS V_ESTADO`.

The window model is defined twice, because the y and the height occupy one byte in the classic family and two in the HD. The background rectangle uses 640 x 480 to cover any window: the excess is clipped.

<a id="ejemplo-defs"></a>

### DOS definitions

The example includes a file `defs.asm` with these three DOS definitions:

```
BDOS        EQU 0005h
_STROUT     EQU 09h
_TERM       EQU 62h
```

<a id="listado"></a>

### The listing

This is `TEMPLATE/PROGRAM.ASM` from `ORG 0100h` onwards. Before it, the file includes `defs.asm`, `sis.inc` and `arp.inc` and contains the .ARP header and the icon (see [Starting with the template](#plantilla)).

```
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
    DB 40                       ; y
    DW 320                      ; width
    DB 120                      ; height
    DW txt_title
    DB WIN_PARTS
    DW buttons
    DW 0                        ; (the minimum size: it cannot be resized)
    DB 0
    DS 13                       ; (the scroll bars, 0, and its number)
window_hd:
    DW 160                      ; x (a multiple of 8)
    DW 120
    DW 320
    DW 160
    DW txt_title
    DB WIN_PARTS
    DW buttons
    DW 0, 0
    DS 13
window:         DS 30           ; the copy (27 on the classic one, 30 on the HD)

menus:
    DB 1                        ; one menu
    DW txt_file, 8, options     ; its title, its x and its options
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

<a id="ejemplo-arp"></a>

### The example .ARP

To install the example, an .ARP header (see [The header](#cabecera)) is placed in front of it with, at least:

- bytes 0-3, `ARDP`; byte 4, 1;
- byte 5, F_SIS (4), plus F_HD (8) so that DESK HD launches it;
- byte 8, 128;
- its name in bytes 32 to 47 and its icon in bytes 96 to 255.

The resulting file is copied into one of the group folders, for example `UTILIDAD`.
