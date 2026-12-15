# Changelog

Cada version tiene sus notas en espanol y debajo, desplegable, en ingles.
Each version has its notes in Spanish and, below them, a collapsible English version.

## 8.1.0

### Seguridad
- El acceso directo "Jugar CS2 (sin Defender)" corre como administrador un script que estaba en
  `%LOCALAPPDATA%`, donde cualquier programa del usuario podia editarlo. Ahora el script vive en
  `%ProgramData%\CS2TuningKit`, que solo pueden escribir Administradores y SYSTEM. La pestana
  Defender avisa si tu acceso directo es de la v8.0 para que lo vuelvas a crear.

### Corregido
- Aplicar el plan Maximo rendimiento creaba una copia nueva del plan cada vez.
- Si `powercfg`, `fsutil` o un servicio fallaban, el tweak quedaba como aplicado sin aviso. Ahora
  el error sale en el log y en el resumen.
- Revertir un servicio que estaba en "Automatico (inicio retrasado)" lo dejaba en Automatico.
- "Restaurar todo" no borraba el acceso directo "CS2 sin Core 0".
- Un servicio que no existe en tu Windows (por ejemplo DiagTrack en LTSC) ya no da error al aplicar.

### Nuevo
- Interfaz en ingles. El idioma sale del de Windows (espanol si Windows esta en espanol, ingles en
  cualquier otro) y se cambia con el selector Espanol / English de la barra lateral, que queda
  guardado. En consola: `-Lang es` o `-Lang en`. El checklist de BIOS conserva lo marcado al
  cambiar de idioma.
- README, resultados, roadmap y guia para contribuir en ingles; politica de seguridad, changelog
  y plantillas de issues y PR bilingues.
- `benchmarks/NOTICE.md` deja claro que las capturas son de cs2kitchen y no estan bajo la
  licencia MIT del kit. Las capturas siguen fuera del ZIP, pero el aviso va dentro.
- Aplicar y Revertir muestran la lista de cambios y piden confirmacion; al final dicen cuantos
  salieron bien y cuales fallaron.
- La release trae el SHA256 del ZIP (`SHA256SUMS.txt` y en las notas).

<details><summary>English</summary>

#### Security
- The "Jugar CS2 (sin Defender)" shortcut ran, as administrator, a script stored in
  `%LOCALAPPDATA%`, where any user program could edit it. The script now lives in
  `%ProgramData%\CS2TuningKit`, which only Administrators and SYSTEM can write. The Defender tab
  warns you if your shortcut comes from v8.0 so you can create it again.

#### Fixed
- Applying the Ultimate Performance plan created a new copy of the plan every time.
- If `powercfg`, `fsutil` or a service failed, the tweak was marked as applied without warning. The
  error now shows in the log and in the summary.
- Reverting a service that was "Automatic (delayed start)" left it as Automatic.
- "Restore all" did not delete the "CS2 sin Core 0" shortcut.
- A service that does not exist on your Windows (for example DiagTrack on LTSC) no longer errors
  when applying.

#### New
- English interface. The language follows Windows (Spanish on a Spanish Windows, English on any
  other) and can be changed with the Espanol / English selector in the sidebar, which is saved. On
  the command line: `-Lang es` or `-Lang en`. The BIOS checklist keeps what you ticked when you
  switch languages.
- English README, results, roadmap and contributing guide; bilingual security policy, changelog
  and issue and PR templates.
- `benchmarks/NOTICE.md` makes clear that the captures are by cs2kitchen and are not under the
  kit's MIT license. The captures are still left out of the ZIP, but the notice goes in it.
- Apply and Revert show the list of changes and ask for confirmation; at the end they say how many
  succeeded and which ones failed.
- The release includes the ZIP's SHA256 (`SHA256SUMS.txt` and in the notes).

</details>

## 8.0.0

### Nuevo
- Deteccion de hardware (CPU, GPU, RAM, monitor, portatil, discos, impresoras). Los tweaks que no
  encajan con el equipo se marcan con el motivo y salen de "recomendados".
- Mascara de afinidad segun la topologia: X3D de dos CCD usa solo el CCD con V-Cache, Intel
  hibrido solo P-cores, sin SMT se quita un solo hilo.
