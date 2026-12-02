# R15: trabajo de velocidad en curso

**Estado: velocidad original NO alcanzada. No entregar BIN/CUE.**

La condición del usuario es explícita: no recibir otra imagen de disco hasta
arreglar la velocidad. Esta rama contiene código y evidencia de desarrollo.
Las imágenes privadas sirven únicamente para medir el ejecutable; no son una
versión publicada ni una entrega al usuario.

## Medición vigente

Se mantienen el programa y los recursos originales, gráficos completos,
música y efectos, 320 × 240, Jo Engine 2026.3 y memoria interna sin cartucho.
El objetivo sigue siendo `375000 / 6439`, aproximadamente 58,24 actualizaciones
del juego por segundo. Se mide el reloj de la Saturn emulada y las
actualizaciones completadas, no la rapidez del equipo anfitrión ni cuántas
veces se presenta una imagen repetida. No se ha probado esta rama en una
Saturn física.

| Código medido | Título 300–360, actualizaciones/s | Partida 600–1200, actualizaciones/s |
| --- | ---: | ---: |
| R14 congelada | 17,544 | 6,607 |
| Primera integración R15, `801c654` | 18,773 | 7,507 |
| Esperas y acceso directo a memoria, `93c0700` | 24,370 | 8,057 |
| Reutilización de paleta, `23017e8` | 25,608 | 8,199 |
| Descarte temprano de sprites invisibles, `7526cd6` | 26,774 | 8,344 |
| Limpieza alineada del mapa de demanda, `20a89d6` | 27,310 | 8,390 |
| Instrucciones comunes y filtro previo, `c092bf1` | 28,024 | 9,430 |
| Continuaciones de ordenación integradas, `6e7cad5` | 27,946 | 9,641 |
| Copia de paleta integrada, `2f1e6b3` | 29,426 | 9,527 |
| Agrupación de sprites aislada, `3c3cb3b` | 29,542 | 9,685 |
| Pins de fondos completos aislados, `6d4c6a8` | 29,571 | 9,613 |
| Agrupación de sprites y pins combinados, `0ec4a7e` | 29,600 | 9,752 |
| Alineación de ROM comprobada por ráfaga, `d8ebb807` | 29,880 | 9,868 |
| Despacho directo de continuaciones, `4038618` | **29,806** | **9,918** |

La versión vigente elimina la segunda clasificación de cada instrucción dentro
del ejecutor común. La partida pasa de 60.802 a 60.496 ms (−0,50 %); el título
empeora de 2.008 a 2.013 ms y la transición de 24.339 a 24.360 ms. El total
300–1200 baja de 87.149 a 86.869 ms. Son mejoras pequeñas con regresiones
explícitas, no una recuperación de la velocidad original. El recibo está en
`evidence/r15/timing/hot-direct-dispatch.json`.

La etapa anterior comprueba una vez por ráfaga la alineación del buffer de ROM
y conserva las pruebas de dirección y extensión de cada acceso. La partida
pasa de 61.523 a 60.802 ms (−1,17 %), el título a 2.008 ms y la transición a
24.339 ms. El total 300–1200 baja de 88.026 a 87.149 ms. Los contadores de vídeo
del título y la transición suben 2 y 68 ms, respectivamente; la mejora indicada
corresponde al tiempo total con audio. Véase `evidence/r15/timing/hot-rom-scope.json`.

Las dos candidatas aisladas anteriores parten de `2f1e6b3`. Su combinación se ha
medido de nuevo con audio: título 2.027 ms, transición 24.476 ms y partida
61.523 ms para las mismas ventanas. Frente a esa base, el total 300–1200 baja
de 90.041 a 88.026 ms (−2,24 %) y la partida de 62.981 a 61.523 ms (−2,31 %).
El vídeo del título sube de 688 a 693 ms aunque su tiempo total mejora 12 ms.
Las ganancias aisladas no se suman para construir estos resultados.

La lógica vigente tarda 82,060 ms y el vídeo 13,412 ms por actualización de
partida; ambos incluyen las interrupciones que puedan ocurrir en su intervalo.
El presupuesto total del original es aproximadamente 17,171 ms: aún falta mucho.
Son mediciones de un recorrido canónico, sin prueba en una Saturn física.

