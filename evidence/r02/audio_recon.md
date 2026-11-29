# Caveman Ninja Saturn — reconocimiento de audio para R02

Fecha: 27 de noviembre de 2026. Alcance: investigación de sólo lectura; no se cambió producción, no se generaron bancos de audio y no se ejecutó una captura nueva. Este informe es el único archivo escrito por esta tarea.

## Resultado

Existe una ruta reutilizable para obtener música y efectos **del programa y los chips originales**: ejecutar `cninja` en MAME, registrar los comandos consumidos por el HuC6280 y capturar su mezcla. Edward Randy comparte el mapa completo de sonido de MAME con Caveman Ninja y dejó herramientas de captura, empaquetado y reproducción Saturn útiles. Sus comandos y sus archivos musicales no son transferibles a CNinja.

La reutilización no es directa: **el `0xFF` empleado por el aislamiento de Edward Randy no es un comando vacío en la ROM de CNinja**. Se detalla debajo. Además, el ejecutable MAME esperado por aquellos scripts ya no está disponible en esa ruta. No hay evidencia todavía de música/efectos CNinja reproducidos en Saturn ni de su coste de ejecución.

## Rutas y disponibilidad comprobadas

Se usan estas raíces para que las referencias siguientes sean inequívocas:

- **CN:** `/workspace/scratch/14c9b4f74bac/cninja_saturn`
- **ER:** `/workspace/scratch/3072c1898e51/r17_perf09/work`
- **MAME local:** `ER/asset_sources/Arcade/MAME-0.276`
- **SDK actual CN:** `CN/.sdk/joengine-2026.3/jo_engine`
- **ROM entregada:** `/workspace/scratch/14c9b4f74bac/upload/cninja.zip`

El manifiesto `CN/data/manifest.json` identifica `cninja`, World ver 4, y el ZIP SHA-256 `cf1a2fcab1351351f0d1813800f6759f0282d6514905c607b2c4fc7340e6c5e5`. El driver usado al importar se fija al commit MAME `f21838404062226f0e62477da6a1c74e8f58a4ee`; el reconocimiento del hardware se hizo contra la copia primaria MAME 0.276 incluida en ER, que contiene el mismo set y hashes de las tres ROM sonoras.

| Entrada CN comprobada leyendo sus bytes | Tamaño | Identidad |
|---|---:|---|
| `data/regions/audiocpu.bin` | 65.536 bytes | CRC32 `ca8bef96`; SHA-1 `fcdbd598c85e339a3389a2ef58cf2d5b3a2779af` = `gl-07.13k` |
| `data/regions/oki1.bin` | 262.144 bytes | Primeros 131.072 bytes SHA-1 `08238f12bf7058a3965ab6348b468e3d35d4cd23` = `gl-06.13j`; resto rellenado con cero |
| `data/regions/oki2.bin` | 524.288 bytes | CRC32 `08eb5264`; SHA-1 `3e33085f00b758acfc78034dc9a75fd6921fc3fe` = `mag-07.13f` |

El SHA-256 de la región HuC6280 usada en el análisis estático es `ed6e991f508c4c5d87e96b69489b4392752643cc2c599dd866ee8f65937fe125`.

Disponibilidad local:

