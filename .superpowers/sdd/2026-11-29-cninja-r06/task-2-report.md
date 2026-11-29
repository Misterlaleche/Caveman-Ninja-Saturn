# Task 2 — R06 audio implementation report

## Estado y alcance

La implementación corregida y sus herramientas finales están congeladas. Incluye 22 FX nuevos procedentes del driver original, conserva los 32 payloads R05, usa una caché PCM no residente mediante API pública de Jo Engine 2026.3 y aporta dos diagnósticos ligados a sus fuentes/ELF/disco/checkpoint/WAV. **El diagnóstico limpio final pasa tanto transporte como comparación acústica oficial de los 22 FX, silencio del priming y música con wrap.** El verificador final pasa 17 gates. La primera corrida descubrió fragmentación WRAM real y se conserva como evidencia; su causa y corrección están explicadas a continuación. El diagnóstico negativo final de archivo ausente y la integración/retail son ejecuciones coordinadas por root. No se afirma prueba en consola física.

No se modificaron Board, main retail, Makefile, builder Saturn, lector de estado nativo, runner ni SDK por esta tarea. Los árboles de diagnóstico generan su propio main separado. No se ejecutó Mednafen desde este agente. No hay commits de esta tarea.

El diff delimitado está en `evidence/r06/audio/implementation/task2_source.patch`; contiene únicamente los 22 archivos de código, catálogo/manifiesto, herramientas y tests listados en el inventario. Los 54 payloads se describen con tamaño/SHA-256 en `task2_inventory.json`; el diff de texto no incorpora los binarios. Otros cambios del repositorio pertenecen a root u otras tareas.

## Capturas y formatos

Se añadieron exactamente `17 21 22 23 27 2A 2E 34 36 37 38 3A 3B 3E 3F 46 4A 4C 4E 51 56 58` (hex). Los 22 masters son finitos. Cada recibo conserva MAME, ROM, Lua, WAV y comandos: el comando de arranque `01`, una única sustitución del evento original de moneda `1E` por el objetivo y **cero comandos posteriores**. El HuC6280, los chips y sus relojes permanecen originales. El 68000 queda en el bucle original `036DD8: 60FE`, con SR 2700, después de entregar el objetivo. Los primeros 68166 frames coinciden con la captura R04 independiente. Se retienen todos los samples no nulos más 882 samples de silencio observado (20 ms); la cola silenciosa observada más corta fue 17.2899 s.

- Archivo conservado: `evidence/r06/audio/original_driver_captures.zip`, 4798249 bytes, SHA-256 `2f438c2ba158cc49023255d89d75d6e1d86cbcf80582dffc513798c10b88078b`.
- MAME v0.276 SHA-256 `b2dc14200a8318a5e123ad58491e68a4473fd14cfafd2e075c40600ad38cdf86`.
- ROM SHA-256 `cf1a2fcab1351351f0d1813800f6759f0282d6514905c607b2c4fc7340e6c5e5`.
- Lua SHA-256 `ea08e1a1c0ea93f11041dd6d18b0405a9b4baad95e4e4dcfb9874308bea63e23`.
- Manifiesto R05 congelado: `evidence/r06/audio/r05_manifest.json`, SHA-256 `2bcbb4da4e80a7fcfe9e782b99c0577d6e8be45cbc3009b2dc24edabdd42f845`.

Los 20 FX y las 12 músicas IMA de R05 mantienen exactamente sus bytes. Los nuevos FX son mono PCM16 big endian. Diecinueve conservan 44100 Hz; 38 usa 32000 Hz y 4A/4C usan 22050 Hz. Los masters de 38/4A superan el límite de 65535 samples por slot si se conservan a 44.1 kHz. La elección de 4C permite la cota de fragmentación SCSP demostrada más abajo.

