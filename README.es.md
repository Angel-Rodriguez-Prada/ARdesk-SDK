# ARdesk SDK

[English](README.md)

Todo lo necesario para hacer programas para [ARdesk](http://msxclub.es), el escritorio gráfico para MSX2, en **C** o en **ensamblador del Z80**.

![Una lista de tareas escrita en C](docs/img/tasks.png)

ARdesk se encarga del ratón, las ventanas, los menús, los avisos, los ficheros y la impresora. El programa es un solo fichero `.ARP`, que aparece en el escritorio con su propio icono.

## Qué hay aquí

| Carpeta | Contenido |
|---|---|
| [`C`](C) | La librería de C para el compilador SDCC: ficheros de cabecera, librería compilada, fuente y tres ejemplos |
| [`INCLUDE`](INCLUDE) | Los ficheros del sistema para los programas en ensamblador |
| [`PLANTILLA`](PLANTILLA) | Un programa completo en ensamblador, para partir de él (`TEMPLATE` es el mismo, en inglés) |
| [`docs`](docs) | Los manuales: [programación en C](docs/c.es.md) y [programación en ensamblador](docs/assembly.es.md) |

Los programas necesitan **ARdesk 2.0 o posterior**, que se descarga de [msxclub.es](http://msxclub.es).

**¿Empieza a programar?** El curso [Programa para ARdesk en C, desde cero](http://msxclub.es/cursos/c-ardesk), en msxclub.es, lo explica paso a paso, con ejercicios.

## El primer programa en C

1. Instale [SDCC](https://sdcc.sourceforge.net) 3.6.0 o posterior, con su carpeta `bin` en el PATH.
2. Descargue este proyecto (o el ZIP de [Releases](../../releases)).
3. En `C/examples/hello`, ejecute `compile.bat` (Windows) o `sh compile.sh` (Linux, Mac). Se obtiene `HELLO.ARP`.
4. Copie `HELLO.ARP` al MSX, en la carpeta `UTILIDAD` de ARdesk.
5. Abra el grupo Utilidades del escritorio y haga doble clic en el icono nuevo.

Esto es un programa entero:

```c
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

## El primer programa en ensamblador

1. Instale [sjasmplus](https://github.com/z00m128/sjasmplus), con su carpeta en el PATH.
2. Copie la carpeta `PLANTILLA` con otro nombre, al lado de `INCLUDE`.
3. Ejecute `ENSAMBLA.BAT` (Windows) o `sh ensambla.sh` (Linux, Mac). Se obtiene `PROGRAMA.ARP`, que se copia al MSX como el de C.

## Licencia

MIT: ver [LICENSE](LICENSE). Los programas que haga son suyos, gratis o de pago.

## Dudas y problemas

Escriba a [info@msxclub.es](mailto:info@msxclub.es), en español o en inglés.
