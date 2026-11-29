# Caveman Ninja para Sega Saturn

Port en desarrollo de **Caveman Ninja / Joe & Mac, World ver. 4**, a **320 × 240 NTSC**, con Jo Engine **2026.3**. Este repositorio recoge el código y las herramientas de **R06**, incluida la ampliación de audio y las nuevas rutinas de sprites.

**R06 sigue pendiente de aceptación como entrega jugable.** La velocidad todavía es insuficiente para jugar con normalidad. La campaña completa y la ejecución en una Saturn física no están verificadas. [Estado técnico y pruebas pendientes](docs/STATUS_R06.md)

## Avances de R06

| Área | Implementado |
|---|---|
| Audio | Catálogo de **42 efectos y 12 músicas**. Los **22 efectos nuevos** proceden del controlador de sonido original; los 32 archivos preparados de R05 conservan sus bytes. |
| Memoria de audio | Caché de efectos bajo demanda de **128 KiB** en RAM principal. Corrección de la fragmentación provocada por la convivencia entre PCM, música y lectura de CD. |
| Sprites | Rutas SH-2 para los bucles originales de preparación de sprites normales y volteados, con comprobación de firma, ciclos y límites de memoria. |
| Fases | Un recorrido de entradas ordinarias alcanza el selector **`0x10`, ronda 3**, en el ejecutor de placa del ordenador. Un segundo recorrido cubre la ruta `0x08`. |
| Análisis | Scripts y resultados de Ghidra, comparación independiente con el intérprete MC68000 y evaluación documentada de Jo Engine 2026.7. El port mantiene 2026.3. |

La ronda 3 es el valor de la tabla de escenas del programa original; no significa que se hayan completado tres fases enteras del juego. El recorrido comprobado se ejecutó en el ordenador y no acredita una campaña completa en Saturn. [Detalle del recorrido](evidence/r06/phases/campaign_round3.md)

La salida tiene **320 × 240 píxeles**. La ventana arcade ocupa los 256 × 240 centrales; los 32 píxeles adicionales de cada lado muestran el mapa preparado cuando hay datos disponibles. La cámara y las colisiones conservan las coordenadas originales.

## Compilar

El repositorio contiene fuentes, catálogos, manifiestos y herramientas. Los archivos del juego, las capturas de audio, la BIOS, el SDK y las imágenes de disco se aportan por separado. Las instrucciones distinguen la importación de ROM, la preparación de audio y la compilación: **[guía de construcción](docs/BUILD.md)**.

El programa combina la ejecución del código arcade mediante un intérprete MC68000 con rutinas verificadas que se ejecutan en SH-2. Los gráficos se cargan bajo demanda; VDP1/VDP2 dibujan la escena y el SCSP reproduce PCM y música preparada. Todavía hay trabajo de optimización antes de alcanzar una cadencia adecuada.

## Controles

| Mando Saturn | Acción |
|---|---|
| Cruceta | Moverse |
| A | Atacar |
| B | Saltar |
| C | Introducir moneda |
| Start | Empezar o continuar |

La asignación es la misma para ambos puertos. Pulsa **C** y después **Start**. Con la cadencia actual puede ser necesario mantener el botón hasta que el juego registre la entrada.

## Código y documentación

- `src/`: placa arcade, CPU, vídeo, disco y audio del port.
- `tools/`: importación de recursos, compilación, análisis, ejecución y verificación.
- `tests/`: pruebas de CPU, rutinas, audio, memoria y formatos.
- `data/audio/`: catálogo y manifiesto de los recursos preparados.
- `evidence/r06/`: informes y material seleccionado de las comprobaciones de R06.
- [Estado de R06](docs/STATUS_R06.md), [construcción](docs/BUILD.md) y [atribuciones](THIRD_PARTY.md).
- [Historial original R01–R05 y restauración de sus commits](docs/history/RESTORE.md).

Los informes históricos conservan el alcance y la identidad de sus ensayos. Tras el reinicio del entorno de desarrollo se perdieron compilaciones, estados nativos y grabaciones temporales; esos ensayos deben repetirse antes de aceptar el disco R06. Las pruebas de componentes conservadas no sustituyen esa validación final.

## Atribuciones

Caveman Ninja / Joe & Mac y sus recursos originales pertenecen a Data East. Se conservan los avisos de Jo Engine, Rocket68 y las tablas derivadas de MAME en [THIRD_PARTY.md](THIRD_PARTY.md) y en los archivos correspondientes. Esta publicación no cambia las licencias de esos componentes ni concede una licencia nueva sobre los recursos del juego.