- `ER/tools/phase2_audio_capture.py` y `phase2_audio_run.py` esperan `/tmp/edrandy-mame/usr/games/mame`, sus bibliotecas y `usr/share/games/mame/plugins`. Esa ruta y `/usr/games/mame` no existen. `command -v mame mame64 unidasm` no encontró ejecutables. La búsqueda de nombres en `/workspace/scratch`, `/tmp`, `/opt`, `/usr/local` y el caché de paquetes no encontró un renderer HuC6280/YM2203/YM2151/OKI autónomo listo para usar. Esto describe lo comprobado, no demuestra su inexistencia en cualquier otro entorno.
- Sí existen `/usr/bin/ffmpeg`, `/usr/bin/cc`, Python, NumPy y SciPy. `py65` no está instalado; además un 6502 genérico no sería por sí solo un renderer de esta placa HuC6280.
- Sobreviven `ER/project/tracks/*.wav`, `ER/project/cd/FXBANK.BIN`, `FX2.BIN`, scripts y manifiestos. No sobreviven en sus rutas originales `evidence/arcade/isolated_fx01`, `isolated_music03` ni `music_probe01`. Los manifiestos históricos no equivalen a capturas CNinja nuevas.
- `df -h /workspace/scratch`: 311 MiB libres al iniciar; 277 MiB al último control, 99 % usado. No se descargó ni compiló una dependencia grande. Un minuto de WAV 44.100 Hz, 16 bits, estéreo cuesta 10.584.000 bytes más cabecera; conviene capturar por comandos y reservar espacio antes de obtener música larga o construir un BIN con CDDA.

## Hardware y entrada de comandos: fuente primaria local MAME

`MAME local/cninja.cpp`, función `sound_map` (líneas 316–325), se usa tanto en `cninja` como en `edrandy`:

| Dirección física HuC6280 | Dispositivo |
|---|---|
| `000000–00FFFF` | ROM del programa sonoro |
| `100000–100001` | YM2203, dirección/datos y lectura |
| `110000–110001` | YM2151, dirección/datos y lectura |
| `120000–120001` | OKIM6295 1 |
| `130000–130001` | OKIM6295 2 |
| `140000` | Lectura del latch DECO, que reconoce su IRQ |
| `1F0000–1F1FFF` | RAM del procesador sonoro |

`cninja.cpp:774–850` configura el HuC6280 y YM2203 a `32.220.000 / 8`, YM2151 a `/ 9`, OKI1 a `/ 32`, OKI2 a `/ 16`, ambos OKI con PIN7_HIGH. Son los relojes configurados por MAME, no una medición del hardware. La salida interna del HuC6280 está silenciada. YM2203 gana 0,60; las dos salidas YM2151 ganan 0,45 cada una; OKI1 0,75 y OKI2 0,60, todas a un altavoz mono. El YM2151 genera IRQ2 del HuC6280. `sound_bankswitch_w` (`cninja.cpp:708–712`) selecciona el banco de OKI2 con `data & 1`; no se debe tratar `oki2.bin` como un único banco fijo. La configuración ER de `cninja.cpp:1012–1086` repite este sistema sonoro.

La diferencia frontal es la protección: CN usa DECO104, ER DECO146. `deco104.cpp:1054–1065` fija `m_soundlatch_port = 0xa8`; `deco146.cpp:1244–1247` entrega el byte inferior por un evento sincronizado. `deco146.cpp:1222–1225` afirma la IRQ y `1302–1305` la limpia al leer el latch. Por eso el punto de observación portátil es **la lectura del HuC6280 en `0x140000`**, no la antigua dirección de escritura 68000 de ER.

R01 ya registra los bytes de escritura en `CN/src/board.c`, `protection_write`, caso `0xa8`, en `board.sounds[32]`; `board_step` borra el contador al iniciar cada tick. No hay consumidor de audio en `src/main.c`. Para integrar, consumir cada lote una sola vez inmediatamente después del tick que lo produjo; conservar el orden y añadir evidencia de desbordamiento. No asumir que el número de escrituras del 68000 y el de lecturas efectivas del latch son siempre iguales: contrastarlos con MAME.

## Hallazgo estático: `FF` altera el driver de CNinja

`ER/tools/phase2_audio_isolate.lua` sustituye por el objetivo una lectura del latch coincidente con la moneda del frame 90 y, desde ese frame, reemplaza las siguientes por `0xff`. El script antiguo `extraccion_R05/efecto.lua` también utiliza FF. Esa política **no se ha validado para CNinja y no es neutra**.

En la ROM sonora proporcionada, la rutina de lectura a offset físico `0x14EB` es:

