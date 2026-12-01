# R13A — recuperación de lectura y diagnóstico de arranque

Fecha: 1 de diciembre de 2026.

## Problema observado y límites del diagnóstico

El usuario comunica `LOAD ERROR 7 / VIDEO INITIALIZATION` al iniciar el port en Saturn física. Ese mensaje se emite cuando `video_init()` devuelve falso. En la configuración con gráficos desde disco puede significar un fallo de estado, de asignación del callback de VBlank o de carga de los caracteres iniciales de `GRAPH.BIN`.

La lectura normal de archivos de Jo Engine 2026.3 reintenta los errores negativos diez veces. El adaptador gráfico del port empleaba la API de sectores interna directamente y cerraba el archivo al primer resultado negativo o corto. Una interrupción transitoria podía abortar la inicialización, aunque el programa y el audio hubiesen cargado.

Se ha reproducido esa vulnerabilidad mediante inyección controlada en la frontera de lectura. **No se ha demostrado todavía que ese sea el fallo concreto de la Saturn del usuario.** El BIN R13 original arranca en Mednafen con cachés completas y sin cartucho. El nuevo diagnóstico permite distinguir las alternativas en la consola si la recuperación no basta.

## Cambio implementado

- Un intento inicial y, como máximo, diez reintentos de cada bloque de gráficos.
- Reposicionamiento al mismo sector antes de cada intento: una lectura corta puede haber avanzado el cursor del SDK.
- Se conserva el límite del último bloque al tamaño real del archivo.
- El bloque no recibe una etiqueta válida ni se copia al destino del llamante hasta recibir todos los bytes esperados.
- Los fallos de guardas, handle o posicionamiento cierran la lectura inmediatamente. Agotar los reintentos también la cierra; no se sirve una caché anterior tras un fallo terminal.
- La pantalla conserva el texto ordinario de Jo hasta terminar todas las operaciones de inicio que pueden fallar.
- Estadísticas nuevas separadas de las estructuras existentes: no cambia su formato de lectura desde estados nativos.

El SDK sigue siendo 2026.3. No se ha cambiado la lógica de objetos, el intérprete, el código de audio ni los bytes de MAIN, GRAPH o los 72 archivos de sonido de R13.

## Lectura de la pantalla de error

| Campo | Significado |
|---|---|
| `V` | Motivo de retorno de vídeo: 1 recursos no listos; 2 vídeo ya inicializado; 3 asignación del callback; 4 carga de caracteres desde disco; 5 copia de tiles del modo residente. |
| `A` | Error del sistema de recursos; 5 corresponde a lectura fallida. |
| `D` | Error terminal del adaptador: 1 apertura; 2 tamaño; 3 guardas; 4 handle; 5 posicionamiento; 6 lectura tras agotar reintentos. |
| `G` | Número de fallos de protección de RAM detectados. |
| `OFF` | Desplazamiento en bytes de GRAPH, en hexadecimal. |
| `TILE` | Número de caracteres o tiles subidos antes de detenerse. |
| `CD` | Bloques leídos completamente. |
| `RETRY` / `FAIL` | Reintentos y resultados de lectura fallidos, respectivamente. |
| `READ` | Último resultado de la API / bytes esperados. |
| `PAGE` | Solicitudes de páginas del sistema de recursos. |
| `IO` / `BAD` | Fallos terminales de I/O y peticiones inválidas. |
| `HEAP` | Porcentaje de uso del asignador de Jo, excluyendo las reservas estáticas. |

Si vuelve a aparecer el error, fotografiar **la pantalla completa** y conservar la identificación R13A. Estos datos permiten separar la lectura de disco de las guardas de RAM y de la asignación del callback.

## Construcción reproducible

El SDK debe ser Jo Engine **2026.3**, con SHA-256 del ZIP:

```text
341209b0216f2e2247f26946a192cfe295d69a38df99c6639c86ee524eed5383
```

Importar el conjunto original World ver. 4 y preparar los gráficos:

```sh
python3 tools/import_rom.py /ruta/cninja.zip --out data
python3 tools/graphics/pack_stream.py --decoded data/decoded \
  --out data/graphics/GRAPH.BIN --report data/graphics/manifest.json
```

Proporcionar en `data/audio/disc/` los **72 archivos preparados de R13** que identifica `data/audio/manifest.json`: 60 efectos PCM y 12 músicas. La regeneración desde sus capturas originales pertenece al paquete de fuentes de audio R13; el repositorio por sí solo no contiene esas capturas ni los payloads.

Usar rutas absolutas para el SDK y la herramienta ISO, puesto que el constructor ejecuta comandos desde su directorio de salida:

```sh
python3 tools/build_saturn.py \
  --sdk /ruta/absoluta/joengine-2026.3 \
  --sdk-zip /ruta/absoluta/joengine-2026.3.zip \
  --program data/regions/maincpu.bin \
  --stream-assets data/graphics/GRAPH.BIN \
  --audio-dir data/audio/disc --music-buffer 262144 \
  --fast-polls --native-blocks --native-routines --slice-exec \
  --revision R13A --output build/r13a \
  --iso-tool /ruta/absoluta/genisoimage --jobs 2 --disc
```

El producto IP de diez caracteres es `CN-SATR13A`; la revisión es `V0.131`. La salida es `CNINJA_R13A.bin/.cue`, además de ELF, RAW, mapa, recibo y registros de compilación. No se necesita un cartucho de RAM.

## Validación

```sh
make test-r13a
```

Esta puerta comprueba el lector anterior, la recuperación nueva, cachés, vida de las imágenes mostradas, fallos de inicio y regresiones de representación. Se limita al área cambiada; no acredita de nuevo una campaña completa ni la velocidad global.

La regresión nueva fallaba con 15 aserciones bajo R13 y pasa bajo R13A. Se verifican 6.024 comprobaciones del lector, 1.310 de recuperación y 36 pruebas Python de gráficos.

R13A ha arrancado en Mednafen 1.32.1 con cachés completas y sin cartucho, llegado al título y entrado en la primera fase. La ejecución extendida llega al tick 1212 con estado 4, error 0 y comprobaciones de vídeo y audio correctas. Esta prueba no acredita hardware físico ni una campaña completa.

Una copia de prueba deliberadamente averiada reproduce error 7 después de los 192 caracteres servidos desde la caché inicial. La pantalla nativa muestra `V4 A5 D6 G0`, `OFF 00002000 TILE 192`, `RETRY 10 FAIL 11` y `READ -1/8192 PAGE 5`. **Ese disco de prueba no forma parte de la entrega.**

El recibo de entrega y `evidence/r13a/verification.json` identifican la compilación real, las ejecuciones nativas y sus límites.

Para la prueba física, descomprimir el paquete R13A en una carpeta nueva, conservar BIN/CUE juntos y seleccionar `CNINJA_R13A.cue`. Comprobar el arranque hasta el título y el comienzo de partida. Si falla, la fotografía completa del diagnóstico es el siguiente dato necesario.
