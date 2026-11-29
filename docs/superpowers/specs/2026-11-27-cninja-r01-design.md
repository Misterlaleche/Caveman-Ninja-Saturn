# Caveman Ninja para Sega Saturn — diseño de arranque R01

## Encargo y criterio

Portar el arcade Caveman Ninja a Sega Saturn con salida de 320 × 240. El usuario ha aportado `cninja.zip` y Jo Engine 2026.3. Esta primera entrega debe establecer una ejecución verificable del programa original, su placa y sus gráficos, con fuentes reproducibles y mediciones identificadas por entorno. El juego completo y la velocidad arcade son objetivos del proyecto; una compilación o una pantalla estática no los demuestran.

## Decisiones de implementación

- ROM de referencia: `cninja`, World ver 4, verificada por tamaños, CRC32 y SHA-1 contra MAME. No se alteran las ROMs de entrada.
- SDK: Jo Engine 2026.3 proporcionado; compilador SH-2 GCC 8.2.0 disponible y comprobado. El proyecto vive separado de Edward Randy; sus fuentes se consultan, no se modifican.
- Salida Saturn: 320 × 240 NTSC. Geometría lógica arcade: 256 × 240, origen visible Y=8. Se conserva la transformación de sprites de 256 y se añade desplazamiento de presentación de +32. La ampliación lateral de los fondos se identificará como ampliación, sin afirmar equivalencia del encuadre arcade ni alterar a ciegas límites de lógica.
- Cadencia lógica: 6.000.000/(376×274) = 375000/6439 Hz; 206048 ciclos 68000 por actualización. La cadencia se mide independientemente de la presentación.
- Primera ejecución: núcleo 68000 genérico y placa CNinja específica (DECO104, IRQ, DMA, paleta, mapas). Se eliminan atajos y traducciones específicas de PCs de Edward Randy. Una futura traducción selectiva se basará en perfiles del juego real.
- Vídeo Saturn con recursos derivados de ROM y paletas originales, sin correcciones de contraste heredadas. Las prioridades divididas de PF2 forman parte de la referencia. Si una limitación permanece en R01, debe ser visible en el informe, no silenciada.
- Audio original se conserva como entrada y eventos; no se afirmará implementación de sonido hasta reproducirlo y verificarlo. La decisión entre reproducción nativa de recursos o emulación del sistema sonoro queda para el siguiente hito si no cabe en este arranque.

## Alternativas consideradas

1. Copiar Edward Randy íntegro: comparte hardware de vídeo y herramientas, pero sus PCs, protección, mapa, recursos, escenas y optimizaciones son diferentes; se descarta como base binaria.
2. Reimplementar la jugabilidad a mano: daría control del coste, pero la fidelidad necesitaría una especificación de colisiones, IA y temporizadores que aún no existe.
3. Núcleo de referencia original + backend Saturn, después traducción medida: decisión del implementador para R01; permite verificar estados y localizar el trabajo de rendimiento.

## Interfaz de componentes

`src/board.h` declara `Board board`, `M68kCpu cpu`, `board_reset(unsigned char *program, unsigned short dip)` y `board_step(unsigned short pad, unsigned short system)`. `Board` conserva los campos `ctrl[2][8]`, `map[4][2048]`, `row[4][1024]`, `pal[4096]`, `ram[8192]`, `sprites[1024]`, `display[1024]`, `pad`, `dip`, `system`, `ticks`, `dmas`, `wait_pc`, `sounds[32]`, `sound_count`. Palabras de placa en orden nativo del host; ROM de CPU big-endian.

La importación genera regiones originales `maincpu.bin`, `audiocpu.bin`, `chars.bin`, `tiles1.bin`, `tiles2.bin`, `sprites1.bin`, `oki1.bin`, `oki2.bin`, y gráficos 4bpp empaquetados con nibble alto primero para Saturn. La evidencia host se serializa explícitamente, sin volcar structs dependientes del ABI.

## Aceptación de R01

Validar entrada completa; probar operaciones de bus y protección; ejecutar arranque y secuencia de moneda/inicio con estados, capturas y fallos de CPU registrados; compilar código SH-2; validar memoria/enlazado y contenidos del disco si se emite BIN/CUE; probar imagen en emulador disponible. Distinguir pruebas host, emulador Saturn y hardware real. No atribuir fps de PC a Saturn. Documentar cualquier componente o escena aún sin validar.