| FX | Máscara original | Hz | Samples PCM | Bytes | Duración (s) | SNR ida/vuelta del remuestreo |
|---|---:|---:|---:|---:|---:|---|
| 17 | 0x2000 | 44100 | 13733 | 27466 | 0.311406 | idéntico PCM |
| 21 | 0x1000 | 44100 | 14309 | 28618 | 0.324467 | idéntico PCM |
| 22 | 0x1000 | 44100 | 46873 | 93746 | 1.062880 | idéntico PCM |
| 23 | 0x1000 | 44100 | 36726 | 73452 | 0.832789 | idéntico PCM |
| 27 | 0x2000 | 44100 | 20298 | 40596 | 0.460272 | idéntico PCM |
| 2A | 0x1000 | 44100 | 24670 | 49340 | 0.559410 | idéntico PCM |
| 2E | 0x1000 | 44100 | 26052 | 52104 | 0.590748 | idéntico PCM |
| 34 | 0x1000 | 44100 | 17269 | 34538 | 0.391587 | idéntico PCM |
| 36 | 0x1000 | 44100 | 51314 | 102628 | 1.163583 | idéntico PCM |
| 37 | 0x1000 | 44100 | 27630 | 55260 | 0.626531 | idéntico PCM |
| 38 | 0x1000 | 32000 | 52272 | 104544 | 1.633500 | 24.9993 dB |
| 3A | 0x1000 | 44100 | 42710 | 85420 | 0.968481 | idéntico PCM |
| 3B | 0x1000 | 44100 | 37159 | 74318 | 0.842608 | idéntico PCM |
| 3E | 0x1000 | 44100 | 13516 | 27032 | 0.306485 | idéntico PCM |
| 3F | 0x4000 | 44100 | 35119 | 70238 | 0.796349 | idéntico PCM |
| 46 | 0x1000 | 44100 | 29111 | 58222 | 0.660113 | idéntico PCM |
| 4A | 0x4000 | 22050 | 39345 | 78690 | 1.784354 | 48.3474 dB |
| 4C | 0x2000 | 22050 | 27747 | 55494 | 1.258367 | 33.9166 dB |
| 4E | 0x2000 | 44100 | 2706 | 5412 | 0.061361 | idéntico PCM |
| 51 | 0x2000 | 44100 | 16661 | 33322 | 0.377800 | idéntico PCM |
| 56 | 0x4000 | 44100 | 23758 | 47516 | 0.538730 | idéntico PCM |
| 58 | 0x2000 | 44100 | 27446 | 54892 | 0.622358 | idéntico PCM |

Las energías del master por encima de la nueva frecuencia de Nyquist son aproximadamente 0.33250% (38), 0.00132% (4A) y 0.039% (4C). Las mediciones completas y hashes están en `preflight_measurements.json`, el manifiesto y `implementation/spectral_budget.json`. Son métricas de selección de tasa; no una afirmación de transparencia perceptiva. Los 22 archivos suman 1252848 bytes; los 42 FX suman 1669285 bytes; con las 12 músicas, el disco de audio suma 16279857 bytes.

## Caché, propiedad y conservación de voces

Cada comando mantiene su propio registro estático `jo_sound`. El buffer WRAM se carga únicamente en un fallo de caché, con tamaño exacto del archivo, padding cero hasta múltiplo de 32 y `jo_malloc_with_behaviour(..., JO_MALLOC_TRY_REUSE_BLOCK)`. Al reproducir, `jo_audio_play_sound_on_channel` copia el PCM a SCSP. La política LRU puede liberar después el buffer WRAM, incluso si su copia SCSP sigue sonando. Siempre usa `jo_audio_free_pcm`: esta API invalida la caché del SDK por dirección antes de liberar y no detiene la copia que ya está en SCSP. El registro `jo_sound` conserva su identidad y no se reutiliza para otro comando.

No se usa `jo_audio_make_resident`, `jo_audio_free_resident`, globals privados, acceso a registros SCSP ni una arena propia. Las máscaras originales siguen decidiendo los reemplazos. El límite del backend sigue siendo cuatro voces; el catálogo actual permite como máximo tres descriptores simultáneos disjuntos. Una carga fría debe terminar correctamente **antes** de detener cualquier voz que el nuevo comando reemplazaría. Los fallos de apertura, tamaño, lectura y allocation liberan/retroceden sus recursos, quedan visibles y preservan música y efectos que ya estaban activos. Un hit no abre archivo ni reserva memoria. `sound_service` no hace lecturas ni allocation.

`SOUND_ALL_OFF` detiene reproducción sin vaciar una caché válida. Reinicializar y comenzar/cambiar una música sí liberan los buffers WRAM previos. El segundo caso es necesario para impedir que el gran buffer musical divida el espacio de los FX; sus copias activas en SCSP siguen sonando. Un fallo de `jo_malloc_with_behaviour` puede provocar expulsiones LRU adicionales y reintentos de esa misma reserva, mientras el handle y buffer FS ya abiertos se conservan. Apertura, tamaño y lectura no se reintentan ni se confunden con un fallo del allocator. La música conserva su buffer WRAM de 262144 bytes y los 12 IMA originales. La vida de handles queda dentro de dos slots: GRAPH permanece abierto; el loader de FX abre/cierra de forma secuencial; la preparación musical cierra su handle antes de llamar al SDK, que también obtiene FAD y cierra su handle para el streaming.

