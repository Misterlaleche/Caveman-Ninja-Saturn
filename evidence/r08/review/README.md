# Revisión y correcciones finales de R08

Se revisó la rama completa desde la base pública
`a5163cbd70c5f7acbda0ddac873d79a5019bcba9` hasta
`8e8819ec60cdcd5d9ff1f6dc58d6fb88d2621301`. El dictamen independiente fue
«con correcciones»: cuatro hallazgos importantes, ninguno crítico y dos menores.
El [informe original](whole_branch_review.md) se conserva sin cambiar.

## Único pase de correcciones

| Hallazgo importante | Corrección y comprobación |
|---|---|
| Una referencia PCM acortada podía adelantar el fin de la comparación. | Se valida el tamaño real, el número de muestras y la duración contra el maestro original. Cada referencia se evalúa entera; el silencio empieza después de la más larga. Se rechaza el caso real de `5A` recortado a la mitad. El redondeo válido de 79.760 muestras originales frente a 79.762 decodificadas conserva ambas extensiones completas. |
| Se confiaba en descripciones de fuentes y telemetría editables. | Se regenera el diagnóstico desde el árbol normal elegido, se compara la descripción completa, se verifica todo el inventario de entradas compiladas y se vuelve a extraer el estado a partir del ELF y del checkpoint conservados. Las pruebas rechazan una fuente modificada, un hash de fuente falso y dos alteraciones de contadores. |
| Python optimizado eliminaba comprobaciones de integridad. | El verificador del renderizador rechaza `-O` y `PYTHONOPTIMIZE` antes de crear resultados. El nuevo `tools/stages/verify_campaign.py` exige la cinta canónica y lanza el oráculo histórico sin optimización y con `-E`. Los archivos históricos permanecen intactos. Cuatro tamaños/hash incorrectos se rechazan también bajo Python optimizado. |
| La configuración BLAS cambiaba los últimos decimales del manifiesto. | Se comprueban formato, tamaño y SHA del PCM exactamente; las métricas deben coincidir con el perfil fijado, con tolerancia relativa y absoluta de `1e-12` y valores finitos. Después se serializan los valores canónicos. Reconstrucciones con uno y cuatro hilos producen los mismos 72 archivos, catálogo y manifiesto. El paso histórico R06 tolera únicamente ese redondeo en dos campos de medidas; todos los demás campos son exactos y R08 recupera los metadatos históricos byte por byte. |

Las ocho regresiones fallaron antes de las correcciones y pasan después:
[RED](red.log), [GREEN](green.log) y [reconstrucción histórica con un hilo](single_thread_budget.log).
No se encargó una segunda revisión ni se amplió el alcance con los hallazgos menores.

## Reanálisis de los bytes nativos conservados

[Resumen y hashes](revalidation.json). El reanálisis usa el validador
`18042c62afcc8b5aedba6a1c6939e21683ad26f71d6623fe837782e148b06f88`.

- [PCM16 final](../native/audio/validation_review_fixed.json): pasan los 18 efectos completos, sus colas, silencios, las 38 comprobaciones de transporte y la música preservada.
- [PCM8 descartado](../audio/validation_rejected_pcm8_review_fixed.json): vuelve a fallar únicamente `5A`, en los siete intervalos de cola frente al maestro original. Sus datos de transporte y PCM decodificado siguen siendo correctos.
- En ambos casos se regenera la descripción, se comprueban las entradas de compilación y se extraen de nuevo todos los campos del checkpoint nativo. Los archivos y los recibos originales no se reemplazan.
- Los hashes del manifiesto final, catálogo y generador del diagnóstico permanecen intactos. No se necesita recompilar ni cambiar el disco normal por estas correcciones de herramientas.

Estos resultados son un reanálisis de ejecuciones anteriores, no una nueva
ejecución de Mednafen ni una prueba en Saturn física. La comparación sigue
usando el filtro fijo de 3,5 kHz y el pitch SCSP calculado. Para música y ancla
de moneda se conserva el alcance explícito de referencias de payload.

## Hallazgos menores diferidos

1. Falta un umbral explícito de aceptación para la correlación del ancla de
   moneda. En la captura final conservada se midió `0.9999999652722183`, por
   encima de `0.995`. Añadir la condición y su regresión queda pendiente.
2. `evidence/r08/phases/audit.py` conserva rutas absolutas del entorno original.
   El kit privado documenta el layout `/tmp/cninja_r06_20261129` necesario para
   restaurarlo. La parametrización queda pendiente. Sus 45 comprobaciones y
   los recibos de renderizador pertenecen a la ejecución histórica fijada;
   el script endurecido se distingue por su nuevo hash.

## Decisiones y límites mantenidos

Se conserva la rama aislada y se publica como avance de desarrollo, sin
integrarla en `main`. Los archivos del juego, audio, estados nativos, BIOS y SDK
no forman parte del árbol público. El historial local se preserva en un bundle.

La elección inicial PCM8 para `5A` se revocó al observar el fallo de cola. La
versión final es PCM16 a 16 kHz; los 54 recursos anteriores y los límites de
memoria no cambian. Se mantiene Jo Engine 2026.3 y la etiqueta histórica del
constructor; no se modifica el backend para este avance.

No se repiten los flujos de 21 GB ni las capturas nativas por cambios exclusivos
en validadores: se retienen sus bytes, hashes y nuevos análisis. Los dos archivos
vacíos incidentales del oráculo temprano no cuentan como evidencia y se excluyen
del kit. Los nueve estados tardíos aceptados proceden de su ensayo independiente.

La campaña completa en Saturn, consola física, todas las bifurcaciones, velocidad,
instrucciones de muerte de cada jefe y exactitud de todos los píxeles de cada
frame siguen fuera del alcance acreditado. La música original histórica no
disponible, el control `9D`, los 20 efectos fuera de esta ruta y la entrega del
juego terminado permanecen pendientes. El arranque manual del disco, la escena
tardía congelada, el recorrido del ejecutor de placa y el diagnóstico sonoro son
cuatro comprobaciones distintas.
