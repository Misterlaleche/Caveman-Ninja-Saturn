# Recompiladores públicos: dirección real y utilidad para Caveman Ninja en Saturn

Comprobación: 2026-11-27. Alcance de esta parte: SaturnRecomp, saturnkit, saturn-recomp, satrecomp y ChaotixRecompiled, más búsqueda de backend directo Motorola 68000 → SuperH SH-2. Inspección de código y licencias mediante GitHub API/conector y búsqueda web; no se compilaron ni se ejecutaron los proyectos. No se modificó código del port.

## Resultado

No encontré un repositorio público verificable que ya proporcione un backend directo 68000 → instrucciones SH-2 para Saturn. Esto describe el resultado de la búsqueda, no una prueba de inexistencia.

Los proyectos con Saturn en el nombre analizados aquí apuntan a **ejecutar juegos de Saturn en un host**, con SH-2 como ISA de entrada. El componente aprovechable de ChaotixRecompiled es **68000 → C++**, que podría adaptarse y después compilarse con el compilador cruzado SH-2 del port. Esa segunda etapa no está implementada ni validada para Saturn en este repositorio.

## Revisiones comprobadas

| Repositorio | HEAD comprobado | Fecha del commit HEAD, UTC | Licencia propia comprobada |
| --- | --- | --- | --- |
| [sonsegajp/SaturnRecomp](https://github.com/sonsegajp/SaturnRecomp) | 26c9715e5493054b8a205aa31d73d8f125fdd8f5 | 2026-09-06 06:23:18 | No se encontró licencia del código propio en el árbol; API devuelve license:null. La licencia de external/nuklear no cubre automáticamente el proyecto. |
| [vs-sr-dev/saturnkit](https://github.com/vs-sr-dev/saturnkit) | 3e03fb9f838b229d959f9f15f31b49fafbce4c04 | 2026-10-23 06:53:26 | MIT, texto de LICENSE leído. Dependencias con avisos propios. |
| [callumjenkins/saturn-recomp](https://github.com/callumjenkins/saturn-recomp) | a7dfd0329533ad20d6918a51d0ea52b1cca812e5 | 2026-11-23 07:53:49 | MIT, texto de LICENSE leído; copyright Voltan/Jenkins. Dependencias con avisos propios. |
| [tmcleroy/satrecomp](https://github.com/tmcleroy/satrecomp) | 94d5784ed1d6c7b2c13db7e2857401e4906edbd3 | 2026-11-25 18:16:05 | GPL-3.0-only en cabeceras de emisores; LICENSE contiene GPLv3. |
| [YuutaTsubasa/ChaotixRecompiled](https://github.com/YuutaTsubasa/ChaotixRecompiled) | f5ce29f1325fa75d4f1abfe2aad5a27e1808404b | 2026-11-25 12:31:03 | MIT, texto de LICENSE leído. Dependencias en THIRD_PARTY.md. |

Las fechas proceden de /repos/OWNER/REPO/commits?per_page=1. No son estimaciones basadas en estrellas o fecha de rastreo del buscador. Las rutas siguientes están fijadas a las revisiones comprobadas.

## Evidencia por proyecto

### 1. SaturnRecomp: intérprete SH-2, todavía sin emisor AOT público completo

- [recompiler/src/main.c](https://github.com/sonsegajp/SaturnRecomp/blob/26c9715e5493054b8a205aa31d73d8f125fdd8f5/recompiler/src/main.c) incluye sh2_isa.h y proporciona inspect, extract, disasm y modules; el desensamblador es SH-2.
- [runner/src/sh2_interp.c](https://github.com/sonsegajp/SaturnRecomp/blob/26c9715e5493054b8a205aa31d73d8f125fdd8f5/runner/src/sh2_interp.c) es la ejecución por intérprete.
- [runner/src/m68k.c](https://github.com/sonsegajp/SaturnRecomp/blob/26c9715e5493054b8a205aa31d73d8f125fdd8f5/runner/src/m68k.c) también es un intérprete, escrito para la CPU de sonido de Saturn. Su cabecera describe una aproximación de tiempos, no una traducción a SH-2.
- [README](https://github.com/sonsegajp/SaturnRecomp/blob/26c9715e5493054b8a205aa31d73d8f125fdd8f5/README.md) reconoce expresamente la ausencia de un emisor AOT público completo.
- [docs/LEGAL.md](https://github.com/sonsegajp/SaturnRecomp/blob/26c9715e5493054b8a205aa31d73d8f125fdd8f5/docs/LEGAL.md) es una política sobre firmware y datos, no un texto de licencia del código.

**Utilidad para este port:** no resuelve la traducción 68000. Sus referencias a reutilizar m68k-recomp-core en documentos de hardware no demuestran que exista esa implementación en su árbol.

### 2. saturnkit: SH-2 → C++ y 68000 interpretado con Musashi

- [recomp/emit.py](https://github.com/vs-sr-dev/saturnkit/blob/3e03fb9f838b229d959f9f15f31b49fafbce4c04/recomp/emit.py): stmt(ins, literal) y Body convierten instrucciones SH-2 en sentencias/funciones C++, con c.r[], c.pr, c.sr, delay slots y accesos ld/st.
- [runtime/sound.cpp](https://github.com/vs-sr-dev/saturnkit/blob/3e03fb9f838b229d959f9f15f31b49fafbce4c04/runtime/sound.cpp): integra el 68000 de Musashi y callbacks para RAM de sonido/SCSP; m68k_set_irq se usa para sus IRQ.
- [LICENSE](https://github.com/vs-sr-dev/saturnkit/blob/3e03fb9f838b229d959f9f15f31b49fafbce4c04/LICENSE): MIT.

**Utilidad:** ideas de separación entre CPU traducida, bus y scheduler, y de verificación contra un intérprete. Su emisor parte de SH-2; no constituye un frontend 68000 ni un backend SH-2. Portar su runtime de Saturn a Saturn no elimina el coste del 68000 de Caveman Ninja.

### 3. saturn-recomp: continuación de saturnkit, misma dirección de traducción

- [src/saturnrecomp/recomp/emit.py](https://github.com/callumjenkins/saturn-recomp/blob/a7dfd0329533ad20d6918a51d0ea52b1cca812e5/src/saturnrecomp/recomp/emit.py): genera C++ desde SH-2.
- [src/saturnrecomp/m68k.py](https://github.com/callumjenkins/saturn-recomp/blob/a7dfd0329533ad20d6918a51d0ea52b1cca812e5/src/saturnrecomp/m68k.py): decodificación y descubrimiento desde vectores del programa de sonido mediante el desensamblador Musashi. Su nombre no indica un emisor 68000.
- [runtime/src/sound/sound.cpp](https://github.com/callumjenkins/saturn-recomp/blob/a7dfd0329533ad20d6918a51d0ea52b1cca812e5/runtime/src/sound/sound.cpp): llama m68k_execute y m68k_set_irq.
- [LICENSE](https://github.com/callumjenkins/saturn-recomp/blob/a7dfd0329533ad20d6918a51d0ea52b1cca812e5/LICENSE): MIT.

**Utilidad:** análisis estático/descubrimiento de código como referencia; no sustituye el emisor 68000 necesario. El runtime sigue ejecutando el programa de sonido 68000 con Musashi.

### 4. satrecomp: SH-2 → C/C++; un generador 68000 ligado a Ymir

- [tools/sh2emit.py](https://github.com/tmcleroy/satrecomp/blob/94d5784ed1d6c7b2c13db7e2857401e4906edbd3/tools/sh2emit.py): emit() produce sentencias C contra macros del runtime desde instrucciones SH-2.
- [tools/recomp68k.py](https://github.com/tmcleroy/satrecomp/blob/94d5784ed1d6c7b2c13db7e2857401e4906edbd3/tools/recomp68k.py): entrada = base de bloques del MC68EC000, tablas de decodificación y fuentes Ymir; salida = m68k_NNN.cpp. El cuerpo generado llama handlers de Ymir con opcodes constantes.
- [runtime/m68k_recomp.cpp](https://github.com/tmcleroy/satrecomp/blob/94d5784ed1d6c7b2c13db7e2857401e4906edbd3/runtime/m68k_recomp.cpp): el despachador usa CPU Ymir y un límite fijo de RAM de sonido 0x80000; conserva comprobaciones del intérprete.
- [README](https://github.com/tmcleroy/satrecomp/blob/94d5784ed1d6c7b2c13db7e2857401e4906edbd3/README.md): ese generador se destina a la compilación de referencia; el parche Ymir para construirla no está publicado.
- [LICENSE](https://github.com/tmcleroy/satrecomp/blob/94d5784ed1d6c7b2c13db7e2857401e4906edbd3/LICENSE) y SPDX de los emisores: GPL-3.0-only.

**Utilidad:** ejemplo de especialización AOT de bloques y verificación, pero no emisor 68000 independiente ni backend SH-2. El dominio fijo 0x80000 ni siquiera cubre directamente una imagen 68000 de 0xC0000 bytes. Su adaptación supone cambiar runtime, bus, registro de bloques y referencia; no ofrece un reemplazo inmediato.

### 5. ChaotixRecompiled: candidato real 68000 → C++17, no 68000 → SH-2

- [tools/recompiler/emit_m68k.cpp](https://github.com/YuutaTsubasa/ChaotixRecompiled/blob/f5ce29f1325fa75d4f1abfe2aad5a27e1808404b/tools/recompiler/emit_m68k.cpp): emit_m68k() escribe recomp_m68k_*.cpp; genera funciones con m68k::State*, flujo por etiquetas, instrucciones constexpr y llamadas a semántica especializada.
- [tools/recompiler/emit_sh2.cpp](https://github.com/YuutaTsubasa/ChaotixRecompiled/blob/f5ce29f1325fa75d4f1abfe2aad5a27e1808404b/tools/recompiler/emit_sh2.cpp): otro frontend, de SH-2 a C++. Tener ambos archivos no forma una cadena68000 → SH-2.
- [src/cpu/m68k/m68k_ops.h](https://github.com/YuutaTsubasa/ChaotixRecompiled/blob/f5ce29f1325fa75d4f1abfe2aad5a27e1808404b/src/cpu/m68k/m68k_ops.h): semántica inline compartida con el intérprete.
- [src/cpu/m68k/m68k.h](https://github.com/YuutaTsubasa/ChaotixRecompiled/blob/f5ce29f1325fa75d4f1abfe2aad5a27e1808404b/src/cpu/m68k/m68k.h): estado 68000, páginas de 64 KiB para memoria y callbacks para otras direcciones, banderas, presupuesto de ciclos, nivel de IRQ y callback de acknowledge.
- [src/game/recomp_api.h](https://github.com/YuutaTsubasa/ChaotixRecompiled/blob/f5ce29f1325fa75d4f1abfe2aad5a27e1808404b/src/game/recomp_api.h): M68K_BOUNDARY y m68k_ok observan agotamiento de ciclos, STOP e IRQ en límites de bloque.
- [src/game/recomp_dispatch.cpp](https://github.com/YuutaTsubasa/ChaotixRecompiled/blob/f5ce29f1325fa75d4f1abfe2aad5a27e1808404b/src/game/recomp_dispatch.cpp): salida al intérprete para destinos sin código generado y trampolines de RAM; contiene supuestos 32X.
- [CMakeLists.txt](https://github.com/YuutaTsubasa/ChaotixRecompiled/blob/f5ce29f1325fa75d4f1abfe2aad5a27e1808404b/CMakeLists.txt) exige C++17; [LICENSE](https://github.com/YuutaTsubasa/ChaotixRecompiled/blob/f5ce29f1325fa75d4f1abfe2aad5a27e1808404b/LICENSE) es MIT.

**Limitaciones concretas:** hooks de Chaotix, ventana bancaria 32X en 0x900000, trampolines tratados en 0xE00000 y clasificación de lecturas puras de RAM/COMM 32X. rd16/wr16 enmascaran el bit bajo de la dirección; esto no constituye una demostración completa de excepciones 68000 por acceso impar. La validación compartiendo semántica con el mismo intérprete no sustituye una comparación con un oráculo independiente.

## Consecuencias para nuestra imagen 68000 fija de768KiB

Estas son inferencias de integración, no resultados medidos de estos repositorios sobre Caveman Ninja:

1. **La ruta útil es frontend 68000 → C/C++ → compilador cruzado SH-2.** Chaotix ofrece una referencia de la primera etapa. El soporte de SH-2 como entrada de otros proyectos no proporciona la etapa de salida.
2. **Fijar la ROM simplifica la identidad del código**, pero los 768 KiB incluyen datos: hay que conservar descubrimiento de destinos indirectos, vectores y una salida al intérprete para código desconocido o ejecutado desde RAM.
3. **DECO104 debe permanecer detrás de callbacks con sus efectos laterales.** No se deben marcar sus lecturas como memoria plana ni heredar la optimización de polling de 32X. La misma disciplina se aplica a registros de vídeo, control y entradas del driver.
4. **IRQ, RTE, supervisor y presupuesto de ciclos deben quedar en el contrato del runtime de Caveman Ninja.** Los límites de bloque del candidato dan una estructura, no evidencia de que su granularidad coincida con el scheduler actual.
5. **El resultado SH-2 se debe medir.** No hay datos de tamaño de .text, RAM, presión de caché ni rendimiento en Saturn en los proyectos revisados. Un programa 68000 de768KiB no implica que la traducción generada quepa en 768 KiB.
6. **El punto de partida razonable es una prueba acotada con bloques calientes**, comparación de registros/banderas/RAM/traza MMIO frente al núcleo actual y medición del objeto SH-2. No sustituir el núcleo completo basándose en el nombre de un repositorio.

## Búsqueda de backend directo

Se probaron búsquedas primarias con combinaciones de 68000/m68k, SH-2/SH2/SuperH, translator/recompiler/backend, Saturn, y nombres como m68k2sh2, 68k2sh2, m68k_to_sh2 y m68k2sh. Los resultados relevantes verificables fueron los proyectos anteriores, herramientas de desensamblado y recompiladores para host. No se verificó un emisor directo68000 → SH-2. No se usaron agregadores de recompilaciones como prueba de capacidad.

## Fuentes web útiles para citar

- [SaturnRecomp: estado actual y mapa del repositorio](https://github.com/sonsegajp/SaturnRecomp)
- [saturnkit: dirección SH-2 a C++](https://github.com/vs-sr-dev/saturnkit)
- [saturn-recomp: dirección SH-2 a C++](https://github.com/callumjenkins/saturn-recomp)
- [satrecomp: generador de referencia y límites de publicación](https://github.com/tmcleroy/satrecomp)
- [ChaotixRecompiled: ambos CPUs de entrada a C++ y plataformas host](https://github.com/YuutaTsubasa/ChaotixRecompiled)

Las pruebas de código y los HEAD se leyeron mediante el conector de GitHub: algunas páginas blob daban DisabledError en la herramienta de búsqueda aunque el conector sí devolvía su contenido. Los enlaces fijados a commit permiten reproducir la inspección.
