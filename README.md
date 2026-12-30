# ARdesk SDK

[Español](README.es.md)

Everything needed to write programs for [ARdesk](http://msxclub.es), the graphical desktop for MSX2, in **C** or in **Z80 assembly**.

![A task list written in C](docs/img/tasks.png)

ARdesk takes care of the mouse, the windows, the menus, the dialogs, the files and the printer. Your program is a single `.ARP` file that appears in the desktop with its own icon.

## What is here

| Folder | Contents |
|---|---|
| [`C`](C) | The C library for the SDCC compiler: headers, compiled library, source and three examples |
| [`INCLUDE`](INCLUDE) | The system files for programs in assembly |
| [`TEMPLATE`](TEMPLATE) | A complete program in assembly, to start from (`PLANTILLA` is the same one, in Spanish) |
| [`docs`](docs) | The manuals: [programming in C](docs/c.md) and [programming in assembly](docs/assembly.md) |

Programs need **ARdesk 2.0 or later**, which can be downloaded from [msxclub.es](http://msxclub.es).

**New to programming?** The course [Programa para ARdesk en C, desde cero](http://msxclub.es/cursos/c-ardesk), at msxclub.es, explains it step by step, with exercises (in Spanish).

## Your first program in C

1. Install [SDCC](https://sdcc.sourceforge.net) 3.6.0 or later, with its `bin` folder in the PATH.
2. Download this project (or the ZIP from [Releases](../../releases)).
3. In `C/examples/hello`, run `compile.bat` (Windows) or `sh compile.sh` (Linux, Mac). You get `HELLO.ARP`.
4. Copy `HELLO.ARP` to the MSX, into the `UTILIDAD` folder of ARdesk.
5. Open the Utilities group in the desktop and double-click the new icon.

This is a whole program:

```c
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

## Your first program in assembly

1. Install [sjasmplus](https://github.com/z00m128/sjasmplus), with its folder in the PATH.
2. Copy the `TEMPLATE` folder under another name, next to `INCLUDE`.
3. Run `ASSEMBLE.BAT` (Windows) or `sh assemble.sh` (Linux, Mac). You get `PROGRAM.ARP`, to copy to the MSX like the one in C.

## Licence

MIT: see [LICENSE](LICENSE). The programs you write are yours, free or commercial.

## Questions and problems

Write to [info@msxclub.es](mailto:info@msxclub.es), in English or in Spanish.
