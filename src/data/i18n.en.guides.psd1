# Traducciones al ingles de las guias (guides.psd1) y del checklist de BIOS
# (bios-checklist.psd1). Mismo formato que i18n.en.psd1.
#   - 'es' es el bloque X completo, tal cual esta en el archivo original.
#   - {CPU} {GPU} {HZ} {RAM} {CAP} deben aparecer igual en 'en'.
#   - Si cambias un texto en guides.psd1, actualiza aqui su 'es' o la guia
#     se va a mostrar en espanol (SelfTest lo detecta).
@{
    Strings = @(
        @{ es = 'Esta guia esta escrita para NVIDIA. En AMD el panel es Adrenalin: Radeon Anti-Lag en vez de Modo de baja latencia, Radeon Chill y Enhanced Sync apagados, y FreeSync en vez de G-Sync. El resto de la idea (no hagas OC para CS2) vale igual.'
           en = 'This guide is written for NVIDIA. On AMD the panel is Adrenalin: Radeon Anti-Lag instead of Low Latency Mode, Radeon Chill and Enhanced Sync off, and FreeSync instead of G-Sync. The rest of the idea (do not overclock for CS2) still applies.' }
        @{ es = 'Esta guia esta escrita para NVIDIA. En Intel Arc usa Intel Graphics Software: Low Latency activado y VSync apagado. El resto de la idea vale igual.'
           en = 'This guide is written for NVIDIA. On Intel Arc use Intel Graphics Software: Low Latency on and VSync off. The rest of the idea still applies.' }
        @{ es = 'Lo incomodo primero: el OC de GPU no te va a dar FPS en CS2.'
           en = 'The awkward part first: a GPU overclock will not give you FPS in CS2.' }
        @{ es = 'A 1080p en CS2 el cuello de botella casi siempre es la CPU. En el repo de referencia, la carpeta ''16. gpu oc 1'' dio 1014 FPS promedio contra ~1020 de las pruebas vecinas sin OC. Es ruido.'
           en = 'At 1080p in CS2 the bottleneck is almost always the CPU. In the reference repo, the folder ''16. gpu oc 1'' averaged 1014 FPS versus ~1020 for the neighboring runs without OC. That is noise.' }
        @{ es = 'Lo que si sirve de esta seccion es el panel de NVIDIA y el undervolt. Si solo juegas CS2, saltate la parte de overclock.'
           en = 'What does help in this section is the NVIDIA panel and the undervolt. If you only play CS2, skip the overclock part.' }
        @{ es = 'MSI Afterburner: el estandar. Para RTX 50 necesitas una version con soporte Blackwell (RTX 50); si no detecta bien la tarjeta, busca la beta mas reciente en Guru3D.'
           en = 'MSI Afterburner: the standard. For RTX 50 you need a version with Blackwell (RTX 50) support; if it does not detect the card properly, look for the latest beta on Guru3D.' }
        @{ es = 'El software de la marca de tu tarjeta (ASUS GPU Tweak, MSI Center, Gigabyte Control Center...) es la alternativa si Afterburner falla.'
           en = 'Your card brand''s software (ASUS GPU Tweak, MSI Center, Gigabyte Control Center...) is the alternative if Afterburner fails.' }
        @{ es = 'No uses los dos a la vez: se pelean por el control del clock.'
           en = 'Do not run both at once: they fight over clock control.' }
        @{ es = 'Para medir: CapFrameX. Para estresar: 3DMark Steel Nomad o Port Royal. Furmark sirve para temperatura, no para validar estabilidad.'
           en = 'To measure: CapFrameX. To stress: 3DMark Steel Nomad or Port Royal. Furmark is for temperature, not for validating stability.' }
        @{ es = 'B. Panel de NVIDIA  (esto si importa para CS2)'
           en = 'B. NVIDIA panel  (this does matter for CS2)' }
        @{ es = 'Administrar configuracion 3D > Configuracion del programa > cs2.exe'
           en = 'Manage 3D settings > Program settings > cs2.exe' }
        @{ es = 'Modo de baja latencia .............. Ultra
Administracion de energia .......... Prefiere rendimiento maximo
Sincronizacion vertical ............ Desactivada
Frecuencia de actualizacion ........ La mas alta disponible
Filtrado de texturas - Calidad ..... Alto rendimiento
Optimizacion de subprocesos ........ Activada
Escalado ........................... Sin escalado, realizado en GPU
Suavizado de contornos ............. Controlado por la aplicacion'
           en = 'Low Latency Mode ................... Ultra
Power management mode .............. Prefer maximum performance
Vertical sync ...................... Off
Preferred refresh rate ............. Highest available
Texture filtering - Quality ........ High performance
Threaded optimization .............. On
Scaling ............................ No scaling, performed on GPU
Antialiasing - Mode ................ Application-controlled' }
        @{ es = 'Si activas NVIDIA Reflex dentro de CS2, pon el modo de baja latencia en ''Activado'' y no en ''Ultra'': hacen lo mismo y se pisan.'
           en = 'If you enable NVIDIA Reflex inside CS2, set Low Latency Mode to ''On'' and not ''Ultra'': they do the same thing and step on each other.' }
        @{ es = 'B2. G-Sync: dos caminos validos'
           en = 'B2. G-Sync: two valid paths' }
        @{ es = 'Sin cap: G-Sync off, VSync off, fps_max 0. Latencia minima bruta, pero con tearing y mas calor.'
           en = 'No cap: G-Sync off, VSync off, fps_max 0. Lowest raw latency, but with tearing and more heat.' }
        @{ es = 'Con cap: G-Sync on, VSync ON en el panel (NO en el juego), fps_max {CAP}. Latencia un pelo mayor pero mucho mas estable y sin tearing.'
           en = 'With a cap: G-Sync on, VSync ON in the panel (NOT in the game), fps_max {CAP}. Slightly higher latency but much more stable and no tearing.' }
        @{ es = 'Con {HZ}Hz y cientos de FPS sin cap, G-Sync no hace nada: estas muy por sobre su rango.'
           en = 'At {HZ}Hz and hundreds of uncapped FPS, G-Sync does nothing: you are far above its range.' }
        @{ es = 'B3. Dentro de CS2'
           en = 'B3. Inside CS2' }
        @{ es = 'NVIDIA Reflex: Activado + Boost'
           en = 'NVIDIA Reflex: Enabled + Boost' }
        @{ es = 'Modo de pantalla: Pantalla completa (NO ventana sin bordes)'
           en = 'Display mode: Fullscreen (NOT borderless window)' }
        @{ es = 'Procesamiento multinucleo: Activado'
           en = 'Multicore rendering: Enabled' }
        @{ es = 'C. Undervolt  (mas util que el overclock)'
           en = 'C. Undervolt  (more useful than overclocking)' }
        @{ es = 'Baja temperatura y consumo, y suele SUBIR el clock sostenido porque la tarjeta deja de recortarse sola por limite de potencia.'
           en = 'It lowers temperature and power draw, and it often RAISES the sustained clock because the card stops throttling itself at its power limit.' }
        @{ es = '1. En Afterburner, Ctrl+F abre el editor de curva voltaje/frecuencia.'
           en = '1. In Afterburner, Ctrl+F opens the voltage/frequency curve editor.' }
        @{ es = '2. Elige un voltaje objetivo. Para Blackwell parte en 925 mV.'
           en = '2. Pick a target voltage. For Blackwell start at 925 mV.' }
        @{ es = '3. Arrastra ese punto hasta la frecuencia deseada (ej. 2800 MHz).'
           en = '3. Drag that point up to the frequency you want (e.g. 2800 MHz).' }
        @{ es = '4. Con el punto seleccionado, Shift + clic en todos los de la derecha y arrastralos abajo para aplanar la curva.'
           en = '4. With the point selected, Shift + click every point to its right and drag them down to flatten the curve.' }
        @{ es = '5. Enter para aplicar, guarda en un perfil, y prueba 30 min de carga real.'
           en = '5. Enter to apply, save it to a profile, and test 30 min of real load.' }
        @{ es = '6. Si hay artefactos o cuelgue del driver, baja 15 MHz y repite.'
           en = '6. If there are artifacts or a driver crash, drop 15 MHz and repeat.' }
        @{ es = 'Objetivo realista: misma performance con 40-60W menos y 5-10 C menos.'
           en = 'Realistic goal: same performance with 40-60W less and 5-10 C cooler.' }
        @{ es = 'D. Overclock  (opcional, inutil para CS2)'
           en = 'D. Overclock  (optional, useless for CS2)' }
        @{ es = '1. Power Limit al maximo del slider.'
           en = '1. Power Limit to the slider''s maximum.' }
        @{ es = '2. Core Clock: +25 MHz, test 20 min, repetir hasta que falle. Luego baja 50 MHz del ultimo estable. En RTX 50 (Blackwell) suele dar +150 a +300.'
           en = '2. Core Clock: +25 MHz, test 20 min, repeat until it fails. Then drop 50 MHz from the last stable value. On RTX 50 (Blackwell) it usually gives +150 to +300.' }
        @{ es = '3. Memory Clock: +100 MHz por paso. La GDDR6X/GDDR7 tiene correccion de errores, asi que NO veras artefactos: veras PERDIDA de rendimiento al pasarte. Hay que medir FPS en cada paso, no solo mirar si crashea.'
           en = '3. Memory Clock: +100 MHz per step. GDDR6X/GDDR7 has error correction, so you will NOT see artifacts: you will see a performance LOSS when you go too far. You have to measure FPS at every step, not just watch for crashes.' }
        @{ es = '4. Curva de ventiladores personalizada.'
           en = '4. Custom fan curve.' }
        @{ es = 'Un cuelgue del driver (pantalla negra que vuelve) no rompe nada. Si no marcaste ''aplicar al inicio'', al reiniciar se pierde el OC.'
           en = 'A driver crash (black screen that comes back) does not break anything. If you did not tick ''apply at startup'', the OC is lost on restart.' }
        @{ es = 'Los nombres de los menus cambian segun la marca de la placa. Busca la opcion por su nombre; si no aparece, tu placa probablemente no la expone.'
           en = 'Menu names change depending on the motherboard brand. Look for the option by its name; if it is not there, your board probably does not expose it.' }
        @{ es = 'Esta guia esta escrita para Ryzen en AM5. En Intel: EXPO = XMP, SVM = VT-x, IOMMU = VT-d, fTPM = PTT. PBO, Curve Optimizer y FCLK no existen; el equivalente es undervolt por offset y la relacion Gear 1/Gear 2 de la memoria.'
           en = 'This guide is written for Ryzen on AM5. On Intel: EXPO = XMP, SVM = VT-x, IOMMU = VT-d, fTPM = PTT. PBO, Curve Optimizer and FCLK do not exist; the equivalent is an offset undervolt and the Gear 1/Gear 2 memory ratio.' }
        @{ es = 'Tu RAM corre a {RAM}. El repo de referencia usa 2x16GB DDR5 6000: si es tu configuracion, sus timings son un punto de partida razonable.'
           en = 'Your RAM runs at {RAM}. The reference repo uses 2x16GB DDR5 6000: if that is your setup, its timings are a reasonable starting point.' }
        @{ es = 'Tu RAM corre a {RAM}, velocidad JEDEC: EXPO/XMP no esta activo. Es el primer cambio que tienes que hacer. En los benchmarks, EXPO mas ajuste de RAM fue de lo poco que subio el 1% low (cerca de +5%).'
           en = 'Your RAM runs at {RAM}, JEDEC speed: EXPO/XMP is not on. It is the first change you should make. In the benchmarks, EXPO plus RAM tuning was one of the few things that raised the 1% low (about +5%).' }
        @{ es = '0. Antes de tocar nada'
           en = '0. Before touching anything' }
        @{ es = 'Anota o fotografia la configuracion actual completa.'
           en = 'Write down or photograph the full current configuration.' }
        @{ es = 'Ubica el reset de CMOS (jumper CLR_CMOS o pila 30s con la fuente desconectada). Lo vas a necesitar: tunear memoria significa que en algun momento NO va a bootear. Es normal.'
           en = 'Find the CMOS reset (CLR_CMOS jumper or the battery for 30s with the PSU unplugged). You will need it: tuning memory means that at some point it will NOT boot. That is normal.' }
        @{ es = 'Actualiza la BIOS a la ultima estable del sitio del fabricante de tu placa.'
           en = 'Update the BIOS to the latest stable version from your motherboard maker''s site.' }
        @{ es = 'Critico para X3D de serie 7000: las BIOS con AGESA previa a 1.0.0.7 tenian el bug de sobrevoltaje de SoC que quemo varios X3D en 2023. Verifica que tu version sea posterior y que el SoC quede bajo 1.30V.'
           en = 'Critical for 7000-series X3D: BIOS versions with AGESA before 1.0.0.7 had the SoC overvoltage bug that burned several X3D chips in 2023. Check that your version is newer and that SoC stays below 1.30V.' }
        @{ es = 'Carga Load Optimized Defaults y parte desde ahi.'
           en = 'Load Optimized Defaults and start from there.' }
        @{ es = 'Instala el chipset driver desde amd.com, no el de la pagina de la placa.'
           en = 'Install the chipset driver from amd.com, not the one on the motherboard page.' }
        @{ es = '1. Obligatorio FACEIT (no negociable)'
           en = '1. Required for FACEIT (non-negotiable)' }
        @{ es = 'Secure Boot ............. ENABLED  (requiere CSM off y disco GPT)
CSM / Legacy Boot ....... DISABLED
fTPM / AMD PSP fTPM ..... ENABLED
SVM Mode (AMD-V) ........ ENABLED
IOMMU ................... ENABLED
Above 4G Decoding ....... ENABLED
Re-Size BAR Support ..... ENABLED'
           en = 'Secure Boot ............. ENABLED  (requires CSM off and a GPT disk)
CSM / Legacy Boot ....... DISABLED
fTPM / AMD PSP fTPM ..... ENABLED
SVM Mode (AMD-V) ........ ENABLED
IOMMU ................... ENABLED
Above 4G Decoding ....... ENABLED
Re-Size BAR Support ..... ENABLED' }
        @{ es = 'Muchas ''guias de optimizacion'' te dicen apagar SVM, IOMMU y fTPM. Si lo haces pierdes el perfil recomendado de FACEIT. No lo hagas.'
           en = 'Many ''optimization guides'' tell you to turn off SVM, IOMMU and fTPM. If you do, you lose the FACEIT recommended profile. Do not do it.' }
        @{ es = '2. Memoria: donde esta la ganancia real'
           en = '2. Memory: where the real gain is' }
        @{ es = 'EXPO/XMP ya esta aplicado ({RAM}). Ese paso ya lo tienes; confirma que sea estable con la bateria de la pestana Estabilidad.'
           en = 'EXPO/XMP is already applied ({RAM}). You already have that step; confirm it is stable with the test battery in the Stability tab.' }
        @{ es = 'FCLK: busca ''FCLK Frequency''. Para 6000 MT/s el 1:1 es MCLK 3000 / UCLK 3000 / FCLK 2000. Verifica que UCLK DIV1 Mode este en UCLK=MEMCLK.'
           en = 'FCLK: look for ''FCLK Frequency''. For 6000 MT/s, 1:1 is MCLK 3000 / UCLK 3000 / FCLK 2000. Check that UCLK DIV1 Mode is set to UCLK=MEMCLK.' }
        @{ es = 'NO persigas el FCLK 2100 del repo: eso es Zen 5 (9800X3D). En Zen 4 el punto dulce es 2000, a veces 2033. Mas arriba casi nunca es estable y la ganancia no compensa.'
           en = 'Do NOT chase the repo''s FCLK 2100: that is Zen 5 (9800X3D). On Zen 4 the sweet spot is 2000, sometimes 2033. Higher is almost never stable and the gain is not worth it.' }
        @{ es = 'Timings primarios: con 2x16 a 6000 un objetivo razonable es tCL 30-32, tRCD 36-38, tRP 36-38, tRAS 30-34. Nunca bajes tRAS por debajo de tCL+tRCD. Baja de a 1 y valida cada cambio.'
           en = 'Primary timings: with 2x16 at 6000 a reasonable target is tCL 30-32, tRCD 36-38, tRP 36-38, tRAS 30-34. Never set tRAS below tCL+tRCD. Lower one step at a time and validate every change.' }
        @{ es = 'tRFC y tREFI son los que mas rinden en Zen 4. tRFC bajalo de a 32. tREFI subelo (mas alto = mejor, pero mas sensible a temperatura: valida con la RAM caliente, no recien encendida).'
           en = 'tRFC and tREFI pay off the most on Zen 4. Lower tRFC in steps of 32. Raise tREFI (higher = better, but more sensitive to temperature: validate with the RAM warm, not right after power-on).' }
        @{ es = 'VDD / VDDQ: no pases de 1.40V sin ventilacion directa sobre los modulos. El disipador RGB de JUHOR no disipa gran cosa.'
           en = 'VDD / VDDQ: do not go over 1.40V without direct airflow over the modules. The JUHOR RGB heatsink does not dissipate much.' }
        @{ es = 'Validacion de memoria, en este orden'
           en = 'Memory validation, in this order' }
        @{ es = '1. TestMem5 config anta777 Extreme .... 1 ciclo completo, 0 errores
2. y-cruncher prueba VT3 .............. 1 hora
3. OCCT Memory ........................ 1 hora'
           en = '1. TestMem5 anta777 Extreme config .... 1 full cycle, 0 errors
2. y-cruncher VT3 test ................ 1 hour
3. OCCT Memory ........................ 1 hour' }
        @{ es = 'El protocolo completo de OCCT (CPU Linpack, CPU variable, Memory, 3D Adaptive, Power) esta en la seccion ''Estabilidad''.'
           en = 'The full OCCT protocol (CPU Linpack, CPU variable, Memory, 3D Adaptive, Power) is in the ''Stability'' section.' }
        @{ es = 'Un solo error = inestable. No existe ''casi estable''.'
           en = 'One single error = unstable. There is no such thing as ''almost stable''.' }
        @{ es = 'Diferencias con el repo: tu X3D de Zen 4 NO soporta el +200 MHz de boost override (eso es Zen 5, en X3D de Zen 4 el boost esta bloqueado). ''Curve Shaper'' es exclusivo de Zen 5. ''X3D Turbo Mode'' es de placas para serie 9000. Las pruebas de ''que CCD usar'' son para CPUs de dos CCD.'
           en = 'Differences from the repo: your Zen 4 X3D does NOT support the +200 MHz boost override (that is Zen 5; on Zen 4 X3D the boost is locked). ''Curve Shaper'' is Zen 5 only. ''X3D Turbo Mode'' is for 9000-series boards. The ''which CCD to use'' tests are for two-CCD CPUs.' }
        @{ es = 'Precision Boost Overdrive ... Advanced
PBO Limits .................. Motherboard o Auto
Curve Optimizer ............. All Core, signo Negative
Punto de partida ............ -10, luego -15, -20, -25...'
           en = 'Precision Boost Overdrive ... Advanced
PBO Limits .................. Motherboard or Auto
Curve Optimizer ............. All Core, sign Negative
Starting point .............. -10, then -15, -20, -25...' }
        @{ es = 'Rango tipico de un X3D: entre -20 y -30 all-core. En X3D el limite es termico, no de potencia, asi que subir PPT/TDC/EDC casi no hace nada.'
           en = 'Typical range for an X3D: between -20 and -30 all-core. On X3D the limit is thermal, not power, so raising PPT/TDC/EDC does almost nothing.' }
        @{ es = 'Validacion de Curve Optimizer: usa CoreCycler con Prime95 SSE, varias horas. Un CO demasiado agresivo NO da pantallazo bajo carga pesada: da cuelgues en IDLE o al arrancar Windows. Por eso los stress tests normales no lo detectan.'
           en = 'Curve Optimizer validation: use CoreCycler with Prime95 SSE, for several hours. A CO that is too aggressive does NOT bluescreen under heavy load: it freezes at IDLE or while Windows boots. That is why normal stress tests do not catch it.' }
        @{ es = 'Si Windows se te cuelga en el escritorio sin hacer nada, tu CO es demasiado agresivo. Sube 3-5 puntos.'
           en = 'If Windows freezes on the desktop while doing nothing, your CO is too aggressive. Back it off 3-5 points.' }
        @{ es = 'SMT: dejalo ENABLED. Apagarlo a veces da un poco mas de promedio en CS2 pero empeora todo lo demas. Si quieres probarlo, mide con CapFrameX antes de decidir.'
           en = 'SMT: leave it ENABLED. Turning it off sometimes gives a slightly higher average in CS2 but makes everything else worse. If you want to try it, measure with CapFrameX before deciding.' }
        @{ es = '4. Lo que NO deberias tocar en tu placa'
           en = '4. What you should NOT touch on your board' }
        @{ es = 'BCLK: el repo lo sube a 102-104. En placas sin generador de reloj externo (la mayoria de B650/B650M y gama media), subir BCLK mueve TAMBIEN el reloj de PCIe y SATA. Riesgo real de corrupcion en los NVMe. Dejalo en 100.'
           en = 'BCLK: the repo raises it to 102-104. On boards without an external clock generator (most B650/B650M and mid-range boards), raising BCLK ALSO moves the PCIe and SATA clocks. Real risk of NVMe corruption. Leave it at 100.' }
        @{ es = 'LLC: en un X3D dejalo en Auto. Forzar LLC agresiva sube el voltaje real y el X3D es sensible a voltaje.'
           en = 'LLC: on an X3D leave it on Auto. Forcing an aggressive LLC raises the real voltage, and X3D chips are voltage sensitive.' }
        @{ es = '''Sensors off'': el repo gana algo apagando sensores porque el software de monitoreo los pollea. Es mas facil cerrar HWiNFO y Afterburner mientras juegas competitivo.'
           en = '''Sensors off'': the repo gains a little by turning off sensors because monitoring software polls them. It is easier to close HWiNFO and Afterburner while you play competitive.' }
        @{ es = 'Desactivar nucleos desde BIOS: no. En los benchmarks apagar el core 0 si subio el 1% low (~7%), pero el acceso directo con afinidad de la pestana Windows da ese efecto solo para CS2 y es reversible.'
           en = 'Disabling cores in the BIOS: no. In the benchmarks turning off core 0 did raise the 1% low (~7%), but the affinity shortcut in the Windows tab gives that effect for CS2 only and is reversible.' }
        @{ es = '5. Orden de trabajo'
           en = '5. Order of work' }
        @{ es = '1. Defaults + BIOS actualizada + seccion 1  -> MIDE (linea base)
2. EXPO / XMP                               -> MIDE
3. FCLK 2000 / UCLK 1:1                     -> MIDE
4. Curve Optimizer                          -> MIDE
5. Timings de memoria                       -> MIDE'
           en = '1. Defaults + updated BIOS + section 1      -> MEASURE (baseline)
2. EXPO / XMP                               -> MEASURE
3. FCLK 2000 / UCLK 1:1                     -> MEASURE
4. Curve Optimizer                          -> MEASURE
5. Memory timings                           -> MEASURE' }
        @{ es = 'Un cambio a la vez. Si cambias dos cosas y mejora, no sabes cual fue. Guarda cada configuracion estable en un perfil de BIOS antes de seguir.'
           en = 'One change at a time. If you change two things and it improves, you do not know which one did it. Save every stable configuration to a BIOS profile before moving on.' }
        @{ es = 'Como medir'
           en = 'How to measure' }
        @{ es = 'Sin esto, todo lo demas es fe. ''Se siente mas fluido'' no es un dato.'
           en = 'Without this, everything else is faith. ''It feels smoother'' is not data.' }
        @{ es = 'El repo entero es exactamente esto: medir, cambiar una cosa, medir de nuevo. Los 299 archivos .json son capturas de CapFrameX.'
           en = 'The whole repo is exactly this: measure, change one thing, measure again. The 299 .json files are CapFrameX captures.' }
        @{ es = 'Herramienta'
           en = 'Tool' }
        @{ es = 'CapFrameX, gratis y open source. Es la misma que uso el autor del repo.'
           en = 'CapFrameX, free and open source. It is the same one the repo''s author used.' }
        @{ es = 'Duracion de captura: 60 segundos. Deja activado el registro de sensores.'
           en = 'Capture length: 60 seconds. Leave sensor logging on.' }
        @{ es = 'Escenario de prueba (identico cada vez)'
           en = 'Test scenario (identical every time)' }
        @{ es = 'Opcion A, recomendada: mapa de benchmark del Workshop de CS2. Busca ''CS2 FPS Benchmark''. Corre solo y el recorrido es siempre el mismo.'
           en = 'Option A, recommended: a CS2 Workshop benchmark map. Search for ''CS2 FPS Benchmark''. It runs by itself and the path is always the same.' }
        @{ es = 'Opcion B: una demo propia, reproducida siempre desde el mismo tick.'
           en = 'Option B: your own demo, always played back from the same tick.' }
        @{ es = 'No sirve medir en partidas reales: la carga cambia segun lo que pase en la ronda.'
           en = 'Measuring in real matches does not work: the load changes with whatever happens in the round.' }
        @{ es = 'Misma resolucion y settings graficos siempre. 3 corridas minimo por configuracion (el autor del repo hizo 5).'
           en = 'Always the same resolution and graphics settings. At least 3 runs per configuration (the repo''s author did 5).' }
        @{ es = 'Mismo tiempo desde el arranque en cada prueba. Cierra Discord y el navegador.'
           en = 'Same time since boot for every test. Close Discord and the browser.' }
        @{ es = 'Que numeros mirar'
           en = 'Which numbers to look at' }
        @{ es = 'FPS promedio ... util para comparar, no es lo que sientes
1% low ......... el frame mas lento de cada 100. ESTO es el stutter
0.2% low ....... los peores picos. Lo que te hace fallar un spray'
           en = 'Average FPS .... useful for comparing, it is not what you feel
1% low ......... the slowest frame out of every 100. THIS is stutter
0.2% low ....... the worst spikes. What makes you miss a spray' }
        @{ es = 'En el repo, de instalacion limpia a configuracion final: promedio 821 -> 1139 (+39%), 1% low 316 -> 385 (+22%).'
           en = 'In the repo, from clean install to final configuration: average 821 -> 1139 (+39%), 1% low 316 -> 385 (+22%).' }
        @{ es = 'Pero con el perfil Faceit Ready (Secure Boot, HVCI, Defender, IOMMU activos) su mejor resultado fue 1044 promedio y 375 en 1% low. Ese es tu numero de referencia realista, no el 1139.'
           en = 'But with the Faceit Ready profile (Secure Boot, HVCI, Defender, IOMMU on) its best result was 1044 average and 375 for the 1% low. That is your realistic reference number, not 1139.' }
        @{ es = 'Tu monitor esta a {HZ}Hz. Sobre ~400 FPS estables la ganancia en latencia por cada FPS extra es minima. El 1% low importa MUCHO mas que el promedio.'
           en = 'Your monitor runs at {HZ}Hz. Above ~400 stable FPS the latency gain from each extra FPS is tiny. The 1% low matters FAR more than the average.' }
        @{ es = 'Tu linea base'
           en = 'Your baseline' }
        @{ es = 'Antes de tocar nada, corre 3 capturas y anota los numeros. Sin linea base no hay comparacion posible.'
           en = 'Before touching anything, run 3 captures and write down the numbers. Without a baseline there is nothing to compare against.' }
        @{ es = 'Fecha:            ____________
Config:           ____________
FPS promedio:     ____________
1% low:           ____________
0.2% low:         ____________'
           en = 'Date:             ____________
Config:           ____________
Average FPS:      ____________
1% low:           ____________
0.2% low:         ____________' }
        @{ es = 'Estabilidad: como validar cada cambio'
           en = 'Stability: how to validate each change' }
        @{ es = 'Regla de oro: un solo error = inestable. No existe ''casi estable''. Una memoria con un error cada 3 horas te va a tirar CS2 al escritorio en mitad de una ronda y vas a culpar al juego.'
           en = 'Golden rule: one single error = unstable. There is no such thing as ''almost stable''. Memory with one error every 3 hours will crash CS2 to the desktop in the middle of a round, and you will blame the game.' }
        @{ es = 'Cada tipo de cambio falla de forma distinta, asi que necesita una prueba distinta. Esta es la bateria completa, de la mas rapida a la mas lenta.'
           en = 'Each kind of change fails in a different way, so it needs a different test. This is the full battery, from fastest to slowest.' }
        @{ es = 'OCCT: la herramienta principal'
           en = 'OCCT: the main tool' }
        @{ es = 'Es el estandar de facto para validar estabilidad y lo que mas se usa hoy. Gratis para uso personal. Lo bueno es que detecta errores y los reporta en vez de solo colgarse, y grafica voltajes, temperaturas y consumo mientras corre.'
           en = 'It is the de facto standard for validating stability and the most used today. Free for personal use. The good part is that it detects errors and reports them instead of just freezing, and it graphs voltages, temperatures and power draw while it runs.' }
        @{ es = 'Protocolo con OCCT, en orden'
           en = 'OCCT protocol, in order' }
        @{ es = '1. CPU - modo Linpack (AVX2)        20 min   calor y estabilidad bajo carga maxima
2. CPU - modo OCCT variable         30 min   cambios de carga, caza fallos de boost
3. Memoria (Memory)                  1 hora   valida EXPO, FCLK y timings
4. 3D Adaptive                      30 min   GPU + CPU juntos, caso mas parecido a jugar
5. Power (CPU+GPU)                  10 min   verifica que la fuente aguante los picos'
           en = '1. CPU - Linpack mode (AVX2)        20 min   heat and stability at maximum load
2. CPU - OCCT variable mode         30 min   load changes, catches boost failures
3. Memory                            1 hour   validates EXPO, FCLK and timings
4. 3D Adaptive                      30 min   GPU + CPU together, closest to gaming
5. Power (CPU+GPU)                  10 min   checks that the PSU handles the spikes' }
        @{ es = 'Linpack calienta mucho mas que cualquier juego. Si un X3D llega a 89 C ahi, no es motivo de panico: ese es su limite de diseno y se va a autorregular. Lo que importa es que NO haya errores.'
           en = 'Linpack gets far hotter than any game. If an X3D reaches 89 C there, do not panic: that is its design limit and it will regulate itself. What matters is that there are NO errors.' }
        @{ es = 'Deja la ventana de monitoreo visible. Si ves el voltaje de SoC pasarse de 1.30V, apaga y revisa la BIOS antes de seguir.'
           en = 'Keep the monitoring window visible. If you see the SoC voltage go over 1.30V, shut down and check the BIOS before going on.' }
        @{ es = 'OCCT trae una prueba de estabilidad general que mezcla todo. Sirve como chequeo final, no como reemplazo de las anteriores.'
           en = 'OCCT includes a general stability test that mixes everything. It works as a final check, not as a replacement for the ones above.' }
        @{ es = 'Donde OCCT no alcanza'
           en = 'Where OCCT falls short' }
        @{ es = 'Curve Optimizer: un CO demasiado agresivo NO falla bajo carga pesada. Falla en IDLE, cuando uno o dos nucleos boostean solos a maxima frecuencia con poco voltaje. OCCT con todos los nucleos al 100% nunca llega a ese estado.'
           en = 'Curve Optimizer: a CO that is too aggressive does NOT fail under heavy load. It fails at IDLE, when one or two cores boost by themselves to maximum frequency with little voltage. OCCT with every core at 100% never reaches that state.' }
        @{ es = 'Para eso se usa CoreCycler: carga un nucleo a la vez, en ciclos, que es exactamente el escenario donde el CO negativo revienta. Varias horas, idealmente toda una noche.'
           en = 'That is what CoreCycler is for: it loads one core at a time, in cycles, which is exactly the scenario where a negative CO blows up. Several hours, ideally overnight.' }
        @{ es = 'Sintoma tipico de CO mal calibrado: Windows se cuelga o reinicia solo estando en el escritorio sin hacer nada, o no arranca una de cada diez veces. Si te pasa, sube 3-5 puntos el CO.'
           en = 'Typical sign of a badly tuned CO: Windows freezes or restarts by itself while sitting on the desktop doing nothing, or fails to boot one time in ten. If that happens, back the CO off 3-5 points.' }
        @{ es = 'Memoria: OCCT es necesario pero no suficiente'
           en = 'Memory: OCCT is necessary but not enough' }
        @{ es = 'OCCT Memory es rapido y detecta lo grueso. Para timings ajustados hace falta mas presion:'
           en = 'OCCT Memory is fast and catches the big problems. Tight timings need more pressure:' }
        @{ es = 'TestMem5 + config anta777 Extreme1 .... 1 ciclo completo, el test mas duro
y-cruncher prueba VT3 ................. 1 hora, muy sensible a FCLK inestable
OCCT Memory ........................... 1 hora, buen chequeo final
Karhu RAM Test ........................ de pago, 6000% de cobertura si quieres estar seguro'
           en = 'TestMem5 + anta777 Extreme1 config .... 1 full cycle, the hardest test
y-cruncher VT3 test ................... 1 hour, very sensitive to unstable FCLK
OCCT Memory ........................... 1 hour, good final check
Karhu RAM Test ........................ paid, 6000% coverage if you want to be sure' }
        @{ es = 'Valida con la RAM CALIENTE, no recien encendida. Un tREFI alto pasa el test a 30 C y falla a 45 C despues de dos horas de juego. Corre el test despues de que el equipo lleve rato trabajando.'
           en = 'Validate with the RAM WARM, not right after power-on. A high tREFI passes the test at 30 C and fails at 45 C after two hours of gaming. Run the test after the PC has been working for a while.' }
        @{ es = 'Orden completo despues de cada cambio de BIOS'
           en = 'Full order after every BIOS change' }
        @{ es = 'Cambio chico (un timing, un paso de CO):
    OCCT CPU variable 15 min  +  OCCT Memory 30 min

Cambio grande (EXPO, FCLK, CO nuevo):
    TestMem5 anta777 1 ciclo
    y-cruncher VT3 1 hora
    CoreCycler toda la noche (solo si tocaste CO)
    OCCT 3D Adaptive 30 min

Antes de dar algo por bueno:
    una semana de uso normal sin cuelgues en idle'
           en = 'Small change (one timing, one CO step):
    OCCT CPU variable 15 min  +  OCCT Memory 30 min

Big change (EXPO, FCLK, new CO):
    TestMem5 anta777 1 cycle
    y-cruncher VT3 1 hour
    CoreCycler overnight (only if you touched CO)
    OCCT 3D Adaptive 30 min

Before calling something good:
    one week of normal use with no idle freezes' }
        @{ es = 'Monitoreo mientras pruebas'
           en = 'Monitoring while you test' }
        @{ es = 'HWiNFO64 en modo sensores: mira CPU Core Voltage (SVI3 TFN), SoC Voltage, CPU Tdie, y sobre todo ''WHEA Errors''. Si WHEA sube de 0, tienes inestabilidad aunque nada se haya colgado.'
           en = 'HWiNFO64 in sensors mode: watch CPU Core Voltage (SVI3 TFN), SoC Voltage, CPU Tdie, and above all ''WHEA Errors''. If WHEA goes above 0, you have instability even if nothing froze.' }
        @{ es = 'Visor de eventos de Windows: errores WHEA-Logger ID 18 o 19 son corrupcion de hardware. Cero tolerancia.'
           en = 'Windows Event Viewer: WHEA-Logger errors with ID 18 or 19 are hardware corruption. Zero tolerance.' }
        @{ es = 'Cierra HWiNFO y Afterburner cuando midas FPS. El polling de sensores por si mismo cuesta rendimiento, es justo lo que el repo midio en sus carpetas ''sensors off''.'
           en = 'Close HWiNFO and Afterburner when you measure FPS. Sensor polling by itself costs performance; it is exactly what the repo measured in its ''sensors off'' folders.' }
        @{ es = 'Fuentes, creditos y por que se usa cada cosa'
           en = 'Sources, credits and why each thing is used' }
        @{ es = 'Nada de lo que hay en esta herramienta es invento propio. Esto es de donde sale cada parte y por que esta aqui.'
           en = 'Nothing in this tool is my own invention. This is where each part comes from and why it is here.' }
        @{ es = 'Los datos de rendimiento'
           en = 'The performance data' }
        @{ es = 'Es la fuente de todos los numeros que aparecen en estas guias. Son 299 capturas de CapFrameX repartidas en 70 carpetas, una por configuracion probada.'
           en = 'It is the source of every number in these guides. It is 299 CapFrameX captures spread across 70 folders, one per tested configuration.' }
        @{ es = 'Importante: NO es un tutorial. Es el registro de benchmarking de una sola persona en SU equipo (Ryzen 7 9800X3D, Gigabyte X870 AORUS ELITE, RTX 5070 Ti, 2x16GB). El readme.txt tiene dos lineas. Sus valores de BIOS son referencia de que probar, no una receta para copiar.'
           en = 'Important: it is NOT a tutorial. It is one person''s benchmarking log on THEIR PC (Ryzen 7 9800X3D, Gigabyte X870 AORUS ELITE, RTX 5070 Ti, 2x16GB). The readme.txt has two lines. Its BIOS values are a reference for what to test, not a recipe to copy.' }
        @{ es = 'Los promedios y 1% lows que se citan aqui se calcularon procesando esos .json: FPS promedio como cantidad de frames sobre tiempo total, y los lows como percentiles de los tiempos entre frames.'
           en = 'The averages and 1% lows quoted here were calculated by processing those .json files: average FPS as the number of frames over total time, and the lows as percentiles of the frame times.' }
        @{ es = 'Herramientas de terceros que se mencionan'
           en = 'Third-party tools mentioned' }
        @{ es = 'CapFrameX - captura de frametimes. Gratis, open source. Es la misma que uso el autor del repo, por eso los numeros son comparables.'
           en = 'CapFrameX - frametime capture. Free, open source. It is the same one the repo''s author used, so the numbers are comparable.' }
        @{ es = 'OCCT - validacion de estabilidad de CPU, memoria, GPU y fuente. Gratis para uso personal. Es el estandar actual y detecta errores en vez de solo colgarse.'
           en = 'OCCT - stability validation for CPU, memory, GPU and PSU. Free for personal use. It is the current standard and it detects errors instead of just freezing.' }
        @{ es = 'TestMem5 con configs de anta777 - el test de memoria mas exigente que hay. Encuentra errores que OCCT deja pasar.'
           en = 'TestMem5 with anta777 configs - the most demanding memory test there is. It finds errors that OCCT lets through.' }
        @{ es = 'y-cruncher prueba VT3 - muy sensible a Infinity Fabric inestable, cosa que otros tests no detectan.'
           en = 'y-cruncher VT3 test - very sensitive to an unstable Infinity Fabric, which other tests do not catch.' }
        @{ es = 'CoreCycler - carga un nucleo a la vez. Es la unica forma practica de validar Curve Optimizer, porque un CO agresivo falla en idle y no bajo carga.'
           en = 'CoreCycler - loads one core at a time. It is the only practical way to validate Curve Optimizer, because an aggressive CO fails at idle and not under load.' }
        @{ es = 'HWiNFO64 - monitoreo de sensores, en particular el contador de errores WHEA.'
           en = 'HWiNFO64 - sensor monitoring, especially the WHEA error counter.' }
        @{ es = 'MSI Afterburner / ASUS GPU Tweak III - undervolt y overclock de GPU. No hay forma de hacer eso desde un script de Windows.'
           en = 'MSI Afterburner / ASUS GPU Tweak III - GPU undervolt and overclock. There is no way to do that from a Windows script.' }
        @{ es = 'WinUtil de Chris Titus Tech - debloat y tweaks de Windows. Open source, muy conocido. Esta herramienta NO lo reimplementa ni lo ejecuta: solo te copia el comando oficial para que lo corras tu.'
           en = 'WinUtil by Chris Titus Tech - Windows debloat and tweaks. Open source, well known. This tool does NOT reimplement or run it: it only copies the official command so you can run it yourself.' }
        @{ es = 'schneegans.de/windows/unattend-generator - generador de autounattend.xml para instalaciones desatendidas de Windows. Es lo que genero el archivo que trae el repo.'
           en = 'schneegans.de/windows/unattend-generator - autounattend.xml generator for unattended Windows installs. It is what generated the file in the repo.' }
        @{ es = 'Ventoy - pendrive multi-ISO. Su plugin Auto Install es lo que permite usar un autounattend.xml con ISOs guardadas en carpetas.'
           en = 'Ventoy - multi-ISO USB drive. Its Auto Install plugin is what lets you use an autounattend.xml with ISOs stored in folders.' }
        @{ es = 'De donde salen los tweaks de la seccion Windows'
           en = 'Where the Windows section tweaks come from' }
        @{ es = 'Son ajustes documentados de Windows, no hacks. Cada uno escribe en una clave de registro o servicio conocido y todos se pueden revertir desde la misma herramienta.'
           en = 'They are documented Windows settings, not hacks. Each one writes to a known registry key or service, and all of them can be reverted from the same tool.' }
        @{ es = 'MMCSS (SystemResponsiveness y tarea Games): parametros del Multimedia Class Scheduler Service, documentados por Microsoft.'
           en = 'MMCSS (SystemResponsiveness and the Games task): Multimedia Class Scheduler Service parameters, documented by Microsoft.' }
        @{ es = 'Power Throttling, suspension selectiva USB, planes de energia: todo via powercfg y claves de Power, APIs publicas.'
           en = 'Power Throttling, USB selective suspend, power plans: all through powercfg and Power keys, public APIs.' }
        @{ es = 'GameDVR, Game Mode, aceleracion del puntero, efectos visuales: opciones que existen en la propia interfaz de Windows, aqui solo agrupadas.'
           en = 'GameDVR, Game Mode, pointer acceleration, visual effects: options that exist in the Windows interface itself, just grouped here.' }
        @{ es = 'Nagle, throttling de red, NTFS last access y 8.3: parametros clasicos de TCP/IP y del sistema de archivos.'
           en = 'Nagle, network throttling, NTFS last access and 8.3: classic TCP/IP and file system parameters.' }
        @{ es = 'Win32PrioritySeparation = 0x26 es el unico discutido de la lista. Hay gente que reporta mas stutter con el. Por eso esta marcado como ''mide'' y no entra en los recomendados.'
           en = 'Win32PrioritySeparation = 0x26 is the only debated one on the list. Some people report more stutter with it. That is why it is marked ''measure'' and is not among the recommended ones.' }
        @{ es = 'Lo que esta herramienta NO hace, a proposito'
           en = 'What this tool does NOT do, on purpose' }
        @{ es = 'Ningun tweak de la seccion Windows apaga HVCI, Secure Boot, fTPM, SVM/IOMMU ni Windows Update. El cliente de FACEIT Anti-cheat lista esas features como recomendadas y no tienen termino medio.'
           en = 'No tweak in the Windows section turns off HVCI, Secure Boot, fTPM, SVM/IOMMU or Windows Update. The FACEIT Anti-cheat client lists those features as recommended and there is no middle ground.' }
        @{ es = 'Windows Defender es la excepcion y tiene seccion propia, porque si admite grados: exclusiones, nube al minimo, apagado solo durante la partida, o apagado total. Nada de eso se aplica solo, cada escalon es un boton y la seccion explica el riesgo de cada uno. Defender igual forma parte de lo que mira FACEIT.'
           en = 'Windows Defender is the exception and has its own section, because it does allow degrees: exclusions, cloud at minimum, off only during the match, or fully off. None of that is applied automatically: each step is a button and the section explains the risk of each one. Defender is still part of what FACEIT looks at.' }
        @{ es = 'En el repo, la configuracion sin esas protecciones (''ultimate_nodefender'') llego a 1139 FPS promedio contra 1044 de la configuracion ''Faceit Ready''. Unos 95 FPS, alrededor de 8%. Sobre un monitor de {HZ}Hz no vale el riesgo.'
           en = 'In the repo, the configuration without those protections (''ultimate_nodefender'') reached 1139 average FPS versus 1044 for the ''Faceit Ready'' configuration. About 95 FPS, around 8%. On a {HZ}Hz monitor it is not worth the risk.' }
        @{ es = 'Tampoco toca el reloj de la plataforma (bcdedit useplatformclock / useplatformtick). Es un tweak muy difundido en guias de gaming que en Windows 10/11 modernos suele EMPEORAR el rendimiento y romper temporizadores. Si alguna guia te dice que lo pongas, desconfia.'
           en = 'It also does not touch the platform clock (bcdedit useplatformclock / useplatformtick). It is a very common tweak in gaming guides that on modern Windows 10/11 usually makes performance WORSE and breaks timers. If a guide tells you to set it, be suspicious.' }
        @{ es = 'No modifica la BIOS. Ningun programa de Windows puede hacerlo: eso vive en el firmware de la placa y se toca entrando al setup. Por eso esa seccion es una guia con checklist y no botones.'
           en = 'It does not modify the BIOS. No Windows program can: that lives in the motherboard firmware and is changed by entering setup. That is why that section is a guide with a checklist and not buttons.' }
        @{ es = 'Limitaciones honestas'
           en = 'Honest limitations' }
        @{ es = 'La deteccion de estado lee registro, servicios y powercfg. Si otra herramienta cambio algo por otra via, puede reportar ''OTRO VALOR'' sin saber quien lo puso.'
           en = 'State detection reads the registry, services and powercfg. If another tool changed something some other way, it may report ''OTHER VALUE'' without knowing who set it.' }
        @{ es = 'HAGS se lee del registro, pero no tiene efecto hasta reiniciar. El valor puede decir activado y tu sesion actual seguir sin el.'
           en = 'HAGS is read from the registry, but it has no effect until you restart. The value may say enabled while your current session still runs without it.' }
        @{ es = 'Algunas lecturas de powercfg y fsutil dependen del idioma de Windows. Si ves ''NO DISPONIBLE'' en suspension USB o NTFS, es eso y no un problema de tu equipo.'
           en = 'Some powercfg and fsutil readings depend on the Windows language. If you see ''UNAVAILABLE'' on USB suspend or NTFS, that is why, and it is not a problem with your PC.' }
        @{ es = 'Los numeros del repo son de otro equipo. Tu {CPU} va a dar resultados distintos. Usalos como direccion, nunca como meta.'
           en = 'The repo''s numbers come from another PC. Your {CPU} will give different results. Use them as a direction, never as a target.' }
        @{ es = 'Fuente de esta seccion'
           en = 'Source for this section' }
        @{ es = 'Los datos de rendimiento citados aqui salen de github.com/cs2kitchen/CS2-Optimisation-Guide-For-CS2 (299 capturas de CapFrameX en un 9800X3D + X870 + RTX 5070 Ti). No es un tutorial sino un log de benchmarks, y su hardware no es el tuyo. Ver la seccion ''Fuentes'' para el detalle completo de que se usa y por que.'
           en = 'The performance data quoted here comes from github.com/cs2kitchen/CS2-Optimisation-Guide-For-CS2 (299 CapFrameX captures on a 9800X3D + X870 + RTX 5070 Ti). It is not a tutorial but a benchmark log, and its hardware is not yours. See the ''Sources'' section for the full detail of what is used and why.' }
        @{ es = 'Lo que NO deberias hacer en TU equipo'
           en = 'What you should NOT do on YOUR PC' }
        @{ es = 'El repo probo 70 configuraciones. Varias dieron ganancia en SU maquina y en la tuya no sirven, no existen o son derechamente peligrosas. Esta es la lista con el motivo concreto de cada una, para que no pierdas tiempo ni arriesgues hardware.'
           en = 'The repo tested 70 configurations. Several gave a gain on THEIR machine and on yours they are useless, do not exist or are outright dangerous. This is the list with the concrete reason for each one, so you do not waste time or risk hardware.' }
        @{ es = '1. No existen en tu CPU (son exclusivas de Zen 5)'
           en = '1. They do not exist on your CPU (Zen 5 only)' }
        @{ es = 'El repo corre en un 9800X3D (Zen 5). Tu {CPU} no es Zen 5: estas opciones o no aparecen en tu BIOS o no hacen nada:'
           en = 'The repo runs on a 9800X3D (Zen 5). Your {CPU} is not Zen 5: these options either do not show up in your BIOS or do nothing:' }
        @{ es = 'Curve Shaper ................. solo Zen 5 (serie 9000)
PBO +200 MHz boost override .. en X3D de Zen 4 el boost esta BLOQUEADO
X3D Turbo Mode ............... funcion de placas para serie 9000
Scalar 10x ................... existe, pero en X3D casi no hace nada
                               (el limite es termico, no de potencia)'
           en = 'Curve Shaper ................. Zen 5 only (9000 series)
PBO +200 MHz boost override .. on Zen 4 X3D the boost is LOCKED
X3D Turbo Mode ............... a feature of 9000-series boards
Scalar 10x ................... exists, but on X3D it does almost nothing
                               (the limit is thermal, not power)' }
        @{ es = 'Si tu BIOS igual te muestra alguna de estas, aplicarla no va a dar error pero tampoco resultado. Carpetas del repo afectadas: 007 (curve shaper), 006 (scalar), 012 (+200 Mhz), 23, 24, 39 (X3D mode).'
           en = 'If your BIOS still shows any of these, applying it will not error out but will not do anything either. Affected repo folders: 007 (curve shaper), 006 (scalar), 012 (+200 Mhz), 23, 24, 39 (X3D mode).' }
        @{ es = '2. No aplican por la forma de tu CPU'
           en = '2. They do not apply because of your CPU layout' }
        @{ es = 'Tu {CPU} tiene UN solo CCD. Todo lo que el repo prueba sobre ''que CCD priorizar'' asume un CPU de dos chiplets tipo 9950X3D.'
           en = 'Your {CPU} has ONE single CCD. Everything the repo tests about ''which CCD to prioritize'' assumes a two-chiplet CPU like the 9950X3D.' }
        @{ es = 'Tu {CPU} tiene dos CCD y solo uno lleva el 3D V-Cache. El acceso directo ''CS2 sin Core 0'' ya lanza el juego solo en el CCD con V-Cache; no necesitas tocar ''CPPC Prefer Cache'' en la BIOS para CS2.'
           en = 'Your {CPU} has two CCDs and only one carries the 3D V-Cache. The ''CS2 without Core 0'' shortcut already launches the game on the V-Cache CCD only; you do not need to touch ''CPPC Prefer Cache'' in the BIOS for CS2.' }
        @{ es = 'Desactivar Core 0 desde BIOS: en los benchmarks subio el 1% low ~7%, pero le quitas ese nucleo a todo el sistema. Si quieres el efecto usa el acceso directo con afinidad de la seccion Windows, que es reversible y no te deja sin nucleo para el resto del sistema.'
           en = 'Disabling Core 0 in the BIOS: in the benchmarks it raised the 1% low by ~7%, but you take that core away from the whole system. If you want the effect, use the affinity shortcut in the Windows section, which is reversible and does not leave the rest of the system without that core.' }
        @{ es = 'Apagar SMT: en el repo la carpeta 40 (PL SMT ON) dio 1053 de promedio, en el mismo rango que varias con SMT apagado. No hay evidencia clara de ganancia, y pierdes 8 hilos para todo lo demas que haces en el PC.'
           en = 'Turning off SMT: in the repo, folder 40 (PL SMT ON) averaged 1053, in the same range as several with SMT off. There is no clear evidence of a gain, and you lose 8 threads for everything else you do on the PC.' }
        @{ es = '3. Peligroso en TU placa'
           en = '3. Dangerous on YOUR board' }
        @{ es = 'BCLK sobre 100. El repo lo sube a 102, 103 y 104 (carpetas 009, 026, 027, 033, 034, 035). Las placas de gama alta como la X870 AORUS del repo traen generador de reloj EXTERNO, que mueve solo el reloj del CPU. Una placa de gama media normalmente NO lo trae: subir BCLK ahi arrastra tambien el reloj de PCIe y SATA, y eso puede corromper datos en tus NVMe. Ganancia esperable: 1-2%. No vale.'
           en = 'BCLK above 100. The repo raises it to 102, 103 and 104 (folders 009, 026, 027, 033, 034, 035). High-end boards like the repo''s X870 AORUS have an EXTERNAL clock generator, which moves only the CPU clock. A mid-range board usually does NOT: raising BCLK there also drags the PCIe and SATA clocks, and that can corrupt data on your NVMe drives. Expected gain: 1-2%. Not worth it.' }
        @{ es = 'LLC agresiva (carpeta 046, LLC Extreme). En un X3D sube el voltaje real bajo carga, y el 3D V-Cache es sensible al voltaje: es el componente que literalmente se quemaba con el bug de SoC del 2023. Dejalo en Auto.'
           en = 'Aggressive LLC (folder 046, LLC Extreme). On an X3D it raises the real voltage under load, and the 3D V-Cache is voltage sensitive: it is the part that literally burned with the 2023 SoC bug. Leave it on Auto.' }
        @{ es = 'FCLK 2100 o 2133 (carpetas 013, 021, 037, 042). Zen 5 lo soporta bien. En Zen 4 el punto dulce es 2000, a veces 2033. Sobre eso casi nunca postea estable y cuando lo hace la ganancia es menor que el riesgo de corrupcion silenciosa de memoria.'
           en = 'FCLK 2100 or 2133 (folders 013, 021, 037, 042). Zen 5 handles it well. On Zen 4 the sweet spot is 2000, sometimes 2033. Above that it almost never posts stable, and when it does the gain is smaller than the risk of silent memory corruption.' }
        @{ es = '4. Rompen tu perfil FACEIT'
           en = '4. They break your FACEIT profile' }
        @{ es = 'Desactivar fTPM (carpeta 014), Secure Boot, SVM o IOMMU. Tu propia captura del cliente de FACEIT lista Secure Boot, IOMMU, TPM 2.0, TPM Attestation, HVCI y Windows Security Updates como features recomendadas. Apagar cualquiera de ellas te saca de ese perfil.'
           en = 'Disabling fTPM (folder 014), Secure Boot, SVM or IOMMU. Your own screenshot of the FACEIT client lists Secure Boot, IOMMU, TPM 2.0, TPM Attestation, HVCI and Windows Security Updates as recommended features. Turning off any of them takes you out of that profile.' }
        @{ es = 'Defender es el caso intermedio y por eso tiene seccion propia: se puede manejar por escalones sin apagarlo del todo. Las otras cinco no tienen termino medio.'
           en = 'Defender is the in-between case and that is why it has its own section: it can be handled step by step without turning it fully off. The other five have no middle ground.' }
        @{ es = '5. Mitos que circulan y no estan ni en el repo'
           en = '5. Myths that go around and are not even in the repo' }
        @{ es = 'bcdedit /set useplatformclock true (y useplatformtick). Es el tweak mas repetido en guias de gaming de YouTube. En Windows 10 y 11 modernos tipicamente EMPEORA el rendimiento y los tiempos de frame, porque fuerza a usar el HPET en vez del temporizador invariante del TSC. Si una guia te lo recomienda, desconfia de toda esa guia.'
           en = 'bcdedit /set useplatformclock true (and useplatformtick). It is the most repeated tweak in YouTube gaming guides. On modern Windows 10 and 11 it typically makes performance and frame times WORSE, because it forces HPET instead of the invariant TSC timer. If a guide recommends it, distrust that whole guide.' }
        @{ es = '''Debloat'' descargados de sitios random, .reg de foros, ''optimizadores'' de un clic. Ejecutan cientos de cambios sin explicarte ninguno, suelen apagar servicios que un anticheat necesita, y no se pueden revertir. Si vas a usar uno, que sea open source y conocido, como WinUtil de Chris Titus.'
           en = '''Debloat'' scripts downloaded from random sites, .reg files from forums, one-click ''optimizers''. They run hundreds of changes without explaining any of them, often turn off services an anti-cheat needs, and cannot be reverted. If you are going to use one, make it open source and well known, like Chris Titus''s WinUtil.' }
        @{ es = 'MSI mode / afinidad de interrupciones por dispositivo. Tiene fundamento tecnico real, pero mal configurado deja el sistema sin arrancar y recuperarlo requiere consola de recuperacion. No esta en esta herramienta a proposito.'
           en = 'MSI mode / per-device interrupt affinity. It has a real technical basis, but if misconfigured the system will not boot and recovering it requires the recovery console. It is left out of this tool on purpose.' }
        @{ es = 'Desactivar la paginacion teniendo 32GB. Algunos juegos y anticheats requieren archivo de paginacion y fallan sin el. CS2 no gana nada.'
           en = 'Disabling the page file with 32GB. Some games and anti-cheats require a page file and fail without it. CS2 gains nothing.' }
        @{ es = '6. Cosas que dan casi nada (no pierdas tiempo)'
           en = '6. Things that give almost nothing (do not waste time)' }
        @{ es = 'Efectos visuales en rendimiento .......... ~0 FPS en CS2
Telemetria / DiagTrack ................... ~0 FPS
Game Mode encendido vs apagado ........... 821 vs 831 en el repo = ruido
Modo de pantalla (fullscreen/ventana) .... 833 vs 831 en el repo = ruido
Overclock de GPU ......................... 1014 vs ~1020 en el repo = ruido
Chris Titus Utility (solo debloat) ....... 827 vs 821 = ruido'
           en = 'Visual effects set to performance ........ ~0 FPS in CS2
Telemetry / DiagTrack .................... ~0 FPS
Game Mode on vs off ...................... 821 vs 831 in the repo = noise
Display mode (fullscreen/window) ......... 833 vs 831 in the repo = noise
GPU overclock ............................ 1014 vs ~1020 in the repo = noise
Chris Titus Utility (debloat only) ....... 827 vs 821 = noise' }
        @{ es = 'Todos estos estan medidos en el propio repo y la diferencia esta dentro del margen de error. No significa que esten mal, significa que no son donde esta la ganancia. La ganancia real del repo (de 821 a 1044 en perfil Faceit) vino casi toda de BIOS: EXPO, FCLK, timings de memoria y Curve Optimizer.'
           en = 'All of these are measured in the repo itself and the difference is within the margin of error. That does not mean they are wrong; it means they are not where the gain is. The repo''s real gain (from 821 to 1044 on the Faceit profile) came almost entirely from the BIOS: EXPO, FCLK, memory timings and Curve Optimizer.' }
        @{ es = 'Resumen honesto'
           en = 'Honest summary' }
        @{ es = 'Tu orden de prioridad deberia ser: 1) timings de memoria y FCLK, 2) Curve Optimizer, 3) los tweaks de alto impacto de la seccion Windows (mouse, USB, MMCSS), 4) ajustes del panel de NVIDIA. Todo lo demas es decoracion.'
           en = 'Your priority order should be: 1) memory timings and FCLK, 2) Curve Optimizer, 3) the high-impact tweaks in the Windows section (mouse, USB, MMCSS), 4) NVIDIA panel settings. Everything else is decoration.' }
        @{ es = 'Defender mientras juegas'
           en = 'Defender while you play' }
        @{ es = 'Esto va contra el perfil Faceit Ready que guia el resto de la herramienta. Tu captura del anti-cheat lista las actualizaciones de seguridad de Windows entre las features recomendadas, y Defender es parte de ese paquete. Lo que hagas aqui es bajo tu propio riesgo.'
           en = 'This goes against the Faceit Ready profile that guides the rest of the tool. Your screenshot of the anti-cheat lists Windows security updates among the recommended features, and Defender is part of that package. Whatever you do here is at your own risk.' }
        @{ es = 'Dicho eso, el escaneo en tiempo real si puede generar micro-stutters cuando toca archivos del juego o de Steam mientras cargas un mapa. El punto es que casi todo ese problema se arregla sin apagar nada.'
           en = 'That said, real-time scanning can cause micro-stutters when it touches game or Steam files while you load a map. The point is that almost all of that problem can be fixed without turning anything off.' }
        @{ es = 'La escalera, de abajo hacia arriba'
           en = 'The ladder, from the bottom up' }
        @{ es = 'Escalon 1 - Exclusiones. Le dices a Defender que no escanee la carpeta de CS2 ni los procesos cs2.exe y steam.exe. Te saca practicamente todo el stutter atribuible a Defender y sigues protegido en el resto del sistema. Riesgo: ninguno relevante. Empieza por aqui.'
           en = 'Step 1 - Exclusions. You tell Defender not to scan the CS2 folder or the cs2.exe and steam.exe processes. It removes practically all the stutter caused by Defender and you stay protected on the rest of the system. Risk: nothing meaningful. Start here.' }
        @{ es = 'Escalon 2 - Nube y envio de muestras al minimo. Defender deja de consultar al servicio en la nube y de subir archivos. Quita latencia de red durante el escaneo. Riesgo: deteccion algo mas lenta de amenazas nuevas.'
           en = 'Step 2 - Cloud and sample submission at minimum. Defender stops querying the cloud service and uploading files. It removes network latency during scans. Risk: somewhat slower detection of new threats.' }
        @{ es = 'Escalon 3 - Apagar solo durante la partida. Crea un acceso directo que apaga la proteccion en tiempo real, lanza CS2 con la afinidad configurada, y la vuelve a encender cuando cierras el juego. Riesgo: estas sin antivirus mientras juegas. Si la ventana del script se cierra sola o se cuelga, Defender puede quedar apagado.'
           en = 'Step 3 - Turn it off only during the match. Creates a shortcut that turns off real-time protection, launches CS2 with the configured affinity, and turns it back on when you close the game. Risk: you have no antivirus while you play. If the script window closes by itself or hangs, Defender may stay off.' }
        @{ es = 'Escalon 4 - Apagarlo del todo. Queda apagado hasta que lo enciendas a mano o Windows lo reactive solo. Es el escalon que no recomiendo para una maquina que usas tambien para trabajar y navegar.'
           en = 'Step 4 - Turn it off completely. It stays off until you turn it on by hand or Windows turns it back on by itself. It is the step I do not recommend for a machine you also use for work and browsing.' }
        @{ es = 'Tamper Protection: leelo antes de reclamar'
           en = 'Tamper Protection: read this before complaining' }
        @{ es = 'Si la Proteccion contra manipulaciones esta activa (viene asi de fabrica), TODOS los intentos de apagar Defender por script FALLAN EN SILENCIO. El comando devuelve exito y Defender sigue encendido. No es un bug de esta herramienta, es un diseno de Microsoft para que el malware no pueda apagarse el antivirus.'
           en = 'If Tamper Protection is on (it ships that way), ALL attempts to turn off Defender from a script FAIL SILENTLY. The command reports success and Defender stays on. It is not a bug in this tool; Microsoft designed it so malware cannot turn off the antivirus.' }
        @{ es = 'Para desactivarla hay que hacerlo a mano, a proposito: Seguridad de Windows > Proteccion antivirus y contra amenazas > Administrar la configuracion > Proteccion contra manipulaciones. Esta herramienta no lo hace por ti y no deberia: si algo puede apagar esa proteccion automaticamente, deja de servir para lo que existe.'
           en = 'To turn it off you have to do it by hand, on purpose: Windows Security > Virus & threat protection > Manage settings > Tamper Protection. This tool does not do it for you and should not: if something could turn that protection off automatically, it would stop serving its purpose.' }
        @{ es = 'El panel de estado de arriba te dice en que esta. Si dice ACTIVA, los escalones 3 y 4 no van a tener efecto.'
           en = 'The status panel above tells you where it stands. If it says ON, steps 3 and 4 will have no effect.' }
        @{ es = 'Que esperar en FPS'
           en = 'What to expect in FPS' }
        @{ es = 'En el repo, la configuracion 34 (bclk 102 ultimate nodefender) dio 1139 de promedio contra 1044 de la 38 (Faceit Ready). Son ~95 FPS, un 8%. Pero entre esas dos carpetas cambian TAMBIEN ajustes de BIOS, asi que atribuirle los 95 FPS completos a Defender seria mentir.'
           en = 'In the repo, configuration 34 (bclk 102 ultimate nodefender) averaged 1139 versus 1044 for configuration 38 (Faceit Ready). That is ~95 FPS, 8%. But BIOS settings ALSO change between those two folders, so crediting all 95 FPS to Defender would be a lie.' }
        @{ es = 'Lo honesto: con exclusiones bien puestas, la diferencia de apagar Defender del todo suele quedar dentro del margen de error en el FPS promedio. Donde si se puede notar es en 1% lows durante la carga del mapa. Midelo tu con CapFrameX antes de decidir que vale la pena.'
           en = 'The honest answer: with good exclusions in place, the difference from turning Defender fully off usually stays within the margin of error for average FPS. Where it can show is in 1% lows during map loading. Measure it yourself with CapFrameX before deciding it is worth it.' }
        @{ es = 'Si algo sale mal'
           en = 'If something goes wrong' }
        @{ es = 'Reactivar: el boton ''Reactivar proteccion'' de abajo, o Seguridad de Windows directamente.'
           en = 'To turn it back on: the ''Turn protection back on'' button below, or Windows Security directly.' }
        @{ es = 'Windows suele reactivar Defender solo despues de un rato o al reiniciar si detecta que no hay otro antivirus. Eso es esperado, no es un fallo.'
           en = 'Windows usually turns Defender back on by itself after a while or on restart if it sees there is no other antivirus. That is expected, not a failure.' }
        @{ es = 'Si FACEIT te empieza a reclamar al entrar a una partida, revierte todo y reinicia antes de abrir el cliente.'
           en = 'If FACEIT starts complaining when you join a match, revert everything and restart before opening the client.' }
        @{ es = 'E. Tu monitor: verifica que realmente este a su maximo'
           en = 'E. Your monitor: check that it really runs at its maximum' }
        @{ es = 'Es mas comun de lo que crees tener el monitor corriendo a 60Hz o 144Hz sin darte cuenta, sobre todo despues de reinstalar Windows o cambiar de cable.'
           en = 'It is more common than you think to have the monitor running at 60Hz or 144Hz without noticing, especially after reinstalling Windows or changing cables.' }
        @{ es = 'Configuracion > Sistema > Pantalla > Configuracion avanzada de pantalla
  -> Frecuencia de actualizacion elegida: la mas alta de la lista (Windows hoy reporta {HZ} Hz)
Panel de la GPU (NVIDIA: Cambiar resolucion)
  -> verifica tambien ahi, a veces difieren'
           en = 'Settings > System > Display > Advanced display
  -> Choose a refresh rate: the highest on the list (Windows currently reports {HZ} Hz)
GPU panel (NVIDIA: Change resolution)
  -> check there too, sometimes they differ' }
        @{ es = 'La pestana ''Estado del PC'' te muestra la frecuencia que Windows reporta para cada salida activa. Si dice 60 Hz, ya encontraste tu problema y no era la BIOS.'
           en = 'The ''PC status'' tab shows the refresh rate Windows reports for each active output. If it says 60 Hz, you found your problem and it was not the BIOS.' }
        @{ es = 'Cable: para 1080p sobre 240Hz necesitas DisplayPort. HDMI 2.0 no da el ancho de banda. Usa el cable que vino con el monitor.'
           en = 'Cable: for 1080p above 240Hz you need DisplayPort. HDMI 2.0 does not have the bandwidth. Use the cable that came with the monitor.' }
        @{ es = 'Un segundo monitor a otra frecuencia puede forzar a la GPU a mantener clocks altos de memoria en idle. Es normal, no es un problema.'
           en = 'A second monitor at another refresh rate can force the GPU to keep memory clocks high at idle. That is normal, not a problem.' }
        @{ es = 'Overdrive del monitor: subirlo al maximo suele meter overshoot (halos invertidos). Prueba el nivel medio antes que el extremo.'
           en = 'Monitor overdrive: maxing it out usually adds overshoot (inverse ghosting). Try the middle level before the extreme one.' }
        @{ es = 'Opciones de lanzamiento de CS2'
           en = 'CS2 launch options' }
        @{ es = 'Aviso de fuente: esta lista se escribio SIN verificacion web, con conocimiento hasta mayo de 2026. Las opciones de lanzamiento cambian parche a parche. Cada entrada va marcada con su nivel de confianza. Antes de pegarte una lista larga a ciegas, verifica contra la pagina oficial de soporte de Steam para CS2.'
           en = 'Source notice: this list was written WITHOUT web verification, with knowledge up to May 2026. Launch options change from patch to patch. Each entry is marked with its confidence level. Before pasting a long list blindly, check it against the official Steam support page for CS2.' }
        @{ es = 'Donde se ponen'
           en = 'Where they go' }
        @{ es = 'Biblioteca de Steam > clic derecho en Counter-Strike 2 > Propiedades
  > General > Opciones de lanzamiento'
           en = 'Steam Library > right-click Counter-Strike 2 > Properties
  > General > Launch Options' }
        @{ es = 'Van todas en una sola linea separadas por espacio.'
           en = 'They all go on a single line separated by spaces.' }
        @{ es = 'Las que empiezan con guion (-) son parametros del motor.'
           en = 'Those starting with a dash (-) are engine parameters.' }
        @{ es = 'Las que empiezan con mas (+) son comandos de consola que se ejecutan al arrancar. Cualquier convar del juego sirve con +.'
           en = 'Those starting with a plus (+) are console commands run at startup. Any game convar works with +.' }
        @{ es = 'Menos es mas. Cada opcion que no entiendes es una variable extra cuando algo falla. La mayoria de los jugadores profesionales usan 3 o 4, no 15.'
           en = 'Less is more. Every option you do not understand is one more variable when something breaks. Most pro players use 3 or 4, not 15.' }
        @{ es = 'Un set tipico de opciones, analizado (las tuyas reales estan en la pestana CS2)'
           en = 'A typical set of options, analyzed (your real ones are in the CS2 tab)' }
        @{ es = '+fps_max 0 : correcta. Quita el limite de FPS. Alternativa valida es capear en {CAP} si usas G-Sync/FreeSync.'
           en = '+fps_max 0 : correct. Removes the FPS limit. A valid alternative is to cap at {CAP} if you use G-Sync/FreeSync.' }
        @{ es = '-refresh {HZ} : correcta y util si el numero es la frecuencia real de tu monitor. Windows hoy reporta {HZ} Hz; si tu monitor da mas, subelo primero en Windows.'
           en = '-refresh {HZ} : correct and useful if the number is your monitor''s real refresh rate. Windows currently reports {HZ} Hz; if your monitor goes higher, raise it in Windows first.' }
        @{ es = '-nojoy : inofensiva. Desactiva el soporte de joystick. El ahorro de memoria era relevante en CS:GO; en CS2 el beneficio es practicamente nulo. No molesta, pero no esperes nada.'
           en = '-nojoy : harmless. Disables joystick support. The memory saving mattered in CS:GO; in CS2 the benefit is practically zero. It does no harm, but do not expect anything.' }
        @{ es = '-high : REDUNDANTE contigo. Tu .reg de IFEO ya pone cs2.exe en prioridad High al crear el proceso, que es mas confiable que hacerlo desde el juego ya arrancado. Deja uno de los dos, no ambos. Yo dejaria el IFEO (esta como toggle en la seccion Windows) y sacaria -high.'
           en = '-high : REDUNDANT for you. Your IFEO .reg already sets cs2.exe to High priority when the process is created, which is more reliable than doing it from the game once it is running. Keep one of the two, not both. I would keep IFEO (it is a toggle in the Windows section) and drop -high.' }
        @{ es = '-mainthreadpriority 2 : NO me consta que sea una opcion real de CS2. Puede existir y yo no tenerla, o el motor puede estar ignorandola en silencio, que es lo que Source hace con parametros desconocidos. Verificala antes de confiar en ella.'
           en = '-mainthreadpriority 2 : I cannot confirm it is a real CS2 option. It may exist and I may not know it, or the engine may be ignoring it silently, which is what Source does with unknown parameters. Verify it before relying on it.' }
        @{ es = 'Como verificar si una opcion hace algo'
           en = 'How to check whether an option does anything' }
        @{ es = 'Prioridad del proceso: Administrador de tareas > pestana Detalles > clic derecho en cs2.exe > Establecer prioridad. Te muestra la actual marcada.'
           en = 'Process priority: Task Manager > Details tab > right-click cs2.exe > Set priority. It shows the current one checked.' }
        @{ es = 'Prioridad por hilo: Process Explorer de Sysinternals > doble clic en cs2.exe > pestana Threads > columna de prioridad. Si -mainthreadpriority hace algo, el hilo principal tendria un valor distinto a los demas. Si salen todos iguales, no hace nada.'
           en = 'Per-thread priority: Sysinternals Process Explorer > double-click cs2.exe > Threads tab > priority column. If -mainthreadpriority does something, the main thread would have a different value from the others. If they are all the same, it does nothing.' }
        @{ es = 'Salida de consola: agrega -condebug y revisa game\\csgo\\console.log despues de cerrar. Ahi queda lo que el motor reporto al arrancar.'
           en = 'Console output: add -condebug and check game\\csgo\\console.log after closing. That holds what the engine reported at startup.' }
        @{ es = 'Y lo mas importante: 3 capturas de CapFrameX con la opcion y 3 sin ella. Si la diferencia esta dentro del ruido, la opcion no sirve por mas que un video de YouTube diga lo contrario.'
           en = 'And most important: 3 CapFrameX captures with the option and 3 without it. If the difference is within the noise, the option is useless no matter what a YouTube video says.' }
        @{ es = 'Confianza alta: funcionan en CS2'
           en = 'High confidence: they work in CS2' }
        @{ es = '-high ................ sube la prioridad del proceso
-fullscreen .......... fuerza pantalla completa
-windowed / -sw ...... modo ventana
-w <ancho> -h <alto> . resolucion forzada
-refresh <hz> ........ frecuencia de actualizacion
-console ............. abre la consola al iniciar
-condebug ............ vuelca la consola a csgo\\console.log
-language <idioma> ... fuerza el idioma del cliente
-nojoy ............... desactiva soporte de joystick
-insecure ............ sin VAC, SOLO para practicar offline
+<cualquier convar> .. ejecuta ese comando al arrancar'
           en = '-high ................ raises the process priority
-fullscreen .......... forces fullscreen
-windowed / -sw ...... windowed mode
-w <width> -h <height> forced resolution
-refresh <hz> ........ refresh rate
-console ............. opens the console at startup
-condebug ............ dumps the console to csgo\\console.log
-language <language> . forces the client language
-nojoy ............... disables joystick support
-insecure ............ no VAC, ONLY for offline practice
+<any convar> ........ runs that command at startup' }
        @{ es = '-insecure te deja sin VAC. No entres a matchmaking con eso puesto. Si lo usas para practicar, sacalo despues.'
           en = '-insecure leaves you without VAC. Do not join matchmaking with it set. If you use it to practice, remove it afterwards.' }
        @{ es = 'Confianza media: existen pero no las recomiendo'
           en = 'Medium confidence: they exist but I do not recommend them' }
        @{ es = '-threads <n> ......... el motor reparte hilos solo y mejor.
                       Forzarlo suele EMPEORAR los 1% lows.
-tickrate <n> ........ solo afecta servidores locales de practica.
                       El matchmaking de CS2 usa subtick, no lo cambia.
-allow_third_party_software
                       permite software que CS2 bloquearia.
                       Solo si tienes un overlay concreto que no carga.
-noreflex ............ desactiva NVIDIA Reflex. Justo lo contrario
                       de lo que quieres con una NVIDIA.'
           en = '-threads <n> ......... the engine assigns threads on its own, and better.
                       Forcing it usually makes 1% lows WORSE.
-tickrate <n> ........ only affects local practice servers.
                       CS2 matchmaking uses subtick, it does not change it.
-allow_third_party_software
                       allows software that CS2 would block.
                       Only if you have a specific overlay that will not load.
-noreflex ............ disables NVIDIA Reflex. The exact opposite
                       of what you want with an NVIDIA card.' }
        @{ es = 'Herencia de CS:GO: ya no hacen nada en CS2'
           en = 'Left over from CS:GO: they do nothing in CS2 anymore' }
        @{ es = 'CS2 es Source 2, motor distinto. Estas aparecen en casi toda guia copiada y son ruido:'
           en = 'CS2 is Source 2, a different engine. These show up in almost every copied guide and are noise:' }
        @{ es = '-novid ............... CS2 no tiene video de intro
-d3d9ex / -nod3d9ex .. Source 2 no usa D3D9
-heapsize <n> ........ ignorada desde hace anios
-freq ................ reemplazada por -refresh
-softparticlesdefaultoff
-limitvsconst
-forcenovsync
-processheap'
           en = '-novid ............... CS2 has no intro video
-d3d9ex / -nod3d9ex .. Source 2 does not use D3D9
-heapsize <n> ........ ignored for years
-freq ................ replaced by -refresh
-softparticlesdefaultoff
-limitvsconst
-forcenovsync
-processheap' }
        @{ es = 'Mitos directos'
           en = 'Plain myths' }
        @{ es = '-USEALLAVAILABLECORES : es un parametro de Unreal Engine. CS2 no es Unreal. No hace absolutamente nada y verlo en una guia es senal de que esa guia se copio sin entender.'
           en = '-USEALLAVAILABLECORES : it is an Unreal Engine parameter. CS2 is not Unreal. It does absolutely nothing, and seeing it in a guide is a sign that the guide was copied without understanding.' }
        @{ es = '-maxMem / -malloc / cualquier cosa que prometa ''reservar RAM'': no existen en Source 2.'
           en = '-maxMem / -malloc / anything that promises to ''reserve RAM'': they do not exist in Source 2.' }
        @{ es = 'Listas de 15 opciones que circulan en TikTok y Discord. Si una opcion no la puedes explicar y medir, sacala.'
           en = 'Lists of 15 options going around on TikTok and Discord. If you cannot explain and measure an option, drop it.' }
        @{ es = 'Mi recomendacion para tu equipo'
           en = 'My recommendation for your PC' }
        @{ es = 'Y la prioridad High la dejas via IFEO con el toggle de la seccion Windows, que es reversible y detectable. Si quieres cargar un autoexec, agregas +exec autoexec.'
           en = 'And leave High priority to IFEO with the toggle in the Windows section, which is reversible and detectable. If you want to load an autoexec, add +exec autoexec.' }
        @{ es = 'Despues mide. Si -mainthreadpriority resulta hacer algo verificable con Process Explorer, la vuelves a poner con datos en la mano.'
           en = 'Then measure. If -mainthreadpriority turns out to do something you can verify with Process Explorer, put it back with data in hand.' }
        @{ es = 'Fuentes para verificar'
           en = 'Sources to verify' }
        @{ es = 'Pagina oficial de soporte de Steam para Counter-Strike 2: es la unica autoritativa, aunque incompleta.'
           en = 'The official Steam support page for Counter-Strike 2: the only authoritative one, though incomplete.' }
        @{ es = 'La consola del propio juego para convars: cvarlist, help <comando>, findflags. Para convars esto le gana a cualquier wiki.'
           en = 'The game''s own console for convars: cvarlist, help <command>, findflags. For convars this beats any wiki.' }
        @{ es = 'Wikis comunitarias: las mas completas para launch options, pero mantenidas por terceros y arrastran opciones muertas de CS:GO. Contrasta siempre.'
           en = 'Community wikis: the most complete for launch options, but maintained by third parties and they carry dead CS:GO options. Always cross-check.' }
        @{ es = 'Tu configuracion de CS2: donde vive y como sacarla'
           en = 'Your CS2 config: where it lives and how to get it out' }
        @{ es = 'CS2 ya no guarda tu configuracion en game\\csgo\\cfg\\config.cfg como hacia CS:GO. Si estuviste buscando ahi, por eso no encontrabas nada.'
           en = 'CS2 no longer stores your config in game\\csgo\\cfg\\config.cfg like CS:GO did. If you were looking there, that is why you found nothing.' }
        @{ es = 'Donde esta de verdad'
           en = 'Where it really is' }
        @{ es = 'C:\\Program Files (x86)\\Steam\\userdata\\<tu_ID>\\730\\local\\cfg\\'
           en = 'C:\\Program Files (x86)\\Steam\\userdata\\<your_ID>\\730\\local\\cfg\\' }
        @{ es = 'El panel de la izquierda te muestra la ruta exacta de tu equipo, con los archivos y sus fechas.'
           en = 'The panel on the left shows the exact path on your PC, with the files and their dates.' }
        @{ es = 'cs2_user_convars_0_slot0.vcfg .. TODOS los comandos que cambiaste
                                  del valor por defecto. Esto es lo que buscas.
cs2_user_keys_0_slot0.vcfg ..... todos tus binds
cs2_video.txt .................. settings graficos'
           en = 'cs2_user_convars_0_slot0.vcfg .. ALL the commands you changed
                                  from the default. This is what you want.
cs2_user_keys_0_slot0.vcfg ..... all your binds
cs2_video.txt .................. graphics settings' }
        @{ es = 'Ese primer archivo es literalmente el diff contra los valores de fabrica. Todo lo que alguna vez escribiste en consola y quedo guardado, esta ahi. Abrelo con cualquier editor de texto.'
           en = 'That first file is literally the diff against the factory values. Everything you ever typed in the console that got saved is there. Open it with any text editor.' }
        @{ es = 'Esa carpeta la sincroniza Steam Cloud. Si editas los archivos con Steam abierto, te los puede pisar. Cierra Steam antes de modificar.'
           en = 'Steam Cloud syncs that folder. If you edit the files with Steam open, it may overwrite them. Close Steam before editing.' }
        @{ es = 'Otras formas de sacarlos, desde la consola'
           en = 'Other ways to get them out, from the console' }
        @{ es = 'host_writeconfig miconfig
   -> escribe game\\csgo\\cfg\\miconfig.cfg, legible y portable

cvarlist
   -> lista TODOS los convars con su valor actual
   -> combinalo con -condebug y revisa csgo\\console.log

help <comando>
   -> que hace un convar puntual y su rango valido

findflags <flag>
   -> busca convars por tipo'
           en = 'host_writeconfig myconfig
   -> writes game\\csgo\\cfg\\myconfig.cfg, readable and portable

cvarlist
   -> lists ALL convars with their current value
   -> combine it with -condebug and check csgo\\console.log

help <command>
   -> what a specific convar does and its valid range

findflags <flag>
   -> finds convars by type' }
        @{ es = 'autoexec.cfg en CS2'
           en = 'autoexec.cfg in CS2' }
        @{ es = 'Va en: <carpeta del juego>\\game\\csgo\\cfg\\autoexec.cfg'
           en = 'It goes in: <game folder>\\game\\csgo\\cfg\\autoexec.cfg' }
        @{ es = 'En CS2 NO se ejecuta solo de forma confiable. Necesitas agregar +exec autoexec a las opciones de lanzamiento.'
           en = 'In CS2 it does NOT run reliably by itself. You need to add +exec autoexec to the launch options.' }
        @{ es = 'Termina el archivo con host_writeconfig si quieres que los valores queden persistidos.'
           en = 'End the file with host_writeconfig if you want the values to persist.' }
        @{ es = 'Si un comando del autoexec no existe o cambio de nombre tras un parche, el juego ignora esa linea en silencio. Revisa con -condebug si algo no te esta aplicando.'
           en = 'If an autoexec command does not exist or was renamed after a patch, the game silently ignores that line. Check with -condebug if something is not being applied.' }
        @{ es = 'Respaldo'
           en = 'Backup' }
        @{ es = 'El boton ''Exportar config al escritorio'' copia las carpetas cfg de todas tus cuentas, los .cfg de la carpeta del juego, y un launch_options.txt con las opciones detectadas. Hazlo ANTES de reinstalar Windows: es lo unico de tu setup que no se recupera solo.'
           en = 'The ''Export config to desktop'' button copies the cfg folders of all your accounts, the .cfg files from the game folder, and a launch_options.txt with the detected options. Do it BEFORE reinstalling Windows: it is the only part of your setup that does not come back by itself.' }
        @{ es = 'Ajustes de Steam y del juego'
           en = 'Steam and game settings' }
        @{ es = 'Descargas: desmarca ''Permitir descargas durante el juego''. Una actualizacion de otro juego en mitad de una partida te arruina los 1% lows y satura la red.'
           en = 'Downloads: untick ''Allow downloads during gameplay''. An update for another game in the middle of a match ruins your 1% lows and saturates the network.' }
        @{ es = 'Overlay de Steam: desactivarlo baja algo de overhead, PERO lo necesitas si usas el navegador in-game o compras skins desde el juego. Pruebalo y mide; no es obvio que gane.'
           en = 'Steam overlay: turning it off cuts a bit of overhead, BUT you need it if you use the in-game browser or buy skins from the game. Try it and measure; it is not obvious that it helps.' }
        @{ es = 'Steam Input: en Propiedades de CS2 > Controlador > desactivar. Si no usas mando, es una capa menos entre tu mouse y el juego.'
           en = 'Steam Input: in CS2 Properties > Controller > turn it off. If you do not use a controller, it is one less layer between your mouse and the game.' }
        @{ es = 'Transmision (broadcast): desactivada. Si esta en ''Amigos pueden ver'', Steam puede estar codificando video sin que lo sepas.'
           en = 'Broadcasting: off. If it is set to ''Friends can watch'', Steam may be encoding video without you knowing.' }
        @{ es = 'Region de descarga: la mas cercana a Concepcion. No afecta FPS pero si los tiempos de actualizacion.'
           en = 'Download region: the closest one to Concepcion. It does not affect FPS but it does affect update times.' }
        @{ es = 'Verificar integridad de los archivos del juego despues de cada parche grande. Un archivo corrupto se manifiesta como stutter, no como error.'
           en = 'Verify integrity of game files after every big patch. A corrupt file shows up as stutter, not as an error.' }
        @{ es = 'Settings graficos: que da FPS y que da visibilidad'
           en = 'Graphics settings: what gives FPS and what gives visibility' }
        @{ es = 'A 1080p con {GPU} casi seguro estas limitado por CPU, asi que bajar settings graficos te da MENOS de lo que crees. Lo que si cambia es la visibilidad.'
           en = 'At 1080p with {GPU} you are almost certainly CPU-limited, so lowering graphics settings gives you LESS than you think. What does change is visibility.' }
        @{ es = 'DA FPS DE VERDAD (en CPU-bound, poco):
  Detalle de sombras ............ Medio o Alto, no Muy alto
  Detalle de efectos ............ Bajo
  Detalle de sombreado .......... Bajo
  Oclusion ambiental ............ Desactivada
  MSAA .......................... CS2 lo necesita menos, prueba 2x o ninguno

NO LOS BAJES, TE QUITAN VISIBILIDAD:
  Modelos y texturas ............ Alto
  Resolucion de textura ......... Alta
  Aumentar contraste de jugador . ACTIVADO (muy importante)

SIEMPRE:
  Sincronizacion vertical ....... Desactivada
  Desenfoque de movimiento ...... Desactivado
  NVIDIA Reflex ................. Activado + Boost
  Modo de pantalla .............. Pantalla completa (NO sin bordes)
  Procesamiento multinucleo ..... Activado'
           en = 'REAL FPS GAIN (when CPU-bound, small):
  Shadow quality ................ Medium or High, not Very High
  Particle detail ............... Low
  Shader detail ................. Low
  Ambient occlusion ............. Disabled
  MSAA .......................... CS2 needs it less, try 2x or none

DO NOT LOWER THESE, THEY COST VISIBILITY:
  Model / texture detail ........ High
  Texture filtering mode ........ High
  Boost player contrast ......... ENABLED (very important)

ALWAYS:
  Wait for vertical sync ........ Disabled
  Motion blur ................... Disabled
  NVIDIA Reflex ................. Enabled + Boost
  Display mode .................. Fullscreen (NOT borderless)
  Multicore rendering ........... Enabled' }
        @{ es = 'Escalado de resolucion / FidelityFX: a 1080p con una GPU dedicada actual no lo necesitas y degrada la imagen. Dejalo en nativo.'
           en = 'Resolution scaling / FidelityFX: at 1080p with a current dedicated GPU you do not need it and it degrades the image. Leave it at native.' }
        @{ es = 'Resolucion y aspecto'
           en = 'Resolution and aspect ratio' }
        @{ es = '1920x1080 nativo en un monitor de 24-25 pulgadas es lo correcto. El 4:3 estirado es herencia de CS 1.6 y CS:GO: te hace los modelos mas anchos pero pierdes vision periferica, que en CS2 importa mas.'
           en = '1920x1080 native on a 24-25 inch monitor is right. Stretched 4:3 is a holdover from CS 1.6 and CS:GO: it makes models wider but you lose peripheral vision, which matters more in CS2.' }
        @{ es = 'Si igual quieres probar 4:3 estirado, el escalado tiene que estar ''realizado en GPU'' en el panel de NVIDIA, no en el monitor, o metes latencia.'
           en = 'If you still want to try stretched 4:3, scaling has to be ''performed on GPU'' in the NVIDIA panel, not on the monitor, or you add latency.' }
        @{ es = 'Convars que vale la pena revisar'
           en = 'Convars worth checking' }
        @{ es = 'fps_max 0            sin limite (o {CAP} si usas G-Sync)
fps_max_ui 0         el menu tambien sin limite
cl_autohelp 0
cl_showfps 1         util mientras mides, apagalo despues
rate 786432          el maximo permitido
cl_updaterate / cl_cmdrate / cl_interp
                     ya NO se configuran en CS2: el subtick
                     los maneja el servidor. Si una guia te
                     dice que los pongas, es de CS:GO.'
           en = 'fps_max 0            no limit (or {CAP} if you use G-Sync)
fps_max_ui 0         the menu without a limit too
cl_autohelp 0
cl_showfps 1         useful while you measure, turn it off later
rate 786432          the maximum allowed
cl_updaterate / cl_cmdrate / cl_interp
                     are NO longer set in CS2: subtick
                     is handled by the server. If a guide
                     tells you to set them, it is from CS:GO.' }
        @{ es = 'Nivel de confianza medio en los nombres exactos de convars: cambian entre parches. Verificalos con ''help <comando>'' en la consola antes de meterlos a un autoexec.'
           en = 'Medium confidence on exact convar names: they change between patches. Check them with ''help <command>'' in the console before putting them in an autoexec.' }
        @{ es = 'Audio, entrada y polling'
           en = 'Audio, input and polling' }
        @{ es = 'Tu mouse a 8000 Hz: pruebalo, no lo asumas'
           en = 'Your mouse at 8000 Hz: test it, do not assume' }
        @{ es = 'Tu Attack Shark R82HE a 8000 Hz manda 8000 interrupciones por segundo que el CPU tiene que atender. En un juego CPU-bound como CS2 hay reportes consistentes de PERDIDA de FPS al subir de 1000 a 8000 Hz. Mas no es automaticamente mejor.'
           en = 'Your Attack Shark R82HE at 8000 Hz sends 8000 interrupts per second that the CPU has to handle. In a CPU-bound game like CS2 there are consistent reports of FPS LOSS when going from 1000 to 8000 Hz. More is not automatically better.' }
        @{ es = 'Prueba concreta: 3 capturas de CapFrameX a 1000 Hz, 3 a 2000, 3 a 4000, 3 a 8000, mismo mapa de benchmark. Mira el 1% low, no el promedio. Es posible que tu mejor configuracion sea 2000 o 4000.'
           en = 'Concrete test: 3 CapFrameX captures at 1000 Hz, 3 at 2000, 3 at 4000, 3 at 8000, same benchmark map. Look at the 1% low, not the average. Your best setting may well be 2000 or 4000.' }
        @{ es = 'El beneficio real de pasar de 1000 a 8000 Hz en latencia es de fracciones de milisegundo. El costo en CPU es medible. Haz la cuenta tu.'
           en = 'The real latency benefit of going from 1000 to 8000 Hz is a fraction of a millisecond. The CPU cost is measurable. Do the math yourself.' }
        @{ es = 'Tu configuracion de sensibilidad'
           en = 'Your sensitivity settings' }
        @{ es = '800 DPI x 1.2 in-game = 960 eDPI
Windows: 6/11 (panel clasico) = 10/20 (Configuracion nueva)'
           en = '800 DPI x 1.2 in-game = 960 eDPI
Windows: 6/11 (classic panel) = 10/20 (new Settings)' }
        @{ es = '6/11 y 10/20 son el MISMO valor: la posicion 1:1 sin escalado del cursor. Lo tienes correcto. Cualquier otra posicion hace que Windows multiplique o divida los conteos del sensor y pierdes precision.'
           en = '6/11 and 10/20 are the SAME value: the 1:1 position with no cursor scaling. You have it right. Any other position makes Windows multiply or divide the sensor counts and you lose precision.' }
        @{ es = '960 eDPI esta en el rango bajo-medio tipico competitivo. No hay un valor correcto, pero cambiarlo seguido es lo peor que puedes hacer.'
           en = '960 eDPI is in the typical low-to-mid competitive range. There is no correct value, but changing it often is the worst thing you can do.' }
        @{ es = 'Aceleracion del puntero desactivada: esta como toggle en la seccion Windows y es el ajuste de mayor impacto de toda esa lista.'
           en = 'Pointer acceleration off: it is a toggle in the Windows section and the highest-impact setting on that whole list.' }
        @{ es = 'Si el software de Attack Shark tiene su propia aceleracion, angle snapping o ''motion sync'', revisalo. Esas opciones viven en el mouse y Windows no las ve.'
           en = 'If the Attack Shark software has its own acceleration, angle snapping or ''motion sync'', check it. Those options live in the mouse and Windows does not see them.' }
        @{ es = 'Audio: latencia y posicionamiento'
           en = 'Audio: latency and positioning' }
        @{ es = 'Panel de sonido > tu dispositivo > Propiedades > Avanzado: pon 24 bits 48000 Hz. CS2 trabaja a 48 kHz; si Windows esta en 44.1 kHz hay resampleo constante.'
           en = 'Sound panel > your device > Properties > Advanced: set 24 bit 48000 Hz. CS2 works at 48 kHz; if Windows is at 44.1 kHz there is constant resampling.' }
        @{ es = 'En la misma pestana: desactiva ''Habilitar mejoras de audio'' y el sonido espacial de Windows. Ambos agregan procesamiento y latencia, y destruyen el posicionamiento del audio de CS2.'
           en = 'On the same tab: turn off ''Enable audio enhancements'' and Windows spatial sound. Both add processing and latency, and they ruin CS2''s audio positioning.' }
        @{ es = 'Permitir modo exclusivo: dejalo activado, permite que el juego tome el dispositivo directo.'
           en = 'Allow exclusive mode: leave it on, it lets the game take the device directly.' }
        @{ es = 'Tus dos salidas se comportan distinto: los SIMGOT EW300 por cable con el CX31993 tienen latencia minima; los G435 Lightspeed son inalambricos y agregan unos milisegundos. Para competitivo, cable.'
           en = 'Your two outputs behave differently: the wired SIMGOT EW300 with the CX31993 have minimal latency; the G435 Lightspeed are wireless and add a few milliseconds. For competitive, use the cable.' }
        @{ es = 'Dentro de CS2, el perfil de audio en ''Auriculares estereo'' es el correcto para IEMs. No uses los perfiles de sonido envolvente virtual.'
           en = 'Inside CS2, the ''Stereo headphones'' audio profile is the right one for IEMs. Do not use the virtual surround profiles.' }
        @{ es = 'Teclado'
           en = 'Keyboard' }
        @{ es = 'El R82HE es hall effect: revisa el punto de actuacion en su software. Mas corto es mas rapido pero mas pulsaciones accidentales. Para CS2 lo tipico es entre 1.0 y 1.5 mm.'
           en = 'The R82HE is hall effect: check the actuation point in its software. Shorter is faster but causes more accidental presses. For CS2 the usual range is 1.0 to 1.5 mm.' }
        @{ es = 'Si tiene Rapid Trigger, activalo: es la ventaja real de un teclado hall effect para counter-strafear.'
           en = 'If it has Rapid Trigger, turn it on: it is the real advantage of a hall effect keyboard for counter-strafing.' }
        @{ es = 'Las teclas pegajosas (Sticky Keys) de Windows: el popup de los 5 Shift en mitad de una ronda. Desactivalas si no lo hiciste en la instalacion.'
           en = 'Windows Sticky Keys: the 5x Shift popup in the middle of a round. Turn them off if you did not during setup.' }
        @{ es = 'Red'
           en = 'Network' }
        @{ es = 'Cable, siempre. Wi-Fi agrega jitter aunque el ping promedio se vea bien, y el jitter es lo que te mata en subtick.'
           en = 'Cable, always. Wi-Fi adds jitter even if the average ping looks fine, and jitter is what kills you with subtick.' }
        @{ es = 'rate 786432 es el maximo que acepta CS2.'
           en = 'rate 786432 is the maximum CS2 accepts.' }
        @{ es = 'Los toggles de Nagle y throttling de red de la seccion Windows apuntan a esto. No suben FPS, pueden mejorar la consistencia.'
           en = 'The Nagle and network throttling toggles in the Windows section are aimed at this. They do not raise FPS; they can improve consistency.' }
        @{ es = 'En CS2 el subtick quito casi todo el ajuste de red que existia en CS:GO. Si una guia te dice de tocar cl_interp o cl_cmdrate, esa guia es de CS:GO y no aplica.'
           en = 'In CS2, subtick removed almost all the network tuning that existed in CS:GO. If a guide tells you to touch cl_interp or cl_cmdrate, that guide is from CS:GO and does not apply.' }
        @{ es = '0. Preparacion'
           en = '0. Preparation' }
        @{ es = 'Configuracion actual anotada o fotografiada'
           en = 'Current configuration written down or photographed' }
        @{ es = 'Metodo de reset de CMOS ubicado'
           en = 'CMOS reset method located' }
        @{ es = 'BIOS actualizada (AGESA con fix de SoC)'
           en = 'BIOS updated (AGESA with the SoC fix)' }
        @{ es = 'BIOS actualizada (microcodigo 0x12B o posterior en 13/14 gen)'
           en = 'BIOS updated (microcode 0x12B or later on 13th/14th gen)' }
        @{ es = 'Load Optimized Defaults cargado'
           en = 'Load Optimized Defaults loaded' }
        @{ es = 'Chipset driver AMD desde amd.com'
           en = 'AMD chipset driver from amd.com' }
        @{ es = 'Chipset y Management Engine de Intel desde intel.com o la web de la placa'
           en = 'Intel chipset and Management Engine from intel.com or the board''s website' }
        @{ es = '1. Obligatorio FACEIT'
           en = '1. Required for FACEIT' }
        @{ es = '2. Memoria ({RAM})'
           en = '2. Memory ({RAM})' }
        @{ es = 'Perfil EXPO activo y estable'
           en = 'EXPO profile on and stable' }
        @{ es = 'Perfil XMP activo y estable'
           en = 'XMP profile on and stable' }
        @{ es = 'FCLK 2000 con UCLK 1:1'
           en = 'FCLK 2000 with UCLK 1:1' }
        @{ es = 'Memoria en Gear 1 (DDR4) o Gear 2 estable (DDR5)'
           en = 'Memory in Gear 1 (DDR4) or stable Gear 2 (DDR5)' }
        @{ es = 'TestMem5 anta777 Extreme sin errores'
           en = 'TestMem5 anta777 Extreme with no errors' }
        @{ es = 'y-cruncher VT3 1 hora sin errores'
           en = 'y-cruncher VT3 1 hour with no errors' }
        @{ es = 'OCCT Memory 1 hora sin errores'
           en = 'OCCT Memory 1 hour with no errors' }
        @{ es = 'Timings primarios ajustados'
           en = 'Primary timings tuned' }
        @{ es = 'tRFC / tREFI ajustados y validados en caliente'
           en = 'tRFC / tREFI tuned and validated warm' }
        @{ es = '3. CPU ({CPU})'
           en = '3. CPU ({CPU})' }
        @{ es = 'PBO = Advanced, limites Motherboard/Auto'
           en = 'PBO = Advanced, Motherboard/Auto limits' }
        @{ es = 'Curve Optimizer all-core negativo encontrado'
           en = 'Negative all-core Curve Optimizer found' }
        @{ es = 'Undervolt por offset encontrado (o Intel Default Settings aplicado)'
           en = 'Offset undervolt found (or Intel Default Settings applied)' }
        @{ es = 'OCCT CPU Linpack 20 min sin errores'
           en = 'OCCT CPU Linpack 20 min with no errors' }
        @{ es = 'OCCT CPU variable 30 min sin errores'
           en = 'OCCT CPU variable 30 min with no errors' }
        @{ es = 'CoreCycler pasado varias horas (valida el undervolt en idle)'
           en = 'CoreCycler passed for several hours (validates the undervolt at idle)' }
        @{ es = 'OCCT 3D Adaptive 30 min sin errores'
           en = 'OCCT 3D Adaptive 30 min with no errors' }
        @{ es = 'HWiNFO: contador WHEA en 0'
           en = 'HWiNFO: WHEA counter at 0' }
        @{ es = 'Sin cuelgues en idle durante una semana'
           en = 'No idle freezes for a week' }
        @{ es = '4. Verificado que NO se toco'
           en = '4. Checked that these were NOT touched' }
        @{ es = 'BCLK sigue en 100'
           en = 'BCLK still at 100' }
        @{ es = 'LLC en Auto'
           en = 'LLC on Auto' }
        @{ es = 'SMT sigue Enabled'
           en = 'SMT still Enabled' }
        @{ es = 'Hyper-Threading sigue Enabled'
           en = 'Hyper-Threading still Enabled' }
        @{ es = 'Ningun nucleo desactivado desde BIOS'
           en = 'No core disabled in the BIOS' }
        @{ es = '5. Mediciones'
           en = '5. Measurements' }
        @{ es = 'Linea base medida (3 corridas)'
           en = 'Baseline measured (3 runs)' }
        @{ es = 'Medicion despues de EXPO / XMP'
           en = 'Measurement after EXPO / XMP' }
        @{ es = 'Medicion despues de FCLK'
           en = 'Measurement after FCLK' }
        @{ es = 'Medicion despues del undervolt'
           en = 'Measurement after the undervolt' }
        @{ es = 'Medicion despues de timings'
           en = 'Measurement after timings' }
    )
}
