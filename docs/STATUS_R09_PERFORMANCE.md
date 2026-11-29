# R09 — bloqueo de rendimiento de la campaña

Fecha: 29 de noviembre de 2026.
Base: R08, commit `4640ee41917ffe3b66296a573731fd30ff30c4b0`.
Rama de continuación: `work/r09-performance`.

**Estado: problema confirmado; corrección pendiente de implementación y medida.**
La campaña no es jugable a la cadencia documentada. Este checkpoint conserva
el diagnóstico y la siguiente prueba; no es una nueva versión ejecutable.

## Motivo del cambio de prioridad

El usuario informa de avance a ritmo de fotograma tanto en Saturn física como
en Mednafen. R08 validó recorrido lógico, recursos, audio y arranque, pero no
aportó una mejora ni una nueva medida de velocidad. Completar una ruta en el
oráculo de host no demuestra que el juego sea jugable en Saturn.

La prioridad pasa a rendimiento antes de ampliar fases o efectos.

## Evidencia de tiempo disponible

La última comparación nativa completada es R07, play-v1, ticks 600–1200,
en Mednafen 1.32.1 y con reloj de Saturn emulada:

| Métrica | Valor |
|---|---:|
| Lógica por actualización | 300,198 ms |
| Vídeo por actualización | 44,827 ms |
| Tiempo total para 600 actualizaciones | 209,653 s |
| Actualizaciones por segundo de Saturn emulada | 2,8619 |
| Cadencia objetivo del programa | 375000 / 6439 = 58,2389 Hz |
| Presupuesto de una actualización | 17,1707 ms |

El intervalo completo emplea 349,422 ms por actualización: aproximadamente
20,35 veces el presupuesto. Lógica y vídeo representan aproximadamente el
85,9 % y el 12,8 % del tiempo total, respectivamente. Incluso suprimir todo
el coste de CPU dejaría el dibujo actual por encima del presupuesto.

Estos valores **no son una nueva medición de R08/R09**, ni FPS de la máquina
que hospeda Mednafen, ni una media de toda la campaña. La observación en
consola física procede del usuario; no se ha realizado otra prueba física
desde aquí.

Fuentes: [comparación nativa conservada](../evidence/r07/irq_fastpath/native_comparison.json),
[cadencia](../src/cadence.h),
[alcance de R08](STATUS_R08.md).

## Diagnóstico de CPU

La ruta de producción ya utiliza `-m2 -mb -O2 -flto`, bucles nativos,
aceleración de esperas y ejecución por slices. La evidencia nativa anterior
registra cero fallbacks de la ruta por slices. El SDK Jo Engine 2026.3 activa
la caché en `jo_engine/start.S` y enlaza el código desde `0x06004000`.
No se ha encontrado una configuración accidental que explique por sí sola
un factor de veinte.

La lógica todavía ejecuta 3.905.117 instrucciones interpretadas en los
600 ticks perfilados: unas 6.508,5 por actualización. El perfil registra
3.970.950 llamadas al fetch genérico, todas alineadas y dentro de ROM en
esa ventana; en ticks 40.000–42.000 son 13.753.837 llamadas.

El camino rápido actual cubre el opcode inicial. Las palabras de extensión
siguen pasando por FC, espera, callback de lectura y cierre de fallo.
Es una primera hipótesis transversal y acotada, no una solución de velocidad
ya demostrada.

Los handlers también pagan la resolución genérica de direccionamiento y
accesos indirectos a RAM/ROM ordinarias. Tras medir la primera hipótesis,
los candidatos de mayor alcance son un mapa directo para operandos de placa
de confianza y handlers especializados de modos frecuentes, preservando
MMIO, alineamiento, observadores, interrupciones y ciclos.

Fuentes: [perfil conservado](../evidence/r07/irq_fastpath/profile/PROFILE.md),
[tabla play-v1](../evidence/r07/irq_fastpath/profile/play-v1_600_1200.tsv),
[núcleo](../src/core/src/m68k/m68k.c),
[selección de placa](../src/board.c),
[compilación](../tools/build_saturn.py).

## Diagnóstico de vídeo

El renderizador recorre mapas para determinar IDs demandados y vuelve a
recorrerlos al preparar sus patrones. Convierte además los 2.048 colores al
preparar cada vista. La caché ya evita algunas escrituras, pero no todo ese
trabajo de CPU.

La consulta `assets_slot` ya dispone de índice directo; no debe describirse
como una búsqueda lineal por tile. Las posibles mejoras deben concentrarse
en el trabajo comprobado:

