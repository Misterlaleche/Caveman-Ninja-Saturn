# Caveman Ninja para Sega Saturn — R03

Prototipo técnico de **Caveman Ninja, World ver. 4**, con salida Saturn
**320 × 240, NTSC**, creado a partir del `cninja.zip` y Jo Engine 2026.3 aportados.
Ejecuta el programa original de 68000 y presenta sus fondos, sprites y HUD con
VDP2 y VDP1. R03 incorpora tres bucles nativos derivados del análisis real del
programa con Ghidra. **Todavía no alcanza la velocidad arcade y no reproduce
sonido.** El estado de la imagen entregada está en `STATUS.md` y `evidence/r03`.

## Resultado de R03

La comparación A/B usa las mismas entradas `play-v1`, el mismo banco gráfico y
los puntos exactos de 600 y 1.200 actualizaciones completas del juego. En los
600 pasos intermedios, el coste medio de lógica baja de **458,863 a 403,982 ms**
por actualización (**−11,960 %**). La cadencia sube de **2,086840 a 2,356175**
actualizaciones por segundo del Saturn emulado (**+12,906 %**). Los estados de
juego coinciden con la referencia en ambos extremos. Son medias de contadores
acumulados, no medianas ni velocidades del ordenador anfitrión.

La imagen normal arrancó desde disco con controles sin instrumentar y pasó una
prueba de **1.210 actualizaciones**, a **320 × 240 progresivos**, sin recursos
ausentes, comandos descartados ni vistas desincronizadas detectadas en esa ruta.
La prueba de arranque y la comparación de rendimiento usan recorridos distintos;
sus cadencias no se mezclan. No hay medición en una Saturn física.

Los cambios principales son:

- Limpieza de entradas de sprites en `0x000484`.
- Limpieza de campos separados por 128 bytes en `0x011E14`.
- Una pasada de comparación e intercambio entre objetos adyacentes en
  `0x025D24`; conserva el orden estable y la semántica de una sola pasada.
- 29 tiles de sprites y 3 de fondo añadidos al banco, conservando exactamente
  los 7.398 recursos que ya tenía R01.
- Proyecto Ghidra, scripts reproducibles y pruebas diferenciales incluidos.

El intérprete genérico Rocket68 permanece sin cambios en R03. Las tres fusiones
son específicas de la placa y de las firmas de instrucciones verificadas.

## Arranque y controles

Abre `CNINJA_R03.cue` junto a su `CNINJA_R03.bin` con un emulador de Saturn
compatible. La imagen se ha probado con Mednafen 1.32.1; el informe identifica
la BIOS y las opciones utilizadas. No se ha probado en una Saturn física.
La configuración de esta entrega no utiliza cartucho de RAM.

| Mando Saturn | Acción arcade |
|---|---|
| Cruceta | Movimiento |
| A | Ataque |
| B | Salto |
| C | Introducir moneda |
| Start | Iniciar partida |

La asignación está implementada para los dos puertos. El recorrido automatizado
de aceptación usa el primer jugador; no demuestra una partida completa a dos.
La carga y ejecución lenta del prototipo pueden hacer que una pulsación breve no llegue
a la siguiente actualización del juego.

## Imagen de 320 × 240

La placa arcade tiene una ventana visible de 256 × 240. Esta versión conserva
los píxeles y las transformaciones de sprites originales, desplaza esa ventana
32 píxeles y permite dibujar los mapas existentes a ambos lados. No cambia los
límites de cámara, las colisiones ni la lógica del programa original. Algunas
escenas sólo preparan contenido para su ventana original y pueden dejar zonas
laterales negras. La composición ampliada no equivale al encuadre arcade.

El modo de vídeo se comprueba en los registros del Saturn emulado, además de las
opciones de compilación. Los PNG brutos de Mednafen pueden incluir su borde de
overscan: su tamaño de archivo no es una medición de la resolución activa del
programa.

## Qué contiene la implementación

- `src/board.c`: mapa de memoria propio de CNinja, protección DECO104, IRQ por
  línea, DMA de sprites, paleta, entradas y registro de comandos de sonido.
- `src/core`: intérprete 68000 Rocket68, con su licencia MIT. Se han retirado los
  atajos específicos del anterior proyecto Edward Randy.
