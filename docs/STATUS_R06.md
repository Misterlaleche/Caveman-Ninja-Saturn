# Estado técnico de R06

**29 de noviembre de 2026 · Código en desarrollo, pendiente de aceptación final.**

Configuración de referencia: **320 × 240 NTSC**, Jo Engine **2026.3**, gráficos bajo demanda, música con un búfer de **262.144 bytes** en RAM principal y sin cartucho de expansión de RAM. El repositorio publica los avances de código recuperados; no presenta una nueva imagen de disco como validada.

## Audio y memoria

El catálogo contiene **42 efectos y 12 músicas**. R06 incorpora estos 22 comandos de efectos, expresados en hexadecimal:

`17 21 22 23 27 2A 2E 34 36 37 38 3A 3B 3E 3F 46 4A 4C 4E 51 56 58`

Los **20 efectos y las 12 músicas de R05** conservan sus bytes. Los 22 efectos añadidos ocupan **1.252.848 bytes**; el conjunto preparado de audio ocupa **16.279.857 bytes**. Estas cifras corresponden a los recursos externos preparados, no al tamaño del repositorio ni al de un disco R06 aceptado. [Manifiesto del catálogo](../data/audio/manifest.json)

Los efectos usan una caché LRU de **131.072 bytes** en RAM principal, con admisión que considera alineación y costes del asignador. El SDK copia el PCM activo a RAM sonora; expulsar una entrada de la caché no detiene esa copia. Se reserva primero el anillo musical y se mantienen objetos de sonido estables por comando.

La integración detectó cinco fallos al alternar música y PCM grandes. El total de memoria libre no garantizaba un bloque contiguo suficiente: el búfer temporal de lectura de CD contribuía a fragmentar el heap. La corrección vacía la caché al iniciar o cambiar música y permite expulsiones LRU adicionales cuando falla la asignación de PCM. Los errores de apertura, tamaño o lectura no activan ese reintento. La regresión enlaza el asignador original de Jo Engine sin modificar. [Verificación de audio conservada](../evidence/r06/audio/verification_final/report.json)

Faltan **38 efectos** del catálogo original. El comando `9D` permanece identificado como control pendiente. Las músicas que repiten lo hacen sobre la captura completa; la introducción puede volver a sonar y no se afirma que tengan un bucle separado sin discontinuidades.

## Fases y sprites

El recorrido fijo de 42.000 actualizaciones usa entradas ordinarias de dos jugadores y monedas desde el arranque. No altera ROM, PC, RAM ni estado de dispositivos para avanzar. La ejecución del intérprete R05, una segunda ejecución observada y la versión R06 con rutas nativas producen el mismo flujo de estados completo.

| Cambio observado | Actualización completada |
|---|---:|
| Selector `0x04`, ronda 2 | 9.149 |
| Selector `0x0C`, ronda 2 | 15.024 |
| Selector `0x10`, ronda 3 | 39.454 |
| Final del recorrido comprobado | 42.000 |

La ruta alternativa alcanza `0x08` y se compara durante 23.000 actualizaciones. Son resultados del ejecutor de placa en el ordenador. La identificación de ronda 3 procede de la tabla original de escenas y no equivale a completar tres fases globales ni la campaña. [Recorrido y alcance](../evidence/r06/phases/campaign_round3.md)

Las rutinas de sprites `0x3294` y `0x32F0` incorporan comprobaciones de ROM, modelo de CPU, observación, interrupciones, rangos, alineación y presupuesto de ciclos. Se deja la última iteración al intérprete para restituir los indicadores y metadatos del bus. La evidencia conservada registra **8.582 casos diferenciales**, con **3.354 casos que ejercitan la aceleración**. [Oráculo de sprites](../evidence/r06/phases/sprite_oracle_review1/verified.json)

El recorrido de 42.000 actualizaciones también ejercitó el renderer de producción en el ordenador, con memoria de vídeo simulada, sin fallos en los contadores examinados para ese recorrido. Esto no demuestra que todos los modos gráficos del juego funcionen ni sustituye la comparación en Saturn emulada. [Identidad de implementación y evidencia](../evidence/r06/phases/implementation_identity.json)

## Ghidra y elección del SDK

