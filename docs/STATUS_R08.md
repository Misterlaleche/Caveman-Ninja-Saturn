# R08 — fases posteriores y desenlace original

Fecha: **29 de noviembre de 2026**. Base pública: R07
`a5163cbd70c5f7acbda0ddac873d79a5019bcba9`.

Este avance añade los **18 efectos que faltaban en el recorrido de las fases
posteriores** y verifica una ruta de 130.000 actualizaciones hasta el desenlace
del programa original. El catálogo contiene **60 efectos y 12 músicas**.
Se conservan Jo Engine 2026.3, salida 320 × 240 NTSC y funcionamiento sin cartucho
de ampliación de RAM. El programa arcade y la lógica de los cargadores de fase
no se han modificado: ya ejecutaban esas transiciones.

## Recorrido y recursos de las fases

La cinta conserva las 42.000 primeras entradas aceptadas en R06. Después aplica
una política fija de controles para dos jugadores, con monedas y continuaciones,
hasta alcanzar los selectores `18`, `1C`, `20`, `28`, `2C`, `34`, `38` y `44`.
No hay intervención en ROM, PC, RAM, dispositivos, selectores ni estados guardados.

El selector `44`, ronda original 6, aparece al completar el tick **124.244**.
El observador registra la salida original por proximidad y la entrada en
`046732` durante el tick de instrucción **124.257**, seguida por `044552`
durante **128.932**. Se comprueba así la entrada al desenlace, además del número
de escena. Las rondas son valores internos del juego, no una nueva enumeración
de niveles completados.

Tres ejecutables compilados por separado —R05 genérico independiente, R05
observado y núcleo actual con bloques nativos— producen **7.051.720.000 bytes
idénticos por flujo**, con el estado de CPU, placa y dispositivos después de cada
tick. Los flujos se hashearon durante la ejecución. El renderizador actual
construye los 130.000 frames con **cero errores** registrados de recursos,
capacidad, lecturas, duración de referencias, comandos o límites de VRAM.
Nueve instantáneas tardías completas coinciden byte por byte con R05.

Fuentes: [hitos y reproducción](../evidence/r08/phases/README.md),
[oráculo de estado](../evidence/r08/phases/state_oracle.json),
[renderizador vinculado a sus entradas](../evidence/r08/phases/renderer_bound/verified.json)
y [auditoría independiente](../evidence/r08/phases/audit.json).

## Los 18 efectos añadidos

```text
1F 26 29 30 3C 3D 43 52 53 54 5A 5B 5D 5E 5F 60 63 64
```

Todos proceden de capturas del controlador de sonido original, con HuC6280,
chips y relojes sin modificar. Se conserva la cola finita completa y un margen
de 20 ms. Los **54 archivos anteriores y sus metadatos permanecen idénticos**.
Una reconstrucción completa vuelve a generar los 72 archivos actuales y los
catálogos exactamente.

Los 18 nuevos recursos son PCM16: doce a 44.100 Hz, tres a 32.000 Hz, dos a
22.050 Hz y `5A` a 16.000 Hz. Durante la depuración se descartó un candidato
PCM8 para `5A`: la correlación global parecía suficiente, pero redondeaba a
cero su decaimiento final. La prueba nativa detectó los siete intervalos
afectados. La conversión final a PCM16 conserva ese decaimiento y supera los
mismos umbrales; se añadió una regresión que comprueba las colas de los 18
recursos frente a sus maestros. La reducción espectral de `5A` queda documentada.

La prueba de fragmentación enumera **6.090 conjuntos compatibles**. El peor
caso requiere **452.544 de 454.624 bytes**, con **2.080 bytes de margen**. Se
mantienen la caché de efectos de **131.072 bytes**, el búfer musical de
**262.144 bytes** y el backend público de Jo Engine. No se modifica el SDK.

Fuentes: [capturas, conversión y reproducción](../evidence/r08/audio/README.md),
[catálogo actual](../data/audio/manifest.json),
[prueba completa de memoria](../evidence/r08/audio/memory_proof.json)
y [fallo conservado del candidato PCM8](../evidence/r08/audio/validation_rejected_pcm8.json).

## Comprobaciones nativas

El diagnóstico de audio mantiene la ejecución de la placa y las lecturas
gráficas, y sustituye únicamente la entrega de órdenes sonoras por una secuencia
identificada de prueba. Completa sus **40 filas y 48 órdenes**, incluyendo los
18 efectos aislados, la combinación `4A + 5A + 1F`, reutilización y expulsión
de caché, música y una vuelta completa del fragmento `0F`.

Pasan las **38 comprobaciones de transporte** y las **17 comprobaciones de
ejecución nativa**. Se observan 40 cargas, 39 expulsiones, 5 aciertos de caché
y un máximo de **127.280 de 131.072 bytes**. No hay fallos de carga, órdenes
desconocidas ni vaciados del búfer musical.

