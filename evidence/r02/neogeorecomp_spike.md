# Prueba aislada neogeorecomp: 68000 → C → objeto SH-2

Fecha: 2026-11-27. Resultado: **la ruta de compilación funciona para ocho instrucciones sintéticas**. El C emitido por el código de neogeorecomp compiló con GCC 8.2.0 para SH-2 y, al ejecutarlo en el host, coincidió con Rocket 68 en los 64 casos acotados de esta prueba.

No se modificó producción ni se tradujo la ROM de Caveman Ninja. Los ejemplos representan clases de operaciones relevantes para el port, sin afirmar cobertura del programa real.

## Fuente y licencia

Repositorio: [sp00nznet/neogeorecomp](https://github.com/sp00nznet/neogeorecomp), revisión fija [af96b2b4b39b42b392b17bcaa6a74a5f27088202](https://github.com/sp00nznet/neogeorecomp/commit/af96b2b4b39b42b392b17bcaa6a74a5f27088202), commit de 2026-10-21. Se leyó [LICENSE](https://github.com/sp00nznet/neogeorecomp/blob/af96b2b4b39b42b392b17bcaa6a74a5f27088202/LICENSE): MIT, copyright 2026 sp00nznet.

Se conservaron sin modificar siete archivos de fuente y su licencia en experiments/neogeorecomp/vendor/. El script verifica la identidad de cada archivo contra su Git blob SHA obtenido por el conector y registra también SHA-256 en neogeorecomp_spike.json. Los ocho archivos, incluida la licencia, superaron esa comprobación.

Los componentes usados son tools/m68krecomp/decode.c, decode.h, emit.c y recomp.h, más include/neogeorecomp/cpu.h y bus.h. Se inspeccionó y conservó include/neogeorecomp/recomp.h, pero no se incluyó en la compilación: su entrada de aplicación requiere neogeo.h y no hace falta para rc_emit_insn. No se importó Musashi, el dispatcher, el cargador de ROM ni el runtime de la placa Neo Geo.

La referencia host es el núcleo Rocket 68 ya existente en src/core. Se leyó su licencia MIT, copyright 2025 Hassan Abedi. Sus seis unidades C, las cabeceras utilizadas y la licencia quedan identificadas por SHA-256 en la evidencia JSON.

## Qué hace la prueba

emit_fixture.c llama las APIs reales m68k_decode y rc_emit_insn. Genera una función por instrucción y devuelve el control fuera de la función en cada salto. El código original del decodificador, emisor y helpers permanece intacto.

rc_base_cycles es exclusivamente una lista de los ocho opcodes aceptados; aborta ante cualquier otro. Sus costes se referencian al Rocket 68 local. BNE y DBRA conservan los ajustes de camino del emisor original. La coincidencia de ciclos se presenta como **calibración de esa lista**, no como validación independiente de tiempos ni implementación general del 68000.

| Caso sintético | Codificación | Variantes | Resultado semántico host | Ciclos de referencia observados |
| --- | --- | ---: | --- | ---: |
| MOVEQ #-1,D0 | 70ff | 8 | Coincide | 4 |
| ADDQ.W #1,D0 | 5240 | 8 | Coincide | 4 |
| MOVE.W (A0)+,D0 | 3018 | 8 | Coincide | 8 |
| MOVE.W D0,(A1) | 3280 | 8 | Coincide | 8 |
| MOVE.W (0x1bc000).L,D0 | 3039 001b c000 | 8 | Coincide | 16 |
| MOVE.W D0,(0x1bc0a8).L | 33c0 001b c0a8 | 8 | Coincide | 16 |
| BNE.S | 6602 | 8 | Coincide en ambos caminos | 8–10 |
| DBRA D0 | 51c8 fffe | 8 | Coincide, incluyendo expiración | 10–14 |

Se compararon los ocho Dn, los ocho An, SR/banderas, PC, STOP, memoria completa de la prueba y eventos de bus. Los valores incluyen cero, límites con signo, valores de todo unos y distintos CCR. Resultado: 64 casos, 0 discrepancias semánticas y 0 discrepancias de calibración de ciclos.

Los accesos MMIO utilizan callbacks simulados con respuesta y contadores de efectos laterales: 8 lecturas y 8 escrituras. Se comprobó igualdad del tipo, ancho, dirección, valor y orden de eventos. **No se implementó ni verificó DECO104**; se verificó que estas dos formas de instrucción mantienen sus accesos a través de callbacks.

## Compilación e inspección real del objeto

Compilador: sh-none-elf-gcc-8.2.0 (GCC) 8.2.0. Opciones: -m2 -mb -O2 -std=c11 -ffreestanding -fno-common -fno-builtin, con la cabecera vendorizada como include. No se utilizó LTO.

| Propiedad verificada | Resultado |
| --- | --- |
| Archivo | experiments/neogeorecomp/build/generated_sh2.o |
| Clase | ELF32 |
| Orden de bytes | Big endian |
| Tipo | ET_REL, objeto relocatable |
| Máquina | EM_SH (42), Renesas / SuperH |
| Flags ELF | 0x2, sh2 |
| Tamaño del archivo objeto | 2.772 bytes |
| Secciones ejecutables | 1.084 bytes |
| Total de secciones asignables | 1.116 bytes |
| SHA-256 del objeto | a84d3afcd476131937c9a41597c05b0089c3137ae719a3f96638b901d1c62933 |

readelf y el análisis del encabezado ELF confirman la arquitectura. La compilación SH-2 no produjo mensajes en stderr. La compilación host tiene advertencias de indentación en el decodificador upstream y una en el comparador; todos los comandos terminaron con código 0. Los logs íntegros quedan en experiments/neogeorecomp/build/.

El objeto conserva referencias externas a ng_cpu, ng_cycles, ng_icount, ng_rmap, ng_wmap, ng_r16_slow y ng_w16_slow. Por tanto, todavía necesita que un runtime suministre esos contratos. Esto fundamenta reutilizar el **emisor** y adaptar el **runtime de nuestro port**, no importar la ejecución de Neo Geo.

## Límites que siguen abiertos

- No se ejecutó código SH-2, no se enlazó un programa para Saturn y no se generó una ISO.
- La comparación semántica ejecuta el C en el host. No comprueba errores dependientes de ejecución en SH-2.
- No se probaron IRQ, RTE, excepciones, accesos impares, código mutable, handoff entre intérprete y AOT ni scheduler. Los saltos de esta prueba salen de la función; no ejercitan el mecanismo de polling de back-edges del emisor.
- No se tradujo ninguna parte de la ROM real ni se midió la cobertura de destinos indirectos.
- La interfaz de ciclos/contador de instrucciones de 64 bits y las tablas de páginas upstream permanecen en el C emitido; habrá que valorar su coste al adaptar el runtime.
- No se midieron velocidad, FPS ni expansión de código para los 768 KiB del programa. El tamaño de estas ocho funciones no permite extrapolar el tamaño del port.

El conjunto del experimento ocupa aproximadamente 209 KB, muy por debajo del límite de 5 MB. El informe y el recibo JSON están en evidence/r02/.

## Reproducción

Desde la raíz cninja_saturn:

```bash
python experiments/neogeorecomp/run_spike.py /ruta/Compiler/LINUX
```

Sin argumento usa la ruta de GCC proporcionada para esta sesión. Se necesitan Python, un compilador C host, readelf y el núcleo src/core de esta revisión. Todos los ejecutables, temporales, fuentes generadas y logs se escriben bajo experiments/neogeorecomp/; el recibo se escribe en evidence/r02/neogeorecomp_spike.json.

Los argumentos exactos de cada comando, el hash del compilador y las fuentes de referencia están en el recibo. El script vuelve a comprobar el origen de cada fuente upstream antes de construir.

## Hashes de las fuentes propias de la prueba

| Archivo, relativo a experiments/neogeorecomp/ | SHA-256 |
| --- | --- |
| samples.h | 9806523c4c43ba3cf2dfe56e198ed81357f41ef3753f5db304c0c39cf4c8ecf0 |
| emit_fixture.c | 29ea310e0e9dc6a1d9dfa77e501fe43098dd9066e1a2e36787f2f8e43e59a8b3 |
| compare_host.c | dcfa24b61c4fbec71e03b993ca772f64c9bb21bb2688129ccd300efe290e72b3 |
| run_spike.py | c17987e643c577f7f2683a61564b9a326b3ed2a1a9320819dd9b357696fffa11 |
| generated_cases.c | 828c69a12df474bbd2db52fde74fd54bd515738cbe0d06bd22ca34abd4703833 |
| upstream_files.json | 7f2aa06cddd799993a0ce28f4877e88e69eebc8dd3368d23ac34f3724ecc3020 |