### Memoria principal y holgura del allocator

El cap es 131072 bytes. Por buffer, `payload = ceil(bytes/32)*32`, cabecera Jo = 8 bytes y posible resto interno indivisible <=8 bytes. La condición de admisión es:

`current_requested + incoming_payload + 8 + 8*(cached_assets+1) <= 131072`.

Si no cabe, se expulsa el más antiguo y se repite. Los contadores reportan **reservas solicitadas** (payload alineado y cabeceras); no afirman observar el tamaño físico privado del bloque. En todo instante `current_bytes + allocator_bytes` es una cota conservadora del heap ocupado, porque la segunda suma añade la holgura máxima de cada bloque. Las reservas en vuelo se contabilizan antes de la carga y se revierten si falla; por ello los picos incluyen intentos que finalmente fallaron. Los máximos de partes pueden ocurrir en instantes distintos: no debe comprobarse `peak_bytes + peak_allocator_bytes <= cap`.

El test con 20/27/3F reproduce la esquina relevante: 131064 bytes solicitados parecen caber, pero con 24 bytes de restos internos resultarían 131088. La política expulsa 20; quedan 110864 bytes solicitados y cota 110880, mientras las tres copias SCSP siguen activas. Un control negativo que desactiva la holgura falla en el assert del heap real modelado.

El cap excluye metadatos estáticos de catálogo, registros Jo y orden LRU, cuyo tamaño está acotado por 54 entradas y queda en el mapa/ELF de integración. No representa toda la memoria libre del juego ni garantiza una allocation frente a otra presión global: una allocation fallida se registra y conserva el audio activo.

### Corrección del fallo nativo de heap compartido (I1)

La primera corrida limpia completó los 22 efectos aislados, pero produjo cinco fallos posteriores con M0F activo: 4A/38 en `churn_a`, 36/3F en `churn_b` y 38 en `churn_c`. No hubo underruns ni errores GRAPH. El revisor reconstruyó el heap desde los checkpoints originales y reprodujo exactamente la secuencia de allocations: el bloque musical de 262152 bytes estaba entre 135224 bytes libres y una cola de 52720. Abrir primero un FX reserva además 32776 bytes para su buffer FS, dejando un hueco de 102448, insuficiente para los 104552 de F38 o los 102664 de F36. En el primer F4A también sobrevivía F17, con hueco máximo 74952 frente a una reserva de 78728. La cota de SCSP era válida; faltaba modelar el heap WRAM compartido y el buffer temporal del filesystem.

`tests/test_sound_heap.c` se enlaza con **malloc.c original y sin modificar de Jo 2026.3**, no con una traducción propia del allocator. Modela los tamaños de las tres zonas Saturn observadas, las tres allocations persistentes de 20 bytes, los 32768 bytes de datos FS y los 262144 de música. Antes del fix reprodujo exactamente los cinco fallos, 35 cargas y cero fallos open (`shared_heap_red.log`).

La corrección tiene dos partes limitadas: vaciar WRAM antes de comenzar música y reintentar únicamente una reserva PCM fallida, expulsando otra entrada LRU. El preflight musical abre/cierra su buffer mediante TRY_REUSE, coalesciendo el área liberada; la música queda delante de las nuevas allocations PCM. En esta geometría quedan 187944 bytes contiguos. El próximo open ocupa al principio un bloque FS de 32776 bytes; las allocations PCM ocurren mientras ese bloque sigue abierto y no pueden consumirlo. Al cerrar queda nuevamente ese hueco disponible para el siguiente open. Las expulsiones solo lo amplían o coalescen. Si el espacio PCM se fragmenta, reintentar tras más expulsiones acaba dejando la cola contigua de 155168 bytes, suficiente para el mayor PCM de 104552. No se requiere un retry indistinguible de I/O ni cambiar SDK, catálogo, formatos, cap o ABI.

