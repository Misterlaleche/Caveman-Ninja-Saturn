# Construcción y comprobación

Las instrucciones se ejecutan desde la raíz del repositorio, en Linux. Esta rama contiene **R08 en desarrollo** y usa **Jo Engine 2026.3**. El constructor conserva la etiqueta histórica R06 para sus discos de diagnóstico. Una compilación correcta no implica que el disco haya superado la aceptación final.

## Dependencias y recursos externos

Se necesitan Python 3, un compilador C y `make` para los ensayos del ordenador. El constructor de Saturn usa el GCC SH-2 incluido en el SDK Jo Engine 2026.3 y `genisoimage` o `mkisofs`. Las herramientas de conversión y análisis de audio usan NumPy y SciPy; las herramientas de imágenes usan Pillow.

| Entrada | Uso |
|---|---|
| Archivo ROM de Caveman Ninja, World ver. 4 | Importar y verificar el programa y gráficos originales. |
| ZIP Jo Engine 2026.3 | SDK, compilador, encabezados y herramientas de imagen compatibles con esta revisión. |
| 72 archivos preparados de audio de R08 | Construir la versión con 60 efectos y 12 músicas. El catálogo está en `data/audio/manifest.json`. |
| Capturas originales de R06/R08 y recursos anteriores | Regenerar audio y ejecutar verificaciones de procedencia. |
| Mednafen y BIOS Saturn | Pruebas nativas de vídeo, audio, memoria y cadencia. |
| Ghidra 12.2 y JDK compatible | Repetir el análisis dirigido y sus comprobaciones de perfil. |

Estos recursos no forman parte del repositorio público. El ZIP de ROM por sí solo no sustituye los archivos preparados y los maestros que requieren las pruebas de audio. Los informes históricos pueden contener rutas absolutas del entorno en que se produjeron; las herramientas actuales aceptan rutas explícitas para sus principales dependencias.

## 1. Importar el programa y los gráficos

El importador valida nombres, tamaños, CRC32 y SHA-1 de todos los miembros del conjunto World ver. 4 antes de escribir las regiones. No descarga ROMs.

```sh
python3 tools/import_rom.py /ruta/cninja.zip --out data

python3 tools/graphics/pack_stream.py \
  --decoded data/decoded \
  --out data/graphics/GRAPH.BIN \
  --report data/graphics/manifest.json
```

El programa preparado queda en `data/regions/maincpu.bin`. `GRAPH.BIN` contiene todos los identificadores gráficos originales en el formato por sectores que utiliza el port. Preparar todos los gráficos no demuestra por sí mismo que todas las fases o modos gráficos se hayan probado.

## 2. Proporcionar el audio de R08

La ruta directa es colocar los **72 archivos preparados** que corresponden al manifiesto actual en `data/audio/disc/`: 60 PCM de efectos y 12 WAV IMA ADPCM musicales. Deben coincidir con los tamaños y hashes de `data/audio/manifest.json`.

Partiendo de los **54 archivos de R06/R07**, se añaden los 18 efectos de las fases posteriores con:

```sh
python3 tools/audio/phase_assets.py \
  --base /ruta/audio-r07 \
  --captures /ruta/new_effects_original_driver.zip \
  --output data/audio
```

La base contiene `disc/` con esos 54 archivos. El script comprueba sus bytes contra `evidence/r08/audio/r07_manifest.json`, valida el archivo original de capturas, conserva los metadatos anteriores y aplica la prueba completa de memoria antes de escribir los resultados. El índice de conversiones está en `evidence/r08/audio/captures.json`.

Si se dispone de los **32 archivos preparados de R05** y del archivo de capturas de los **22 efectos nuevos**, la conversión incremental es:

```sh
python3 tools/audio/extend_assets.py \
  --base /ruta/audio-r05 \
  --captures /ruta/original_driver_captures.zip \
  --output data/audio
```

El directorio de base debe contener `disc/` con los 32 archivos originales. Este paso histórico usa `evidence/r06/audio/r05_manifest.json` y genera los 54 recursos de R06. **Después hay que ejecutar `phase_assets.py`**, usando `--base data/audio`, para recuperar el catálogo actual de 72. Ningún constructor obtiene los maestros de Internet.

`tools/audio/build_assets.py` pertenece a la preparación de la base de audio anterior y necesita las capturas completas originales. La cadena completa es `build_assets.py`, `extend_assets.py` y `phase_assets.py`; si ya se tienen los 54 archivos anteriores basta el último paso.

