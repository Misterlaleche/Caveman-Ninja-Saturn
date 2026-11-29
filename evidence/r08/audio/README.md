# Efectos originales para las fases posteriores

Se añaden `1F 26 29 30 3C 3D 43 52 53 54 5A 5B 5D 5E 5F 60 63 64`.
El catálogo pasa de 42 a **60 efectos**, manteniendo **12 músicas** y los
54 recursos preparados anteriores con metadatos y bytes idénticos.

## Capturas y procedencia

`captures.json` fija el ZIP privado, las frecuencias, los formatos y los resultados
de conversión. `capture_identity_index.json` identifica cada WAV y recibo:
18 capturas, 234 miembros comprobados, 44.100 Hz, PCM16 estéreo con canales
idénticos y colas de silencio completas. `runtime_bindings.json` conserva las
dependencias reales. El ejecutable MAME 0.276 coincide por SHA-256 con el usado
en R06. PortAudio se reconstruyó desde su fuente oficial sin modificar, con
salida física desactivada; por ello no se afirma identidad de todo el entorno
histórico. MAME usó su renderizador WAV interno y `-sound none`.

La captura sustituye una única orden de moneda por el efecto solicitado y
detiene solamente el 68000 en su bucle original. El HuC6280 y los chips de audio
mantienen su código y relojes originales. Es una captura aislada, separada del
recorrido normal de la campaña. Como control independiente, la nueva captura
de moneda reproduce exactamente el PCM `F1E` que ya se distribuía:
`known_coin_comparison.json`.

## Conversión y memoria

`conversion_measurements.json` mide seis frecuencias y dos profundidades para
cada captura completa. Los 18 efectos son PCM16 big endian: doce mantienen
44.100 Hz, tres usan 32.000 Hz, dos usan 22.050 Hz y `5A` usa 16.000 Hz.
Este último conserva 28.937 muestras, incluidos el decaimiento y el margen
final, y ocupa 57.888 bytes alineados. La conversión a 16.000 Hz descarta
un 4,8109 % de energía por encima de su Nyquist y obtiene 13,0307 dB de
reconstrucción completa. Esa pérdida espectral queda documentada.

Se rechazó un candidato PCM8 de `5A` a 32.000 Hz: su correlación nativa global
con el maestro era 0,999355, pero redondeaba a cero los últimos 0,403 segundos.
Los siete intervalos de decaimiento incumplían la comparación con el maestro.
`validation_rejected_pcm8.json` conserva el fallo. La regresión añadida compara
las colas preparadas de los 18 efectos con los maestros y detecta ese problema
antes de compilar. El candidato final vuelve a PCM16 sin relajar umbrales.
PCM16 a 22.050 Hz requeriría 472.128 bytes en el peor caso de fragmentación
debido a los efectos anteriores `38` y `4A`, por encima del pool disponible.

`memory_proof.json` enumera 6.090 subconjuntos compatibles según las máscaras
originales. Máximo: tres descriptores simultáneos. El peor caso de fragmentación
requiere **452.544 de 454.624 bytes**, con **2.080 bytes de margen**. La caché
en RAM principal sigue siendo de 131.072 bytes y el búfer musical de 262.144.
No se ha modificado el asignador ni el SDK.

## Reproducción

Con los archivos privados correspondientes disponibles:

```sh
python3 tools/audio/phase_assets.py \
  --base data/audio \
  --captures evidence/r08/audio/original_driver_captures.zip \
  --output data/audio

python3 -m unittest discover -s tests -p 'test_phase_audio.py' -v
python3 -m unittest discover -s tests -p 'test_fx_budget.py' -v
```

El segundo grupo reconstruye primero los 54 recursos históricos y después
los 72 actuales, comparando todos los bytes y los dos archivos generados.
Las reducciones numéricas de calidad se comprueban contra el perfil fijado
con tolerancia de `1e-12`; se serializan sus valores canónicos. Así el manifiesto
final también es idéntico con distintas configuraciones de hilos BLAS.

El diagnóstico nativo se prepara con:

```sh
python3 tools/audio/probe_cache.py prepare \
  --source . --output /tmp/cninja-r08-probe \
  --effects 1F,26,29,30,3C,3D,43,52,53,54,5A,5B,5D,5E,5F,60,63,64
```

Debe compilarse ese árbol generado, no el `main.c` normal. El fixture publica
su selección, orden, identidades y duración mínima. Conserva la ejecución de
placa y las lecturas gráficas; sustituye la entrega de órdenes de audio por
la secuencia de prueba. Incluye la combinación `4A + 5A + 1F`, calentamiento,
expulsiones de caché y una vuelta completa del fragmento musical `0F`.

La opción explícita `validate_cache.py --payload-music-only` se utiliza en R08
porque no están disponibles los maestros históricos de `0F` y de la moneda.
Comprueba esos dos recursos conservados contra sus archivos preparados y
sus hashes; **los 18 efectos nuevos siguen exigiendo tanto el maestro original
como el PCM preparado**. Los umbrales de correlación, colas, silencio y reloj
se mantienen. El informe indica qué referencias se verificaron. El modo
predeterminado conserva el alcance más amplio del validador histórico.

El validador regenera ahora el fixture desde el árbol normal indicado por
`--source` (por defecto, este repositorio), comprueba sus entradas contra el
recibo de compilación y vuelve a extraer los contadores desde el ELF y el
checkpoint conservados. No basta con editar los JSON descriptivos. Cada maestro
y PCM se puntúa hasta su propio final, incluido el redondeo del remuestreo.
[Revisión y reanálisis de ambas capturas](../review/README.md).
