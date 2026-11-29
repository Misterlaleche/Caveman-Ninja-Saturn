# Estado técnico · Caveman Ninja Saturn R05

**29 de noviembre de 2026.** La imagen jugable World ver. 4 ocupa **23.106.048 bytes** (23,11 MB decimales o 22,04 MiB). Frente a los 72.665.040 bytes del BIN jugable de R04, el ahorro es de **49.558.992 bytes, un 68,20 %**. Ambos tamaños corresponden al BIN extraído.

## Imagen y rendimiento

La comparación de CPU utiliza el mismo banco gráfico seleccionado, con audio y carga gráfica por demanda desactivados. El ensayo integrado incorpora los gráficos completos, el lector de CD, la música y los efectos. Se comparan 600 actualizaciones de juego, entre los ticks 600 y 1.200 de la misma secuencia de entradas. El tiempo lo da el reloj de la Saturn emulada.

| Medición | Lógica, ms/actualización | Vídeo, ms/actualización | Actualizaciones/s emulado |
|---|---:|---:|---:|
| R04, CPU aislada | 361,738333 | 17,856667 | 2,627442 |
| R05, CPU aislada | **327,850000** | 18,778333 | **2,876580** |
| R04, integrada | 377,033333 | 44,881667 | 2,344336 |
| R05, integrada | **338,430000** | **44,371667** | **2,599608** |

R05 reduce un **9,37 %** el tiempo de lógica aislada. Con gráficos completos, música y efectos, reduce la lógica un **10,24 %** y aumenta la cadencia un **10,89 %**, de 2,344336 a 2,599608 actualizaciones/s. Las trece comprobaciones de la ejecución integrada y sus cuatro condiciones de comparación pasaron; los contadores de pérdidas de audio, lecturas fallidas y recursos ausentes quedaron a cero. El control de audio `9D` sigue registrado como no implementado. Los estados de comparación son `f04ead09` en el tick 600 y `5f56553d` en el 1.200. La cadencia indica cuántas veces se actualiza el juego por segundo emulado. La salida de vídeo puede presentar varias veces el mismo estado. Sigue pendiente verificar la velocidad y el CD en hardware físico.

**Arranque normal de la imagen final.** La imagen entregada arrancó en frío con controles ordinarios, sin cargar estados ni escribir RAM desde el emulador, y llegó al tick **1.201**. Terminó con código cero y pasó las **13 comprobaciones** de vídeo, recursos, CD y audio. Registró 3 arranques musicales y 122 efectos, con cero muestras desconocidas, errores de carga, lotes duplicados o pérdidas de flujo. La ROM original y las secciones inmutables del ejecutable coinciden con la RAM capturada. [Aceptación e identidades](evidence/r05/integration/release_acceptance.json)

| Archivo jugable | Bytes | SHA-256 |
|---|---:|---|
| `CNINJA_R05.bin` | 23.106.048 | `93a80ad6eeb5ace18b2e95396f91789e4adf00b9ecb159278b379d740cce0a7c` |
| `CNINJA_R05.cue` | 73 | `ca57c1cc6ec987a0c466c14b5463fbb7d04073df36073a4dcce720d4949026a5` |

## Qué se ha ejecutado

| Prueba | Resultado comprobado |
|---|---|
| Partida desde el arranque con entradas de dos mandos y monedas, en el ordenador | El programa original seleccionó `0x04`, ronda 2, en el tick completado **9.149** y usó su cargador ordinario. R04 y R05 coincidieron en los **11.000 estados** del recorrido. En el tick 9.750 los dos jugadores están en la cascada. |
| Imagen de esa ronda en Saturn emulada | Se congeló la placa del tick **9.750** y se ejecutó el renderer Saturn. El recorte activo de Mednafen coincidió con la referencia RGB555 de la misma placa en **76.800/76.800 píxeles** y **61.440/61.440** en el centro arcade de 256 × 240. |
| Escena posterior `0x38`, en Saturn emulada | Un diagnóstico sin audio realizó **dos escrituras** de selector/ronda en el tick 505 antes del cargador original. Alcanzó el tick **1.211**, ejercitó **45.970 iteraciones nativas de copia**, con estados `0854c7ca` y `b5f21832` en los ticks 600 y 1.200. Cero recursos gráficos ausentes, modos pendientes, vistas obsoletas o comandos de vídeo descartados en esa ruta. |