La copia de paleta anterior incorpora una iteración compacta de la rutina original,
con ocho escrituras de byte y sus notificaciones conservadas. La transición
360–600 baja de 34.292 a 25.021 ms (−27,04 %) y el título de 2.147 a 2.039 ms.
El intervalo completo 300–1200 mejora de 98.676 a 90.041 ms (−8,75 %).

La partida pasa de 62.237 a 62.981 ms para 600 actualizaciones (+1,20 %), una
regresión explícita de esta adopción. El nuevo bloque tiene cero actividad
registrada en esa ventana; la causa de la diferencia de tiempo no está
establecida. En aquella adopción la lógica tardaba 85,418 ms y el vídeo
14,068 ms por actualización. Ese resultado histórico se conserva en su recibo.

Las continuaciones de ordenación habían mejorado la partida de 63.624 a
62.237 ms y la transición de 34.632 a 34.292 ms, con 6 ms más en el título.
El ejecutor de datos y su filtro habían reducido antes la partida de 71.515
a 63.624 ms, con una regresión de transición de 1,27 %. Estos límites se
conservan en cada recibo histórico, sin convertirlos en mejoras generales.

El descarte temprano de sprites mejoró previamente la partida de 73.179 a
71.909 ms. Sólo evita preparar geometría cuando una cadena completa es
invisible, conservando el recorte original de todas las piezas supervivientes.

La paleta mejora el título y la partida, y el intervalo completo 300–1200 pasa
de 111.627 a 110.416 ms. Su transición 360–600 empeora de 34.697 a 34.894 ms
(0,57 %). Esa limitación se conserva en el registro; no se presenta como una
mejora en todas las ventanas.

## Cambios incorporados

- Comprobación de la alineación del buffer de programa al entrar en cada ráfaga
  del ejecutor común, conservando los límites y la alineación de cada dirección
  emulada. Los buffers de host impares siguen por la ruta genérica sin mutación.
- Agrupación de los mismos auxiliares de sprites dentro del presupuesto de
  CPU disponible, conservando prioridades, guardas, pila real, ciclos y contadores.
- Reutilización de las mismas referencias de fondos mediante recorrido directo
  de grupos completos de 32 pins; las palabras parciales conservan su ruta.
- Copia acotada de la paleta original, conservando cada lectura, escritura,
  notificación, registro, flag y ciclo, con fallback antes de cualquier cambio.
- Continuaciones acotadas de la ordenación original, con prioridad del bloque
  previo, límites de presupuesto y metadatos de cada instrucción conservados.
- Ejecutor acotado de instrucciones comunes, con ROM/RAM ordinaria y pila
  real, prioridad de cuerpos nativos, fallback previo a mutación y filtro
  estático de las formas MOVE que ya estaban excluidas.
- Selección precisa de entradas nativas y confianza en callbacks limitada a
  la invocación que la acredita.
- Separación del acceso genérico de instrucciones y resultados escalares de
  direccionamiento para evitar trabajo y tráfico de pila innecesarios.
- Acceso directo comprobado a ROM y RAM ordinaria dentro de una ejecución
  acotada. Los callbacks, observadores, límites y faltas conservan su ruta.
- Agrupación de esperas inactivas únicamente entre eventos observables de la
  placa, con ciclos, interrupciones y estados finales idénticos.
- Limpieza alineada de la misma memoria de demanda, sin almacenamiento extra
  ni cambio de numeración de bits, pins o vida de las vistas.
- Descarte de sprites completamente invisibles mediante límites conservadores,
  conservando flash, espejo, orden de comandos y recorte de cada pieza visible.
- Reutilización de recursos de fondo aún vivos y de la paleta propia de cada
  vista cuando su contenido no ha cambiado. Las vistas pendientes y mostradas
  conservan sus recursos y colores.