Con la corrección, la misma secuencia pasa con cero fallos y se prueban otras 4096 operaciones con cambios musicales. Se observaron **230 fallos de reserva PCM recuperados**, cero fallos open y cero fallos finales; los casos de archivo ausente y lectura fallida preservan la caché no relacionada. Esta prueba no representa hardware SCSP, pero sí ejecuta el algoritmo real de heap. Los tests previos siguen cubriendo propiedad de las copias y máscaras. `shared_heap_fix.patch` contiene el cambio acotado; `verification_final/report.json` liga código del allocator, test, objeto y binario. El runtime final `src/sound.c` tiene SHA-256 `731a915dd0b2c571e60bc6d4c0e5528d8c80001dcda5bb1e92758647bde2ed5e`.

El limpio nativo corregido confirma 41 cargas, 40 expulsiones, 5 hits, cero fallos y pico solicitado 128496 bytes. Los controles de heap y las identidades de la corrida fallida se conservan; no se reemplazaron por un reporte verde.

### Cota SCSP con fragmentación

Tras reservar primero el ring, hay `524288 - 4096 - 65568 = 454624` bytes de copia PCM. Para cada FX entrante de tamaño N y cada conjunto compatible de k FX que seguirán activos, se exige:

`pool >= suma(bytes activos alineados) + (k+1)*N`.

Los k intervalos ocupados dejan a lo sumo k+1 huecos; esta desigualdad garantiza un hueco contiguo suficiente sin asumir dónde están las voces ni el historial del cursor. Se enumeran 2299 subconjuntos de máscaras disjuntas de hasta cuatro voces. El peor caso es entrante 38, mientras siguen 4A y 4C: `78720 + 55520 + 3*104544 = 447872`, con 6752 bytes de margen. El mayor conjunto vivo ocupa 238784 bytes (38/4A/4C). La iteración de colocación del SDK, limitada a 30 intentos, supera la cantidad necesaria para hasta tres intervalos protegidos. El builder rechaza futuros catálogos que incumplan la cota, los formatos, el cap individual o el límite de samples.

### Priming silencioso

`sound_init` valida todo el catálogo, pone volumen musical a 0, inicia M04 por API pública, lo detiene y devuelve el volumen a 127. Esto reserva el ring antes de cualquier FX. No inyecta un comando del juego ni incrementa `music_starts`. En Jo 2026.3, devolver volumen con la música detenida no reactiva sus slots. Un fallo de priming deja ready=0, prime_failures=1 y error=0x60004. El diagnóstico limpio mide la ventana completa de sound_init y otros 2 s sin comandos para comprobar acústicamente que M04 no sea audible.

## Contrato binario de telemetría

`CnSoundStats` mantiene su ABI/version; `resident_bytes` ahora vale 0. El símbolo separado `cn_fx_cache_stats` tiene exactamente 80 bytes, 20 uint32 big endian en Saturn; magic `0x43465843` (CFXC), versión 1. Magic/version/capacity tienen inicializador global válido incluso si CN_AUDIO=0 y no se llama a sound_init. La extracción del objeto compilado con GCC SH-2 confirmó estos offsets:

| Campo | Offset (bytes) |
|---|---:|
| magic | 0 |
| version | 4 |
| capacity_bytes | 8 |
| current_bytes | 12 |
| peak_bytes | 16 |
| payload_bytes | 20 |
| peak_payload_bytes | 24 |
| allocator_bytes | 28 |
| peak_allocator_bytes | 32 |
| cached_assets | 36 |
| peak_cached_assets | 40 |
| hits | 44 |
| misses | 48 |
| evictions | 52 |
| loads | 56 |
| failures | 60 |
| read_bytes | 64 |
| max_asset_bytes | 68 |
| music_ring_primed | 72 |
| prime_failures | 76 |

`allocator_bytes = 8*cached_assets`; `current_bytes = payload_bytes + allocator_bytes`. `read_bytes` cuenta exclusivamente lecturas completas y exitosas de FX. `max_asset_bytes` es 104544. `failures` cuenta cada carga FX fallida y no el priming; `prime_failures` es separado. El gate limpio debe exigir ambos a cero. El diagnóstico de archivo ausente exige exactamente failures=1 y prime_failures=0. `peak_cached_assets` nunca debe superar 42.

El contrato y compilador están fijados en `evidence/r06/audio/verification_final/report.json` → `fx_cache_abi`; objetos y fuentes de extracción quedan en `/tmp/cninja_r06_audio_tests/verification_final`. El parser y la flag `--require-fx-cache` son trabajo de root, no de esta tarea.

## Reproducción de payloads

Comando incremental, sin masters WAV sueltos ni SDK:

```sh
python tools/audio/extend_assets.py --base data/audio --captures evidence/r06/audio/original_driver_captures.zip --output /tmp/r06_audio_rebuild
```

El directorio base solo necesita los 32 payloads R05 originales y el manifiesto congelado en su ruta del proyecto. Se verifican sus hashes y el ZIP completo antes de escribir. La conversión lee directamente los 22 masters del ZIP. El test de reconstrucción exige que catálogo, manifiesto y los 54 payloads coincidan byte a byte con la entrega. `build_assets.py` permanece como constructor histórico R04/R05; para ampliar R06 se usa `extend_assets.py`.

El paquete compacto puede conservar 54 payloads actuales, el pequeño manifiesto R05 y el ZIP de 4.8 MB. Root retiró los masters R06 descomprimidos únicamente después de cotejar 295 archivos byte a byte con el ZIP conservado. Su inventario está en `evidence/r06/integration/space_reclamation/audio_masters_cache.json`; este agente no realizó la retirada. Las referencias acústicas antiguas 1E/M0F del validador siguen verificándose contra las capturas R04 disponibles en el workspace; no se inventa una referencia original a partir del IMA decodificado.

## Diagnósticos nativos y layout

### Limpio: todos los FX, caché, solapamiento y wrap

Layout acordado: `/tmp/cninja_r06_native_20261129/audio_probe_fixed/{source,build,native_run}`, más `state.json` y `waveform.json` en `audio_probe_fixed`.

```sh
python tools/audio/probe_cache.py prepare --source . --output /tmp/cninja_r06_native_20261129/audio_probe_fixed/source
python tools/audio/probe_cache.py inspect --elf BUILD_ELF --state FINAL_MC0 --output /tmp/cninja_r06_native_20261129/audio_probe_fixed/state.json
python tools/audio/validate_cache.py --run /tmp/cninja_r06_native_20261129/audio_probe_fixed/native_run --state-json /tmp/cninja_r06_native_20261129/audio_probe_fixed/state.json --fixture /tmp/cninja_r06_native_20261129/audio_probe_fixed/source/fixture.json --assets data/audio --wav /tmp/cninja_r06_native_20261129/audio_probe_fixed/native_run/native/output.wav --output /tmp/cninja_r06_native_20261129/audio_probe_fixed/waveform.json
```

Root compila el source separado con la configuración retail, todos los assets y Jo 2026.3. El runner debe usar `--require-fx-cache --record-audio`. El generador recomienda 195 s sin hacer supuestos de fast-forward; la secuencia requiere por sí misma 104135 ms más arranque y cargas. Son 43 filas de 80 bytes, cabecera de 80 bytes, símbolo `cn_audio_cache_probe` de **3520 bytes**, y `cn_audio_prime_window` de 8 bytes. Ambos tamaños están confirmados por SH-2.

La secuencia cubre priming + silencio inicial, moneda antes de cualquier música del juego, los 22 FX aislados completos, hits repetidos, M0F con 2.5 s de prefijo limpio, calentamiento de las tres voces después del flush musical, cuatro comandos con reemplazos y tres voces resultantes, churn con 38/4A/4C, la esquina de holgura del allocator, M0F durante más de un wrap, stop musical y all-off. Board y GRAPH siguen ejecutándose; solo se sustituye el batch de sonido post-Board en el main diagnóstico.

La comparación mantiene 44100 Hz fijo y un low-pass común de 3500 Hz. Correlación mínima: original >=0.990, PCM/IMA decodificado >=0.995. No se ajusta time-stretch. A 32000 Hz, el cálculo entero público de pitch del SDK produce octave=-1, FNS=462, tasa real fija 31998.33984375 Hz. Se verifica la forma completa de los 22 efectos, bins de la cola, silencio posterior, música con un único anclaje temporal, refill y borde real del excerpt. El solapamiento valida tres canales públicos activos y reemplazos en el registro ligado; no afirma reconstrucción sample-exact de una mezcla arbitraria de varias voces.

El binding incluye hashes de inputs originales copiados, schedule, generador y template. El validador verifica además ELF/disco/recibo/plan/reporte/checkpoint/WAV del mismo run. No emite la ruta del archivo de salida dentro del JSON, de modo que el packager puede rerun y comparar informes deterministas. El generador/template quedan ligados al build; el validador final incorporó únicamente procesamiento por bloques para reducir memoria del host, manteniendo filtros, anclajes y gates.