El primer recorrido acredita el paso de ronda con controles ordinarios. La prueba congelada mide el dibujo de un estado y la de `0x38` mide la ejecución de un punto de partida preparado. La campaña completa y la llegada por controles ordinarios a `0x38` siguen sin verificar. [Entradas, traza y estados del recorrido](evidence/r05/phases/campaign.md) · [Comparación de píxeles](evidence/r05/phases/round2_fixture/comparison/comparison.json)

El llenado de mapas y tablas de scroll en `0x0446` y la copia de franjas de mapa en `0x044e` comprueban las instrucciones originales y los rangos de memoria antes de usar la ruta SH-2. Conservan la última iteración en el intérprete. **2.048 casos diferenciales** comprueban límites, ciclos, interrupciones y observadores. Un conjunto adicional de 12.600 ticks coincide con el intérprete R04 en tres recorridos. El orden de objetos conserva la comparación original. [Rutinas y comprobaciones](evidence/r05/phases/implementation.md) · [Comparación con R04](evidence/r05/phases/stage_oracle_final.json)

## Audio y límites

Las **12 capturas musicales completas** conservan la frecuencia y la duración de R04. La compresión IMA introduce pérdida y añade entre cero y dos muestras de relleno al final de cada pista. Los 20 PCM de efectos conservan sus hashes y ocupan **416.768 bytes alineados** en la RAM sonora. Tras el anillo y el driver quedan **5.088 bytes** libres. El búfer musical de **262.144 bytes** reside en la RAM principal.

La prueba sonora dedicada comprobó el inicio de las doce pistas, el cruce del búfer y la repetición de `0F`, el final de las dos músicas de una sola reproducción (`0A` y `0B`) y el despacho de los veinte efectos. Quedan **60 efectos originales sin muestra en el catálogo**. El tramo de la segunda ronda solicitó nueve de ellos: `17`, `21`, `22`, `27`, `2A`, `2E`, `37`, `3F` y `46` (hexadecimal). También persisten controles parciales y bucles que repiten la introducción capturada. [Catálogo](data/audio/manifest.json) · [Audio solicitado durante la partida](evidence/r05/phases/campaign_audio.json) · [Validación sonora dedicada](evidence/r05/audio/diagnostic_waveform.json)

El renderer usa el estado de la placa al terminar cada actualización. Siguen abiertos los cambios de registros dentro del cuadro, fondos de 8 × 8, HUD de 16 × 16 y ciertas combinaciones de scroll y espejo. El lateral extendido de 32 píxeles puede quedar vacío si el juego no ha preparado datos fuera de su ventana original.

## Reproducción e informes

El [README](README.md) contiene los controles y el comando para reconstruir el disco desde los recursos preparados. La suite del árbol de desarrollo se ejecutó con `make test test-fast test-native test-r04 test-r05`: **94 pruebas Python** y todas las suites C pasaron. La revisión independiente no dejó defectos de producción pendientes. [Registro de pruebas](evidence/r05/integration/all_tests.log) · [Revisión](evidence/r05/review.md). Algunas verificaciones históricas requieren el árbol R04, maestros o capturas adicionales. En el ZIP Fuentes, `evidence/r05/` agrupa los recibos y mediciones de la imagen normal (`retail/`), la CPU aislada (`cpu_isolated/`), el ensayo integrado (`integrated/`) y la escena preparada (`scene38/`). Los hashes identifican la imagen usada en cada prueba.
