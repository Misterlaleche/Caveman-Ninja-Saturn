# Núcleos 68000 en SH-2: evidencia y evaluación práctica

Fecha de consulta: 2026-11-27. Investigación de fuentes primarias públicas. No se ha compilado ningún núcleo ni se han editado fuentes del proyecto.

## Conclusión

No encontré un núcleo público ya terminado que traduzca programas 68000 a SH-2 de Saturn, ni evidencia de un port SH-2 de FAME listo para integrar. Esto describe los repositorios y búsquedas examinados, no prueba que nunca haya existido uno.

Las opciones concretas son:

1. **C68K o FAME/C:** intérpretes C que se podrían adaptar y compilar para SH-2; útiles como experimento controlado contra el intérprete actual, sin evidencia de que por sí solos recuperen el rendimiento necesario.
2. **FAME SH-4:** existe un emisor C completo del intérprete en ensamblador SuperH. Es la referencia más próxima a una implementación manual para SH-2, pero requiere un port real de instrucciones y orden de bytes. No es un recompilador AOT del programa del juego.
3. **Cyclone:** intérprete ARM32 generado por un programa C++; no ejecutable en SH-2. Sirve como referencia de diseño, no como sustitución directa.

No se han usado resultados de PC, Dreamcast, PSP ni otro dispositivo para predecir actualizaciones/s en Saturn.

## Resumen de candidatos

