# R14 — lentitud desde el título

Fecha: 2 de diciembre de 2026. Estado: **avance de desarrollo; cadencia global insuficiente y aceptación física pendiente**.

## Problema y causa comprobada

Después de R13A, el usuario comunica que el juego avanza aproximadamente a un fotograma por segundo y confirma que la lentitud aparece ya desde el título. La investigación parte del commit `15b189c4a0c4b285552165ed59ea01b372c7e0ee`. Su ejecutable se reconstruyó byte por byte respecto al disco R13A entregado; el SHA-256 del RAW es `0b5e87ec1747f71af16bde5ca4c4d7d1041c24cbc90f336d577d7eb51f879082`.

En el recorrido fijo `play-v1`, los ticks 300–360 reproducen 1,626545 actualizaciones por segundo. Siete direcciones del bucle de entradas `0x225ba`–`0x226ae` consumen 679.498 de las 702.197 instrucciones interpretadas: el 96,77 %. Ese bucle consulta RAM ordinaria y reduce D7; la lógica original de interrupciones actualiza las entradas. En ese tramo todavía no se ha iniciado música y no hay lecturas de gráficos desde disco. El resultado identifica un coste de ejecución del programa, sin demostrar por sí solo todos los detalles temporales de la consola física.

## Cambios

1. **Espera del título.** Una rutina nativa reconoce las firmas ROM y las siete entradas exactas. Agrupa iteraciones completas dentro del presupuesto de una línea y termina las instrucciones parciales con los mismos ciclos, deuda, registros, banderas y metadatos de acceso. Conserva los cambios de entradas y las interrupciones en sus límites originales.
2. **Limpieza de sprites.** Completa las cuatro entradas `0x484`, `0x48a`, `0x490` y `0x496`, incluida la última iteración de 58 ciclos y los finales parciales que antes volvían al intérprete. Conserva los campos que el juego no escribe.
3. **Llamadas y pila de sprites.** Ejecuta diez instrucciones concretas MOVEM, JSR y RTS con la pila real del 68000. Lee los valores que dejan los subprogramas, incluso cuando modifican la zona guardada. Accesos fuera de RAM ordinaria, direcciones impares y retornos inesperados siguen en el intérprete.
4. **Medición por tramos.** El ensayo acepta puntos exactos mediante `--checkpoints 300,360,600,1200`. Publica cada registro completo una sola vez, comprueba los cuatro estados y separa título, transición y partida.

Las salvaguardas de firma, observadores, callbacks e interrupciones siguen activas. No se altera el programa arcade para saltar esperas, reducir ciclos ni cambiar la velocidad de su lógica. El SDK sigue siendo 2026.3 y se conservan MAIN, GRAPH, los 60 efectos PCM y las 12 músicas de R13A. La recuperación de lecturas y el diagnóstico de error 7 permanecen incorporados.

## Medición nativa emulada

Las dos versiones usan Mednafen 1.32.1, cachés completas, sin cartucho, salida 320 × 240, gráficos desde disco, música y efectos activados, y exactamente el mismo script de medición. Los tiempos proceden del reloj de la Saturn emulada. El avance acelerado del emulador solo reduce el tiempo que tarda el ordenador en ejecutar la prueba.

| Ventana | Actualizaciones | R13A: tiempo total | R14: tiempo total | R13A: actualizaciones/s | R14: actualizaciones/s |
|---|---:|---:|---:|---:|---:|
| 300–360, título/crédito | 60 | 36.888 ms | 3.420 ms | 1,626545 | 17,543860 |
| 360–600, transición | 240 | 45.023 ms | 42.912 ms | 5,330609 | 5,592841 |
| 600–1200, partida | 600 | 97.466 ms | 90.815 ms | 6,155993 | 6,606838 |

En el título, el tiempo total baja un **90,73 %** y la cadencia aumenta unas **10,79 veces**. En la partida, el tiempo baja un **6,82 %** y la cadencia sube un **7,32 %**. El coste medio de lógica en esa partida pasa de 137,52 a 126,453333 ms por actualización; el de vídeo pasa de 20,415 a 20,41 ms.

Se midió también cada incorporación. Solo la espera del título dejaba la partida en 6,127201 actualizaciones/s. Añadir la limpieza produjo 6,460783; añadir las llamadas de sprites produjo 6,606838. Las dos mejoras de sprites se conservaron porque redujeron el tiempo total de ese tramo, además de superar la equivalencia.

Los cuatro estados exactos coinciden con el ejecutor independiente:

| Tick | Digest `fnv1a32-cpu-board-devices-v2` |
|---|---|
| 300 | `8dbd1df5` |
| 360 | `9c541f1d` |
| 600 | `f04ead09` |
| 1200 | `5f56553d` |

Los tiempos de lógica y vídeo incluyen cualquier interrupción que los interrumpa, incluida la decodificación de audio. Los intervalos totales incluyen el coste de capturar el primer punto: 21–25 ms según el tramo y compilación, documentado sin descontarlo. La instrumentación cambia la disposición del ejecutable; por ello se usa la misma en ambas versiones y se valida el disco normal por separado. Estos números no describen toda la campaña ni acreditan la velocidad de una Saturn física.

