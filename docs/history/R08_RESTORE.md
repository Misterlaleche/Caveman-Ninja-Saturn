# Historial original del avance de fases R08

`R08_PHASES.bundle` conserva los cinco commits locales de implementación,
evidencia y correcciones. Requiere la base pública R07
`a5163cbd70c5f7acbda0ddac873d79a5019bcba9`.

| Commit | Contenido |
|---|---|
| `7a0f64f7492ba267193b815845575aed3e78ec5d` | Diseño y plan de las fases posteriores. |
| `db3e24d57c59873f76ca0c4994451f2f861b4b36` | Recorrido hasta el desenlace, 18 efectos originales y pruebas independientes y nativas. |
| `30f8e3096793d92a5b9acc58a259d6f25c801289` | Disco normal de desarrollo y arranque manual. |
| `8e8819ec60cdcd5d9ff1f6dc58d6fb88d2621301` | Identidad del estado y captura del arranque; último commit de la revisión completa. |
| `d7fbb83ea40b1353f4f773d72a0c659a495cec4f` | Único pase de correcciones importantes, ocho regresiones y reanálisis de los bytes nativos. |

Desde un clon que incluya la base:

```sh
git bundle verify docs/history/R08_PHASES.bundle
git fetch docs/history/R08_PHASES.bundle \
  refs/heads/work/r08-phases:refs/heads/archive-r08-phases
git show d7fbb83:tools/audio/validate_cache.py
```

La publicación reproduce el árbol de estos cambios y añade este documento,
el bundle y el cierre administrativo del plan. Los objetos publicados pueden
tener otra identidad de commit; el bundle permite recuperar exactamente los
commits locales citados por la evidencia. No se reescribe la base ni se integra
esta rama en `main`.

El bundle solo contiene archivos del repositorio público. El disco normal de
desarrollo y el kit de audio/pruebas se entregan por separado. La recuperación
de las pruebas necesita los recursos privados indicados en sus manifiestos;
la guía `RESTAURAR_LAYOUT_R08.md` del kit describe las rutas históricas y los
componentes externos omitidos.

Los [informes de revisión](../../evidence/r08/review/README.md) distinguen la
validación original y el reanálisis. El [registro de ejecución](../superpowers/plans/2026-11-29-campaign-phases-execution.md)
conserva las decisiones, la excepción PCM8 posteriormente revocada, los límites
y los dos hallazgos menores diferidos.
