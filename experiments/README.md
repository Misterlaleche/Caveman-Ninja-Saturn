# Caveman Ninja: repositorios 68000 → SH-2 y prueba de viabilidad

Consulta y verificación: 27 de noviembre de 2026.

## Resultado de la búsqueda

**Revisión tras incorporar nuestro WrestleFest:** [Misterlaleche/WWF-WrestleFest-Saturn](https://github.com/Misterlaleche/WWF-WrestleFest-Saturn), commit `cda2354e68c6034f90b2f3c828bf72f38de40d01`, es la referencia principal para la infraestructura Saturn y las rutinas nativas reconstruidas. Fue una omisión de la búsqueda inicial. Se conserva el interés de neogeorecomp como emisor automático experimental. La placa DECO104, las IRQ y el renderer propios de Caveman Ninja siguen siendo la base de integración. Véase `evidence/r02/wrestlefest_reuse.md`.

La ruta pública más útil encontrada es **68000 → C/C++ → GCC para SH-2**. En los repositorios examinados no se verificó un traductor listo que reciba Caveman Ninja y produzca directamente un port Saturn terminado.

La selección para el primer experimento es el **decodificador y emisor C de neogeorecomp**, con licencia MIT, revisión `af96b2b4b39b42b392b17bcaa6a74a5f27088202`. El runtime Neo Geo completo no es adecuado para importarlo intacto: sólo sus tres tablas de punteros de despacho sumarían 4,25 MiB en un destino de 32 bits. El proyecto Saturn necesita su propio despacho compacto, mapa de memoria, DECO104 y control de interrupciones.

| Repositorio | Componente útil | Adaptación principal |
| --- | --- | --- |
| [sp00nznet/neogeorecomp](https://github.com/sp00nznet/neogeorecomp) | `tools/m68krecomp/decode.c`, `emit.c`: 68000 → C | Integración con el runtime de Caveman Ninja y límites de tiempo/memoria Saturn |
| [mstan/m68k-recomp-core](https://github.com/mstan/m68k-recomp-core) | Frontend compartido y emisión C de operaciones 68000 | Política de descubrimiento, bus, scheduler y excepciones; revisar `LICENSE-SCOPE.md` |
| [YuutaTsubasa/ChaotixRecompiled](https://github.com/YuutaTsubasa/ChaotixRecompiled) | `tools/recompiler/emit_m68k.cpp`: 68000 → C++ | Separar hooks y supuestos de 32X/Chaotix; comprobar IRQ y excepciones |
| [OriginalSwayze/beyond-oasis-recomp](https://github.com/OriginalSwayze/beyond-oasis-recomp) | `tools/recomp.mjs`, `tools/lib/codegen.mjs`: 68000 → C | Separar configuración y parches del juego; conservar fallback de instrucciones no cubiertas |

El conjunto actual de m68k-recomp-core se clasifica como PolyForm Noncommercial. Su autor añade una concesión MIT para las contribuciones cuyos derechos posee; esa concesión no convierte automáticamente todas las contribuciones de terceros en MIT. Los otros tres candidatos anteriores tienen MIT en los archivos de licencia inspeccionados.

FAME SH-4, conservado en [Gens4All](https://github.com/0skarzer0/gens4all-naomi), proporciona el generador de un intérprete 68000 en ensamblador SuperH4. Requiere adaptar instrucciones y endianness a SH-2. FAME/C y C68K son intérpretes C; Cyclone genera ensamblador ARM32. SaturnRecomp, saturnkit y saturn-recomp estudian o traducen el SH-2 hacia un host; no ofrecen la dirección que se busca aquí. El catálogo JSON y los informes incluyen revisiones, rutas y límites concretos.

## Prueba ejecutada

Se tomaron los archivos upstream mínimos, sin modificar su contenido, y se construyó un adaptador aislado en `experiments/neogeorecomp/`.

- Ocho codificaciones sintéticas: MOVEQ, ADDQ.W, lectura y escritura de RAM, lectura y escritura MMIO simulada, BNE y DBRA.
- El emisor real generó `generated_cases.c`.
- GCC 8.2.0 con `-m2 -mb -O2` produjo un objeto ELF32 SuperH big-endian.
- Objeto: 2.772 bytes; sección ejecutable: 1.084 bytes; secciones asignables: 1.116 bytes.
- Comparación en el host con el núcleo Rocket68 actual: 64 casos, cero diferencias en registros, SR, PC, memoria y eventos MMIO de la prueba.
- La tabla mínima de ciclos del adaptador sólo cubre esas ocho codificaciones y está calibrada al núcleo actual. La coincidencia no constituye una validación independiente de los tiempos del 68000.

El objeto es relocatable: conserva símbolos externos para contexto CPU, reloj y callbacks. **No se ejecutó en SH-2, no se enlazó en una imagen Saturn y no mide FPS.** Tampoco se probaron IRQ, RTE, errores de bus/dirección, todos los opcodes ni bloques de la ROM del juego. El bus MMIO de la prueba es sintético y no implementa DECO104.

Los hashes de los archivos upstream se verificaron contra sus identificadores Git. La prueba se repitió desde el agente principal con código de salida cero antes de preparar este paquete.

## Reproducción

El paquete conserva la estructura de directorios necesaria e incluye el núcleo de referencia Rocket68 y las licencias. Se necesita Python 3, un compilador C del host, `readelf` y la distribución del compilador SH-2 GCC 8.2.0 empleada por el SDK; el compilador no se incluye.

Desde el directorio raíz del paquete:

```bash
python3 experiments/neogeorecomp/run_spike.py /ruta/Compiler/LINUX
```

El argumento debe señalar un directorio que contenga `bin/sh-none-elf-gcc-8.2.0`, `libexec/gcc/sh-none-elf/8.2.0` y las bibliotecas correspondientes. Los resultados se escriben en `evidence/r02/neogeorecomp_spike.json`; los logs están en `experiments/neogeorecomp/build/`.

## Contenido

- `evidence/r02/wrestlefest_reuse.md`: revisión de nuestro port WWF, componentes reutilizables y prioridad corregida.
- `evidence/r02/github_catalog.json`: candidatos, dirección real, revisión, licencia y razones de selección.
- `evidence/r02/recompiler_research.md`: investigación de los proyectos Saturn/32X.
- `evidence/r02/m68k_sh_cores.md`: FAME, FAME/C, C68K y Cyclone.
- `evidence/r02/neogeorecomp_runtime_review.md`: revisión de memoria, bus, orden de accesos e interrupciones del runtime candidato.
- `evidence/r02/neogeorecomp_spike.json` y su informe: resultados acotados del experimento.
- `evidence/r02/audio_recon.md`: reconocimiento de la tarea de música/efectos, sin integración de audio completada.
- `experiments/neogeorecomp/`: fuentes mínimas, adaptador, código generado, objeto y logs.
- `src/core/`: referencia Rocket68 con su licencia.
- `evidence/release/performance_windows.json`: medición R01 previa, aportada como contexto; no es una medida del candidato.
- `SHA256SUMS.json`: hashes del contenido del paquete.

## Consecuencia para la siguiente mejora

El siguiente ensayo relevante debe traducir bloques reales frecuentes de Caveman Ninja y medirlos con el mismo mapa DECO104, las mismas IRQ y el mismo presupuesto de ciclos. Debe comprobarse tanto la equivalencia del estado como el tamaño enlazado y el tiempo emulado de Saturn. Sólo esa integración permitirá atribuir una mejora de velocidad al cambio.

La música y los efectos pertenecen al sistema sonoro original HuC6280/Yamaha/OKI. La conversión del 68000 principal no los produce por sí sola. El informe de audio identifica herramientas reutilizables y una ruta de evaluación CDDA/SCSP; todavía faltan capturas CNinja verificadas y reproducción en el port.

Este paquete es investigación y una prueba técnica; no contiene una nueva versión jugable de Caveman Ninja ni una imagen BIN/CUE.