## 3. Construir BIN/CUE

```sh
python3 tools/build_saturn.py \
  --sdk-zip /ruta/joengine-2026.3.zip \
  --program data/regions/maincpu.bin \
  --stream-assets data/graphics/GRAPH.BIN \
  --audio-dir data/audio/disc \
  --music-buffer 262144 \
  --fast-polls --native-blocks --slice-exec \
  --revision R06 \
  --output build/r06 \
  --jobs 1 \
  --disc
```

Para un SDK ya extraído, añade `--sdk /ruta/joengine-2026.3`. Para una herramienta de imagen fuera del `PATH`, añade `--iso-tool /ruta/genisoimage`. La opción `--compiler` permite indicar un directorio `Compiler/LINUX` separado cuando sea necesario.

Las tres opciones `--fast-polls --native-blocks --slice-exec` activan las rutas usadas por la configuración de integración. Omitirlas cambia el ensayo y puede invalidar una comparación de rendimiento. No se debe sustituir 2026.3 por 2026.7 sin realizar la migración y su validación.

La salida incluye `CNINJA_R06.bin`, `CNINJA_R06.cue`, ELF, RAW, mapa y `build_receipt.json`. Para una compilación diagnóstica sin audio se omite `--audio-dir`; esa variante no sirve para aceptar el comportamiento sonoro de R06.

## 4. Ejecutar comprobaciones

El ejecutor de placa del ordenador se compila con:

```sh
make host
```

La suite completa, con los recursos y evidencias externas que necesita cada prueba, se solicita mediante:

```sh
make test test-fast test-native test-r04 test-r05 test-r06 test-r07
```

No toda la suite funciona en un clon que solo contenga código. Algunas pruebas consumen ROM importada, PCM, capturas originales, SDK o una base R05 independiente. La ausencia de esas entradas es una dependencia pendiente, no una prueba aprobada. Las conversiones y comprobaciones de formas de onda pueden consumir bastante memoria; conviene ejecutarlas por separado del emulador en entornos limitados.

El verificador de audio permite indicar SDK, maestros y directorios de salida:

```sh
python3 tools/audio/verify.py \
  --sdk /ruta/joengine-2026.3 \
  --captures /ruta/capturas-r04/audio \
  --build build/audio-check \
  --output build/audio-check-report
```

Un ensayo nativo con audio y comprobaciones de vídeo/caché se inicia con:

```sh
python3 tools/run_mednafen.py \
  --runtime /ruta/mednafen/AppDir \
  --bios /ruta/mpr-17933.bin \
  --cue build/r06/CNINJA_R06.cue \
  --elf build/r06/CNINJA_R06.elf \
  --output build/r06-native \
  --seconds 240 --fast-forward 8 --retain-every 10 \
  --play --stop-tick 1201 --record-audio \
  --require-clean-video --require-clean-audio --require-fx-cache
```

`--runtime` espera la distribución de Mednafen compatible con el lanzador, no un ejecutable suelto. El multiplicador de avance rápido no representa la velocidad del juego en Saturn. La comparación de audio y los diagnósticos específicos de fallo necesitan además sus propios validadores.

## 5. Análisis con Ghidra

```sh
python3 tools/ghidra/run_analysis.py \
  --ghidra-dir /ruta/ghidra_12.2_PUBLIC \
  --jdk-dir /ruta/jdk \
  --allow-superset-analysis \
  --output build/ghidra-r06
```

El directorio de salida debe ser nuevo. El perfil instalado incluye semántica 68040; la opción reconoce esa diferencia y el runner conserva su comprobación. Los resultados deben contrastarse con bytes originales y ejecución MC68000. [Alcance del análisis](../evidence/r06/ghidra/README.md)

## Empaquetado

`tools/package_r06.py` exige recibos y resultados de integración, escena, imagen congelada, audio y arranque final vinculados a los archivos exactos. Parte de esa evidencia temporal se perdió durante el reinicio del entorno y debe regenerarse. El script se conserva para completar la entrega, pero este repositorio no afirma que exista un paquete R06 aceptado. [Estado y pendientes](STATUS_R06.md)

Ese empaquetador histórico exige el catálogo R06 de 54 recursos y no es la puerta de publicación de R08. Los artefactos R08 se conservan como diagnósticos de desarrollo con sus propios manifiestos y límites de aceptación. [Estado de R08](STATUS_R08.md).