```text
A9 A0 53 01 AD 00 00 60
LDA #$A0; TAM #$01; LDA $0000; RTS
```

Mapea la página al latch físico `0x140000`. La rutina que la llama empieza en offset físico `0x024C` (`JSR $F4EB`). Los valores `00–7F` se encolan; valores altos siguen ramas de control. En `0x02A1` se encuentra esta ruta para `D0–FF`:

```text
38 E9 E0 0A 0A 85 27
SEC; SBC #$E0; ASL A; ASL A; STA $27
```

Después suma ese delta con signo al valor base de `$08/$09` y escribe `$06/$07`. Para FF, el delta es `0x7C`: no es una operación vacía. Está demostrado el cambio de estado; **no se ha demostrado todavía el significado musical concreto de esos campos**. No etiquetar esta observación como cambio de tempo o tono sin seguir sus consumidores o ejecutar una comparación.

Consecuencias: tampoco usar por intuición `00`, `80`, `CF` o `E0` como sustitutos; tampoco ignorar todos los comandos `>=80` al integrar. Hace falta clasificar los controles originales mediante traza o análisis del programa. La tabla ER `music_command` en `ER/project/main.c:116–142`, incluidos `08`, `0C`, `09`, `11` y la excepción CF, es específica de ER.

## Qué reutilizar y qué adaptar

| Archivo dentro de ER | Uso aprovechable | Cambio necesario para CNinja |
|---|---|---|
| `tools/phase2_audio_capture.py` | MAME sin ventana, WAV 44,1 kHz, directorios aislados, recibo y hashes | Parametrizar ejecutable, juego `cninja`, ROM path, salida y script; quitar descripción y filtro FF; registrar versión/hash real del ejecutable |
| `tools/phase2_audio_trace.lua` | Tap de lectura `0x140000` con tiempo emulado y byte original | Extraer únicamente el registro de comandos; quitar umbral `cmd < 0x10` y direcciones RAM/sprites/DMA ER; usar entradas ordinarias de CN |
| `tools/phase2_audio_musicprobe.lua` | Registro binario `>dBBB` de escrituras FM de los dos YM | No ejecutar su `dofile` del aislamiento FF; añadir escrituras OKI1/2 y suficiente evidencia de cambios de banco; conservar los controles de los chips |
| `tools/phase2_audio_build.py` | Banco con cabecera big endian y muestras alineadas, recibos de origen | Todas las listas de IDs, frames, duraciones y marcadores de bucle son ER; volver a medirlas en CN |
| `asset_sources/Arcade/extraccion_R05/phase_audio.py` | Cálculo de presupuesto y conversión PCM a formato SCSP | No reutilizar cortes de fases, comandos excluidos o recortes predeterminados |
| `project/audio_bank.h` + `project/scene_audio.c` | Validación de banco, carga por muestra, residencia SCSP, canales FX y CDDA | Mantener el formato comprobable, sustituir catálogo/mapas; `audio_load_file` depende de `er_disc_read`/`project/disc.c`, por lo que no se copia aislado |
| `rebuild17.py:101–140` + `tools/verify_cdda17.py` | Construcción BIN/CUE y lectura independiente de cada byte PCM, padding e índices | Parametrizar nombres/número de pistas y quitar expectativas de siete pistas ER |
| `tools/phase2_audio_native/README.md` y `run_mednafen_phase2.py` | Diferenciar bytes del disco, estado del CD y grabación audible nativa | Adaptar control y símbolos CN; sus resultados ER no verifican esta integración |

El builder ER convierte algunos efectos a mono de 22.050 Hz y 8 bits. Su origen sigue siendo el driver original, pero esos datos **no son byte a byte la mezcla PCM de MAME**. Para CN conservar la captura maestra 16-bit y justificar cualquier reducción mediante presupuesto y comparación audible. La detección ER de fin mediante último sample distinto de cero más 100 ms de silencio también debe verificarse por efecto; no recortar colas, efectos sostenidos o sonidos que no terminan.

