# Caveman Ninja para Sega Saturn — R14

Port en desarrollo de **Caveman Ninja / Joe & Mac, World ver. 4**, a **320 × 240 NTSC**, con Jo Engine **2026.3**. R14 acelera el bucle de espera del título y dos rutas de sprites, conservando la recuperación y el diagnóstico de arranque de R13A.

## R14: lentitud desde el título

El usuario comunica aproximadamente un fotograma por segundo, ya desde el título. En el recorrido fijo de Saturn emulada, R13A completa el tramo 300–360 a **1,63 actualizaciones/s**. Un bucle contado de consulta de entradas concentra el **96,77 %** de las instrucciones interpretadas de ese tramo. R14 lo ejecuta mediante una rutina nativa con los mismos registros, memoria, ciclos e interrupciones. También completa la limpieza de sprites y sus llamadas y operaciones de pila originales.

| Tramo fijo, con gráficos, música y efectos | R13A | R14 |
|---|---:|---:|
| Título/crédito, ticks 300–360 | 1,63 actualizaciones/s | **17,54 actualizaciones/s** |
| Transición, ticks 360–600 | 5,33 actualizaciones/s | **5,59 actualizaciones/s** |
| Partida, ticks 600–1200 | 6,16 actualizaciones/s | **6,61 actualizaciones/s** |

Son medidas con el reloj de **Saturn emulada en Mednafen 1.32.1**, en compilaciones con la misma instrumentación, cachés completas, sin cartucho y con el audio activado. **La partida sigue demasiado lenta para jugar con normalidad; no se ha probado R14 en la consola física.** El aumento de unas 10,79 veces corresponde al tramo del título, no a toda la partida.

**[Guía de R14: diagnóstico, cambios, medición y construcción](docs/R14_RENDIMIENTO.md)**. Prueba reproducible: `make test-r14`. [Comparación exacta](evidence/r14/comparison.json), [pruebas de integración](evidence/r14/scoped_gate_integrated.log) y [verificación del disco normal](evidence/r14/verification.json).

## Antecedente R13A: error 7 al inicializar vídeo

El usuario comunica `LOAD ERROR 7 / VIDEO INITIALIZATION` en Saturn física. El adaptador gráfico cerraba el archivo al primer fallo de lectura; ahora permite un intento inicial y diez reintentos, volviendo al inicio del mismo bloque. Una lectura incompleta no publica gráficos en la caché. Los fallos de protección de memoria siguen siendo terminales.

La pantalla de error distingue la etapa y muestra el error de recursos, el resultado de lectura, el desplazamiento del archivo, los reintentos y las guardas de memoria. **El síntoma concreto de la consola no se ha reproducido en Mednafen; su causa exacta y la aceptación física de R13A siguen pendientes.**

La reconstrucción de R13 previa a la corrección coincidió byte por byte con el ejecutable del disco entregado. Sus 101 entradas de producción se recuperaron del paquete de pruebas porque el commit original no estaba disponible en el remoto. La rama `recovery/r13-production` conserva esa recuperación, con una nueva identidad Git. [Manifiesto de recuperación](docs/recovery/R13_PRODUCTION_RECOVERY.json).

**[Guía del arranque de R13A](docs/R13A_ARRANQUE.md)**. La prueba reproducible de aquella área es `make test-r13a`; los resultados y hashes están en [evidence/r13a/verification.json](evidence/r13a/verification.json). Los tests y el Makefile posteriores a R09 se recuperaron del paquete R12.

La lógica y los recursos de audio de R13 se conservan. El rendimiento global sigue siendo insuficiente para igualar al arcade. No requiere cartucho de expansión.

## Historial R08 y R07

**R08:** un recorrido reproducible de 130.000 actualizaciones llega al desenlace original en el ejecutor de placa del ordenador. Se añaden los **18 efectos ausentes** que solicita esa ruta; el catálogo contiene **60 efectos y 12 músicas**, conservando los 54 recursos anteriores. [Estado, pruebas y límites de R08](docs/STATUS_R08.md).

**Resultado histórico de rendimiento de R07 frente a R06:** −10,15 % de tiempo de lógica y +9,73 % de actualizaciones por segundo en el ensayo fijo de Saturn emulada entre los ticks 600 y 1.200. R08 no aporta una nueva medición de velocidad. [Estado de R07, pruebas y alcance](docs/STATUS_R07.md).

**La entrega jugable sigue pendiente de aceptación.** La velocidad todavía es insuficiente para jugar con normalidad. El recorrido completo comprobado en el ordenador no acredita una campaña completa ejecutada en Saturn ni una prueba en la consola física. [Estado técnico anterior](docs/STATUS_R06.md).

