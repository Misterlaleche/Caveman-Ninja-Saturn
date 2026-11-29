# NeoGeoRecomp: riesgos del runtime para Caveman Ninja Saturn

Revisión estática de `sp00nznet/neogeorecomp`, fijada en **af96b2b4b39b42b392b17bcaa6a74a5f27088202**. Se leyeron completos mediante el conector GitHub `tools/m68krecomp/emit.c`, `include/neogeorecomp/cpu.h`, `include/neogeorecomp/bus.h`, `include/neogeorecomp/recomp.h` y `src/exec.c`, y se contrastaron con `src/board.c` y `src/board.h` locales. No se implementó, compiló ni ejecutó un candidato en esta revisión. Las cantidades de tablas proceden de sus declaraciones, no de un binario enlazado.

## Decisión que permite la evidencia

**El runtime existente no es preferible a FAME/C por memoria ni por compatibilidad inmediata de ABI.** Su emisor C sí permite estudiar AOT real del programa, una posibilidad distinta a FAME/C y al generador del intérprete FAME SH-4. Para este proyecto conviene valorar el emisor con un runtime pequeño propio y bloques seleccionados, condicionado a tamaño final y validación del bus y del tiempo. No hay medida de velocidad de Caveman Ninja con ese diseño.

## 1. El dispatcher reserva más de 4 MiB antes del código traducido

