# Recorrido hasta el desenlace original

Una cinta de controles ordinarios para dos jugadores, con monedas y continuaciones,
recorre 130.000 actualizaciones desde el reset. El generador conserva exactamente
las primeras 42.000 entradas aceptadas en R06 y extiende el recorrido mediante
una política fija de ataque, salto y movimiento. No consulta el estado del juego
ni modifica ROM, PC, RAM, dispositivos, selectores o estados guardados.

## Hitos comprobados

Los números de ronda y selectores son los del programa original, no una nueva
numeración de niveles del port. Los ticks indican actualizaciones completadas.

| Tick | Selector | Ronda original |
|---:|---:|---:|
| 39.454 | `10` | 3, ya alcanzada en R06 |
| 52.300 | `18` | 3 |
| 73.861 | `1C` | 4 |
| 75.722 | `20` | 4 |
| 83.143 | `28` | 4 |
| 88.402 | `2C` | 5 |
| 103.425 | `34` | 5 |
| 112.102 | `38` | 5 |
| 124.244 | `44` | 6, desenlace |
| 128.989 | `00` | 6, reinicio del selector |
| 129.242 | `00` | 1, nueva partida por las entradas periódicas |

`original_route.log` conserva el observador de solo lectura del ejecutor R05.
La transición final pasa por `033ADA/033AEC/033AF4`, con objeto de salida
`00B2`, variante `0014`, posición `(640,80)` y temporizador 288, antes de su
umbral de salida por tiempo. Después se observan `001812`, la entrada original
`046732` en el tick de instrucción 124.257, y `044552` en 128.932. Así se
comprueba la entrada al desenlace, además del valor del selector. Esta traza
no identifica una instrucción concreta de daño o muerte del jefe.

## Equivalencia y renderizador

`state_oracle.json` conserva la comparación de tres ejecutables compilados por
separado: R05 genérico, R05 observado y el núcleo actual con bloques nativos.
Cada flujo contiene **7.051.720.000 bytes** de CPU, placa y dispositivos,
serializados después de cada tick. Los tres tienen SHA-256:

```text
859125d91d45250f83e53dfff62f4c5201971a075aa757d7d4f94a1e500dd5b6
```

Los flujos se compararon mediante hashes durante la ejecución; no se guardan
21 GB de volcados. Las fuentes de ambos árboles se capturaron antes de compilar.
`late_snapshots.json` añade nueve instantáneas completas y el observador tardío
compilado desde la base R05 independiente.

`renderer_bound/` repite el recorrido usando el renderizador y la caché reales
contra VRAM simulada del harness de host. Conserva un manifiesto previo a la
compilación, todas las dependencias, traducciones C, identidad del compilador
y ejecutable, y comprobaciones posteriores. Construye los 130.000 frames;
presenta 129.998 debido al retardo de dos buffers. No registra recursos ausentes,
modos no admitidos, pérdidas de comandos, vistas caducadas, desbordamientos VRAM
ni fallos de lectura, capacidad o duración de las referencias.

Las nueve instantáneas contienen 25.616 words de los arrays de placa y el tick.
Coinciden byte por byte entre R05 genérico, el ejecutor actual observado y las
dos pasadas del renderizador. No son un sustituto del flujo completo de CPU;
esa comparación está documentada por separado en el oráculo.

`audit.json` documenta las comprobaciones cruzadas, las identidades y los límites
de cada ensayo. El wrapper histórico que calculaba parte de sus hashes al
terminar se conserva como antecedente; la aceptación usa el nuevo rerun con
fuentes capturadas antes de compilar.

## Reproducir

```sh
mkdir -p /tmp/cninja-r08
python3 tools/stages/campaign_tape.py \
  --prefix evidence/r06/phases/campaign_round3_pads.bin \
  --ticks 130000 --output /tmp/cninja-r08/campaign.bin

python3 tools/stages/verify_campaign.py \
  --baseline /ruta/r05-independiente \
  --tape /tmp/cninja-r08/campaign.bin \
  --out /tmp/cninja-r08/oracle
```

La cinta tiene 520.000 bytes y SHA-256
`365f96a4e61761c0630e2ca95cd639703aa3fc9415907a954f3b22ce4439d2cc`.
`campaign_tape.json` fija la política y el generador. El CLI no sobrescribe un
archivo de salida existente.

El wrapper R08 comprueba esa identidad con condiciones que siguen activas bajo
Python optimizado. Inicia el oráculo histórico con `-E` y sin `-O`, conservando
sus aserciones y sus archivos originales. El verificador del renderizador
rechaza directamente `-O` y `PYTHONOPTIMIZE` antes de crear resultados. Los
informes capturados antes de este endurecimiento mantienen sus hashes históricos.

El observador tardío se compila con `observed_replay.c`, el helper histórico
`evidence/r06/phases/snapshot.inc` (añadir `-Ievidence/r06/phases`),
`board.c` y los seis archivos de `core/src/m68k/` de la base R05; los comandos
exactos de la ejecución retenida figuran en `late_snapshot_inputs.json`.
Las capturas privadas contienen los nueve archivos de placa requeridos por:

```sh
python3 evidence/r08/phases/renderer_bound/verify_renderer_bound.py \
  --repo . --tape /tmp/cninja-r08/campaign.bin \
  --r05-reference /ruta/r08-late-snapshots \
  --previous-renderer /ruta/r08-renderer-130k \
  --out /tmp/cninja-r08/renderer-bound
```

`audio_coverage.json` contrasta las órdenes de toda la ruta con el catálogo
final: no queda ningún efecto solicitado sin recurso. El control `9D` sigue
pendiente. Las ondas y el transporte nativo tienen su ensayo independiente.

## Alcance

Se verifica una ruta con continuaciones hasta un desenlace. No se certifican
todas las bifurcaciones ni una campaña ejecutada de principio a fin en Saturn.
Los contadores del host no prueban igualdad de píxeles en cada uno de los
130.000 pasos. La comparación nativa de píxeles cubre una escena congelada de
la ronda 5, y no mide velocidad de juego. Los tiempos del host de este informe
no deben presentarse como rendimiento de Saturn.
