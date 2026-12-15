# Roadmap

**Espanol** | [English](ROADMAP.en.md)

Lo que viene, en orden. Cada punto sale de una limitacion real de la v8 o de lo que mostraron
los benchmarks. Propuestas nuevas: abre un issue con la plantilla "Propuesta de tweak o mejora".

## v8.1: pulir lo que ya existe

- [x] **Releases en GitHub**: un ZIP con solo el kit (sin los 3 GB de `benchmarks/`) generado por CI
      en cada tag.
- [ ] **Instalador opcional**: acceso directo en el escritorio y en el menu Inicio con icono propio,
      y desinstalacion que ofrece "Restaurar todo" antes de borrar.
- [x] **Hash SHA256** del ZIP en cada release, para comprobar la descarga.
- [ ] **Firma de codigo** de los scripts, para que Windows SmartScreen no lo marque como desconocido.
- [ ] **Frecuencia del monitor exacta**: leerla con la API de pantallas de Windows en vez de WMI,
      que trunca los Hz y no distingue cual monitor es el principal.
- [ ] **Pestana "Tu equipo"** en la interfaz: el perfil detectado y que cambia por cada etiqueta,
      en vez de solo una linea en el log.
- [ ] **Vista previa antes de aplicar** (`-WhatIf` y un dialogo en la UI): que valores se van a
      escribir y cuales hay hoy.
- [ ] Nombres de pestanas que dependen del hardware ("GPU / NVIDIA" solo con NVIDIA).
- [x] Respaldar tambien el inicio retrasado de los servicios (antes volvia como Automatico).

## v9: medir en vez de suponer

- [ ] **Benchmark integrado**: lanzar una captura con PresentMon sobre un mapa de prueba y guardar
      FPS medio, 1% y 0.1% low antes y despues de aplicar, con el mismo calculo que
      `tools/Measure-Benchmarks.ps1`. La idea es que cada usuario confirme en SU equipo lo que
      los benchmarks del repo dicen en otro.
- [ ] **Perfiles**: FACEIT Ready (el actual), Solo matchmaking de Valve (permite mas en Defender) y
      Portatil (prioriza temperatura y bateria).
- [ ] **Exportar e importar** la seleccion de tweaks para replicarla en otro PC.
- [x] Interfaz y guias en **ingles**, con selector de idioma (sale del idioma de Windows).

## Mas adelante

- [ ] **Resultados de la comunidad**: que quien quiera pueda enviar sus mediciones antes/despues
      junto al perfil de hardware (anonimo y opcional), para que las recomendaciones salgan de
      muchos equipos y no de uno solo.
- [ ] Guias de BIOS con rutas exactas por fabricante de placa (ASUS, MSI, Gigabyte, ASRock).
- [ ] Ajustes por driver de GPU (perfil de cs2.exe en NVIDIA/AMD) de forma reversible.

## Fuera de alcance

- Apagar HVCI, Secure Boot, TPM, SVM/IOMMU o Windows Update: rompe el perfil FACEIT.
- Cambios de BIOS automaticos: se explican y se validan, pero los aplicas tu.
- Tocar archivos o memoria del juego.