### Negativo: F22 ausente mientras F38 y M0F están activos

Layout final equivalente bajo `audio_failure_final`. Herramientas `probe_failure.py prepare/inspect` y `validate_failure.py` con los mismos argumentos. `prepare` copia exactamente M04.WAV, M0F.WAV y F38.PCM bajo `source/data/audio/disc`; **runtime, catálogo y manifiesto permanecen idénticos**. Root debe construir usando ese audio-dir reducido. El runner lleva `--record-audio`, sin `--require-clean-audio` ni `--require-fx-cache`; este experimento tiene su propio gate de fallo esperado.

Hay 10 filas de 96 bytes, cabecera 80, símbolo `cn_audio_failure_probe` de **1040 bytes**, confirmado por SH-2. Secuencia mínima 38100 ms, recomendación 75 s. La observación final espera 30 s para alcanzar el scroll original que genera nuevas lecturas GRAPH. Una versión de 5 s observó correctamente el fallo, voz y música, pero terminaba antes del siguiente trabajo GRAPH; se aumentó la espera sin debilitar el gate. M0F empieza, y después se entrega en un mismo batch `[38,22]`. F38 carga y se copia; el intento de F22 expulsa su buffer WRAM pero el archivo está deliberadamente ausente. Se exige que la copia de F38 permanezca activa, expire por duración natural y la música/GRAPH continúen; exactamente un load/cache failure, error 0x10022, cero unknown/underruns, y reservas de la carga fallida revertidas. El validador mantiene el anclaje y ganancia musical medidos antes del fallo, sustrae esa referencia decodificada y mide F38 completo; después compara ventanas de música sin FX. No hay faults RAM ni cambios privados del SDK.

## Verificación ejecutada y evidencia

```sh
python tools/audio/verify.py --build /tmp/cninja_r06_audio_tests/verification_final --output evidence/r06/audio/verification_final
make test BUILD=/tmp/cninja_r06_audio_tests/full
python evidence/r06/audio/implementation/negative_controls.py
python evidence/r06/audio/budget.py --output evidence/r06/audio/implementation/cache_policy_simulation_v2.json
python tools/audio/spectral_budget.py --output evidence/r06/audio/implementation/spectral_budget.json
```

- Verificador de audio: **17 gates, todos pasan**: compilar/ejecutar contrato de comandos, compilar/ejecutar backend CN_SATURN con payloads reales y Jo modelado, compilar disabled, assets, IMA, presupuesto, ambos probes, parser/gate, compilación SH-2 y extracción ABI SH-2; además compilar el allocator original del SDK, enlazar y ejecutar la regresión del heap compartido.
- Suite completa: **135 tests Python, OK, 1 skipped**. El skip es exclusivamente la prueba Ghidra real que requiere CN_GHIDRA_DIR/CN_GHIDRA_JDK; ese trabajo corresponde al agente SDK/Ghidra. Cadencia pasa y Board informa **107 checks, 0 failures**. Log conservado: `implementation/full_test.log`; hubo una repetición posterior al fix del runtime con el mismo resultado en `full_test_fixed_v2.log`. Las dos nuevas equivalencias del validador se verificaron de forma focal. Root serializa la siguiente suite global final para evitar presión de memoria compartida.
- Tests de assets y presupuesto: 32 hashes R05 conservados, 22 derivados reproducibles del ZIP, catálogo exactamente ligado a bytes/frames/rates, límites de slot y todas las máscaras, reconstrucción incremental idéntica de 54 assets y rechazo de ZIP no confiable antes de tocar output.
- Contrato nativo modelado: datos reales, priming, hits, cache churn, mezcla de máscaras, efectos activos conservados al expulsar WRAM, misma dirección malloc reutilizada con bytes distintos, invalidación de cache SDK, peor holgura8B y fallos de apertura/tamaño/lectura/allocation sin cortar voces/música. También conserva los tests de 14 cabeceras IMA incorrectas.
- Controles negativos reproducibles: fallan al quitar la holgura8B, liberar sin forget, hacer audible el priming o detener FX ante una carga fallida. `implementation/negative_controls.json` liga el código base y registra los asserts esperados. Se mutaron solo copias temporales y se desactivaron core dumps.
- Pruebas del validador: rechazan cola truncada, time-stretch 1.002, burst audible en silencio, orden equivocado, stats de priming incorrectas, ausencia de hits/evictions y fallo negativo equivocado. Los 22 PCM ideales completos pasan; `reference_checks.json` dice explícitamente que esto no es audio nativo.
- Se volvieron a comparar prefijos de las capturas históricas: 114571/179575/181206 frames estéreo, cero diferencias y eventos de chips iguales. No se reescribió evidencia histórica.

