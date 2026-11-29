# Historial original del avance R07

El conector de publicación crea un commit remoto a partir del árbol revisado.
Para conservar también los identificadores originales citados por los ensayos,
`R07_OBJECT_SCAN.bundle` contiene los tres commits locales anteriores a esa
publicación:

| Commit | Contenido |
|---|---|
| `419a958754e6ed1f09cef2df0ead31aac8a1042b` | Diseño y plan del avance. |
| `726724a30a6b1979b9ada13d1af471f7aee24b57` | Implementación, pruebas y primera evidencia de equivalencia. |
| `2fef7af03b37617d1bb6e0e195b097ec83dafc18` | Comparación nativa, recorrido alternativo y revisión. |

Es un bundle incremental. Requiere la base pública R06
`ea0f98120016080a019f9383ae3a76be61432c84`, presente en el historial del
repositorio. Contiene únicamente objetos Git de los archivos públicos.

Desde un clon que incluya esa base:

```bash
git bundle verify docs/history/R07_OBJECT_SCAN.bundle
git fetch docs/history/R07_OBJECT_SCAN.bundle \
  refs/heads/work/r07-object-scan:refs/heads/archive-r07-object-scan
git show 726724a30a6b1979b9ada13d1af471f7aee24b57:src/native_object_scan.inc
```

El árbol actual del repositorio incluye además este documento, el propio
bundle y el registro de conservación de la evidencia nativa privada. Las
fuentes compiladas y verificadas son las del commit de implementación.
