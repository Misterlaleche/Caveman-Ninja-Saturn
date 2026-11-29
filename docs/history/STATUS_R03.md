# Estado de Caveman Ninja Saturn R03

**28 de noviembre de 2026. Prototipo técnico a 320 × 240 NTSC, todavía demasiado lento para jugar con normalidad. Música y efectos sin implementar.**

R03 sustituye por operaciones nativas tres bucles frecuentes del programa 68000, identificados con profiling y análisis real en Ghidra. La imagen mantiene la ejecución del resto del programa mediante Rocket68. El núcleo genérico no se ha modificado en esta revisión. Las pruebas conservan los estados de juego y demuestran una mejora medida del coste de lógica; no demuestran una conversión completa del juego a SH-2.

## Resultado de la imagen normal

La imagen `CNINJA_R03.bin` se arrancó en frío con Mednafen 1.32.1, cachés completas de CPU y sin cartucho de RAM. Se usaron eventos normales de teclado para los controles, sin cargar estados ni escribir memoria emulada. No se ha probado en una Saturn física.

| Comprobación | Resultado |
|---|---:|
| Actualizaciones completas de placa | 1.210 |
| Resolución activa medida en VDP2 | 320 × 240, progresiva |
| Error de carga | 0 |
| Consultas a recursos ausentes | 0 |
| Comandos de dibujo descartados | 0 |
| Vistas desincronizadas detectadas | 0 |
| Flags acumulados de modos pendientes en este recorrido | 0 |
| Salida del proceso de prueba | 0 |
| Criterio estricto de aceptación | Pasa |

El contador de presentación registra 1.210 imágenes presentadas, último tick presentado 1.209 y tick de placa 1.210. El pipeline puede tener una imagen preparada pendiente de mostrar. No se confunden callbacks, cuadros de salida y actualizaciones completas del juego.

Fuentes: `evidence/r03/retail_native/report.json`, `observations.json`, `plan.json`, el estado retenido `checkpoints/086.mc0` y el ELF exacto en `build/r03_final`. Las rutas absolutas de los informes identifican el entorno original de verificación. La selección de archivos entregados se describe en `PACKAGE_MANIFEST.json`.

## Rendimiento A/B: mismas entradas y mismos extremos

La referencia es R01 recompilada con el mismo banco gráfico usado por R03. Ambas compilaciones diagnósticas reciben las entradas deterministas `play-v1` y registran contadores tras las actualizaciones completas 600 y 1.200. Se comparan 600 pasos, con los mismos estados en ambos extremos.

| Métrica en la ventana 600–1.200 | Referencia R01 | R03 nativa |
|---|---:|---:|
| Tiempo total de lógica | 275.318 ms | 242.389 ms |
| Media de lógica por actualización | 458,863 ms | 403,982 ms |
| Media de preparación de vídeo | 19,360 ms | 19,442 ms |
| Tiempo emulado transcurrido | 287.516 ms | 254.650 ms |
| Actualizaciones por segundo emulado | 2,086840 | 2,356175 |

**El coste de lógica disminuye un 11,960 % y la cadencia aumenta un 12,906 %.** Las medias proceden de diferencias entre contadores acumulados. El checksum del tick 600 añade 21 ms a la ventana de reloj en ambas variantes y está fuera de los temporizadores de lógica y vídeo. Los informes mantienen ese coste, sin restarlo artificialmente.

Los digests de estado son `f04ead09` en tick 600 y `5f56553d` en tick 1.200 para las dos variantes, coincidentes con la referencia host. Los dos informes A/B pasan todos sus criterios, incluida la aceptación estricta de vídeo. Fuente: `evidence/r03/performance_comparison.json` y `evidence/r03/ab_{baseline,native}/benchmark_report.json`.

La instrumentación de entradas sólo existe en las compilaciones diagnósticas aisladas. La imagen normal conserva la lectura de los mandos y tiene su propia prueba de arranque. Su recorrido completo da 2,845987 actualizaciones por segundo emulado; incluye otras escenas y entradas y **no se usa para calcular el porcentaje A/B**. El avance rápido de Mednafen reduce la espera del ordenador, no el coste del Saturn emulado.

