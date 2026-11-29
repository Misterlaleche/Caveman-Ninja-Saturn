# Jo Engine 2026.3 → 2026.7: evaluación para R06

## Decisión

Mantener **Jo Engine 2026.3 en R06**, decisión acordada con la integración principal. El adjunto 2026.7 es válido y se ha compilado sin modificar sus fuentes. Aporta mejoras útiles de lectura asíncrona y manejo de memoria, pero no aumenta la RAM de sonido ni añade liberación individual de muestras residentes. Su adopción cambiaría también arranque, enlazado, temporización del núcleo y presentación VDP1/VDP2; esa validación conviene separarla de los cambios de fases y FX.

No se ha ejecutado Mednafen ni se ha modificado ningún SDK en esta evaluación. La prueba de 2026.7 es una compilación diagnóstica de la **misma base R05**, no una aceptación de su ejecución en Saturn.

## Integridad de entradas

| Entrada | Tamaño ZIP | SHA-256 | Verificación |
|---|---:|---|---|
| Jo Engine 2026.3 | 141.364.905 bytes | `341209b0216f2e2247f26946a192cfe295d69a38df99c6639c86ee524eed5383` | CRC de los 2.975 miembros correcto |
| Jo Engine 2026.7 | 166.457.630 bytes | `f3e6de2bb77660daa87d77068de1f6335a96b367373b8c76a302d1b371b46532` | CRC de los 3.338 miembros correcto |

La comparación normaliza únicamente la carpeta exterior del ZIP. Encuentra 349 archivos añadidos, 273 modificados, 4 eliminados y 2.336 con el mismo tamaño y CRC. Los archivos críticos sin cambios se compararon además mediante SHA-256: compilador Linux, controlador de sonido y su protocolo, `internal/fs.h` y `Compiler/COMMON/IP.BIN`.

Las 180 entradas presentes de `jo_engine`, `Compiler/COMMON` y `Compiler/LINUX` de la instalación 2026.3 usada para comparar coinciden con el ZIP anterior: ninguna ausente ni modificada. Para compilar 2026.7 se extrajeron solo 265 archivos, 4.262.510 bytes, frente a los 355.348.922 bytes del ZIP completo expandido. Se incluyeron los encabezados C de `Compiler/WINDOWS/sh-elf/include`, porque el constructor del proyecto los necesita incluso usando el GCC Linux incluido.

Fuentes de evidencia: [comparison.json](comparison.json), [selective_extraction.json](selective_extraction.json), [compare_sdk.py](compare_sdk.py).

## Cambios con efecto sobre este proyecto

| Área | Cambio comprobado en 2026.7 | Consecuencia para Caveman Ninja |
|---|---|---|
| PCM residente | `jo_audio_make_resident` delega en el nuevo helper **estático** `jo_audio_reserve_sound_ram`. La reserva sigue descendiendo desde el final de sound RAM. | No hay API pública de reserva/liberación individual que resuelva los nueve FX nuevos. |
| Liberación residente | `jo_audio_free_resident` sigue siendo global; ahora también olvida la reserva de música detenida. Preserva música activa y, cuando está compilado, el audio de películas. | Corrige un hueco persistente entre niveles en ciertos órdenes de carga; no proporciona una caché independiente por voz. |
| Inicio de música | `jo_audio_play_music` inicia la lectura sin esperar al encabezado ni al llenado inicial. La función retorna antes de que empiece el sonido. `jo_audio_is_music_playing` incluye el estado `starting`. | Cambia la semántica temporal de éxito e inicio. La prevalidación propia de R05 reduce errores de formato, pero el arranque, parada y reemplazo deben comprobarse durante la carga. |
| Handles de CD | `jo_audio_play_music` abre en `audio.c:2384`, conserva FAD/tamaño en 2391–2392 y cierra en 2393. Después utiliza streaming por FAD. | La carga asíncrona no mantiene abierto un tercer handle. Dos slots alcanzan para GRAPH más una carga FX secuencial, siempre que no se superpongan otros opens. |
| Lectura de archivos | Nuevos `jo_fs_read_available`, `jo_fs_read_exact` y `jo_fs_wait_background_jobs`. Los trabajos asíncronos toman sectores ya disponibles y dan prioridad a la música. | Puede permitir precarga por frames en una migración futura; no cambia automáticamente el adaptador de sectores de GRAPH. |
| API interna de sectores | `internal/fs.h` es idéntico, pero `fs.c` cambia: factoriza transferencias DMA/puerto, añade lectura sin espera, caché de directorio y reintentos de inicialización. | La interfaz que usa `src/disc.c` no cambia de declaración, aunque su comportamiento de CD necesita validación conjunta con música/FX. |
| Asignador WRAM | Añade `jo_malloc_set_slow_memory_first`, control de contexto en debug, diagnóstico de bloques corruptos y `jo_free(NULL)` seguro en release. | Puede dirigir PCM retenido hacia memoria lenta si el juego registra zonas apropiadas. No aumenta sound RAM. |
| Código en low work RAM | `JO_COMPILE_WITH_LOW_WORK_RAM_CODE` añade sección y copia de funciones a `0x00200000`; queda desactivado por defecto. | **No activarlo en este port sin rediseñar el mapa:** `src/main.c` carga allí la ROM original de 786.432 bytes y sobrescribiría esas funciones. |
| VDP1/VDP2 y núcleo | Cambian el cierre de frame, buffers compartidos, tratamiento de ventanas y ritmo de presentación, además de nuevas funciones de vídeo y 3D. | Una compilación correcta no demuestra igualdad visual ni de cadence. Hace falta comparar fotogramas y tiempos con el mismo replay. |
| Arranque/enlace | `start.S` incorpora copia de low RAM; `jo.linker` introduce esa sección y `KEEP(JO_START)`. El makefile del SDK activa garbage collection y LTO al enlazar y pasa a BIN/2352 por defecto. | El constructor aislado propio ya usa sus propias opciones y empaquetado. Se deben tomar siempre linker y startup de la misma versión. |
| Audio de películas | Nueva reserva de aproximadamente 64 KiB y del último canal cuando VIDEO está compilado. | No beneficia este build, que no compila el módulo de películas. |

