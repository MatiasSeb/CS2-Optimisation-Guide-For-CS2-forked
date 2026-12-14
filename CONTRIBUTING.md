# Como contribuir

**Espanol** | [English](CONTRIBUTING.en.md)

Gracias por querer aportar. El kit tiene una regla: **cada cambio tiene que poder deshacerse y,
si promete rendimiento, tiene que venir con una medicion**.

## Reportar un problema

Usa la plantilla "Reporte de bug" e incluye:

- La salida de `.\CS2-Tuning-Kit.ps1 -List` (trae tu perfil de hardware).
- El log del dia, en `%LOCALAPPDATA%\CS2TuningKit\logs\` (boton **Abrir logs**).

## Proponer un tweak

1. Mide antes y despues con CapFrameX: minimo 3 corridas de 60 s en el mismo mapa y la misma ruta.
2. Abre un issue con la plantilla "Propuesta de tweak o mejora" y pega FPS medio, 1% low y 0.1% low
   (puedes resumir tus capturas con `tools/Measure-Benchmarks.ps1`).
3. Si encaja en el perfil FACEIT Ready, se implementa.

## Implementar un tweak

En `src/lib/Tweaks.ps1`:

1. `Invoke-MiTweak -Apply $true/$false`. Escribe con `Set-RegValue` / `Remove-RegValue`, o llama un
   `Backup-*` / `Add-JournalEntry` antes de tocar servicios, `powercfg` u otra cosa, para que el
   valor original quede respaldado.
2. `Test-MiTweak`, que devuelve `New-State "ok"|"no"|"partial"|"other"|"na" "detalle"`.
3. Una entrada en `$script:Tweaks` (Id corto, nombre, descripcion con la evidencia, impacto).
4. Si no conviene en cierto hardware, una regla en `$script:TweakFit` que devuelva el motivo.

Textos de guias: `src/data/guides.psd1`. Usa `When="etiquetas"` para bloques que dependen del
hardware y `{CPU}`, `{GPU}`, `{HZ}`, `{RAM}`, `{CAP}` en vez de valores fijos.

## Traducciones

El codigo se escribe en espanol y la interfaz se traduce al mostrarla (`T "texto"`, o
`TF "plantilla {0}" valor` cuando hay partes variables). Las traducciones al ingles estan en:

- `src/data/i18n.en.psd1`: textos del codigo y de `MainWindow.xaml`.
- `src/data/i18n.en.guides.psd1`: bloques de `guides.psd1` y puntos de `bios-checklist.psd1`.

Si agregas o cambias un texto visible, agrega o actualiza su par `@{ es = '...'; en = '...' }`.
`{0}`, `{1}` y `{CPU}`, `{HZ}`... tienen que quedar iguales en las dos versiones. `SelfTest.ps1`
abre la ventana en ingles y falla si algun texto sigue en espanol.

## Antes de abrir el PR

```powershell
powershell -ExecutionPolicy Bypass -File .\tests\SelfTest.ps1
```

- Todo en Windows PowerShell 5.1, sin dependencias externas.
- Textos en espanol, sin tildes (PowerShell 5.1 lee los .ps1 sin BOM como ANSI).
- Agrega una linea en `CHANGELOG.md`.