- `-refresh` y el cap de FPS se calculan con los Hz detectados (antes fijos en 300).
- Guias y checklist de BIOS filtrados por hardware (AMD/Intel, Zen 3/4/5, X3D, NVIDIA/AMD/Intel Arc, DDR4/DDR5, EXPO).
- Respaldo de valores originales en `backup.json`: revertir vuelve a tu valor, no al default de Windows.
- Boton "Restaurar todo" y `-RestoreAll`.
- Log a archivo en `%LOCALAPPDATA%\CS2TuningKit\logs\` y boton "Abrir logs".
- Linea de comandos: `-List`, `-Apply`, `-Revert`, `-RestoreAll`.
- `tools/Measure-Benchmarks.ps1` y `docs/RESULTS.md` con las conclusiones de los 299 benchmarks.
- El acceso directo "CS2 sin Core 0" pasa a recomendado (fue el tweak de Windows con mas efecto: 1% low +7%).
- Pruebas automaticas (`tests/SelfTest.ps1`) y CI en GitHub Actions.
- README con captura, preguntas frecuentes, ROADMAP, CONTRIBUTING y plantillas de issues y PR.
- Release en GitHub con un ZIP listo para doble clic (`tools/Build-Release.ps1` y workflow por tag).

### Corregido
- "Exportar config de CS2" y "Crear acceso directo de partida" no mostraban su resultado en el log.
- "Marcar recomendados" decia 4 ajustes cuando marcaba 8.
- cs2.exe solo se buscaba en la ruta por defecto de Steam; ahora usa la ruta real de Steam.
- La deteccion de EXPO/XMP asumia DDR5 (todo bajo 5000 MT/s era "sin EXPO").
- WMI reporta 143 Hz para un monitor de 144 Hz: se redondea al valor comercial.

### Cambiado
- El script unico de 3000 lineas se separo en modulo, interfaz (XAML aparte) y datos.
- Algunos textos del checklist de BIOS cambiaron para cubrir AMD e Intel; esos items vuelven a
  quedar sin marcar la primera vez.

<details><summary>English</summary>

#### New
- Hardware detection (CPU, GPU, RAM, monitor, laptop, disks, printers). Tweaks that do not fit the
  PC are marked with the reason and left out of "recommended".
- Affinity mask based on topology: two-CCD X3D uses only the V-Cache CCD, hybrid Intel only the
  P-cores, without SMT a single thread is removed.
- `-refresh` and the FPS cap are calculated from the detected Hz (they used to be fixed at 300).
- Guides and BIOS checklist filtered by hardware (AMD/Intel, Zen 3/4/5, X3D, NVIDIA/AMD/Intel Arc, DDR4/DDR5, EXPO).
- Backup of original values in `backup.json`: reverting goes back to your value, not the Windows default.
- "Restore all" button and `-RestoreAll`.
- File log in `%LOCALAPPDATA%\CS2TuningKit\logs\` and "Open logs" button.
- Command line: `-List`, `-Apply`, `-Revert`, `-RestoreAll`.
- `tools/Measure-Benchmarks.ps1` and `docs/RESULTS.md` with the conclusions from the 299 benchmarks.
- The "CS2 sin Core 0" shortcut becomes recommended (it was the Windows tweak with the biggest effect: 1% low +7%).
- Automated tests (`tests/SelfTest.ps1`) and CI on GitHub Actions.
- README with screenshot, FAQ, ROADMAP, CONTRIBUTING and issue and PR templates.
- GitHub release with a ready-to-run ZIP (`tools/Build-Release.ps1` and a tag workflow).

#### Fixed
- "Export CS2 config" and "Create game shortcut" did not show their result in the log.
- "Select recommended" said 4 tweaks when it selected 8.
- cs2.exe was only searched for in Steam's default path; it now uses Steam's real path.
- EXPO/XMP detection assumed DDR5 (anything under 5000 MT/s was "no EXPO").
- WMI reports 143 Hz for a 144 Hz monitor: it is rounded to the commercial value.

#### Changed
- The single 3000-line script was split into a module, the interface (separate XAML) and data.
- Some BIOS checklist texts changed to cover AMD and Intel; those items show as unticked again the
  first time.

</details>

## 7.0.0
- Version de un solo archivo (`CS2-Tuning-Kit-WPF.ps1`), hecha para un 7800X3D + RTX 5070 Ti + 300 Hz.

<details><summary>English</summary>

- Single-file version (`CS2-Tuning-Kit-WPF.ps1`), made for a 7800X3D + RTX 5070 Ti + 300 Hz.

</details>