### Simulación de la política final en rutas verificadas

| Ruta | Eventos FX | Hits | Misses | Hits (%) | Pico solicitado B | Pico de cota heap B |
|---|---:|---:|---:|---:|---:|---:|
| renderer_round3 | 3542 | 2786 | 756 | 78.66% | 130920 | 130960 |
| renderer_08 | 2107 | 1550 | 557 | 73.56% | 131016 | 131056 |

Ambas rutas tienen cero FX fuera del catálogo. Estos son resultados del replay de admisión LRU con flush musical y las órdenes reales. No modelan las expulsiones adicionales por fragmentación, ni son medidas de latencia CD. El test con allocator original y las estadísticas de la corrida nativa verifican esa parte. El máximo conjunto cacheado observado es de nueve assets. Los hashes de las rutas están en `implementation/cache_policy_simulation_v2.json`. El comando 9D sigue siendo un control explícitamente no soportado, y permanecen 38 FX originales no capturados fuera de estas rutas; no se declara cobertura completa del juego.

## Artefactos para revisión y aceptación

- `implementation/task2_source.patch`: diff delimitado de fuentes/tests/metadata de Task 2.
- `implementation/task2_inventory.json`: hashes de los 22 archivos propios y los 54 payloads, ZIP y manifiesto R05.
- `verification_final/report.json`: 17 gates, hashes de runtime/herramientas y ABI real de 80 bytes.
- `implementation/negative_controls.json` y logs: cuatro regresiones deliberadas detectadas.
- `implementation/probe_sh2_compile.json` / `failure_sh2_compile.json`: compilación y tamaños de ambos símbolos de diagnóstico.
- `implementation/reference_checks.json`: validación completa de los 22 PCM ideales y referencia original M0F.
- `implementation/cache_policy_simulation_v2.json` / `spectral_budget.json`: política final, rutas y selección espectral.
- `capture_index.json`, `original_driver_captures.zip`, `r05_manifest.json`, `preflight_measurements.json`: procedencia y reconstrucción compacta.

El preflight histórico `budget.json` conserva la decisión previa; la simulación de implementación añade el bound de holgura aprobado. El builder/manifiesto y el spec vigente sí contienen esa holgura. Root mantiene las corridas finales y su evidencia. El diagnóstico limpio corregido ya pasa en el CLI oficial, incluido audio. La corrida negativa y la integración completa siguen el cierre coordinado por root. El runtime y todas las herramientas de Task 2 están congelados; no se modifican sin un hallazgo concreto.

## Validación acústica final y memoria del host

El CLI oficial de `validate_cache.py` terminó **PASS** sobre `/tmp/cninja_r06_native_20261129/audio_probe_fixed`: 22 efectos completos, silencio durante todo el priming y la ventana inicial, música M0F durante churn/refill/wrap y silencio al detenerla. En los 22 FX, las correlaciones mínimas fueron **0.9999814685 respecto al master original** y **0.9999981656 respecto al PCM decodificado**, por encima de los umbrales 0.990/0.995. No se ajustó el tiempo ni se recortaron las colas para pasar. El reporte oficial es `audio_probe_fixed/waveform.json` y su estado `audio_probe_fixed/state.json`, ligados por el validador al mismo run.

El primer intento de analizar el WAV de 11376223 frames (257.96424 s) excedió memoria del host dentro del FFT global de `locate_fx`. Con presión adicional también podía exceder memoria al filtrar el WAV entero. Se localizaron ambas entradas con wrappers de solo lectura que registran función y RSS; se conservan las trazas de fallo. Esto era una limitación de las herramientas, no un fallo medido de audio Saturn.

La corrección está limitada a `validate_cache.py` y la reutilización de su lector en `validate_failure.py`; el validador R05 permanece idéntico. La correlación conserva un vector global float64 de scores y la misma selección `argmax`/`find_peaks`, procesando FFT/cumsums en ventanas de 4 s con solape n-1. El lector mantiene el FIR simétrico original de 65 taps, con ventanas de 4 s y 32 samples de halo; no cambia la cuadrícula de 44100 Hz ni los coeficientes. Los tests comparan 40 búsquedas con el algoritmo anterior: anchors idénticos y scores hasta 11 decimales, incluidos bordes y arbitraje entre picos. El FIR se compara con ruido PCM16 de rango completo e impulsos en límites de archivo/chunk, con diferencia absoluta <=0.02 unidades PCM (menos de 1/50 de un bit mínimo de PCM16). Los umbrales acústicos no cambiaron.