Las pruebas comparan registros, flags, memoria, dispositivos, ciclos y estados
de falta con la referencia. Las comprobaciones de vídeo comparan también los
comandos y la memoria de VDP1/VDP2/CRAM, incluidas presentaciones retrasadas.
El acceso a memoria pasa 542.511 comprobaciones específicas y 1.572.864
comparaciones de opcodes de la API anterior; la integración con las esperas
pasa 5.837 casos de estado completo. La paleta pasa 49 pruebas de gráficos y
la comparación completa de 1.200 actualizaciones. El descarte de sprites pasa
51 pruebas gráficas, 3.072 casos de bordes y formas, y una nueva comparación
de 1.331.191.440 bytes de salida gráfica durante las mismas 1.200 actualizaciones.
La limpieza alineada pasa 52 pruebas gráficas y la misma comparación completa;
el enlazado SH-2 confirma 1.024 escrituras de palabra y la misma extensión y
dirección del buffer, con datos y BSS idénticos.

La agrupación de sprites pasa 116.880 comparaciones triples de estado en cada
una de tres configuraciones de bloques/rutinas, las regresiones de 18.423 casos
del driver y 84.912 de rutinas, y los 23 archivos del recorrido canónico.
Su actividad elimina 132.610 llamadas al selector durante la partida sin cambiar
las instrucciones ni los contadores originales. El recorrido de pins pasa
56 pruebas gráficas y la comparación completa de 1.331.191.440 bytes. La
integración conserva exactamente ambos cambios y pasa los cuatro resúmenes
de estado y la aceptación nativa de vídeo/audio; no se atribuye a la integración
otra repetición de la comparación gráfica completa.

La comprobación de ROM por ráfaga pasa 696.760 casos de estado completo y los
23 archivos del recorrido, con contadores nativos idénticos en los puntos
0/300/360/600/1200. El ejecutor SH-2 baja de 3.908 a 3.552 bytes, con los mismos
48 bytes locales. Todas las secciones asignadas del ELF medido coinciden con
el enlace revisado; JO_WORK y la capacidad del heap se mantienen.

El despacho directo pasa 762.302 comparaciones de estado completo, conserva
la matriz de actividad de los 65.536 opcodes y los 23 archivos canónicos.
El texto baja 72 bytes; el ejecutor pasa de 3.552 a 3.512 bytes y el selector
de 1.068 a 1.036. El marco local crece de 48 a 52 bytes: el gate original
sigue en FAIL y la aceptación técnica de ese escalar adicional está registrada.
Las secciones asignadas y el RAW ejecutado coinciden con el enlace revisado.
El primer intento de construcción agotó el disco antes de ejecutar el juego;
el resultado procede del intento posterior completo, sin cambiar las fuentes.

Cada medición nativa adoptada conserva los cuatro resúmenes independientes
de estado: `8dbd1df5`, `9c541f1d`, `f04ead09` y `5f56553d`. Las verificaciones de
arranque, recursos, audio y resolución pasan. El último dato observado de
ocupación es 86 % con once fragmentos; es una muestra final, no una afirmación
sobre el máximo de todo el recorrido.

## Experimentos rechazados y trabajo pendiente

El cambio de política de caché, Os, O3 global, O3 sólo en vídeo y la integración
forzada de auxiliares no mejoraron el tiempo total. Un bloque de cálculo de
coordenadas también conservó el estado pero resultó ligeramente más lento,
por lo que no está en producción. Su revisión añadió pruebas explícitas de
los límites de presupuesto y de los flags de cero y préstamo.

Las variantes iniciales del ejecutor de control no mejoraron por sí solas el
tiempo nativo. La ampliación de datos sí mejora la partida, y el filtro previo
elimina 150.976 entradas vacías durante la transición sin alterar ninguna
retirada ni las secuencias de actividad positiva. Ese conjunto forma parte de
la versión vigente; las mediciones de los pasos intermedios se conservan como
candidatos históricos, no como la velocidad actual.