Las diferencias completas de fuentes seleccionadas están en [diffs](diffs). En especial: `jo_engine__audio.c.diff`, `jo_engine__jo__audio.h.diff`, `jo_engine__fs.c.diff`, `jo_engine__malloc.c.diff`, `Compiler__COMMON__jo.linker.diff` y `jo_engine__start.S.diff`.

## ABI comprobado con GCC SH-2 real

Se compilaron `sizeof` y `offsetof` contra los encabezados originales de ambos ZIP con el mismo `sh-none-elf-gcc-8.2.0`, en modo `-m2 -mb`. No son tamaños inferidos de un compilador anfitrión.

| Campo de `jo_sound` | 2026.3 | 2026.7 |
|---|---:|---:|
| `sizeof(jo_sound)` | 28 | 32 |
| `data` | 0 | 0 |
| `data_length` | 4 | 4 |
| `mode` | 8 | 8 |
| `current_playing_channel` | 12 | 12 |
| `sample_rate` | 14 | 16 |
| `volume` | 16 | 20 |
| `pan` | 17 | 21 |
| `resident` | 20 | 24 |
| `reverb` | 24 | 28 |

`sample_rate` pasa de `unsigned short` a `unsigned int`; también cambia el parámetro de `jo_audio_set_channel_sample_rate`. Por ello, una migración exige reconstrucción completa de aplicación y engine. El compilador Linux es idéntico entre ZIP; no es la causa del cambio de ABI. Evidencia: [abi_probe.json](abi_probe.json) y [abi_probe.py](abi_probe.py).

## Presupuesto real de sound RAM

En esta configuración sin módulos DRIVER/DSP, ambos SDK reservan 4.096 bytes iniciales para el programa/idle del 68000 y exigen conservar al menos 32.768 bytes para sonidos copiados. La suma de 36.864 bytes es **programa más margen mínimo de copia**, no un controlador de 36 KiB.

La música ocupa 65.544 bytes de datos de anillo; la reserva descendente alineada a 32 bytes consume 65.568. Con los FX residentes de R05, el cálculo es:

`524.288 − 4.096 − 32.768 − 65.568 − 416.768 = 5.088 bytes`

Ese margen no basta para incorporar nueve FX como residentes. Sin esos residentes, el área física disponible para PCM copiado, manteniendo la música, sería 454.624 bytes. Esto no equivale al presupuesto WRAM de una caché ni demuestra que cualquier política de expulsión conserve las voces activas: ambas cosas deben medirse y protegerse por separado.

Las constantes y el controlador de sonido son iguales entre ambas versiones. La solución de caché de FX con las API públicas existentes puede desarrollarse sobre 2026.3, sin ligar esa decisión a una migración de SDK.

## Compilación diagnóstica comparable

Se compiló la misma copia aislada R05, mismas opciones de fast polls/native blocks/slice execution/audio/stream graphics, mismo compilador y mismo script sin modificar. Para 2026.7 se utilizó su directorio de fuentes; se verificaron por separado las 228 entradas efectivas del recibo contra su ZIP, ya que el constructor todavía fija 2026.3 en sus metadatos de archivo esperado.

| Resultado | 2026.3 | 2026.7 | Diferencia |
|---|---:|---:|---:|
| Programa RAW | 101.404 bytes | 106.544 bytes | +5.140 (+5,069 %) |
| Memoria del primer segmento ELF | 512.280 bytes | 519.216 bytes | +6.936 |
| Memoria del segundo segmento ELF | 40.396 bytes | 40.516 bytes | +120 |

Ambos ELF son SH-2 de 32 bits, big endian, y sus RAW coinciden con los segmentos correspondientes. El modo de código en low RAM quedó desactivado. No se generó ni aceptó un disco 2026.7, ni se ejecutó ese build.

El primer intento falló porque faltaban los encabezados C en la extracción selectiva. Se conservó su recibo; se añadió exactamente esa dependencia original del ZIP y la misma compilación pasó. No fue necesario cambiar fuentes. Evidencia: [compile_comparison.json](compile_comparison.json), [compile_2026_7.json](compile_2026_7.json), [first_compile_missing_headers.json](first_compile_missing_headers.json).

## Plan mínimo para una futura migración

1. Admitir 2026.7 como una entrada versionada distinta en el constructor, con su SHA-256, prefijo del ZIP y recibo correcto. Mantener 2026.3 como referencia y reconstruir todos los objetos.
2. Mantener el código en low RAM desactivado hasta rediseñar expresamente la ubicación de `MAIN.BIN`.
3. Ejecutar el replay idéntico y los casos de caché FX: reemplazo por máscara, varias voces activas, repetición del mismo PCM, máxima muestra, expulsión, cambio/parada de música y falta de archivo.
4. Verificar en el mismo build underruns, inicio asíncrono, latencia, utilización de WRAM/sound RAM, lecturas GRAPH y disponibilidad de los dos handles.
5. Comparar renderizado congelado, cadence y tiempos de frame; verificar disco y conservación de ROM/recursos antes de aceptar el nuevo SDK.

Estas comprobaciones adicionales se justifican por cambios concretos de 2026.7. No son necesarias para incorporar los FX y las fases de R06 sobre 2026.3.
