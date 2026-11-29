# Historial original de la mejora IRQ de R07

El bundle incremental `R07_IRQ_FASTPATH.bundle` conserva los commits locales
citados por los ensayos. Requiere la base pública
`bedc3c7e21856e8b3f6f6d43becad36cde574381`.

| Commit | Contenido |
|---|---|
| `e537a5f342c69d976de8834d90f871907ee504fd` | Diseño y plan. |
| `fea88da04eccbc8fe3ecdb14bed45288f1c3eb3a` | Comprobación IRQ, fixture independiente y perfil. |
| `3ffbcb1aafef0e18a676632241131b9ab208a471` | Medición nativa, regresiones, recorridos y revisión. |

Desde un clon que incluya esa base:

```sh
git bundle verify docs/history/R07_IRQ_FASTPATH.bundle
git fetch docs/history/R07_IRQ_FASTPATH.bundle \
  refs/heads/work/r07-irq-fastpath:refs/heads/archive-r07-irq-fastpath
git show fea88da:src/core/src/m68k/m68k.c
```

El commit publicado conserva exactamente el árbol revisado, más este
documento, el propio bundle y el estado final del plan. El bundle contiene
únicamente archivos públicos; las imágenes y los estados nativos permanecen
en el paquete privado de evidencia.
