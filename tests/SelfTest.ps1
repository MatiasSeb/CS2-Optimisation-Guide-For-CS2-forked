<#
    Pruebas sin dependencias (corren en Windows PowerShell 5.1 tal cual).
    No tocan el sistema: el respaldo usa un archivo temporal y el registro
    solo una clave de prueba en HKCU que se borra al final.

    Uso:  powershell -ExecutionPolicy Bypass -File .\tests\SelfTest.ps1
#>
$ErrorActionPreference = "Stop"
$root = Split-Path $PSScriptRoot
Import-Module (Join-Path $root "src\CS2TuningKit.psd1") -Force
$mod = Get-Module CS2TuningKit

$script:fails = 0
function Assert-Equal($Actual, $Expected, [string]$What) {
    if ("$Actual" -ceq "$Expected") { Write-Host "  ok    $What" }
    else { $script:fails++; Write-Host "  FALLA $What -> esperado '$Expected', obtuve '$Actual'" -ForegroundColor Red }
}

Write-Host "Perfil de hardware y mascara de afinidad"
$cases = @(
    @{ Cpu = "AMD Ryzen 7 7800X3D 8-Core Processor";  C = 8;  T = 16; Mask = "FFFC";  Tags = "amd,x3d,zen4,1ccd" }
    @{ Cpu = "AMD Ryzen 9 7950X3D 16-Core Processor"; C = 16; T = 32; Mask = "FFFC";  Tags = "amd,x3d,zen4,2ccd" }
    @{ Cpu = "AMD Ryzen 7 9800X3D 8-Core Processor";  C = 8;  T = 16; Mask = "FFFC";  Tags = "amd,x3d,zen5,1ccd" }
    @{ Cpu = "AMD Ryzen 9 7950X 16-Core Processor";   C = 16; T = 32; Mask = "FFFFFFFC"; Tags = "amd,zen4,2ccd,!x3d" }
    @{ Cpu = "AMD Ryzen 5 5600X 6-Core Processor";    C = 6;  T = 12; Mask = "FFC";   Tags = "amd,zen3,1ccd" }
    @{ Cpu = "13th Gen Intel(R) Core(TM) i7-13700K";  C = 16; T = 24; Mask = "FFFC";  Tags = "intel,hybrid,!amd" }
    @{ Cpu = "Intel(R) Core(TM) i5-9600K CPU";        C = 6;  T = 6;  Mask = "3E";    Tags = "intel,!hybrid,!smt" }
)
foreach ($c in $cases) {
    $hw = Get-HardwareFacts -CpuName $c.Cpu -Cores $c.C -Threads $c.T -GpuNames @("NVIDIA GeForce RTX 4070") -RamType 34 -RamSpeed 6000 -RefreshRate 240 -IsLaptop $false
    Assert-Equal (Get-GameAffinityMask $hw) $c.Mask "mascara $($c.Cpu)"
    Assert-Equal (Test-HardwareTag $hw $c.Tags) $true "etiquetas $($c.Cpu): $($c.Tags)"
}

$hw = Get-HardwareFacts -CpuName "AMD Ryzen 5 7600" -Cores 6 -Threads 12 -GpuNames @("AMD Radeon(TM) Graphics", "AMD Radeon RX 7800 XT") -RamType 34 -RamSpeed 4800 -RefreshRate 165 -IsLaptop $true
Assert-Equal $hw.GpuName "AMD Radeon RX 7800 XT" "prefiere la GPU dedicada sobre la iGPU"
Assert-Equal $hw.ExpoActive $false "DDR5 a 4800 = sin EXPO"
Assert-Equal (Test-HardwareTag $hw "radeon,laptop,jedec,!hz240") $true "etiquetas GPU AMD, portatil, JEDEC"
Assert-Equal (Get-RecommendedLaunchOptions $hw) "+fps_max 0 -refresh 165 -nojoy" "opciones de lanzamiento con los Hz detectados"
Assert-Equal (Get-NominalRefreshRate 143) 144 "143 Hz de WMI = 144"
Assert-Equal (Get-NominalRefreshRate 299) 300 "299 Hz de WMI = 300"
Assert-Equal (Expand-HardwareText "{CPU} a {HZ} Hz, cap {CAP}" $hw) "AMD Ryzen 5 7600 a 165 Hz, cap 162" "plantillas de texto"

Write-Host "Reglas de hardware del catalogo"
$ids = (Get-TweakCatalog -Hardware $hw | Where-Object FitReason).Id -join ","
Assert-Equal $ids "power,usbsus,hiber" "portatil: no se recomiendan plan maximo, USB ni hibernacion"
$rec = @(Get-TweakCatalog -Hardware $hw | Where-Object Recommended).Id
Assert-Equal ($rec -contains "power") $false "un tweak con regla en contra sale de recomendados"

