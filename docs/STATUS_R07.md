# R07 — primer avance de rendimiento

Fecha: **29 de noviembre de 2026**. Base pública: R06
`ea0f98120016080a019f9383ae3a76be61432c84`.

Este avance reduce un **6,67 % el tiempo de lógica por actualización** y
aumenta un **6,12 % las actualizaciones por segundo emulado** en el recorrido
nativo fijo descrito abajo. Conserva Jo Engine **2026.3**, salida **320 × 240
NTSC** y funcionamiento sin cartucho de ampliación de RAM.

La cadencia medida sigue siendo insuficiente para jugar con normalidad. R07 es
un punto de desarrollo; la campaña completa y la ejecución en una Saturn física
siguen pendientes de verificación.

## Cambio implementado

La placa ejecuta en SH-2 las iteraciones del bucle original `0x315a` que recorren
objetos inactivos. Comprueba la firma del código, la RAM ordinaria, los límites
de la lista y el presupuesto de ciclos. Cada iteración sustituida consume los
mismos 86 ciclos MC68000 y conserva registros y banderas. Deja más de 90 ciclos
al intérprete para reproducir también sus metadatos de instrucción y de fallo.
El objeto activo y la última iteración `DBF` conservan su ejecución original.

Un filtro de 256 bytes evita recorrer el selector de rutinas nativas cuando el
byte bajo del PC no puede corresponder a ninguna entrada válida. Las entradas
candidatas mantienen la comparación completa del PC y las protecciones de
interrupciones, trazas y observadores. La mejora medida corresponde a ambos
cambios juntos.

## Comparación en Saturn emulada

Mednafen **1.32.1**, misma BIOS, compilador SH-2, SDK, ROM, gráficos, audio,
opciones de compilación, entradas `play-v1` e instrumentación. Se midió una
ejecución por compilación, entre los ticks exactos **600 y 1.200**.

| Medida del reloj Saturn emulado | R06 | R07, este avance | Cambio |
|---|---:|---:|---:|
| Lógica por actualización | 334,118 ms | 311,828 ms | −6,67 % |
| Vídeo por actualización | 44,818 ms | 45,072 ms | +0,57 % |
| Tiempo para 600 actualizaciones | 230.056 ms | 216.790 ms | −5,77 % |
| Actualizaciones por segundo | 2,608 | 2,768 | +6,12 % |

Estos valores son actualizaciones de la lógica del juego, no FPS de salida de
vídeo ni rendimiento del ordenador anfitrión. El tiempo transcurrido incluye
22 ms de comprobación de estado en R06 y 23 ms en el candidato; las columnas de
lógica y vídeo excluyen ese trabajo. No se ha medido la variación entre varias
ejecuciones ni la ganancia en toda la campaña.

Ambos discos publicaron los estados esperados `f04ead09` y `5f56553d` en los
ticks 600 y 1.200, coincidentes con la referencia independiente. Pasaron las
cuatro comprobaciones del ensayo y las 17 comprobaciones de ejecución nativa.
El candidato registró 47.817 iteraciones aceleradas al muestreo final del tick
1.206, sin regresos a la ejecución por instrucciones dentro del ejecutor por
tramos, pérdidas de audio ni fallos de caché de efectos. Se ejercitaron dos
inicios de música y 88 efectos. Sigue registrado el control de sonido `0x9d`
sin implementar; las comprobaciones de transporte de audio no acreditan que
todos los controles del controlador original estén resueltos.

Los discos conservan el identificador **R06** para mantener idéntica la
instrumentación de esta comparación. Son compilaciones de diagnóstico con
entradas automáticas.

Fuentes: [comparación y controles de identidad](../evidence/r07/object_scan/native_comparison.json),
[ensayo R06](../evidence/r07/object_scan/r06/benchmark_report.json),
[ensayo candidato](../evidence/r07/object_scan/r07/benchmark_report.json) y
[aceptación nativa](../evidence/r07/object_scan/r07/native_run/report.json).

## Equivalencia y regresiones

| Comprobación | Resultado |
|---|---|
| Nuevo bucle: límites, banderas, interrupciones, observación y firmas alteradas | 5.548 casos; 4.401 ejercitan aceleración; todos pasan. |
| Mismo fixture frente a R05 independiente | 300.967.904 bytes de estado serializado idénticos. |
| Recorrido ordinario de 42.000 ticks | Estado CPU/placa/dispositivos idéntico entre R05 genérico, R05 observado y candidato nativo en cada tick completado. |
| Ruta alternativa de 23.000 ticks | La misma comparación completa pasa. |
| Suite general `make test` | 137 pruebas Python aprobadas, una omitida; también pasan las comprobaciones C de placa y cadencia. |
| Suites C adicionales y contadores | Pasan `test-fast`, `test-native`, `test-r04`, `test-r05`, `test-r06` y `test-r07`. |

La prueba Python omitida requiere Ghidra real y su JDK mediante
`CN_GHIDRA_DIR` y `CN_GHIDRA_JDK`; no está aprobada. Los casos sintéticos usan
retornos mínimos para los objetos activos y verifican que la aceleración se
detiene antes de ellos. Los recorridos largos se ejecutan en el ordenador y
cubren las entradas conservadas de R06; alcanzar el selector de ronda 3 no
equivale a completar tres fases enteras ni toda la campaña.

Las referencias son el commit R05 independiente
`031ddb488b03074e54d605021ba081696216123e` restaurado del historial público y el
R06 inmutable. Los flujos completos se compararon mediante tamaño y SHA-256;
se conservan los verificadores, las entradas y los resultados, sin almacenar
varios gigabytes de estados repetidos.

Fuentes: [pruebas y hashes](../evidence/r07/object_scan/source_checks.json),
[fixture independiente](../evidence/r07/object_scan/object_scan_independent.json),
[42.000 ticks](../evidence/r07/object_scan/round3_equivalence.json),
[23.000 ticks](../evidence/r07/object_scan/branch08_equivalence.json),
[suite general](../evidence/r07/object_scan/full_suite.log) y
[suites C](../evidence/r07/object_scan/c_suite.log).

## Continuación

El coste de la lógica continúa dominando cada actualización. El perfil
identifica comprobaciones repetidas del intérprete y despacho de objetos como
siguientes áreas de trabajo. La propuesta de acelerar la comprobación de
interrupciones del núcleo se ha dejado para un cambio separado, con sus propias
pruebas de equivalencia y mediciones.

El código y las pruebas de este avance se conservan en una rama de desarrollo.
Las imágenes de diagnóstico y los estados de Mednafen se conservan aparte de
los recursos públicos. [Reproducción e inventario de evidencia](../evidence/r07/object_scan/README.md).