El objetivo lógico sigue siendo aproximadamente 58,238857 actualizaciones por segundo, con un presupuesto de 17,170667 ms. A unos 404 ms por actualización, la lógica continúa siendo el bloqueo principal. La preparación de vídeo, alrededor de 19,4 ms, también requiere optimización. No se atribuye a estas medidas exactitud de rendimiento en hardware físico.

## Tres bucles nativos verificados

| Dirección del bucle | Operación conservada | Iteraciones agrupadas en replay de 1.200 ticks |
|---|---|---:|
| `0x000484` | Limpia la cola de entradas de sprites, con paso de 8 bytes | 170.615 |
| `0x011E14` | Escribe un longword en campos separados por 128 bytes | 47.970 |
| `0x025D24` | Una pasada estable de comparación e intercambio de objetos adyacentes | 21.022 |

Las firmas de instrucciones se verifican antes de activar cada bloque. Las guardas cubren límites y alineación de punteros, contadores, callbacks, observadores, modelo de CPU, trace e interrupciones. Se mantienen los ciclos guest y la deuda al cambiar de línea. Siempre queda una iteración completa para el intérprete, que reconstruye el estado preciso de su última instrucción. Si una guarda deja de cumplirse, la ejecución continúa por el camino original.

La pasada de objetos conserva el orden original entre claves iguales y no se sustituye por una ordenación completa. Las escrituras parciales de registros, flags y accesos de memoria se contrastan contra el intérprete. La opción de compilación `--native-blocks` activa las tres fusiones; `--fast-polls` sigue controlando por separado los dos bucles de espera anteriores.

## Verificación ejecutada

- `make test test-fast test-native`: 30 pruebas Python, prueba C de cadencia y 107 comprobaciones de placa, sin fallos.
- 1.877.223 comprobaciones de las fusiones de espera anteriores, sin fallos.
- 224.450 comprobaciones de limpieza de sprites y campos, y 363.691 de la pasada de objetos, sin fallos. Cubren presupuestos de 0 a 752 ciclos, los 32 CCR, deuda, límites, guardas y fallback. La pasada incluye excepción real por dirección impar y consumo del latch de protección después de una iteración agrupada.
- Replay completo desde reset, con tres variantes: intérprete base, polls y polls más los tres bloques nativos. **23 archivos idénticos** en 1.200 actualizaciones: eventos, uso de recursos y 21 snapshots. Se ejercitan las tres fusiones. Fuentes: `evidence/r03/tests.log` y `host_compare/comparison.json`.
- Compilación SH-2, ELF con entrada válida, RAW idéntico a segmentos inicializados del ELF y lectura de vuelta de los archivos del BIN, comparados con sus entradas. El SDK efectivo coincide con el ZIP Jo Engine 2026.3 suministrado. Fuente: `build/r03_final/build_receipt.json`.
- Revisión independiente de las tres fusiones. No encontró un defecto concreto en su implementación. Detectó dos problemas de herramientas: nombres R01 fijos al medir R03 y posibilidad de incluir pseudocódigo antiguo en una nueva exportación Ghidra. Ambos fueron reproducidos y corregidos. Fuentes: `evidence/r03/review.md` y `review_fixes/verification.json`.

La equivalencia comprueba las rutas y estados ejercitados; no demuestra toda la ISA del 68000 ni todas las partidas posibles.

## Ghidra y procedencia del análisis

Se ejecutaron importación, desensamblado y decompilador nativo de Ghidra 12.2 PUBLIC en este entorno Linux, con Temurin JDK 25.0.5.1+2. Las pruebas sintéticas de 68000 y SH-2 terminaron correctamente. El análisis real de la ROM terminó con código 0 en 17,69 segundos y conservó intactos los 786.432 bytes de entrada.

El análisis infirió **566 funciones y 21.522 instrucciones**. Diez de las once funciones seleccionadas produjeron pseudocódigo. `0x225BA` no pudo decompilarse y las salidas de reset e IRQ5 contienen advertencias conservadas. El proyecto sólo mapea ROM; tipos, nombres y convenciones de llamada son inferencias. El assembly y la comparación de ejecución sustentan las fusiones; el pseudocódigo no es el fuente original recuperado.

El proyecto `.gpr` y su directorio `.rep`, scripts, assembly, pseudocódigo, referencias, logs y manifest están en `evidence/r03/ghidra`. El script de reproducción exige una salida nueva para no mezclar resultados anteriores.