Write-Host "Respaldo y restauracion de valores originales"
$tmp = Join-Path $env:TEMP ("cs2kit-selftest-" + [guid]::NewGuid() + ".json")
& $mod { param($p) $script:BackupPath = $p } $tmp
$key = "HKCU:\Software\CS2TuningKitSelfTest"
New-Item $key -Force | Out-Null
Set-ItemProperty $key -Name "Existing" -Value 7 -Type DWord
try {
    Invoke-Journaled "t1" {
        Set-RegValue -Path $key -Name "Existing" -Value 1 -Type DWord
        Set-RegValue -Path $key -Name "Existing" -Value 2 -Type DWord   # el segundo cambio no pisa el original
        Set-RegValue -Path $key -Name "New" -Value "x" -Type String
    }
    Assert-Equal (Get-ItemProperty $key).Existing 2 "valor cambiado"
    Assert-Equal ((Get-JournaledIds) -join ",") "t1" "el respaldo registra el tweak"
    Set-RegValue -Path $key -Name "Existing" -Value 9 -Type DWord   # fuera de un tweak no se respalda
    Assert-Equal @(Get-Journal).Count 2 "solo dos entradas (Existing y New)"

    Assert-Equal (Restore-Journal "t1") $true "restaurar devuelve true"
    Assert-Equal (Get-ItemProperty $key).Existing 7 "vuelve al valor ORIGINAL, no al default"
    Assert-Equal ((Get-Item $key).GetValueNames() -contains "New") $false "el valor que no existia se borra"
    Assert-Equal (Test-Path $tmp) $false "respaldo vacio = archivo borrado"
    Assert-Equal (Restore-Journal "t1") $false "sin respaldo devuelve false"

    Set-Content $tmp "{ esto no es json"
    Assert-Equal @(Get-Journal).Count 0 "respaldo ilegible: se aparta, no rompe"
    Assert-Equal (@(Get-ChildItem "$tmp.corrupt-*").Count) 1 "y queda guardado aparte"
} finally {
    Remove-Item $key -Recurse -Force -ErrorAction SilentlyContinue
    Remove-Item "$tmp*" -Force -ErrorAction SilentlyContinue
}

Write-Host "Comandos de Windows y archivos respaldados"
$plans = @("Existing Power Schemes (* Active)", "Power Scheme GUID: 381b4222-f694-41f0-9685-ff5bb260df2e  (Balanced) *")
Assert-Equal (Test-PowerSchemeListed "e9a42b02-d5df-448d-aa00-03f14749eb61" $plans) $false "plan que no esta en la lista"
Assert-Equal (Test-PowerSchemeListed "381b4222-f694-41f0-9685-ff5bb260df2e" $plans) $true "plan que si esta en la lista"
Assert-Equal ((Invoke-Native "cmd.exe" "/c", "echo hola") -join "") "hola" "Invoke-Native devuelve la salida"
$threw = $false
try { Invoke-Native "cmd.exe" "/c", "exit 3" | Out-Null } catch { $threw = $_.Exception.Message -match "codigo 3" }
Assert-Equal $threw $true "Invoke-Native lanza error con codigo distinto de 0"

$tmp = Join-Path $env:TEMP ("cs2kit-selftest-" + [guid]::NewGuid() + ".json")
& $mod { param($p) $script:BackupPath = $p } $tmp
$fNew = Join-Path $env:TEMP ("cs2kit-new-" + [guid]::NewGuid() + ".lnk")
$fOld = Join-Path $env:TEMP ("cs2kit-old-" + [guid]::NewGuid() + ".lnk")
Set-Content $fOld "original" -NoNewline
try {
    Invoke-Journaled "t2" {
        Backup-File $fNew; Set-Content $fNew "creado por el kit"
        Backup-File $fOld; Set-Content $fOld "pisado por el kit" -NoNewline
    }
    Assert-Equal ((Get-JournaledIds) -join ",") "t2" "los archivos quedan en el respaldo"
    Assert-Equal (Restore-Journal "t2") $true "restaurar archivos"
    Assert-Equal (Test-Path $fNew) $false "el archivo que creo el kit se borra"
    Assert-Equal (Get-Content $fOld -Raw) "original" "el archivo que piso el kit vuelve a su contenido"
} finally {
    Remove-Item $fNew, $fOld, "$tmp*" -Force -ErrorAction SilentlyContinue
}