| Candidato y ruta | Qué ejecuta / destino real | Encaje en Saturn SH-2 | Licencia observada |
|---|---|---|---|
| [FAME/C de PicoDrive](https://github.com/notaz/picodrive/tree/26ecb2b6358fefba24e3d68b9eb2efba7f10d5ee/cpu/fame), `famec.c`, `famec_opcodes.h`, `fame.h` | Intérprete 68000 escrito en C; no emite SH-2 | Adaptable a un compilador SH-2, con trabajo de integración y medición. La copia actual está especializada para PicoDrive | `COPYING` de PicoDrive usa los términos antiguos de MAME, con restricción comercial. `fame.h` remite además a `fame.html`, que conserva condiciones específicas de FAME. No etiquetar automáticamente este conjunto como MIT ni como GPL sin resolver esos textos |
| [C68K de Yabause](https://github.com/Yabause/yabause/tree/7e38821dbac265490f115e163c523a939acda759/yabause/src/c68k), `c68kexec.c`, `c68k.h`, `c68kmac.inc`, `gen68k.c` | Intérprete 68000 escrito en C; `gen68k` genera sus manejadores de instrucciones en C | Candidato portable. Yabause emula una Saturn; su presencia allí no demuestra ejecución sobre el SH-2 físico | Cabeceras de los archivos: GPL versión 2 o posterior |
| [FAME SH-4 conservado en Gens4All](https://github.com/0skarzer0/gens4all-naomi/tree/12e7ddac184e99c62deaf9d60ada3301098c04e3/gens4all/src/cpu/m68k/fame), `src/famesh4.c` | Generador C de un intérprete 68000 en ensamblador SH-4 para Dreamcast | Base para escribir/adaptar un intérprete SH-2; **no compila sin cambios para SH-2** | Documentación FAME incluida: redistribución sin modificar, gratuidad, crédito, contacto para uso comercial. No encontré una licencia permisiva moderna adicional para el emisor |
| [Cyclone](https://github.com/notaz/cyclone68000/tree/fe89d4e2fb7b876ec71d7a8ce66affbbdf91104d), `Main.cpp`, `Ea.cpp`, `Op*.cpp`, `Cyclone.txt` | Generador C++ de un intérprete 68000 en ensamblador ARM de 32 bits | Sin backend SH-2 observado. Portarlo supone reescribir la emisión y decisiones dependientes de ARM | Elección entre GPL-2.0 y licencia antigua de MAME, según `License.txt` / `Cyclone.txt` |

## FAME SH-4: existe el emisor, pero faltan piezas específicas de SH-2

La fuente más útil es [`src/famesh4.c`](https://github.com/0skarzer0/gens4all-naomi/blob/12e7ddac184e99c62deaf9d60ada3301098c04e3/gens4all/src/cpu/m68k/fame/src/famesh4.c). Su cabecera identifica un emulador 68000 para SuperH4/Dreamcast y un emisor GAS; versión 2.1, 23 de marzo de 2007. El [`Makefile`](https://github.com/0skarzer0/gens4all-naomi/blob/12e7ddac184e99c62deaf9d60ada3301098c04e3/gens4all/src/cpu/m68k/fame/Makefile) construye los emisores SH-4 y x86 y ofrece una variante C llamada `indepent`. El emisor necesita GLib en la máquina que genera el código; esto no implica llevar GLib a Saturn.

Es **un generador del intérprete completo**: emite manejadores para las formas de instrucciones, un bucle de lectura/decodificación y tabla de saltos. No toma el ROM de Caveman Ninja para descubrir su flujo y compilar sus bloques. Que la salida sea ensamblador nativo no lo convierte en AOT del juego.

Obstáculos verificados en el propio emisor:

- Emite `SHLD` y `SHAD` en desplazamientos dinámicos, selección de bancos y gestión de interrupciones; también emite `PREF`. El [manual original Hitachi del ensamblador SuperH, tabla 3-7, página impresa 76 / página PDF 83](https://antime.kapsi.fi/sega/files/e702090_superh.pdf) los enumera como instrucciones añadidas por SH-3 sobre SH-2. Requieren secuencias equivalentes o supresión justificada al portar.
- Las funciones `reg2sh`, `sh2reg` y variantes escriben/leen partes byte y word de registros desde offsets propios de la representación little-endian. `gen_rbw_handlers` incluye inversión del bit bajo de la dirección para acceder a bytes. La gestión de IRQ accede al byte alto de SR mediante `+1`. Es necesario revisar **todo el contrato de orden de bytes**, tanto memoria emulada como estructura de registros, para el SH-2 big-endian de Saturn.
- Los registros R6/R7/R8/R9 mantienen PC, ciclos y flags; R10–R14 sirven al bucle, bancos, tabla y registro 68000. Es una referencia concreta de asignación de registros y dispatch, pero adaptar estas decisiones necesita verificar preservación de registros y coste real de callbacks en el ABI elegido.
- No se observó un modo `sh2` en el Makefile ni en la familia de fuentes (`famesh4.c`, `famex86.c`, `famec.c`). No confundir nombres de funciones como `sh2reg` con un backend SH-2: aquí significan transferir un registro SuperH al contexto 68k.

Como comprobación independiente, [`emufreak/uae4all/src/m68k/fame/fame.s`](https://github.com/emufreak/uae4all/blob/d3abc1ddffc5d537b10d0c3c6a1c3a0eef7fc8a8/src/m68k/fame/fame.s) es salida generada que declara FAME SH4 2.1. Inspeccioné el blob completo y encontré `SHLD`, `SHAD` y `PREF`. No se debe atribuir la incompatibilidad a uso de FPU: esta copia inspeccionada no lo necesita; las incompatibilidades concretas halladas son las anteriores.

La documentación original [`fame.html`](https://github.com/0skarzer0/gens4all-naomi/blob/12e7ddac184e99c62deaf9d60ada3301098c04e3/gens4all/src/cpu/m68k/fame/docs/fame.html) dice x86 y SH-4/Dreamcast. Una conversación histórica de desarrolladores de Saturn en SegaXtreme, de 2007, plantea interés en portar FAME/FAZE; no presenta un port de FAME para Saturn terminado. Esa conversación no es necesaria para la conclusión técnica, que ya está en el código y manual.

**Evaluación:** si se decide invertir en un intérprete SH-2 en ensamblador, este emisor es una base más concreta que Cyclone ARM. No lo priorizaría antes de medir un cambio de núcleo C: es trabajo de arquitectura y corrección, y sigue pagando dispatch por instrucción.

## FAME/C y C68K: candidatos C y coste de sus tablas

### FAME/C de PicoDrive

La inspección de [`famec.c`](https://github.com/notaz/picodrive/blob/26ecb2b6358fefba24e3d68b9eb2efba7f10d5ee/cpu/fame/famec.c) muestra:

- `FAMEC_NO_GOTOS` está definido en esta revisión. `NEXT` obtiene el opcode y llama al manejador mediante puntero de función. Existe una rama alternativa con computed goto GNU.
- `JumpTable[0x10000]` guarda punteros a manejadores. Con punteros de 4 bytes son **262.144 bytes, 256 KiB**, además del código y contexto. Este es un cálculo del tamaño de la declaración, no una medida del binario enlazado.
- El código tiene control de ciclos, IRQ, trace y mapas de lectura de instrucciones. Es emulación de instrucciones en ejecución, no traducción estática del programa.
- `PICODRIVE_HACK`, temporización Cyclone, estados de inactividad específicos y la dependencia de `pico/pico_port.h` en [`fame.h`](https://github.com/notaz/picodrive/blob/26ecb2b6358fefba24e3d68b9eb2efba7f10d5ee/cpu/fame/fame.h) impiden tratar estos tres archivos como una biblioteca genérica independiente sin adaptación.

Cambiar a computed goto no convierte el núcleo en AOT ni garantiza una mejora en SH-2. La opción puede alterar las llamadas, uso de registros y tamaño del código; la decisión requiere medir la compilación para este destino.

### C68K

[`c68kexec.c`](https://github.com/Yabause/yabause/blob/7e38821dbac265490f115e163c523a939acda759/yabause/src/c68k/c68kexec.c) tiene una tabla explícita de 65.536 punteros en la configuración normal: también **256 KiB en un destino de 32 bits**. `C68K_NO_JUMP_TABLE` elige una rama `switch`; `C68K_CONST_JUMP_TABLE` cambia la forma de definir/inicializar la tabla. El compilador puede generar otras tablas para un switch, por lo que desactivar la declaración explícita no demuestra por sí solo un ahorro final de 256 KiB.

[`c68k.h`](https://github.com/Yabause/yabause/blob/7e38821dbac265490f115e163c523a939acda759/yabause/src/c68k/c68k.h) contiene selección de endianness y callbacks de memoria; usa bancos para fetch. El [`CMakeLists.txt`](https://github.com/Yabause/yabause/blob/7e38821dbac265490f115e163c523a939acda759/yabause/src/c68k/CMakeLists.txt) construye `gen68k` para producir `c68k_ini.inc` y `c68k_op*.inc`. Ese paso debe ejecutarse en el host de construcción, y después los archivos generados se compilan con el compilador SH-2. De nuevo, genera el intérprete, no una traducción de ROM.

Existe una extracción pequeña en [`carmiker/c68k`](https://github.com/carmiker/c68k/tree/30dc8d092d08f0229532f1af73eba11e26ca514a), sin frontend Saturn. La copia de Yabause proporciona la procedencia y licencia más claras. No hay evidencia en los archivos inspeccionados de que la extracción se haya probado en Saturn.

**Evaluación para memoria/caché:** 256 KiB de tabla es un coste relevante antes de contar el programa 68000, datos de juego y renderizador. La tabla completa no tiene por qué ser el conjunto activo de cada frame; no debe deducirse una tasa de fallos de caché sólo por su tamaño. Sí conviene examinar el mapa del enlazador, `.text/.data/.bss`, ubicación en las RAM de Saturn y patrones de opcodes. Una variante C más rápida en escritorio puede perder en SH-2 si aumenta llamadas indirectas, cargas del contexto o tamaño del código.

## Cyclone: la distinción exacta

[`Cyclone.txt`](https://github.com/notaz/cyclone68000/blob/fe89d4e2fb7b876ec71d7a8ce66affbbdf91104d/Cyclone.txt) declara un intérprete para ARM de 32 bits y describe su generador de todos los manejadores y tabla. La salida `Cyclone.s` / `Cyclone.asm` se ensambla con herramientas ARM. Los registros y flags están optimizados para ARM; algunas rutas usan directamente el orden de flags de ARM y memoria con bytes intercambiados.

La implementación no es un recompiler 68000→C portable ni ofrece un backend SuperH observado. Las fuentes C++ pertenecen al generador: compilar ese C++ con un compilador SH-2 no hace que el intérprete generado deje de ser ARM. La licencia permite elegir GPL-2.0 o los términos antiguos de MAME. La documentación declara emulación de trace y address errors, pero no de prefetch.

**Evaluación:** descartarlo como integración inmediata. Sólo reutilizar ideas de dispatch, mapas de memoria o generación si se emprende un backend nuevo.

## Decisión práctica para Caveman Ninja Saturn

La siguiente decisión razonable es comparar un núcleo C candidato con la ejecución actual manteniendo exactamente el mismo presupuesto de ciclos guest, mismos callbacks, escena e interrupciones. Registrar por separado tiempo CPU 68000, render y copia de datos; tamaño enlazado y RAM restante. Debe poder verificarse el estado 68000 al final de cada tramo para no aceptar velocidad lograda ejecutando menos lógica.

La medición R01 del proyecto en Mednafen, registrada en `evidence/release/performance_windows.json`, obtuvo 2.214593 actualizaciones/s en la ventana 604–1200. Es una medición previa bajo emulación, no un dato aportado por el usuario ni una medición en Saturn física. Ninguna fuente inspeccionada permite cuantificar cuánto mejorarían estos candidatos ese resultado. Estos núcleos pueden reducir un coste de interpretación, pero no sustituyen evidencia de que el coste CPU domina ni garantizan alcanzar la frecuencia original del juego. Para eliminar dispatch por instrucción hará falta una traducción de bloques/rutinas del programa o reemplazar rutinas de alto nivel, trabajo que queda fuera de estos intérpretes.

## Fuentes prioritarias y refs para la respuesta principal

Tres grupos de fuentes primarias suficientes para explicar las alternativas:

1. **FAME:** emisor [`famesh4.c`](https://github.com/0skarzer0/gens4all-naomi/blob/12e7ddac184e99c62deaf9d60ada3301098c04e3/gens4all/src/cpu/m68k/fame/src/famesh4.c) + [`famec.c`](https://github.com/notaz/picodrive/blob/26ecb2b6358fefba24e3d68b9eb2efba7f10d5ee/cpu/fame/famec.c), consultados completos mediante GitHub. El navegador de búsqueda devolvió `DisabledError` para esos archivos; usar los enlaces de fuente o repetir la lectura GitHub, no citar el resultado de error. El manual Hitachi `turn129669120view2` sí tiene ref web válido y tabla explícita sobre las extensiones de SH-3.
2. **C68K:** [`c68kexec.c`](https://github.com/Yabause/yabause/blob/7e38821dbac265490f115e163c523a939acda759/yabause/src/c68k/c68kexec.c) y [`c68k.h`](https://github.com/Yabause/yabause/blob/7e38821dbac265490f115e163c523a939acda759/yabause/src/c68k/c68k.h), consultados completos mediante GitHub. La raíz de Yabause tiene ref web `turn442493145view1`, pero sólo acredita que es un emulador de Saturn, no la estructura interna de C68K.
3. **Cyclone:** [`Cyclone.txt`](https://github.com/notaz/cyclone68000/blob/fe89d4e2fb7b876ec71d7a8ce66affbbdf91104d/Cyclone.txt), ref web `turn442493145view2`; raíz/licencia `turn504282624view2`. Son suficientes para ARM32, generador de intérprete y licencia.

Fuentes auxiliares verificadas: [`PicoDrive platform/base_readme.txt`](https://github.com/notaz/picodrive/blob/master/platform/base_readme.txt), ref `turn710658457search6`, confirma Cyclone en ARM32 o FAME/C para 68000 y SH-2 como CPU emulada para 32X; [`PicoDrive AUTHORS`](https://github.com/notaz/picodrive/blob/master/AUTHORS) identifica FAME/C como intérprete basado en C68K. La conversación histórica [FAME SH4 & x86 sources are out](https://segaxtreme.net/threads/fame-sh4-x86-sources-are-out.15189/), ref `turn504282624view3`, sólo ofrece contexto de interés en Saturn, no un resultado de port.

## Alcance negativo de búsqueda

Se comprobaron búsquedas web y repositorios GitHub para `m68k2sh2`, `68k2sh2`, `68000 SH2`, `m68k SH2`, FAME/C, C68K, FAME SH4 y Saturn. Se inspeccionó también el árbol de `vbt1/fba_saturn`: no apareció un núcleo 68000; referencias `m68k_com` correspondían a comunicación con el CPU de sonido físico y no a emulación 68000 sobre SH-2. No presentar ese repositorio como validación de FAME/C/C68K en Saturn. Se evitó investigar en paralelo los proyectos de AOT/PC asignados a otros agentes.