La coincidencia de 128 escrituras FM que usa ER es una pista para localizar repetición, no una prueba completa de bucle sin discontinuidad: revisar también el audio, OKI y el estado relevante del sintetizador. La repetición de pista CDDA completa de ER repite su introducción; está reconocida expresamente en su manifiesto y no resuelve un bucle con introducción separada.

## Camino mínimo verificable sin el filtro FF

1. **Restablecer un ejecutable MAME disponible y fijarlo.** Antes de una descarga o compilación, resolver el espacio. Pedir `-listxml cninja` al ejecutable real, verificar el set del ZIP y fijar versión, hash, opciones de mezcla y sample rate. La presencia del driver `.cpp` no permite ejecutar los scripts por sí sola.
2. **Primera captura: juego original sin sustituciones.** Derivar un script audio-only de `phase2_audio_trace.lua`: observar `:audiocpu`/`program`/`0x140000`, escribir frame, tiempo emulado y comando, y no devolver ningún reemplazo desde el tap. Registrar todos los bytes, incluidos los controles altos. Empezar con una ruta corta reproducible de título, moneda, inicio y unas acciones, WAV más taps YM/OKI. No escribir RAM del juego. Esto ya entrega comandos verdaderamente consumidos y la referencia de su resultado, sin necesitar ningún no-op.
3. **Correlacionar la ruta con R01.** Repetir las mismas entradas y comparar bytes/orden del lote `board.sounds` con las lecturas MAME. Identificar sonidos por evidencia de eventos y escucha; no asignar «salto», «golpe» o «fase 1» por el número del comando ni heredar los IDs ER. Las ventanas naturales sin comandos posteriores pueden servir de primeras capturas limpias.
4. **Aislar sólo cuando sea necesario.** Para un comando cuyo resultado no cabe en una ventana natural limpia, utilizar una ejecución diagnóstica separada que detenga únicamente la producción posterior de comandos del 68000 y deje correr el HuC6280, sus temporizadores y los chips. Detener sólo `maincpu` después de la entrega objetivo es un candidato; hay que comprobar la API de ejecución de la versión MAME restaurada. No asumir aquí que una función Lua concreta existe. No detener toda la máquina ni sustituir futuros bytes por otro valor. Se acepta el aislamiento sólo si el log demuestra cero lecturas de comandos interferentes y continuidad de tiempo/escrituras de chips, y su prefijo PCM y registros coincide con la ejecución original antes de cualquier interferencia. Si no se puede demostrar, la captura sigue siendo diagnóstica, no un activo final fiel.
5. **Render y catálogo derivados de evidencia.** Registrar por activo hash de ROM/ejecutable/script, comando y controles iniciales, tiempo exacto de recepción, todos los comandos posteriores, comienzo/fin en muestras, formato y, si procede, bucle. Comparar el efecto aislado con el evento natural; para sonidos cuya interacción/voz robada/cancelación dependa del estado, documentar e implementar esa política en lugar de reproducir todos como one-shot indiscriminados.
6. **Primer ensayo Saturn acotado.** Integrar un tema y unos efectos confirmados, verificar los PCM leídos del BIN y medir reproducción efectiva, costes de CPU, memoria y sincronización. Después ampliar cobertura. La reproducción de CDDA avanza con tiempo real de Saturn aunque la lógica arcade vaya lenta; no declarar sincronización correcta mientras la cadencia objetivo no esté conseguida o la política de sincronización no esté demostrada.

Los pasos 1–3 son suficientes para obtener el primer inventario de comandos sin modificar el driver ni usar FF. El paso 4 es una propuesta de implementación pendiente de prueba; no se afirma que ya haya un aislador CNinja terminado.

## Backend Saturn ya disponible

