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
| Limpieza alineada del mapa de demanda, `20a89d6` | **27,310** | **8,390** |

La última fila añade una limpieza de 1.024 palabras alineadas en lugar de
4.096 bytes, sobre el descarte de sprites ya adoptado. Sus 600 actualizaciones
de partida tardan 71.515 ms, frente a 71.909 ms. El tiempo medio de lógica es
99,493 ms y el de vídeo 14,347 ms por actualización; ambos incluyen la
interrupción que pueda ocurrir durante su intervalo. El presupuesto total del
original es aproximadamente 17,171 ms, por lo que la mejora sigue siendo
insuficiente. También mejoran el título (2.241 a 2.197 ms) y la transición
(34.336 a 34.198 ms).

El descarte temprano de sprites mejoró previamente la partida de 73.179 a
71.909 ms. Sólo evita preparar geometría cuando una cadena completa es
invisible, conservando el recorte original de todas las piezas supervivientes.

La paleta mejora el título y la partida, y el intervalo completo 300–1200 pasa
de 111.627 a 110.416 ms. Su transición 360–600 empeora de 34.697 a 34.894 ms
(0,57 %). Esa limitación se conserva en el registro; no se presenta como una
mejora en todas las ventanas.

## Cambios incorporados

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

Cada medición nativa adoptada conserva los cuatro resúmenes independientes
de estado: `8dbd1df5`, `9c541f1d`, `f04ead09` y `5f56553d`. Las verificaciones de
arranque, recursos, audio y resolución pasan. El último dato observado de
ocupación es 73 % con nueve fragmentos; es una muestra final, no una afirmación
sobre el máximo de todo el recorrido.

## Experimentos rechazados y trabajo pendiente

El cambio de política de caché, Os, O3 global, O3 sólo en vídeo y la integración
forzada de auxiliares no mejoraron el tiempo total. Un bloque de cálculo de
coordenadas también conservó el estado pero resultó ligeramente más lento,
por lo que no está en producción. Su revisión añadió pruebas explícitas de
los límites de presupuesto y de los flags de cero y préstamo.

Un ejecutor acotado de instrucciones comunes de control está en evaluación
aislada. Su primera versión y la variante con una única salida común pasaron
las pruebas de estado, pero empeoraron el tiempo nativo. No se han incorporado.
Se investiga una ampliación que pueda amortizar su coste de entrada durante
secuencias más largas, con un límite explícito de código y comparación contra
la integración anterior, además de contra la propia variante de control.

Se estudia continuar las comparaciones parciales de ordenación en un ejecutor
más pequeño y se analiza el coste restante de vídeo. Ningún recuento de trabajo
evitado sustituye a medir el tiempo total con audio activo.

El análisis de CD no justifica una reescritura especulativa de la caché: en la
partida, 26 de 28 cargas son primeras lecturas y agrupar la demanda ya conocida
sólo reduce una llamada en el modelo optimista. No se precargan identificadores
específicos del recorrido de prueba ni se comparte el flujo de música sin un
protocolo de propiedad.

La evidencia detallada está en `evidence/r15/`. El criterio de entrega completo
permanece en `docs/superpowers/specs/2026-12-02-cadence-release-gate.md`.
