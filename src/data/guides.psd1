# Guias que muestra la interfaz. Bloques: h1, h2, p, li, ok, warn, bad, code.
# Solo datos: se carga con Import-PowerShellDataFile.
#
# Adaptacion al hardware:
#   When="amd,x3d"  el bloque solo se muestra si el equipo tiene TODAS esas etiquetas
#   When="!nvidia"  negacion
#   {CPU} {GPU} {HZ} {RAM} {CAP}  se reemplazan por lo detectado ({CAP} = Hz - 3)
# Etiquetas: amd intel x3d zen3 zen4 zen5 1ccd 2ccd hybrid smt nvidia radeon arc otra
#            ddr4 ddr5 expo jedec laptop desktop hz240
@{
    guiaGPU = @(
    @{T="h1"; X="GPU: {GPU}"}
    @{T="warn"; When="radeon"; X="Esta guia esta escrita para NVIDIA. En AMD el panel es Adrenalin: Radeon Anti-Lag en vez de Modo de baja latencia, Radeon Chill y Enhanced Sync apagados, y FreeSync en vez de G-Sync. El resto de la idea (no hagas OC para CS2) vale igual."}
    @{T="warn"; When="arc"; X="Esta guia esta escrita para NVIDIA. En Intel Arc usa Intel Graphics Software: Low Latency activado y VSync apagado. El resto de la idea vale igual."}
    @{T="bad"; X="Lo incomodo primero: el OC de GPU no te va a dar FPS en CS2."}
    @{T="p";  X="A 1080p en CS2 el cuello de botella casi siempre es la CPU. En el repo de referencia, la carpeta '16. gpu oc 1' dio 1014 FPS promedio contra ~1020 de las pruebas vecinas sin OC. Es ruido."}
    @{T="p";  X="Lo que si sirve de esta seccion es el panel de NVIDIA y el undervolt. Si solo juegas CS2, saltate la parte de overclock."}

    @{T="h2"; X="A. Software"}
    @{T="li"; When="nvidia"; X="MSI Afterburner: el estandar. Para RTX 50 necesitas una version con soporte Blackwell (RTX 50); si no detecta bien la tarjeta, busca la beta mas reciente en Guru3D."}
    @{T="li"; X="El software de la marca de tu tarjeta (ASUS GPU Tweak, MSI Center, Gigabyte Control Center...) es la alternativa si Afterburner falla."}
    @{T="warn"; X="No uses los dos a la vez: se pelean por el control del clock."}
    @{T="li"; X="Para medir: CapFrameX. Para estresar: 3DMark Steel Nomad o Port Royal. Furmark sirve para temperatura, no para validar estabilidad."}

    @{T="h2"; When="nvidia"; X="B. Panel de NVIDIA  (esto si importa para CS2)"}
    @{T="p";  When="nvidia"; X="Administrar configuracion 3D > Configuracion del programa > cs2.exe"}
    @{T="code"; When="nvidia"; X="Modo de baja latencia .............. Ultra
Administracion de energia .......... Prefiere rendimiento maximo
Sincronizacion vertical ............ Desactivada
Frecuencia de actualizacion ........ La mas alta disponible
Filtrado de texturas - Calidad ..... Alto rendimiento
Optimizacion de subprocesos ........ Activada
Escalado ........................... Sin escalado, realizado en GPU
Suavizado de contornos ............. Controlado por la aplicacion"}
    @{T="warn"; When="nvidia"; X="Si activas NVIDIA Reflex dentro de CS2, pon el modo de baja latencia en 'Activado' y no en 'Ultra': hacen lo mismo y se pisan."}
    @{T="h2"; X="B2. G-Sync: dos caminos validos"}
    @{T="li"; X="Sin cap: G-Sync off, VSync off, fps_max 0. Latencia minima bruta, pero con tearing y mas calor."}
    @{T="li"; X="Con cap: G-Sync on, VSync ON en el panel (NO en el juego), fps_max {CAP}. Latencia un pelo mayor pero mucho mas estable y sin tearing."}
    @{T="p";  X="Con {HZ}Hz y cientos de FPS sin cap, G-Sync no hace nada: estas muy por sobre su rango."}
    @{T="h2"; X="B3. Dentro de CS2"}
    @{T="li"; X="NVIDIA Reflex: Activado + Boost"}
    @{T="li"; X="Modo de pantalla: Pantalla completa (NO ventana sin bordes)"}
    @{T="li"; X="Procesamiento multinucleo: Activado"}

    @{T="h2"; X="C. Undervolt  (mas util que el overclock)"}
    @{T="p";  X="Baja temperatura y consumo, y suele SUBIR el clock sostenido porque la tarjeta deja de recortarse sola por limite de potencia."}
    @{T="li"; X="1. En Afterburner, Ctrl+F abre el editor de curva voltaje/frecuencia."}
    @{T="li"; X="2. Elige un voltaje objetivo. Para Blackwell parte en 925 mV."}
    @{T="li"; X="3. Arrastra ese punto hasta la frecuencia deseada (ej. 2800 MHz)."}
    @{T="li"; X="4. Con el punto seleccionado, Shift + clic en todos los de la derecha y arrastralos abajo para aplanar la curva."}
    @{T="li"; X="5. Enter para aplicar, guarda en un perfil, y prueba 30 min de carga real."}
    @{T="li"; X="6. Si hay artefactos o cuelgue del driver, baja 15 MHz y repite."}
    @{T="ok"; X="Objetivo realista: misma performance con 40-60W menos y 5-10 C menos."}

    @{T="h2"; X="D. Overclock  (opcional, inutil para CS2)"}
    @{T="li"; X="1. Power Limit al maximo del slider."}
    @{T="li"; X="2. Core Clock: +25 MHz, test 20 min, repetir hasta que falle. Luego baja 50 MHz del ultimo estable. En RTX 50 (Blackwell) suele dar +150 a +300."}
    @{T="li"; X="3. Memory Clock: +100 MHz por paso. La GDDR6X/GDDR7 tiene correccion de errores, asi que NO veras artefactos: veras PERDIDA de rendimiento al pasarte. Hay que medir FPS en cada paso, no solo mirar si crashea."}
    @{T="li"; X="4. Curva de ventiladores personalizada."}
    @{T="p";  X="Un cuelgue del driver (pantalla negra que vuelve) no rompe nada. Si no marcaste 'aplicar al inicio', al reiniciar se pierde el OC."}
)

    guiaBIOS = @(
    @{T="h1"; X="BIOS / UEFI: {CPU}"}
    @{T="warn"; X="Los nombres de los menus cambian segun la marca de la placa. Busca la opcion por su nombre; si no aparece, tu placa probablemente no la expone."}
    @{T="bad"; When="intel"; X="Esta guia esta escrita para Ryzen en AM5. En Intel: EXPO = XMP, SVM = VT-x, IOMMU = VT-d, fTPM = PTT. PBO, Curve Optimizer y FCLK no existen; el equivalente es undervolt por offset y la relacion Gear 1/Gear 2 de la memoria."}
    @{T="ok"; When="ddr5,expo"; X="Tu RAM corre a {RAM}. El repo de referencia usa 2x16GB DDR5 6000: si es tu configuracion, sus timings son un punto de partida razonable."}
    @{T="bad"; When="jedec"; X="Tu RAM corre a {RAM}, velocidad JEDEC: EXPO/XMP no esta activo. Es el primer cambio que tienes que hacer. En los benchmarks, EXPO mas ajuste de RAM fue de lo poco que subio el 1% low (cerca de +5%)."}

    @{T="h2"; X="0. Antes de tocar nada"}
    @{T="li"; X="Anota o fotografia la configuracion actual completa."}
    @{T="li"; X="Ubica el reset de CMOS (jumper CLR_CMOS o pila 30s con la fuente desconectada). Lo vas a necesitar: tunear memoria significa que en algun momento NO va a bootear. Es normal."}
    @{T="li"; X="Actualiza la BIOS a la ultima estable del sitio del fabricante de tu placa."}
    @{T="bad"; When="x3d,zen4"; X="Critico para X3D de serie 7000: las BIOS con AGESA previa a 1.0.0.7 tenian el bug de sobrevoltaje de SoC que quemo varios X3D en 2023. Verifica que tu version sea posterior y que el SoC quede bajo 1.30V."}
    @{T="li"; X="Carga Load Optimized Defaults y parte desde ahi."}
    @{T="li"; X="Instala el chipset driver desde amd.com, no el de la pagina de la placa."}

    @{T="h2"; X="1. Obligatorio FACEIT (no negociable)"}
    @{T="code"; X="Secure Boot ............. ENABLED  (requiere CSM off y disco GPT)
CSM / Legacy Boot ....... DISABLED
fTPM / AMD PSP fTPM ..... ENABLED
SVM Mode (AMD-V) ........ ENABLED
IOMMU ................... ENABLED
Above 4G Decoding ....... ENABLED
Re-Size BAR Support ..... ENABLED"}
    @{T="bad"; X="Muchas 'guias de optimizacion' te dicen apagar SVM, IOMMU y fTPM. Si lo haces pierdes el perfil recomendado de FACEIT. No lo hagas."}

    @{T="h2"; X="2. Memoria: donde esta la ganancia real"}
    @{T="ok"; When="expo"; X="EXPO/XMP ya esta aplicado ({RAM}). Ese paso ya lo tienes; confirma que sea estable con la bateria de la pestana Estabilidad."}
    @{T="li"; When="amd,ddr5"; X="FCLK: busca 'FCLK Frequency'. Para 6000 MT/s el 1:1 es MCLK 3000 / UCLK 3000 / FCLK 2000. Verifica que UCLK DIV1 Mode este en UCLK=MEMCLK."}
    @{T="warn"; X="NO persigas el FCLK 2100 del repo: eso es Zen 5 (9800X3D). En Zen 4 el punto dulce es 2000, a veces 2033. Mas arriba casi nunca es estable y la ganancia no compensa."}
    @{T="li"; When="amd,ddr5"; X="Timings primarios: con 2x16 a 6000 un objetivo razonable es tCL 30-32, tRCD 36-38, tRP 36-38, tRAS 30-34. Nunca bajes tRAS por debajo de tCL+tRCD. Baja de a 1 y valida cada cambio."}
    @{T="li"; X="tRFC y tREFI son los que mas rinden en Zen 4. tRFC bajalo de a 32. tREFI subelo (mas alto = mejor, pero mas sensible a temperatura: valida con la RAM caliente, no recien encendida)."}
    @{T="li"; X="VDD / VDDQ: no pases de 1.40V sin ventilacion directa sobre los modulos. El disipador RGB de JUHOR no disipa gran cosa."}
    @{T="h2"; X="Validacion de memoria, en este orden"}
    @{T="code"; X="1. TestMem5 config anta777 Extreme .... 1 ciclo completo, 0 errores
2. y-cruncher prueba VT3 .............. 1 hora
3. OCCT Memory ........................ 1 hora"}
    @{T="p";  X="El protocolo completo de OCCT (CPU Linpack, CPU variable, Memory, 3D Adaptive, Power) esta en la seccion 'Estabilidad'."}
    @{T="bad"; X="Un solo error = inestable. No existe 'casi estable'."}

    @{T="h2"; X="3. CPU: Curve Optimizer"}
    @{T="warn"; When="x3d,zen4"; X="Diferencias con el repo: tu X3D de Zen 4 NO soporta el +200 MHz de boost override (eso es Zen 5, en X3D de Zen 4 el boost esta bloqueado). 'Curve Shaper' es exclusivo de Zen 5. 'X3D Turbo Mode' es de placas para serie 9000. Las pruebas de 'que CCD usar' son para CPUs de dos CCD."}
    @{T="code"; X="Precision Boost Overdrive ... Advanced
PBO Limits .................. Motherboard o Auto
Curve Optimizer ............. All Core, signo Negative
Punto de partida ............ -10, luego -15, -20, -25..."}
    @{T="p";  When="x3d"; X="Rango tipico de un X3D: entre -20 y -30 all-core. En X3D el limite es termico, no de potencia, asi que subir PPT/TDC/EDC casi no hace nada."}
    @{T="bad"; X="Validacion de Curve Optimizer: usa CoreCycler con Prime95 SSE, varias horas. Un CO demasiado agresivo NO da pantallazo bajo carga pesada: da cuelgues en IDLE o al arrancar Windows. Por eso los stress tests normales no lo detectan."}
    @{T="p";  X="Si Windows se te cuelga en el escritorio sin hacer nada, tu CO es demasiado agresivo. Sube 3-5 puntos."}
    @{T="li"; X="SMT: dejalo ENABLED. Apagarlo a veces da un poco mas de promedio en CS2 pero empeora todo lo demas. Si quieres probarlo, mide con CapFrameX antes de decidir."}

    @{T="h2"; X="4. Lo que NO deberias tocar en tu placa"}
    @{T="bad"; X="BCLK: el repo lo sube a 102-104. En placas sin generador de reloj externo (la mayoria de B650/B650M y gama media), subir BCLK mueve TAMBIEN el reloj de PCIe y SATA. Riesgo real de corrupcion en los NVMe. Dejalo en 100."}
    @{T="warn"; When="x3d"; X="LLC: en un X3D dejalo en Auto. Forzar LLC agresiva sube el voltaje real y el X3D es sensible a voltaje."}
    @{T="warn"; X="'Sensors off': el repo gana algo apagando sensores porque el software de monitoreo los pollea. Es mas facil cerrar HWiNFO y Afterburner mientras juegas competitivo."}
    @{T="warn"; X="Desactivar nucleos desde BIOS: no. En los benchmarks apagar el core 0 si subio el 1% low (~7%), pero el acceso directo con afinidad de la pestana Windows da ese efecto solo para CS2 y es reversible."}

    @{T="h2"; X="5. Orden de trabajo"}
    @{T="code"; X="1. Defaults + BIOS actualizada + seccion 1  -> MIDE (linea base)
2. EXPO / XMP                               -> MIDE
3. FCLK 2000 / UCLK 1:1                     -> MIDE
4. Curve Optimizer                          -> MIDE
5. Timings de memoria                       -> MIDE"}
    @{T="bad"; X="Un cambio a la vez. Si cambias dos cosas y mejora, no sabes cual fue. Guarda cada configuracion estable en un perfil de BIOS antes de seguir."}
)

    guiaMedir = @(
    @{T="h1"; X="Como medir"}
    @{T="bad"; X="Sin esto, todo lo demas es fe. 'Se siente mas fluido' no es un dato."}
    @{T="p";  X="El repo entero es exactamente esto: medir, cambiar una cosa, medir de nuevo. Los 299 archivos .json son capturas de CapFrameX."}

    @{T="h2"; X="Herramienta"}
    @{T="li"; X="CapFrameX, gratis y open source. Es la misma que uso el autor del repo."}
    @{T="li"; X="Duracion de captura: 60 segundos. Deja activado el registro de sensores."}

    @{T="h2"; X="Escenario de prueba (identico cada vez)"}
    @{T="li"; X="Opcion A, recomendada: mapa de benchmark del Workshop de CS2. Busca 'CS2 FPS Benchmark'. Corre solo y el recorrido es siempre el mismo."}
    @{T="li"; X="Opcion B: una demo propia, reproducida siempre desde el mismo tick."}
    @{T="bad"; X="No sirve medir en partidas reales: la carga cambia segun lo que pase en la ronda."}
    @{T="li"; X="Misma resolucion y settings graficos siempre. 3 corridas minimo por configuracion (el autor del repo hizo 5)."}
    @{T="li"; X="Mismo tiempo desde el arranque en cada prueba. Cierra Discord y el navegador."}

    @{T="h2"; X="Que numeros mirar"}
    @{T="code"; X="FPS promedio ... util para comparar, no es lo que sientes
1% low ......... el frame mas lento de cada 100. ESTO es el stutter
0.2% low ....... los peores picos. Lo que te hace fallar un spray"}
    @{T="p";  X="En el repo, de instalacion limpia a configuracion final: promedio 821 -> 1139 (+39%), 1% low 316 -> 385 (+22%)."}
    @{T="warn"; X="Pero con el perfil Faceit Ready (Secure Boot, HVCI, Defender, IOMMU activos) su mejor resultado fue 1044 promedio y 375 en 1% low. Ese es tu numero de referencia realista, no el 1139."}
    @{T="ok"; X="Tu monitor esta a {HZ}Hz. Sobre ~400 FPS estables la ganancia en latencia por cada FPS extra es minima. El 1% low importa MUCHO mas que el promedio."}

    @{T="h2"; X="Tu linea base"}
    @{T="p";  X="Antes de tocar nada, corre 3 capturas y anota los numeros. Sin linea base no hay comparacion posible."}
    @{T="code"; X="Fecha:            ____________
Config:           ____________
FPS promedio:     ____________
1% low:           ____________
0.2% low:         ____________"}
)

# ===========================================================================
# Datos: checklist BIOS
# ===========================================================================
    guiaEstabilidad = @(
    @{T="h1"; X="Estabilidad: como validar cada cambio"}
    @{T="bad"; X="Regla de oro: un solo error = inestable. No existe 'casi estable'. Una memoria con un error cada 3 horas te va a tirar CS2 al escritorio en mitad de una ronda y vas a culpar al juego."}
    @{T="p";  X="Cada tipo de cambio falla de forma distinta, asi que necesita una prueba distinta. Esta es la bateria completa, de la mas rapida a la mas lenta."}

    @{T="h2"; X="OCCT: la herramienta principal"}
    @{T="p";  X="Es el estandar de facto para validar estabilidad y lo que mas se usa hoy. Gratis para uso personal. Lo bueno es que detecta errores y los reporta en vez de solo colgarse, y grafica voltajes, temperaturas y consumo mientras corre."}
    @{T="h2"; X="Protocolo con OCCT, en orden"}
    @{T="code"; X="1. CPU - modo Linpack (AVX2)        20 min   calor y estabilidad bajo carga maxima
2. CPU - modo OCCT variable         30 min   cambios de carga, caza fallos de boost
3. Memoria (Memory)                  1 hora   valida EXPO, FCLK y timings
4. 3D Adaptive                      30 min   GPU + CPU juntos, caso mas parecido a jugar
5. Power (CPU+GPU)                  10 min   verifica que la fuente aguante los picos"}
    @{T="warn"; X="Linpack calienta mucho mas que cualquier juego. Si un X3D llega a 89 C ahi, no es motivo de panico: ese es su limite de diseno y se va a autorregular. Lo que importa es que NO haya errores."}
    @{T="li"; X="Deja la ventana de monitoreo visible. Si ves el voltaje de SoC pasarse de 1.30V, apaga y revisa la BIOS antes de seguir."}
    @{T="li"; X="OCCT trae una prueba de estabilidad general que mezcla todo. Sirve como chequeo final, no como reemplazo de las anteriores."}

    @{T="h2"; X="Donde OCCT no alcanza"}
    @{T="bad"; X="Curve Optimizer: un CO demasiado agresivo NO falla bajo carga pesada. Falla en IDLE, cuando uno o dos nucleos boostean solos a maxima frecuencia con poco voltaje. OCCT con todos los nucleos al 100% nunca llega a ese estado."}
    @{T="li"; X="Para eso se usa CoreCycler: carga un nucleo a la vez, en ciclos, que es exactamente el escenario donde el CO negativo revienta. Varias horas, idealmente toda una noche."}
    @{T="li"; X="Sintoma tipico de CO mal calibrado: Windows se cuelga o reinicia solo estando en el escritorio sin hacer nada, o no arranca una de cada diez veces. Si te pasa, sube 3-5 puntos el CO."}

    @{T="h2"; X="Memoria: OCCT es necesario pero no suficiente"}
    @{T="p";  X="OCCT Memory es rapido y detecta lo grueso. Para timings ajustados hace falta mas presion:"}
    @{T="code"; X="TestMem5 + config anta777 Extreme1 .... 1 ciclo completo, el test mas duro
y-cruncher prueba VT3 ................. 1 hora, muy sensible a FCLK inestable
OCCT Memory ........................... 1 hora, buen chequeo final
Karhu RAM Test ........................ de pago, 6000% de cobertura si quieres estar seguro"}
    @{T="warn"; X="Valida con la RAM CALIENTE, no recien encendida. Un tREFI alto pasa el test a 30 C y falla a 45 C despues de dos horas de juego. Corre el test despues de que el equipo lleve rato trabajando."}

    @{T="h2"; X="Orden completo despues de cada cambio de BIOS"}
    @{T="code"; X="Cambio chico (un timing, un paso de CO):
    OCCT CPU variable 15 min  +  OCCT Memory 30 min

Cambio grande (EXPO, FCLK, CO nuevo):
    TestMem5 anta777 1 ciclo
    y-cruncher VT3 1 hora
    CoreCycler toda la noche (solo si tocaste CO)
    OCCT 3D Adaptive 30 min

Antes de dar algo por bueno:
    una semana de uso normal sin cuelgues en idle"}

    @{T="h2"; X="Monitoreo mientras pruebas"}
    @{T="li"; X="HWiNFO64 en modo sensores: mira CPU Core Voltage (SVI3 TFN), SoC Voltage, CPU Tdie, y sobre todo 'WHEA Errors'. Si WHEA sube de 0, tienes inestabilidad aunque nada se haya colgado."}
    @{T="li"; X="Visor de eventos de Windows: errores WHEA-Logger ID 18 o 19 son corrupcion de hardware. Cero tolerancia."}
    @{T="warn"; X="Cierra HWiNFO y Afterburner cuando midas FPS. El polling de sensores por si mismo cuesta rendimiento, es justo lo que el repo midio en sus carpetas 'sensors off'."}
)

    guiaFuentes = @(
    @{T="h1"; X="Fuentes, creditos y por que se usa cada cosa"}
    @{T="p";  X="Nada de lo que hay en esta herramienta es invento propio. Esto es de donde sale cada parte y por que esta aqui."}

    @{T="h2"; X="Los datos de rendimiento"}
    @{T="code"; X="github.com/cs2kitchen/CS2-Optimisation-Guide-For-CS2"}
    @{T="p";  X="Es la fuente de todos los numeros que aparecen en estas guias. Son 299 capturas de CapFrameX repartidas en 70 carpetas, una por configuracion probada."}
    @{T="warn"; X="Importante: NO es un tutorial. Es el registro de benchmarking de una sola persona en SU equipo (Ryzen 7 9800X3D, Gigabyte X870 AORUS ELITE, RTX 5070 Ti, 2x16GB). El readme.txt tiene dos lineas. Sus valores de BIOS son referencia de que probar, no una receta para copiar."}
    @{T="p";  X="Los promedios y 1% lows que se citan aqui se calcularon procesando esos .json: FPS promedio como cantidad de frames sobre tiempo total, y los lows como percentiles de los tiempos entre frames."}

    @{T="h2"; X="Herramientas de terceros que se mencionan"}
    @{T="li"; X="CapFrameX - captura de frametimes. Gratis, open source. Es la misma que uso el autor del repo, por eso los numeros son comparables."}
    @{T="li"; X="OCCT - validacion de estabilidad de CPU, memoria, GPU y fuente. Gratis para uso personal. Es el estandar actual y detecta errores en vez de solo colgarse."}
    @{T="li"; X="TestMem5 con configs de anta777 - el test de memoria mas exigente que hay. Encuentra errores que OCCT deja pasar."}
    @{T="li"; X="y-cruncher prueba VT3 - muy sensible a Infinity Fabric inestable, cosa que otros tests no detectan."}
    @{T="li"; X="CoreCycler - carga un nucleo a la vez. Es la unica forma practica de validar Curve Optimizer, porque un CO agresivo falla en idle y no bajo carga."}
    @{T="li"; X="HWiNFO64 - monitoreo de sensores, en particular el contador de errores WHEA."}
    @{T="li"; X="MSI Afterburner / ASUS GPU Tweak III - undervolt y overclock de GPU. No hay forma de hacer eso desde un script de Windows."}
    @{T="li"; X="WinUtil de Chris Titus Tech - debloat y tweaks de Windows. Open source, muy conocido. Esta herramienta NO lo reimplementa ni lo ejecuta: solo te copia el comando oficial para que lo corras tu."}
    @{T="li"; X="schneegans.de/windows/unattend-generator - generador de autounattend.xml para instalaciones desatendidas de Windows. Es lo que genero el archivo que trae el repo."}
    @{T="li"; X="Ventoy - pendrive multi-ISO. Su plugin Auto Install es lo que permite usar un autounattend.xml con ISOs guardadas en carpetas."}

    @{T="h2"; X="De donde salen los tweaks de la seccion Windows"}
    @{T="p";  X="Son ajustes documentados de Windows, no hacks. Cada uno escribe en una clave de registro o servicio conocido y todos se pueden revertir desde la misma herramienta."}
    @{T="li"; X="MMCSS (SystemResponsiveness y tarea Games): parametros del Multimedia Class Scheduler Service, documentados por Microsoft."}
    @{T="li"; X="Power Throttling, suspension selectiva USB, planes de energia: todo via powercfg y claves de Power, APIs publicas."}
    @{T="li"; X="GameDVR, Game Mode, aceleracion del puntero, efectos visuales: opciones que existen en la propia interfaz de Windows, aqui solo agrupadas."}
    @{T="li"; X="Nagle, throttling de red, NTFS last access y 8.3: parametros clasicos de TCP/IP y del sistema de archivos."}
    @{T="warn"; X="Win32PrioritySeparation = 0x26 es el unico discutido de la lista. Hay gente que reporta mas stutter con el. Por eso esta marcado como 'mide' y no entra en los recomendados."}

    @{T="h2"; X="Lo que esta herramienta NO hace, a proposito"}
    @{T="bad"; X="Ningun tweak de la seccion Windows apaga HVCI, Secure Boot, fTPM, SVM/IOMMU ni Windows Update. El cliente de FACEIT Anti-cheat lista esas features como recomendadas y no tienen termino medio."}
    @{T="warn"; X="Windows Defender es la excepcion y tiene seccion propia, porque si admite grados: exclusiones, nube al minimo, apagado solo durante la partida, o apagado total. Nada de eso se aplica solo, cada escalon es un boton y la seccion explica el riesgo de cada uno. Defender igual forma parte de lo que mira FACEIT."}
    @{T="p";  X="En el repo, la configuracion sin esas protecciones ('ultimate_nodefender') llego a 1139 FPS promedio contra 1044 de la configuracion 'Faceit Ready'. Unos 95 FPS, alrededor de 8%. Sobre un monitor de {HZ}Hz no vale el riesgo."}
    @{T="bad"; X="Tampoco toca el reloj de la plataforma (bcdedit useplatformclock / useplatformtick). Es un tweak muy difundido en guias de gaming que en Windows 10/11 modernos suele EMPEORAR el rendimiento y romper temporizadores. Si alguna guia te dice que lo pongas, desconfia."}
    @{T="bad"; X="No modifica la BIOS. Ningun programa de Windows puede hacerlo: eso vive en el firmware de la placa y se toca entrando al setup. Por eso esa seccion es una guia con checklist y no botones."}

    @{T="h2"; X="Limitaciones honestas"}
    @{T="li"; X="La deteccion de estado lee registro, servicios y powercfg. Si otra herramienta cambio algo por otra via, puede reportar 'OTRO VALOR' sin saber quien lo puso."}
    @{T="li"; X="HAGS se lee del registro, pero no tiene efecto hasta reiniciar. El valor puede decir activado y tu sesion actual seguir sin el."}
    @{T="li"; X="Algunas lecturas de powercfg y fsutil dependen del idioma de Windows. Si ves 'NO DISPONIBLE' en suspension USB o NTFS, es eso y no un problema de tu equipo."}
    @{T="li"; X="Los numeros del repo son de otro equipo. Tu {CPU} va a dar resultados distintos. Usalos como direccion, nunca como meta."}
)

    pieFuente = @(
    @{T="h2"; X="Fuente de esta seccion"}
    @{T="p";  X="Los datos de rendimiento citados aqui salen de github.com/cs2kitchen/CS2-Optimisation-Guide-For-CS2 (299 capturas de CapFrameX en un 9800X3D + X870 + RTX 5070 Ti). No es un tutorial sino un log de benchmarks, y su hardware no es el tuyo. Ver la seccion 'Fuentes' para el detalle completo de que se usa y por que."}
)

    guiaNo = @(
    @{T="h1"; X="Lo que NO deberias hacer en TU equipo"}
    @{T="p";  X="El repo probo 70 configuraciones. Varias dieron ganancia en SU maquina y en la tuya no sirven, no existen o son derechamente peligrosas. Esta es la lista con el motivo concreto de cada una, para que no pierdas tiempo ni arriesgues hardware."}

    @{T="h2"; When="!zen5"; X="1. No existen en tu CPU (son exclusivas de Zen 5)"}
    @{T="p";  When="!zen5"; X="El repo corre en un 9800X3D (Zen 5). Tu {CPU} no es Zen 5: estas opciones o no aparecen en tu BIOS o no hacen nada:"}
    @{T="code"; When="!zen5"; X="Curve Shaper ................. solo Zen 5 (serie 9000)
PBO +200 MHz boost override .. en X3D de Zen 4 el boost esta BLOQUEADO
X3D Turbo Mode ............... funcion de placas para serie 9000
Scalar 10x ................... existe, pero en X3D casi no hace nada
                               (el limite es termico, no de potencia)"}
    @{T="warn"; When="!zen5"; X="Si tu BIOS igual te muestra alguna de estas, aplicarla no va a dar error pero tampoco resultado. Carpetas del repo afectadas: 007 (curve shaper), 006 (scalar), 012 (+200 Mhz), 23, 24, 39 (X3D mode)."}

    @{T="h2"; X="2. No aplican por la forma de tu CPU"}
    @{T="p";  When="1ccd"; X="Tu {CPU} tiene UN solo CCD. Todo lo que el repo prueba sobre 'que CCD priorizar' asume un CPU de dos chiplets tipo 9950X3D."}
    @{T="ok"; When="2ccd,x3d"; X="Tu {CPU} tiene dos CCD y solo uno lleva el 3D V-Cache. El acceso directo 'CS2 sin Core 0' ya lanza el juego solo en el CCD con V-Cache; no necesitas tocar 'CPPC Prefer Cache' en la BIOS para CS2."}
    @{T="li"; X="Desactivar Core 0 desde BIOS: en los benchmarks subio el 1% low ~7%, pero le quitas ese nucleo a todo el sistema. Si quieres el efecto usa el acceso directo con afinidad de la seccion Windows, que es reversible y no te deja sin nucleo para el resto del sistema."}
    @{T="li"; X="Apagar SMT: en el repo la carpeta 40 (PL SMT ON) dio 1053 de promedio, en el mismo rango que varias con SMT apagado. No hay evidencia clara de ganancia, y pierdes 8 hilos para todo lo demas que haces en el PC."}

    @{T="h2"; X="3. Peligroso en TU placa"}
    @{T="bad"; X="BCLK sobre 100. El repo lo sube a 102, 103 y 104 (carpetas 009, 026, 027, 033, 034, 035). Las placas de gama alta como la X870 AORUS del repo traen generador de reloj EXTERNO, que mueve solo el reloj del CPU. Una placa de gama media normalmente NO lo trae: subir BCLK ahi arrastra tambien el reloj de PCIe y SATA, y eso puede corromper datos en tus NVMe. Ganancia esperable: 1-2%. No vale."}
    @{T="warn"; When="x3d"; X="LLC agresiva (carpeta 046, LLC Extreme). En un X3D sube el voltaje real bajo carga, y el 3D V-Cache es sensible al voltaje: es el componente que literalmente se quemaba con el bug de SoC del 2023. Dejalo en Auto."}
    @{T="warn"; When="zen4"; X="FCLK 2100 o 2133 (carpetas 013, 021, 037, 042). Zen 5 lo soporta bien. En Zen 4 el punto dulce es 2000, a veces 2033. Sobre eso casi nunca postea estable y cuando lo hace la ganancia es menor que el riesgo de corrupcion silenciosa de memoria."}

    @{T="h2"; X="4. Rompen tu perfil FACEIT"}
    @{T="bad"; X="Desactivar fTPM (carpeta 014), Secure Boot, SVM o IOMMU. Tu propia captura del cliente de FACEIT lista Secure Boot, IOMMU, TPM 2.0, TPM Attestation, HVCI y Windows Security Updates como features recomendadas. Apagar cualquiera de ellas te saca de ese perfil."}
    @{T="p";  X="Defender es el caso intermedio y por eso tiene seccion propia: se puede manejar por escalones sin apagarlo del todo. Las otras cinco no tienen termino medio."}

    @{T="h2"; X="5. Mitos que circulan y no estan ni en el repo"}
    @{T="bad"; X="bcdedit /set useplatformclock true (y useplatformtick). Es el tweak mas repetido en guias de gaming de YouTube. En Windows 10 y 11 modernos tipicamente EMPEORA el rendimiento y los tiempos de frame, porque fuerza a usar el HPET en vez del temporizador invariante del TSC. Si una guia te lo recomienda, desconfia de toda esa guia."}
    @{T="bad"; X="'Debloat' descargados de sitios random, .reg de foros, 'optimizadores' de un clic. Ejecutan cientos de cambios sin explicarte ninguno, suelen apagar servicios que un anticheat necesita, y no se pueden revertir. Si vas a usar uno, que sea open source y conocido, como WinUtil de Chris Titus."}
    @{T="warn"; X="MSI mode / afinidad de interrupciones por dispositivo. Tiene fundamento tecnico real, pero mal configurado deja el sistema sin arrancar y recuperarlo requiere consola de recuperacion. No esta en esta herramienta a proposito."}
    @{T="warn"; X="Desactivar la paginacion teniendo 32GB. Algunos juegos y anticheats requieren archivo de paginacion y fallan sin el. CS2 no gana nada."}

    @{T="h2"; X="6. Cosas que dan casi nada (no pierdas tiempo)"}
    @{T="code"; X="Efectos visuales en rendimiento .......... ~0 FPS en CS2
Telemetria / DiagTrack ................... ~0 FPS
Game Mode encendido vs apagado ........... 821 vs 831 en el repo = ruido
Modo de pantalla (fullscreen/ventana) .... 833 vs 831 en el repo = ruido
Overclock de GPU ......................... 1014 vs ~1020 en el repo = ruido
Chris Titus Utility (solo debloat) ....... 827 vs 821 = ruido"}
    @{T="p";  X="Todos estos estan medidos en el propio repo y la diferencia esta dentro del margen de error. No significa que esten mal, significa que no son donde esta la ganancia. La ganancia real del repo (de 821 a 1044 en perfil Faceit) vino casi toda de BIOS: EXPO, FCLK, timings de memoria y Curve Optimizer."}

    @{T="h2"; X="Resumen honesto"}
    @{T="ok"; X="Tu orden de prioridad deberia ser: 1) timings de memoria y FCLK, 2) Curve Optimizer, 3) los tweaks de alto impacto de la seccion Windows (mouse, USB, MMCSS), 4) ajustes del panel de NVIDIA. Todo lo demas es decoracion."}
)

    guiaDefenderTexto = @(
    @{T="h1"; X="Defender mientras juegas"}
    @{T="bad"; X="Esto va contra el perfil Faceit Ready que guia el resto de la herramienta. Tu captura del anti-cheat lista las actualizaciones de seguridad de Windows entre las features recomendadas, y Defender es parte de ese paquete. Lo que hagas aqui es bajo tu propio riesgo."}
    @{T="p";  X="Dicho eso, el escaneo en tiempo real si puede generar micro-stutters cuando toca archivos del juego o de Steam mientras cargas un mapa. El punto es que casi todo ese problema se arregla sin apagar nada."}

    @{T="h2"; X="La escalera, de abajo hacia arriba"}
    @{T="ok"; X="Escalon 1 - Exclusiones. Le dices a Defender que no escanee la carpeta de CS2 ni los procesos cs2.exe y steam.exe. Te saca practicamente todo el stutter atribuible a Defender y sigues protegido en el resto del sistema. Riesgo: ninguno relevante. Empieza por aqui."}
    @{T="warn"; X="Escalon 2 - Nube y envio de muestras al minimo. Defender deja de consultar al servicio en la nube y de subir archivos. Quita latencia de red durante el escaneo. Riesgo: deteccion algo mas lenta de amenazas nuevas."}
    @{T="warn"; X="Escalon 3 - Apagar solo durante la partida. Crea un acceso directo que apaga la proteccion en tiempo real, lanza CS2 con la afinidad configurada, y la vuelve a encender cuando cierras el juego. Riesgo: estas sin antivirus mientras juegas. Si la ventana del script se cierra sola o se cuelga, Defender puede quedar apagado."}
    @{T="bad"; X="Escalon 4 - Apagarlo del todo. Queda apagado hasta que lo enciendas a mano o Windows lo reactive solo. Es el escalon que no recomiendo para una maquina que usas tambien para trabajar y navegar."}

    @{T="h2"; X="Tamper Protection: leelo antes de reclamar"}
    @{T="bad"; X="Si la Proteccion contra manipulaciones esta activa (viene asi de fabrica), TODOS los intentos de apagar Defender por script FALLAN EN SILENCIO. El comando devuelve exito y Defender sigue encendido. No es un bug de esta herramienta, es un diseno de Microsoft para que el malware no pueda apagarse el antivirus."}
    @{T="p";  X="Para desactivarla hay que hacerlo a mano, a proposito: Seguridad de Windows > Proteccion antivirus y contra amenazas > Administrar la configuracion > Proteccion contra manipulaciones. Esta herramienta no lo hace por ti y no deberia: si algo puede apagar esa proteccion automaticamente, deja de servir para lo que existe."}
    @{T="p";  X="El panel de estado de arriba te dice en que esta. Si dice ACTIVA, los escalones 3 y 4 no van a tener efecto."}

    @{T="h2"; X="Que esperar en FPS"}
    @{T="p";  X="En el repo, la configuracion 34 (bclk 102 ultimate nodefender) dio 1139 de promedio contra 1044 de la 38 (Faceit Ready). Son ~95 FPS, un 8%. Pero entre esas dos carpetas cambian TAMBIEN ajustes de BIOS, asi que atribuirle los 95 FPS completos a Defender seria mentir."}
    @{T="warn"; X="Lo honesto: con exclusiones bien puestas, la diferencia de apagar Defender del todo suele quedar dentro del margen de error en el FPS promedio. Donde si se puede notar es en 1% lows durante la carga del mapa. Midelo tu con CapFrameX antes de decidir que vale la pena."}

    @{T="h2"; X="Si algo sale mal"}
    @{T="li"; X="Reactivar: el boton 'Reactivar proteccion' de abajo, o Seguridad de Windows directamente."}
    @{T="li"; X="Windows suele reactivar Defender solo despues de un rato o al reiniciar si detecta que no hay otro antivirus. Eso es esperado, no es un fallo."}
    @{T="li"; X="Si FACEIT te empieza a reclamar al entrar a una partida, revierte todo y reinicia antes de abrir el cliente."}
)

    guiaMonitor = @(
    @{T="h2"; X="E. Tu monitor: verifica que realmente este a su maximo"}
    @{T="p";  X="Es mas comun de lo que crees tener el monitor corriendo a 60Hz o 144Hz sin darte cuenta, sobre todo despues de reinstalar Windows o cambiar de cable."}
    @{T="code"; X="Configuracion > Sistema > Pantalla > Configuracion avanzada de pantalla
  -> Frecuencia de actualizacion elegida: la mas alta de la lista (Windows hoy reporta {HZ} Hz)
Panel de la GPU (NVIDIA: Cambiar resolucion)
  -> verifica tambien ahi, a veces difieren"}
    @{T="li"; X="La pestana 'Estado del PC' te muestra la frecuencia que Windows reporta para cada salida activa. Si dice 60 Hz, ya encontraste tu problema y no era la BIOS."}
    @{T="li"; X="Cable: para 1080p sobre 240Hz necesitas DisplayPort. HDMI 2.0 no da el ancho de banda. Usa el cable que vino con el monitor."}
    @{T="li"; X="Un segundo monitor a otra frecuencia puede forzar a la GPU a mantener clocks altos de memoria en idle. Es normal, no es un problema."}
    @{T="warn"; X="Overdrive del monitor: subirlo al maximo suele meter overshoot (halos invertidos). Prueba el nivel medio antes que el extremo."}
)

    guiaLaunch = @(
    @{T="h1"; X="Opciones de lanzamiento de CS2"}
    @{T="bad"; X="Aviso de fuente: esta lista se escribio SIN verificacion web, con conocimiento hasta mayo de 2026. Las opciones de lanzamiento cambian parche a parche. Cada entrada va marcada con su nivel de confianza. Antes de pegarte una lista larga a ciegas, verifica contra la pagina oficial de soporte de Steam para CS2."}

    @{T="h2"; X="Donde se ponen"}
    @{T="code"; X="Biblioteca de Steam > clic derecho en Counter-Strike 2 > Propiedades
  > General > Opciones de lanzamiento"}
    @{T="li"; X="Van todas en una sola linea separadas por espacio."}
    @{T="li"; X="Las que empiezan con guion (-) son parametros del motor."}
    @{T="li"; X="Las que empiezan con mas (+) son comandos de consola que se ejecutan al arrancar. Cualquier convar del juego sirve con +."}
    @{T="warn"; X="Menos es mas. Cada opcion que no entiendes es una variable extra cuando algo falla. La mayoria de los jugadores profesionales usan 3 o 4, no 15."}

    @{T="h2"; X="Un set tipico de opciones, analizado (las tuyas reales estan en la pestana CS2)"}
    @{T="code"; X="+fps_max 0 -nojoy -high -refresh {HZ} -mainthreadpriority 2"}
    @{T="ok"; X="+fps_max 0 : correcta. Quita el limite de FPS. Alternativa valida es capear en {CAP} si usas G-Sync/FreeSync."}
    @{T="ok"; X="-refresh {HZ} : correcta y util si el numero es la frecuencia real de tu monitor. Windows hoy reporta {HZ} Hz; si tu monitor da mas, subelo primero en Windows."}
    @{T="p";  X="-nojoy : inofensiva. Desactiva el soporte de joystick. El ahorro de memoria era relevante en CS:GO; en CS2 el beneficio es practicamente nulo. No molesta, pero no esperes nada."}
    @{T="warn"; X="-high : REDUNDANTE contigo. Tu .reg de IFEO ya pone cs2.exe en prioridad High al crear el proceso, que es mas confiable que hacerlo desde el juego ya arrancado. Deja uno de los dos, no ambos. Yo dejaria el IFEO (esta como toggle en la seccion Windows) y sacaria -high."}
    @{T="bad"; X="-mainthreadpriority 2 : NO me consta que sea una opcion real de CS2. Puede existir y yo no tenerla, o el motor puede estar ignorandola en silencio, que es lo que Source hace con parametros desconocidos. Verificala antes de confiar en ella."}

    @{T="h2"; X="Como verificar si una opcion hace algo"}
    @{T="li"; X="Prioridad del proceso: Administrador de tareas > pestana Detalles > clic derecho en cs2.exe > Establecer prioridad. Te muestra la actual marcada."}
    @{T="li"; X="Prioridad por hilo: Process Explorer de Sysinternals > doble clic en cs2.exe > pestana Threads > columna de prioridad. Si -mainthreadpriority hace algo, el hilo principal tendria un valor distinto a los demas. Si salen todos iguales, no hace nada."}
    @{T="li"; X="Salida de consola: agrega -condebug y revisa game\\csgo\\console.log despues de cerrar. Ahi queda lo que el motor reporto al arrancar."}
    @{T="li"; X="Y lo mas importante: 3 capturas de CapFrameX con la opcion y 3 sin ella. Si la diferencia esta dentro del ruido, la opcion no sirve por mas que un video de YouTube diga lo contrario."}

    @{T="h2"; X="Confianza alta: funcionan en CS2"}
    @{T="code"; X="-high ................ sube la prioridad del proceso
-fullscreen .......... fuerza pantalla completa
-windowed / -sw ...... modo ventana
-w <ancho> -h <alto> . resolucion forzada
-refresh <hz> ........ frecuencia de actualizacion
-console ............. abre la consola al iniciar
-condebug ............ vuelca la consola a csgo\\console.log
-language <idioma> ... fuerza el idioma del cliente
-nojoy ............... desactiva soporte de joystick
-insecure ............ sin VAC, SOLO para practicar offline
+<cualquier convar> .. ejecuta ese comando al arrancar"}
    @{T="warn"; X="-insecure te deja sin VAC. No entres a matchmaking con eso puesto. Si lo usas para practicar, sacalo despues."}

    @{T="h2"; X="Confianza media: existen pero no las recomiendo"}
    @{T="code"; X="-threads <n> ......... el motor reparte hilos solo y mejor.
                       Forzarlo suele EMPEORAR los 1% lows.
-tickrate <n> ........ solo afecta servidores locales de practica.
                       El matchmaking de CS2 usa subtick, no lo cambia.
-allow_third_party_software
                       permite software que CS2 bloquearia.
                       Solo si tienes un overlay concreto que no carga.
-noreflex ............ desactiva NVIDIA Reflex. Justo lo contrario
                       de lo que quieres con una NVIDIA."}

    @{T="h2"; X="Herencia de CS:GO: ya no hacen nada en CS2"}
    @{T="p";  X="CS2 es Source 2, motor distinto. Estas aparecen en casi toda guia copiada y son ruido:"}
    @{T="code"; X="-novid ............... CS2 no tiene video de intro
-d3d9ex / -nod3d9ex .. Source 2 no usa D3D9
-heapsize <n> ........ ignorada desde hace anios
-freq ................ reemplazada por -refresh
-softparticlesdefaultoff
-limitvsconst
-forcenovsync
-processheap"}

    @{T="h2"; X="Mitos directos"}
    @{T="bad"; X="-USEALLAVAILABLECORES : es un parametro de Unreal Engine. CS2 no es Unreal. No hace absolutamente nada y verlo en una guia es senal de que esa guia se copio sin entender."}
    @{T="bad"; X="-maxMem / -malloc / cualquier cosa que prometa 'reservar RAM': no existen en Source 2."}
    @{T="bad"; X="Listas de 15 opciones que circulan en TikTok y Discord. Si una opcion no la puedes explicar y medir, sacala."}

    @{T="h2"; X="Mi recomendacion para tu equipo"}
    @{T="code"; X="+fps_max 0 -refresh 300 -nojoy"}
    @{T="p";  X="Y la prioridad High la dejas via IFEO con el toggle de la seccion Windows, que es reversible y detectable. Si quieres cargar un autoexec, agregas +exec autoexec."}
    @{T="ok"; X="Despues mide. Si -mainthreadpriority resulta hacer algo verificable con Process Explorer, la vuelves a poner con datos en la mano."}

    @{T="h2"; X="Fuentes para verificar"}
    @{T="li"; X="Pagina oficial de soporte de Steam para Counter-Strike 2: es la unica autoritativa, aunque incompleta."}
    @{T="li"; X="La consola del propio juego para convars: cvarlist, help <comando>, findflags. Para convars esto le gana a cualquier wiki."}
    @{T="li"; X="Wikis comunitarias: las mas completas para launch options, pero mantenidas por terceros y arrastran opciones muertas de CS:GO. Contrasta siempre."}
)

    guiaConfig = @(
    @{T="h1"; X="Tu configuracion de CS2: donde vive y como sacarla"}
    @{T="warn"; X="CS2 ya no guarda tu configuracion en game\\csgo\\cfg\\config.cfg como hacia CS:GO. Si estuviste buscando ahi, por eso no encontrabas nada."}

    @{T="h2"; X="Donde esta de verdad"}
    @{T="code"; X="C:\\Program Files (x86)\\Steam\\userdata\\<tu_ID>\\730\\local\\cfg\\"}
    @{T="p";  X="El panel de la izquierda te muestra la ruta exacta de tu equipo, con los archivos y sus fechas."}
    @{T="code"; X="cs2_user_convars_0_slot0.vcfg .. TODOS los comandos que cambiaste
                                  del valor por defecto. Esto es lo que buscas.
cs2_user_keys_0_slot0.vcfg ..... todos tus binds
cs2_video.txt .................. settings graficos"}
    @{T="ok"; X="Ese primer archivo es literalmente el diff contra los valores de fabrica. Todo lo que alguna vez escribiste en consola y quedo guardado, esta ahi. Abrelo con cualquier editor de texto."}
    @{T="warn"; X="Esa carpeta la sincroniza Steam Cloud. Si editas los archivos con Steam abierto, te los puede pisar. Cierra Steam antes de modificar."}

    @{T="h2"; X="Otras formas de sacarlos, desde la consola"}
    @{T="code"; X="host_writeconfig miconfig
   -> escribe game\\csgo\\cfg\\miconfig.cfg, legible y portable

cvarlist
   -> lista TODOS los convars con su valor actual
   -> combinalo con -condebug y revisa csgo\\console.log

help <comando>
   -> que hace un convar puntual y su rango valido

findflags <flag>
   -> busca convars por tipo"}

    @{T="h2"; X="autoexec.cfg en CS2"}
    @{T="li"; X="Va en: <carpeta del juego>\\game\\csgo\\cfg\\autoexec.cfg"}
    @{T="bad"; X="En CS2 NO se ejecuta solo de forma confiable. Necesitas agregar +exec autoexec a las opciones de lanzamiento."}
    @{T="li"; X="Termina el archivo con host_writeconfig si quieres que los valores queden persistidos."}
    @{T="li"; X="Si un comando del autoexec no existe o cambio de nombre tras un parche, el juego ignora esa linea en silencio. Revisa con -condebug si algo no te esta aplicando."}

    @{T="h2"; X="Respaldo"}
    @{T="p";  X="El boton 'Exportar config al escritorio' copia las carpetas cfg de todas tus cuentas, los .cfg de la carpeta del juego, y un launch_options.txt con las opciones detectadas. Hazlo ANTES de reinstalar Windows: es lo unico de tu setup que no se recupera solo."}
)

    guiaSteam = @(
    @{T="h1"; X="Ajustes de Steam y del juego"}

    @{T="h2"; X="Steam"}
    @{T="li"; X="Descargas: desmarca 'Permitir descargas durante el juego'. Una actualizacion de otro juego en mitad de una partida te arruina los 1% lows y satura la red."}
    @{T="li"; X="Overlay de Steam: desactivarlo baja algo de overhead, PERO lo necesitas si usas el navegador in-game o compras skins desde el juego. Pruebalo y mide; no es obvio que gane."}
    @{T="li"; X="Steam Input: en Propiedades de CS2 > Controlador > desactivar. Si no usas mando, es una capa menos entre tu mouse y el juego."}
    @{T="li"; X="Transmision (broadcast): desactivada. Si esta en 'Amigos pueden ver', Steam puede estar codificando video sin que lo sepas."}
    @{T="li"; X="Region de descarga: la mas cercana a Concepcion. No afecta FPS pero si los tiempos de actualizacion."}
    @{T="li"; X="Verificar integridad de los archivos del juego despues de cada parche grande. Un archivo corrupto se manifiesta como stutter, no como error."}

    @{T="h2"; X="Settings graficos: que da FPS y que da visibilidad"}
    @{T="p";  X="A 1080p con {GPU} casi seguro estas limitado por CPU, asi que bajar settings graficos te da MENOS de lo que crees. Lo que si cambia es la visibilidad."}
    @{T="code"; X="DA FPS DE VERDAD (en CPU-bound, poco):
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
  Procesamiento multinucleo ..... Activado"}
    @{T="warn"; X="Escalado de resolucion / FidelityFX: a 1080p con una GPU dedicada actual no lo necesitas y degrada la imagen. Dejalo en nativo."}

    @{T="h2"; X="Resolucion y aspecto"}
    @{T="p";  X="1920x1080 nativo en un monitor de 24-25 pulgadas es lo correcto. El 4:3 estirado es herencia de CS 1.6 y CS:GO: te hace los modelos mas anchos pero pierdes vision periferica, que en CS2 importa mas."}
    @{T="li"; X="Si igual quieres probar 4:3 estirado, el escalado tiene que estar 'realizado en GPU' en el panel de NVIDIA, no en el monitor, o metes latencia."}

    @{T="h2"; X="Convars que vale la pena revisar"}
    @{T="code"; X="fps_max 0            sin limite (o {CAP} si usas G-Sync)
fps_max_ui 0         el menu tambien sin limite
cl_autohelp 0
cl_showfps 1         util mientras mides, apagalo despues
rate 786432          el maximo permitido
cl_updaterate / cl_cmdrate / cl_interp
                     ya NO se configuran en CS2: el subtick
                     los maneja el servidor. Si una guia te
                     dice que los pongas, es de CS:GO."}
    @{T="warn"; X="Nivel de confianza medio en los nombres exactos de convars: cambian entre parches. Verificalos con 'help <comando>' en la consola antes de meterlos a un autoexec."}
)

    guiaInput = @(
    @{T="h1"; X="Audio, entrada y polling"}

    @{T="h2"; X="Tu mouse a 8000 Hz: pruebalo, no lo asumas"}
    @{T="bad"; X="Tu Attack Shark R82HE a 8000 Hz manda 8000 interrupciones por segundo que el CPU tiene que atender. En un juego CPU-bound como CS2 hay reportes consistentes de PERDIDA de FPS al subir de 1000 a 8000 Hz. Mas no es automaticamente mejor."}
    @{T="ok"; X="Prueba concreta: 3 capturas de CapFrameX a 1000 Hz, 3 a 2000, 3 a 4000, 3 a 8000, mismo mapa de benchmark. Mira el 1% low, no el promedio. Es posible que tu mejor configuracion sea 2000 o 4000."}
    @{T="li"; X="El beneficio real de pasar de 1000 a 8000 Hz en latencia es de fracciones de milisegundo. El costo en CPU es medible. Haz la cuenta tu."}

    @{T="h2"; X="Tu configuracion de sensibilidad"}
    @{T="code"; X="800 DPI x 1.2 in-game = 960 eDPI
Windows: 6/11 (panel clasico) = 10/20 (Configuracion nueva)"}
    @{T="ok"; X="6/11 y 10/20 son el MISMO valor: la posicion 1:1 sin escalado del cursor. Lo tienes correcto. Cualquier otra posicion hace que Windows multiplique o divida los conteos del sensor y pierdes precision."}
    @{T="li"; X="960 eDPI esta en el rango bajo-medio tipico competitivo. No hay un valor correcto, pero cambiarlo seguido es lo peor que puedes hacer."}
    @{T="li"; X="Aceleracion del puntero desactivada: esta como toggle en la seccion Windows y es el ajuste de mayor impacto de toda esa lista."}
    @{T="warn"; X="Si el software de Attack Shark tiene su propia aceleracion, angle snapping o 'motion sync', revisalo. Esas opciones viven en el mouse y Windows no las ve."}

    @{T="h2"; X="Audio: latencia y posicionamiento"}
    @{T="li"; X="Panel de sonido > tu dispositivo > Propiedades > Avanzado: pon 24 bits 48000 Hz. CS2 trabaja a 48 kHz; si Windows esta en 44.1 kHz hay resampleo constante."}
    @{T="li"; X="En la misma pestana: desactiva 'Habilitar mejoras de audio' y el sonido espacial de Windows. Ambos agregan procesamiento y latencia, y destruyen el posicionamiento del audio de CS2."}
    @{T="li"; X="Permitir modo exclusivo: dejalo activado, permite que el juego tome el dispositivo directo."}
    @{T="warn"; X="Tus dos salidas se comportan distinto: los SIMGOT EW300 por cable con el CX31993 tienen latencia minima; los G435 Lightspeed son inalambricos y agregan unos milisegundos. Para competitivo, cable."}
    @{T="li"; X="Dentro de CS2, el perfil de audio en 'Auriculares estereo' es el correcto para IEMs. No uses los perfiles de sonido envolvente virtual."}

    @{T="h2"; X="Teclado"}
    @{T="li"; X="El R82HE es hall effect: revisa el punto de actuacion en su software. Mas corto es mas rapido pero mas pulsaciones accidentales. Para CS2 lo tipico es entre 1.0 y 1.5 mm."}
    @{T="li"; X="Si tiene Rapid Trigger, activalo: es la ventaja real de un teclado hall effect para counter-strafear."}
    @{T="warn"; X="Las teclas pegajosas (Sticky Keys) de Windows: el popup de los 5 Shift en mitad de una ronda. Desactivalas si no lo hiciste en la instalacion."}

    @{T="h2"; X="Red"}
    @{T="li"; X="Cable, siempre. Wi-Fi agrega jitter aunque el ping promedio se vea bien, y el jitter es lo que te mata en subtick."}
    @{T="li"; X="rate 786432 es el maximo que acepta CS2."}
    @{T="li"; X="Los toggles de Nagle y throttling de red de la seccion Windows apuntan a esto. No suben FPS, pueden mejorar la consistencia."}
    @{T="warn"; X="En CS2 el subtick quito casi todo el ajuste de red que existia en CS:GO. Si una guia te dice de tocar cl_interp o cl_cmdrate, esa guia es de CS:GO y no aplica."}
)

}