## Pruebas y alcance

`make test-r14` pasa en la integración final. Incluye:

| Componente | Evidencia |
|---|---|
| Espera del título | 56.071 casos diferenciales de estado completo; regresión roja antes del cambio. |
| Limpieza de sprites | 31.572 casos de estado completo, incluidos presupuestos parciales; regresión roja antes del cambio. |
| Pila y llamadas de sprites | 18.423 casos de estado completo, incluidos 7.520 de interrupción en la línea siguiente; regresión roja antes del cambio. |
| Bucles de espera anteriores | 39.828 casos de estado completo. |
| Bloques nativos anteriores | 224.450 comprobaciones sin fallo. |
| Herramienta de medición | 10 pruebas, incluida compilación y ejecución del C generado. |

También se comprobaron 84.912 casos de las rutinas nativas anteriores durante el desarrollo de las llamadas de sprites. Cada cambio nuevo conserva los 1.200 registros por fotograma y las 21 instantáneas completas del recorrido de comparación. La integración final conserva los cuatro puntos exactos en Saturn emulada y dispone de revisión independiente de código y de integración.

**La suite Python histórica completa no está verde.** Persisten 20 fallos/errores reproducidos en R13A sin modificar: archivos de capturas y traducciones ausentes, y expectativas antiguas de audio mono frente a los recursos estéreo de R13. Se conservan los resultados y causas en [legacy_suite_results.json](../evidence/r14/legacy_suite_results.json); no se presentan como regresiones nuevas ni como pruebas superadas.

El disco normal R14 se arranca desde cero con entradas ordinarias. Llega al tick 1234, estado 4, error 0, con todas las comprobaciones exigidas de vídeo, recursos, disco, audio y caché PCM correctas en el recorrido. Se ejercitan dos inicios de música y 113 efectos; no se registran recursos ausentes, errores de lectura, pérdidas de comandos, fallos de carga ni underruns. La salida observada es 320 × 240 no entrelazada. La prueba no acredita toda la campaña ni que estén implementados todos los controles de sonido posibles.

## Construcción y reproducción

Preparar los recursos originales y las 72 pistas de audio conforme a la [guía de R13A](R13A_ARRANQUE.md). Usar el SDK Jo Engine 2026.3 cuyo ZIP tiene SHA-256 `341209b0216f2e2247f26946a192cfe295d69a38df99c6639c86ee524eed5383`.

```sh
make test-r14

python3 tools/build_saturn.py \
  --sdk /ruta/absoluta/joengine-2026.3 \
  --sdk-zip /ruta/absoluta/joengine-2026.3.zip \
  --program data/regions/maincpu.bin \
  --stream-assets data/graphics/GRAPH.BIN \
  --audio-dir data/audio/disc --music-buffer 262144 \
  --fast-polls --native-blocks --native-routines --slice-exec \
  --revision R14 --output build/r14 \
  --iso-tool /ruta/absoluta/genisoimage --jobs 2 --disc
```

La medición se reproduce con [tools/benchmark/fixed_input.py](../tools/benchmark/fixed_input.py), suministrando los mismos recursos, el ejecutable Mednafen, la BIOS y el CSV independiente de `play-v1`. Añadir `--checkpoints 300,360,600,1200`, `--record-audio` y los argumentos de construcción `--native-blocks`, `--native-routines`, `--slice-exec` y `--revision=R14`. Deben pasar `matches_host_play_v1_digests`, `source_unchanged` y las comprobaciones de aceptación nativa. El [README de la herramienta](../tools/benchmark/README.md) detalla las opciones y límites.

## Prueba física y trabajo pendiente

Descomprimir el paquete R14 en una carpeta nueva, conservar BIN/CUE juntos y abrir **`CNINJA_R14.cue`**. No requiere cartucho de expansión. Para comparar, observar primero la animación del título; después introducir moneda con C e iniciar con Start. La velocidad física sigue pendiente de medición.

La espera concreta del título está acelerada, pero **6,61 actualizaciones/s en la partida medida siguen siendo insuficientes**. El perfil adicional del SH-2 sobre R13A sitúa un coste importante en la ejecución del intérprete, el cálculo de direcciones y la selección/ejecución de rutinas. Se realizó sin audio y con un muestreador que añade coste: sirve para localizar trabajo, no para elevar las cifras de rendimiento de R14. La optimización amplia de lógica y vídeo sigue pendiente. Estado de cadencia global: **NOT_PROVEN**.

## Evidencia principal

- [Comparación exacta R13A/R14](../evidence/r14/comparison.json).
- [Informe de las ventanas finales](../evidence/r14/integrated_windows.json).
- [Pruebas de la integración](../evidence/r14/scoped_gate_integrated.log).
- [Recibo y aceptación del disco normal](../evidence/r14/verification.json).
