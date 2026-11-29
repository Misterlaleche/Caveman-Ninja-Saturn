# Historial original R01–R05

`R01_R05.bundle` conserva los cuatro commits originales de desarrollo, incluidos sus autores, fechas y hashes. El historial público principal empieza en el commit de inicialización del repositorio y la importación de R06; el archivo permite recuperar los commits originales usados como base por los ensayos.

```sh
git bundle verify docs/history/R01_R05.bundle
git fetch docs/history/R01_R05.bundle refs/heads/archive-r05:refs/heads/archive-r05
git log --oneline archive-r05
```

La punta de ese historial es `031ddb488b03074e54d605021ba081696216123e` (R05). La importación no contiene ROM, BIOS, SDK ni audio del juego. Contiene fuentes, herramientas, documentación y manifiestos de las revisiones anteriores. Las comprobaciones diferenciales que piden el commit R05 exacto pueden usarlo después de este paso.
