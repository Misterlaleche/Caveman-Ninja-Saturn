# Estado de Caveman Ninja Saturn R01

**Fecha: 27 de noviembre de 2026. Prototipo técnico de arranque y vídeo; todavía no jugable a velocidad normal. Sin audio.**

La imagen entrega una ejecución del programa original de Caveman Ninja World ver.4 y su placa CNinja, con salida Saturn de 320 × 240 NTSC. Se ha arrancado desde el disco en frío con Mednafen 1.32.1, sin cargar estados ni modificar memoria emulada para alcanzar la partida. Los controles se introdujeron mediante eventos normales de teclado del emulador. No se ha probado en una Saturn física.

## Resultado de la imagen entregada

| Comprobación | Resultado |
|---|---:|
| Actualizaciones completas de placa | 1.200 |
| Resolución activa medida en VDP2 | 320 × 240, progresiva |
| Error de carga | 0 |
| Consultas a recursos ausentes | 0 |
| Comandos de dibujo descartados | 0 |
| Vistas desincronizadas detectadas | 0 |
| Flags acumulados de modos pendientes en este recorrido | 0 |
| Salida del proceso de prueba | 0 |
| Cartucho de RAM | Desactivado |

El criterio estricto de aceptación pasa. Los contadores de presentación son independientes: se contabilizaron 1.200 imágenes presentadas, con último tick presentado 1.199 y tick de placa 1.200. El pipeline puede tener una imagen preparada pendiente de mostrar; no se usa el número de callbacks como medida de cuadros del juego.

Fuentes: `evidence/release/native_report.json`, `native_observations.json`, `final.mc0` y el ELF exacto incluido. `native_plan.json` conserva el comando y hashes de entorno. Las rutas absolutas de los informes originales identifican el entorno de verificación; los archivos seleccionados para consulta están en `evidence/release`.

## Rendimiento: bloqueo principal

| Ventana medida | Actualizaciones por segundo emulado |
|---|---:|
| Recorrido completo, 0–1.200 | 2,581850 |
| Tramo de atracción, 28–149 | 6,900878 |
| Tramo de partida, 604–1.200 | 2,214593 |
| Objetivo lógico del arcade | 58,238857 |

La ventana completa consumió 464.783 ms del reloj del Saturn emulado. El avance rápido de Mednafen acorta la espera en el ordenador; no convierte ese resultado en velocidad de juego normal. Las medidas anteriores no son una prueba de rendimiento en hardware físico.

En las muestras del tramo de partida, la mediana del coste de lógica fue **438,5 ms** por actualización y la de preparación de vídeo **19 ms**. El presupuesto nominal del arcade es de unos **17,17 ms**. El intérprete del 68000 domina el coste; las optimizaciones verificadas de dos bucles de espera no resuelven el rendimiento general. El renderer también necesita reducir su coste para el objetivo final.

Los valores detallados y el método están en `evidence/release/performance_windows.json`. La entrega permite comprobar arranque, memoria, entradas y representación gráfica; su lentitud impide jugar con normalidad.

## Cobertura de gráficos y memoria

| Recurso residente | Cantidad / bytes |
|---|---:|
| Chars de 8 × 8 | 4.096 |
| Tiles1 de 16 × 16 | 458 |
| Tiles2 de 16 × 16 | 444 |
| Tiles de sprites residentes | 2.400 |
| Banco en RAM principal | 568.672 bytes |
| Texturas VDP1 | 438.272 bytes |
| Margen en la región de texturas VDP1 | 12.288 bytes |
| Patrones VDP2 | 115.584 bytes |

Los recorridos de construcción habían observado 1.255 IDs de sprites; otros 1.145 vecinos se incluyeron para cubrir fotogramas próximos de animación. Los vecinos no se presentan como IDs observados. La selección, su procedencia y hashes están en `evidence/video/native_coverage_audit.json`; `release_usage.json` reproduce el banco con `--all-chars`.

