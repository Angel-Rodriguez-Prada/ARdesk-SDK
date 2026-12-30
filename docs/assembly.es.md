# Programación

[ARdesk SDK](../README.es.md) · [English](assembly.md)

Servicios del sistema, normas y ejemplo para escribir programas para ARdesk en ensamblador.

## Capítulos

1. [Programación de ARdesk](#intro)
2. [Las llamadas al sistema](#llamadas)
3. [El fichero .ARP](#arp)
4. [La memoria](#memoria)
5. [La ROM del MSX](#rom)
6. [Los eventos](#eventos)
7. [Las ventanas](#ventanas)
8. [Servicios de ventana](#servicios-ventana)
9. [Menús](#menus)
10. [Avisos y diálogos](#dialogos)
11. [Dibujar](#dibujar)
12. [Medidas, textos y la letra fija](#medidas)
13. [Los trozos de VRAM](#trozos)
14. [Figuras y equivalencias con el BASIC](#figuras)
15. [Formularios](#formularios)
16. [Listas y pestañas](#listas)
17. [Ficheros](#ficheros)
18. [Memoria, portapapeles y deshacer](#datos)
19. [Imprimir](#imprimir)
20. [Módulos, red e idiomas](#modulos)
21. [Teclado, mandos y sonido](#teclado)
22. [Otros servicios](#otros)
23. [La clásica y la HD](#familias)
24. [Las librerías](#librerias)
25. [Normas](#normas)
26. [Ejemplo completo](#ejemplo)

<a id="intro"></a>

## Programación de ARdesk

Este manual describe cómo se escribe un programa para ARdesk 2.0: los servicios del sistema, sus parámetros, las estructuras de datos y las normas que debe cumplir el programa. Está dirigido a programadores que conocen el ensamblador del Z80 y el MSX-DOS 2.

<a id="que-es"></a>

### Qué es un programa de ARdesk

ARdesk es un sistema de ventanas dirigido por eventos. Un programa de ARdesk:

1. comprueba que el sistema está cargado;
2. abre la pantalla (`SIS P_ABRE`) y una ventana (`SIS V_ABRE`);
3. pide los eventos en un bucle (`SIS EV_SIGUIENTE`): una tecla, un clic, una opción de un menú, una petición de volver a dibujar;
4. termina con `SIS SALIR`, que no vuelve.

El sistema se encarga del ratón, los menús, los marcos de las ventanas, las barras de desplazamiento, los avisos y el selector de ficheros. El programa dibuja únicamente el interior de su ventana y debe ser capaz de repetir ese dibujo cada vez que el sistema se lo pida.

<a id="familias-intro"></a>

### Las dos familias

ARdesk 2.0 tiene dos familias:

| Familia | Pantalla | Colores |
|---|---|---|
| **Clásica** | MSX2, 512 x 212 puntos | 4 (16 con V9968 o V9990) |
| **HD** | V9990, 640 x 480 puntos | 16 |

Cada programa se escribe para una de las dos. Casi todos los servicios son iguales en ambas; las diferencias se describen en [La clásica y la HD](#familias). Con las precauciones de ese capítulo, un mismo binario puede funcionar en las dos, como el ejemplo de [Ejemplo completo](#ejemplo).

<a id="necesita"></a>

### Qué se necesita

- Un ensamblador del Z80 que admita macros. Los ejemplos de este manual siguen la sintaxis de sjasmplus.
- El fichero de definiciones del sistema, `SIS.INC`, y los que este incluye (`VID.INC` y `COLORES.INC`). Contienen las macros `SIS` y `CTL` y los nombres de los servicios, eventos, errores y constantes del sistema. Los nombres de los campos de las ventanas y de los controles están en otros ficheros para programar (ver [Las librerías](#librerias)). En caso de duda, los valores de `SIS.INC` prevalecen sobre los de este manual.
- Una forma de generar la cabecera del fichero .ARP, descrita byte a byte en [El fichero .ARP](#arp). `ARP.INC`, del paquete de programación, la genera al ensamblar (ver [Empezar con la plantilla](#plantilla)).

El programa se ensambla con origen en `0100h`, como un .COM del DOS, y se le antepone la cabecera de 256 bytes del .ARP.

<a id="plantilla"></a>

### Empezar con la plantilla

El paquete de programación, `ARDESK-PROG.ZIP`, contiene todo lo necesario para empezar:

| Carpeta | Contenido |
|---|---|
| `MANUAL` | Este manual y el de la librería de C, en español y en inglés |
| `INCLUDE` | Los ficheros para programar (ver [Las librerías](#librerias)) y `ARP.INC`, que genera la cabecera del .ARP |
| `PLANTILLA` | `PROGRAMA.ASM`, el ejemplo completo de [Ejemplo completo](#ejemplo), y los guiones para ensamblarlo: `ENSAMBLA.BAT` (Windows) y `ensambla.sh` (Linux y Mac) |
| `TEMPLATE` | La misma plantilla, en inglés: `PROGRAM.ASM`, `ASSEMBLE.BAT` y `assemble.sh` |
| `C` | La librería para programar en C, con el compilador SDCC. Tiene su propio manual, `librec-es.html`, en `MANUAL` |

Para hacer un programa nuevo:

1. Instale el ensamblador sjasmplus y añada su carpeta al PATH del sistema.
2. Copie la carpeta `PLANTILLA` con otro nombre (por ejemplo, `MIPROG`), en la misma carpeta que `INCLUDE`.
3. En `PROGRAMA.ASM`, cambie el nombre del programa en la línea `ARP_CABECERA "Ejemplo", F_SIS+F_HD` (12 letras como máximo) y, si lo desea, el icono.
4. Ensamble con `ENSAMBLA.BAT` o `ensambla.sh`. Se obtiene `PROGRAMA.ARP`, que puede renombrarse (8 letras como máximo).
5. Copie el .ARP a la carpeta de un grupo de ARdesk: `APLICAC`, `UTILIDAD`, `INTERNET` o `JUEGOS`. El programa aparece en ese grupo, con su icono.

A continuación, el programa se escribe a partir de la etiqueta `empieza:`.

**El icono** se dibuja en el propio fuente, justo después de `ARP_CABECERA`: 20 filas de 32 caracteres entre comillas, dentro de `LUA ALLPASS`, `icono {` ... `}` y `ENDLUA`. Cada carácter es un punto:

| Carácter | Color |
|---|---|
| `.` | Transparente (gris claro) |
| `#` | Negro |
| `o` | Blanco |
| `+` | Gris oscuro |

```
    ARP_CABECERA "Mi programa", F_SIS+F_HD
    LUA ALLPASS
    icono {
    "................................",
    ...                              ; (20 filas en total)
    }
    ENDLUA
    ORG 0100h
```

<a id="licencia-prog"></a>

### Licencia

`SIS.INC`, `MARCO.ASM` y los demás ficheros para programar, la guía y los ejemplos se distribuyen con la **licencia MIT**, cuyo texto va con ellos. Pueden utilizarse libremente para escribir programas para ARdesk, gratuitos o de pago. Los programas que cada autor escriba son de su propiedad.

ARdesk, en cambio, es freeware y no puede modificarse (ver LICENCIA.TXT, en la carpeta ARDESK).

<a id="lanzar"></a>

### Cómo se lanza

- Desde el escritorio: con un doble clic en su icono, dentro de la carpeta de su grupo.
- Desde el DOS: con `ARRUN PROGRAMA`.

Si se lanza con un argumento, por ejemplo la ruta de un documento, llega en `0080h`, como en el DOS, tal cual: sin pasar a mayúsculas.

Un programa del DOS que no es de ARdesk (un `.COM` abierto desde DESK o lanzado con `AL_EJECUTA`, ver [Lanzar otro programa](#otro-programa)) lo recibe todo como desde el DOS (DOS2-PIS, apartados 2.3 y 3.5): la línea de `0080h` en mayúsculas, la variable `PARAMETERS` tal cual, `PROGRAM`, `LOAD_FLAG` (0037h) distinto de 0 y las FCB de 005Ch y 006Ch sin nombre, porque la ruta lleva carpetas.

<a id="llamadas"></a>

## Las llamadas al sistema

<a id="forma"></a>

### Forma de las llamadas

Los servicios se llaman con dos macros de `SIS.INC`:

```
SIS D_AVISO        ; CALL 0C014h / DB 7
CTL DIBUJA         ; CALL 0C014h / DB 87, 20
```

- `SIS nombre` equivale a `CALL 0C014h` seguido de un byte con el número del servicio.
- `CTL nombre` equivale a lo mismo con dos bytes: 87 y el número de la función de controles.

<a id="registros"></a>

### Registros

- **Carry** al volver indica que la operación no se ha podido realizar; `A` contiene entonces el código de error.
- IX e IY no cambian nunca.
- `A` y las banderas cambian siempre. Los demás registros cambian solo si el servicio lo indica.
- Los textos terminan en 0 y usan los caracteres del MSX.
- Los números de 16 bits se guardan con el byte bajo primero.
- Cada llamada cuesta unos 140 microsegundos, más lo que tarde el servicio. Para dibujar muchos elementos conviene una sola lista larga con `CTL DIBUJA` en lugar de muchas llamadas.

> **Nota:** Nunca se llama al sistema desde una interrupción ni desde la rutina de condición de un menú.

<a id="errores"></a>

### Códigos de error

| A | Nombre | Significado |
|---|---|---|
| 1 | E_SERVICIO | El servicio (o la orden) no existe en esta versión |
| 2 | E_MEMORIA | No queda memoria, o no cabe |
| 3 | E_FICHERO | Otro error del DOS (se consulta con `SIS F_ERROR`), o el fichero no es del tipo esperado |
| 4 | E_NO_ESTA | No existe (el fichero, la carpeta) |
| 5 | E_LLENO | El disco, o su raíz, está lleno |
| 6 | E_FIN | Final del fichero |
| 7 | E_DISCO | Error del disco (sin disco, protegido) |
| 8 | E_EXISTE | Ya existe |
| 9 | E_NOMBRE | El nombre, la ruta o la unidad no son válidos |

<a id="comprobar"></a>

### Comprobar el sistema

Antes de la primera llamada, el programa comprueba que el sistema está cargado:

1. En `0C010h` deben estar las letras `SIS`.
2. En `0C013h` está la versión de la interfaz: debe ser **8** como mínimo para lo descrito en este manual. El servicio `SIS VERSION` (0) también la devuelve en `A`.
3. El byte de `0C0FEh` debe ser distinto de 0.

La versión de los controles la devuelve `CTL VERSION` (0) en `A`: la descrita en este manual es la **3**.

Si alguna condición falla, el programa lo indica en el DOS y termina. El ejemplo de [Ejemplo completo](#ejemplo) muestra esta comprobación.

Otros datos del sistema que puede leer el programa:

| Dirección | Contenido |
|---|---|
| `0C0E5h` | La versión de Nextor (2, 3...); 0 si no es Nextor |
| `0C0FFh` | 1 si el programa lo ha lanzado DESK |

Los números de los servicios no cambian nunca: los nuevos se añaden al final. Un sistema que no tenga un servicio contesta con carry y E_SERVICIO, aunque su versión de interfaz sea la misma.

<a id="arp"></a>

## El fichero .ARP

Un programa de ARdesk es un fichero .ARP: una cabecera de 256 bytes y, a continuación, el programa, que se carga en `0100h`.

> **Nota:** Con `ARP.INC` no es necesario escribir la cabecera a mano: `ARP_CABECERA` pone las letras `ARDP`, la versión 1, los indicadores, el orden 128 y el nombre en el lugar del español, e `icono { }` pone el icono (ver [Empezar con la plantilla](#plantilla)). F_MODO, F_SIS y F_HD están definidos en `ARP.INC`.

<a id="cabecera"></a>

### La cabecera

| Bytes | Contenido |
|---|---|
| 0-3 | Las letras `ARDP` |
| 4 | 1, la versión de la cabecera |
| 5 | Indicadores (ver más abajo) |
| 6 | 0 |
| 7 | Memoria mínima, en segmentos de 16 KB (0, la que haya) |
| 8 | Orden dentro de su grupo, de menor a mayor (128, sin orden) |
| 9 | (HD) Su icono en ICONOS.HD más 1; 0, el icono genérico de programa |
| 10 | 0 |
| 11-31 | 0 |
| 32-95 | Su nombre en español, inglés, gallego y euskera: 16 bytes cada uno, hasta 12 letras y un 0 |
| 96-255 | Su icono: 32 x 20 puntos, 2 bits por punto |

- **El nombre**: con el español, el inglés, el gallego o el euskera se muestra el nombre de ese idioma; con cualquier otro idioma, el inglés. Si el nombre que corresponde está vacío, se muestra el español.
- **El icono**: 160 bytes, 8 por fila y 20 filas. Cada byte contiene 4 puntos; el de la izquierda, en los bits 7 y 6. Cada punto es un color del 0 al 3 (0 gris claro, 1 negro, 2 blanco, 3 gris oscuro).

<a id="indicadores"></a>

### Los indicadores

| Valor | Nombre | Significado |
|---|---|---|
| 1 | F_MODO | El programa se queda con la pantalla entera |
| 2 | F_RED | Necesita la red |
| 4 | F_SIS | Usa el sistema. Debe ponerse siempre |
| 8 | F_HD | Es para la HD. DESK HD solo lanza los programas que lo llevan |

Los valores se suman.

<a id="ligero"></a>

### Ligero o con F_MODO

Sin F_MODO, el programa es **ligero**: una ventana más sobre el escritorio. Se abre antes y, si el usuario pulsa fuera de él, se vuelve a DESK sin cerrarlo.

Con F_MODO, el programa ocupa la pantalla. En la clásica, debe dibujar también el escritorio (`SIS V_ESCRITORIO`) o abrir una ventana que ocupe toda la pantalla; si no, se ve lo que hubiera antes.

Se recomienda hacer los programas ligeros, salvo que necesiten la pantalla entera o, en la clásica, un dibujo guardado del tamaño de la ventana (ver [Los trozos de VRAM](#trozos)).

<a id="instalar"></a>

### Dónde se instala

El programa se copia en la carpeta de su grupo, dentro de la carpeta de ARdesk: `APLICAC`, `INTERNET`, `JUEGOS` o `UTILIDAD`. Cada grupo admite 16 programas.

<a id="memoria"></a>

## La memoria

<a id="reparto"></a>

### Reparto de la memoria

| Dirección | Uso |
|---|---|
| 0000h-00FFh | El DOS; en 0080h, el argumento |
| 0100h-BFFFh | El programa (si no cabe, en bancos) |
| C000h-C3FFh (clásica), C000h-C1FFh (HD) | Del sistema: no se modifica |
| Desde C400h (clásica) o C200h (HD) | Del programa, hasta la página indicada por `(0006h)` |
| Desde la página de `(0006h)` (CC00h como mínimo) | El lanzador y el DOS: no se modifica |

<a id="normas-memoria"></a>

### Normas de la memoria

- **La pila está siempre en la página 3 y con sitio suficiente** (1 KB es adecuado): el sistema copia en ella textos y otros datos. Al empezar el programa, la pila ya está en la página 3.
- Los datos que se pasan al sistema pueden estar en cualquier página. Excepción: los parámetros de un módulo (`SIS MOD_LLAMA`) deben estar en las páginas 0 o 3.
- Las rutinas que el programa entrega al sistema (la de una lista, la de un control) se llaman con las páginas del programa puestas.
- El código que no cabe entre 0100h y BFFFh se organiza en bancos de la página 1.

<a id="mas-memoria"></a>

### Memoria adicional

El programa puede pedir segmentos de 16 KB (`SIS MEM_PIDE`), que se ven en la página 2 (`SIS MEM_VER`). ARdesk 2.0 requiere 512 KB como mínimo; los segmentos libres los indica `SIS MEM_LIBRES`. Los segmentos se devuelven solos al terminar el programa. Los servicios se describen en [Memoria, portapapeles y deshacer](#datos).

> **Nota:** El DOS no lee ni escribe en un segmento puesto en la página 2. Los datos pasan por un búfer de las páginas 0 o 1; `SIS MEM_COPIA` copia entre segmentos sin cambiar lo que se ve.

<a id="variables"></a>

### Variables del MSX que requieren cuidado

| Variable | Dirección | Norma |
|---|---|---|
| `H.TIMI` | FD9Fh | La usan la cola de impresión y el ratón de espera. Ver [Efectos de sonido](#sonido) |
| `KEYBUF`, `GETPNT`, `PUTPNT` | FBF0h, F3FAh, F3F8h | Las consulta el sistema. No se modifican |
| `JIFFY` | FC9Eh | Se lee; no se escribe |
| `CLIKSW` | F3DBh | Si se cambia, se repone al salir |
| `FNKSTR` | F87Fh | Textos de las teclas de función: si se cambian, se reponen al salir |

<a id="rom"></a>

## La ROM del MSX

Un programa puede usar las rutinas de cálculo de la ROM del BASIC (el MATH-PACK), con la ROM puesta en las páginas 0 y 1 o mediante `CALSLT`. Deben cumplirse estas normas:

1. La rutina que cambia las páginas, y la pila, deben estar en la **página 3**. Las interrupciones pueden seguir activas.
2. **Antes de llamar al sistema o al DOS, el programa debe volver a estar en las páginas 0 y 1.**
3. `CALSLT` es más sencillo, pero deja las interrupciones desactivadas: después hay que ejecutar `EI`.
4. De la ROM solo se usan las rutinas de cálculo. Nada que escriba en la pantalla, espere una tecla o cambie el modo.
5. `DAC` (F7F6h), `ARG` (F847h) y `VALTYP` (F663h) **no se conservan entre llamadas al sistema**. Los valores que deban conservarse se guardan en la memoria del programa.
6. Un error de cálculo (división entre 0, desbordamiento) salta al intérprete del BASIC, que no está disponible. El programa debe comprobar los operandos antes de llamar.

El slot de la ROM se averigua en `EXPTBL` (FCC1h).

<a id="eventos"></a>

## Los eventos

<a id="pedir"></a>

### Pedir eventos

| N.º | Servicio | Descripción |
|---|---|---|
| 5 | EV_SIGUIENTE | Espera al siguiente evento |
| 6 | EV_MIRA | No espera: devuelve SE_NADA si no hay ninguno |

Los dos devuelven el evento en `A` y cambian BC, DE y HL.

| A | Evento | Datos | Significado |
|---|---|---|---|
| 0 | SE_NADA |  | Ningún evento (solo con EV_MIRA) |
| 1 | SE_TECLA | C = la tecla | Una tecla |
| 2 | SE_CLIC | HL = x; y en E (clásica) o DE (HD) | Un clic, en puntos de la pantalla |
| 3 | SE_CLIC2 | Igual que SE_CLIC | Un clic con el botón derecho |
| 4 | SE_IMAGEN |  | Ha pasado una imagen sin otro evento: sirve para animar |
| 5 | SE_MENU | HL = la acción, C = el argumento | Una opción de un menú |
| 6 | SE_CERRAR | HL = la ventana | El cuadro de cierre: salir, o preguntar antes |
| 7 | SE_BOTON | HL = la acción | Un botón de la ventana |
| 8 | SE_BARRA | C = 0 vertical, 1 horizontal; HL = la posición | Una barra de desplazamiento movida: dibujar desde esa posición |
| 9 | SE_TAMANO | HL = la ventana; C = 1 si solo se ha movido | Medir de nuevo y dibujar |
| 10 | SE_DIBUJA | HL = la ventana (0, el escritorio) | Dibujar el interior, que está en blanco |
| 11 | SE_MENU_NADA |  | Un menú cerrado sin elegir |
| 12 | SE_ESTADO | C; HL = x; y en E (clásica) o DE (HD) | Solo si el programa pinta su línea de estado (ver [Las ventanas](#ventanas)) |

<a id="tratar"></a>

### Tratamiento de los eventos

- Con SE_DIBUJA se dibuja **todo** el interior: el sistema recorta a la zona necesaria hasta el siguiente evento.
- Con SE_TAMANO, en la HD, si la ventana solo se ha movido, el sistema copia su contenido y no avisa: antes de usar sus coordenadas, se consultan con `V_DENTRO_EN`.
- Para pasar un clic a coordenadas del interior, se le resta la esquina que da `SIS V_DENTRO_EN`. A los controles del sistema se les pasa el clic tal como llega.
- Con una ventana abierta, los clics fuera del interior son del sistema y llegan como SE_CERRAR, SE_BOTON o SE_BARRA.
- SE_ESTADO: con C = 1, un clic en la línea de estado (HL = x; y en E en la clásica o DE en la HD); con C = 0, hay que pintarla de nuevo entera.

<a id="teclas"></a>

### Las teclas

| Tecla | Código |
|---|---|
| Letras y signos | Su código |
| ENTER | 13 |
| ESC | 27 |
| TAB | 9 |
| BS | 8 |
| SUPR (DEL) | 127 |
| HOME | 11 |
| Cursor derecha | 28 |
| Cursor izquierda | 29 |
| Cursor arriba | 30 |
| Cursor abajo | 31 |
| CTRL y una letra | De 1 a 26 |

- Los cursores llegan al programa como teclas. Sin ratón, con CTRL mueven el puntero y no llegan.
- **F1 a F10** no llegan como una tecla: el MSX introduce en el teclado, letra a letra, el texto que tengan asignado. Para usarlas, el programa lee el teclado directamente (ver [Teclado, mandos y sonido](#teclado)) o vacía sus textos y los repone al salir.
- **CTRL+STOP** no es un evento. Lo comprueba el DOS en sus llamadas y termina el programa. Para detectarlo antes, el programa lee el teclado.

<a id="raton"></a>

### El ratón y las teclas pulsadas

| N.º | Servicio | Devuelve |
|---|---|---|
| 13 | EV_RATON | HL = x; y en E (clásica) o DE (HD); A = los botones (bit 0 izquierdo, bit 1 derecho) |
| 14 | EV_TECLADO | A = las teclas que se mantienen pulsadas: bit 0 SHIFT, bit 1 CTRL, bit 2 GRAPH, bit 4 CODE |

<a id="ventanas"></a>

## Las ventanas

<a id="abrir-ventana"></a>

### Abrir una ventana

`SIS V_ABRE` (39): HL = el modelo de la ventana, DE = el sitio de una copia (0, sin copia). Devuelve en `A` su número, de 1 a 8; carry si no caben más. La ventana se dibuja arriba, con el interior en blanco.

El sistema mantiene la copia al día: el programa la lee, pero no la escribe. En los demás servicios, «la ventana» es su número o la dirección de su copia.

<a id="modelo"></a>

### El modelo de ventana

La posición de cada campo cambia según la familia:

| Campo | Clásica (27 bytes) | HD (30 bytes) |
|---|---|---|
| x | DW en 0, múltiplo de 4 | DW en 0, múltiplo de 8 |
| y | **DB** en 2 | **DW** en 2 |
| Ancho | DW en 3 | DW en 4, múltiplo de 8 |
| Alto | **DB** en 5 | **DW** en 6 |
| Título (0, sin título) | DW en 6 | DW en 8 |
| Piezas | DB en 8 | DB en 10 |
| Botones | DW en 9 | DW en 11 |
| Tamaño mínimo: ancho, alto | DW en 11, DB en 13 | DW en 13, DW en 15 |
| Barra vertical: total, vista, posición | DW en 14, 16, 18 | DW en 17, 19, 21 |
| Barra horizontal: total, vista, posición | DW en 20, 22, 24 | DW en 23, 25, 27 |
| Su número (lo pone el sistema) | DB en 26 | DB en 29 |

**Las piezas** se suman:

| Valor | Pieza |
|---|---|
| 1 | Barra de botones |
| 2 | Línea de estado |
| 4 | Barra de desplazamiento vertical |
| 8 | Barra de desplazamiento horizontal |
| 16 | Se puede mover |
| 32 | Se puede cambiar de tamaño (no menos de 96 x 48; en la HD, 96 x 64) |
| 64 | Barra de menús |
| 128 | Sin marco |

**Los botones**: `DW texto, acción` por cada uno y `DW 0` al final. Al pulsarlos llega SE_BOTON con la acción en HL.

- **Un botón con dibujo**: en lugar del texto, `DB 1`, `DW` el dibujo (24 x 10 puntos, 2 bits por punto: 10 filas de 6 bytes) y su nombre, que aparece en la línea de estado al pasar el puntero por encima.
- **Un texto FFFFh** (con la acción 0) coloca en ese punto de la fila de botones la línea de estado (pieza 2), hasta el lado derecho.

**Ventana a toda la pantalla**: en la clásica, x 0, y 11, 512 x 201; en la HD, x 0, y 18, 640 x 462.

<a id="barras"></a>

### Las barras de desplazamiento

El programa indica, en las unidades que prefiera (filas, por ejemplo), el total, lo que se ve y la posición, con `V_BARRAS` o en el modelo. El sistema mueve la barra y avisa con SE_BARRA.

<a id="servicios-ventana"></a>

## Servicios de ventana

| N.º | Servicio | Entrada | Salida |
|---|---|---|---|
| 39 | V_ABRE | HL modelo, DE copia o 0 | A = número; carry si no caben más |
| 56 | V_QUITA | HL ventana (A distinto de A5h) | Lo que había debajo llega con SE_DIBUJA |
| 41 | V_DENTRO |  | El interior de la de arriba: HL = x, E = y, BC = ancho, D = alto. **En la HD**: HL = x, BC = ancho, DE = alto, sin la y |
| 88 | V_DENTRO_EN | DE = 8 bytes | Lo mismo en DW x, y, ancho, alto: **igual en las dos familias** |
| 67 | V_MEDIDAS | HL ventana (A distinto de A5h) | Como V_DENTRO, de esa ventana |
| 42 | V_TITULO | HL ventana, DE título |  |
| 43 | V_BOTONES | HL ventana, DE botones |  |
| 44 | V_BARRAS | HL ventana, DE = 12 bytes: las dos barras |  |
| 45 | V_ESTADO | HL texto (0, nada) | Escribe en la línea de estado |
| 81 | V_MENUS | HL ventana, DE menús (0, ninguno) | En su barra de menús (pieza 64) |
| 57 | V_REDIBUJA | HL ventana (0, toda la pantalla) | Llega SE_DIBUJA |
| 70 | V_ZONA (clásica) | DE = DW x, x final, y, y final | Esa zona, de nuevo (SE_DIBUJA) |
| 71 | V_SUBE | HL ventana | A = 1: hay que dibujar el interior |
| 59 | V_ACTIVA |  | HL = la de arriba (0, ninguna); A distinto de 0 con un menú abierto o arrastrando algo |
| 58 | V_EN | HL = x; y en E (HD: DE) | HL = la ventana en ese punto (0, el escritorio) |
| 60 | V_ESCRITORIO (clásica) | A = 1: el programa dibuja sobre el escritorio; 2: todo, sin la trama | SE_DIBUJA con HL = 0 |
| 69 | V_DIBUJO (clásica) | HL = una rutina (0, ninguna) | El sistema la llama en lugar de enviar SE_DIBUJA; IX = la ventana |
| 66 | V_RECORTE | DE = 9 bytes | El recorte actual: DW x, x final, y, y final; DB 1 si lo hay |
| 85 | V_ESTADO_ZONA |  | Posición de la línea de estado: HL = x, E = y (HD: DE), BC = ancho; carry si no tiene |
| 40 | V_CIERRA |  | Sin ventana, sin repintar |

- `V_QUITA` y `V_MEDIDAS` reservan el valor A5h en `A` para el sistema: el programa debe llamarlos con otro valor.
- `V_ESTADO` solo pinta desde la primera letra que cambia.
- Para que un programa valga en las dos familias, se recomienda `V_DENTRO_EN`, que da las medidas siempre en 16 bits.

<a id="menus"></a>

## Menús

<a id="estructura-menus"></a>

### Estructura de los menús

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

Cada opción ocupa cuatro palabras: texto, atajo, acción y condición.

- **Texto**: 0 indica el final; 1, una raya separadora.
- **Atajo**: solo es el texto que aparece a la derecha (0, ninguno). La tecla la atiende el programa.
- **Acción**: lo que llega en HL con SE_MENU; normalmente, una rutina del programa.
- **Condición**: 0, siempre activa; o una rutina que deja A = 1 (activa) o 0 (en gris). La rutina **no llama al sistema**, solo lee datos de las páginas 0 y 1 y puede cambiar todos los registros.
- `DW 5, lista, acción, 0`: una lista de opciones que el programa mantiene al día. La lista: DB cuántas y, por cada una, DW su texto, DB 1 (3, con marca) y DB su argumento, que llega en C con SE_MENU.
- `DW 6, lista, acción, atajo`: como `DW 5`, con ese atajo en todas las opciones de la lista.

> **Nota:** Los menús deben permanecer en la memoria mientras estén puestos: el sistema los lee cuando los necesita.

<a id="servicios-menu"></a>

### Servicios de menú

| N.º | Servicio | Entrada | Descripción |
|---|---|---|---|
| 81 | V_MENUS | HL ventana, DE menús | En la barra de menús de la ventana (lo normal). Solo una ventana tiene menús: la última que los pide |
| 16 | M_PON | HL menús (0, ninguno) | En la barra superior de la pantalla |
| 17 | M_CONTEXTUAL | HL opciones | Un menú junto al puntero |
| 64 | M_CONTEXTUAL_EN | HL opciones, DE = x, BC = y | Con el botón aún pulsado: al soltarlo sobre una opción, se elige. La clásica lee solo C; con B = 0 vale en las dos |

Lo elegido llega como SE_MENU.

<a id="contextual"></a>

### El menú del botón derecho

Todos los programas que copian y pegan muestran, con SE_CLIC2, el mismo menú contextual:

1. Cortar (`^X`)
2. Copiar (`^C`)
3. Pegar (`^V`)
4. Una raya
5. Seleccionar todo (`^A`)

Cortar y Copiar aparecen en gris si no hay nada seleccionado; Pegar, si el portapapeles está vacío. `M_CONTEXTUAL` lee las opciones al abrirse y no después, por lo que pueden construirse en la pila.

<a id="dialogos"></a>

## Avisos y diálogos

<a id="servicios-dialogo"></a>

### Servicios

| N.º | Servicio | Entrada | Salida |
|---|---|---|---|
| 7 | D_AVISO | HL texto, DE botones (`DW texto`..., `DW 0`) | A = el botón, desde 0; ESC, el último |
| 63 | D_QUITA |  | Quita un aviso sin botones |
| 15 | D_TEXTO | HL = estructura DT | A = el botón; lo escrito, en el búfer |
| 82 | D_DIALOGO | HL = estructura DG | A = el botón; lo escrito y elegido, en su sitio |
| 47 | D_FICHERO | HL = estructura DF | A = 0 aceptado, 1 cancelado |
| 83 | D_GUARDAR | HL nombre, C = 0 o 1 | Ver más abajo |
| 48 | D_ACERCA | HL = nombre del programa (0, ARdesk) | Hasta una tecla o un clic |

<a id="aviso"></a>

### D_AVISO

- Con DE apuntando a un 0 (sin botones), el aviso no espera: queda en pantalla hasta `SIS D_QUITA`. Sirve para mensajes como «Copiando...».

<a id="d-texto"></a>

### D_TEXTO: aviso con un campo

| Byte | Contenido |
|---|---|
| 0 | DW el texto del aviso |
| 2 | DW los botones (como en D_AVISO) |
| 4 | DW el búfer: lo que se propone y lo escrito, terminado en 0 |
| 6 | DB letras como máximo (hasta 60; el búfer, una más) |
| 7 | DB tipo: 0 cualquier letra; 1 un nombre de fichero (8.3, en mayúsculas, búfer de 13) |

<a id="d-dialogo"></a>

### D_DIALOGO: diálogo con campos

| Byte | Contenido |
|---|---|
| 0 | DW el texto superior (0, sin él; dos líneas como máximo) |
| 2 | DW los botones (de 1 a 3) |
| 4 | DB cuántos campos (de 1 a 6) |
| 5 | Cada campo, 8 bytes |

Cada campo:

| Byte | Contenido |
|---|---|
| 0 | DB tipo: 0 texto, 1 nombre de fichero, 2 una opción, 3 una casilla |
| 1 | DW su etiqueta (0, sin ella) |
| 3 | DW el dato: en un texto, el búfer; en una opción, un byte con la elegida (desde 0); en una casilla, un byte con 0 o 1 |
| 5 | DB en un texto, letras como máximo (hasta 60; el búfer, una más); en una opción, cuántas hay |
| 6 | DW en una opción, sus textos (`DW` por cada uno) |

- TAB, SHIFT+TAB, los cursores arriba y abajo o un clic pasan de un campo a otro. ENTER pulsa el primer botón; ESC, el último.
- Una opción se cambia con los cursores izquierda y derecha, con el espacio o con un clic en sus mitades. Una casilla, con el espacio o un clic.
- Si hay más de un botón, con el último no se cambia nada (equivale a Cancelar).

<a id="d-fichero"></a>

### D_FICHERO: el selector de ficheros

| Byte | Contenido |
|---|---|
| 0 | DB modo: 0 abrir, 1 guardar; más 40h, con unos tipos |
| 1 | DW el título (hasta 40 letras) |
| 3 | DW el búfer de la ruta (64 bytes): al entrar, un fichero o una carpeta de la que se parte; al salir, la elegida |
| 5 | DW el búfer del nombre (13 bytes): al guardar, el nombre propuesto; al salir, el elegido |
| 7 | (con 40h) DW los tipos: de 3 en 3 letras, en mayúsculas, terminados en 0 (`"ARDTXT",0`) |

Devuelve carry si falta el módulo del selector o no hay memoria.

<a id="d-guardar"></a>

### D_GUARDAR: preguntas al guardar

HL = el nombre (40 letras como máximo). Los textos salen en el idioma elegido.

| C | Pregunta | Respuesta en A |
|---|---|---|
| 0 | «Ya existe X. ¿Reemplazarlo?» | 0 Reemplazar, 1 Cancelar |
| 1 | «Hay cambios sin guardar en X.» | 0 Guardar, 1 No guardar, 2 Cancelar |

Con C = 0, el programa comprueba antes si el fichero existe (por ejemplo, con `F_PRIMERO`).

<a id="dibujar"></a>

## Dibujar

<a id="ctl-dibuja"></a>

### CTL DIBUJA

`CTL DIBUJA` (20): HL = una lista de órdenes, en cualquier página. Funciona igual en las dos familias. Las x e y se cuentan desde la esquina del interior de la ventana, en 16 bits con signo; lo que se sale se recorta.

| Orden | Datos, detrás del byte de la orden |
|---|---|
| 0 DO_FIN | Termina la lista |
| 1 DO_RECT | DB color / DW x, y, ancho, alto: rectángulo relleno |
| 2 DO_MARCO | DB color / DW x, y, ancho, alto: solo el borde, de un punto |
| 3 DO_RAYA | DB color / DW x1, y1, x2, y2: una raya en cualquier dirección. En la HD, el color más 80h la dibuja doble, en y e y + 1 |
| 4 DO_TEXTO | DB tinta, fondo, estilo / DW x, y / el texto y un 0 (120 letras; 10, otra línea). En la clásica, la x múltiplo de 4 |
| 5 DO_MUEVE | DW x, y, ancho, alto, x e y de destino: copia una zona del interior |
| 8 DO_IMAGEN | DB trozo / DW sx, sy, x, y, ancho, alto: de un trozo a la ventana |
| 10 DO_ELIPSE | DB color (más 80h, rellena) / DW x, y del centro, radio horizontal, radio vertical (de 0 a 1023) |
| 11 DO_FIGURA | Como DO_IMAGEN, sin pintar los puntos de color 0 del trozo |
| 12 DO_FIJA | DB tinta, fondo, estilo / DW x, y / DB cuántas (0 a 80) / sus códigos (0 a 255): la letra de 80 columnas, con fondo. En la clásica, la x múltiplo de 2 |

Solo en la HD existen además 6 DO_ICONO, 7 DO_LETRAS y 9 DO_CAJAS (ver [La clásica y la HD](#familias)).

- Una orden que no existe corta la lista en ese punto y devuelve carry con E_SERVICIO; lo anterior ya está pintado.
- El estilo de DO_TEXTO: 1 (DT_NEGRITA), negrita. En la HD, 2 (DT_FIJA) coloca cada letra en una casilla de 8 puntos, sin fondo, y pinta solo la primera línea; la clásica lo ignora.
- **Un punto**: DO_RECT de 1 x 1. Para muchos puntos, se escriben en un trozo línea a línea con VR_ESCRIBE (ver [Los trozos de VRAM](#trozos)).
- **Un círculo en la clásica**: los puntos son el doble de altos que de anchos; para verlo redondo, el radio horizontal debe ser el doble del vertical. Con radio 0 se obtiene un punto o una raya.
- **DO_FIGURA**: solo el color 0 (gris claro) es transparente.

<a id="colores"></a>

### Los colores

| Color | Nombre | Color | Nombre |
|---|---|---|---|
| 0 | Gris claro | 8 | Morado |
| 1 | Negro | 9 | Azul |
| 2 | Blanco | 10 | Cian |
| 3 | Gris oscuro | 11 | Verde |
| 4 | Amarillo | 12 | Verde oscuro |
| 5 | Naranja | 13 | Marrón |
| 6 | Rojo | 14 | Tostado |
| 7 | Magenta | 15 | Gris medio |

En `COLORES.INC` se llaman `CO_GRIS_CLARO`, `CO_NEGRO`, etc. Desde el 16 están los colores del interfaz, que conviene usar para que el programa se vea igual que el sistema:

| Color | Nombre | Uso |
|---|---|---|
| 16 | PC_VENTANA | Fondo de la ventana y de los formularios |
| 17 | PC_MARCO | Marcos y rayas |
| 18 | PC_BOTON | Cara de un botón |
| 19 | PC_LUZ | Relieve, parte clara |
| 20 | PC_SOMBRA | Relieve, parte oscura |
| 21 | PC_ELEGIDO | Fondo de lo elegido |
| 22 | PC_LETRA_ELEGIDO | Letras de lo elegido |
| 23 | PC_GRIS | Lo que no se puede usar |
| 24 | PC_ACENTO | El foco, el botón por defecto |
| 25 | PC_ENLACE | Un enlace |
| 26 | PC_AVISO | Un error, un aviso |
| 27 | PC_TITULO | Barra de título de la ventana de delante |
| 28 | PC_TITULO_INACTIVA | Barra de título de las de atrás |
| 29 | PC_ESCRITORIO | Fondo del escritorio |
| 30 | PC_CABECERA | Cabeceras de listas y tira de pestañas |
| 31 | PC_VISOR | Fondo de un visor, como el de la Calculadora |
| 32 | PC_LETRA_VISOR | Letras de un visor |

Cuando la pantalla tiene 4 colores, el sistema convierte cada color en uno de los 4.

<a id="medidas"></a>

## Medidas, textos y la letra fija

<a id="ctl-medidas"></a>

### CTL MEDIDAS

`CTL MEDIDAS` (19): DE = un sitio de 14 bytes, donde deja:

| Byte | Nombre | Contenido |
|---|---|---|
| 0 | MD_PANT_W | DW ancho de la pantalla |
| 2 | MD_PANT_H | DW alto de la pantalla |
| 4 | MD_MENU_H | DB alto de la barra de menús |
| 5 | MD_CTL_H | DB alto de un control de formulario |
| 6 | MD_FILA_H | DB alto de una fila de lista |
| 7 | MD_BARRA_W | DB ancho de la barra de una lista |
| 8 | MD_PEST_H | DB alto de la tira de pestañas |
| 9 | MD_LETRA_W | DB ancho de una letra |
| 10 | MD_LETRA_H | DB alto de una letra |
| 11 | MD_COLORES | DB cuántos colores se ven: 4 con el V9938; 16 con el V9968, la V9990 y en la HD |
| 12 | MD_FIJA_W | DB ancho de la letra de 80 columnas |
| 13 | MD_FIJA_H | DB alto de la letra de 80 columnas |

<a id="otros-dibujo"></a>

### Otros servicios de dibujo

| Servicio | Entrada | Salida |
|---|---|---|
| SIS T_ANCHO (8) | HL = un texto | BC = su ancho (la línea más larga), A = sus líneas |
| CTL MARCA (21) | HL = x, DE = y, BC = ancho, IX = alto | Marca lo elegido. Con carry, el programa lo repinta con los colores 21 y 22 |
| CTL CURSOR (22) | Como CTL MARCA | El cursor de escribir |
| SIS P_PUNTERO (12) | A = 0 lo esconde, 1 lo pone, 2 lo aparta | En la HD, 2 equivale a 1 |

<a id="fija"></a>

### La letra de 80 columnas (DO_FIJA)

- En la clásica es la letra de la ROM del MSX, la de `SCREEN 0: WIDTH 80`; en la HD, la letra del sistema, centrada en su casilla. En las dos, con todos los códigos del MSX (los gráficos del 0 al 31 también; no hay códigos de control).
- Cada letra ocupa `MD_FIJA_W` x `MD_FIJA_H`: 6 x 8 en la clásica y 8 x 16 en la HD.
- Para una fila con varios colores, se emite una orden por tramo en la misma lista; el vídeo inverso se obtiene intercambiando tinta y fondo.
- Una fila de 80 columnas ocupa 480 puntos de ancho en la clásica y 640 en la HD.

Estilos de DO_FIJA:

| Valor | Nombre | Efecto |
|---|---|---|
| 1 | DF_SUBRAYA | Subrayada: la última línea, entera de la tinta |
| 2 | DF_COLORES | Un color por letra |
| 4 | DF_FONDO16 | Con DF_COLORES: fondo de 16 colores (solo la clásica) |

**Un color por letra (DF_COLORES):** el byte «cuántas» cuenta bytes: las letras y, detrás, un byte por letra (bits 0-3 la tinta; bits 4-6 el fondo, de los 8 primeros colores; bit 7, subrayada), hasta 40 letras por orden (`DO_FJ_COL`). La tinta, el fondo y el subrayado de la orden no se usan. Una fila de 80 letras requiere dos órdenes. Con `DF_COLORES + DF_FONDO16`, el byte de cada letra lleva la tinta en los bits 0-3 y el fondo en los 4-7 (16 colores), sin subrayado. DF_FONDO16 solo existe en la clásica y se usa cuando la pantalla tiene 16 colores.

**Programas sin ventana** (pantalla entera, sin ventana): no pueden usar `CTL DIBUJA`, que pinta en el interior de la ventana. Para la letra fija usan `SIS P_FIJA` (95): HL = una orden DO_FIJA con la x y la y de la pantalla, recortada a ella. Solo en la clásica; a pantalla completa caben 23 filas.

<a id="trozos"></a>

## Los trozos de VRAM

Un **trozo** es un dibujo guardado en la memoria de vídeo, fuera de la pantalla. Un programa que dibuja una sola vez lo hace todo en un trozo y, con cada SE_DIBUJA, lo copia a la ventana con DO_IMAGEN. Con el destino en un trozo se compone toda la escena sin que se vea y se copia de una vez.

<a id="ctl-vram"></a>

### CTL VRAM

`CTL VRAM` (39): B = la función, A = el trozo.

| B | Función | Entrada | Salida |
|---|---|---|---|
| 0 | VR_PIDE | HL ancho, DE alto | A = el trozo. Contiene lo que hubiera: hay que pintarlo antes de enseñarlo |
| 1 | VR_SUELTA | A = el trozo | Lo libera |
| 2 | VR_ESCRIBE | DE línea, HL sus puntos | Escribe la línea entera |
| 3 | VR_LEE | DE línea, HL destino | Lee la línea entera |
| 4 | VR_DESTINO | A = un trozo, o 0FFh la ventana | `CTL DIBUJA` pinta ahí desde ese momento |
| 5 | VR_FICHERO | HL = la ruta de una imagen | La pone en el trozo, ajustada a su tamaño |
| 6 | VR_MIDE | HL = la ruta (A no importa) | HL = ancho, DE = alto |
| 7 | VR_PUNTO | HL = x, DE = y | A = el color; E_NO_ESTA si está fuera |
| 8 | VR_PINTA | HL = DW x, y / DB color, borde | Rellena desde ese punto hasta el borde |
| 9 | VR_FIGURAS | A = el fondo, HL = la tabla | Solo la HD: figuras que se mueven sobre el fondo |

<a id="detalles-trozos"></a>

### Detalles

- **Los puntos de una línea**: 2 por byte en las dos familias (4 bits por punto, un color del 0 al 15); el de la izquierda, en los bits altos. En la clásica con el V9938, cada color se guarda como el suyo de los 4 que se ven (al leerlo, del 0 al 3); con el V9968 y la V9990, los 16. El ancho se redondea hacia arriba: a múltiplo de 4 en la clásica y de 2 en la HD.
- **VR_DESTINO** queda puesto: al terminar, se devuelve a 0FFh. Si se suelta el trozo, también.
- **VR_PINTA** equivale a PAINT. Los colores son los del trozo, del 0 al 15 (no los del interfaz). Con borde 0FFh rellena lo que tenga el color del punto. Lo que ya sea del color de relleno también limita. Puede tener pendientes 90 tramos a la vez (340 en la HD): con un fondo de muchos puntos sueltos puede no bastar; entonces devuelve E_MEMORIA y queda a medias. E_NO_ESTA si el punto está fuera.
- **VR_FICHERO**: en la clásica, las imágenes del MSX2 (SC5 a SC8 y sus recortes), las de MSX2+ y los BMP sin comprimir, en blanco y negro con trama. En la HD, las mismas, en los 16 colores del sistema con trama. Los BMP pueden ser de 1, 4, 8 o 24 bits; uno de 16 bits da E_FICHERO. En la HD gasta pila del programa: la mitad del ancho del trozo y unos 300 bytes más. Errores: E_NO_ESTA, no se puede leer; E_FICHERO, no es una imagen.
- Los trozos se liberan solos al volver a DESK.

<a id="capacidad"></a>

### Capacidad

**Clásica**: 8 trozos y, entre todos, 80 líneas, en múltiplos de 16, de hasta 512 puntos de ancho. Un programa con **F_MODO** (o lanzado desde el DOS) dispone de 208 líneas más, que pueden ir en un solo trozo: una ventana completa. A un programa ligero se le devuelve E_MEMORIA. Dos trozos situados uno al lado del otro gastan las líneas de los dos.

**HD**: 8 trozos, en dos zonas de 1024 x 362 y de 384 x 352, compartidas con las imágenes de las ventanas abiertas (la del programa y las carpetas de DESK). Un trozo mide como máximo 1022 x 362: **un trozo de la ventana completa (640 x 462) no cabe** y hay que repartirlo en varios. Con una carpeta abierta en DESK quedan unos 616 x 362 antes de abrir la ventana del programa. Los trozos grandes se piden antes de abrir la ventana, comprobando el carry.

<a id="figuras"></a>

## Figuras y equivalencias con el BASIC

<a id="vr-figuras"></a>

### VR_FIGURAS (HD)

Mueve varias figuras sobre un fondo en una sola llamada y sin parpadeo. A = el trozo del fondo; HL = la tabla, en cualquier página. En la clásica devuelve E_SERVICIO.

Cabecera de la tabla (6 bytes):

| Byte | Contenido |
|---|---|
| 0 | DB cuántas figuras (16 como máximo) |
| 1 | DB el trozo de trabajo (al menos de 64 x 64; su contenido se pierde) |
| 2 | DW x del fondo en el interior de la ventana |
| 4 | DW y del fondo |

Después, 15 bytes por figura, de la de más abajo a la de más arriba:

| Byte | Contenido |
|---|---|
| 0 | DB el trozo de su dibujo (el color 0, transparente); más 80h, no ha cambiado (solo se pinta si le toca otra que cambia) |
| 1 | DB ancho (de 1 a 32) |
| 2 | DB alto (de 1 a 32) |
| 3 | DW x de su dibujo en el trozo |
| 5 | DW y de su dibujo en el trozo |
| 7 | DW x de destino, desde la esquina del fondo, con signo (8000h: ya no está) |
| 9 | DW y de destino |
| 11 | DW x anterior (8000h: no estaba) |
| 13 | DW y anterior |

- El fondo no cambia: lo que deba quedarse se pinta en él.
- Se recorta al fondo y al interior de la ventana.
- Después de cada llamada, el programa copia los bytes 7 y 9 de cada figura a los bytes 11 y 13.
- Carry con E_NO_ESTA: no están el fondo o el trozo de trabajo, o hay demasiadas figuras.

<a id="basic"></a>

### Equivalencias con el BASIC

| BASIC | ARdesk |
|---|---|
| PSET, LINE, CIRCLE, PRINT | `CTL DIBUJA`, con VR_DESTINO en el trozo |
| PAINT, POINT | VR_PINTA, VR_PUNTO |
| PUT de una figura | DO_IMAGEN, o DO_FIGURA si tiene transparencia |
| GET de una zona | VR_LEE de sus líneas, o una copia entre trozos: VR_DESTINO en el segundo y DO_IMAGEN del primero |
| BLOAD de una imagen | VR_FICHERO |
| Mover una figura | En una misma lista: DO_IMAGEN del fondo donde estaba y DO_FIGURA donde va |
| Círculo o rectángulo relleno | DO_ELIPSE con 80h, o DO_RECT: mucho más rápido que PAINT |

<a id="formularios"></a>

## Formularios

Los controles los dibuja y los gestiona el sistema. El programa pasa su estructura en IX. Las x e y se cuentan desde el interior de la ventana; los clics se pasan tal como llegan.

<a id="estructura-form"></a>

### Estructura

Un formulario: DB cuántos controles (hasta 16), DB el que tiene el foco (0FFh, ninguno) y cada control, 15 bytes:

| Byte | Contenido |
|---|---|
| 0 | DB tipo: 0 etiqueta, 1 botón, 2 casilla, 3 opción, 4 campo, 5 lista desplegable, 6 botones seguidos |
| 1 | DW x (múltiplo de 4) |
| 3 | DW y |
| 5 | DW ancho (campo, lista, botón; un botón con 0, el de su texto) |
| 7 | DW texto (en una lista, una tabla con `DW` por texto) |
| 9 | DW dónde está su valor: un byte; en un campo, su estructura |
| 11 | DB en una opción, cuál es; en una lista, cuántas hay; en un botón, 1 si es el de ENTER |
| 12 | DW su rutina, llamada tras un cambio (A = el valor); 0, ninguna |
| 14 | DB 1 en gris, 2 oculto |

- Las opciones de un mismo grupo comparten el byte de su valor.
- **Botones seguidos** (tipo 6): una fila de botones de los que uno está elegido. En DW ancho, el byte bajo es el ancho de cada botón y el alto, cuántos caben por fila (0, todos en una); DW texto apunta a sus textos, uno tras otro, cada uno con su 0; el valor es un byte con el elegido; el byte 11 indica cuántos hay.
- **Byte 14**: 1 en gris, 2 oculto; en una lista desplegable, más 4 (CTF_CAJA) se muestra como los botones seguidos, sin flecha, con la opción elegida en el centro.
- Un texto o un campo admite 63 letras como máximo.
- **Un campo**, 18 bytes: DW el texto, DW cuántas letras caben, 12 bytes a 0 (del sistema) y DW el filtro.
- **El filtro** de un campo (por ejemplo, de números o de fecha): una rutina del programa que recibe A = la letra y vuelve con carry si vale y A = la letra que se pone. 0, cualquier letra.

<a id="funciones-form"></a>

### Funciones

| CTL | Función | Entrada | Salida |
|---|---|---|---|
| 12 | FORM_DIBUJA |  | Dibuja todos |
| 13 | FORM_UNO | A = cuál | Dibuja ese, otra vez |
| 14 | FORM_FOCO | A = cuál (0FFh, ninguno) |  |
| 15 | FORM_GRIS | A = cuál, C = 1 en gris, 0 no |  |
| 16 | FORM_CLIC | HL = x, la y como llega | Carry: era suyo, A = cuál |
| 17 | FORM_TECLA | A = la tecla | Carry: era suya |
| 18 | FORM_ELEGIDO | A = el C de SE_MENU | Cuando llega SE_MENU con HL = 0FFFEh (una lista desplegable) |

<a id="normas-form"></a>

### Normas

- **No hay un evento al cambiar el foco**, pero se detecta comparando el byte 1 del formulario antes y después de FORM_CLIC y FORM_TECLA. Es el momento de comprobar lo escrito.
- En la rutina de un control no se abre un aviso ni el selector de ficheros: se anota y se hace al volver de la llamada.
- **No hay campos de contraseña** (con asteriscos).

<a id="listas"></a>

## Listas y pestañas

<a id="lista"></a>

### Listas con columnas

Estructura de 30 bytes:

| Byte | Contenido |
|---|---|
| 0 | DW x |
| 2 | DW y |
| 4 | DW ancho |
| 6 | DW alto |
| 8 | DW cuántas filas |
| 10 | DW la primera que se ve |
| 12 | DW la elegida (0FFFFh, ninguna) |
| 14 | DW las columnas |
| 16 | DW la rutina de los textos |
| 18 | DB 1 con títulos, 2 con casillas |
| 19 | DW la rutina de las casillas |
| 21 | 7 bytes a 0 (del sistema) |
| 28 | DW la rutina de lo propio de cada fila (0, ninguna) |

- **Las columnas** (9 como máximo; la x de la lista, múltiplo de 4): por cada una, DW x (desde la lista, múltiplo de 4), DW ancho, DB 1 si se alinea a la derecha, DW título; al final, `DW 0FFFFh`.
- **La rutina de los textos**: recibe HL = la fila, A = la columna; devuelve HL = el texto (0, nada).
- **La rutina de las casillas**: recibe HL = la fila, C = 0 (¿está marcada?) o 1 (cámbiala); devuelve A = 0 o 1.

| CTL | Función | Descripción |
|---|---|---|
| 1 | LISTA_DIBUJA | Toda la lista |
| 2 | LISTA_FILAS | Las filas y la barra (han cambiado los datos) |
| 3 | LISTA_VE | Desplaza la lista para que se vea la elegida; no dibuja |
| 4 | LISTA_CLIC | HL = x, la y como llega. Devuelve carry: era suyo. B = 0 nada, 1 una fila, 2 doble clic, 3 un título (A = la columna), 4 una casilla; HL = la fila |
| 5 | LISTA_TECLA | A = la tecla. Devuelve carry: era suya; B = 1 y HL si cambia la elegida |
| 6 | LISTA_IMAGEN | Con cada SE_IMAGEN, para la barra que se mantiene pulsada |

<a id="pestanas"></a>

### Pestañas

Estructura de 14 bytes:

| Byte | Contenido |
|---|---|
| 0 | DW x |
| 2 | DW y |
| 4 | DW ancho |
| 6 | DB cuántas (hasta 16) |
| 7 | DB la elegida |
| 8 | DW sus nombres |
| 10 | DB 1 con casilla de cerrar, 2 en gris |
| 11 | DW las marcadas, un bit por pestaña |
| 13 | DB la primera que se ve |

| CTL | Función | Descripción |
|---|---|---|
| 7 | PEST_DIBUJA | La tira entera |
| 8 | PEST_CLIC | HL = x, la y como llega. Devuelve carry: A = la pestaña; B = 0 en ella, 1 en cerrar, 2 en las flechas |
| 9 | PEST_ELIGE | A = cuál. El clic no la elige: lo hace esta función |
| 10 | PEST_SIGUIENTE | Pasa a la de al lado; devuelve A = la elegida |
| 11 | PEST_ANTERIOR | Pasa a la anterior |

<a id="ficheros"></a>

## Ficheros

<a id="servicios-ficheros"></a>

### Servicios de ficheros

| N.º | Servicio | Entrada | Salida |
|---|---|---|---|
| 23 | F_ABRE | DE ruta, A = 0 leer y escribir, 1 solo leer | B = el fichero |
| 24 | F_CREA | DE ruta (si ya existe, se vacía) | B = el fichero |
| 25 | F_LEE | B, DE búfer, HL cuántos | HL = los leídos; al final, 0 y E_FIN |
| 26 | F_ESCRIBE | B, DE búfer, HL cuántos | HL = los escritos |
| 27 | F_CIERRA | B |  |
| 28 | F_POSICION | B; A = 0 desde el principio, 1 desde la posición actual, 2 desde el final; DE:HL | DE:HL = la posición final |
| 29 | F_BORRA | DE ruta |  |
| 30 | F_RENOMBRA | DE ruta, HL nombre nuevo |  |
| 31 | F_PRIMERO | DE ruta con `*` y `?`, B = 10h para incluir carpetas, HL ficha de 64 bytes | En la ficha: +1 nombre, +14 atributos, +21 tamaño; E_NO_ESTA si no hay |
| 32 | F_SIGUIENTE | HL la ficha | E_NO_ESTA: no hay más |
| 33 | F_ERROR |  | A = el error del DOS del último que falló |
| 34 | F_RUTA_ARDESK | DE = 64 bytes | La carpeta de ARdesk, con la barra final |

- Las rutas, las fichas y los búferes pueden estar en cualquier página.
- Tras `F_RENOMBRA`, los cambios ya están en el disco, como al cerrar un fichero.

<a id="dos"></a>

### El DOS directamente

El programa puede llamar al DOS (`CALL 5`). Es necesario para las carpetas, el espacio libre, la fecha y la hora. Normas:

- Las rutas y los búferes, en la memoria del programa, no en un segmento puesto en la página 2.
- Las rutas, completas y con su unidad.
- El programa instala sus propias rutinas de error y de abortar (funciones 64h y 63h del DOS), para que un error de disco vuelva como un error.
- Nada que escriba en la pantalla ni espere una tecla.

<a id="datos"></a>

## Memoria, portapapeles y deshacer

<a id="segmentos"></a>

### Segmentos de memoria

| N.º | Servicio | Entrada | Salida |
|---|---|---|---|
| 18 | MEM_PIDE |  | A = segmento, B = su slot; carry si no queda |
| 19 | MEM_DEVUELVE | A, B |  |
| 20 | MEM_VER | A, B (0, 0: el del programa) | En la página 2 |
| 21 | MEM_LIBRES |  | A = cuántos segmentos quedan |
| 22 | MEM_COPIA | HL = la copia (10 bytes) | Deja la página 2 como estaba |

La copia de `MEM_COPIA`:

| Byte | Contenido |
|---|---|
| 0 | Origen: DB segmento, DB slot, DW dirección |
| 4 | Destino: igual |
| 8 | DW cuántos bytes |

Segmento 0 y slot 0 indican la memoria que se ve. La copia se hace hacia delante: si origen y destino se solapan, el destino debe estar antes que el origen. Devuelve carry si un slot no es el principal. La pila debe estar en la página 3.

<a id="portapapeles"></a>

### El portapapeles

El portapapeles es de texto y común a todos los programas, también a DESK. No hay portapapeles de imágenes.

| N.º | Servicio | Entrada | Salida |
|---|---|---|---|
| 35 | C_HAY |  | BC = el largo del texto (0, vacío) |
| 36 | C_PON | HL = DB segmento, slot, DW dirección, DW largo (hasta 16381) | Carry: sin memoria |
| 37 | C_LEE | HL = igual, con DW cuántos como máximo | BC = los copiados |
| 38 | C_VACIA |  |  |

<a id="historia"></a>

### Deshacer y rehacer

`SIS HISTORIA` (84): A = la función, HL = la estructura de la historia (17 bytes, del programa, en cualquier página), DE = los datos de un paso, BC = cuántos bytes. El contenido de un paso lo decide el programa (lo de antes, lo de después, el cursor...). Cambia BC, DE y HL.

| A | Función | Descripción |
|---|---|---|
| 0 | HI_ABRE | Empieza, vacía |
| 1 | HI_CIERRA | Termina y devuelve el segmento |
| 2 | HI_VACIA | Sin pasos (por ejemplo, otro documento) |
| 3 | HI_HAY | A: bit 0, hay que deshacer; bit 1, hay que rehacer |
| 4 | HI_PON | Un paso nuevo, DE (BC bytes); olvida lo deshecho |
| 5 | HI_CAMBIA | El paso DE en lugar del último (lo escrito seguido, un solo paso) |
| 6 | HI_DESHACER | Un paso atrás; devuelve BC = sus bytes; los BC primeros (como máximo), a DE. Carry si no hay |
| 7 | HI_REHACER | Un paso adelante, igual |
| 8 | HI_EMPIEZA | Un paso nuevo, por partes (olvida lo deshecho) |
| 9 | HI_ANADE | DE (BC bytes), detrás de lo del paso |
| 10 | HI_ACABA | El paso, terminado |
| 11 | HI_LEE | Lo siguiente del último paso deshecho o rehecho, BC como máximo, a DE; devuelve BC = lo leído (0, nada) |
| 12 | HI_LEE_ATRAS | Lo mismo, desde el final hacia atrás |

En HI_EMPIEZA, HI_ANADE y HI_ACABA, carry indica que el paso no cabe y se olvida.

La estructura de la historia se pone a 0 antes de HI_ABRE. Campos que puede rellenar el programa:

| Byte | Nombre | Contenido |
|---|---|---|
| 0 | HI_SEG | DB el segmento (lo pone el sistema). 0FFh antes de HI_ABRE: usar solo el búfer |
| 2 | HI_BASE | DW el búfer del programa, si no hay segmento |
| 4 | HI_K | DW el tamaño de ese búfer (0, ninguno) |
| 16 | HI_DSEG | DB el segmento de DE si los datos están en la página 2 (0, el del programa) |

El sistema guarda los pasos en un segmento (un paso, hasta 16 KB menos 4) o, si no queda memoria, en el búfer del programa, donde caben menos. Cuando se llena, olvida los más antiguos.

<a id="imprimir"></a>

## Imprimir

`SIS IMP` (86), con A = la función. El trabajo va a una cola, que se imprime mientras se sigue trabajando. La impresora la elige el usuario en Impresoras. Cambia BC, DE y HL; carry indica que no se puede o que se ha cortado.

| A | Función | Entrada | Salida |
|---|---|---|---|
| 0 | IP_ABRE | HL nombre del documento (o 0), DE = 8 tabuladores (o 0) |  |
| 1 | IP_LINEA | HL, BC bytes | Una línea |
| 2 | IP_GRAFICO | HL, BC bytes: DW n y n columnas de 8 puntos (el bit 0, arriba) | Una franja |
| 3 | IP_PAGINA |  | Salto de página |
| 4 | IP_ANCHO |  | HL = puntos de ancho (60 por pulgada), B = líneas de una página |
| 5 | IP_CIERRA |  | Termina: a la cola |
| 6 | IP_CORTA |  | Abandona: no se imprime nada |
| 13 | IP_PICA |  | El siguiente IP_ABRE, en pica, sea cual sea la letra elegida en Impresoras |
| 14 | IP_VISTA |  | El siguiente trabajo es para una vista previa: IP_CIERRA no lo pone en la cola, sino en `ARDESK\COLA\nnn.TMP`, y devuelve HL = nnn |
| 15 | IP_A_COLA | HL = el nnn de IP_VISTA; C = 1 imprimirlo, 0 descartarlo | Carry si no se puede |
| 16 | IP_IMAGEN | HL = DW x, DW ancho, DW alto y la ruta de la imagen, con un 0 |  |

Las funciones 7 a 12 son de la ventana Impresoras: un programa no las usa.

<a id="linea"></a>

### Formato de una línea

Una línea no es solo su texto:

1. DB formato: bits 0 a 2, el estilo; bits 3 y 4, la alineación; bits 5 a 7, la sangría (0, normal).
2. DB 1 si acaba el párrafo.
3. El texto.
4. Un 0.

BC cuenta todos los bytes. Dentro del texto, los códigos 10h a 17h cambian el estilo: se suma a 10h 1 para negrita, 2 para cursiva y 4 para subrayado. Los códigos 18h, 19h y 1Bh ponen la posición normal, el superíndice y el subíndice. El código 9 es un tabulador, que salta a las posiciones dadas en IP_ABRE.

<a id="imp-imagen"></a>

### Imágenes

Para imprimir una imagen de un fichero, antes de sus franjas (IP_GRAFICO, en puntos negros) se llama a IP_IMAGEN con su fichero y su sitio: x y ancho en columnas de 1/60 de pulgada, desde el área de impresión; alto en líneas, 4 por franja. La impresora recibe las franjas; el PDF y la Impresora Wifi la dan en color a partir del fichero.

<a id="modulos"></a>

## Módulos, red e idiomas

<a id="mod"></a>

### Módulos

Un módulo (.ARM) es código que se carga en la página 2 mientras se usa.

| N.º | Servicio | Entrada | Salida |
|---|---|---|---|
| 49 | MOD_CARGA | HL = su nombre, C = su tipo | A = el módulo. Carry: E_NO_ESTA, E_MEMORIA, E_FICHERO (no es de ese tipo) |
| 50 | MOD_LLAMA | A = la función, B = el módulo; C, DE y HL, para ella | Lo que deje la función (AF, BC, DE, HL) |
| 51 | MOD_SUELTA | B = el módulo |  |

Los parámetros que se pasan a un módulo van en las páginas 0 o 3.

Con C más 40h (MOD_PROPIO), el módulo ya está en la página 2 del programa, desde 8000h, y el sistema no lo lee del disco.

<a id="red"></a>

### La red

La red es el módulo `RED.ARM`, de tipo 6. Se carga una vez y permanece cargado mientras se usa. Admite una conexión a la vez.

| A | Función | Entrada | Salida |
|---|---|---|---|
| 1 | INICIA |  | Carry: no hay red |
| 2 | CONECTA | HL = DW el nombre o la IP, DW el puerto | Carry: no se ha podido; espera hasta 10 s |
| 3 | ENVIA | HL = DW los datos, DW cuántos | Carry: no se ha podido |
| 4 | RECIBE | HL = DW el búfer, DW cuántos como máximo (512), DW los recibidos (lo rellena ella) | No espera; carry: cerrada y sin más datos |
| 5 | CIERRA |  | Siempre, antes de soltar el módulo |
| 11 | ESCUCHA | HL = DW el puerto | Espera la conexión de otro equipo |
| 12 | CONEXION |  | A = 1 hecha, 0 aún no; carry: no hay |
| 13 | MI_IP | HL = 4 bytes | La IP de este MSX |

<a id="pdf"></a>

### Imprimir a PDF y al móvil

**A PDF**: módulo `PDF.ARM`, de tipo 20, el mismo en las dos familias. Función 0, PDF_HAZ: HL = DW la ruta del trabajo (`ARDESK\COLA\nnn.TMP` o `.PRN`), DW la del PDF (las dos en las páginas 0 o 3). Devuelve A = 0 hecho; 1, no se ha podido leer el trabajo; 2, no se ha podido escribir el PDF (lo hecho se borra).

**Al móvil**: módulo `ENVIO.ARM`, de tipo 21. Función 0, ENV_HAZ: HL = DW la ruta del trabajo (en las páginas 0 o 3; 0, todos los `nnn.WIF` de la cola), DB 1 para imprimirlo en el móvil o 0 para solo dejarlo allí. Devuelve A = 0 hecho; 1, no. El aviso lo da el módulo en los dos casos.

Para imprimir en la «Impresora Wifi» el programa no hace nada especial: imprime como siempre y el sistema llama al módulo al cerrar el trabajo.

<a id="idiomas"></a>

### Idiomas

`SIS I_IDIOMA` (54) devuelve en A el idioma elegido:

| A | Idioma | A | Idioma |
|---|---|---|---|
| 0 | Español | 5 | Neerlandés |
| 1 | Inglés | 6 | Catalán |
| 2 | Gallego | 7 | Francés |
| 3 | Euskera | 8 | Portugués |
| 4 | Alemán |  |  |

El programa lleva dentro sus textos. Si los tiene en varios idiomas, elige los que corresponden según el valor de `SIS I_IDIOMA`.

<a id="teclado"></a>

## Teclado, mandos y sonido

Para estas funciones no hay servicios: se usan las rutinas del MSX.

<a id="mandos"></a>

### Teclas pulsadas y mandos

- Se leen con `SNSMAT` (0141h), `GTSTCK` (00D5h) y `GTTRIG` (00D8h), mediante `CALSLT` y con `EI` después.
- Las teclas siguen llegando también como SE_TECLA.
- El puerto donde está el ratón no se lee como un mando: el valor que da no es válido.

<a id="sonido"></a>

### Efectos de sonido

- Se escribe en el PSG por los puertos A0h y A1h. La elección del registro y su escritura van siempre entre `DI` y `EI`.
- En el registro 7, el bit 7 a 1 y el bit 6 a 0.
- **Los registros 14 y 15 no se modifican**: son los del ratón.
- Al salir, el PSG queda en silencio.

<a id="musica"></a>

### Música de fondo

La música se engancha a `H.TIMI`:

1. Si `(0C0FFh)` es 1 (el programa lo ha lanzado DESK), antes de engancharse se llama a la dirección contenida en `(0C00Eh)`: deja puesto el gancho de la impresión, que así queda debajo.
2. Se guardan los 5 bytes de `H.TIMI` y se pone un `JP` a una rutina situada en la **página 3**, por debajo de `(0006h)`.
3. La rutina guarda A y, al terminar, lo repone y continúa en los 5 bytes guardados.
4. Dentro de la rutina no se llama al sistema ni al DOS.
5. **Mientras suena la música no se imprime, no se usa el ratón de espera ni se lanza un programa del DOS** (`SIS IMP`, `SIS ESPERA`, `AL_EJECUTA`): se quita la música antes y se vuelve a poner después. Durante `AL_EJECUTA`, el programa lanzado usa la página 3 de la aplicación.
6. El gancho se quita siempre antes de `SIS SALIR`.

En un programa ligero de la clásica, al pulsar fuera de él el sistema retira su rutina y calla el PSG; al volver, lo deja todo como estaba. Otros chips de sonido no los calla el sistema. En la HD, pulsar fuera no detiene el programa.

<a id="otros"></a>

## Otros servicios

<a id="otro-programa"></a>

### Lanzar otro programa

- **Otro .ARP**: se pone la variable de entorno `ARDESK_SIGUE` (función 6Ch del DOS) con el programa, relativo a la carpeta de ARdesk, y opcionalmente un espacio y la ruta de un fichero (79 letras como máximo), por ejemplo `JUEGOS\OTRO.ARP C:\DATOS\A.TXT`. Después se llama a `SIS SALIR`: DESK lo abre al volver, una vez. Lo que deba pasarse de un programa a otro, en un fichero.
- **Retocar una imagen en ARPAINT y volver** (clásica): además de `ARDESK_SIGUE` = `APLICAC\ARPAINT.ARP /V`, se pone `ARDESK_IMAGEN` con la ruta de la imagen y `ARDESK_VUELVE` con el programa que hay que abrir después (y su fichero). Al volver, `ARDESK_IMAGEN` indica dónde ha quedado la imagen: se lee y se borra.
- **Un programa del DOS y volver**: con `AL_EJECUTA` (`CALL 0C00Bh`), que ejecuta un `.COM` o un `.BAT` y vuelve al programa con su memoria tal cual (por ejemplo, un compilador). Está disponible si en C006h está la firma `ARLZ` y en C00Ah un 2 o más.

| Registro | Contenido |
|---|---|
| HL | Ruta completa del programa |
| DE | Argumento, texto acabado en 0; 0, sin argumento |
| BC | Ruta completa del fichero para la salida estándar y la de errores (se crea); 0, a la pantalla de texto, y al acabar espera a que se pulse una tecla; 1 (C00Ah 7 o más), igual pero sin esperar: el programa lee la pantalla de texto antes de poner la suya |
| A (al volver) | 0 si ha ido bien; si no, el error del DOS o el código con que ha terminado el programa lanzado |

La orden completa va en 0081h-00FEh: 126 letras como máximo, que debe comprobar el programa. La pantalla de texto sale con el ancho de `LINL40`; para 80 columnas, se pone antes y se repone al volver. Al volver no quedan instaladas las rutinas de abortar ni de errores.

> **Nota:** Mientras dura, `AL_EJECUTA` necesita 4 segmentos libres del mapper (64 KB) para guardar la memoria del programa. Si no los hay, no ejecuta nada y vuelve con A = 0DEh (.NORAM).

> **Nota:** Con BC = 0 o 1, se vuelve con la pantalla en el modo de texto (SCREEN 0) y el programa debe volver a poner la suya. ARdesk no modifica la VRAM de las páginas 1 a 3, pero el programa lanzado sí puede hacerlo. Con la salida a un fichero, el modo de pantalla no cambia.

<a id="generales"></a>

### Servicios generales

| N.º | Servicio | Descripción |
|---|---|---|
| 0 | VERSION | A = la versión de la interfaz |
| 1 | SALIR | Termina: a DESK o al DOS. No vuelve |
| 2 | P_ABRE | Abre la pantalla de ARdesk, el ratón y el teclado |
| 12 | P_PUNTERO | A = 0 esconde el puntero, 1 lo pone, 2 lo aparta (en la HD, igual que 1) |
| 94 | ESPERA | A = 1: el ratón de espera para un trabajo largo; se quita solo al pedir de nuevo un evento con EV_SIGUIENTE. Si devuelve carry, no está disponible y se continúa |

<a id="reservados"></a>

### Servicios reservados

Los servicios 53, 61, 62, 65, 68, 72 a 77 y 89 a 92 son del sistema y de DESK: un programa no los usa.

<a id="familias"></a>

## La clásica y la HD

<a id="diferencias"></a>

### Diferencias

|  | Clásica | HD |
|---|---|---|
| Pantalla | 512 x 212, puntos el doble de altos que de anchos | 640 x 480 |
| Colores | 4 (16 con V9968 o V9990) | 16 |
| Modelo de ventana | 27 bytes; y y alto en un byte | 30 bytes; todo en dos |
| y de un clic | E | DE |
| x de una ventana | Múltiplo de 4 | Múltiplo de 8 |
| Memoria del programa en la página 3, desde | C400h | C200h |
| Puntos de un trozo | 2 por byte (con el V9938, 4 colores) | 2 por byte |
| Letra | 8 x 8 puntos | 15 de alto, cada letra con su ancho: se mide con T_ANCHO |
| Letra de 80 columnas (DO_FIJA) | 6 x 8 | 8 x 16 |
| y en V_DENTRO, V_MEDIDAS, V_EN, V_ESTADO_ZONA, EV_RATON | En un byte (E) | En DE; V_DENTRO y V_MEDIDAS no la dan |
| Tamaño mínimo de una ventana | 96 x 48 | 96 x 64 |
| Trozos | 80 líneas; con F_MODO, 208 más | 1024 x 362 y 384 x 352, compartidos con las ventanas |
| VR_PUNTO y VR_PINTA | Colores 0 a 15 (con el V9938, VR_PUNTO da 0 a 3) | Colores 0 a 15 |

Los servicios que una familia no tiene vuelven con carry y E_SERVICIO.

<a id="solo-clasica"></a>

### Solo en la clásica

3 P_RECT, 4 T_TEXTO, 9 P_MARCO, 10 P_INVIERTE, 11 P_COPIA, 46 P_FONDO, 78 P_FORMAS, 79 P_VRAM_PIDE, 80 P_VRAM_DEVUELVE, 52 MOD_SERVICIOS, 60 V_ESCRITORIO, 70 V_ZONA, 69 V_DIBUJO y 95 P_FIJA.

Los servicios P_RECT, T_TEXTO, P_MARCO, P_INVIERTE, P_COPIA, P_FONDO y P_FORMAS pintan en coordenadas de la pantalla. Para un programa nuevo se usa `CTL DIBUJA`.

<a id="solo-hd"></a>

### Solo en la HD

| Servicio | Descripción |
|---|---|
| DO_ICONO (orden 6) | DB el dibujo, DB el estado (bit 0, elegido) / DW x, y: un icono de los del sistema. El dibujo: 0 programa, 1 carpeta, 2 texto, 3 disco duro, 4 papelera, 5 disquete, 6 disco en RAM, 7 .BAT, 8 imagen, 9 documento .ARD, 10 otro documento, 11 .ROM, 12 .BAS, 13 .DSK, 15 impresora, 16 hoja de cálculo; los demás, reservados |
| DO_LETRAS (orden 7) | DB el juego (de CTL LETRAS), la tinta, el estilo (bit 0 negrita, bit 1 cursiva) / DW x, y (arriba de la letra) / DB cuántas (120 como máximo) / por cada una, DB su código y DB su avance. Sin fondo |
| DO_CAJAS (orden 9) | DB cuántas (n) / DW x, y, ancho, alto: lo que ocupan todas / n órdenes DO_RECT seguidas. Todas deben caber en ese rectángulo. n = 0: nada |
| CTL LETRAS (38) | HL = el nombre de un fichero .LHD, A = uno de sus juegos; devuelve A = el número para DO_LETRAS; carry y A = error si no se puede. Se libera al volver a DESK |
| CTL PALETA (98) | HL = 16 colores de 3 bytes (rojo, verde y azul, de 0 a 31); 0, la del sistema. Vale mientras la ventana está arriba; se olvida al cerrarla o salir |
| SIS T_ANCHOS (93) | Copia a HL la tabla de 256 bytes con el ancho de cada letra del sistema, para medir textos sin llamar al sistema. La tabla da el ancho de cada letra sin el punto de separación: al medir un texto se suma 1 por letra |
| VR_FIGURAS | Ver [VR_FIGURAS (HD)](#vr-figuras) |

Con otra paleta (CTL PALETA), las imágenes cargadas con VR_FICHERO salen con los colores cambiados.

<a id="mismo-fuente"></a>

### Un mismo fuente para las dos

Para que el mismo fuente valga casi entero en las dos familias:

1. Dibujar con `CTL DIBUJA`.
2. Medir con `V_DENTRO_EN` y `CTL MEDIDAS`.
3. Colocar los controles según esas medidas.
4. Usar los colores del interfaz (16 en adelante).
5. Averiguar la familia al empezar con `CTL MEDIDAS` (alto de la pantalla mayor que 255: la HD) y abrir la ventana con el modelo correspondiente.

<a id="librerias"></a>

## Las librerías

Junto con `SIS.INC` se entregan unos ficheros fuente que dan nombre a las estructuras del sistema y resuelven el trabajo común de todos los programas: el arranque y el bucle de eventos, los accesorios, los programas de más de 48 KB y las medidas de los controles. Se distribuyen con la licencia MIT (ver [Licencia](#licencia-prog)).

<a id="lib-ficheros"></a>

### Los ficheros

| Grupo | Ficheros | Para qué |
|---|---|---|
| Definiciones | `DEFS.ASM` | Las funciones del DOS (`_OPEN`, `_READ`...), las rutinas de la BIOS, las variables del MSX y `RUTA_MAX` (64, una ruta con su 0) |
|  | `SIS.INC` | Las macros `SIS` y `CTL` y los nombres de los servicios, eventos, errores y estructuras. Incluye `VID.INC` y `COLORES.INC` |
|  | `VID.INC` | La interfaz del driver de pantalla. La usa el sistema; un programa no llama al driver (ver [Normas de un programa](#lista-normas)) |
|  | `COLORES.INC` | Los colores `CO_*` y los del interfaz `PC_*` (ver [Los colores](#colores)) |
|  | `VENTANA.INC` | Los nombres del modelo de ventana, `VA_*`, y de sus piezas, `VP_*` |
| El marco | `MARCO.ASM` | El arranque, el bucle de eventos y el reparto de cada evento a una rutina del programa |
|  | `ACC_MOD.INC`, `ACC_HOST.ASM`, `ACC_VENTANA.ASM` (en la HD, `ACC_VENTANA_HD.ASM`) | Los accesorios: Notas y Calculadora en el programa. Los incluye `MARCO.ASM` |
| Los bancos | `BANCO_MAC.INC`, `BANCO_MARCO.ASM`, `BANCO.ASM`, `BANCO_INIT.ASM`, `BANCO_APP.ASM`, `APP_SIS.ASM` | Los programas con código en bancos de la página 1 |
| La pantalla | `PANTALLA_DEFS.INC`, `SIS_PANTALLA.INC` | Las medidas de la pantalla de la clásica, la ventana a toda la pantalla y los estilos de `T_TEXTO` |
| Los controles | `LISTA.INC`, `PESTANAS.INC`, `CONTROLES.INC`, `CAMPO.INC` | Los nombres de las estructuras de [Formularios](#formularios) y [Listas y pestañas](#listas) y las medidas de los controles |

<a id="lib-incluir"></a>

### Qué se incluye

Los ficheros se incluyen unos a otros por su nombre, sin carpeta: todas las carpetas que los contienen deben estar en la búsqueda del ensamblador (en sjasmplus, una opción `--inc` por carpeta).

| Fichero | Incluye |
|---|---|
| `SIS.INC` | `VID.INC` y `COLORES.INC` |
| `PANTALLA_DEFS.INC` | `COLORES.INC` |
| `SIS_PANTALLA.INC` | `VENTANA.INC` |
| `MARCO.ASM`, con `APP_ACCESORIOS` | `ACC_MOD.INC` y `ACC_HOST.ASM`, que incluye `ACC_VENTANA.ASM` (o `ACC_VENTANA_HD.ASM`) |
| `BANCO_MARCO.ASM` | `BANCO.ASM`, `BANCO_INIT.ASM` y `BANCO_APP.ASM` |

`COLORES.INC` puede incluirse más de una vez. El principio de un programa de la clásica que usa el marco:

```
    ORG 0100h
    INCLUDE "defs.asm"
    INCLUDE "pantalla_defs.inc"
    INCLUDE "sis.inc"
    INCLUDE "sis_pantalla.inc"
    JP MARCO_ARRANCA
```

- **En la HD**, en lugar de `PANTALLA_DEFS.INC` y `SIS_PANTALLA.INC` se incluyen `HD_DEFS.INC` y `HD_VENTANA.INC`, que dan los mismos nombres con las medidas de la HD. El fuente se ensambla con el símbolo `HD` definido (en sjasmplus, `-DHD`): `LISTA.INC`, `PESTANAS.INC`, `CONTROLES.INC`, `MARCO.ASM` y `ACC_HOST.ASM` eligen con él lo de cada familia.
- `LISTA.INC`, `PESTANAS.INC`, `CONTROLES.INC` y `CAMPO.INC` se incluyen solo si el programa usa esas estructuras, en cualquier lugar del fuente: contienen solo constantes.
- Un programa sin el marco, como el de [Ejemplo completo](#ejemplo), necesita únicamente `SIS.INC` y las definiciones del DOS que use.

<a id="marco"></a>

### El marco del programa

`MARCO.ASM` contiene el arranque y el bucle de eventos de un programa. Comprueba el sistema, abre la pantalla, pide los eventos y llama, con cada uno, a una rutina del programa: un **gancho**. El programa escribe solo sus ganchos.

El fuente se ordena así:

1. Las definiciones opcionales (`DEFINE`, ver [Opciones del marco](#marco-opciones)), antes de incluir `MARCO.ASM`.
2. `ORG 0100h` y los `INCLUDE` de [Qué se incluye](#lib-incluir).
3. `JP MARCO_ARRANCA`, la primera instrucción.
4. `APP_SIS_MIN EQU n`: la versión mínima de la interfaz del sistema (ver [Comprobar el sistema](#comprobar)).
5. El código del programa y sus ganchos.
6. `INCLUDE "marco.asm"`.
7. Los datos.

`MARCO_ARRANCA` comprueba las letras `SIS`, la versión de la interfaz (como mínimo `APP_SIS_MIN`) y el segmento del sistema. Si algo falla, escribe en el DOS `ARDESK.SIS is missing.` y termina. Si no, llama a `SIS P_ABRE`, a `APP_INICIO` y a `APP_DIBUJA`, y entra en el bucle.

> **Nota:** MARCO.ASM usa BDOS, \_STROUT y \_TERM: el programa incluye antes DEFS.ASM.

<a id="marco-ganchos"></a>

### Los ganchos del marco

Deben existir todos; uno que no haga nada es un `RET`. Pueden cambiar todos los registros. Al volver, el marco pide el siguiente evento.

| Gancho | Cuándo | Registros |
|---|---|---|
| APP_INICIO | Al empezar, con la pantalla ya abierta |  |
| APP_DIBUJA | Al empezar, después de APP_INICIO |  |
| APP_TECLA | SE_TECLA | C = la tecla |
| APP_CLIC | SE_CLIC | HL = x; y en E (HD: DE) |
| APP_CLIC2 | SE_CLIC2, el botón derecho | Como APP_CLIC |
| APP_CERRAR | SE_CERRAR | HL = la ventana |
| APP_BARRA | SE_BARRA | C = 0 la vertical, 1 la horizontal; HL = la posición |
| APP_TAMANO | SE_TAMANO y, sin `APP_VENTANAS`, SE_DIBUJA de una ventana | HL = la ventana; C = 1 si solo se ha movido (con SE_DIBUJA, C = 0) |
| APP_IMAGEN | SE_IMAGEN y los demás eventos que no tienen gancho | A = el evento |

- **Los menús y los botones**: el marco salta a la acción de la opción o del botón (la que llega en HL), con A = el argumento de la opción (el C de SE_MENU) o A = 0 en un botón. La acción termina con `RET`.
- **SE_DIBUJA del escritorio** (HL = 0) se ignora, salvo con `APP_VENTANAS`.
- **Salir**: `CALL MARCO_SALIR` desde un gancho o una acción. El programa termina al volver al marco: se cierran los accesorios y se llama a `SIS SALIR`. Para salir desde un menú basta con poner `MARCO_SALIR` como acción.

Las teclas más usadas tienen nombre en `MARCO.ASM`:

| Nombre | Código | Nombre | Código |
|---|---|---|---|
| T_BS | 8 | T_DERECHA | 1Ch |
| T_TAB | 9 | T_IZQUIERDA | 1Dh |
| T_ENTER | 13 | T_ARRIBA | 1Eh |
| T_ESC | 27 | T_ABAJO | 1Fh |

<a id="marco-opciones"></a>

### Opciones del marco

Se activan con `DEFINE nombre` antes de `INCLUDE "marco.asm"`.

| DEFINE | Efecto |
|---|---|
| APP_ACCESORIOS | Los accesorios (ver [Los accesorios](#accesorios)) |
| APP_ESTADO_ZONAS | SE_ESTADO llama al gancho APP_ESTADO: C = 1, un clic en la línea de estado (HL = x; y en E, en la HD en DE); C = 0, hay que pintarla de nuevo entera |
| APP_VENTANAS | Para programas con varias ventanas: SE_DIBUJA llama al gancho APP_DIBUJA_V, con HL = la ventana (0, el escritorio) |
| APP_VUELTA | Después de cada evento se llama al gancho APP_VUELTA_F |
| APP_ANTES | Antes de la acción de un menú o un botón se llama al gancho APP_ANTES_F, que debe conservar HL y BC |
| FORM_SIS | Lo elegido en la lista desplegable de un formulario (SE_MENU con HL = 0FFFEh) pasa a `CTL FORM_ELEGIDO`. IX debe apuntar al formulario |
| MARCO_SIN_FICHERO | Sin la rutina MARCO_FICHERO |
| BANCOS | El código en bancos (ver [Los bancos](#bancos)) |

<a id="marco-rutinas"></a>

### Rutinas del marco

| Rutina | Uso |
|---|---|
| MARCO_ARRANCA | El arranque: `JP MARCO_ARRANCA` al principio del programa |
| MARCO_SALIR | Termina el programa al volver al marco |
| MARCO_FICHERO | Como `SIS D_FICHERO` (HL = la estructura; devuelve lo mismo). En la clásica, al volver ya está dibujado de nuevo lo que tapaba el selector, mediante APP_TAMANO o APP_DIBUJA_V |
| ACC_ABRE, ACC_M_PON | Con `APP_ACCESORIOS` (ver [Los accesorios](#accesorios)) |
| BANCO_PON | Con `BANCOS` (ver [Los bancos](#bancos)) |

<a id="marco-ejemplo"></a>

### Un programa con el marco

El programa abre una ventana con una línea de estado, pone dos menús en la barra superior y escribe un texto. ESC, el cuadro de cierre o Archivo &gt; Salir terminan; CTRL+N abre Notas.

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

### Los accesorios

Los accesorios Notas y Calculadora pueden abrirse desde cualquier programa que use el marco. Cada uno es un módulo (`NOTASACC.ARM`, `CALCACC.ARM`) con su propia ventana, que se suma a las del programa. El mismo módulo sirve para las dos familias.

**Lo que necesita el programa:**

1. `DEFINE APP_ACCESORIOS` antes de incluir `MARCO.ASM`.
2. Los textos, en el idioma del programa: `txt_acc_notas` y `txt_acc_calc` (las opciones del menú) y `mx_cortar`, `mx_copiar`, `mx_pegar` y `mx_todo` (el menú del botón derecho de un accesorio).
3. `MARCO.ASM` por debajo de 8000h: el módulo se llama con su segmento en la página 2.

El marco pasa a cada accesorio los eventos de su ventana; las teclas que el accesorio no usa llegan al programa. Al salir, cada accesorio guarda lo suyo y se cierra.

**Las rutinas:**

| Rutina | Entrada | Salida |
|---|---|---|
| ACC_ABRE | A = ACC_NOTAS (0) o ACC_CALC (1) | Carry si no se ha podido (sin el módulo, sin memoria o sin sitio para otra ventana). Si ya está abierto, sube su ventana |
| ACC_M_PON | HL = los menús, como `SIS M_PON` | Los pone en la barra superior y añade los accesorios al menú ARdesk |

**El menú ARdesk**: si el primer menú del programa se titula `ARdesk`, `ACC_M_PON` añade a sus opciones una raya, Notas y Calculadora, que llaman a `ACC_ABRE`; una marca indica los abiertos. Ese primer menú admite 4 opciones como máximo, y la tabla de menús debe estar en la memoria del programa, porque se modifica. Si el primer menú tiene otro título, los menús se ponen sin cambios y los accesorios solo se abren con `ACC_ABRE`.

Con `DEFINE ACC_CON_IMP`, el menú ARdesk añade también Impresoras, con el texto `txt_acc_impre`.

<a id="bancos"></a>

### Los bancos

El código de un programa ocupa como máximo de 0100h a BFFFh. Un programa mayor reparte su código en **bancos**: segmentos de 16 KB que se ponen, uno cada vez, en la página 1 (4000h-7FFFh). Al cambiar de banco no se copia nada. La memoria queda así:

- **El núcleo**: de 0100h a 3FFFh, siempre a la vista. Contiene el marco, `APP_SIS.ASM`, `BANCO_MARCO.ASM` y todo lo que llama el sistema.
- **La zona común** (opcional): de 4000h a `BANCO_DIR`. Al arrancar se copia del banco 0 a todos los demás, por lo que su código está en todos. Una variable de esa zona que cambia es distinta en cada banco: las variables que comparten los bancos van en el núcleo o en la página 3.
- **Los bancos**: cada uno se ensambla en `BANCO_DIR` y ocupa como máximo hasta 7FFFh. El banco 0 es la página 1 del programa; para cada uno de los demás, el marco pide un segmento al sistema.
- **La página 2** no recibe nada al cargar: queda para datos.

<a id="bancos-necesita"></a>

### Programar con bancos

1. `DEFINE BANCOS` antes de incluir `MARCO.ASM`, e `INCLUDE "banco_mac.inc"` antes de usar sus macros.
2. Detrás de `INCLUDE "marco.asm"`, en el núcleo: `INCLUDE "app_sis.asm"` e `INCLUDE "banco_marco.asm"`.
3. Estas definiciones:

| Nombre | Contenido |
|---|---|
| BANCO_N | Cuántos bancos, contando el 0 |
| BANCO_DIR | Dónde empieza el código de los bancos (4000h, sin zona común) |
| bancos_tab | `DW` lo que ocupa cada banco, por orden, desde el 0 |
| fin_com | El final del núcleo: no puede pasar de `BANCO_DIR` |
| ovl_imagen | `EQU` el final del código que solo se usa al arrancar; sin él, igual que `fin_com` |
| txt_app_arp | El .ARP del programa, desde la carpeta de ARdesk: `DB "UTILIDAD",5Ch,"X.ARP",0` |
| txt_sin_bancos | El aviso que se muestra si no hay memoria o no se puede leer el .ARP |
| bt_aceptar, bt_cancelar | Los textos de esos botones |

Al arrancar, después de `SIS P_ABRE` y antes de `APP_INICIO`, el marco lee los bancos del .ARP, los pone en su sitio y copia la zona común. Si falla, muestra `txt_sin_bancos` y termina. Antes de `SIS SALIR` vuelve a poner el banco 0.

<a id="bancos-macros"></a>

### Las macros de los bancos

| Macro o rutina | Uso |
|---|---|
| `BANCO "fichero"` | Empieza un banco: lo que sigue se ensambla en `BANCO_DIR` y se escribe en ese fichero |
| `FIN_BANCO etiqueta` | Termina el banco; la etiqueta recibe lo que ocupa |
| `nombre: LEJOS banco, rutina` | Una entrada a una rutina de otro banco. Se llama con `CALL nombre` desde cualquier banco o desde el núcleo: pone el banco, llama a la rutina y repone el banco anterior. Todos los registros pasan a la ida y a la vuelta, también A y las banderas |
| `BANCO_PON` | A = el banco: lo pone en la página 1. Conserva todo salvo AF |

Normas:

- Lo que llama el sistema (los ganchos, las acciones de los menús y los botones, las condiciones de los menús y las rutinas de las listas, los controles y los filtros) está en el núcleo o es una entrada `LEJOS`.
- Las entradas `LEJOS` van en el núcleo.
- Se puede llamar al sistema desde cualquier banco: el servicio vuelve con el mismo banco puesto, y los datos que se le pasan pueden estar en ese banco.

<a id="bancos-arp"></a>

### El .ARP con bancos

Cada banco se escribe en su propio fichero. El .ARP se monta así:

1. La cabecera de 256 bytes (ver [La cabecera](#cabecera)).
2. El núcleo, de 0100h a `fin_com`. Así, cada byte ocupa en el fichero la posición igual a su dirección.
3. El banco 0, el banco 1 y los siguientes, seguidos y en orden, cada uno con el tamaño exacto que indica `bancos_tab`.

El programa se lee a sí mismo desde la ruta de `txt_app_arp`: debe instalarse en esa carpeta y con ese nombre.

<a id="app-sis"></a>

### Otras rutinas de APP_SIS.ASM

`APP_SIS.ASM` contiene, además de lo que necesitan los bancos, rutinas sobre el sistema que puede usar cualquier programa. Las que no se usan no se ensamblan.

| Rutina | Entrada | Salida |
|---|---|---|
| RUTA_PREPARA |  | `ruta_buf` = la carpeta de ARdesk, con la barra final |
| RUTA_DESK | HL = un nombre | `ruta_buf` = la carpeta de ARdesk y el nombre (después de RUTA_PREPARA) |
| RECURSO_ABRE | HL = un nombre, desde la carpeta de ARdesk | Lo abre para leer; carry si no se puede |
| RECURSO_LEE | DE = el búfer, HL = cuántos | Carry si falla o lee menos |
| RECURSO_CABECERA | DE = 4 letras | Lee 16 bytes en `rec_cab`; carry si no empiezan por esas letras |
| RECURSO_CIERRA |  | Cierra el fichero |
| CREA_RUTA |  | Crea (o vacía) el fichero de `ruta_buf`: B = el fichero; NZ si no se puede |
| ALERTA | HL = el texto, DE = los botones | Como `SIS D_AVISO` |
| ALERTA_TEXTO | HL = el texto | Un aviso con un campo, `al_libre`, de `AL_LIBRE_MAX` letras (definido por el programa). Z si se acepta y no está vacío |
| AL_TEXTO | HL, DE, BC = tres textos | HL = `al_texto`, los tres seguidos (128 bytes como máximo) |
| CADENA_IGUAL | HL, DE = dos textos | Z si son iguales |
| SYS_ERROR | DE = un texto | Lo muestra en un aviso y termina el programa |
| MEM_PIDE |  | A = un segmento nuevo; carry si no queda |
| MEM_DEVUELVE | A = el segmento |  |
| MEM_VER | A = un segmento (0, el del programa) | Lo pone en la página 2 |
| MEM_TPA |  | El del programa, en la página 2 |

`botones_aceptar` es la lista de botones con solo Aceptar.

<a id="nombres-ventana"></a>

### Los nombres de la ventana

Las estructuras se describen byte a byte en los capítulos de cada servicio; los ficheros de las librerías dan un nombre a cada campo, que vale en las dos familias. `VENTANA.INC` da los del modelo de ventana, cuyas posiciones en la clásica y en la HD están en [El modelo de ventana](#modelo).

| Nombre | Campo |
|---|---|
| VA_X, VA_Y | x, y |
| VA_ANCHO, VA_ALTO | Ancho, alto |
| VA_TITULO | El título |
| VA_PIEZAS | Las piezas (VP\_*) |
| VA_BOTONES | Los botones |
| VA_MIN_ANCHO, VA_MIN_ALTO | El tamaño mínimo |
| VA_V_TOTAL, VA_V_VISTA, VA_V_POS | La barra vertical |
| VA_H_TOTAL, VA_H_VISTA, VA_H_POS | La barra horizontal |
| VA_NUM | Su número |
| VA_TAM | Lo que ocupa: 27 en la clásica, 30 en la HD |
| VA_YTAM | Lo que ocupan la y y los altos: 1 en la clásica, 2 en la HD |

| Nombre | Pieza | Nombre | Pieza |
|---|---|---|---|
| VP_BOTONES | 1 | VP_MOVER | 16 |
| VP_ESTADO | 2 | VP_TAMANO | 32 |
| VP_VERTICAL | 4 | VP_MENUS | 64 |
| VP_HORIZONTAL | 8 | VP_SIN_MARCO | 128 |

El final de un modelo (las barras y el número) se rellena con ceros con `DS VA_TAM-VA_V_TOTAL`, como en [Un programa con el marco](#marco-ejemplo).

<a id="nombres-form"></a>

### Los nombres del formulario

`CONTROLES.INC` y `CAMPO.INC` dan los nombres de la estructura de [Estructura](#estructura-form).

| Nombre | Campo | Nombre | Valor |
|---|---|---|---|
| FM_N | Cuántos controles | CTT_ETIQUETA | 0 |
| FM_FOCO | El del foco | CTT_BOTON | 1 |
| FM_CTL | El primer control | CTT_CASILLA | 2 |
| CT_TIPO | El tipo (CTT\_*) | CTT_OPCION | 3 |
| CT_X, CT_Y | x, y | CTT_CAMPO | 4 |
| CT_ANCHO | Ancho | CTT_LISTA | 5 |
| CT_TEXTO | El texto | CTT_SEGUIDOS | 6 |
| CT_DATO | Su valor | CTB_DEFECTO | 1, el botón de ENTER (en CT_ARG) |
| CT_ARG | Opción, lista o botón | CTF_GRIS | 1 (en CT_FLAGS) |
| CT_ACCION | Su rutina | CTF_OCULTO | 2 |
| CT_FLAGS | En gris, oculto | CTF_CAJA | 4: la lista, sin flecha, con el aspecto de los botones seguidos |
| CT_TAM | 15 | FM_LISTA_MAX | 16, las opciones de una lista |

**Los botones seguidos** (CTT_SEGUIDOS): una fila de botones de los que uno está elegido. En CT_ANCHO, el byte bajo es el ancho de cada uno y el alto cuántos caben por fila (0, todos en una); CT_TEXTO, sus textos uno tras otro, cada uno con su 0 (o, con un valor menor que 256, cuadros que dibuja el sistema: SG_TRAMAS, 0, las tramas del escritorio; SG_COLORES, 1, los colores); CT_DATO, el byte del elegido; CT_ARG, cuántos son. Están separados por SG_HUECO (4) puntos.

El campo:

| Nombre | Campo |
|---|---|
| AT_TEXTO | DW el texto |
| AT_MAX | DW cuántas letras caben |
| AT_CURSOR a AT_FLAGS | Del sistema |
| AT_FILTRO | DW el filtro (0, cualquier letra) |
| AT_TAM | 18 |

En AT_FLAGS, el sistema pone AT_CAMBIO (2) cuando el texto cambia. `CAMPO.INC` da también nombre a las teclas: AT_K_BS, AT_K_TAB, AT_K_ENTER, AT_K_ESC, AT_K_SUPR (7Fh) y los cursores AT_K_DER, AT_K_IZQ, AT_K_ARRIBA y AT_K_ABAJO.

<a id="nombres-listas"></a>

### Los nombres de las listas y las pestañas

`LISTA.INC` y `PESTANAS.INC` dan los nombres de las estructuras de [Listas con columnas](#lista) y [Pestañas](#pestanas).

| Nombre | Campo | Nombre | Campo |
|---|---|---|---|
| LS_X, LS_Y | x, y | PS_X, PS_Y | x, y |
| LS_ANCHO, LS_ALTO | Ancho (con la barra), alto | PS_ANCHO | Ancho |
| LS_N | Cuántas filas | PS_N | Cuántas |
| LS_PRIMERA | La primera que se ve | PS_ELEGIDA | La elegida |
| LS_ELEGIDA | La elegida | PS_TEXTOS | Sus nombres |
| LS_COLS | Las columnas | PS_FLAGS | PSF_CERRAR (1), PSF_GRIS (2) |
| LS_TEXTO | La rutina de los textos | PS_MARCAS | Las marcadas |
| LS_FLAGS | LSF_TITULOS (1), LSF_CASILLAS (2) | PS_PRIMERA | La primera que se ve |
| LS_CASILLA | La rutina de las casillas | PS_TAM | 14 |
| LS_PINTA | La rutina de lo propio de cada fila |  |  |
| LS_TAM | 30 |  |  |

- LS_NINGUNA (0FFFFh): ninguna fila elegida. LC_DERECHA (1): una columna alineada a la derecha.
- Lo que devuelve `LISTA_CLIC` en B: LSC_NADA (0), LSC_FILA (1), LSC_DOBLE (2), LSC_TITULO (3), LSC_CASILLA (4).
- Los campos de 21 a 27 (LS_ESTADO, LS_CUENTA, LS_AGARRE, LS_ULTIMA, LS_T) y los nombres LSE\_* son del sistema.

<a id="nombres-medidas"></a>

### Las medidas de los controles

| Nombre | Clásica | HD | Medida |
|---|---|---|---|
| CT_ALTO | 11 | 22 | Alto de un control de formulario |
| SG_ALTO | 14 | 22 | Alto de los botones seguidos |
| LS_FILA_H | 10 | 18 | Alto de una fila de lista |
| LS_BARRA_W | 16 | 16 | Ancho de la barra de una lista |
| LS_FLECHA_H | 11 | 16 | Alto de cada flecha de la barra |
| LS_ASC_H | 8 | 16 | Alto mínimo del ascensor de la barra |
| LS_CASILLA_W | 13 | 18 | Ancho de la casilla de cada fila |
| PS_ALTO | 12 | 22 | Alto de la tira de pestañas |
| PS_CERRAR_W | 12 | 16 | Ancho de la casilla de cerrar de una pestaña |
| PS_FLECHAS | 32 | 32 | Ancho de las flechas de la tira |

Un fuente que sirva para las dos familias toma las medidas de `CTL MEDIDAS` (ver [CTL MEDIDAS](#ctl-medidas)) al ejecutarse, en lugar de estas constantes.

<a id="pantalla-clasica"></a>

### La pantalla de la clásica

`PANTALLA_DEFS.INC` y `SIS_PANTALLA.INC` dan las medidas de la pantalla de la clásica. Los necesita todo programa de la clásica que use los nombres `VA_*` o el marco. En la HD, sus equivalentes son `HD_DEFS.INC` y `HD_VENTANA.INC` (ver [Qué se incluye](#lib-incluir)).

| Nombre | Valor | Contenido |
|---|---|---|
| PANT_ANCHO, PANT_ALTO | 512, 212 | La pantalla |
| MENU_ALTO | 12 | La barra de menús, con su raya |
| C_GRIS_CLARO, C_NEGRO, C_BLANCO, C_GRIS | 0 a 3 | Los cuatro colores de la pantalla |
| VA_COMPLETA_Y, VA_COMPLETA_ALTO | 11, 201 | La y y el alto de una ventana a toda la pantalla, desde x 0 y con 512 de ancho |
| ST_NORMAL, ST_BLANCO |  | Estilos de `SIS T_TEXTO` (en B): negro sobre blanco, blanco sobre negro. En general, la tinta por 4 más el fondo |
| ST_NEGRITA | 80h | Sumado al estilo, negrita |

Los demás nombres de `PANTALLA_DEFS.INC` (los puertos del VDP y el reparto de la memoria de vídeo) describen el uso que hace el sistema de la pantalla: un programa no los utiliza (ver [Normas de un programa](#lista-normas)).

<a id="normas"></a>

## Normas

<a id="lista-normas"></a>

### Normas de un programa

1. **Solo dentro de la ventana y con los servicios.** No se accede por cuenta propia al VDP, la paleta, los sprites o la memoria de vídeo, ni se cambia el modo de pantalla.
2. **Saber repetir el dibujo** con SE_DIBUJA y SE_TAMANO, en cualquier momento.
3. **Comprobar siempre el carry.** Puede faltar memoria, sitio en el disco o red: se indica con un aviso y se continúa.
4. La pila, en la página 3. También la de lo que funcione desde una interrupción.
5. **Salir siempre con el servicio SALIR** (`SIS SALIR`), con los ficheros cerrados, los ganchos repuestos, el sonido en silencio y la red cerrada.
6. No usar direcciones del sistema que no figuren en este manual, ni contar con lo que hubiera en la memoria.
7. En un trabajo largo, `SIS ESPERA` y, de vez en cuando, `SIS EV_MIRA`, para poder interrumpirlo con ESC.
8. Preguntar antes de perder cambios (`SIS D_GUARDAR`).
9. Los textos, fuera del código, para poder traducirlos.
10. Las teclas habituales: `^C` copiar, `^X` cortar, `^V` pegar, `^Z` deshacer.

<a id="no-hay"></a>

### Lo que no ofrece el sistema

- Arcos (se dibujan con DO_RAYA).
- Líneas en O exclusivo.
- Portapapeles de imágenes.
- Campos de contraseña.
- Sprites en una ventana.
- Servicios de sonido.
- Lanzar un programa del DOS y volver.

<a id="ejemplo"></a>

## Ejemplo completo

El ejemplo abre una ventana con un menú, un botón y una línea de estado, y cuenta los clics que se hacen en ella. Funciona en las dos familias con el mismo binario.

<a id="ejemplo-pasos"></a>

### Funcionamiento

1. **Comprobación del sistema** (`empieza`): compara las letras `SIS` de `SIS_BLOQUE` (0C010h), exige la versión de interfaz 8 y que `SIS_SEG` (0C0FEh) no sea 0. Si falla, salta a `sin_sistema`, que escribe un mensaje con la función `_STROUT` del DOS y termina con `_TERM`.
2. **Pantalla y familia**: `SIS P_ABRE` abre la pantalla; `CTL MEDIDAS` llena la tabla `medidas`. Si el alto de la pantalla (`MD_PANT_H`) tiene el byte alto distinto de 0, es la HD y se usa `ventana_hd`; si no, `ventana_clasica`.
3. **La ventana**: `SIS V_ABRE` la abre con la copia en `ventana` (30 bytes, sitio suficiente en las dos familias). `SIS V_MENUS` le pone la barra de menús. Después se dibuja el interior.
4. **El bucle de eventos** (`bucle`): SE_IMAGEN se ignora; SE_CERRAR y la tecla ESC terminan; SE_MENU y SE_BOTON saltan a la acción que llega en HL, con la vuelta a `bucle` en la pila; SE_CLIC incrementa la cifra y redibuja; SE_DIBUJA y SE_TAMANO redibujan.
5. **Las acciones**: `ac_saluda` muestra un aviso con `SIS D_AVISO`; `ac_salir` saca de la pila la dirección de vuelta y termina con `SIS SALIR`.
6. **El dibujo** (`dibuja`): una sola lista de órdenes con `CTL DIBUJA` (un fondo que cubre todo el interior, recortado por el sistema; un marco; un texto con la cifra) y el texto de la línea de estado con `SIS V_ESTADO`.

El modelo de ventana se define dos veces, porque la y y el alto ocupan un byte en la clásica y dos en la HD. El rectángulo de fondo usa 640 x 480 para cubrir cualquier ventana: lo que sobra se recorta.

<a id="ejemplo-defs"></a>

### Definiciones del DOS

El ejemplo incluye un fichero `defs.asm` con estas tres definiciones del DOS:

```
BDOS        EQU 0005h
_STROUT     EQU 09h
_TERM       EQU 62h
```

<a id="listado"></a>

### El listado

```
    ORG 0100h
    INCLUDE "defs.asm"          ; (BDOS, _STROUT, _TERM)
    INCLUDE "sis.inc"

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
    DB 40                       ; y
    DW 320                      ; ancho
    DB 120                      ; alto
    DW txt_titulo
    DB GP_PIEZAS
    DW botones
    DW 0                        ; (lo mínimo: no cambia de tamaño)
    DB 0
    DS 13                       ; (las barras, a 0, y su número)
ventana_hd:
    DW 160                      ; x (de 8 en 8)
    DW 120
    DW 320
    DW 160
    DW txt_titulo
    DB GP_PIEZAS
    DW botones
    DW 0, 0
    DS 13
ventana:    DS 30               ; la copia (27 en la clásica, 30 en la HD)

menus:
    DB 1                        ; un menú
    DW txt_archivo, 8, opciones ; su título, su x y sus opciones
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
txt_estado:  DB "Haz clic en la ventana",0
medidas:     DS MD_TAM
```

<a id="ejemplo-arp"></a>

### El .ARP del ejemplo

Para instalar el ejemplo se le antepone una cabecera .ARP (ver [La cabecera](#cabecera)) con, al menos:

- bytes 0-3, `ARDP`; byte 4, 1;
- byte 5, F_SIS (4), más F_HD (8) para que DESK HD lo lance;
- byte 8, 128;
- su nombre en los bytes 32 a 47 y su icono en los bytes 96 a 255.

El fichero resultante se copia en una de las carpetas de grupo, por ejemplo `UTILIDAD`.
