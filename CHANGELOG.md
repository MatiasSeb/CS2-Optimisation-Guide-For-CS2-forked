# Changelog

## Sin publicar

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
- Aplicar y Revertir muestran la lista de cambios y piden confirmacion; al final dicen cuantos
  salieron bien y cuales fallaron.
- La release trae el SHA256 del ZIP (`SHA256SUMS.txt` y en las notas).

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

## 7.0.0
- Version de un solo archivo (`CS2-Tuning-Kit-WPF.ps1`), hecha para un 7800X3D + RTX 5070 Ti + 300 Hz.
