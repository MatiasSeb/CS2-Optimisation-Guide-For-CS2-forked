# Resultados de los benchmarks

**Espanol** | [English](RESULTS.en.md)

Resumen de las 299 capturas de CapFrameX que vienen de
[cs2kitchen/CS2-Optimisation-Guide-For-CS2](https://github.com/cs2kitchen/CS2-Optimisation-Guide-For-CS2)
(carpeta `benchmarks/`, ver [su aviso](../benchmarks/NOTICE.md)). Equipo de las pruebas: Ryzen 7 9800X3D, Gigabyte X870 AORUS ELITE,
RTX 5070 Ti, 2x16 GB DDR5. **No es tu equipo**: usa esto como direccion, no como meta.

Se regenera con:

```powershell
.\tools\Measure-Benchmarks.ps1 -Path .\benchmarks > docs\RESULTS.md
```

(y despues se vuelve a pegar este encabezado y las conclusiones).

## Como leerlo

- Cada escenario es acumulativo: incluye los cambios de los escenarios anteriores de la misma serie.
  Para saber que aporto un cambio, compara con la fila de arriba, no con la base.
- **1% low** = FPS en el percentil 99 del frametime. Es lo que se siente como micro-tirones y
  es lo que mas importa en un juego competitivo; el FPS medio sobre los Hz del monitor importa poco.
- La dispersion entre corridas de un mismo escenario es de 3 a 10 FPS de media. Diferencias
  menores al ~1% son ruido.

## Conclusiones que usa el kit

| Cambio | Fila vs fila anterior | Efecto | Que hace el kit |
|---|---|---|---|
| Apagar el core 0 | 2 -> 3 | 1% low **+7%** | Tweak `affin`, recomendado. Se hace por afinidad (reversible), no en BIOS |
| Volver a encender el core 0 | 23 -> 24 | 1% low **-6%**, media -3% | Confirma lo anterior con otra configuracion |
| Game Mode apagado | 4 -> 5 | ruido (-1%) | Se deja **encendido** |
| Pantalla completa exclusiva vs ventana sin bordes | 3 -> 4, 8 -> 9 | ruido | No hay tweak |
| Plan de energia Equilibrado | 7 -> 8 | ruido | Maximo rendimiento sigue recomendado en escritorio (no cuesta nada), no en portatil |
| Utilidad de Chris Titus | 5 -> 6 | ruido | Solo se ofrece copiar el comando |
| Driver de chipset actualizado | 1 -> 2 | ruido | Checklist BIOS, por estabilidad |
| SVM + IOMMU encendidos | 9 -> 10 | 1% low +1% (la media sube 15%, pero cambio algo mas en esa toma) | Obligatorios para FACEIT: no cuestan rendimiento |
| TPM apagado | 13 -> 14 | ruido | Se deja encendido (FACEIT) |
| EXPO + ajuste de RAM | 15 -> 18 | 1% low **+4%** | El kit detecta si la RAM corre a velocidad JEDEC y lo avisa |
| Sensores apagados | 27 -> 28 | 1% low +2% | Guia: cerrar HWiNFO/Afterburner al jugar |
| Perfil "Faceit Ready" (HVCI y protecciones de vuelta) | 37 -> 38 | media **-9%**, 1% low **-2%** | Es el precio de jugar FACEIT. El kit nunca apaga esas protecciones |
| BCLK 101-104 | 25 -> 26, 32 -> 33, 34 -> 35 | de +1% a -3% | Guia: dejar BCLK en 100 |

La leccion general: los tweaks de Windows casi no mueven los numeros. Lo que si los mueve es
**donde corre el juego** (sin el core 0, en el CCD con V-Cache) y **la memoria**. Por eso el kit
pone el esfuerzo en detectar la topologia del CPU y el estado de la RAM, y en no romper el perfil
FACEIT.

## Tabla completa

| Escenario | Corridas | FPS medio | vs base | 1% low | vs base | 0.1% low | Dispersion entre corridas |
|---|---:|---:|---:|---:|---:|---:|---:|
| 1. fresh install | 5 | 821 | 0.0% | 316 | 0.0% | 269 | 3 |
| 2. Chipset Driver Update | 5 | 822 | +0.1% | 314 | -0.4% | 267 | 3 |
| 3. Core 0 Disabled | 5 | 839 | +2.2% | 338 | +7.2% | 285 | 3 |
| 4. Fullscreen | 5 | 833 | +1.5% | 340 | +7.8% | 297 | 3 |
| 5. Game Mode Disabled | 5 | 831 | +1.3% | 337 | +6.7% | 282 | 6 |
| 6. Chris Titus Utility | 5 | 827 | +0.8% | 334 | +5.9% | 285 | 3 |
| 7. Cooling Maxxed | 5 | 831 | +1.2% | 336 | +6.3% | 281 | 1 |
| 8. Balanced | 5 | 833 | +1.5% | 339 | +7.5% | 289 | 1 |
| 9. Fullscreen Windowed | 5 | 831 | +1.2% | 341 | +8.0% | 299 | 6 |
| 10. SVM + IOMMU | 5 | 956 | +16.4% | 343 | +8.7% | 301 | 4 |
| 11. -35 ccd 0 | 5 | 954 | +16.2% | 340 | +7.7% | 296 | 5 |
| 12. +200 Mhz | 5 | 970 | +18.2% | 351 | +11.2% | 301 | 6 |
| 13. DSC OFF | 5 | 972 | +18.5% | 353 | +11.7% | 301 | 5 |
| 14. TPM DIsabed | 2 | 967 | +17.8% | 348 | +10.2% | 301 | 2 |
| 14. TPM DIsabled | 3 | 967 | +17.8% | 348 | +10.3% | 300 | 2 |
| 15. Bios Update | 5 | 966 | +17.8% | 351 | +11.2% | 302 | 3 |
| 16. Expo 2 | 5 | 972 | +18.4% | 355 | +12.5% | 312 | 7 |
| 17. Expo 1 | 5 | 975 | +18.8% | 359 | +13.7% | 308 | 2 |
| 18. Custom Ram Tuning | 5 | 983 | +19.8% | 365 | +15.6% | 322 | 3 |
| 19. Custom Ram Tuning 2 | 5 | 968 | +18.0% | 366 | +15.9% | 321 | 2 |
| 20. Nitro 121 | 5 | 967 | +17.8% | 366 | +16.0% | 323 | 3 |
| 21. Core level Tuning 2 | 5 | 966 | +17.8% | 365 | +15.8% | 320 | 2 |
| 22. Core Level Tuning legacy | 5 | 970 | +18.1% | 366 | +16.1% | 324 | 3 |
| 23. X3D Mode | 5 | 969 | +18.1% | 371 | +17.4% | 328 | 4 |
| 24. X3D Mode Core 0 Enabled | 5 | 943 | +14.9% | 349 | +10.5% | 298 | 7 |
| 25. -50 X3D | 4 | 973 | +18.5% | 371 | +17.7% | 331 | 3 |
| 26. BCLK 101 | 5 | 975 | +18.8% | 376 | +19.2% | 335 | 1 |
| 27. BCLK 102 | 5 | 969 | +18.0% | 368 | +16.6% | 324 | 4 |
| 28. Sensors Off | 5 | 979 | +19.3% | 376 | +19.2% | 337 | 4 |
| 29.  Tweakers settings | 5 | 1117 | +36.1% | 376 | +19.0% | 335 | 10 |
| 30.  Bank refresh Mode Normal | 5 | 1015 | +23.7% | 383 | +21.3% | 343 | 3 |
| 31. Bank Swap APU | 5 | 1138 | +38.7% | 385 | +22.1% | 344 | 11 |
| 32. Performance | 5 | 1139 | +38.7% | 384 | +21.8% | 343 | 6 |
| 33. BCLK 103 | 5 | 1105 | +34.6% | 383 | +21.3% | 341 | 6 |
| 34. bclk 102_ultimate_nodefender | 5 | 1139 | +38.7% | 385 | +22.0% | 340 | 13 |
| 35. bclk 104 | 5 | 1115 | +35.8% | 375 | +18.9% | 335 | 15 |
| 36. bclk 100 gpu oc | 2 | 1143 | +39.3% | 381 | +20.8% | 340 | 1 |
| 37. fclk 2133 gear down enable | 2 | 1146 | +39.6% | 384 | +21.7% | 343 | 6 |
| 38. Faceit Ready | 5 | 1044 | +27.2% | 375 | +18.8% | 335 | 4 |
| 39. X3D OFF | 5 | 1039 | +26.6% | 371 | +17.7% | 331 | 7 |
| 40. PL SMT ON | 6 | 1053 | +28.4% | 378 | +19.9% | 337 | 8 |
| 41. FaceIt Ready MT | 5 | 1043 | +27.1% | 375 | +18.7% | 336 | 6 |
| 42. FR FCLK 2100 | 5 | 1041 | +26.8% | 373 | +18.3% | 332 | 7 |
| 43. Bank Refresh Mixed Gear Enable | 5 | 1043 | +27.1% | 375 | +18.7% | 336 | 9 |
| 44. Bank Swap APU | 5 | 1044 | +27.2% | 376 | +19.0% | 335 | 6 |
| 45. level 2 | 5 | 1040 | +26.8% | 376 | +19.0% | 335 | 11 |
| 46. LLC Extreme | 5 | 1038 | +26.4% | 373 | +18.1% | 334 | 8 |
| 47. LLC Auto - no gpu oc | 6 | 999 | +21.7% | 371 | +17.4% | 331 | 7 |
| 48. Cpu SWAP | 5 | 1021 | +24.4% | 375 | +18.9% | 335 | 8 |
| 001. Default Bios | 3 | 911 | +11.0% | 309 | -2.0% | 262 | 2 |
| 002. Core 0 Disabled | 3 | 958 | +16.7% | 339 | +7.5% | 298 | 3 |
| 003. uclk mclk fclk 2000 synchronised | 3 | 958 | +16.8% | 338 | +7.1% | 293 | 4 |
| 004. pbo curve optimiser -35 +200 | 3 | 970 | +18.1% | 341 | +8.1% | 296 | 4 |
| 005. pbo + expo 1 | 3 | 990 | +20.7% | 356 | +12.8% | 314 | 2 |
| 006. scalar 10x | 3 | 991 | +20.8% | 357 | +13.0% | 311 | 2 |
| 007. curve shaper | 3 | 965 | +17.5% | 344 | +9.0% | 300 | 9 |
| 008. pbo -30 | 3 | 988 | +20.4% | 355 | +12.4% | 311 | 2 |
| 009. BCLK 103 | 3 | 951 | +15.9% | 354 | +12.2% | 311 | 3 |
| 010.  memory tune 1 | 3 | 994 | +21.1% | 359 | +13.8% | 318 | 2 |
| 011. Primary memory tune | 3 | 995 | +21.3% | 365 | +15.6% | 324 | 8 |
| 012. Memory Tuning 3 | 3 | 999 | +21.7% | 366 | +16.0% | 322 | 7 |
| 013. FCLK 2100 | 3 | 989 | +20.5% | 359 | +13.8% | 317 | 2 |
| 014. fclk 2100 Primary Timing | 3 | 996 | +21.4% | 363 | +14.9% | 322 | 5 |
| 015. Bank swap apu refresh mixed | 3 | 995 | +21.2% | 360 | +14.2% | 318 | 5 |
| 016. gpu oc 1 | 3 | 1014 | +23.6% | 362 | +14.6% | 322 | 2 |
| 017. sensors off | 3 | 1022 | +24.5% | 364 | +15.3% | 325 | 8 |
| 018. memory tune 4 | 4 | 1071 | +30.5% | 364 | +15.2% | 324 | 10 |
| 019. memory tune 5 | 3 | 1073 | +30.7% | 363 | +15.0% | 324 | 21 |
| 020. memory tuning 6 | 3 | 1066 | +29.9% | 360 | +14.1% | 322 | 2 |
| 021. fclk 2100 | 3 | 1086 | +32.4% | 369 | +16.9% | 330 | 10 |