- `src/video.c`: tres fondos VDP2, sprites y HUD VDP1, prioridad dividida de PF2
  y presentación sincronizada con los tags de imagen de Jo Engine.
- `src/assets.c`: banco residente validado, consulta de IDs originales y registro
  explícito de los recursos que faltan.
- `src/cadence.h`: objetivo racional de 375000/6439 actualizaciones por segundo
  (aproximadamente 58,238857). Bajo sobrecarga el juego se ralentiza; el contador
  de oportunidades perdidas no se utiliza para saltarse estados de la partida.

El programa de 768 KiB reside en la RAM baja de Saturn. El banco gráfico ocupa
RAM alta y sus texturas se transfieren a las VRAM. El banco de R03 cubre los
recorridos medidos; no contiene todos los sprites y mapas del juego completo.
`evidence/video/renderer_notes.md` describe presupuestos y modos pendientes.

El adaptador recibe registros y memoria al terminar cada actualización; todavía
no conserva un historial de escrituras durante las líneas del cuadro. Por ello,
los efectos que dependan de cambiar scroll, bancos o paleta a mitad de imagen
requieren trabajo adicional. Un contador de modos no soportados igual a cero
no verifica por sí solo esos efectos raster.

## Reconstruir en Linux

Requisitos: Python 3.11 o posterior, compilador C del sistema, `make`, Pillow
para las capturas de referencia, `genisoimage` o `mkisofs`, y el SDK Jo Engine
2026.3 proporcionado. La compilación de Saturn usa el GCC SH-2 8.2.0 del SDK.
El script extrae sólo los componentes que necesita; no modifica otro proyecto
ni una instalación compartida del SDK.

Desde este directorio:

```sh
python3 tools/import_rom.py /ruta/cninja.zip
make test test-fast test-native

python3 tools/pack_assets.py \
  --decoded data/decoded \
  --usage evidence/video/release_usage.json \
  --usage evidence/r03/coverage_1230/usage.json \
  --all-chars \
  --out data/ASSET.BIN \
  --report evidence/r03/assets_rebuilt.json

python3 tools/build_saturn.py \
  --sdk-zip /ruta/joengine-2026.3.zip \
  --assets data/ASSET.BIN \
  --output build/saturn \
  --fast-polls --native-blocks --revision R03 --disc
```

Si el compilador ya está extraído, `--compiler /ruta/Compiler/LINUX` lo reutiliza
sin escribir en él. `--iso-tool /ruta/genisoimage` permite indicar el generador
de ISO explícitamente. La suma SHA-256 del SDK se verifica antes de extraerlo;
una actualización diferente necesita una revisión de compatibilidad.

Los resultados son BIN/CUE, ELF, mapa de enlace y `build_receipt.json`. Los
verificadores rechazan un ELF vacío, un arranque fuera de su segmento ejecutable,
una invasión del espacio reservado para la pila y archivos del disco que no
coincidan con sus entradas.

## Pruebas y medición

`make test` comprueba importación, decodificación, banco de recursos, placa y
cadencia. `make test-fast` añade las comparaciones de los bucles agrupados contra
el intérprete. La opción `--fast-polls` no modifica la ROM: agrupa iteraciones
interiores sólo bajo firmas y condiciones verificadas, conservando contador y
ciclos; las últimas instrucciones siguen pasando por el intérprete.

Para generar una nueva referencia host:

```sh
make host
build/host/cninja data/regions/maincpu.bin 1200 evidence/my_host_run play
python3 tools/reference_video.py --data data --out evidence/my_reference \
  evidence/my_host_run/snapshots/frame_001200.json
```

El tiempo que tarda ese proceso en el PC **no mide rendimiento de Saturn**.
`tools/run_mednafen.py` arranca el disco desde cero y envía teclas normales para
moneda, inicio y juego. F5 y F9 generan estados y capturas nativos; el analizador
lee los contadores del programa sin escribir en memoria emulada ni cargar
estados. La velocidad del juego se calcula como ticks transcurridos divididos
por milisegundos del reloj del Saturn emulado. El modo de avance rápido sólo
reduce el tiempo de espera en el ordenador.

## Bucles nativos y comparación reproducible