El programa original de 786.432 bytes está en RAM baja. El revisor comprobó desde el estado nativo que tanto ese programa como el banco cargado coinciden byte a byte con sus entradas. El banco termina en 0x060ecb40, por debajo de la reserva de pila que empieza en 0x060fbc00. El presupuesto demostrado pertenece a esta imagen y este banco.

La imagen amplía el área dibujable a 320 píxeles manteniendo las coordenadas arcade de 256 y desplazándolas 32 píxeles. Muestra los mapas existentes a ambos lados; no cambia la cámara ni las colisiones originales. Las zonas que una escena no preparó para la ventana ampliada pueden quedar negras.

## Verificación del código

- 29 pruebas Python: ROMs, decodificación, bancos, validadores y aceptación nativa.
- Pruebas de cadencia racional en C.
- 107 comprobaciones funcionales de placa.
- 1.877.223 comprobaciones con las dos fusiones activadas, incluyendo ciclos restantes, flags, entradas de bucle, desbordamientos, latch, IRQ, observadores y estado privado de protección.
- 1.200 actualizaciones host desde reset: 23 archivos idénticos entre intérprete base y versión optimizada, incluidos eventos, recursos y 21 snapshots.
- Referencia host instrumentada: 15.927.812 instrucciones, 3.592 IRQ3 y 1.200 IRQ5; ningún fault inesperado en esa ruta. La equivalencia de optimizaciones no demuestra por sí sola exactitud exhaustiva del núcleo 68000.
- ELF SH-2 con entrada ejecutable válida, RAW idéntico a los segmentos inicializados del ELF y contenidos del BIN leídos de nuevo y comparados contra sus entradas.
- SDK Jo Engine 2026.3 verificado contra el ZIP aportado y 220 archivos efectivos de compilación contrastados.

Se corrigieron durante la revisión la deuda de ciclos en el origen de HBlank, la conservación independiente de IRQ3/IRQ4 pendientes, la detección de fallo al reservar callbacks y los criterios de aceptación de ejecutable y prueba nativa. Las fuentes conservan el mecanismo real de abortos del núcleo; no se sustituyó setjmp/longjmp por stubs.

## Límites que siguen abiertos

1. **Velocidad:** falta una reducción sustancial del coste de CPU y otra del renderer. El siguiente hito debe centrarse en ejecutar los bloques calientes del programa con un backend más eficiente y comprobarlos contra esta referencia.
2. **Sonido:** se conservan los datos y se registran los comandos originales, pero no se reproducen música ni efectos.
3. **Juego completo:** este banco y esta prueba no demuestran todos los niveles, rutas, animaciones, controles o una partida completa a dos jugadores. Cero faltas se refiere al recorrido final medido.
4. **Modos de vídeo:** siguen pendientes BG8×8, HUD16×16, column scroll variable, tres planos con rowscroll variable a la vez, rowscroll variable de HUD y flip global con row/column scroll simultáneos. Se notifican mediante flags cuando aparecen.
5. **Raster:** se conserva el estado al finalizar la actualización, sin historial de escrituras dentro de cada línea. Cero flags no valida todos los efectos de cambios de scroll, bancos o paleta a mitad de cuadro.
6. **Referencia visual:** los PNG host reconstruyen snapshots; no son capturas independientes de MAME. Los estados F5 pueden coincidir con una modificación de Board en curso y no están sincronizados exactamente con F9. Las comparaciones históricas del título y fondos se limitan a las imágenes y estados indicados.
7. **Hardware físico:** no probado. Tampoco se ha validado toda la ISA del 68000 contra hardware arcade.

## Identidad de la entrega

- BIN: `52535f2e4745cf16584f13bfd09e895fe074deded93d488346c041ab93511138`
- RAW: `5c2391f111d1a27fdfe9ffbe583ac954b14b8303e7b4d47dab3ad3d9d05358c1`
- Banco: `03a16840bc8251fcb48e6166e48e0d89b866875d5644ca0a4dfe318a07a8b357`

Estos hashes corresponden a `build/final` y a la prueba `native_final`, no a los candidatos intermedios con cobertura incompleta. La guía de reconstrucción y controles está en `README.md`.
