# CS2 Tuning Kit

**Espanol** | [English](README.en.md)

[![CI](https://github.com/MatiasSeb/CS2-Optimisation-Guide-For-CS2-forked/actions/workflows/ci.yml/badge.svg)](https://github.com/MatiasSeb/CS2-Optimisation-Guide-For-CS2-forked/actions/workflows/ci.yml)
![Version](https://img.shields.io/badge/version-8.1.0-4C8DFF)
![PowerShell](https://img.shields.io/badge/Windows%20PowerShell-5.1-5391FE)
[![License: MIT](https://img.shields.io/badge/license-MIT-green)](LICENSE)

Deja un PC con Windows listo para jugar **Counter-Strike 2 competitivo en FACEIT**. Aplica solo
los ajustes que tienen respaldo en mediciones, se adapta al hardware que detecta, guarda cada
valor que cambia para poder deshacerlo y te guia por la BIOS, la GPU y la configuracion del juego.

La interfaz esta en espanol y en ingles: abre en espanol si tu Windows esta en espanol y en ingles
en cualquier otro, y se cambia con el selector **Espanol / English** de la barra lateral.

![Ventana principal del CS2 Tuning Kit](docs/img/ventana.png)

- [Por que existe](#por-que-existe)
- [Perfil FACEIT Ready](#perfil-faceit-ready)
- [Antes de usar](#antes-de-usar)
- [Uso](#uso)
- [Se adapta a tu hardware](#se-adapta-a-tu-hardware)
- [Respaldo y restauracion](#respaldo-y-restauracion)
- [Tweaks](#tweaks)
- [Que muestran los benchmarks](#que-muestran-los-benchmarks)
- [Preguntas frecuentes](#preguntas-frecuentes)
- [Estructura y desarrollo](#estructura-y-desarrollo)
- [Roadmap](ROADMAP.md)

## Por que existe

Este repo empezo como un fork de
[cs2kitchen/CS2-Optimisation-Guide-For-CS2](https://github.com/cs2kitchen/CS2-Optimisation-Guide-For-CS2):
**299 capturas de CapFrameX en 70 configuraciones** de BIOS y Windows, medidas en un Ryzen 7
9800X3D con RTX 5070 Ti. No es una guia, es un log de pruebas de una sola persona.

El hardware era parecido al mio (7800X3D + 5070 Ti), asi que en vez de repetir las pruebas las
use para decidir que ajustes valen la pena, y arme una herramienta que los aplica de forma
reversible. La version 8 la generaliza: el kit detecta tu equipo y ajusta lo que recomienda,
porque lo que sirve en un X3D de un CCD no es lo mismo que en uno de dos, en un Intel hibrido o
en un portatil.

Las capturas originales estan en [`benchmarks/`](benchmarks) (ver [su aviso](benchmarks/NOTICE.md)) y el resumen en
[`docs/RESULTS.md`](docs/RESULTS.md).

## Perfil FACEIT Ready

FACEIT Anti-cheat pide **Secure Boot, TPM 2.0, HVCI (integridad de memoria), SVM/IOMMU y
Windows al dia**. El kit nunca apaga ninguna de esas cosas y te avisa si alguna falta (pestana
*FACEIT y Windows Update*).

En los benchmarks, volver a encender esas protecciones costo cerca de **9% de FPS medio pero
solo 2% de 1% low**, que es lo que se siente en partida. Es el precio de jugar FACEIT, y el kit
no intenta esquivarlo.

La unica excepcion es Windows Defender, que tiene su propia pestana con una escalera de
opciones de menos a mas riesgo: exclusiones para CS2 y Steam, nube al minimo, un acceso directo
que lo apaga solo mientras juegas y lo vuelve a encender al cerrar, y apagado total. Nada de eso
se aplica solo.

## Antes de usar

- **Necesita administrador.** Casi todo lo que cambia esta en `HKLM`, en servicios o en `powercfg`.
  `Ejecutar.cmd` pide el permiso con el aviso de Windows (UAC); la linea de comandos necesita una
  consola abierta como administrador.
- **Que toca:** las claves de registro de la tabla [Tweaks](#tweaks), el tipo de inicio de algunos
  servicios (SysMain, DiagTrack, WerSvc y Spooler, solo si los eliges), el plan de energia, dos
  ajustes de NTFS con `fsutil` y la hibernacion. Crea accesos directos en tu escritorio. Windows
  Defender solo cambia si lo pides en su pestana.
- **Que no toca nunca:** HVCI, Secure Boot, TPM, SVM/IOMMU, Windows Update, la BIOS, los drivers ni
  los archivos o la memoria del juego.
- **Respaldo:** antes de escribir guarda tu valor original (ver [Respaldo y restauracion](#respaldo-y-restauracion)).
  La primera vez, crea tambien un **punto de restauracion** con el boton de la pestana Windows.
- **Como deshacer:** **Revertir activados**, **Restaurar todo** o `-RestoreAll`. Si el kit no abriera,
  el punto de restauracion de Windows deshace todo lo que hizo.
- **Sin internet:** el kit no descarga nada, no se conecta a ningun servidor y no envia datos.
  El boton de WinUtil solo copia el comando al portapapeles.

### Desinstalar

1. Abre el kit y pulsa **Restaurar todo** (o `.\CS2-Tuning-Kit.ps1 -RestoreAll` como administrador).
2. Borra la carpeta donde descomprimiste el kit.
3. Borra `%LOCALAPPDATA%\CS2TuningKit` (respaldo, logs, checklist e idioma elegido) y, si creaste el lanzador sin
   Defender, `%ProgramData%\CS2TuningKit` y su acceso directo del escritorio.

No queda nada instalado: el kit no usa instalador ni servicios propios.

## Uso

1. Descarga **`CS2-Tuning-Kit-vX.Y.Z.zip`** de la [ultima release](https://github.com/MatiasSeb/CS2-Optimisation-Guide-For-CS2-forked/releases/latest)
   (pesa menos de 1 MB; no bajes el repo entero, que trae 3 GB de capturas).
   Descargalo solo desde esa pagina: cualquier otra copia puede venir modificada.
   Para comprobarlo, compara el SHA256 de las notas de la release (o de `SHA256SUMS.txt`) con:
   ```powershell
   (Get-FileHash .\CS2-Tuning-Kit-vX.Y.Z.zip -Algorithm SHA256).Hash
   ```
2. Descomprimelo y haz doble clic en **`Ejecutar.cmd`**. Acepta el aviso de administrador.
   Si Windows muestra "Windows protegio tu PC", pulsa *Mas informacion* > *Ejecutar de todas formas*.
3. **Punto de restauracion** (opcional, recomendado la primera vez).
4. **Detectar estado** > **Marcar recomendados** > revisa la lista > **Aplicar activados**.
5. Reinicia si aplicaste HAGS, hibernacion o servicios.

Requiere Windows 10 u 11 y **Windows PowerShell 5.1**, el que trae Windows (no PowerShell 7).
No instala nada ni necesita conexion a internet.

### Linea de comandos

```powershell
.\CS2-Tuning-Kit.ps1 -List                     # estado de cada tweak y si se recomienda para tu equipo
.\CS2-Tuning-Kit.ps1 -Apply recommended        # aplica los recomendados para tu hardware
.\CS2-Tuning-Kit.ps1 -Apply mouse,usbsus       # tweaks sueltos (Ids de -List)
.\CS2-Tuning-Kit.ps1 -Revert hags              # vuelve a tu valor original
.\CS2-Tuning-Kit.ps1 -RestoreAll               # deshace todo lo que cambio el kit
.\CS2-Tuning-Kit.ps1 -List -Lang en            # fuerza el idioma (es o en)
```

`-Apply`, `-Revert` y `-RestoreAll` necesitan una consola abierta como administrador. El codigo
de salida es la cantidad de errores (0 = todo bien), asi que sirve en scripts.

### Que hay en cada pestana

| Pestana | Para que |
|---|---|
| Windows | Los tweaks: estado detectado, aplicar, revertir, restaurar todo |
| FACEIT y Windows Update | Secure Boot, TPM, HVCI, SVM/IOMMU, Defender, parches y reinicios pendientes |
| Estado del PC | CPU, placa, BIOS, GPUs y salida de video, RAM (con aviso de EXPO/XMP), discos, plan de energia |
| Defender y juego | La escalera de Defender y el estado de Tamper Protection |
| Steam y CS2 | Rutas, cuentas, opciones de lanzamiento analizadas, respaldo de tu config |
| Opciones de lanzamiento, Settings, Audio/mouse/red | Que sirve y que es herencia de CS:GO |
| GPU, BIOS, Checklist BIOS | Guias filtradas por tu hardware y un checklist que se guarda |
| Estabilidad, Como medir | OCCT, TestMem5, CoreCycler y como medir con CapFrameX |
| Lo que NO conviene, Fuentes | Lo que el repo probo y no deberias copiar, y de donde sale cada dato |

## Se adapta a tu hardware

Al abrir, el kit arma un perfil de tu equipo (se ve en el log y en `-List`):

```
Hardware detectado: AMD Ryzen 7 7800X3D | NVIDIA GeForce RTX 5070 Ti | 144 Hz | amd, x3d, zen4, 1ccd, smt, nvidia, ddr5, expo, desktop
```

| Que detecta | Que cambia |
|---|---|
| Topologia del CPU | La mascara del acceso directo "CS2 sin Core 0": todos los hilos menos el core 0; en **X3D de dos CCD** solo el CCD con V-Cache; en **Intel hibrido** solo los P-cores; sin SMT se quita un solo hilo |
| Frecuencia del monitor | `-refresh` y el cap de FPS para G-Sync/FreeSync (Hz - 3) |
| RAM a velocidad JEDEC | Aviso de que EXPO/XMP no esta activo, que es el ajuste de BIOS con mas efecto en 1% low |
| Portatil | No recomienda plan Maximo rendimiento, apagar hibernacion ni la suspension USB |
| Disco mecanico | No recomienda apagar SysMain |
| Impresora local | No recomienda apagar el Spooler |
| Sin GPU dedicada | No recomienda HAGS |
| AMD o Intel, Zen 3/4/5, X3D, NVIDIA/AMD/Intel Arc, DDR4/DDR5 | Las guias y el checklist de BIOS muestran solo lo que aplica: EXPO o XMP, SVM o VT-x, PBO o undervolt por offset, panel de NVIDIA o Adrenalin |

Un tweak que no encaja con tu equipo se muestra con el motivo y queda fuera de "recomendados",
pero lo puedes aplicar igual.

## Respaldo y restauracion

Antes de escribir cualquier valor (registro, servicios, plan de energia, `fsutil`, Defender) el
kit guarda el que habia en `%LOCALAPPDATA%\CS2TuningKit\backup.json`.

- **Revertir activados** vuelve a *tu* valor, no al default de Windows. Si aplicas dos veces, se conserva el original.
- **Restaurar todo** (o `-RestoreAll`) deshace todo, lo ultimo primero.
- Si algo no se puede restaurar, queda en el respaldo para reintentar; nunca se pierde.
- Si un tweak no tiene respaldo (lo aplico otra herramienta o la v7), revertir usa el default de Windows y el log lo dice.

Todo queda registrado en `%LOCALAPPDATA%\CS2TuningKit\logs\` (boton **Abrir logs**).

## Tweaks

| Id | Ajuste | Impacto | Recomendado |
|---|---|---|---|
| `affin` | Acceso directo que lanza CS2 sin el core 0 | **Alto**: 1% low +7% en los benchmarks | si |
| `mouse` | Sin aceleracion del mouse | Alto (consistencia de aim) | si |
| `usbsus` | Sin suspension selectiva USB | Alto (micro-cortes de mouse) | si, salvo portatil |
| `power` | Plan Maximo rendimiento | Medio | si, salvo portatil |
| `dvr` | Sin Game Bar ni grabacion de fondo | Medio | si |
| `gmode` | Game Mode **encendido** | Bajo (apagarlo fue ruido) | si |
| `pthrot` | Sin Power Throttling | Medio | si |
| `mmcss` | MMCSS sin reserva de CPU de fondo | Medio | si |
| `games` | MMCSS: prioridad alta a la tarea Games | Medio | si |
| `cs2prio` | Prioridad High permanente para cs2.exe (IFEO) | Medio | |
| `hags` | Planificacion de GPU por hardware | Variable, requiere reinicio | |
| `nagle` | Sin algoritmo de Nagle | Bajo | |
| `netthr` | Sin throttling de red multimedia | Bajo | |
| `prio` | Win32PrioritySeparation 0x26 | Bajo, discutido | |
| `hiber` | Sin hibernacion ni Fast Startup | Bajo | |
| `sysmain` | Sin SysMain | Bajo | salvo HDD |
| `ntfs` | NTFS sin last access ni nombres 8.3 | Bajo | |
| `telem` | Sin telemetria (DiagTrack) | Privacidad | |
| `wer` | Sin Windows Error Reporting | Marginal | |
| `spool` | Sin cola de impresion | Marginal | |
| `visual` | Efectos visuales al minimo | Nulo en CS2 | |

## Que muestran los benchmarks

Resumen completo en [`docs/RESULTS.md`](docs/RESULTS.md). Lo que decidio como funciona el kit:

- **Los tweaks de Windows casi no mueven los numeros.** Game Mode, plan de energia, pantalla
  completa exclusiva, driver de chipset y la utilidad de Chris Titus quedaron dentro del ruido
  entre corridas (alrededor de 1%).
- **La excepcion es donde corre el juego.** Sacar el core 0 subio el 1% low ~7%, y volver a
  ponerlo en otra configuracion lo bajo ~6%. Por eso el acceso directo con afinidad es el unico
  tweak de impacto alto, y su mascara depende de tu CPU.
- **La memoria importa.** EXPO mas ajuste de timings subio el 1% low ~4%.
- **BCLK sobre 100 no vale.** De +1% a -3% segun la prueba, con riesgo para los NVMe en placas sin
  generador de reloj externo.
- **FACEIT cuesta ~2% de 1% low.** Se acepta.

Recuerda que los numeros son de otro equipo: usalos como direccion y mide el tuyo con CapFrameX
(pestana *Como medir*).

## Preguntas frecuentes

**Me pueden banear por usar esto?**
No toca el juego ni su memoria: cambia configuracion de Windows, crea accesos directos y lee
archivos de Steam. Nada de eso lo detecta VAC ni FACEIT como trampa, y el perfil esta pensado
justamente para no romper los requisitos de FACEIT.

**Windows dice que el script no esta firmado o no lo deja ejecutar.**
Usa `Ejecutar.cmd`, que lo abre con `-ExecutionPolicy Bypass` solo para ese proceso. No cambia la
politica de tu sistema.

**Apague Defender desde el kit y sigue encendido.**
Tamper Protection lo impide en silencio. Hay que apagarla a mano en Seguridad de Windows; el kit
no lo hace a proposito. La pestana Defender te dice si esta activa.

**Revertir no dejo las cosas como estaban.**
Si el tweak lo aplico la v7 u otra herramienta, no hay respaldo y se usa el default de Windows.
Revisa el log; si fue otra cosa, abre un issue con el log adjunto.

**Mi monitor es de 240/300 Hz y el kit dice 144.**
El kit muestra lo que Windows tiene configurado. Subelo en Configuracion > Pantalla >
Configuracion avanzada de pantalla, y revisa que el cable sea DisplayPort.

**Como cambio el idioma?**
Con el selector **Espanol / English** de la barra lateral (la ventana se vuelve a abrir en el
idioma nuevo y queda guardado), o con `-Lang en` en la linea de comandos.

## Estructura y desarrollo

```
CS2-Tuning-Kit.ps1        entrada: interfaz o linea de comandos
Ejecutar.cmd              doble clic
src/
  CS2TuningKit.psd1/.psm1 modulo (version)
  lib/Core.ps1            rutas, log, respaldo de valores originales, Steam/CS2
  lib/I18n.ps1            idioma: T / TF traducen los textos del codigo
  lib/Hardware.ps1        perfil de hardware, mascara de afinidad, etiquetas
  lib/Tweaks.ps1          cada tweak (aplicar/detectar), catalogo y reglas de hardware
  lib/Diagnostics.ps1     FACEIT, Windows Update, Defender, CS2, equipo
  ui/MainWindow.xaml      interfaz WPF
  ui/Gui.ps1              eventos de la interfaz
  data/guides.psd1        textos de las guias, filtrados por hardware
  data/bios-checklist.psd1
  data/i18n.en*.psd1      traducciones al ingles
tests/SelfTest.ps1        pruebas (no tocan el sistema)
tools/Measure-Benchmarks.ps1
tools/Build-Release.ps1   ZIP de distribucion y notas de la release
benchmarks/               capturas CapFrameX originales (de cs2kitchen)
docs/                     resultados e imagenes
```

```powershell
powershell -ExecutionPolicy Bypass -File .\tests\SelfTest.ps1   # pruebas
powershell -ExecutionPolicy Bypass -File .\tools\Build-Release.ps1   # ZIP de distribucion en dist\
```

Para publicar una version: sube `ModuleVersion` en `src\CS2TuningKit.psd1`, agrega su seccion en
`CHANGELOG.md` y empuja un tag `vX.Y.Z`. GitHub Actions corre las pruebas, arma el ZIP y crea la
release con las notas del changelog.

Las pruebas cubren la deteccion de hardware con CPUs de ejemplo, las mascaras de afinidad, el
respaldo y la restauracion (sobre una clave de prueba en HKCU), los datos de las guias, que la
ventana completa se construya en espanol y en ingles, y que en ingles no quede texto en espanol. GitHub Actions las corre en cada push junto con PSScriptAnalyzer.

Para aportar, lee [CONTRIBUTING.md](CONTRIBUTING.md). Para reportar un problema de seguridad, lee
[SECURITY.md](SECURITY.md). Lo que viene esta en [ROADMAP.md](ROADMAP.md)
y los cambios en [CHANGELOG.md](CHANGELOG.md).

## Creditos

- Benchmarks: [cs2kitchen/CS2-Optimisation-Guide-For-CS2](https://github.com/cs2kitchen/CS2-Optimisation-Guide-For-CS2).
- Varias ideas de tweaks: [WinUtil de Chris Titus Tech](https://github.com/ChrisTitusTech/winutil). El kit no lo ejecuta, solo copia el comando.
- Herramientas que recomiendan las guias: CapFrameX, OCCT, TestMem5, y-cruncher, CoreCycler, HWiNFO.

## Licencia y aviso

MIT para el kit (ver [LICENSE](LICENSE)). Las capturas de `benchmarks/` son del repo original
de cs2kitchen y no estan cubiertas por esa licencia (ver [benchmarks/NOTICE.md](benchmarks/NOTICE.md)).

El kit cambia configuracion del sistema. Todo es reversible desde el propio kit, pero usalo bajo
tu responsabilidad y mide antes y despues: lo que funciona en un equipo no siempre funciona en otro.
