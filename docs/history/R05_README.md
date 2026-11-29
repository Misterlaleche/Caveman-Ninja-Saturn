# Caveman Ninja para Sega Saturn · R05

Adaptación de **Caveman Ninja, World ver. 4**, para Saturn a **320 × 240 NTSC** con Jo Engine 2026.3. El disco jugable ocupa **23,11 MB**, frente a 72,67 MB en R04. Conserva el programa 68000, los 32.768 identificadores gráficos originales, las doce capturas musicales completas y los veinte efectos de R04. La velocidad sigue siendo insuficiente para jugar con normalidad.

## Jugar

Extrae el ZIP **Jugable** y abre **CNINJA_R05.cue** en el emulador de Saturn. Mantén `CNINJA_R05.bin` en la misma carpeta. Las pruebas utilizan Mednafen 1.32.1 con cachés completas de SH-2 y sin cartucho de RAM. La BIOS se aporta por separado. La validación en consola física sigue pendiente.

| Mando Saturn | Acción |
|---|---|
| Cruceta | Moverse |
| A | Atacar |
| B | Saltar |
| C | Introducir moneda |
| Start | Empezar o continuar |

Ambos puertos tienen la misma asignación. Pulsa **C** y luego **Start**. Con la cadencia actual conviene mantener cada botón hasta que el juego registre la entrada.

## Qué cambia

- **Disco.** Las doce músicas pasan a WAV IMA ADPCM mono de 22.050 Hz. Los veinte efectos mantienen sus archivos PCM originales de R04, byte por byte. El contenido sonoro baja de **58.185.315 a 15.027.009 bytes**. [Catálogo y tamaños](data/audio/manifest.json)
- **Fases.** Una partida reproducible en el ejecutor de placa del ordenador llegó desde el arranque a la **segunda ronda** con dos mandos y monedas. El cargador original cambió de escena en el tick **9.149**. El estado posterior de la cascada y el puente, congelado por separado en Saturn emulada, coincidió en los **76.800 píxeles** de la salida de vídeo. [Recorrido y entradas](evidence/r05/phases/campaign.md) · [Imagen capturada en Mednafen](evidence/r05/phases/round2_fixture/comparison/native_viewport.png)
- **Rutinas.** R05 ejecuta en SH-2 el llenado original de mapas y tablas de scroll, y la copia por franjas que anima fondos de escenas posteriores. También acelera la lectura de instrucciones de la ROM y parte de la ordenación original de objetos. La prueba aislada de CPU redujo la lógica de **361,74 a 327,85 ms por actualización**. [Estado y alcance de las mediciones](STATUS.md)

La ventana arcade ocupa los 256 × 240 píxeles centrales. Los 32 píxeles adicionales de cada lado muestran el mapa preparado por el juego cuando existe. La cámara y las colisiones siguen las coordenadas originales. Continúan pendientes una partida completa, varios modos gráficos y parte del sonido.

## Reconstruir el disco

El ZIP **Fuentes** incluye el programa preparado en `data/regions/maincpu.bin`, todos los gráficos en `data/graphics/GRAPH.BIN`, los 32 archivos de `data/audio/disc/`, el código y los informes de esta entrega. Para reconstruir la imagen en Linux se necesita Python 3, el archivo del SDK **Jo Engine 2026.3** con GCC SH-2 y `genisoimage` o `mkisofs` en el PATH. Desde la raíz del paquete:

```sh
python3 tools/build_saturn.py \
  --sdk-zip /ruta/joengine-2026.3.zip \
  --program data/regions/maincpu.bin \
  --stream-assets data/graphics/GRAPH.BIN \
  --audio-dir data/audio/disc --music-buffer 262144 \
  --fast-polls --native-blocks --slice-exec \
  --revision R05 --output build/reconstruido --disc
```

El constructor verifica el SDK, los segmentos del ejecutable y los archivos que vuelve a leer de la imagen. Genera el BIN/CUE y `build_receipt.json` en el directorio de salida. Para herramientas de imagen instaladas fuera del PATH, añade `--iso-tool /ruta/genisoimage`.

La reconstrucción usa los recursos preparados incluidos. Para regenerar las conversiones desde el material arcade se necesitan las importaciones originales y los maestros de audio que se conservan por separado. El paquete compacto incluye evidencia seleccionada de R05 y el historial Git en `SOURCE_HISTORY.bundle`; las grabaciones históricas completas, las instalaciones del SDK/emulador y la BIOS se distribuyen por separado o las aporta el usuario. [Resultados, límites e identidad de la imagen](STATUS.md) · [Atribuciones y licencias](THIRD_PARTY.md)