El SDK CN **2026.3 ya tiene** PCM residente, CDDA y streaming WAV; no es necesario importar el SDK 2026.5 de ER para disponer de ellos. Las copias de `audio.c`, `core.c`, `fs.c` y `jo/audio.h` no son idénticas entre ambos SDK, así que conservar el SDK fijado y adaptar su API es preferible a mezclar unidades. Referencias: SDK CN `audio.c:49–61`, `1232–1273`, `1510–1541`, `2117–2239`; `jo/audio.h:39–85`, `290–347`.

- **PCM residente SCSP:** `jo_audio_make_resident` copia el PCM a RAM sonora y libera la copia de `jo_malloc`; 14 canales lógicos, 2 slots cada uno; CDDA usa slots 16/17, streaming 18/19. El cargador ER restringe cada entrada a 65.000 bytes y IDs `<128`. El hardware/backend tiene límite de 65.535 samples por canal; no confundir ese límite con el límite en bytes del formato ER. Medir los efectos CN antes de imponer el mismo tope o truncar.
- **CDDA:** pista de datos 1; música desde la pista 2. Requiere WAV PCM 44.100 Hz, 16 bits, estéreo y CUE correcto. Evita decodificación continua por el SH-2. El converter `sdk/Compiler/COMMON/JoEngineIsoToBin.c` ya agrega WAV y rellena a sectores de 2.352 bytes/mínimo 300 sectores. CN `tools/build_saturn.py` crea ahora un CUE de una sola pista; hay que incluir las pistas y extender verificación, sin cambiar el formato de los PCM originales por intuición. Si hay lecturas de datos durante la música, evaluar la política pause/resume de ER; no asumir ausencia de cortes.
- **Streaming WAV:** `jo_audio_play_music` acepta PCM o IMA ADPCM; el default utiliza 65.536 bytes de work RAM y 65.544 bytes de RAM sonora, además de estructuras/buffers pequeños. Hay decodificación en VBlank y servicio de CD en el bucle principal (`core.c:413–414`, `963–964`). Instrumentar `jo_audio_get_music_underruns`. IMA ADPCM es con pérdida y debe compararse; el streaming PCM mantiene las muestras de origen, pero su coste y lecturas no han sido medidos en CN.
- **Presupuesto:** con driver simple, sin DSP, el SDK reserva `0x1000` iniciales y `0x8000` para sonidos copiados. A los residentes les quedarían como techo aritmético 487.424 bytes con CDDA, o 421.880 con streaming reservado, antes de las alineaciones por muestra. El límite ER de 420.000 bytes de banco no prueba por sí solo que quepa junto al streaming: sumar alineaciones y reservar música antes de establecer el catálogo residente.

R01 excluye `audio` de `ENGINE_UNITS` y no define `JO_COMPILE_WITH_AUDIO_SUPPORT` en `tools/build_saturn.py`. Activar módulo/define habilita la inicialización que `core.c` ya contiene, pero también incorpora código/estado y exige volver a comprobar el mapa RAM. Añadir llamadas de reproducción por sí solo no completa una integración válida.

## Límites de esta investigación y siguiente decisión

No se ejecutó MAME ni se escuchó una captura nueva CNinja. No se verificaron todos los IDs, políticas de cancelación, bucles o reproducción física Saturn. La fuente de hardware empleada es la copia primaria local de MAME; se intentó consultar upstream, pero la herramienta web devolvió error de acceso y ninguna fuente web se usa como evidencia.

No se encontró un renderer standalone completo listo en ER. Se inspeccionó también un paquete WWF de audio ya presente: su propio `INTEGRATION-HANDOFF.md` describe un driver **Z80** y advierte que su síntesis aproximada A10 no es música final; no sirve como reemplazo HuC6280 ni se deben reutilizar sus activos para CN. La alternativa de emular en Saturn HuC6280 + los dos Yamaha + los dos OKI requiere portar y medir kernels que este reconocimiento no encontró ya integrados. La opción mínima a evaluar primero es **captura de la mezcla original en MAME, CDDA para música y PCM SCSP derivado para FX**, con controles y sincronización medidos; es una propuesta, no una promesa de rendimiento o fidelidad aún validada.