La combinación inicial pasa 609.561 casos de datos, 85.181 de control, las
regresiones afectadas y los 23 archivos del recorrido canónico. Su excepción
técnica de tamaño es explícita: el selector mide 1.036 bytes frente al umbral de
1.024. Ese check sigue registrado como FAIL, sin ocultarlo ni modificarlo. Se
aceptan esos 12 bytes porque se conservan R8+PR y la salida común, el texto total
baja 40 bytes frente al candidato de datos, el ejecutor baja 66 bytes y su marco
local baja de 52 a 48. Los 235 objetos BSS conservan tamaño y el final de BSS,
JO_WORK y heap no cambian; el delta de sección procede de relleno inicial.
La aceptación se apoya además en la mejora nativa medida.

Con ordenación y copia de paleta integradas, el selector del ejecutable medido
mide 1.076 bytes y mantiene únicamente R8+PR al entrar y la salida común.
Su gate histórico sigue en FAIL. La revisión acepta esos 40 bytes adicionales
por las entradas comprobadas y el ahorro total medido, con las regresiones de
cada ventana explícitas. El enlazado de inspección es idéntico byte a byte al
ELF ejecutado; véase `evidence/r15/timing/selector-integrated/`. Esta excepción
no cambia el criterio de velocidad necesario para entregar una imagen.

La agrupación de sprites reduce después ese selector a 1.068 bytes, todavía
44 bytes por encima del límite histórico, con R8 + PR y sin marco local.
La excepción existente sigue explícita. El enlazado de inspección de la
combinación es idéntico al ejecutado: añade 432 bytes de texto frente a
`2f1e6b3`, conserva datos, BSS y JO_WORK, y mantiene 264 bytes locales en
`frame`. El bucle denso de pins usa seis instrucciones por elemento, con
accesos de byte y sin llamadas ni accesos a pila dentro del bucle. Véase
`evidence/r15/timing/sprite-pins-integrated-shape/`.

La continuación compacta de comparaciones parciales de ordenación pasa
100.561 casos y mejora de forma aislada la partida de 73.179 a 72.655 ms. Su
integración está adoptada tras mejorar la partida a 62.237 ms y superar los
100.561 casos con bloques activados, tanto con rutinas como sin ellas.
La copia compacta de paleta está integrada tras 29.230 casos de estado completo
y el recorrido canónico idéntico; su ganancia y regresión se detallan arriba.
La medición de lecturas y preparación de gráficos identifica por separado
sus costes. Ningún recuento de trabajo evitado sustituye a medir el tiempo
total con audio activo.

El análisis de CD no justifica una reescritura especulativa de la caché: en la
partida, 26 de 28 cargas son primeras lecturas y agrupar la demanda ya conocida
sólo reduce una llamada en el modelo optimista. No se precargan identificadores
específicos del recorrido de prueba ni se comparte el flujo de música sin un
protocolo de propiedad.

La candidata de caché de 16 KiB pasa la paridad completa y las verificaciones
nativas. En una pareja de mediciones, título y transición empeoran 0,98 % y
0,46 %, mientras partida mejora 0,78 % y el total 0,39 %. Permanece aislada,
pendiente de confirmación o recorrido más amplio: necesita más sectores y
reduce el número de bloques independientes. La versión vigente mantiene la
caché anterior. Véase `evidence/r15/timing/cache16k-candidate.json`.

El nuevo perfil con audio completo se vincula a `c092bf1`, antes de ordenación
y copia de paleta. Conserva los cuatro digests, audio y configuración de la
máquina; recoge 95.912 muestras con 1,451 % de sobrecoste entre control y muestra.
El ejecutor de instrucciones comunes ocupa entre 19,138 % y 20,447 % de las
muestras observables; el intérprete y auxiliares, entre 16,391 % y 17,782 %.
Estos son límites del perfil instrumentado, no porcentajes exactos del tiempo
de producción. Las interrupciones de igual/mayor prioridad no se observan y
la instrumentación produce dos cargas extra de efectos respecto a producción.
Los límites, la inferencia y las fuentes están en
`evidence/r15/sh2-profile-audio/`. Tras incorporar la agrupación de sprites,
se investigan decisiones repetidas en el ejecutor común, bloques acotados de
las rutinas de sprites y la emisión de comandos del HUD ya recortados.

La evidencia detallada está en `evidence/r15/`. El criterio de entrega completo
permanece en `docs/superpowers/specs/2026-12-02-cadence-release-gate.md`.
