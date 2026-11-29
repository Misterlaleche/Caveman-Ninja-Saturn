# R07: objetos inactivos y selector nativo

Evidencia del avance del 29 de noviembre de 2026. El resultado y sus límites
están en [STATUS_R07.md](../../../docs/STATUS_R07.md).

## Identidad y alcance

- Base R06: `ea0f98120016080a019f9383ae3a76be61432c84`.
- Implementación medida: commit local `726724a`; los hashes completos de sus
  entradas están en `source_checks.json` y en los recibos de compilación.
  [Restauración de los commits originales](../../../docs/history/R07_RESTORE.md).
- Referencia independiente R05:
  `031ddb488b03074e54d605021ba081696216123e`, restaurada del bundle público
  mediante [el procedimiento de historial](../../../docs/history/RESTORE.md).
- ROM principal: `b5653f72c96fab80e44f6b2c12eb93bed63b9a1386c32a4f7d732fbbaac578a1`.
- SDK Jo Engine 2026.3:
  `341209b0216f2e2247f26946a192cfe295d69a38df99c6639c86ee524eed5383`.
- Mednafen 1.32.1; misma BIOS MPR-17933, gráficos, 42 efectos y 12 músicas
  preparados. Los recursos se aportan por separado.

El ensayo nativo mide la combinación del nuevo bucle y el filtro de PC, con
entradas automáticas `play-v1`, entre los ticks 600 y 1.200. No mide cada cambio
por separado ni acredita rendimiento de toda la campaña. Los estados de los
dos puntos nativos son resúmenes FNV-1a de 32 bits; las pruebas largas del host
comparan SHA-256 de todos los estados completos serializados.

## Inventario

| Archivos | Contenido |
|---|---|
| `PROFILE.md`, `profiling_summary.json`, `profile2_*.tsv` | Perfil de instrucciones e iteraciones de la base R06. |
| `driver.c`, `*.instrumentation.diff`, `cycle_probe.*` | Instrumentación y medida de ciclos originales. |
| `*_selector_sh2.s`, `sh2_trial_*.diff` | Exploración previa del código SH-2. La propuesta de interrupciones del núcleo no se incorporó al avance. |
| `source_checks.json`, `full_suite.log`, `c_suite.log` | Hashes y resultados de las suites. |
| `object_scan_independent.json`, `r05_generic_scan.log`, `r07_native_scan.log` | Fixture nuevo comparado también contra R05 independiente. |
| `round3_equivalence.json`, `branch08_equivalence.json` | Comparación de cada tick de los recorridos de 42.000 y 23.000 ticks. |
| `native_comparison.json` | Identidad de entradas, deltas medidos y contadores finales. |
| `r06/`, `r07/` | Informes originales, recibos, comandos e instrumentación de las dos compilaciones de diagnóstico. |
| `review.md` | Revisión independiente del código y de la correspondencia de la evidencia. |

Las rutas absolutas de los informes son las del entorno de medición. Los
archivos de parche y ensamblador se conservan literalmente; algunos espacios
pertenecen al formato del diff o al ensamblador producido por el compilador.

## Repetir las comprobaciones

Desde la raíz del candidato, con las entradas privadas preparadas según
[BUILD.md](../../../docs/BUILD.md):

```bash
make test test-fast test-native test-r04 test-r05 test-r06 test-r07
python3 evidence/r06/phases/verify_tape.py \
  --baseline /ruta/al/r05-independiente \
  --tape evidence/r06/phases/campaign_round3_pads.bin \
  --out /ruta/de/salida/oracle-round3
python3 evidence/r06/phases/verify_tape.py \
  --baseline /ruta/al/r05-independiente \
  --tape evidence/r06/phases/campaign_branch08_pads.bin \
  --out /ruta/de/salida/oracle-branch08
```

Ejecutar por separado el siguiente ensayo para R06 y para el candidato,
cambiando `--source` y `--output`. Usar exactamente las mismas dependencias y
el `events.csv` del ejecutor genérico R06 con entradas `play-v1`:

```bash
python3 tools/benchmark/fixed_input.py \
  --source /ruta/al/codigo \
  --output /ruta/de/salida/benchmark \
  --sdk /ruta/joengine-2026.3 \
  --sdk-zip /ruta/joengine-2026.3.zip \
  --iso-tool /ruta/genisoimage \
  --runtime /ruta/Mednafen-AppDir \
  --bios /ruta/mpr-17933.bin \
  --stream-assets /ruta/al/codigo/data/graphics/GRAPH.BIN \
  --audio-dir /ruta/al/codigo/data/audio/disc \
  --host-events /ruta/referencia/events.csv \
  --seconds 360 --fast-forward 8 \
  --build-arg=--native-blocks --build-arg=--slice-exec \
  --build-arg=--revision --build-arg=R06 \
  --build-arg=--jobs --build-arg=1
```

El ejecutor prepara una copia instrumentada de `main.c`, conserva el resto de
las fuentes y los recursos, y comprueba que no cambien durante el ensayo. El
identificador R06 es intencionado para esta comparación. Ambos puntos deben
tener los resúmenes `f04ead09` y `5f56553d`, todas las comprobaciones deben pasar
y los tiempos deben proceder del reloj Saturn emulado.

## Conservación de los binarios

Las imágenes BIN/CUE, ELF/RAW/MAP y estados exactos de los dos ensayos se
guardaron en un paquete privado de evidencia nativa. El repositorio público
conserva [su tamaño, hash e inventario](native_archive.json), además de los
recibos. Las imágenes incluyen los recursos preparados
del juego y reproducen entradas automáticas de diagnóstico.