`make test-native` compara el estado completo del núcleo, de la placa y de la
protección frente al intérprete para las tres fusiones. Incluye todos los
presupuestos de 0 a 752 ciclos, flags, límites de punteros, deuda de ciclos,
IRQ, observadores y entradas parciales. Las fusiones sólo agrupan iteraciones
interiores y dejan una iteración completa al intérprete. Con una firma o guarda
incompatible se vuelve al camino original. `--native-blocks` activa esta opción;
el comportamiento predeterminado del código sigue siendo sin estas fusiones.

Para repetir los 1.200 pasos con las tres variantes (base, polls y nativa):

```sh
python3 tools/compare_native_blocks.py --output evidence/new_host_compare
```

La comparación de rendimiento en Saturn usa una compilación diagnóstica
separada, documentada en `tools/benchmark/README.md`. Introduce las entradas de
`play-v1` antes de cada paso y registra contadores en ticks completos 600 y 1200.
La imagen BIN/CUE normal conserva la lectura habitual de mandos. Los resultados
aceptados están en `evidence/r03/ab_baseline/benchmark_report.json`,
`evidence/r03/ab_native/benchmark_report.json` y
`evidence/r03/performance_comparison.json`.

## Ghidra ejecutado en este entorno

Ghidra 12.2 PUBLIC analizó la ROM real de 786.432 bytes, sin modificarla. El
análisis infirió **566 funciones y 21.522 instrucciones**. Se exportaron assembly,
referencias y pseudocódigo de 10 de las 11 funciones seleccionadas. La función
`0x225BA` no pudo decompilarse; los avisos de reset e IRQ5 también se conservan.
Los nombres, tipos y convenciones de llamada inferidos necesitan revisión.
El proyecto sólo mapea la ROM; no equivale a recuperar todo el fuente original.

El proyecto guardado está en `evidence/r03/ghidra/projects/cninja_world4.gpr`.
Mantén junto a él la carpeta `cninja_world4.rep`. Los resultados legibles y las
limitaciones están en `evidence/r03/ghidra/README.md`. Para repetir el análisis,
usa un directorio de salida nuevo, Ghidra 12.2 y JDK 25:

```sh
python3 tools/ghidra/run_analysis.py \
  --ghidra-dir /ruta/ghidra_12.2_PUBLIC \
  --jdk-dir /ruta/jdk-25.0.5.1+2 \
  --output evidence/new_ghidra_analysis
```

El script rechaza reutilizar una carpeta existente para evitar confundir una
exportación antigua con el resultado de una decompilación nueva fallida. La
entrega incluye scripts y proyecto, pero no los runtimes de Ghidra, Java, SDK o
Mednafen ni la BIOS de Saturn. Los informes originales conservan las rutas del
entorno de verificación; `PACKAGE_MANIFEST.json` enumera los archivos incluidos.
La documentación histórica de R01 se conserva en `docs/history`.

## Referencias y procedencia

- Placa y protección: MAME 0.276, `src/mame/dataeast/cninja.cpp`, `deco104.cpp`,
  `deco146.cpp` y `deco_irq.cpp`.
  Fuente: <https://github.com/mamedev/mame/tree/mame0276>.
- Importación de ROM y reconstrucción visual: MAME, revisión
  `f21838404062226f0e62477da6a1c74e8f58a4ee`, especialmente `cninja.cpp`,
  `cninja_v.cpp`, `deco16ic.cpp`, `src/mame/shared/decospr.cpp` y `emu/drawgfx.cpp`.
  Fuente: <https://github.com/mamedev/mame/tree/f21838404062226f0e62477da6a1c74e8f58a4ee>.
- Manual VDP2 de Sega, formatos, scroll y prioridades:
  <https://docs.exodusemulator.com/Archives/SSDDV25/segahtml/hard/vdp2/hon/p04_61.htm>.
- Jo Engine 2026.3: archivo suministrado, SHA-256
  `341209b0216f2e2247f26946a192cfe295d69a38df99c6639c86ee524eed5383`.
- `cninja.zip`: SHA-256
  `cf1a2fcab1351351f0d1813800f6759f0282d6514905c607b2c4fc7340e6c5e5`.
  El importador verifica además los tamaños, CRC32 y SHA-1 de sus 25 miembros.

Las licencias y atribuciones de los componentes se conservan en
`THIRD_PARTY.md`, `src/core/LICENSE` y `src/deco104_table.inc`. El programa,
los gráficos y el sonido originales corresponden a Data East.
