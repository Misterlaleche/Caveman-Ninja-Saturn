# R06: análisis Ghidra nuevo, con alcance explícito

## Estado

Se ejecutó realmente Ghidra 12.2 headless sobre la ROM original de 786.432 bytes, SHA-256 `b5653f72c96fab80e44f6b2c12eb93bed63b9a1386c32a4f7d732fbbaac578a1`. La ejecución nueva aceptada terminó con código 0 en 22,555 segundos, conservó la ROM y exportó 566 funciones y 21.522 instrucciones inferidas. Proyecto temporal: `/tmp/cninja_r06_ghidra_final`.

**El perfil disponible es un superset 68040, no un decoder MC68000 exacto.** El identificador `68000:BE:32:default` enlaza en `68000.ldefs` con la descripción `Motorola 32-bit 68040` y `68040.sla`. Los demás perfiles instalados son MC68030, MC68020, Coldfire y CPU32; no se inventó ni renombró un perfil MC68000. La carencia coincide con la petición oficial de un perfil separado, [Ghidra issue 230](https://github.com/NationalSecurityAgency/ghidra/issues/230).

El primer análisis se conserva y se clasifica en [invalid_for_exact_mc68000](invalid_for_exact_mc68000): fue una ejecución real, pero no debe aceptarse como disassembly exacto de MC68000. Su proyecto original está en `/tmp/cninja_r06_ghidra`.

## Control de procedencia y discrepancia comprobada

`tools/ghidra/run_analysis.py` requiere ahora `--allow-superset-analysis`. Antes de ejecutar, valida ID, CPU declarada, endian, tamaño, variante, SLA, processor spec y compiler spec; guarda hashes de esos archivos. Rechaza un descriptor inesperado o una ejecución sin esa aceptación, sin crear ni reutilizar una carpeta de evidencia.

La aceptación no oculta el problema: se importa un binario separado de seis bytes `66ff 4e71 4e75` y se ejecuta además el intérprete MC68000 del proyecto sobre esos mismos bytes. Con BNE no tomado:

| Observación | Resultado |
|---|---|
| Ghidra 68040 | BNE.l ocupa 6 bytes; incorpora NOP/RTS como desplazamiento |
| Intérprete MC68000 | BNE ocupa 2 bytes; PC posterior `0x000102` |
| Siguiente paso MC68000 | Ejecuta el NOP; PC `0x000104`; ninguna excepción |

La comparación, comandos, hashes del intérprete y fuentes de prueba quedan en [processor_probe/comparison.json](processor_probe/comparison.json) y también dentro del manifiesto principal. Esta prueba demuestra una discrepancia concreta; **no valida toda la ISA, excepciones, temporización ni el pseudocódigo**.

## Evidencia exportada

| Archivo/rango | Utilidad y límites |
|---|---|
| `range_000440_000570.asm` | Rutinas vecinas de mapas/copia; verificar sus límites con ejecución |
| `range_000800_000b80.hex` | Bytes exactos de tablas y registros de inicialización; los destinos de `0x8d0`, incluidos `0x994`, `0x9c6` y `0x9f8`, son datos y no se sembraron como funciones |
| `range_0016b0_001cc0.asm` | Loader, dispatcher e introducción recuperados desde la pasada de vectores |
| `range_033a00_033ce0.asm` | Escrituras de selector/ronda, temporizador de salida y proximidad en `0x33c74` |
| `directed/range_001bba_001fc0.asm` | Introducciones `0x1bba`, `0x1d5c`, `0x1e74`, verificadas contra punteros originales de tabla `0x1ae0` |
| `directed/range_003100_003360.asm` | Scan `0x315a` y montaje de sprites `0x326a`, con bucles `0x3294` y `0x32f0` |
| `directed/range_033662_0336ac.asm` | Dispatcher de objetos cuyo tipo se lee en `A0+2` |
| `directed/object_ca_states.tsv` | Entradas de estado del tipo `0xca`, derivadas de las instrucciones BRA.w originales |
| `directed/range_01cfa2_01d900.asm` | Objeto `0xca`; contiene ramas `66ff/67ff` mal interpretadas por el superset: conservar la advertencia y arbitrar con bytes/intérprete |

La tabla de objetos `0x336ac + 0xca*4 = 0x339d4` contiene exactamente `0x1cfa2`. Su byte de estado en `A0+0x50` selecciona saltos desde `0x1d03c`. El helper `0x1d736` usa la tabla de bytes en `0x1d732`. Estas asociaciones de bytes no constituyen por sí mismas evidencia de que un jefe haya muerto o de que se haya creado una salida.

Ghidra no pudo decompilar el estado `0x1d422`; [directed/decompilation.tsv](directed/decompilation.tsv) lo conserva como `false` con el error. Otras funciones pueden estar marcadas `true` y aun contener advertencias o flujo incompleto. La autoridad para cualquier bloque nativo sigue siendo su firma de ROM y una comparación independiente del estado completo con el intérprete MC68000.

## Reproducción

```sh
python3 tools/ghidra/run_analysis.py \
  --ghidra-dir /ruta/ghidra_12.2_PUBLIC \
  --jdk-dir /ruta/jdk-25.0.5.1+2 \
  --analysis-seconds 120 \
  --allow-superset-analysis \
  --output /tmp/cninja_r06_ghidra_nuevo

python3 evidence/r06/ghidra/export_phase_evidence.py \
  --analysis-output /tmp/cninja_r06_ghidra_nuevo \
  --ghidra-dir /ruta/ghidra_12.2_PUBLIC \
  --jdk-dir /ruta/jdk-25.0.5.1+2
```

El primer comando nunca reutiliza una carpeta previa. El segundo abre el proyecto con `-readOnly -noanalysis`; las semillas dirigidas modifican solo el análisis temporal y Ghidra descarta los cambios al cerrar. Las fuentes Java, semillas, comandos y hashes quedan junto a los informes. El listing íntegro nuevo está en `/tmp/cninja_r06_ghidra_final/phase_full/original_rom.asm`.

## Verificación del cambio de herramienta

- [guard_red.log](guard_red.log): las pruebas detectaron que el runner anterior aceptaba el superset sin reconocimiento y no validaba su enlace de lenguaje.
- [guard_green.log](guard_green.log): guardas locales correctas; integración real separada.
- [guard_real.log](guard_real.log): las cuatro pruebas focales pasan, incluida Ghidra real más intérprete MC68000; 7,339 segundos.
- [full_suite.log](full_suite.log): `make test`, 98 pruebas Python correctas, una integración opcional omitida en esta invocación y ya ejecutada en la anterior; cadence correcto y 107 comprobaciones del board sin fallos.

No se modificó la ROM, la instalación de Ghidra, el SDK ni el intérprete para obtener estos resultados.
