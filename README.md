# CS2 Tuning Kit

Herramienta para Windows que deja un PC listo para jugar **Counter-Strike 2 competitivo con
FACEIT**: aplica los ajustes de Windows que tienen sentido, se adapta al hardware que detecta,
respalda cada valor que cambia y te explica la BIOS, la GPU y la configuracion del juego.

Las decisiones salen de **299 capturas de CapFrameX** en 70 configuraciones distintas
(carpeta [`benchmarks/`](benchmarks), resumen en [`docs/RESULTS.md`](docs/RESULTS.md)).

## Perfil FACEIT Ready

FACEIT Anti-cheat pide Secure Boot, TPM 2.0, HVCI (integridad de memoria), SVM/IOMMU y Windows
al dia. En los benchmarks, volver a encender esas protecciones costo ~9% de FPS medio pero solo
~2% de 1% low. El kit **nunca** apaga ninguna de ellas, y te avisa si alguna falta.

La unica excepcion es Windows Defender, que tiene su propia pestana con una escalera de opciones
(exclusiones, nube, acceso directo que lo apaga solo mientras juegas, apagado total). Nada de eso
se aplica solo.

## Uso

1. Descarga el repo (Code > Download ZIP) y descomprimelo.
2. Doble clic en **`Ejecutar.cmd`** y acepta el aviso de administrador.
3. Pulsa **Detectar estado**, despues **Marcar recomendados**, revisa la lista y pulsa **Aplicar activados**.

Antes de aplicar nada puedes crear un punto de restauracion con el boton del mismo nombre.

Requiere Windows 10/11 y **Windows PowerShell 5.1** (el que viene con Windows, no PowerShell 7).

### Linea de comandos

```powershell
.\CS2-Tuning-Kit.ps1 -List                     # estado de cada tweak y si se recomienda para tu equipo
.\CS2-Tuning-Kit.ps1 -Apply recommended        # aplica los recomendados para tu hardware
.\CS2-Tuning-Kit.ps1 -Apply mouse,usbsus       # aplica tweaks sueltos (Ids de -List)
.\CS2-Tuning-Kit.ps1 -Revert hags              # vuelve a tu valor original
.\CS2-Tuning-Kit.ps1 -RestoreAll               # deshace todo lo que cambio el kit
```

Aplicar y revertir necesitan una consola abierta como administrador. El codigo de salida es la
cantidad de errores (0 = todo bien).

## Se adapta a tu hardware

Al abrir, el kit detecta CPU, GPU, RAM, monitor y tipo de equipo, y con eso:

| Que detecta | Que cambia |
|---|---|
| Topologia del CPU | La mascara del acceso directo "CS2 sin Core 0": todos los hilos menos el core 0; en **X3D de dos CCD** solo el CCD con V-Cache; en **Intel hibrido** solo los P-cores |
| Frecuencia del monitor | `-refresh` y el cap de FPS para G-Sync/FreeSync (Hz - 3) |
| RAM a velocidad JEDEC | Aviso de que EXPO/XMP no esta activo |
| Portatil | No recomienda plan Maximo rendimiento, apagar hibernacion ni la suspension USB |
| Disco mecanico | No recomienda apagar SysMain |
| Impresora local | No recomienda apagar el Spooler |
| AMD o Intel, Zen 3/4/5, X3D, GPU NVIDIA/AMD/Intel | Las guias y el checklist de BIOS muestran solo lo que aplica a tu equipo (EXPO o XMP, SVM o VT-x, PBO o undervolt por offset, panel de NVIDIA o Adrenalin...) |

Un tweak que no encaja con tu equipo se muestra con el motivo y queda fuera de "recomendados",
pero lo puedes aplicar igual.

## Respaldo y restauracion

Antes de escribir cualquier valor (registro, servicios, plan de energia, `fsutil`, Defender) el
kit guarda el valor que habia en `%LOCALAPPDATA%\CS2TuningKit\backup.json`. Por eso:

- **Revertir** vuelve a *tu* valor, no al default de Windows. Si aplicas dos veces, se conserva el original.
- **Restaurar todo** deshace todo en orden inverso.
- Si algo no se puede restaurar, queda en el respaldo para reintentar; nunca se pierde.
- Si un tweak no tiene respaldo (lo aplico otra herramienta o una version anterior), revertir usa el default de Windows y el log lo dice.

Todo lo que hace queda en `%LOCALAPPDATA%\CS2TuningKit\logs\` (boton **Abrir logs**).

## Tweaks

| Id | Ajuste | Impacto | Recomendado |
|---|---|---|---|
| `affin` | Acceso directo que lanza CS2 sin el core 0 | Alto: 1% low +7% en los benchmarks | si |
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
| `sysmain` | Sin SysMain | Bajo | |
| `ntfs` | NTFS sin last access ni nombres 8.3 | Bajo | |
| `telem` | Sin telemetria (DiagTrack) | Privacidad | |
| `wer` | Sin Windows Error Reporting | Marginal | |
| `spool` | Sin cola de impresion | Marginal | |
| `visual` | Efectos visuales al minimo | Nulo en CS2 | |

## Estructura

```
CS2-Tuning-Kit.ps1        entrada: interfaz o linea de comandos
Ejecutar.cmd              doble clic
src/
  CS2TuningKit.psd1/.psm1 modulo
  lib/Core.ps1            rutas, log, respaldo de valores originales, Steam/CS2
  lib/Hardware.ps1        perfil de hardware, mascara de afinidad, etiquetas
  lib/Tweaks.ps1          cada tweak (aplicar/detectar) y el catalogo
  lib/Diagnostics.ps1     FACEIT, Windows Update, Defender, CS2, equipo
  ui/MainWindow.xaml      interfaz WPF
  ui/Gui.ps1              eventos de la interfaz
  data/guides.psd1        textos de las guias, filtrados por hardware
  data/bios-checklist.psd1
tests/SelfTest.ps1        pruebas (no tocan el sistema)
tools/Measure-Benchmarks.ps1
benchmarks/               capturas CapFrameX originales
docs/RESULTS.md           resumen de los benchmarks
```

## Desarrollo

```powershell
powershell -ExecutionPolicy Bypass -File .\tests\SelfTest.ps1
```

Las pruebas cubren la deteccion de hardware con CPUs de ejemplo, las mascaras de afinidad, el
respaldo y la restauracion (sobre una clave de prueba en HKCU), los datos de las guias y que la
ventana completa se construya. GitHub Actions las corre en cada push junto con PSScriptAnalyzer.

Para agregar un tweak: escribe `Invoke-X` (usando `Set-RegValue`/`Remove-RegValue` o un
`Backup-*` para que se respalde) y `Test-X` en `src/lib/Tweaks.ps1`, agregalo a
`$script:Tweaks` y, si depende del hardware, una regla en `$script:TweakFit`.

## Creditos

- Benchmarks: [cs2kitchen/CS2-Optimisation-Guide-For-CS2](https://github.com/cs2kitchen/CS2-Optimisation-Guide-For-CS2).
- Varias ideas de tweaks: [WinUtil de Chris Titus Tech](https://github.com/ChrisTitusTech/winutil) (el kit no lo ejecuta, solo copia el comando).

## Aviso

Cambia configuracion del sistema. Todo es reversible desde el propio kit, pero usalo bajo tu
responsabilidad y mide antes y despues con CapFrameX: lo que funciona en un equipo no siempre
funciona en otro.

## Licencia

MIT para el kit (ver [LICENSE](LICENSE)). Las capturas de `benchmarks/` son del repo original de cs2kitchen.