[`src/exec.c`](https://github.com/sp00nznet/neogeorecomp/blob/af96b2b4b39b42b392b17bcaa6a74a5f27088202/src/exec.c), líneas 31–89, usa tres tablas densas de punteros a funciones, con `0x80000`, `0x80000` y `0x10000` entradas. A cuatro bytes por puntero, suman **4.25 MiB (4,456,448 bytes)**. Además reserva un bitmap de **136 KiB** y declara `s_miss[65536]`, otros **256 KiB**, más estado de profiling/verificación y el intérprete Musashi de respaldo.

La tabla de dispatch de FAME/C inspeccionada cuesta 256 KiB en ese mismo modelo de punteros; esa comparación sólo incluye las tablas, no el tamaño total de ninguno de los dos candidatos. Conservar únicamente la tabla fija de NeoGeoRecomp todavía costaría 2 MiB; limitar una tabla con una entrada por palabra al ROM CN de `0xc0000` bytes todavía costaría 1.5 MiB. Eliminar la tabla de bancos Neo Geo no resuelve por sí solo el problema. Un dispatcher disperso o especializado es una adaptación necesaria para estudiar AOT en la memoria de este proyecto.

## 2. La paginación de 64 KiB no se puede conectar directamente a la RAM CN

[`bus.h`](https://github.com/sp00nznet/neogeorecomp/blob/af96b2b4b39b42b392b17bcaa6a74a5f27088202/include/neogeorecomp/bus.h), líneas 4–52, proporciona mapas de lectura/escritura de 256 páginas de 64 KiB. Las páginas nulas pasan a callbacks. Las dos tablas de mapas juntas sólo cuestan 2 KiB con punteros de 32 bits; el problema aquí es su granularidad, no su tamaño.

La RAM de trabajo CN ocupa **16 KiB en `0x184000–0x187fff`** (`board.h`: `ram[8192]`; `board.c`: `read_word`/`write_word`). El acceso directo de NeoGeoRecomp usa el índice `a & 0xffff`: asignar `board.ram` directamente a la página `0x18` no representa correctamente ese desplazamiento ni los huecos de la página. Hace falta mantener callbacks o adaptar la comprobación del rango/subpágina. Tampoco se puede convertir la página `0x1b` en memoria plana: contiene el disparo de DMA de sprites en `0x1b4000` y la ventana DECO104 en `0x1bc000–0x1bffff`.

El `slot()` del dispatcher sólo admite las regiones de código Neo Geo `0x000000`, `0x200000` y `0xc00000`; la RAM CN queda fuera y seguiría por el intérprete. Es una limitación si se quisiera traducir ejecución desde RAM; esta revisión no demuestra que Caveman Ninja necesite hacerlo.

## 3. El orden de las lecturas importa para DECO104

`bus.h`, líneas 40–41, implementa `ng_r32` así:

```c
return ((uint32_t)ng_r16(a) << 16) | ng_r16(a + 2);
```

El operador `|` de C **no garantiza el orden de evaluación de esas llamadas**. No se ha comprobado que el compilador SH-2 concreto las invierta; el problema demostrado es que el contrato de orden no está expresado en la fuente. El `read_long` actual de CN guarda primero `read_word(a)` en una variable y después lee `a+2`, lo que sí secuencia ambas transacciones.

Esto es material para `protection_read` en `board.c`: una lectura consume/invalida el latch, algunas fuentes cambian `protection_bank`, y otras leen el estado de VBlank. No se deben fusionar lecturas ni tratarlas como RAM sin efectos. El emisor también produce lecturas `MOVEP` unidas por `|` (`emit.c`, líneas 354–366); su relevancia concreta requeriría demostrar que el ROM usa esa instrucción sobre un dispositivo.

Además, `ng_r16`/`ng_w16` fuerzan `a &= 0xfffffe` antes del callback. Por ello un adaptador situado únicamente en el callback ya no puede detectar la dirección impar original para reproducir address errors. Es una diferencia semántica verificable frente al núcleo actual, no un fallo demostrado en una escena del juego.

## 4. Los bloques no garantizan ceder en cada frontera temporal de CN

[`emit.c`](https://github.com/sp00nznet/neogeorecomp/blob/af96b2b4b39b42b392b17bcaa6a74a5f27088202/tools/m68krecomp/emit.c), líneas 93–99, emite una prueba de `ng_cycles >= ng_next_event` para saltos hacia atrás dentro de una rutina. Las salidas de rutina, llamadas, retornos y algunos cambios de estado regresan al dispatcher. La apertura de cada instrucción (`NG_INSN`, línea 142) incrementa contadores, pero no contiene una prueba del evento.

Una secuencia larga de flujo hacia delante puede, por tanto, ejecutar instrucciones y accesos al bus después del presupuesto antes de volver al scheduler. No se ha medido un bloque concreto del ROM con ese comportamiento. El riesgo es que el esquema no impone el contrato temporal de la placa CN: **752 ciclos por línea**, HBlank calculado a partir del ciclo **512**, y cambio de VBlank/IRQ al comenzar la línea **248** (`board.h`, `board_begin_scanline`, lectura de estado IRQ en `board.c`). Los bloques deberán tener puntos de retorno y PC reanudables suficientes para conservar esos eventos y la deuda de ciclos entre tramos.

El IRQ nativo se consulta en el bucle exterior de `exec_run` (`exec.c`, líneas 335–344), por lo que también depende de cuándo termina el bloque. Una prueba de equivalencia de instrucciones sin scheduler e interrupciones no resuelve este riesgo.

## 5. El ABI requiere integrar CPU, bus e interrupciones juntos

[`cpu.h`](https://github.com/sp00nznet/neogeorecomp/blob/af96b2b4b39b42b392b17bcaa6a74a5f27088202/include/neogeorecomp/cpu.h), líneas 25–44, define el estado global `ng_cpu`, flags separados y relojes globales de 64 bits. `src/exec.c` transfiere estado hacia/desde la API de Musashi. El proyecto CN actual usa `M68kCpu *`, callbacks propios y su contador de ciclos para calcular HBlank. Sustituir sólo las llamadas de lectura/escritura dejaría ese reloj asociado al núcleo anterior.

La integración debe conservar la prioridad **IRQ5 > IRQ4 > IRQ3**, el acknowledge por autovector y el hecho de que aceptar la IRQ no limpia el latch de la controladora; lo limpian sus registros (`update_irq`, `interrupt_ack`, accesos a `0x190000` en `board.c`). También debe conservar el tratamiento independiente del byte alto no conectado de esos registros. `take_irq()` de NeoGeoRecomp usa autovectores y no limpia por sí mismo el estado de la placa: esa parte permite una adaptación, pero no constituye integración ya existente con CN.

`NG_INSN` actual incrementa tanto `ng_cycles` como `ng_icount` —ambos de 64 bits— por cada instrucción traducida, y varios helpers de ALU emplean enteros de 64 bits. Es un coste que se debe evaluar en SH-2; esta revisión no demuestra qué llamadas auxiliares conserva el compilador ni cuánto tardan. El ahorro de dispatch AOT no permite deducir por sí solo el rendimiento final.

Por último, [`recomp.h`](https://github.com/sp00nznet/neogeorecomp/blob/af96b2b4b39b42b392b17bcaa6a74a5f27088202/include/neogeorecomp/recomp.h) expone `ng_recomp_main(..., const ng_game_t *game)` e incluye `neogeo.h`. La entrada del generador también está ligada a la descripción de juegos Neo Geo; usar el emisor 68000 requiere adaptar esa entrada al ROM y mapa de CN.

## Alcance de la corrección del informe anterior

En `m68k_sh_cores.md` se corrigió el origen del resultado de **2.214593 actualizaciones/s**: procede de la medición R01 en Mednafen, ventana 604–1200 de `evidence/release/performance_windows.json`. Se eliminaron los ratios contra 30/60. No es una medida de Saturn física ni de NeoGeoRecomp, y esta revisión no estima su mejora.