## Cobertura y memoria

| Recurso residente | R03 |
|---|---:|
| Chars de 8 × 8 | 4.096 |
| Tiles1 de 16 × 16 | 461 |
| Tiles2 de 16 × 16 | 444 |
| Tiles de sprites residentes | 2.429 |
| Banco en RAM principal | 572.832 bytes |
| Texturas VDP1 | 441.984 bytes |
| Margen en región de texturas VDP1 | 8.576 bytes |
| Patrones VDP2 | 115.968 bytes |

La ampliación conserva los 7.398 recursos previos y sus píxeles exactamente, y añade 29 tiles de sprites y 3 de fondo observados en el recorrido determinista hasta tick 1.230. Fuentes: `assets_report.json`, `assets_preservation.json` y `coverage_1230/usage.json` en `evidence/r03`. No cubre todos los recursos del juego completo.

La revisión del estado nativo final verificó byte a byte el programa de 786.432 bytes y el banco cargado de 572.832 bytes. También contrastó las secciones inmutables `JO_START`, `.text` y `.rodata` con el ELF exacto. El banco termina en `0x060EDB80`, dejando 57.472 bytes hasta la reserva de pila en `0x060FBC00`. Los contadores nativos del estado final confirman 150.757, 40.121 y 18.683 iteraciones agrupadas de los tres bucles, respectivamente. Fuente: `evidence/r03/retail_identity.json`.

El área dibujable se amplía a 320 píxeles manteniendo las coordenadas arcade de 256 y desplazándolas 32 píxeles. Se muestran los mapas existentes a ambos lados sin cambiar cámara ni colisiones. Las escenas que sólo preparan la ventana original pueden dejar zonas laterales negras. Las capturas brutas del emulador pueden contener borde de overscan; la resolución activa se lee de los registros VDP2.

## Límites abiertos

1. **Velocidad:** el port sigue lejos de una partida a velocidad normal. El resto de lógica 68000 aún consume demasiado y el renderer también supera el presupuesto objetivo.
2. **Sonido:** se conservan los datos y se registran comandos originales; todavía no se reproducen música ni efectos.
3. **Cobertura:** cero pérdidas se refiere al recorrido aceptado. No se ha completado el juego ni validado exhaustivamente una partida a dos jugadores. El banco residente necesita otra estrategia para cubrir todas las rutas.
4. **Vídeo:** siguen pendientes BG8×8, HUD16×16, column scroll variable, tres planos con rowscroll variable simultáneo, rowscroll variable de HUD y flip global con row/column scroll simultáneos. Se notifican cuando aparecen.
5. **Raster:** no se conserva un historial de escrituras por línea. Cero flags no demuestra todos los efectos de scroll, bancos o paleta a mitad de cuadro.
6. **Referencia:** las capturas visuales no son una comparación independiente completa contra MAME. F5 puede observar Board en curso y no está sincronizado exactamente con F9. Los puntos de comparación A/B usan registros explícitos al terminar ticks completos.
7. **Hardware físico:** pendiente. Tampoco se ha validado toda la ISA contra la placa arcade.

## Identidad de la entrega

| Archivo | SHA-256 |
|---|---|
| `CNINJA_R03.bin` | `2390c3ef27f1682c308d6b0fc0128fd96c70f15ee271b181cddbe5540208d398` |
| `CNINJA_R03.raw` | `17ff9591d7a6b208bc23191e7ca41d71ac79961d01c52bfef99ba4f56c5bdf55` |
| `CNINJA_R03.elf` | `ba48fd32ee099ce532e7ff0893ba5de1ec22c98827423ab92904973b8986ea4e` |
| `ASSET.BIN` | `21d6d90c201effb1c172bd1c871c6dbbc3619b399d0da5c275684fcdc8cf411c` |
| `maincpu.bin` | `b5653f72c96fab80e44f6b2c12eb93bed63b9a1386c32a4f7d732fbbaac578a1` |

Estos hashes corresponden a la imagen normal final y al banco usado por los dos A/B aceptados. Las compilaciones diagnósticas tienen sus propios ELF y recibos, identificados aparte. La guía de reconstrucción y los controles están en `README.md`.