## Avances de R06

| Área | Implementado |
|---|---|
| Audio | Catálogo de **42 efectos y 12 músicas**. Los **22 efectos nuevos** proceden del controlador de sonido original; los 32 archivos preparados de R05 conservan sus bytes. |
| Memoria de audio | Caché de efectos bajo demanda de **128 KiB** en RAM principal. Corrección de la fragmentación provocada por la convivencia entre PCM, música y lectura de CD. |
| Sprites | Rutas SH-2 para los bucles originales de preparación de sprites normales y volteados, con comprobación de firma, ciclos y límites de memoria. |
| Fases | Un recorrido de entradas ordinarias alcanza el selector **`0x10`, ronda 3**, en el ejecutor de placa del ordenador. Un segundo recorrido cubre la ruta `0x08`. |
| Análisis | Scripts y resultados de Ghidra, comparación independiente con el intérprete MC68000 y evaluación documentada de Jo Engine 2026.7. El port mantiene 2026.3. |

La ronda 3 es el valor de la tabla de escenas del programa original; no significa que se hayan completado tres fases enteras del juego. El recorrido comprobado se ejecutó en el ordenador y no acredita una campaña completa en Saturn. [Detalle del recorrido](evidence/r06/phases/campaign_round3.md)

La salida tiene **320 × 240 píxeles**. La ventana arcade ocupa los 256 × 240 centrales; los 32 píxeles adicionales de cada lado muestran el mapa preparado cuando hay datos disponibles. La cámara y las colisiones conservan las coordenadas originales.

## Construcción histórica R06–R08

El repositorio contiene fuentes, catálogos, manifiestos y herramientas. Los archivos del juego, las capturas de audio, la BIOS, el SDK y las imágenes de disco se aportan por separado. Para la revisión actual usa la [guía R14](docs/R14_RENDIMIENTO.md). La [guía anterior](docs/BUILD.md) se conserva como referencia histórica.

El programa combina la ejecución del código arcade mediante un intérprete MC68000 con rutinas verificadas que se ejecutan en SH-2. Los gráficos se cargan bajo demanda; VDP1/VDP2 dibujan la escena y el SCSP reproduce PCM y música preparada. Todavía hay trabajo de optimización antes de alcanzar una cadencia adecuada.

## Controles

| Mando Saturn | Acción |
|---|---|
| Cruceta | Moverse |
| A | Atacar |
| B | Saltar |
| C | Introducir moneda |
| Start | Empezar o continuar |

La asignación es la misma para ambos puertos. Pulsa **C** y después **Start**. Con la cadencia actual puede ser necesario mantener el botón hasta que el juego registre la entrada.

## Código y documentación

- `src/`: placa arcade, CPU, vídeo, disco y audio del port.
- `tools/`: importación de recursos, compilación, análisis, ejecución y verificación.
- `tests/`: pruebas de CPU, rutinas, audio, memoria y formatos.
- `data/audio/`: catálogo y manifiesto de los recursos preparados.
- `evidence/r06/`: informes y material seleccionado de las comprobaciones de R06.
- `evidence/r07/object_scan/`: equivalencia independiente, perfiles y comparación nativa de este avance.
- `evidence/r07/irq_fastpath/`: pruebas independientes de interrupciones, recorridos y segunda comparación nativa.
- `evidence/r08/`: recorrido al desenlace, efectos originales, equivalencia y comprobaciones nativas de este avance.
- [Estado de R08](docs/STATUS_R08.md), [R07](docs/STATUS_R07.md), [R06](docs/STATUS_R06.md), [construcción](docs/BUILD.md) y [atribuciones](THIRD_PARTY.md).
- [Historial original R01–R05 y restauración de sus commits](docs/history/RESTORE.md).
- [Historial original de R08 y restauración de sus commits](docs/history/R08_RESTORE.md).

Los informes históricos conservan el alcance y la identidad de sus ensayos. El 29 de noviembre de 2026 se reconstruyó R06 y se repitió su ensayo fijo de rendimiento para compararlo con este avance de R07. Las compilaciones de diagnóstico y sus estados exactos se han conservado. Esta comparación y las pruebas de componentes no sustituyen la validación final de la campaña ni del disco jugable.

## Atribuciones

Caveman Ninja / Joe & Mac y sus recursos originales pertenecen a Data East. Se conservan los avisos de Jo Engine, Rocket68 y las tablas derivadas de MAME en [THIRD_PARTY.md](THIRD_PARTY.md) y en los archivos correspondientes. Esta publicación no cambia las licencias de esos componentes ni concede una licencia nueva sobre los recursos del juego.