La validación real instrumentada pasó con pico RSS **259948 KiB**; después root obtuvo el mismo PASS mediante CLI oficial. `implementation/bounded_validation.patch` y `.json` registran el cambio y las métricas. Los 8 tests del probe limpio, incluidos los dos de equivalencia, y los 2 del negativo pasan; `verification_final/report.json` registra los 17 gates con los hashes finales. No se lanzan verificaciones grandes en paralelo con otras corridas: root pidió serializarlas tras observar presión de memoria del host.

## Hashes congelados de archivos propios

| Ruta | SHA-256 |
|---|---|
| `src/sound.c` | `731a915dd0b2c571e60bc6d4c0e5528d8c80001dcda5bb1e92758647bde2ed5e` |
| `src/sound.h` | `4da894c8e7b5a43f8407b3287cc1dc7d658d86f7504b4087199d344887864a69` |
| `data/audio/catalog.inc` | `0fa47eb0086c84076e113aff0285338ba8b8693559ba55fa544c1a212e716bfe` |
| `data/audio/manifest.json` | `906052f1e264691ea437c01aca54234a48231905789add0ffa84e9f7f4ea6ed9` |
| `tools/audio/extend_assets.py` | `f706b706514c5154adb9501a99ee23adfbd2c1dc85929984fa3e8e85fbafec14` |
| `tools/audio/fx_budget.py` | `37a0825fc5b2d3c448897d4d109d7b3305478813773027480b0aed13b6df247d` |
| `tools/audio/probe_cache.py` | `65c92d4eaa4b3f17b5e9ec0bf9a68b4678e6dbba0d06d37817c6437726bb5391` |
| `tools/audio/probe_cache_fixture.inc` | `cfb16e7f8885274454f9b085c5d6efd9a7aee94cfeecce61f41499f7d46fbc88` |
| `tools/audio/validate_cache.py` | `365fd8eb7e32d0ade73154b6f7eda68373f0c8242189e792c5e3112b42b5a664` |
| `tools/audio/probe_failure.py` | `dad48bc7d2338237df83cb1b01324a3bcd3746bf9b4110b4cc256d57f62a7a36` |
| `tools/audio/probe_failure_fixture.inc` | `1d928a3c2b0d351a0e313a600998e2c27c1a434a4e3a5bfb681949d4f6dba058` |
| `tools/audio/validate_failure.py` | `3abd7fbf354aca837ee89643a24c2e798ae7a165e4fe23c587590c63afbadc33` |
| `tools/audio/verify.py` | `8aa50edb487be3f915ccb6d88c50a1dabeedee5de039b8298acdf49f80809a76` |
| `tools/audio/spectral_budget.py` | `7949fc34853e0bd7fb47a49d453c0ef78378e66fe602087cc68d5c0fa476171d` |
| `tests/audio_stub/jo/jo.h` | `ea65f85006538bbf99eb39d3d1d1229bf68430fcfca449c2c07f46ffabcdcac9` |
| `tests/test_sound.c` | `4924385c810b926161a6ffe06a4efb73e916aa73918ed5dccf3d70c8bfbda7e5` |
| `tests/test_sound_native.c` | `109d2b7aa76eb071ee13155b23df305faea0a856a601f437619b749e627fc2b8` |
| `tests/test_audio_assets.py` | `80f2f5618a5b4ce437a2aec62a8465ebd7cb86dcc666d709f8a26dd0e068cb4e` |
| `tests/test_fx_budget.py` | `82ea0ae4b40b93c6473802cead9d5fc8cfaaf75658394dc206c26034a8727423` |
| `tests/test_cache_probe.py` | `9e678b519bdd32f9db19c3adcc141feaaeba8afac20ada5895b3b57dd67cbe50` |
| `tests/test_failure_probe.py` | `b0e7473170f0d4babe25e62e86af36155f800a64ca9ba356bf6ac5605ad15798` |
| `tests/test_sound_heap.c` | `73b0d0f2d15f3b0f887125c4d9b1215aaeeb3870de87dbd982a9b5d978b1b84d` |