Se ejecutó Ghidra 12.2 sobre el programa original y se conservaron análisis dirigidos de los bucles y transiciones. El perfil instalado `68000:BE:32:default` usa una especificación que incluye instrucciones del **68040**. La herramienta exige reconocer esta limitación mediante `--allow-superset-analysis`; se conserva un caso concreto en el que interpreta una rama de forma diferente al MC68000.

La descompilación ayuda a localizar rutinas, pero la corrección se establece mediante bytes originales y ejecución comparada. Los listados no se usan para deducir una victoria sobre un jefe o una transición no observada. [Análisis y verificación](../evidence/r06/ghidra/README.md)

Jo Engine 2026.7 fue comparado con 2026.3 y se compiló una base R05 equivalente. Cambia el ABI de audio y partes del arranque, enlazado, CD y vídeo. No se aceptó su ejecución en Saturn; **R06 mantiene 2026.3**. [Evaluación del SDK](../evidence/r06/sdk/assessment.md)

## Qué sobrevivió al reinicio del entorno

La revisión de recuperación comprobó las identidades SHA-256 del material conservado:

| Comprobación de integridad | Resultado |
|---|---|
| Fuentes ligadas al informe final de audio | 19 de 19 coinciden |
| Fuentes y prueba de sprites | 4 de 4 coinciden |
| Evidencias ligadas a la implementación de sprites | 14 de 14 coinciden |
| Informe de Ghidra | 14 comprobaciones guardadas correctas; fuentes y salidas conservadas verificadas |
| Recursos preparados de audio externos | 54 de 54 coinciden en tamaño y SHA-256 |
| Recursos de audio conservados de R05 | 32 de 32 coinciden |

El informe de audio conservado registra **17 comprobaciones con código de salida cero**. La auditoría posterior comprobó los hashes; no volvió a ejecutar esos ensayos. Las compilaciones nativas, grabaciones WAV y estados que estaban en el directorio temporal se perdieron. Algunas referencias de los informes históricos apuntan a esos archivos ya ausentes.

## Comprobaciones de esta publicación

Antes de subir estas fuentes se volvieron a ejecutar las siguientes comprobaciones en la selección preparada para GitHub:

- **8.582 casos de sprites**, con 3.354 casos acelerados.
- Contrato de audio: carga diferida, preparación silenciosa, orden de comandos, LRU, contabilidad de memoria, sustitución de máscaras y alcance de los fallos.
- **23 pruebas Python**: 7 de las condiciones del empaquetador R06, 11 de los diagnósticos de caché y 5 de los contadores nativos.
- Identidad byte a byte de los **114 archivos de código, herramientas y pruebas** frente al trabajo recuperado.

Todas terminaron correctamente. El [informe de comprobación](../evidence/r06/github_import/source_checks.json) y su [registro](../evidence/r06/github_import/source_checks.log) fijan el alcance: son comprobaciones de fuentes y contratos, no la suite completa ni aceptación del disco en Saturn.

## Pendiente antes de aceptar R06

1. Ejecutar la suite completa sobre esta revisión, con sus recursos externos disponibles. El último intento global se interrumpió por recursos del entorno; no se registra como aprobado.
2. Repetir el diagnóstico nativo de audio completo: los 22 efectos, caché, voces superpuestas, cambios de música y repetición.
3. Terminar la comprobación de forma de onda del caso de archivo ausente, con música y lecturas gráficas simultáneas. Es una prueba de fallo controlado, con criterios distintos de una ejecución limpia.
4. Repetir integración, escena en movimiento y comparación de imagen congelada, conservando ejecutable, imagen, estado y resultados vinculados por hashes.
5. Arrancar en frío el disco final, verificar la identidad de programa y ejecutable en la RAM capturada y generar los paquetes mediante `tools/package_r06.py`.
6. Probar en una Saturn física y ampliar la cobertura hasta una campaña completa.

La cadencia medida durante el desarrollo seguía siendo insuficiente para jugar con normalidad. Las cifras finales deben repetirse con los artefactos verificables antes de publicar una mejora de rendimiento de R06. **Actualizaciones de lógica por segundo, frecuencia de vídeo y velocidad de ejecución del emulador son medidas distintas.**