1. Snapshot completo de palabras de mapa y generación de contenido por plano,
   diferenciando cambios de ID de cambios de paleta/flip.
2. Reutilización por vista cuando contenido, configuración y época de recursos
   coinciden; mantener el pinning completo de cada vista nueva.
3. Versionado independiente de paletas; scroll, cámara y tablas por vista
   continúan tomando sus datos actuales.
4. En modo streaming, descartar caracteres inmutables vacíos del HUD antes de
   resolver textura, posición, flip y paleta.

Una alternativa mayor es compartir un mapa canónico de patrones resueltos
por plano y copiar solo los bloques modificados a cada vista, sustituyendo
los shadows existentes para controlar RAM. Requiere pruebas específicas
de rotación de las cuatro vistas, expulsión/reutilización de slots y cambios
de bancos, paleta, flip y scroll.

Todavía no hay tiempos nativos por subetapa que permitan asignar un ahorro
a estas propuestas. Fuentes: [renderizador](../src/video.c),
[recursos](../src/assets.c).

## Primera implementación prevista y condiciones de aceptación

El contrato público de `m68k_execute_sliced_rom` mantiene las extensiones
en el bus original. No debe cambiarse silenciosamente ni debilitarse
`tests/test_rom_fetch.c`. La primera prueba debe introducir una API explícita
para el flujo de instrucciones de una ROM inmutable, seleccionada solamente
por la placa con callbacks de confianza.

Antes de aceptar ese cambio:

- Observar una prueba RED que falle por el comportamiento, no solo por faltar
  un símbolo; cubrir extensiones word/long, fronteras de ROM, PC con alias,
  lecturas de datos que deben seguir en el bus y vida de la asociación de ROM.
- Conservar fallos, accesos impares, deuda de ciclos, IRQ, STOP y traza.
  Los observadores y callbacks no autorizados deben conservar su ruta.
- Comparar CPU, RAM, dispositivos y ciclos con el intérprete independiente,
  incluyendo escenas posteriores y las pruebas existentes de slices y ROM.
- Ejecutar el mismo play-v1 nativo sobre árboles de código separados, con
  SDK, ROM, gráficos, audio y configuración idénticos.
- Confirmar los estados independientes de ticks 600 y 1200:
  `f04ead09` y `5f56553d`. Comparar tiempo de lógica, vídeo y tiempo total.
- Someter los cambios completos a revisión independiente y corregir los
  problemas importantes antes de entregar un ejecutable.

Una mejora parcial se informará con su medida y alcance. No se calificará
como campaña jugable por haber superado las pruebas funcionales.

## Trabajo completado en esta sesión y bloqueo

Se recuperó el código R08 exacto y sus entradas privadas, Jo Engine 2026.3
y Mednafen 1.32.1. Se prepararon un árbol base inmutable y una rama aislada.
La compilación de la prueba nativa alcanzó la generación del ELF; el entorno
de ejecución se desconectó antes de obtener un informe de medición válido.

Antes de la desconexión pasó `OPENBLAS_NUM_THREADS=1 make test`:
165 pruebas Python, 163 aprobadas y dos omitidas (Ghidra opcional y el
checkpoint privado de R08 no ubicado en la ruta histórica de ese test);
también las pruebas C de cadencia y las 107 comprobaciones de placa.
Este comando no sustituye la suite C completa ni valida una optimización.

**No se ha escrito código de producción R09. No hay una nueva comparación
de rendimiento, BIN/CUE corregido ni afirmación de que el problema esté
resuelto.** El ejecutor respondió que no había un entorno utilizable.
La documentación se conservó mediante el conector del repositorio.

## Reanudación

1. Recuperar esta rama y verificar la base R08 indicada.
2. Recuperar las entradas privadas del kit R08 ya conservado y los archivos
   originales del proyecto; no publicar ROM, BIOS, SDK, audio o estados.
3. Repetir primero la referencia nativa con
   `tools/benchmark/fixed_input.py`, `--stream-assets`, `--audio-dir`,
   `--native-blocks`, `--slice-exec` y play-v1 independiente.
   El constructor conserva la etiqueta histórica R06; no confundirla con
   una revisión de rendimiento.
4. Ejecutar la primera hipótesis con las pruebas anteriores y medirla.
   Si el beneficio es pequeño, mantener explícito el déficit restante y
   avanzar hacia una reducción más amplia de interpretación y dibujo.