$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltinRole]::Administrator)
if ($isAdmin) {
    $pd = Join-Path $env:TEMP ("cs2kit-protected-" + [guid]::NewGuid())
    try {
        [void](Get-ProtectedDir $pd)
        $acl = Get-Acl $pd
        Assert-Equal $acl.AreAccessRulesProtected $true "carpeta protegida: no hereda permisos"
        $write = [System.Security.AccessControl.FileSystemRights]"WriteData, AppendData, WriteExtendedAttributes, WriteAttributes, DeleteSubdirectoriesAndFiles, Delete, ChangePermissions, TakeOwnership"
        $usersWrite = @($acl.Access | Where-Object {
            $_.AccessControlType -eq "Allow" -and ($_.FileSystemRights -band $write) -and
            $_.IdentityReference.Translate([Security.Principal.SecurityIdentifier]).Value -notin "S-1-5-32-544", "S-1-5-18"
        })
        Assert-Equal $usersWrite.Count 0 "carpeta protegida: solo Administradores y SYSTEM escriben"
    } finally { Remove-Item $pd -Recurse -Force -ErrorAction SilentlyContinue }
} else { Write-Host "  (sin admin: se omite la prueba de carpeta protegida)" }

Write-Host "Datos e interfaz"
$guides = Import-PowerShellDataFile (Join-Path $root "src\data\guides.psd1")
$bios = Import-PowerShellDataFile (Join-Path $root "src\data\bios-checklist.psd1")
$known = "amd", "intel", "x3d", "zen3", "zen4", "zen5", "1ccd", "2ccd", "hybrid", "smt", "nvidia", "radeon", "arc", "otra", "ddr4", "ddr5", "expo", "jedec", "laptop", "desktop", "hz240"
$whens = @($guides.Values | ForEach-Object { $_ } | ForEach-Object { $_.When }) + @($bios.Groups | ForEach-Object { $_.When; $_.Items | Where-Object { $_ -is [hashtable] } | ForEach-Object { $_.When } })
$bad = @($whens | Where-Object { $_ } | ForEach-Object { $_ -split ',' } | ForEach-Object { $_.Trim().TrimStart('!') } | Where-Object { $known -notcontains $_ } | Select-Object -Unique)
Assert-Equal ($bad -join ",") "" "toda etiqueta When existe"
$types = @($guides.Values | ForEach-Object { $_ } | ForEach-Object { $_.T } | Where-Object { "h1", "h2", "p", "li", "ok", "warn", "bad", "code" -notcontains $_ } | Select-Object -Unique)
Assert-Equal ($types -join ",") "" "todo bloque de guia tiene un tipo conocido"

$xaml = [xml](Get-Content (Join-Path $root "src\ui\MainWindow.xaml") -Raw)
$names = @($xaml.SelectNodes("//*[@*[local-name()='Name']]") | ForEach-Object { $_.GetAttribute("Name", "http://schemas.microsoft.com/winfx/2006/xaml") })
$gui = Get-Content (Join-Path $root "src\ui\Gui.ps1") -Raw
$used = [regex]::Matches($gui, '\(C "([A-Za-z0-9]+)"\)|C "([A-Za-z0-9]+)"') | ForEach-Object { if ($_.Groups[1].Value) { $_.Groups[1].Value } else { $_.Groups[2].Value } } | Select-Object -Unique
$missing = @($used | Where-Object { $names -notcontains $_ })
Assert-Equal ($missing -join ",") "" "cada control que usa Gui.ps1 existe en el XAML"

# Construye la ventana completa (detecta estado, renderiza guias) sin mostrarla.
$GuiSmokeTest = @{}
$ErrorActionPreference = "Continue"
. (Join-Path $root "src\ui\Gui.ps1")
$ErrorActionPreference = "Stop"
Assert-Equal ($null -ne $GuiSmokeTest.Window) $true "la ventana WPF se construye"
Assert-Equal ($GuiSmokeTest.Log -match "Hardware detectado") $true "el log de inicio muestra el hardware"
Assert-Equal ($script:TweakControls.Count) (@(Get-TweakCatalog).Count) "una tarjeta por tweak"

foreach ($f in Get-ChildItem $root -Recurse -Include *.ps1, *.psm1, *.psd1) {
    $errs = $null
    [void][Management.Automation.Language.Parser]::ParseFile($f.FullName, [ref]$null, [ref]$errs)
    Assert-Equal $errs.Count 0 "sintaxis $($f.Name)"
}

Write-Host ""
if ($script:fails -gt 0) { Write-Host "$script:fails prueba(s) fallaron." -ForegroundColor Red; exit 1 }
Write-Host "Todo ok." -ForegroundColor Green