Los **18 efectos pasan la comparación de onda completa, decaimiento y silencio
posterior** frente al maestro original y al PCM preparado. Las correlaciones
mínimas son 0,999652 y 0,999991, respectivamente, con el filtro fijo de 3,5 kHz
del validador. No se ajusta la velocidad a la grabación: se usa el pitch SCSP
calculado a partir de la frecuencia declarada. Estos números no significan
igualdad sin pérdidas del espectro completo.

Las 48 ventanas musicales, incluida la frontera y la repetición, pasan contra
el IMA decodificado conservado. La referencia histórica original de `0F` no se
ha revalidado: no estaba disponible. El modo explícito `--payload-music-only`
limita solo esa referencia y el ancla de moneda; mantiene las dos referencias
exigidas para todos los efectos nuevos. El informe declara ese alcance.

Una prueba nativa separada congela el estado independiente de la ronda 5,
selector `38`, tick **115.000**. Los **76.800 píxeles** de 320 × 240 coinciden
exactamente con la referencia; también los 61.440 píxeles de la ventana central
arcade. La identidad del programa, `.text` y `.rodata` en RAM queda comprobada.
Esta escena no ejecuta CPU invitada ni audio y no mide velocidad.

Fuentes: [validación sonora final endurecida](../evidence/r08/native/audio/validation_review_fixed.json),
[validación original conservada](../evidence/r08/native/audio/validation.json),
[estado del diagnóstico](../evidence/r08/native/audio/cache_state.json),
[aceptación nativa](../evidence/r08/native/audio/native_report.json)
y [imagen tardía congelada](../evidence/r08/native/frozen_late/acceptance.json).

## Regresiones y límites

También se ha construido un **disco normal de desarrollo**, con el `main.c`
del repositorio y los 72 archivos sonoros finales, para usar mandos manuales.
Su arranque en Mednafen pasa las 17 comprobaciones de carga, vídeo, recursos
y audio después de introducir moneda y Start. El programa, `.text` y `.rodata`
en RAM coinciden con la compilación. Se conserva la incidencia conocida del
control `9D`; el ensayo no pretende resolverla. El primer intento de arranque
terminó antes de pulsar Start y se conserva como antecedente, no como aceptación.

El BIN normal tiene SHA-256
`82782c864896d4d275121188499a775be842cc4e72d5d7592808ecabdd727faf`.
Los nombres internos `CNINJA_R06.bin/.cue` corresponden a la etiqueta histórica
del constructor. Hay que abrir el CUE junto a su BIN. Controles: **C** para
moneda, **Start** para empezar o continuar, **A** para atacar y **B** para saltar.
Con la cadencia actual puede ser necesario mantener las pulsaciones.
[Construcción e identidad](../evidence/r08/native/development/build_acceptance.json),
[arranque manual](../evidence/r08/native/development/native_report.json)
y [comprobación de RAM](../evidence/r08/native/development/ram_identity.json).

La suite completa ejecuta **165 pruebas Python: 164 aprobadas y una prueba
opcional de Ghidra omitida**. Pasan todos los objetivos C, incluidos el cargador
de los archivos sonoros reales, los límites de caché, las rutas de CPU,
los bucles nativos y las 49.347 comprobaciones de interrupciones.
[Comando, identidades y resultado](../evidence/r08/regression/report.json).

La revisión independiente de toda la rama encontró cuatro problemas importantes
en los validadores. Se corrigieron en un único pase: extensiones completas de
audio, regeneración de fuentes y extracción de telemetría, protección frente a
Python optimizado y manifiesto reproducible con distintas configuraciones BLAS.
Las ocho regresiones nuevas pasan; el reanálisis de las capturas finales también.
El candidato PCM8 descartado sigue fallando. Se conservan ambos análisis y los
recibos originales. Dos mejoras menores de herramientas quedan documentadas:
umbral explícito del ancla de moneda y parametrización de rutas de la auditoría.
[Revisión, decisiones y pruebas](../evidence/r08/review/README.md).

El recorrido acreditado es una ruta con continuaciones hasta un desenlace.
No cubre todas las bifurcaciones ni demuestra una campaña ejecutada de principio
a fin en Saturn. La cadencia sigue pendiente de mejora; R08 no aporta una nueva
medición de velocidad. Tampoco sustituye una prueba en consola física.

Quedan **20 efectos del catálogo original sin preparar** y el control `9D`
sigue pendiente. Ninguno de esos 20 efectos se solicita en la ruta de 130.000
ticks comprobada. Las músicas mantienen su política anterior de repetir el
fragmento completo; no se afirma un bucle continuo con introducción separada.
Los discos diagnósticos conservan la etiqueta R06 del constructor histórico;
no representan una entrega R06 o R08 aceptada como juego terminado.
