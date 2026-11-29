# Reutilización de nuestro WWF WrestleFest Saturn en Caveman Ninja

Revisión de fuentes: 27 de noviembre de 2026. Repositorio: [Misterlaleche/WWF-WrestleFest-Saturn](https://github.com/Misterlaleche/WWF-WrestleFest-Saturn). Commit comprobado: `cda2354e68c6034f90b2f3c828bf72f38de40d01`.

## Corrección de la selección inicial

La búsqueda inicial omitió un candidato propio relevante. WrestleFest debe ser la referencia principal de las soluciones de plataforma Saturn y de la reconstrucción de rutinas 68000 como C nativo. El emisor de neogeorecomp conserva su interés para automatizar la generación de instrucciones; su prueba sintética no sustituye la experiencia específica de Saturn que ya está en nuestro proyecto.

La base de integración de Caveman Ninja sigue siendo su propia placa DECO104, el planificador de scanlines/IRQ y su renderer R01. Reutilizar WrestleFest significa extraer componentes y contratos concretos, con pruebas, sin reemplazar el comportamiento del juego por el de los luchadores.

## Qué está comprobado en el código

| Fuente | Aportación reutilizable | Adaptación necesaria |
| --- | --- | --- |
| [wf_r17_m68k_shadow.h](https://github.com/Misterlaleche/WWF-WrestleFest-Saturn/blob/cda2354e68c6034f90b2f3c828bf72f38de40d01/core/include/wf_r17_m68k_shadow.h) | Escrituras de byte/palabra que preservan los bits superiores de Dn; MOVEQ con extensión de signo; funciones inline con índices constantes visibles al compilador | El contexto sólo conserva D0–D7 y un indicador de validez. No es un núcleo completo con PC, SR, registros A, decoder y excepciones. El RNG de ROM $21B4 es específico de WWF |
| [wf_actor.h](https://github.com/Misterlaleche/WWF-WrestleFest-Saturn/blob/cda2354e68c6034f90b2f3c828bf72f38de40d01/core/include/wf_actor.h) | Datos big-endian, alineación de dos bytes, aliasing explícito, longs construidos con dos palabras para campos que no están alineados a cuatro | Conservar las estructuras/direcciones de CN. Estos accesos a RAM ordinaria no sustituyen el bus de dispositivos ni el orden de sus efectos |
| [wf_r17_actions_r11.c](https://github.com/Misterlaleche/WWF-WrestleFest-Saturn/blob/cda2354e68c6034f90b2f3c828bf72f38de40d01/core/src/wf_r17_actions_r11.c) y [wf_r17_dispatch_1c03e.c](https://github.com/Misterlaleche/WWF-WrestleFest-Saturn/blob/cda2354e68c6034f90b2f3c828bf72f38de40d01/core/src/wf_r17_dispatch_1c03e.c) | Precedente de rutinas originales reconstruidas como C nativo, direcciones ROM trazables, dependencias explícitas y políticas de tamaño para SH-2 | Acciones, actores, tablas y direcciones son WWF. No se observó un traductor general que acepte la ROM CN |
| [makefile](https://github.com/Misterlaleche/WWF-WrestleFest-Saturn/blob/cda2354e68c6034f90b2f3c828bf72f38de40d01/makefile) | Jo Engine 2026.3 adaptado, 320×240 NTSC, selección de módulos, políticas de optimización y puerta de margen del linker | El presupuesto de comandos y memoria pertenece a WWF. El workaround documentado de GCC 8.2 `-fno-peephole2` se aplica al compile y al enlace LTO; comprobar su caso y conveniencia para CN |
| [wf_jo_audio.c](https://github.com/Misterlaleche/WWF-WrestleFest-Saturn/blob/cda2354e68c6034f90b2f3c828bf72f38de40d01/port/wf_jo_audio.c) y [wf_jo_audio.h](https://github.com/Misterlaleche/WWF-WrestleFest-Saturn/blob/cda2354e68c6034f90b2f3c828bf72f38de40d01/port/wf_jo_audio.h) | PCM residente en SCSP, cola de órdenes, decodificación OKI acotada, servicio cooperativo, streaming musical y diagnóstico de underruns | Catálogo, prioridades, bancos, tasa de efectos y pistas son propios de WWF. Regenerar y verificar audio CN |
| [audio.c](https://github.com/Misterlaleche/WWF-WrestleFest-Saturn/blob/cda2354e68c6034f90b2f3c828bf72f38de40d01/sdk/jo_engine/audio.c) y [cd_stream_async.h](https://github.com/Misterlaleche/WWF-WrestleFest-Saturn/blob/cda2354e68c6034f90b2f3c828bf72f38de40d01/sdk/jo_engine/internal/cd_stream_async.h) | Backend SCSP y máquina de estados para iniciar/detener lectura musical sin espera activa en ese camino; lectura continua con buffers | Preservar un único propietario del CD, verificar modificaciones respecto al SDK CN y medir continuidad con la carga de su lógica |
| [wf_jo_assets.c](https://github.com/Misterlaleche/WWF-WrestleFest-Saturn/blob/cda2354e68c6034f90b2f3c828bf72f38de40d01/port/wf_jo_assets.c) y [wf_jo_texture_cache.h](https://github.com/Misterlaleche/WWF-WrestleFest-Saturn/blob/cda2354e68c6034f90b2f3c828bf72f38de40d01/port/wf_jo_texture_cache.h) | Descompresión por bloques, trabajo coordinado master/slave, caché de texturas protegida mientras listas publicadas pueden consumirla | Packs, dimensiones, capacidad y asignación de memoria requieren diseño CN. El segundo SH-2 ya tiene trabajo de recursos; no queda implícitamente libre |
| [tests/cpu_recovery/README.md](https://github.com/Misterlaleche/WWF-WrestleFest-Saturn/blob/cda2354e68c6034f90b2f3c828bf72f38de40d01/tests/cpu_recovery/README.md) y [compare_native_traces.py](https://github.com/Misterlaleche/WWF-WrestleFest-Saturn/blob/cda2354e68c6034f90b2f3c828bf72f38de40d01/tools/compare_native_traces.py) | Comprobar ABI, código SH-2 emitido, snapshots completos y trazas deterministas | Distinguir regresión contra C previo de comparación contra instrucciones ROM. Las pruebas host no miden velocidad Saturn |

## Qué significa para la traducción 68000

El núcleo de producción de WWF contiene reconstrucción nativa de rutinas y estados del juego. Por ejemplo, `arcade_cpu_final_bridge.c` despacha estados de la IA de los luchadores; su nombre no identifica un emulador del procesador 68000.

`tests/cpu_recovery/codegen.py` compila helpers C con GCC SH-2, examina ensamblador, compara ABI y mide tamaños. Es una herramienta útil para mejorar el código generado por el compilador; no decodifica una ROM 68000 completa.

El patrón transferible consiste en elegir una rutina original frecuente, conservar sus lecturas/escrituras y estados, obtener una implementación C verificable y compilarla para SH-2. La selección de un emisor automático externo es complementaria: puede reducir el trabajo de generación, siempre conectado a los contratos de CN.

## Audio: reproducción y placa original son trabajos distintos

El build de esta revisión enlaza `port/wf_jo_audio.c`. El antiguo `core/src/wf_r18_scsp.c` de Yaul, que carga MUSIC.ELF en el slave, no forma parte de esa selección. No hay base para presentar aquel archivo histórico como motor de sonido activo del build Jo.

El lado de reproducción SCSP sí es reutilizable. La [referencia sonora de WWF](https://github.com/Misterlaleche/WWF-WrestleFest-Saturn/blob/cda2354e68c6034f90b2f3c828bf72f38de40d01/tools/audio_reference/capture_board_replay.c) combina Z80, Nuked-OPM y OKI para producir resultados en host; su [procedencia](https://github.com/Misterlaleche/WWF-WrestleFest-Saturn/blob/cda2354e68c6034f90b2f3c828bf72f38de40d01/tools/audio_reference/PROVENANCE.json) lo marca como `host_only`. Caveman Ninja necesita su HuC6280, YM2203, YM2151 y dos OKI, con su mapa, relojes y comandos. Un componente compatible de chip o el método de captura puede servir, pero no se puede ejecutar la placa WWF como sustituto.

La música por datos/PCM hacia SCSP es una alternativa concreta a evaluar junto al camino CDDA propuesto en el reconocimiento anterior. La elección requiere medir memoria, acceso al CD y continuidad con la carga real de CN; este análisis no selecciona todavía un backend definitivo de audio.

## Presupuesto y estado de las pruebas

La revisión WWF publicada exige expansión de 4 MB según el [arranque](https://github.com/Misterlaleche/WWF-WrestleFest-Saturn/blob/cda2354e68c6034f90b2f3c828bf72f38de40d01/port/main.c) y el [README](https://github.com/Misterlaleche/WWF-WrestleFest-Saturn/blob/cda2354e68c6034f90b2f3c828bf72f38de40d01/README.es.md). R01 de CN funciona sin cartucho. Sus direcciones y reservas de memoria no pueden trasladarse automáticamente.

El [estado publicado](https://github.com/Misterlaleche/WWF-WrestleFest-Saturn/blob/cda2354e68c6034f90b2f3c828bf72f38de40d01/docs/STATUS.md) identifica P1-03B BOOTFIX CANDIDATE: conserva pruebas y evidencia previa, pero mantiene abiertas la aceptación completa y la cadencia arcade. Esta revisión de reutilización leyó fuentes y pruebas; no compiló ni ejecutó WWF, no acredita un R07 posterior y no aporta una medición nueva de CN.

## Prioridad revisada

1. Mantener placa, IRQ y vídeo propios de Caveman Ninja.
2. Usar WrestleFest como referencia principal para infraestructura Saturn, acceso a datos, diagnóstico y organización de rutinas nativas.
3. Evaluar neogeorecomp como generador de bloques concretos, con un despacho pequeño y un contrato CPU completo.
4. Comparar bloques reales contra el intérprete actual y medir el ejecutable SH-2 con el mismo recorrido.
5. Adaptar el lado SCSP/streaming de WWF tras obtener un catálogo sonoro CN verificado y comprobar el presupuesto.

La incorporación de esta referencia corrige la omisión de la investigación inicial. No implica que se haya integrado código nuevo de WWF en la producción de Caveman Ninja.
