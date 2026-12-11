<#
    CS2 Tuning Kit v7 (WPF)  -  perfil FACEIT Ready
    ------------------------------------------------
    PC objetivo "DIAMOND":
        Ryzen 7 7800X3D (Zen 4, 1 CCD, 8c/16t, 3D V-Cache)
        ASUS PRIME RTX 5070 Ti OC 16GB
        Colorful BATTLE-AX B650M PLUS V14 (AM5)
        2x16GB DDR5 JUHOR 6000 (EXPO ya aplicado)
        TCL 25G64 1080p 300Hz

    PERFIL POR DEFECTO: FACEIT Ready.
    Ningun tweak de la seccion Windows apaga HVCI, Secure Boot, fTPM,
    SVM/IOMMU ni Windows Update: esas cinco no tienen termino medio y
    apagarlas te saca del perfil recomendado del anti-cheat.

    EXCEPCION, EN SU PROPIA SECCION: Windows Defender.
    La seccion "Defender y juego" ofrece una escalera de opciones, desde
    exclusiones (sin riesgo real) hasta apagarlo del todo (bajo tu propio
    riesgo). Nada de eso se aplica solo: cada escalon es un boton aparte
    y el panel te dice en que estado quedaste. Defender tambien forma
    parte de las features que lista FACEIT, asi que leelo antes de tocar.

    OJO con Tamper Protection: si esta activa (valor por defecto de
    Windows), cualquier intento de apagar la proteccion en tiempo real
    por script falla EN SILENCIO. Hay que apagarla a mano desde
    Seguridad de Windows. Esta herramienta no lo hace por ti a proposito.

    Uso:  clic derecho -> Ejecutar con PowerShell
      o:  powershell -ExecutionPolicy Bypass -File ".\CS2-Tuning-Kit-WPF.ps1"

    Requiere Windows PowerShell 5.1 (el azul), no PowerShell 7.
    Escrito sin tildes a proposito.
#>

#Requires -Version 5.1

Add-Type -AssemblyName PresentationFramework
Add-Type -AssemblyName PresentationCore
Add-Type -AssemblyName WindowsBase
Add-Type -AssemblyName System.Xaml

# ===========================================================================
# Elevacion
# ===========================================================================
function Test-IsAdmin {
    $id = [Security.Principal.WindowsIdentity]::GetCurrent()
    $principal = New-Object Security.Principal.WindowsPrincipal($id)
    return $principal.IsInRole([Security.Principal.WindowsBuiltinRole]::Administrator)
}

if (-not (Test-IsAdmin)) {
    try {
        Start-Process -FilePath "powershell.exe" `
            -ArgumentList "-NoProfile -ExecutionPolicy Bypass -File `"$PSCommandPath`"" `
            -Verb RunAs -ErrorAction Stop
    } catch {
        [System.Windows.MessageBox]::Show("Necesita permisos de administrador. Vuelve a abrirlo y acepta el UAC.", "CS2 Tuning Kit") | Out-Null
    }
    exit
}

$StateDir = Join-Path $env:LOCALAPPDATA "CS2TuningKit"
if (-not (Test-Path $StateDir)) { New-Item -Path $StateDir -ItemType Directory -Force | Out-Null }
$ChecklistPath = Join-Path $StateDir "bios_checklist.json"

# ===========================================================================
# Funciones de ajuste  ($Apply = $true aplica, $false revierte)
# ===========================================================================

function Invoke-PowerPlan {
    param([bool]$Apply)
    $ultimateGuid = "e9a42b02-d5df-448d-aa00-03f14749eb61"
    $balancedGuid = "381b4222-f694-41f0-9685-ff5bb260df2e"
    if ($Apply) {
        $list = powercfg /list
        if ($list -notmatch $ultimateGuid) { powercfg -duplicatescheme $ultimateGuid | Out-Null }
        powercfg /setactive $ultimateGuid
    } else {
        powercfg /setactive $balancedGuid
    }
}

function Invoke-GameDVR {
    param([bool]$Apply)
    $val = if ($Apply) { 0 } else { 1 }
    $p1 = "HKCU:\System\GameConfigStore"
    if (-not (Test-Path $p1)) { New-Item -Path $p1 -Force | Out-Null }
    Set-ItemProperty -Path $p1 -Name "GameDVR_Enabled" -Value $val -Type DWord -Force
    $p2 = "HKCU:\Software\Microsoft\Windows\CurrentVersion\GameDVR"
    if (-not (Test-Path $p2)) { New-Item -Path $p2 -Force | Out-Null }
    Set-ItemProperty -Path $p2 -Name "AppCaptureEnabled" -Value $val -Type DWord -Force
    $p3 = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\GameDVR"
    if ($Apply) {
        if (-not (Test-Path $p3)) { New-Item -Path $p3 -Force | Out-Null }
        Set-ItemProperty -Path $p3 -Name "AllowGameDVR" -Value 0 -Type DWord -Force
    } else {
        Remove-ItemProperty -Path $p3 -Name "AllowGameDVR" -ErrorAction SilentlyContinue
    }
}

function Invoke-GameMode {
    param([bool]$Apply)
    $val = if ($Apply) { 1 } else { 0 }
    $p = "HKCU:\Software\Microsoft\GameBar"
    if (-not (Test-Path $p)) { New-Item -Path $p -Force | Out-Null }
    Set-ItemProperty -Path $p -Name "AutoGameModeEnabled" -Value $val -Type DWord -Force
    Set-ItemProperty -Path $p -Name "AllowAutoGameMode" -Value $val -Type DWord -Force
}

function Invoke-MouseAccel {
    param([bool]$Apply)
    $p = "HKCU:\Control Panel\Mouse"
    if ($Apply) {
        Set-ItemProperty -Path $p -Name "MouseSpeed"      -Value "0" -Type String -Force
        Set-ItemProperty -Path $p -Name "MouseThreshold1" -Value "0" -Type String -Force
        Set-ItemProperty -Path $p -Name "MouseThreshold2" -Value "0" -Type String -Force
    } else {
        Set-ItemProperty -Path $p -Name "MouseSpeed"      -Value "1"  -Type String -Force
        Set-ItemProperty -Path $p -Name "MouseThreshold1" -Value "6"  -Type String -Force
        Set-ItemProperty -Path $p -Name "MouseThreshold2" -Value "10" -Type String -Force
    }
}

function Invoke-Nagle {
    param([bool]$Apply)
    $base = "HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters\Interfaces"
    if (-not (Test-Path $base)) { return }
    Get-ChildItem $base | ForEach-Object {
        if ($Apply) {
            Set-ItemProperty -Path $_.PSPath -Name "TcpAckFrequency" -Value 1 -Type DWord -Force
            Set-ItemProperty -Path $_.PSPath -Name "TCPNoDelay"      -Value 1 -Type DWord -Force
        } else {
            Remove-ItemProperty -Path $_.PSPath -Name "TcpAckFrequency" -ErrorAction SilentlyContinue
            Remove-ItemProperty -Path $_.PSPath -Name "TCPNoDelay"      -ErrorAction SilentlyContinue
        }
    }
}

function Invoke-NetworkThrottling {
    param([bool]$Apply)
    $p = "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile"
    if (-not (Test-Path $p)) { New-Item -Path $p -Force | Out-Null }
    if ($Apply) {
        Set-ItemProperty -Path $p -Name "NetworkThrottlingIndex" -Value ([int32]-1) -Type DWord -Force
    } else {
        Set-ItemProperty -Path $p -Name "NetworkThrottlingIndex" -Value 10 -Type DWord -Force
    }
}

function Invoke-PrioritySeparation {
    param([bool]$Apply)
    $val = if ($Apply) { 0x26 } else { 0x02 }
    Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\PriorityControl" -Name "Win32PrioritySeparation" -Value $val -Type DWord -Force
}

function Invoke-Telemetry {
    param([bool]$Apply)
    if ($Apply) {
        Stop-Service -Name DiagTrack -Force -ErrorAction SilentlyContinue
        Set-Service  -Name DiagTrack -StartupType Disabled -ErrorAction SilentlyContinue
    } else {
        Set-Service  -Name DiagTrack -StartupType Manual -ErrorAction SilentlyContinue
        Start-Service -Name DiagTrack -ErrorAction SilentlyContinue
    }
}

function Invoke-HAGS {
    param([bool]$Apply)
    $val = if ($Apply) { 2 } else { 1 }
    $p = "HKLM:\SYSTEM\CurrentControlSet\Control\GraphicsDrivers"
    if (-not (Test-Path $p)) { New-Item -Path $p -Force | Out-Null }
    Set-ItemProperty -Path $p -Name "HwSchMode" -Value $val -Type DWord -Force
}

function Invoke-VisualEffects {
    param([bool]$Apply)
    $val = if ($Apply) { 2 } else { 0 }
    $p = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\VisualEffects"
    if (-not (Test-Path $p)) { New-Item -Path $p -Force | Out-Null }
    Set-ItemProperty -Path $p -Name "VisualFXSetting" -Value $val -Type DWord -Force
}

function Get-CS2Path {
    $candidates = @("C:\Program Files (x86)\Steam\steamapps\common\Counter-Strike Global Offensive\game\bin\win64\cs2.exe")
    $vdf = "C:\Program Files (x86)\Steam\steamapps\libraryfolders.vdf"
    if (Test-Path $vdf) {
        $raw = Get-Content $vdf -Raw
        [regex]::Matches($raw, '"path"\s*"([^"]+)"') | ForEach-Object {
            $lib = $_.Groups[1].Value -replace '\\\\', '\'
            $candidates += (Join-Path $lib "steamapps\common\Counter-Strike Global Offensive\game\bin\win64\cs2.exe")
        }
    }
    foreach ($c in $candidates) { if (Test-Path $c) { return $c } }
    return $null
}

function Invoke-CS2AffinityShortcut {
    param([bool]$Apply)
    $desktop = [Environment]::GetFolderPath("Desktop")
    $lnkPath = Join-Path $desktop "CS2 (sin Core 0).lnk"
    if (-not $Apply) {
        if (Test-Path $lnkPath) { Remove-Item $lnkPath -Force }
        return
    }
    $cs2Path = Get-CS2Path
    $cores = (Get-CimInstance Win32_ComputerSystem).NumberOfLogicalProcessors
    $allCores = [int64]([math]::Pow(2, $cores) - 1)
    $mask = $allCores -band (-bnot 3)
    $maskHex = "{0:X}" -f $mask
    $wsh = New-Object -ComObject WScript.Shell
    $sc = $wsh.CreateShortcut($lnkPath)
    $sc.TargetPath = "$env:WINDIR\System32\cmd.exe"
    if ($cs2Path) {
        $sc.Arguments = "/c start `"CS2`" /affinity $maskHex `"$cs2Path`" +fps_max 0 -nojoy -refresh 300"
        $sc.WorkingDirectory = Split-Path $cs2Path
        $sc.IconLocation = "$cs2Path,0"
    } else {
        $sc.Arguments = "/c echo No encontre cs2.exe. Edita el acceso directo y pon tu ruta real. && pause"
    }
    $sc.Save()
}

function New-SystemRestorePoint {
    try {
        Enable-ComputerRestore -Drive "C:\" -ErrorAction SilentlyContinue
        Checkpoint-Computer -Description "Antes de CS2 Tuning Kit" -RestorePointType "MODIFY_SETTINGS" -ErrorAction Stop
        return $true
    } catch { return $_.Exception.Message }
}

# ===========================================================================
# Diagnostico
# ===========================================================================

$GUID_ULTIMATE = "e9a42b02-d5df-448d-aa00-03f14749eb61"
$GUID_BALANCED = "381b4222-f694-41f0-9685-ff5bb260df2e"
$GUID_HIGHPERF = "8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c"

function Get-Reg {
    param([string]$Path, [string]$Name)
    try { return (Get-ItemProperty -Path $Path -Name $Name -ErrorAction Stop).$Name } catch { return $null }
}

function New-State {
    param([string]$Code, [string]$Detail)
    $label = switch ($Code) {
        "ok"      { "APLICADO" }
        "no"      { "SIN APLICAR" }
        "partial" { "PARCIAL" }
        "other"   { "OTRO VALOR" }
        default   { "NO DISPONIBLE" }
    }
    return [pscustomobject]@{ Code = $Code; Label = $label; Detail = $Detail }
}

function Test-PowerPlan {
    try {
        $raw = ((powercfg /getactivescheme) -join " ").Trim()
        $guid = ([regex]::Match($raw, '([0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12})')).Value
        $name = ([regex]::Match($raw, '\(([^)]*)\)')).Groups[1].Value
        if ($name -eq "") { $name = "sin nombre" }
        if ($guid -eq $GUID_ULTIMATE) { return New-State "ok" "Maximo rendimiento (GUID oficial de Windows)" }
        if ($guid -eq $GUID_BALANCED) { return New-State "no" "Plan activo: Equilibrado" }
        if ($guid -eq $GUID_HIGHPERF) { return New-State "other" "Plan activo: Alto rendimiento. Ya es de alto rendimiento, no hace falta cambiarlo." }
        if ($name -match "Ultimate|rendimiento|Performance|Titus") {
            return New-State "other" "Plan personalizado: $name. Ya parece de alto rendimiento; aplicar aqui te cambiaria al plan estandar de Windows."
        }
        return New-State "no" "Plan activo: $name"
    } catch { return New-State "na" "No se pudo leer powercfg" }
}

function Test-MouseAccel {
    $p = "HKCU:\Control Panel\Mouse"
    $sp = Get-Reg $p "MouseSpeed"; $t1 = Get-Reg $p "MouseThreshold1"; $t2 = Get-Reg $p "MouseThreshold2"
    $d = "MouseSpeed=$sp  Threshold1=$t1  Threshold2=$t2"
    if ($sp -eq "0" -and $t1 -eq "0" -and $t2 -eq "0") { return New-State "ok" "Aceleracion desactivada. $d" }
    if ($sp -eq "0" -or  $t1 -eq "0" -or  $t2 -eq "0") { return New-State "partial" "Solo algunos valores en cero. $d" }
    return New-State "no" "Aceleracion ACTIVA. $d"
}

function Test-GameDVR {
    $a = Get-Reg "HKCU:\System\GameConfigStore" "GameDVR_Enabled"
    $b = Get-Reg "HKCU:\Software\Microsoft\Windows\CurrentVersion\GameDVR" "AppCaptureEnabled"
    $c = Get-Reg "HKLM:\SOFTWARE\Policies\Microsoft\Windows\GameDVR" "AllowGameDVR"
    $cTxt = if ($null -eq $c) { "no definida" } else { "$c" }
    $d = "GameDVR_Enabled=$a  AppCaptureEnabled=$b  Politica=$cTxt"
    $off = 0
    if ($a -eq 0) { $off++ }
    if ($b -eq 0) { $off++ }
    if ($off -eq 2) { return New-State "ok" "Grabacion en segundo plano desactivada. $d" }
    if ($off -eq 1) { return New-State "partial" "Solo una de las dos claves esta en cero. $d" }
    return New-State "no" "Grabacion en segundo plano ACTIVA. $d"
}

function Test-GameMode {
    $p = "HKCU:\Software\Microsoft\GameBar"
    $a = Get-Reg $p "AutoGameModeEnabled"; $b = Get-Reg $p "AllowAutoGameMode"
    $aTxt = if ($null -eq $a) { "no definida (Windows lo trata como activo)" } else { "$a" }
    $bTxt = if ($null -eq $b) { "no definida" } else { "$b" }
    $d = "AutoGameModeEnabled=$aTxt  AllowAutoGameMode=$bTxt"
    if ($a -eq 1 -or $null -eq $a) { return New-State "ok" "Game Mode activo. $d" }
    return New-State "no" "Game Mode DESACTIVADO. $d"
}

function Test-HAGS {
    $p = "HKLM:\SYSTEM\CurrentControlSet\Control\GraphicsDrivers"
    $v = Get-Reg $p "HwSchMode"; $sup = Get-Reg $p "HwSchModeSupported"
    $supTxt = if ($sup -eq 1) { "el hardware lo soporta" } elseif ($null -eq $sup) { "soporte no reportado" } else { "el hardware NO lo soporta" }
    if ($v -eq 2) { return New-State "ok" "HwSchMode=2 ($supTxt). Si lo cambiaste recien, necesita reinicio para tomar efecto." }
    if ($v -eq 1) { return New-State "no" "HwSchMode=1, desactivado ($supTxt)" }
    return New-State "no" "HwSchMode no definido, usa el valor por defecto del driver ($supTxt)"
}

function Test-Nagle {
    $base = "HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters\Interfaces"
    if (-not (Test-Path $base)) { return New-State "na" "No existe la ruta de interfaces TCP/IP" }
    $ifs = @(Get-ChildItem $base)
    if ($ifs.Count -eq 0) { return New-State "na" "Sin interfaces de red" }
    $hit = 0
    foreach ($i in $ifs) {
        if ((Get-Reg $i.PSPath "TcpAckFrequency") -eq 1 -and (Get-Reg $i.PSPath "TCPNoDelay") -eq 1) { $hit++ }
    }
    $d = "$hit de $($ifs.Count) interfaces con Nagle desactivado"
    if ($hit -eq 0) { return New-State "no" $d }
    if ($hit -eq $ifs.Count) { return New-State "ok" $d }
    return New-State "partial" "$d. Probablemente agregaste un adaptador despues de aplicarlo."
}

function Test-NetworkThrottling {
    $v = Get-Reg "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile" "NetworkThrottlingIndex"
    if ($null -eq $v) { return New-State "no" "No definido, Windows usa el limite por defecto (10)" }
    if ($v -eq -1 -or $v -eq 4294967295) { return New-State "ok" "NetworkThrottlingIndex = 0xFFFFFFFF (sin limite)" }
    if ($v -eq 10) { return New-State "no" "NetworkThrottlingIndex = 10 (valor por defecto)" }
    return New-State "other" "NetworkThrottlingIndex = $v (valor no estandar)"
}

function Test-PrioritySeparation {
    $v = Get-Reg "HKLM:\SYSTEM\CurrentControlSet\Control\PriorityControl" "Win32PrioritySeparation"
    if ($null -eq $v) { return New-State "no" "No definido" }
    $hex = "0x{0:X2}" -f $v
    if ($v -eq 38) { return New-State "ok" "Win32PrioritySeparation = $hex (boost al primer plano)" }
    if ($v -eq 2)  { return New-State "no" "Win32PrioritySeparation = $hex (valor por defecto de Windows)" }
    return New-State "other" "Win32PrioritySeparation = $hex (valor personalizado, quizas lo puso otra herramienta)"
}

function Test-Telemetry {
    try {
        $svc = Get-Service -Name DiagTrack -ErrorAction Stop
        $start = (Get-CimInstance Win32_Service -Filter "Name='DiagTrack'" -ErrorAction SilentlyContinue).StartMode
        $d = "DiagTrack: estado $($svc.Status), inicio $start"
        if ($start -eq "Disabled") { return New-State "ok" $d }
        return New-State "no" $d
    } catch { return New-State "na" "El servicio DiagTrack no existe en este Windows (normal en LTSC depurado)" }
}

function Test-VisualEffects {
    $v = Get-Reg "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\VisualEffects" "VisualFXSetting"
    if ($v -eq 2) { return New-State "ok" "VisualFXSetting = 2 (ajustado para mejor rendimiento)" }
    if ($v -eq 1) { return New-State "no" "VisualFXSetting = 1 (mejor apariencia)" }
    if ($v -eq 3) { return New-State "other" "VisualFXSetting = 3 (personalizado, lo configuraste a mano)" }
    if ($v -eq 0) { return New-State "no" "VisualFXSetting = 0 (lo decide Windows)" }
    return New-State "no" "No definido, lo decide Windows"
}

function Get-AffinityLnkPath {
    return (Join-Path ([Environment]::GetFolderPath("Desktop")) "CS2 (sin Core 0).lnk")
}

function Test-CS2Affinity {
    $lnkPath = Get-AffinityLnkPath
    $cs2 = Get-CS2Path
    $cs2Txt = if ($cs2) { "cs2.exe en: $cs2" } else { "cs2.exe NO encontrado en ninguna biblioteca de Steam" }
    if (-not (Test-Path $lnkPath)) { return New-State "no" "No existe el acceso directo. $cs2Txt" }
    try {
        $wsh = New-Object -ComObject WScript.Shell
        $sc = $wsh.CreateShortcut($lnkPath)
        $m = ([regex]::Match($sc.Arguments, '/affinity\s+([0-9A-Fa-f]+)')).Groups[1].Value
        if ($m) { return New-State "ok" "Acceso directo presente, mascara de afinidad 0x$m. $cs2Txt" }
        return New-State "partial" "El acceso directo existe pero sin mascara de afinidad. $cs2Txt"
    } catch { return New-State "ok" "Acceso directo presente. $cs2Txt" }
}


# --------------------------------------------------------------------------
# Tweaks adicionales (estilo WinUtil, todos compatibles con FACEIT)
# --------------------------------------------------------------------------

function Invoke-SystemResponsiveness {
    param([bool]$Apply)
    $p = "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile"
    if (-not (Test-Path $p)) { New-Item -Path $p -Force | Out-Null }
    $val = if ($Apply) { 0 } else { 20 }
    Set-ItemProperty -Path $p -Name "SystemResponsiveness" -Value $val -Type DWord -Force
}
function Test-SystemResponsiveness {
    $v = Get-Reg "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile" "SystemResponsiveness"
    if ($null -eq $v) { return New-State "no" "No definido: Windows reserva 20% de CPU a tareas de fondo" }
    if ($v -eq 0)  { return New-State "ok" "SystemResponsiveness = 0 (sin reserva para tareas de fondo)" }
    if ($v -eq 20) { return New-State "no" "SystemResponsiveness = 20 (valor por defecto)" }
    return New-State "other" "SystemResponsiveness = $v (valor personalizado)"
}

function Invoke-GamesTask {
    param([bool]$Apply)
    $p = "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile\Tasks\Games"
    if (-not (Test-Path $p)) { New-Item -Path $p -Force | Out-Null }
    Set-ItemProperty -Path $p -Name "GPU Priority" -Value 8 -Type DWord -Force
    if ($Apply) {
        Set-ItemProperty -Path $p -Name "Priority" -Value 6 -Type DWord -Force
        Set-ItemProperty -Path $p -Name "Scheduling Category" -Value "High"   -Type String -Force
        Set-ItemProperty -Path $p -Name "SFIO Priority"       -Value "High"   -Type String -Force
    } else {
        Set-ItemProperty -Path $p -Name "Priority" -Value 2 -Type DWord -Force
        Set-ItemProperty -Path $p -Name "Scheduling Category" -Value "Medium" -Type String -Force
        Set-ItemProperty -Path $p -Name "SFIO Priority"       -Value "Normal" -Type String -Force
    }
}
function Test-GamesTask {
    $p = "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile\Tasks\Games"
    if (-not (Test-Path $p)) { return New-State "no" "La tarea MMCSS 'Games' no existe en el registro" }
    $pri = Get-Reg $p "Priority"; $cat = Get-Reg $p "Scheduling Category"; $sfio = Get-Reg $p "SFIO Priority"
    $d = "Priority=$pri  Scheduling=$cat  SFIO=$sfio"
    if ($pri -eq 6 -and $cat -eq "High" -and $sfio -eq "High") { return New-State "ok" "Tarea Games priorizada. $d" }
    if ($pri -eq 6 -or $cat -eq "High" -or $sfio -eq "High")   { return New-State "partial" "Solo algunos valores subidos. $d" }
    return New-State "no" "Valores por defecto de Windows. $d"
}

function Invoke-PowerThrottling {
    param([bool]$Apply)
    $p = "HKLM:\SYSTEM\CurrentControlSet\Control\Power\PowerThrottling"
    if (-not (Test-Path $p)) { New-Item -Path $p -Force | Out-Null }
    $val = if ($Apply) { 1 } else { 0 }
    Set-ItemProperty -Path $p -Name "PowerThrottlingOff" -Value $val -Type DWord -Force
}
function Test-PowerThrottling {
    $v = Get-Reg "HKLM:\SYSTEM\CurrentControlSet\Control\Power\PowerThrottling" "PowerThrottlingOff"
    if ($v -eq 1) { return New-State "ok" "PowerThrottlingOff = 1 (Windows no frena procesos en segundo plano)" }
    if ($null -eq $v) { return New-State "no" "No definido: el throttling de energia esta activo" }
    return New-State "no" "PowerThrottlingOff = $v (throttling activo)"
}

$USB_SUBGROUP = "2a737441-1930-4402-8d77-b2bebba308a3"
$USB_SETTING  = "48e6b7a6-50f5-4782-a5d4-53bb8f07e226"

function Invoke-UsbSuspend {
    param([bool]$Apply)
    $val = if ($Apply) { 0 } else { 1 }
    powercfg /SETACVALUEINDEX SCHEME_CURRENT $USB_SUBGROUP $USB_SETTING $val | Out-Null
    powercfg /SETDCVALUEINDEX SCHEME_CURRENT $USB_SUBGROUP $USB_SETTING $val | Out-Null
    powercfg /SETACTIVE SCHEME_CURRENT | Out-Null
}
function Test-UsbSuspend {
    try {
        $out = (powercfg /QUERY SCHEME_CURRENT $USB_SUBGROUP $USB_SETTING) -join "`n"
        $m = [regex]::Matches($out, '0x([0-9a-fA-F]{8})')
        if ($m.Count -lt 2) { return New-State "na" "No se pudo leer el valor desde powercfg" }
        $ac = [convert]::ToInt32($m[$m.Count-2].Groups[1].Value, 16)
        if ($ac -eq 0) { return New-State "ok" "Suspension selectiva USB desactivada en el plan activo" }
        return New-State "no" "Suspension selectiva USB ACTIVA (indice $ac). Puede causar micro-cortes del mouse."
    } catch { return New-State "na" "No se pudo consultar powercfg" }
}

function Invoke-Hibernate {
    param([bool]$Apply)
    if ($Apply) { powercfg /hibernate off | Out-Null } else { powercfg /hibernate on | Out-Null }
}
function Test-Hibernate {
    $h = Get-Reg "HKLM:\SYSTEM\CurrentControlSet\Control\Power" "HibernateEnabled"
    $f = Get-Reg "HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Power" "HiberbootEnabled"
    $d = "HibernateEnabled=$h  HiberbootEnabled(Fast Startup)=$f"
    if ($h -eq 0) { return New-State "ok" "Hibernacion y Fast Startup desactivados. $d" }
    if ($f -eq 0) { return New-State "partial" "Fast Startup off pero hibernacion sigue activa. $d" }
    return New-State "no" "Hibernacion activa. $d"
}

function Invoke-ServiceToggle {
    param([bool]$Apply, [string]$Name, [string]$RevertStart = "Automatic")
    if ($Apply) {
        Stop-Service -Name $Name -Force -ErrorAction SilentlyContinue
        Set-Service  -Name $Name -StartupType Disabled -ErrorAction SilentlyContinue
    } else {
        Set-Service  -Name $Name -StartupType $RevertStart -ErrorAction SilentlyContinue
        Start-Service -Name $Name -ErrorAction SilentlyContinue
    }
}
function Test-ServiceDisabled {
    param([string]$Name, [string]$Friendly)
    try {
        $svc = Get-Service -Name $Name -ErrorAction Stop
        $start = (Get-CimInstance Win32_Service -Filter "Name='$Name'" -ErrorAction SilentlyContinue).StartMode
        $d = "${Friendly}: estado $($svc.Status), inicio $start"
        if ($start -eq "Disabled") { return New-State "ok" $d }
        return New-State "no" $d
    } catch { return New-State "na" "El servicio $Name no existe en este Windows" }
}

function Invoke-Ntfs {
    param([bool]$Apply)
    $v = if ($Apply) { 1 } else { 0 }
    fsutil behavior set disablelastaccess $v | Out-Null
    fsutil behavior set disable8dot3 $v | Out-Null
}
function Test-Ntfs {
    try {
        $la = (fsutil behavior query disablelastaccess) -join " "
        $sn = (fsutil behavior query disable8dot3) -join " "
        $laV = [int]([regex]::Match($la, '=\s*(\d)').Groups[1].Value)
        $snV = [int]([regex]::Match($sn, '=\s*(\d)').Groups[1].Value)
        $laOff = ($laV % 2) -eq 1
        $d = "disablelastaccess=$laV  disable8dot3=$snV"
        if ($laOff -and $snV -eq 1) { return New-State "ok" "Marcas de ultimo acceso y nombres 8.3 desactivados. $d" }
        if ($laOff -or  $snV -eq 1) { return New-State "partial" "Solo uno de los dos aplicado. $d" }
        return New-State "no" "Ambos activos (valores por defecto). $d"
    } catch { return New-State "na" "No se pudo consultar fsutil" }
}

# --------------------------------------------------------------------------
# Informacion del sistema, separada por tema
# --------------------------------------------------------------------------


# --------------------------------------------------------------------------
# Windows Defender: escalera de opciones, de lo seguro a lo riesgoso
# --------------------------------------------------------------------------

function Get-DefenderInfo {
    $o = New-Object System.Collections.Generic.List[string]
    $o.Add("== Proteccion contra manipulaciones (Tamper Protection) ==")
    $tp = Get-Reg "HKLM:\SOFTWARE\Microsoft\Windows Defender\Features" "TamperProtection"
    if ($tp -eq 5) {
        $o.Add("[!]     ACTIVA. Mientras este encendida, cualquier intento de apagar la proteccion")
        $o.Add("        en tiempo real por script FALLA EN SILENCIO: parece que funciono y no.")
        $o.Add("        Para apagarla: Seguridad de Windows > Proteccion antivirus y contra amenazas >")
        $o.Add("        Administrar la configuracion > Proteccion contra manipulaciones. Es a mano, a proposito.")
    } elseif ($tp -eq 4 -or $tp -eq 0) {
        $o.Add("[OK]    Desactivada. Los cambios por script si van a aplicarse.")
    } else {
        $o.Add("[?]     Valor $tp, no se pudo interpretar.")
    }

    $o.Add("")
    $o.Add("== Estado actual de Defender ==")
    try {
        $mp = Get-MpComputerStatus -ErrorAction Stop
        if ($mp.RealTimeProtectionEnabled) { $o.Add("[OK]    Proteccion en tiempo real: ACTIVA") }
        else { $o.Add("[!]     Proteccion en tiempo real: APAGADA") }
        if ($mp.BehaviorMonitorEnabled) { $o.Add("        Monitor de comportamiento: activo") }
        else { $o.Add("[!]     Monitor de comportamiento: apagado") }
        $o.Add("        Version de firmas: $($mp.AntivirusSignatureVersion)")
        if ($mp.AntivirusSignatureLastUpdated) { $o.Add("        Firmas actualizadas el: $($mp.AntivirusSignatureLastUpdated)") }
        if ($mp.QuickScanEndTime) { $o.Add("        Ultimo analisis rapido: $($mp.QuickScanEndTime)") }
    } catch { $o.Add("[?]     No se pudo consultar Get-MpComputerStatus (puede haber otro antivirus instalado)") }

    $o.Add("")
    $o.Add("== Nube y envio de muestras ==")
    try {
        $pr = Get-MpPreference -ErrorAction Stop
        $maps = switch ($pr.MAPSReporting) { 0 {"Desactivado"} 1 {"Basico"} 2 {"Avanzado"} default {"$($pr.MAPSReporting)"} }
        $subm = switch ($pr.SubmitSamplesConsent) { 0 {"Preguntar siempre"} 1 {"Enviar muestras seguras automaticamente"} 2 {"Nunca enviar"} 3 {"Enviar todas automaticamente"} default {"$($pr.SubmitSamplesConsent)"} }
        $o.Add("        Proteccion en la nube (MAPS): $maps")
        $o.Add("        Envio de muestras: $subm")
        if ($pr.MAPSReporting -eq 0 -and $pr.SubmitSamplesConsent -eq 2) { $o.Add("[OK]    Ya estan al minimo.") }

        $o.Add("")
        $o.Add("== Exclusiones ==")
        $ep = @($pr.ExclusionPath)
        $epr = @($pr.ExclusionProcess)
        if ($ep.Count -eq 0 -and $epr.Count -eq 0) { $o.Add("        Sin exclusiones configuradas.") }
        foreach ($x in $ep)  { if ($x) { $o.Add("        [ruta]    $x") } }
        foreach ($x in $epr) { if ($x) { $o.Add("        [proceso] $x") } }
    } catch { $o.Add("[?]     No se pudo consultar Get-MpPreference") }

    $o.Add("")
    $o.Add("== Acceso directo de partida ==")
    $lnk = Join-Path ([Environment]::GetFolderPath("Desktop")) "Jugar CS2 (sin Defender).lnk"
    if (Test-Path $lnk) { $o.Add("[OK]    Creado en el escritorio.") }
    else { $o.Add("        No creado.") }

    return $o
}

function Get-CS2GameRoot {
    $cs2 = Get-CS2Path
    if (-not $cs2) { return $null }
    # ...\Counter-Strike Global Offensive\game\bin\win64\cs2.exe  ->  ...\Counter-Strike Global Offensive
    $d = Split-Path $cs2            # win64
    $d = Split-Path $d              # bin
    $d = Split-Path $d              # game
    $d = Split-Path $d              # Counter-Strike Global Offensive
    return $d
}

function Invoke-DefenderExclusions {
    param([bool]$Apply)
    $root = Get-CS2GameRoot
    if ($Apply) {
        if ($root) { Add-MpPreference -ExclusionPath $root -ErrorAction SilentlyContinue }
        Add-MpPreference -ExclusionProcess "cs2.exe"   -ErrorAction SilentlyContinue
        Add-MpPreference -ExclusionProcess "steam.exe" -ErrorAction SilentlyContinue
    } else {
        if ($root) { Remove-MpPreference -ExclusionPath $root -ErrorAction SilentlyContinue }
        Remove-MpPreference -ExclusionProcess "cs2.exe"   -ErrorAction SilentlyContinue
        Remove-MpPreference -ExclusionProcess "steam.exe" -ErrorAction SilentlyContinue
    }
}

function Invoke-DefenderCloud {
    param([bool]$Apply)
    if ($Apply) {
        Set-MpPreference -MAPSReporting 0 -ErrorAction SilentlyContinue
        Set-MpPreference -SubmitSamplesConsent 2 -ErrorAction SilentlyContinue
    } else {
        Set-MpPreference -MAPSReporting 2 -ErrorAction SilentlyContinue
        Set-MpPreference -SubmitSamplesConsent 1 -ErrorAction SilentlyContinue
    }
}

function Invoke-DefenderRealtime {
    param([bool]$Disable)
    Set-MpPreference -DisableRealtimeMonitoring $Disable -ErrorAction SilentlyContinue
    Start-Sleep -Milliseconds 800
    try { return (Get-MpComputerStatus).RealTimeProtectionEnabled } catch { return $null }
}

function New-GameLauncher {
    param([bool]$Apply)
    $lnk = Join-Path ([Environment]::GetFolderPath("Desktop")) "Jugar CS2 (sin Defender).lnk"
    $ps1 = Join-Path $StateDir "jugar-cs2.ps1"
    if (-not $Apply) {
        if (Test-Path $lnk) { Remove-Item $lnk -Force }
        if (Test-Path $ps1) { Remove-Item $ps1 -Force }
        return "Acceso directo y script eliminados."
    }
    $cs2 = Get-CS2Path
    if (-not $cs2) { return "ERROR: no encontre cs2.exe en ninguna biblioteca de Steam." }
    $cores = (Get-CimInstance Win32_ComputerSystem).NumberOfLogicalProcessors
    $mask = "{0:X}" -f (([int64]([math]::Pow(2, $cores) - 1)) -band (-bnot 3))

    $body = @'
# Generado por CS2 Tuning Kit. Apaga la proteccion en tiempo real,
# lanza CS2, espera a que lo cierres y la vuelve a encender.
$ErrorActionPreference = "SilentlyContinue"
$Host.UI.RawUI.WindowTitle = "CS2 - Defender se reactiva al cerrar el juego"

Write-Host "Apagando proteccion en tiempo real de Defender..." -ForegroundColor Yellow
Set-MpPreference -DisableRealtimeMonitoring $true
Start-Sleep -Seconds 1
if ((Get-MpComputerStatus).RealTimeProtectionEnabled) {
    Write-Host ""
    Write-Host "  NO SE PUDO APAGAR." -ForegroundColor Red
    Write-Host "  La Proteccion contra manipulaciones (Tamper Protection) sigue activa." -ForegroundColor Red
    Write-Host "  Apagala en: Seguridad de Windows > Proteccion antivirus y contra amenazas >" -ForegroundColor Red
    Write-Host "  Administrar la configuracion > Proteccion contra manipulaciones." -ForegroundColor Red
    Write-Host ""
    Write-Host "  El juego se va a lanzar igual, pero con Defender encendido." -ForegroundColor Yellow
    Start-Sleep -Seconds 6
} else {
    Write-Host "Listo. Defender en tiempo real APAGADO." -ForegroundColor Green
}

Write-Host "Lanzando CS2..." -ForegroundColor Cyan
Start-Process -FilePath "cmd.exe" -ArgumentList '/c start "CS2" /affinity __MASK__ "__CS2__" +fps_max 0 -nojoy -refresh 300'

Write-Host ""
Write-Host "NO CIERRES ESTA VENTANA." -ForegroundColor Yellow
Write-Host "Queda esperando a que salgas de CS2 para reactivar Defender." -ForegroundColor Yellow

Start-Sleep -Seconds 25
while (Get-Process -Name cs2 -ErrorAction SilentlyContinue) { Start-Sleep -Seconds 5 }

Set-MpPreference -DisableRealtimeMonitoring $false
Start-Sleep -Seconds 1
if ((Get-MpComputerStatus).RealTimeProtectionEnabled) {
    Write-Host "Defender reactivado correctamente." -ForegroundColor Green
} else {
    Write-Host "AVISO: no pude confirmar la reactivacion. Revisalo a mano." -ForegroundColor Red
    Start-Sleep -Seconds 10
}
Start-Sleep -Seconds 4
'@
    $body = $body.Replace("__MASK__", $mask).Replace("__CS2__", $cs2)
    Set-Content -Path $ps1 -Value $body -Encoding UTF8

    $wsh = New-Object -ComObject WScript.Shell
    $sc = $wsh.CreateShortcut($lnk)
    $sc.TargetPath = "$env:WINDIR\System32\WindowsPowerShell\v1.0\powershell.exe"
    $sc.Arguments = "-NoProfile -ExecutionPolicy Bypass -File `"$ps1`""
    $sc.WorkingDirectory = $StateDir
    $sc.IconLocation = "$cs2,0"
    $sc.Description = "Lanza CS2 con Defender apagado y lo reactiva al cerrar"
    $sc.Save()

    # marcar el .lnk para que pida elevacion (UAC)
    try {
        $b = [System.IO.File]::ReadAllBytes($lnk)
        $b[0x15] = $b[0x15] -bor 0x20
        [System.IO.File]::WriteAllBytes($lnk, $b)
    } catch { }

    return "Creado: $lnk"
}


# --------------------------------------------------------------------------
# Steam y CS2: rutas, config, opciones de lanzamiento, prioridad
# --------------------------------------------------------------------------

function Get-SteamPath {
    $p = Get-Reg "HKCU:\Software\Valve\Steam" "SteamPath"
    if (-not $p) { $p = Get-Reg "HKLM:\SOFTWARE\WOW6432Node\Valve\Steam" "InstallPath" }
    if (-not $p) { $p = Get-Reg "HKLM:\SOFTWARE\Valve\Steam" "InstallPath" }
    if ($p) { return ($p -replace '/', '\') }
    $fallback = "C:\Program Files (x86)\Steam"
    if (Test-Path $fallback) { return $fallback }
    return $null
}

function Get-SteamAccountDirs {
    $s = Get-SteamPath
    if (-not $s) { return @() }
    $ud = Join-Path $s "userdata"
    if (-not (Test-Path $ud)) { return @() }
    return @(Get-ChildItem $ud -Directory -ErrorAction SilentlyContinue | Where-Object { $_.Name -match '^\d+$' -and $_.Name -ne '0' })
}

function Get-CS2CfgDirs {
    $out = @()
    foreach ($acc in (Get-SteamAccountDirs)) {
        $cfg = Join-Path $acc.FullName "730\local\cfg"
        if (Test-Path $cfg) { $out += [pscustomobject]@{ AccountId = $acc.Name; Path = $cfg } }
    }
    return $out
}

function Get-CS2LaunchOptions {
    # Lee localconfig.vdf de cada cuenta y saca el bloque "730"
    $res = @()
    foreach ($acc in (Get-SteamAccountDirs)) {
        $vdf = Join-Path $acc.FullName "config\localconfig.vdf"
        if (-not (Test-Path $vdf)) { continue }
        try {
            $raw = Get-Content $vdf -Raw -ErrorAction Stop
            $idx = $raw.IndexOf('"730"')
            if ($idx -lt 0) { continue }
            $chunk = $raw.Substring($idx, [Math]::Min(6000, $raw.Length - $idx))
            $m = [regex]::Match($chunk, '"LaunchOptions"\s*"([^"]*)"')
            $opts = if ($m.Success) { $m.Groups[1].Value } else { "" }
            $res += [pscustomobject]@{ AccountId = $acc.Name; Options = $opts; Found = $m.Success }
        } catch { }
    }
    return $res
}

function Invoke-CS2Priority {
    param([bool]$Apply)
    $p = "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options\cs2.exe\PerfOptions"
    if ($Apply) {
        if (-not (Test-Path $p)) { New-Item -Path $p -Force | Out-Null }
        Set-ItemProperty -Path $p -Name "CpuPriorityClass" -Value 3 -Type DWord -Force
    } else {
        Remove-ItemProperty -Path $p -Name "CpuPriorityClass" -ErrorAction SilentlyContinue
    }
}
function Test-CS2Priority {
    $p = "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options\cs2.exe\PerfOptions"
    $v = Get-Reg $p "CpuPriorityClass"
    if ($null -eq $v) { return New-State "no" "Sin entrada IFEO: CS2 arranca en prioridad Normal" }
    $nombre = switch ($v) { 1 {"Idle"} 2 {"Normal"} 3 {"High"} 4 {"RealTime"} 5 {"Below Normal"} 6 {"Above Normal"} default {"desconocido ($v)"} }
    if ($v -eq 3) { return New-State "ok" "CpuPriorityClass = 3 (High). Equivale a -high, no necesitas las dos." }
    if ($v -eq 4) { return New-State "other" "CpuPriorityClass = 4 (RealTime). PELIGROSO: puede congelar el sistema. Bajalo a 3." }
    return New-State "other" "CpuPriorityClass = $v ($nombre)" }

function Backup-CS2Config {
    $dirs = Get-CS2CfgDirs
    if ($dirs.Count -eq 0) { return "No encontre ninguna carpeta de configuracion de CS2 en userdata de Steam." }
    $dest = Join-Path ([Environment]::GetFolderPath("Desktop")) ("CS2-config-" + (Get-Date -Format "yyyyMMdd-HHmm"))
    New-Item -Path $dest -ItemType Directory -Force | Out-Null
    $n = 0
    foreach ($d in $dirs) {
        $sub = Join-Path $dest ("cuenta_" + $d.AccountId)
        New-Item -Path $sub -ItemType Directory -Force | Out-Null
        Copy-Item -Path (Join-Path $d.Path "*") -Destination $sub -Recurse -Force -ErrorAction SilentlyContinue
        $n++
    }
    # tambien el autoexec si existe en la carpeta del juego
    $root = Get-CS2GameRoot
    if ($root) {
        $gcfg = Join-Path $root "game\csgo\cfg"
        if (Test-Path $gcfg) {
            $sub = Join-Path $dest "juego_cfg"
            New-Item -Path $sub -ItemType Directory -Force | Out-Null
            Copy-Item -Path (Join-Path $gcfg "*.cfg") -Destination $sub -Force -ErrorAction SilentlyContinue
        }
    }
    # y las opciones de lanzamiento en texto plano
    $txt = New-Object System.Text.StringBuilder
    [void]$txt.AppendLine("Opciones de lanzamiento de CS2 detectadas  -  " + (Get-Date -Format "yyyy-MM-dd HH:mm"))
    foreach ($lo in (Get-CS2LaunchOptions)) {
        [void]$txt.AppendLine("Cuenta $($lo.AccountId): $($lo.Options)")
    }
    Set-Content -Path (Join-Path $dest "launch_options.txt") -Value $txt.ToString() -Encoding UTF8
    return "Respaldo de $n cuenta(s) en: $dest"
}

function Get-CS2Info {
    $o = New-Object System.Collections.Generic.List[string]

    $o.Add("== Steam ==")
    $sp = Get-SteamPath
    if ($sp) { $o.Add("[OK]    Steam en: $sp") } else { $o.Add("[FALTA] No encontre la instalacion de Steam") }
    $accs = Get-SteamAccountDirs
    $o.Add("        Cuentas en userdata: $($accs.Count)")
    foreach ($a in $accs) { $o.Add("          ID $($a.Name)") }

    $o.Add("")
    $o.Add("== CS2 ==")
    $cs2 = Get-CS2Path
    if ($cs2) {
        $o.Add("[OK]    cs2.exe en:")
        $o.Add("        $cs2")
        try {
            $fi = Get-Item $cs2
            $o.Add("        Modificado: $($fi.LastWriteTime.ToString('yyyy-MM-dd HH:mm'))  ($([math]::Round($fi.Length/1MB,1)) MB)")
        } catch { }
    } else {
        $o.Add("[FALTA] No encontre cs2.exe en ninguna biblioteca de Steam")
    }

    $o.Add("")
    $o.Add("== Opciones de lanzamiento detectadas ==")
    $los = Get-CS2LaunchOptions
    if ($los.Count -eq 0) {
        $o.Add("[?]     No pude leer localconfig.vdf. Cierra Steam y vuelve a refrescar.")
    } else {
        foreach ($lo in $los) {
            if ($lo.Options -eq "") { $o.Add("        Cuenta $($lo.AccountId): (vacias)") }
            else {
                $o.Add("        Cuenta $($lo.AccountId):")
                $o.Add("          $($lo.Options)")
                foreach ($tok in ($lo.Options -split '\s+')) {
                    switch -Regex ($tok) {
                        '^-high$'       { $o.Add("[!]       -high : redundante si ya tienes la prioridad IFEO en High") }
                        '^-novid$'      { $o.Add("[!]       -novid : herencia de CS:GO. CS2 no tiene video de intro, no hace nada.") }
                        '^-heapsize'    { $o.Add("[!]       -heapsize : muerta hace anios, el motor ignora el valor") }
                        '^-d3d9ex$'     { $o.Add("[!]       -d3d9ex : de CS:GO. CS2 es Source 2, no existe.") }
                        '^-threads$'    { $o.Add("[!]       -threads : el motor reparte mejor solo. Suele empeorar." ) }
                        '^-USEALLAVAILABLECORES$' { $o.Add("[!]       -USEALLAVAILABLECORES : es de Unreal Engine, no de Source. No hace nada.") }
                        '^-nojoy$'      { $o.Add("          -nojoy : inofensiva, beneficio practicamente nulo en CS2") }
                        '^-refresh$'    { $o.Add("          -refresh : correcta, revisa que el numero sea tu Hz real") }
                    }
                }
            }
        }
    }

    $o.Add("")
    $o.Add("== Prioridad del proceso (IFEO) ==")
    $st = Test-CS2Priority
    $pre = if ($st.Code -eq "ok") { "[OK]   " } elseif ($st.Code -eq "other") { "[!]    " } else { "       " }
    $o.Add("$pre $($st.Detail)")

    $o.Add("")
    $o.Add("== Archivos de configuracion ==")
    $dirs = Get-CS2CfgDirs
    if ($dirs.Count -eq 0) { $o.Add("[?]     No encontre carpetas 730\local\cfg en userdata") }
    foreach ($d in $dirs) {
        $o.Add("        Cuenta $($d.AccountId):")
        $o.Add("          $($d.Path)")
        foreach ($f in @(Get-ChildItem $d.Path -File -ErrorAction SilentlyContinue | Sort-Object Name)) {
            $etiqueta = switch -Wildcard ($f.Name) {
                "*user_convars*" { "  <- TODOS tus comandos cambiados del default" }
                "*user_keys*"    { "  <- tus binds" }
                "*video*"        { "  <- settings graficos" }
                default          { "" }
            }
            $o.Add("            $($f.Name)  ($([math]::Round($f.Length/1KB,1)) KB, $($f.LastWriteTime.ToString('yyyy-MM-dd')))$etiqueta")
        }
    }

    $root = Get-CS2GameRoot
    if ($root) {
        $gcfg = Join-Path $root "game\csgo\cfg"
        $auto = Join-Path $gcfg "autoexec.cfg"
        $o.Add("")
        $o.Add("== autoexec ==")
        if (Test-Path $auto) {
            $o.Add("[OK]    Existe: $auto")
            $o.Add("        Recuerda que en CS2 necesita +exec autoexec en las opciones de lanzamiento para ejecutarse de forma confiable.")
        } else {
            $o.Add("        No existe. Si lo creas, va en: $gcfg")
        }
    }

    return $o
}

function Get-FaceitChecks {
    $o = New-Object System.Collections.Generic.List[string]
    $o.Add("== Requisitos de seguridad que lista FACEIT Anti-cheat ==")
    try {
        if (Confirm-SecureBootUEFI -ErrorAction Stop) { $o.Add("[OK]    Secure Boot activado") }
        else { $o.Add("[FALTA] Secure Boot DESACTIVADO -> activalo en BIOS (UEFI/GPT, sin CSM)") }
    } catch { $o.Add("[?]     Secure Boot: no se pudo leer (posible arranque legacy/CSM o disco MBR)") }
    try {
        $tpm = Get-Tpm -ErrorAction Stop
        if ($tpm.TpmPresent -and $tpm.TpmReady) { $o.Add("[OK]    TPM 2.0 presente y listo") }
        elseif ($tpm.TpmPresent) { $o.Add("[FALTA] TPM presente pero no listo -> revisa fTPM en BIOS") }
        else { $o.Add("[FALTA] TPM no detectado -> activa fTPM / AMD PSP fTPM en BIOS") }
    } catch { $o.Add("[?]     TPM: no se pudo consultar") }
    try {
        $dg = Get-CimInstance -Namespace "root\Microsoft\Windows\DeviceGuard" -ClassName Win32_DeviceGuard -ErrorAction Stop
        if ($dg.SecurityServicesRunning -contains 2) { $o.Add("[OK]    HVCI / Integridad de memoria ACTIVA") }
        else { $o.Add("[FALTA] HVCI inactiva -> Seguridad de Windows > Aislamiento del nucleo") }
        if ($dg.AvailableSecurityProperties -contains 3) { $o.Add("[OK]    Proteccion DMA disponible (indicio de IOMMU activo)") }
        else { $o.Add("[?]     Proteccion DMA no reportada -> revisa SVM + IOMMU en BIOS") }
    } catch { $o.Add("[?]     DeviceGuard: no se pudo consultar") }
    try {
        $cpu = Get-CimInstance Win32_Processor -ErrorAction Stop | Select-Object -First 1
        if ($cpu.VirtualizationFirmwareEnabled) { $o.Add("[OK]    Virtualizacion (SVM) habilitada en firmware") }
        else { $o.Add("[FALTA] SVM deshabilitado -> FACEIT pide IOMMU, que depende de SVM") }
    } catch { }
    try {
        $mp = Get-MpComputerStatus -ErrorAction Stop
        if ($mp.RealTimeProtectionEnabled) { $o.Add("[OK]    Defender en tiempo real activo") }
        else { $o.Add("[FALTA] Defender en tiempo real APAGADO") }
        if ($mp.AntivirusSignatureLastUpdated) { $o.Add("        Firmas de Defender actualizadas el $($mp.AntivirusSignatureLastUpdated)") }
    } catch { $o.Add("[?]     Defender: no se pudo consultar (puede haber otro antivirus)") }
    return $o
}

function Get-WindowsUpdateInfo {
    $o = New-Object System.Collections.Generic.List[string]
    $o.Add("== Windows Update ==")
    try {
        $os = Get-CimInstance Win32_OperatingSystem
        $ubr = Get-Reg "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion" "UBR"
        $o.Add("        $($os.Caption) build $($os.BuildNumber).$ubr")
    } catch { }
    try {
        $svc = Get-Service -Name wuauserv -ErrorAction Stop
        $start = (Get-CimInstance Win32_Service -Filter "Name='wuauserv'").StartMode
        if ($start -eq "Disabled") { $o.Add("[FALTA] El servicio de Windows Update esta DESHABILITADO. FACEIT pide parches de seguridad al dia.") }
        else { $o.Add("[OK]    Servicio Windows Update: inicio $start, estado $($svc.Status)") }
    } catch { $o.Add("[?]     No se pudo consultar el servicio wuauserv") }
    try {
        $last = Get-Reg "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\WindowsUpdate\Auto Update\Results\Install" "LastSuccessTime"
        if ($last) { $o.Add("        Ultima instalacion correcta: $last") }
    } catch { }
    try {
        $hf = Get-HotFix -ErrorAction Stop | Sort-Object InstalledOn -Descending | Select-Object -First 4
        if ($hf) {
            $o.Add("        Ultimos parches instalados:")
            foreach ($h in $hf) {
                $fecha = if ($h.InstalledOn) { $h.InstalledOn.ToString("yyyy-MM-dd") } else { "fecha desconocida" }
                $o.Add("          $($h.HotFixID)   $fecha")
            }
        }
    } catch { }
    $pend = @()
    if (Test-Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\WindowsUpdate\Auto Update\RebootRequired") { $pend += "Windows Update" }
    if (Test-Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Component Based Servicing\RebootPending") { $pend += "Component Based Servicing" }
    if ($pend.Count -gt 0) { $o.Add("[!]     REINICIO PENDIENTE por: $($pend -join ', ')") }
    else { $o.Add("[OK]    Sin reinicio pendiente") }
    return $o
}

function Get-SystemInfo {
    $o = New-Object System.Collections.Generic.List[string]
    $o.Add("== Equipo ==")
    try {
        $cs   = Get-CimInstance Win32_ComputerSystem
        $os   = Get-CimInstance Win32_OperatingSystem
        $cpu  = Get-CimInstance Win32_Processor | Select-Object -First 1
        $bb   = Get-CimInstance Win32_BaseBoard
        $bios = Get-CimInstance Win32_BIOS
        $o.Add("        Nombre del equipo : $($cs.Name)")
        $o.Add("        CPU               : $($cpu.Name.Trim())")
        $o.Add("        Nucleos / hilos   : $($cpu.NumberOfCores)c / $($cpu.NumberOfLogicalProcessors)t")
        $o.Add("        Placa madre       : $($bb.Manufacturer) $($bb.Product)")
        $o.Add("        BIOS              : $($bios.SMBIOSBIOSVersion)")
        $o.Add("        Sistema operativo : $($os.Caption) build $($os.BuildNumber)")
        $up = (Get-Date) - $os.LastBootUpTime
        $o.Add("        Encendido hace    : $([math]::Floor($up.TotalHours))h $($up.Minutes)m")
    } catch { }
    try {
        $o.Add("")
        $o.Add("== Adaptadores de video ==")
        Get-CimInstance Win32_VideoController | ForEach-Object {
            $tag = if ($_.Name -match "NVIDIA|GeForce|RTX") { "[DEDICADA]" }
                   elseif ($_.Name -match "Radeon\(TM\) Graphics|AMD Radeon Graphics") { "[iGPU]    " }
                   else { "[   ?    ]" }
            $o.Add("$tag $($_.Name)")
            $o.Add("           driver $($_.DriverVersion)")
            if ($_.CurrentHorizontalResolution) {
                $hz = if ($_.CurrentRefreshRate) { "$($_.CurrentRefreshRate) Hz" } else { "?" }
                $o.Add("           salida activa: $($_.CurrentHorizontalResolution)x$($_.CurrentVerticalResolution) @ $hz")
            }
        }
        $o.Add("        Si tus monitores cuelgan de la iGPU, estan enchufados a la placa y no a la tarjeta dedicada.")
    } catch { }
    try {
        $o.Add("")
        $o.Add("== Memoria ==")
        $mods = @(Get-CimInstance Win32_PhysicalMemory)
        $i = 0
        foreach ($m in $mods) {
            $i++
            $cap = [math]::Round($m.Capacity / 1GB)
            $o.Add("        Modulo $i : ${cap}GB @ $($m.ConfiguredClockSpeed) MT/s (max $($m.Speed))  slot $($m.DeviceLocator)")
        }
        $total = [math]::Round((($mods | Measure-Object -Property Capacity -Sum).Sum) / 1GB)
        $o.Add("        Config: $($mods.Count) modulos, $total GB totales")
        if (@($mods | Where-Object { $_.ConfiguredClockSpeed -lt 5000 }).Count -gt 0) {
            $o.Add("[!]     Algun modulo corre bajo 5000 MT/s -> EXPO/XMP NO esta aplicado")
        } else { $o.Add("[OK]    EXPO/XMP aplicado correctamente") }
    } catch { }
    try {
        $o.Add("")
        $o.Add("== Almacenamiento ==")
        Get-CimInstance Win32_DiskDrive | ForEach-Object {
            $gb = [math]::Round($_.Size / 1GB)
            $o.Add("        $($_.Model)  -  ${gb} GB  -  $($_.InterfaceType)")
        }
    } catch { }
    try {
        $o.Add("")
        $o.Add("== Energia ==")
        $o.Add("        " + ((powercfg /getactivescheme) -join "").Trim())
    } catch { }
    return $o
}

function Get-FaceitStatus {
    $o = New-Object System.Collections.Generic.List[string]
    foreach ($l in (Get-FaceitChecks))      { $o.Add($l) }
    $o.Add("")
    foreach ($l in (Get-WindowsUpdateInfo)) { $o.Add($l) }
    $o.Add("")
    foreach ($l in (Get-SystemInfo))        { $o.Add($l) }
    return $o
}

# ===========================================================================
# Datos: tweaks
# ===========================================================================
$tweaks = @(
    @{ Id="power";  Name="Plan de energia: Maximo rendimiento"
       Desc="Evita core parking y bajadas de frecuencia."
       Impact="Medio"; Fn={ param($a) Invoke-PowerPlan -Apply $a }; Test={ Test-PowerPlan } }

    @{ Id="mouse";  Name="Desactivar aceleracion del mouse"
       Desc="Quita 'precision mejorada del puntero'. Es lo mas importante de toda la lista para consistencia de aim."
       Impact="Alto"; Fn={ param($a) Invoke-MouseAccel -Apply $a }; Test={ Test-MouseAccel } }

    @{ Id="dvr";    Name="Desactivar Game Bar y grabacion en segundo plano"
       Desc="GameDVR graba constantemente un buffer en segundo plano. Apagarlo ayuda a los 1% lows."
       Impact="Medio"; Fn={ param($a) Invoke-GameDVR -Apply $a }; Test={ Test-GameDVR } }

    @{ Id="gmode";  Name="Activar Game Mode de Windows"
       Desc="En Win11 conviene dejarlo ENCENDIDO. En el repo, apagarlo dio 831 FPS contra 821 de la instalacion limpia: ruido estadistico."
       Impact="Bajo"; Fn={ param($a) Invoke-GameMode -Apply $a }; Test={ Test-GameMode } }

    @{ Id="hags";   Name="Activar HAGS (planificacion GPU por hardware)"
       Desc="REQUIERE REINICIO. El efecto depende del driver y del juego. Mide antes y despues con CapFrameX antes de dejarlo."
       Impact="Variable"; Fn={ param($a) Invoke-HAGS -Apply $a }; Test={ Test-HAGS } }

    @{ Id="nagle";  Name="Desactivar algoritmo de Nagle"
       Desc="Deja de agrupar paquetes chicos. No sube FPS, puede mejorar la sensacion del netcode."
       Impact="Bajo"; Fn={ param($a) Invoke-Nagle -Apply $a }; Test={ Test-Nagle } }

    @{ Id="netthr"; Name="Quitar limite de throttling de red multimedia"
       Desc="Windows limita los paquetes de red mientras hay audio/video activo. Esto lo desactiva."
       Impact="Bajo"; Fn={ param($a) Invoke-NetworkThrottling -Apply $a }; Test={ Test-NetworkThrottling } }

    @{ Id="prio";   Name="Win32PrioritySeparation = 0x26"
       Desc="Da mas quantum de CPU al proceso en primer plano. Tweak discutido: hay gente que reporta mas stutter. Mide."
       Impact="Bajo"; Fn={ param($a) Invoke-PrioritySeparation -Apply $a }; Test={ Test-PrioritySeparation } }

    @{ Id="telem";  Name="Desactivar servicio de telemetria (DiagTrack)"
       Desc="Impacto real en FPS: practicamente cero. Esta aqui por privacidad, no por rendimiento."
       Impact="Marginal"; Fn={ param($a) Invoke-Telemetry -Apply $a }; Test={ Test-Telemetry } }

    @{ Id="visual"; Name="Efectos visuales: mejor rendimiento"
       Desc="Deja Windows con aspecto de Windows 2000 y en CS2 no cambia nada. Incluido solo por completitud."
       Impact="Nulo en CS2"; Fn={ param($a) Invoke-VisualEffects -Apply $a }; Test={ Test-VisualEffects } }

    @{ Id="affin";  Name="Acceso directo 'CS2 sin Core 0'"
       Desc="Crea un .lnk en el escritorio que lanza CS2 excluyendo los dos hilos del core 0. Steam debe estar abierto. No siempre gana: mide."
       Impact="Medio"; Fn={ param($a) Invoke-CS2AffinityShortcut -Apply $a }; Test={ Test-CS2Affinity } }

    @{ Id="mmcss";  Name="MMCSS: quitar reserva de CPU para tareas de fondo"
       Desc="SystemResponsiveness pasa de 20 a 0. Windows deja de reservar 20% de CPU a servicios multimedia de fondo."
       Impact="Medio"; Fn={ param($a) Invoke-SystemResponsiveness -Apply $a }; Test={ Test-SystemResponsiveness } }

    @{ Id="games";  Name="MMCSS: priorizar la tarea 'Games'"
       Desc="Sube Priority a 6, Scheduling a High y SFIO a High para los procesos que se registran como juego."
       Impact="Medio"; Fn={ param($a) Invoke-GamesTask -Apply $a }; Test={ Test-GamesTask } }

    @{ Id="pthrot"; Name="Desactivar Power Throttling"
       Desc="Impide que Windows baje la frecuencia de procesos que considera de segundo plano. Util con CS2 en pantalla completa."
       Impact="Medio"; Fn={ param($a) Invoke-PowerThrottling -Apply $a }; Test={ Test-PowerThrottling } }

    @{ Id="usbsus"; Name="Desactivar suspension selectiva USB"
       Desc="Evita que Windows duerma los puertos USB. Es la causa tipica de micro-cortes del mouse o el teclado."
       Impact="Alto"; Fn={ param($a) Invoke-UsbSuspend -Apply $a }; Test={ Test-UsbSuspend } }

    @{ Id="hiber";  Name="Desactivar hibernacion y Fast Startup"
       Desc="Libera varios GB del disco y evita arranques 'sucios' donde el kernel queda cacheado. Pierdes la hibernacion."
       Impact="Bajo"; Fn={ param($a) Invoke-Hibernate -Apply $a }; Test={ Test-Hibernate } }

    @{ Id="sysmain"; Name="Desactivar SysMain (Superfetch)"
       Desc="En NVMe no aporta y genera lecturas de fondo. Si usas discos mecanicos, mejor dejalo."
       Impact="Bajo"; Fn={ param($a) Invoke-ServiceToggle -Apply $a -Name "SysMain" -RevertStart "Automatic" }; Test={ Test-ServiceDisabled -Name "SysMain" -Friendly "SysMain (Superfetch)" } }

    @{ Id="wer";    Name="Desactivar Windows Error Reporting"
       Desc="Deja de recolectar y enviar volcados de fallos. No afecta el visor de eventos."
       Impact="Marginal"; Fn={ param($a) Invoke-ServiceToggle -Apply $a -Name "WerSvc" -RevertStart "Manual" }; Test={ Test-ServiceDisabled -Name "WerSvc" -Friendly "Windows Error Reporting" } }

    @{ Id="ntfs";   Name="NTFS: sin marca de ultimo acceso ni nombres 8.3"
       Desc="Menos escrituras por cada archivo leido. Seguro salvo que corras software DOS muy antiguo."
       Impact="Bajo"; Fn={ param($a) Invoke-Ntfs -Apply $a }; Test={ Test-Ntfs } }

    @{ Id="spool";  Name="Desactivar cola de impresion (Spooler)"
       Desc="Solo si NO imprimes desde este PC. Reduce superficie de ataque y un servicio menos corriendo."
       Impact="Marginal"; Fn={ param($a) Invoke-ServiceToggle -Apply $a -Name "Spooler" -RevertStart "Automatic" }; Test={ Test-ServiceDisabled -Name "Spooler" -Friendly "Print Spooler" } }

    @{ Id="cs2prio"; Name="Prioridad High permanente para cs2.exe (IFEO)"
       Desc="Equivale a tu .reg y a -high, pero reversible y con deteccion. Lo aplica el cargador de Windows al crear el proceso, mas confiable que hacerlo desde el juego. Si usas esto, saca -high de las opciones de lanzamiento."
       Impact="Medio"; Fn={ param($a) Invoke-CS2Priority -Apply $a }; Test={ Test-CS2Priority } }
)
$recommended = @("power","mouse","dvr","gmode","usbsus","pthrot","mmcss","games")

# ===========================================================================
# Datos: guias (bloques renderizados con estilo)
# ===========================================================================
$guiaGPU = @(
    @{T="h1"; X="GPU: RTX 5070 Ti (ASUS PRIME OC 16GB)"}
    @{T="bad"; X="Lo incomodo primero: el OC de GPU no te va a dar FPS en CS2."}
    @{T="p";  X="A 1080p con un 7800X3D el cuello de botella es la CPU. En el repo de referencia, la carpeta '16. gpu oc 1' dio 1014 FPS promedio contra ~1020 de las pruebas vecinas sin OC. Es ruido."}
    @{T="p";  X="Lo que si sirve de esta seccion es el panel de NVIDIA y el undervolt. Si solo juegas CS2, saltate la parte de overclock."}

    @{T="h2"; X="A. Software"}
    @{T="li"; X="MSI Afterburner: el estandar. Necesitas una version con soporte Blackwell (RTX 50); si no detecta bien la tarjeta, busca la beta mas reciente en Guru3D."}
    @{T="li"; X="ASUS GPU Tweak III: es el software de tu propia marca y soporta la PRIME de fabrica. Alternativa si Afterburner falla."}
    @{T="warn"; X="No uses los dos a la vez: se pelean por el control del clock."}
    @{T="li"; X="Para medir: CapFrameX. Para estresar: 3DMark Steel Nomad o Port Royal. Furmark sirve para temperatura, no para validar estabilidad."}

    @{T="h2"; X="B. Panel de NVIDIA  (esto si importa para CS2)"}
    @{T="p";  X="Administrar configuracion 3D > Configuracion del programa > cs2.exe"}
    @{T="code"; X="Modo de baja latencia .............. Ultra
Administracion de energia .......... Prefiere rendimiento maximo
Sincronizacion vertical ............ Desactivada
Frecuencia de actualizacion ........ La mas alta disponible
Filtrado de texturas - Calidad ..... Alto rendimiento
Optimizacion de subprocesos ........ Activada
Escalado ........................... Sin escalado, realizado en GPU
Suavizado de contornos ............. Controlado por la aplicacion"}
    @{T="warn"; X="Si activas NVIDIA Reflex dentro de CS2, pon el modo de baja latencia en 'Activado' y no en 'Ultra': hacen lo mismo y se pisan."}
    @{T="h2"; X="B2. G-Sync: dos caminos validos"}
    @{T="li"; X="Sin cap (lo que tienes hoy): G-Sync off, VSync off, fps_max 0. Latencia minima bruta, pero con tearing y mas calor."}
    @{T="li"; X="Con cap: G-Sync on, VSync ON en el panel (NO en el juego), fps_max 297. Latencia un pelo mayor pero mucho mas estable y sin tearing."}
    @{T="p";  X="Con 300Hz y ~1000 FPS, G-Sync tal como lo tienes ahora no esta haciendo nada porque estas muy por sobre su rango."}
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
    @{T="li"; X="2. Core Clock: +25 MHz, test 20 min, repetir hasta que falle. Luego baja 50 MHz del ultimo estable. Blackwell suele dar +150 a +300."}
    @{T="li"; X="3. Memory Clock: +100 MHz por paso. La GDDR7 tiene correccion de errores, asi que NO veras artefactos: veras PERDIDA de rendimiento al pasarte. Hay que medir FPS en cada paso, no solo mirar si crashea."}
    @{T="li"; X="4. Curva de ventiladores personalizada. Con tu gabinete y la AIO de 360 tienes flujo de sobra."}
    @{T="p";  X="Un cuelgue del driver (pantalla negra que vuelve) no rompe nada. Si no marcaste 'aplicar al inicio', al reiniciar se pierde el OC."}
)

$guiaBIOS = @(
    @{T="h1"; X="BIOS / UEFI: 7800X3D + Colorful BATTLE-AX B650M PLUS V14"}
    @{T="warn"; X="Guia generica por ahora. Cuando mandes fotos de tu BIOS se puede reemplazar por una con las rutas exactas de tus menus."}
    @{T="ok"; X="Buena noticia: tu RAM es 2x16GB a 6000, la MISMA configuracion que el repo de referencia. Sus timings si son un punto de partida razonable para ti."}

    @{T="h2"; X="0. Antes de tocar nada"}
    @{T="li"; X="Anota o fotografia la configuracion actual completa."}
    @{T="li"; X="Ubica el reset de CMOS (jumper CLR_CMOS o pila 30s con la fuente desconectada). Lo vas a necesitar: tunear memoria significa que en algun momento NO va a bootear. Es normal."}
    @{T="li"; X="Actualiza la BIOS a la ultima estable del sitio de Colorful."}
    @{T="bad"; X="Critico para 7800X3D: las BIOS con AGESA previa a 1.0.0.7 tenian el bug de sobrevoltaje de SoC que quemo varios X3D en 2023. Verifica que tu version sea posterior y que el SoC quede bajo 1.30V."}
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
    @{T="ok"; X="Tu EXPO 6000 ya esta aplicado y estable. Ese paso ya lo tienes."}
    @{T="li"; X="FCLK: busca 'FCLK Frequency'. Para 6000 MT/s el 1:1 es MCLK 3000 / UCLK 3000 / FCLK 2000. Verifica que UCLK DIV1 Mode este en UCLK=MEMCLK."}
    @{T="warn"; X="NO persigas el FCLK 2100 del repo: eso es Zen 5 (9800X3D). En Zen 4 el punto dulce es 2000, a veces 2033. Mas arriba casi nunca es estable y la ganancia no compensa."}
    @{T="li"; X="Timings primarios: con 2x16 a 6000 un objetivo razonable es tCL 30-32, tRCD 36-38, tRP 36-38, tRAS 30-34. Nunca bajes tRAS por debajo de tCL+tRCD. Baja de a 1 y valida cada cambio."}
    @{T="li"; X="tRFC y tREFI son los que mas rinden en Zen 4. tRFC bajalo de a 32. tREFI subelo (mas alto = mejor, pero mas sensible a temperatura: valida con la RAM caliente, no recien encendida)."}
    @{T="li"; X="VDD / VDDQ: no pases de 1.40V sin ventilacion directa sobre los modulos. El disipador RGB de JUHOR no disipa gran cosa."}
    @{T="h2"; X="Validacion de memoria, en este orden"}
    @{T="code"; X="1. TestMem5 config anta777 Extreme .... 1 ciclo completo, 0 errores
2. y-cruncher prueba VT3 .............. 1 hora
3. OCCT Memory ........................ 1 hora"}
    @{T="p";  X="El protocolo completo de OCCT (CPU Linpack, CPU variable, Memory, 3D Adaptive, Power) esta en la seccion 'Estabilidad'."}
    @{T="bad"; X="Un solo error = inestable. No existe 'casi estable'."}

    @{T="h2"; X="3. CPU: Curve Optimizer"}
    @{T="warn"; X="Diferencias con el repo: el 7800X3D NO soporta el +200 MHz de boost override (eso es Zen 5, en X3D de Zen 4 el boost esta bloqueado). 'Curve Shaper' es exclusivo de Zen 5. 'X3D Turbo Mode' es de placas para serie 9000. Las pruebas de 'que CCD usar' son para CPUs de dos CCD: el 7800X3D tiene uno solo."}
    @{T="code"; X="Precision Boost Overdrive ... Advanced
PBO Limits .................. Motherboard o Auto
Curve Optimizer ............. All Core, signo Negative
Punto de partida ............ -10, luego -15, -20, -25..."}
    @{T="p";  X="Rango tipico de un 7800X3D: entre -20 y -30 all-core. En X3D el limite es termico, no de potencia, asi que subir PPT/TDC/EDC casi no hace nada."}
    @{T="bad"; X="Validacion de Curve Optimizer: usa CoreCycler con Prime95 SSE, varias horas. Un CO demasiado agresivo NO da pantallazo bajo carga pesada: da cuelgues en IDLE o al arrancar Windows. Por eso los stress tests normales no lo detectan."}
    @{T="p";  X="Si Windows se te cuelga en el escritorio sin hacer nada, tu CO es demasiado agresivo. Sube 3-5 puntos."}
    @{T="li"; X="SMT: dejalo ENABLED. Apagarlo a veces da un poco mas de promedio en CS2 pero empeora todo lo demas. Si quieres probarlo, mide con CapFrameX antes de decidir."}

    @{T="h2"; X="4. Lo que NO deberias tocar en tu placa"}
    @{T="bad"; X="BCLK: el repo lo sube a 102-104. En una B650M sin generador de reloj externo, subir BCLK mueve TAMBIEN el reloj de PCIe y SATA. Riesgo real de corrupcion en los NVMe. Dejalo en 100."}
    @{T="warn"; X="LLC: en un X3D dejalo en Auto. Forzar LLC agresiva sube el voltaje real y el X3D es sensible a voltaje."}
    @{T="warn"; X="'Sensors off': el repo gana algo apagando sensores porque el software de monitoreo los pollea. Es mas facil cerrar HWiNFO y Afterburner mientras juegas competitivo."}
    @{T="warn"; X="Desactivar nucleos desde BIOS: no en un CPU de 8. Si quieres probar el efecto, usa el acceso directo con afinidad de la pestana Windows, que es reversible."}

    @{T="h2"; X="5. Orden de trabajo"}
    @{T="code"; X="1. Defaults + BIOS actualizada + seccion 1  -> MIDE (linea base)
2. EXPO 6000                                -> MIDE  [ya lo tienes]
3. FCLK 2000 / UCLK 1:1                     -> MIDE
4. Curve Optimizer                          -> MIDE
5. Timings de memoria                       -> MIDE"}
    @{T="bad"; X="Un cambio a la vez. Si cambias dos cosas y mejora, no sabes cual fue. Guarda cada configuracion estable en un perfil de BIOS antes de seguir."}
)

$guiaMedir = @(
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
    @{T="ok"; X="Tu monitor es de 300Hz. Sobre ~400 FPS estables la ganancia en latencia por cada FPS extra es minima. El 1% low importa MUCHO mas que el promedio."}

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
$guiaEstabilidad = @(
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
    @{T="warn"; X="Linpack calienta mucho mas que cualquier juego. Si tu 7800X3D llega a 89 C ahi, no es motivo de panico: ese es su limite de diseno y se va a autorregular. Lo que importa es que NO haya errores."}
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

$guiaFuentes = @(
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
    @{T="p";  X="En el repo, la configuracion sin esas protecciones ('ultimate_nodefender') llego a 1139 FPS promedio contra 1044 de la configuracion 'Faceit Ready'. Unos 95 FPS, alrededor de 8%. Sobre un monitor de 300Hz no vale el riesgo."}
    @{T="bad"; X="Tampoco toca el reloj de la plataforma (bcdedit useplatformclock / useplatformtick). Es un tweak muy difundido en guias de gaming que en Windows 10/11 modernos suele EMPEORAR el rendimiento y romper temporizadores. Si alguna guia te dice que lo pongas, desconfia."}
    @{T="bad"; X="No modifica la BIOS. Ningun programa de Windows puede hacerlo: eso vive en el firmware de la placa y se toca entrando al setup. Por eso esa seccion es una guia con checklist y no botones."}

    @{T="h2"; X="Limitaciones honestas"}
    @{T="li"; X="La deteccion de estado lee registro, servicios y powercfg. Si otra herramienta cambio algo por otra via, puede reportar 'OTRO VALOR' sin saber quien lo puso."}
    @{T="li"; X="HAGS se lee del registro, pero no tiene efecto hasta reiniciar. El valor puede decir activado y tu sesion actual seguir sin el."}
    @{T="li"; X="Algunas lecturas de powercfg y fsutil dependen del idioma de Windows. Si ves 'NO DISPONIBLE' en suspension USB o NTFS, es eso y no un problema de tu equipo."}
    @{T="li"; X="Los numeros del repo son de otro equipo. Tu 7800X3D con una B650M va a dar resultados distintos. Usalos como direccion, nunca como meta."}
)

$pieFuente = @(
    @{T="h2"; X="Fuente de esta seccion"}
    @{T="p";  X="Los datos de rendimiento citados aqui salen de github.com/cs2kitchen/CS2-Optimisation-Guide-For-CS2 (299 capturas de CapFrameX en un 9800X3D + X870 + RTX 5070 Ti). No es un tutorial sino un log de benchmarks, y su hardware no es el tuyo. Ver la seccion 'Fuentes' para el detalle completo de que se usa y por que."}
)

$guiaNo = @(
    @{T="h1"; X="Lo que NO deberias hacer en TU equipo"}
    @{T="p";  X="El repo probo 70 configuraciones. Varias dieron ganancia en SU maquina y en la tuya no sirven, no existen o son derechamente peligrosas. Esta es la lista con el motivo concreto de cada una, para que no pierdas tiempo ni arriesgues hardware."}

    @{T="h2"; X="1. No existen en tu CPU (son exclusivas de Zen 5)"}
    @{T="p";  X="El repo corre en un 9800X3D. El tuyo es 7800X3D, generacion anterior. Estas opciones o no aparecen en tu BIOS o no hacen nada:"}
    @{T="code"; X="Curve Shaper ................. solo Zen 5 (serie 9000)
PBO +200 MHz boost override .. en X3D de Zen 4 el boost esta BLOQUEADO
X3D Turbo Mode ............... funcion de placas para serie 9000
Scalar 10x ................... existe, pero en X3D casi no hace nada
                               (el limite es termico, no de potencia)"}
    @{T="warn"; X="Si tu BIOS igual te muestra alguna de estas, aplicarla no va a dar error pero tampoco resultado. Carpetas del repo afectadas: 007 (curve shaper), 006 (scalar), 012 (+200 Mhz), 23, 24, 39 (X3D mode)."}

    @{T="h2"; X="2. No aplican por la forma de tu CPU"}
    @{T="p";  X="El 7800X3D tiene UN solo CCD de 8 nucleos. Todo lo que el repo prueba sobre 'que CCD priorizar' asume un CPU de dos chiplets tipo 9950X3D."}
    @{T="li"; X="Desactivar Core 0 desde BIOS: en un CPU de 8 nucleos estas regalando 12.5% de tu CPU para ganar, en el mejor caso, un par de FPS. Si quieres probar el efecto usa el acceso directo con afinidad de la seccion Windows, que es reversible y no te deja sin nucleo para el resto del sistema."}
    @{T="li"; X="Apagar SMT: en el repo la carpeta 40 (PL SMT ON) dio 1053 de promedio, en el mismo rango que varias con SMT apagado. No hay evidencia clara de ganancia, y pierdes 8 hilos para todo lo demas que haces en el PC."}

    @{T="h2"; X="3. Peligroso en TU placa"}
    @{T="bad"; X="BCLK sobre 100. El repo lo sube a 102, 103 y 104 (carpetas 009, 026, 027, 033, 034, 035). Las placas de gama alta como la X870 AORUS traen generador de reloj EXTERNO, que mueve solo el reloj del CPU. Una B650M barata normalmente NO lo trae: subir BCLK ahi arrastra tambien el reloj de PCIe y SATA, y eso puede corromper datos en tus NVMe. Ganancia esperable: 1-2%. No vale."}
    @{T="warn"; X="LLC agresiva (carpeta 046, LLC Extreme). En un X3D sube el voltaje real bajo carga, y el 3D V-Cache es sensible al voltaje: es el componente que literalmente se quemaba con el bug de SoC del 2023. Dejalo en Auto."}
    @{T="warn"; X="FCLK 2100 o 2133 (carpetas 013, 021, 037, 042). Zen 5 lo soporta bien. En Zen 4 el punto dulce es 2000, a veces 2033. Sobre eso casi nunca postea estable y cuando lo hace la ganancia es menor que el riesgo de corrupcion silenciosa de memoria."}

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

$guiaDefenderTexto = @(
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

$guiaMonitor = @(
    @{T="h2"; X="E. Tu monitor: verifica que realmente estes a 300Hz"}
    @{T="p";  X="Es mas comun de lo que crees tener el monitor corriendo a 60Hz o 144Hz sin darte cuenta, sobre todo despues de reinstalar Windows o cambiar de cable."}
    @{T="code"; X="Configuracion > Sistema > Pantalla > Configuracion avanzada de pantalla
  -> Frecuencia de actualizacion elegida: 300 Hz
Panel de NVIDIA > Cambiar resolucion
  -> verifica tambien ahi, a veces difieren"}
    @{T="li"; X="La pestana 'Estado del PC' te muestra la frecuencia que Windows reporta para cada salida activa. Si dice 60 Hz, ya encontraste tu problema y no era la BIOS."}
    @{T="li"; X="Cable: para 1080p a 300Hz necesitas DisplayPort. HDMI 2.0 no da el ancho de banda. Usa el cable que vino con el monitor."}
    @{T="li"; X="El segundo monitor a 180Hz puede forzar a la GPU a mantener clocks altos de memoria en idle. Es normal, no es un problema."}
    @{T="warn"; X="Overdrive del monitor: subirlo al maximo suele meter overshoot (halos invertidos). En el TCL prueba el nivel medio antes que el extremo."}
)

$guiaLaunch = @(
    @{T="h1"; X="Opciones de lanzamiento de CS2"}
    @{T="bad"; X="Aviso de fuente: esta lista se escribio SIN verificacion web, con conocimiento hasta mayo de 2026. Las opciones de lanzamiento cambian parche a parche. Cada entrada va marcada con su nivel de confianza. Antes de pegarte una lista larga a ciegas, verifica contra la pagina oficial de soporte de Steam para CS2."}

    @{T="h2"; X="Donde se ponen"}
    @{T="code"; X="Biblioteca de Steam > clic derecho en Counter-Strike 2 > Propiedades
  > General > Opciones de lanzamiento"}
    @{T="li"; X="Van todas en una sola linea separadas por espacio."}
    @{T="li"; X="Las que empiezan con guion (-) son parametros del motor."}
    @{T="li"; X="Las que empiezan con mas (+) son comandos de consola que se ejecutan al arrancar. Cualquier convar del juego sirve con +."}
    @{T="warn"; X="Menos es mas. Cada opcion que no entiendes es una variable extra cuando algo falla. La mayoria de los jugadores profesionales usan 3 o 4, no 15."}

    @{T="h2"; X="Tus opciones actuales, analizadas"}
    @{T="code"; X="+fps_max 0 -nojoy -high -refresh 300 -mainthreadpriority 2"}
    @{T="ok"; X="+fps_max 0 : correcta. Quita el limite de FPS. Alternativa valida es capear en 297 si usas G-Sync."}
    @{T="ok"; X="-refresh 300 : correcta y util. Fuerza los 300Hz de tu TCL. Verifica en 'Estado del PC' que Windows reporte 300 Hz de verdad."}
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
                       de lo que quieres con tu 5070 Ti."}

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

$guiaConfig = @(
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

$guiaSteam = @(
    @{T="h1"; X="Ajustes de Steam y del juego"}

    @{T="h2"; X="Steam"}
    @{T="li"; X="Descargas: desmarca 'Permitir descargas durante el juego'. Una actualizacion de otro juego en mitad de una partida te arruina los 1% lows y satura la red."}
    @{T="li"; X="Overlay de Steam: desactivarlo baja algo de overhead, PERO lo necesitas si usas el navegador in-game o compras skins desde el juego. Pruebalo y mide; no es obvio que gane."}
    @{T="li"; X="Steam Input: en Propiedades de CS2 > Controlador > desactivar. Si no usas mando, es una capa menos entre tu mouse y el juego."}
    @{T="li"; X="Transmision (broadcast): desactivada. Si esta en 'Amigos pueden ver', Steam puede estar codificando video sin que lo sepas."}
    @{T="li"; X="Region de descarga: la mas cercana a Concepcion. No afecta FPS pero si los tiempos de actualizacion."}
    @{T="li"; X="Verificar integridad de los archivos del juego despues de cada parche grande. Un archivo corrupto se manifiesta como stutter, no como error."}

    @{T="h2"; X="Settings graficos: que da FPS y que da visibilidad"}
    @{T="p";  X="En un 7800X3D con 5070 Ti a 1080p estas limitado por CPU, asi que bajar settings graficos te da MENOS de lo que crees. Lo que si cambia es la visibilidad."}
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
    @{T="warn"; X="Escalado de resolucion / FidelityFX: a 1080p sobre una 5070 Ti no lo necesitas y degrada la imagen. Dejalo en nativo."}

    @{T="h2"; X="Resolucion y aspecto"}
    @{T="p";  X="1920x1080 nativo en tu TCL de 24.5 pulgadas es lo correcto. El 4:3 estirado es herencia de CS 1.6 y CS:GO: te hace los modelos mas anchos pero pierdes vision periferica, que en CS2 importa mas."}
    @{T="li"; X="Si igual quieres probar 4:3 estirado, el escalado tiene que estar 'realizado en GPU' en el panel de NVIDIA, no en el monitor, o metes latencia."}

    @{T="h2"; X="Convars que vale la pena revisar"}
    @{T="code"; X="fps_max 0            sin limite (o 297 si usas G-Sync)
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

$guiaInput = @(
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

$biosGroups = [ordered]@{
    "0. Preparacion" = @(
        "Configuracion actual anotada o fotografiada",
        "Metodo de reset de CMOS ubicado",
        "BIOS actualizada (AGESA con fix de SoC)",
        "Load Optimized Defaults cargado",
        "Chipset driver AMD desde amd.com"
    )
    "1. Obligatorio FACEIT" = @(
        "Secure Boot = Enabled",
        "CSM / Legacy = Disabled",
        "fTPM / AMD PSP fTPM = Enabled",
        "SVM Mode (AMD-V) = Enabled",
        "IOMMU = Enabled",
        "Above 4G Decoding = Enabled",
        "Re-Size BAR = Enabled"
    )
    "2. Memoria (2x16GB 6000)" = @(
        "Perfil EXPO 6000 activo y estable",
        "FCLK 2000 con UCLK 1:1",
        "TestMem5 anta777 Extreme sin errores",
        "y-cruncher VT3 1 hora sin errores",
        "OCCT Memory 1 hora sin errores",
        "Timings primarios ajustados",
        "tRFC / tREFI ajustados y validados en caliente"
    )
    "3. CPU (7800X3D)" = @(
        "PBO = Advanced, limites Motherboard/Auto",
        "Curve Optimizer all-core negativo encontrado",
        "OCCT CPU Linpack 20 min sin errores",
        "OCCT CPU variable 30 min sin errores",
        "CoreCycler pasado varias horas (valida el CO en idle)",
        "OCCT 3D Adaptive 30 min sin errores",
        "HWiNFO: contador WHEA en 0",
        "Sin cuelgues en idle durante una semana"
    )
    "4. Verificado que NO se toco" = @(
        "BCLK sigue en 100",
        "LLC en Auto",
        "SMT sigue Enabled",
        "Ningun nucleo desactivado desde BIOS"
    )
    "5. Mediciones" = @(
        "Linea base medida (3 corridas)",
        "Medicion despues de EXPO",
        "Medicion despues de FCLK",
        "Medicion despues de Curve Optimizer",
        "Medicion despues de timings"
    )
}

# ===========================================================================
# XAML
# ===========================================================================
$xaml = @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="CS2 Tuning Kit - perfil FACEIT Ready"
        Height="840" Width="1260" MinHeight="640" MinWidth="1040"
        WindowStartupLocation="CenterScreen"
        Background="#0E1014"
        TextOptions.TextFormattingMode="Display"
        FontFamily="Segoe UI">

  <Window.Resources>

    <SolidColorBrush x:Key="Bg"       Color="#0E1014"/>
    <SolidColorBrush x:Key="Panel"    Color="#161A21"/>
    <SolidColorBrush x:Key="Panel2"   Color="#1D222B"/>
    <SolidColorBrush x:Key="Line"     Color="#272D38"/>
    <SolidColorBrush x:Key="Text"     Color="#E6E9EF"/>
    <SolidColorBrush x:Key="TextDim"  Color="#8D96A6"/>
    <SolidColorBrush x:Key="Accent"   Color="#4C8DFF"/>
    <SolidColorBrush x:Key="Good"     Color="#3FBF7F"/>
    <SolidColorBrush x:Key="Warn"     Color="#E8B84B"/>
    <SolidColorBrush x:Key="Bad"      Color="#F2685C"/>

    <!-- Scrollbar oscuro -->
    <Style TargetType="ScrollBar">
      <Setter Property="Width" Value="10"/>
      <Setter Property="Background" Value="Transparent"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="ScrollBar">
            <Grid Background="Transparent">
              <Track x:Name="PART_Track" IsDirectionReversed="True">
                <Track.Thumb>
                  <Thumb>
                    <Thumb.Template>
                      <ControlTemplate TargetType="Thumb">
                        <Border CornerRadius="5" Background="#39404E" Margin="2,0,2,0"/>
                      </ControlTemplate>
                    </Thumb.Template>
                  </Thumb>
                </Track.Thumb>
                <Track.IncreaseRepeatButton>
                  <RepeatButton Command="ScrollBar.PageDownCommand" Opacity="0" Focusable="False"/>
                </Track.IncreaseRepeatButton>
                <Track.DecreaseRepeatButton>
                  <RepeatButton Command="ScrollBar.PageUpCommand" Opacity="0" Focusable="False"/>
                </Track.DecreaseRepeatButton>
              </Track>
            </Grid>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>

    <!-- Boton de navegacion lateral -->
    <Style x:Key="NavBtn" TargetType="RadioButton">
      <Setter Property="Foreground" Value="#8D96A6"/>
      <Setter Property="FontSize" Value="13"/>
      <Setter Property="Margin" Value="10,2,10,2"/>
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="RadioButton">
            <Border x:Name="Bd" CornerRadius="8" Background="Transparent" Padding="14,11,14,11">
              <ContentPresenter VerticalAlignment="Center"/>
            </Border>
            <ControlTemplate.Triggers>
              <Trigger Property="IsMouseOver" Value="True">
                <Setter TargetName="Bd" Property="Background" Value="#1D222B"/>
              </Trigger>
              <Trigger Property="IsChecked" Value="True">
                <Setter TargetName="Bd" Property="Background" Value="#243150"/>
                <Setter Property="Foreground" Value="#E6E9EF"/>
                <Setter Property="FontWeight" Value="SemiBold"/>
              </Trigger>
            </ControlTemplate.Triggers>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>

    <!-- Toggle switch -->
    <Style x:Key="Chip" TargetType="RadioButton">
      <Setter Property="Foreground" Value="#8D96A6"/>
      <Setter Property="FontSize" Value="11.5"/>
      <Setter Property="Margin" Value="0,0,7,0"/>
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="RadioButton">
            <Border x:Name="Bd" CornerRadius="7" Background="#1D222B" BorderBrush="#39404E"
                    BorderThickness="1" Padding="13,7,13,7">
              <ContentPresenter VerticalAlignment="Center"/>
            </Border>
            <ControlTemplate.Triggers>
              <Trigger Property="IsMouseOver" Value="True">
                <Setter TargetName="Bd" Property="Background" Value="#262D38"/>
              </Trigger>
              <Trigger Property="IsChecked" Value="True">
                <Setter TargetName="Bd" Property="Background" Value="#243150"/>
                <Setter TargetName="Bd" Property="BorderBrush" Value="#4C8DFF"/>
                <Setter Property="Foreground" Value="#E6E9EF"/>
              </Trigger>
            </ControlTemplate.Triggers>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>

    <Style x:Key="Toggle" TargetType="CheckBox">
      <Setter Property="Foreground" Value="#E6E9EF"/>
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="CheckBox">
            <Border Background="Transparent">
              <Grid>
                <Grid.ColumnDefinitions>
                  <ColumnDefinition Width="Auto"/>
                  <ColumnDefinition Width="*"/>
                </Grid.ColumnDefinitions>
                <Border x:Name="Track" Grid.Column="0" Width="42" Height="23"
                        CornerRadius="12" Background="#2C323D" VerticalAlignment="Top">
                  <Ellipse x:Name="Knob" Width="17" Height="17" Fill="#79828F"
                           HorizontalAlignment="Left" Margin="3,0,0,0"/>
                </Border>
                <ContentPresenter Grid.Column="1" Margin="14,0,0,0" VerticalAlignment="Center"/>
              </Grid>
            </Border>
            <ControlTemplate.Triggers>
              <Trigger Property="IsChecked" Value="True">
                <Setter TargetName="Track" Property="Background" Value="#4C8DFF"/>
                <Setter TargetName="Knob" Property="HorizontalAlignment" Value="Right"/>
                <Setter TargetName="Knob" Property="Margin" Value="0,0,3,0"/>
                <Setter TargetName="Knob" Property="Fill" Value="#FFFFFF"/>
              </Trigger>
              <Trigger Property="IsMouseOver" Value="True">
                <Setter TargetName="Knob" Property="Fill" Value="#C7CEDA"/>
              </Trigger>
            </ControlTemplate.Triggers>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>

    <!-- Checkbox normal (checklist BIOS) -->
    <Style x:Key="Chk" TargetType="CheckBox">
      <Setter Property="Foreground" Value="#C3CAD6"/>
      <Setter Property="FontSize" Value="12"/>
      <Setter Property="Margin" Value="0,3,0,3"/>
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="CheckBox">
            <StackPanel Orientation="Horizontal" Background="Transparent">
              <Border x:Name="Box" Width="17" Height="17" CornerRadius="4"
                      Background="#1D222B" BorderBrush="#39404E" BorderThickness="1"
                      VerticalAlignment="Center">
                <TextBlock x:Name="Tick" Text="&#10003;" FontSize="12" Foreground="White"
                           HorizontalAlignment="Center" VerticalAlignment="Center"
                           Visibility="Collapsed"/>
              </Border>
              <ContentPresenter Margin="10,0,0,0" VerticalAlignment="Center"/>
            </StackPanel>
            <ControlTemplate.Triggers>
              <Trigger Property="IsChecked" Value="True">
                <Setter TargetName="Box" Property="Background" Value="#3FBF7F"/>
                <Setter TargetName="Box" Property="BorderBrush" Value="#3FBF7F"/>
                <Setter TargetName="Tick" Property="Visibility" Value="Visible"/>
                <Setter Property="Foreground" Value="#8D96A6"/>
              </Trigger>
            </ControlTemplate.Triggers>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>

    <!-- Botones -->
    <Style x:Key="Btn" TargetType="Button">
      <Setter Property="Foreground" Value="#E6E9EF"/>
      <Setter Property="FontSize" Value="12"/>
      <Setter Property="Padding" Value="16,9,16,9"/>
      <Setter Property="Margin" Value="0,0,8,8"/>
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="Button">
            <Border x:Name="Bd" CornerRadius="7" Background="#242A35"
                    BorderBrush="#39404E" BorderThickness="1" Padding="{TemplateBinding Padding}">
              <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
            </Border>
            <ControlTemplate.Triggers>
              <Trigger Property="IsMouseOver" Value="True">
                <Setter TargetName="Bd" Property="Background" Value="#2F3744"/>
              </Trigger>
              <Trigger Property="IsPressed" Value="True">
                <Setter TargetName="Bd" Property="Background" Value="#1B2028"/>
              </Trigger>
            </ControlTemplate.Triggers>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>

    <Style x:Key="BtnPrimary" TargetType="Button" BasedOn="{StaticResource Btn}">
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="Button">
            <Border x:Name="Bd" CornerRadius="7" Background="#4C8DFF"
                    Padding="{TemplateBinding Padding}">
              <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
            </Border>
            <ControlTemplate.Triggers>
              <Trigger Property="IsMouseOver" Value="True">
                <Setter TargetName="Bd" Property="Background" Value="#6A9FFF"/>
              </Trigger>
              <Trigger Property="IsPressed" Value="True">
                <Setter TargetName="Bd" Property="Background" Value="#3A73D6"/>
              </Trigger>
            </ControlTemplate.Triggers>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>

    <!-- Caja de busqueda -->
    <Style x:Key="Search" TargetType="TextBox">
      <Setter Property="Foreground" Value="#E6E9EF"/>
      <Setter Property="CaretBrush" Value="#E6E9EF"/>
      <Setter Property="FontSize" Value="12"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="TextBox">
            <Border CornerRadius="7" Background="#1D222B" BorderBrush="#39404E"
                    BorderThickness="1" Padding="10,7,10,7">
              <ScrollViewer x:Name="PART_ContentHost"/>
            </Border>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>

  </Window.Resources>

  <Grid>
    <Grid.ColumnDefinitions>
      <ColumnDefinition Width="228"/>
      <ColumnDefinition Width="*"/>
    </Grid.ColumnDefinitions>

    <!-- ===================== SIDEBAR ===================== -->
    <Border Grid.Column="0" Background="#12151B" BorderBrush="#222834" BorderThickness="0,0,1,0">
      <DockPanel>
        <StackPanel DockPanel.Dock="Top" Margin="20,22,20,18">
          <TextBlock Text="CS2 TUNING KIT" Foreground="#E6E9EF" FontSize="15" FontWeight="Bold"/>
          <TextBlock Text="perfil FACEIT Ready" Foreground="#4C8DFF" FontSize="11" Margin="0,3,0,0"/>
        </StackPanel>

        <Border DockPanel.Dock="Bottom" Background="#161A21" CornerRadius="8"
                Margin="12,8,12,14" Padding="12,10,12,10">
          <StackPanel>
            <TextBlock Text="EQUIPO" Foreground="#5D6678" FontSize="9" FontWeight="Bold"/>
            <TextBlock x:Name="TxtCpu" Text="-" Foreground="#A9B2C1" FontSize="10" TextWrapping="Wrap" Margin="0,5,0,0"/>
            <TextBlock x:Name="TxtGpu" Text="-" Foreground="#A9B2C1" FontSize="10" TextWrapping="Wrap" Margin="0,3,0,0"/>
            <TextBlock x:Name="TxtRam" Text="-" Foreground="#A9B2C1" FontSize="10" TextWrapping="Wrap" Margin="0,3,0,0"/>
            <Border x:Name="BdFaceit" Background="#1D2A22" CornerRadius="6" Padding="8,6,8,6" Margin="0,9,0,0">
              <TextBlock x:Name="TxtFaceit" Text="FACEIT: sin verificar" Foreground="#8D96A6"
                         FontSize="10" TextWrapping="Wrap"/>
            </Border>
          </StackPanel>
        </Border>

        <StackPanel DockPanel.Dock="Top" Margin="0,6,0,0">
          <RadioButton x:Name="NavWin"   Style="{StaticResource NavBtn}" GroupName="nav" IsChecked="True" Content="Windows"/>
          <RadioButton x:Name="NavSec"   Style="{StaticResource NavBtn}" GroupName="nav" Content="FACEIT y Windows Update"/>
          <RadioButton x:Name="NavState" Style="{StaticResource NavBtn}" GroupName="nav" Content="Estado del PC"/>
          <RadioButton x:Name="NavDef"   Style="{StaticResource NavBtn}" GroupName="nav" Content="Defender y juego"/>
          <RadioButton x:Name="NavCS2"   Style="{StaticResource NavBtn}" GroupName="nav" Content="Steam y CS2"/>
          <RadioButton x:Name="NavLaunch" Style="{StaticResource NavBtn}" GroupName="nav" Content="Opciones de lanzamiento"/>
          <RadioButton x:Name="NavSet"   Style="{StaticResource NavBtn}" GroupName="nav" Content="Settings y Steam"/>
          <RadioButton x:Name="NavInput" Style="{StaticResource NavBtn}" GroupName="nav" Content="Audio, mouse y red"/>
          <RadioButton x:Name="NavGpu"   Style="{StaticResource NavBtn}" GroupName="nav" Content="GPU / NVIDIA"/>
          <RadioButton x:Name="NavBios"  Style="{StaticResource NavBtn}" GroupName="nav" Content="BIOS / UEFI"/>
          <RadioButton x:Name="NavCheck" Style="{StaticResource NavBtn}" GroupName="nav" Content="Checklist BIOS"/>
          <RadioButton x:Name="NavStab"  Style="{StaticResource NavBtn}" GroupName="nav" Content="Estabilidad / OCCT"/>
          <RadioButton x:Name="NavMeas"  Style="{StaticResource NavBtn}" GroupName="nav" Content="Como medir"/>
          <RadioButton x:Name="NavNo"    Style="{StaticResource NavBtn}" GroupName="nav" Content="Lo que NO conviene"/>
          <RadioButton x:Name="NavSrc"   Style="{StaticResource NavBtn}" GroupName="nav" Content="Fuentes y creditos"/>
        </StackPanel>

        <Grid/>
      </DockPanel>
    </Border>

    <!-- ===================== CONTENIDO ===================== -->
    <Grid Grid.Column="1">

      <!-- PAGINA: Windows -->
      <Grid x:Name="PgWin" Margin="26,22,26,18">
        <Grid.RowDefinitions>
          <RowDefinition Height="Auto"/>
          <RowDefinition Height="Auto"/>
          <RowDefinition Height="*"/>
          <RowDefinition Height="Auto"/>
          <RowDefinition Height="180"/>
        </Grid.RowDefinitions>

        <Grid Grid.Row="0">
          <Grid.ColumnDefinitions>
            <ColumnDefinition Width="*"/>
            <ColumnDefinition Width="Auto"/>
          </Grid.ColumnDefinitions>
          <StackPanel Grid.Column="0">
            <TextBlock Text="Ajustes de Windows" Foreground="#E6E9EF" FontSize="20" FontWeight="SemiBold"/>
            <TextBlock Text="El estado se detecta al abrir. Los toggles arrancan reflejando como esta tu sistema ahora mismo."
                       Foreground="#8D96A6" FontSize="12" Margin="0,6,0,0" TextWrapping="Wrap"/>
          </StackPanel>
          <Border Grid.Column="1" Background="#161A21" CornerRadius="8" Padding="14,9,14,9" VerticalAlignment="Top">
            <TextBlock x:Name="TxtSummary" Text="detectando..." Foreground="#A9B2C1" FontSize="11.5"/>
          </Border>
        </Grid>

        <Grid Grid.Row="1" Margin="0,16,0,10">
          <Grid.ColumnDefinitions>
            <ColumnDefinition Width="*"/>
            <ColumnDefinition Width="Auto"/>
          </Grid.ColumnDefinitions>
          <TextBox x:Name="TxtSearch" Grid.Column="0" Style="{StaticResource Search}" Margin="0,0,12,0"/>
          <StackPanel Grid.Column="1" Orientation="Horizontal">
            <RadioButton x:Name="FilAll"  Style="{StaticResource Chip}" GroupName="fil" IsChecked="True" Content="Todos"/>
            <RadioButton x:Name="FilTodo" Style="{StaticResource Chip}" GroupName="fil" Content="Pendientes"/>
            <RadioButton x:Name="FilDone" Style="{StaticResource Chip}" GroupName="fil" Content="Aplicados"/>
          </StackPanel>
        </Grid>

        <Border Grid.Row="2" Background="#161A21" CornerRadius="10" BorderBrush="#222834" BorderThickness="1">
          <ScrollViewer VerticalScrollBarVisibility="Auto" Padding="18,14,10,14">
            <StackPanel x:Name="PanelTweaks"/>
          </ScrollViewer>
        </Border>

        <WrapPanel Grid.Row="3" Margin="0,14,0,0">
          <Button x:Name="BtnDetect"  Style="{StaticResource BtnPrimary}" Content="Detectar estado"/>
          <Button x:Name="BtnRestore" Style="{StaticResource Btn}" Content="Punto de restauracion"/>
          <Button x:Name="BtnRecom"   Style="{StaticResource Btn}" Content="Marcar recomendados"/>
          <Button x:Name="BtnMissing" Style="{StaticResource Btn}" Content="Marcar los que faltan"/>
          <Button x:Name="BtnNone"    Style="{StaticResource Btn}" Content="Desmarcar todo"/>
          <Button x:Name="BtnApply"   Style="{StaticResource Btn}" Content="Aplicar activados"/>
          <Button x:Name="BtnRevert"  Style="{StaticResource Btn}" Content="Revertir activados"/>
          <Button x:Name="BtnReport"  Style="{StaticResource Btn}" Content="Exportar reporte"/>
          <Button x:Name="BtnWinUtil" Style="{StaticResource Btn}" Content="Copiar comando WinUtil"/>
          <Button x:Name="BtnClear"   Style="{StaticResource Btn}" Content="Limpiar log"/>
        </WrapPanel>

        <Border Grid.Row="4" Background="#0A0C10" CornerRadius="10" BorderBrush="#222834" BorderThickness="1">
          <ScrollViewer x:Name="LogScroll" VerticalScrollBarVisibility="Auto" Padding="14,10,8,10">
            <TextBlock x:Name="TxtLog" FontFamily="Consolas" FontSize="11.5"
                       Foreground="#A9B2C1" TextWrapping="Wrap"/>
          </ScrollViewer>
        </Border>
      </Grid>

      <!-- PAGINA: FACEIT y Windows Update -->
      <Grid x:Name="PgSec" Margin="26,22,26,22" Visibility="Collapsed">
        <Grid.RowDefinitions>
          <RowDefinition Height="Auto"/>
          <RowDefinition Height="*"/>
          <RowDefinition Height="Auto"/>
        </Grid.RowDefinitions>
        <StackPanel Grid.Row="0" Margin="0,0,0,14">
          <TextBlock Text="FACEIT y Windows Update" Foreground="#E6E9EF" FontSize="20" FontWeight="SemiBold"/>
          <TextBlock Text="Las seis caracteristicas de seguridad que lista el anti-cheat, mas el estado de los parches. Van juntas porque Windows Update es una de ellas."
                     Foreground="#8D96A6" FontSize="12" Margin="0,6,0,0" TextWrapping="Wrap"/>
        </StackPanel>
        <Border Grid.Row="1" Background="#161A21" CornerRadius="10" BorderBrush="#222834" BorderThickness="1">
          <ScrollViewer VerticalScrollBarVisibility="Auto" Padding="24,18,12,18">
            <StackPanel x:Name="PanelSec"/>
          </ScrollViewer>
        </Border>
        <WrapPanel Grid.Row="2" Margin="0,14,0,0">
          <Button x:Name="BtnSecRefresh" Style="{StaticResource BtnPrimary}" Content="Verificar ahora"/>
          <Button x:Name="BtnSecCopy"    Style="{StaticResource Btn}" Content="Copiar al portapapeles"/>
        </WrapPanel>
      </Grid>

      <!-- PAGINA: Estado del PC -->
      <Grid x:Name="PgState" Margin="26,22,26,22" Visibility="Collapsed">
        <Grid.RowDefinitions>
          <RowDefinition Height="Auto"/>
          <RowDefinition Height="*"/>
          <RowDefinition Height="Auto"/>
        </Grid.RowDefinitions>
        <StackPanel Grid.Row="0" Margin="0,0,0,14">
          <TextBlock Text="Estado del PC" Foreground="#E6E9EF" FontSize="20" FontWeight="SemiBold"/>
          <TextBlock Text="Lo que Windows reporta de tu hardware ahora mismo: CPU, placa, BIOS, GPUs, modulos de memoria, discos y plan de energia."
                     Foreground="#8D96A6" FontSize="12" Margin="0,6,0,0" TextWrapping="Wrap"/>
        </StackPanel>
        <Border Grid.Row="1" Background="#161A21" CornerRadius="10" BorderBrush="#222834" BorderThickness="1">
          <ScrollViewer VerticalScrollBarVisibility="Auto" Padding="24,18,12,18">
            <StackPanel x:Name="PanelState"/>
          </ScrollViewer>
        </Border>
        <WrapPanel Grid.Row="2" Margin="0,14,0,0">
          <Button x:Name="BtnStateRefresh" Style="{StaticResource BtnPrimary}" Content="Refrescar"/>
          <Button x:Name="BtnStateCopy"    Style="{StaticResource Btn}" Content="Copiar al portapapeles"/>
        </WrapPanel>
      </Grid>

      <!-- PAGINA: Defender -->
      <Grid x:Name="PgDef" Margin="26,22,26,22" Visibility="Collapsed">
        <Grid.RowDefinitions>
          <RowDefinition Height="Auto"/>
          <RowDefinition Height="*"/>
          <RowDefinition Height="Auto"/>
        </Grid.RowDefinitions>
        <StackPanel Grid.Row="0" Margin="0,0,0,12">
          <TextBlock Text="Defender y juego" Foreground="#E6E9EF" FontSize="20" FontWeight="SemiBold"/>
          <TextBlock Text="Escalera de opciones, de lo seguro a lo riesgoso. Bajo tu propio riesgo: Defender es parte de las features que lista FACEIT."
                     Foreground="#F0D08A" FontSize="12" Margin="0,6,0,0" TextWrapping="Wrap"/>
        </StackPanel>
        <Grid Grid.Row="1">
          <Grid.ColumnDefinitions>
            <ColumnDefinition Width="400"/>
            <ColumnDefinition Width="*"/>
          </Grid.ColumnDefinitions>
          <Border Grid.Column="0" Background="#161A21" CornerRadius="10" BorderBrush="#222834"
                  BorderThickness="1" Margin="0,0,12,0">
            <ScrollViewer VerticalScrollBarVisibility="Auto" Padding="20,16,10,16">
              <StackPanel x:Name="PanelDefState"/>
            </ScrollViewer>
          </Border>
          <Border Grid.Column="1" Background="#161A21" CornerRadius="10" BorderBrush="#222834" BorderThickness="1">
            <ScrollViewer VerticalScrollBarVisibility="Auto" Padding="26,20,16,20">
              <StackPanel x:Name="PanelDefGuide"/>
            </ScrollViewer>
          </Border>
        </Grid>
        <WrapPanel Grid.Row="2" Margin="0,14,0,0">
          <Button x:Name="BtnDefRefresh" Style="{StaticResource BtnPrimary}" Content="Refrescar estado"/>
          <Button x:Name="BtnDefExcl"    Style="{StaticResource Btn}" Content="1) Agregar exclusiones CS2"/>
          <Button x:Name="BtnDefExclOff" Style="{StaticResource Btn}" Content="Quitar exclusiones"/>
          <Button x:Name="BtnDefCloud"   Style="{StaticResource Btn}" Content="2) Nube y muestras al minimo"/>
          <Button x:Name="BtnDefCloudOff" Style="{StaticResource Btn}" Content="Restaurar nube"/>
          <Button x:Name="BtnDefLnk"     Style="{StaticResource Btn}" Content="3) Crear acceso directo de partida"/>
          <Button x:Name="BtnDefLnkOff"  Style="{StaticResource Btn}" Content="Eliminar acceso directo"/>
          <Button x:Name="BtnDefOff"     Style="{StaticResource Btn}" Content="4) Apagar tiempo real AHORA"/>
          <Button x:Name="BtnDefOn"      Style="{StaticResource Btn}" Content="Reactivar proteccion"/>
        </WrapPanel>
      </Grid>

      <!-- PAGINA: Steam y CS2 -->
      <Grid x:Name="PgCS2" Margin="26,22,26,22" Visibility="Collapsed">
        <Grid.RowDefinitions>
          <RowDefinition Height="Auto"/>
          <RowDefinition Height="*"/>
          <RowDefinition Height="Auto"/>
        </Grid.RowDefinitions>
        <StackPanel Grid.Row="0" Margin="0,0,0,12">
          <TextBlock Text="Steam y CS2" Foreground="#E6E9EF" FontSize="20" FontWeight="SemiBold"/>
          <TextBlock Text="Rutas reales de tu instalacion, opciones de lanzamiento detectadas, prioridad del proceso y donde vive tu configuracion."
                     Foreground="#8D96A6" FontSize="12" Margin="0,6,0,0" TextWrapping="Wrap"/>
        </StackPanel>
        <Grid Grid.Row="1">
          <Grid.ColumnDefinitions>
            <ColumnDefinition Width="*"/>
            <ColumnDefinition Width="440"/>
          </Grid.ColumnDefinitions>
          <Border Grid.Column="0" Background="#161A21" CornerRadius="10" BorderBrush="#222834"
                  BorderThickness="1" Margin="0,0,12,0">
            <ScrollViewer VerticalScrollBarVisibility="Auto" Padding="22,16,10,16">
              <StackPanel x:Name="PanelCS2State"/>
            </ScrollViewer>
          </Border>
          <Border Grid.Column="1" Background="#161A21" CornerRadius="10" BorderBrush="#222834" BorderThickness="1">
            <ScrollViewer VerticalScrollBarVisibility="Auto" Padding="24,18,14,18">
              <StackPanel x:Name="PanelCS2Guide"/>
            </ScrollViewer>
          </Border>
        </Grid>
        <WrapPanel Grid.Row="2" Margin="0,14,0,0">
          <Button x:Name="BtnCS2Refresh" Style="{StaticResource BtnPrimary}" Content="Refrescar"/>
          <Button x:Name="BtnCS2Backup"  Style="{StaticResource Btn}" Content="Exportar config al escritorio"/>
          <Button x:Name="BtnCS2OpenCfg" Style="{StaticResource Btn}" Content="Abrir carpeta de config"/>
          <Button x:Name="BtnCS2OpenGame" Style="{StaticResource Btn}" Content="Abrir carpeta del juego"/>
          <Button x:Name="BtnCS2CopyOpts" Style="{StaticResource Btn}" Content="Copiar opciones recomendadas"/>
        </WrapPanel>
      </Grid>

      <!-- PAGINAS: Guias -->
      <Border x:Name="PgGpu" Margin="26,22,26,22" Background="#161A21" CornerRadius="10"
              BorderBrush="#222834" BorderThickness="1" Visibility="Collapsed">
        <ScrollViewer VerticalScrollBarVisibility="Auto" Padding="30,24,20,24">
          <StackPanel x:Name="PanelGpu" MaxWidth="820" HorizontalAlignment="Left"/>
        </ScrollViewer>
      </Border>

      <Border x:Name="PgBios" Margin="26,22,26,22" Background="#161A21" CornerRadius="10"
              BorderBrush="#222834" BorderThickness="1" Visibility="Collapsed">
        <ScrollViewer VerticalScrollBarVisibility="Auto" Padding="30,24,20,24">
          <StackPanel x:Name="PanelBios" MaxWidth="820" HorizontalAlignment="Left"/>
        </ScrollViewer>
      </Border>

      <Border x:Name="PgMeas" Margin="26,22,26,22" Background="#161A21" CornerRadius="10"
              BorderBrush="#222834" BorderThickness="1" Visibility="Collapsed">
        <ScrollViewer VerticalScrollBarVisibility="Auto" Padding="30,24,20,24">
          <StackPanel x:Name="PanelMeas" MaxWidth="820" HorizontalAlignment="Left"/>
        </ScrollViewer>
      </Border>

      <Border x:Name="PgStab" Margin="26,22,26,22" Background="#161A21" CornerRadius="10"
              BorderBrush="#222834" BorderThickness="1" Visibility="Collapsed">
        <ScrollViewer VerticalScrollBarVisibility="Auto" Padding="30,24,20,24">
          <StackPanel x:Name="PanelStab" MaxWidth="840" HorizontalAlignment="Left"/>
        </ScrollViewer>
      </Border>

      <Border x:Name="PgLaunch" Margin="26,22,26,22" Background="#161A21" CornerRadius="10"
              BorderBrush="#222834" BorderThickness="1" Visibility="Collapsed">
        <ScrollViewer VerticalScrollBarVisibility="Auto" Padding="30,24,20,24">
          <StackPanel x:Name="PanelLaunch" MaxWidth="840" HorizontalAlignment="Left"/>
        </ScrollViewer>
      </Border>

      <Border x:Name="PgSet" Margin="26,22,26,22" Background="#161A21" CornerRadius="10"
              BorderBrush="#222834" BorderThickness="1" Visibility="Collapsed">
        <ScrollViewer VerticalScrollBarVisibility="Auto" Padding="30,24,20,24">
          <StackPanel x:Name="PanelSet" MaxWidth="840" HorizontalAlignment="Left"/>
        </ScrollViewer>
      </Border>

      <Border x:Name="PgInput" Margin="26,22,26,22" Background="#161A21" CornerRadius="10"
              BorderBrush="#222834" BorderThickness="1" Visibility="Collapsed">
        <ScrollViewer VerticalScrollBarVisibility="Auto" Padding="30,24,20,24">
          <StackPanel x:Name="PanelInput" MaxWidth="840" HorizontalAlignment="Left"/>
        </ScrollViewer>
      </Border>

      <Border x:Name="PgNo" Margin="26,22,26,22" Background="#161A21" CornerRadius="10"
              BorderBrush="#222834" BorderThickness="1" Visibility="Collapsed">
        <ScrollViewer VerticalScrollBarVisibility="Auto" Padding="30,24,20,24">
          <StackPanel x:Name="PanelNo" MaxWidth="840" HorizontalAlignment="Left"/>
        </ScrollViewer>
      </Border>

      <Border x:Name="PgSrc" Margin="26,22,26,22" Background="#161A21" CornerRadius="10"
              BorderBrush="#222834" BorderThickness="1" Visibility="Collapsed">
        <ScrollViewer VerticalScrollBarVisibility="Auto" Padding="30,24,20,24">
          <StackPanel x:Name="PanelSrc" MaxWidth="840" HorizontalAlignment="Left"/>
        </ScrollViewer>
      </Border>

      <!-- PAGINA: Checklist -->
      <Grid x:Name="PgCheck" Margin="26,22,26,22" Visibility="Collapsed">
        <Grid.RowDefinitions>
          <RowDefinition Height="Auto"/>
          <RowDefinition Height="*"/>
          <RowDefinition Height="Auto"/>
        </Grid.RowDefinitions>
        <StackPanel Grid.Row="0" Margin="0,0,0,14">
          <TextBlock Text="Checklist de BIOS" Foreground="#E6E9EF" FontSize="20" FontWeight="SemiBold"/>
          <TextBlock x:Name="TxtProgress" Text="-" Foreground="#8D96A6" FontSize="12" Margin="0,6,0,0"/>
        </StackPanel>
        <Border Grid.Row="1" Background="#161A21" CornerRadius="10" BorderBrush="#222834" BorderThickness="1">
          <ScrollViewer VerticalScrollBarVisibility="Auto" Padding="24,18,12,18">
            <StackPanel x:Name="PanelCheck"/>
          </ScrollViewer>
        </Border>
        <WrapPanel Grid.Row="2" Margin="0,14,0,0">
          <Button x:Name="BtnSaveChk" Style="{StaticResource BtnPrimary}" Content="Guardar progreso"/>
          <Button x:Name="BtnResetChk" Style="{StaticResource Btn}" Content="Desmarcar todo"/>
        </WrapPanel>
      </Grid>

    </Grid>
  </Grid>
</Window>
'@

# ===========================================================================
# Cargar XAML
# ===========================================================================
try {
    $reader = New-Object System.Xml.XmlNodeReader ([xml]$xaml)
    $win = [Windows.Markup.XamlReader]::Load($reader)
} catch {
    [System.Windows.MessageBox]::Show("Error cargando la interfaz:`r`n`r`n$($_.Exception.Message)", "CS2 Tuning Kit") | Out-Null
    exit
}

function C([string]$n) { return $win.FindName($n) }

$PanelTweaks = C "PanelTweaks"
$PanelGpu    = C "PanelGpu"
$PanelBios   = C "PanelBios"
$PanelMeas   = C "PanelMeas"
$PanelCheck  = C "PanelCheck"
$TxtLog      = C "TxtLog"
$LogScroll   = C "LogScroll"
$TxtSearch   = C "TxtSearch"
$TxtProgress = C "TxtProgress"
$TxtSummary  = C "TxtSummary"
$PanelSec    = C "PanelSec"
$PanelState  = C "PanelState"
$PanelStab   = C "PanelStab"
$PanelSrc    = C "PanelSrc"
$PanelNo     = C "PanelNo"
$PanelDefState = C "PanelDefState"
$PanelDefGuide = C "PanelDefGuide"
$PanelCS2State = C "PanelCS2State"
$PanelCS2Guide = C "PanelCS2Guide"
$PanelLaunch = C "PanelLaunch"
$PanelSet    = C "PanelSet"
$PanelInput  = C "PanelInput"

# ===========================================================================
# Helpers de render
# ===========================================================================
$BrushConv = New-Object System.Windows.Media.BrushConverter
function Br([string]$hex) { return $BrushConv.ConvertFromString($hex) }

function New-TB {
    param([string]$Text, [string]$Color = "#C3CAD6", [double]$Size = 13,
          [string]$Weight = "Normal", [string]$Family = "Segoe UI",
          [double]$Top = 3, [double]$Bottom = 3, [double]$Left = 0)
    $tb = New-Object System.Windows.Controls.TextBlock
    $tb.Text = $Text
    $tb.TextWrapping = "Wrap"
    $tb.Foreground = Br $Color
    $tb.FontSize = $Size
    $tb.FontFamily = New-Object System.Windows.Media.FontFamily($Family)
    switch ($Weight) {
        "Bold"     { $tb.FontWeight = [System.Windows.FontWeights]::Bold }
        "SemiBold" { $tb.FontWeight = [System.Windows.FontWeights]::SemiBold }
        default    { $tb.FontWeight = [System.Windows.FontWeights]::Normal }
    }
    $tb.LineHeight = $Size * 1.55
    $tb.Margin = New-Object System.Windows.Thickness($Left, $Top, 0, $Bottom)
    return $tb
}

function New-Callout {
    param([string]$Text, [string]$Border, [string]$Bg, [string]$Fg, [string]$Icon)
    $bd = New-Object System.Windows.Controls.Border
    $bd.Background = Br $Bg
    $bd.BorderBrush = Br $Border
    $bd.BorderThickness = New-Object System.Windows.Thickness(3,0,0,0)
    $bd.CornerRadius = New-Object System.Windows.CornerRadius(7)
    $bd.Padding = New-Object System.Windows.Thickness(14,10,14,10)
    $bd.Margin = New-Object System.Windows.Thickness(0,9,0,9)
    $tb = New-TB -Text "$Icon  $Text" -Color $Fg -Size 12.5 -Top 0 -Bottom 0
    $bd.Child = $tb
    return $bd
}

function Render-Guide {
    param($Panel, $Blocks)
    foreach ($b in $Blocks) {
        switch ($b.T) {
            "h1"  { $Panel.Children.Add((New-TB -Text $b.X -Color "#FFFFFF" -Size 21 -Weight "SemiBold" -Top 4 -Bottom 10)) | Out-Null }
            "h2"  { $Panel.Children.Add((New-TB -Text $b.X -Color "#4C8DFF" -Size 15 -Weight "SemiBold" -Top 20 -Bottom 6)) | Out-Null }
            "p"   { $Panel.Children.Add((New-TB -Text $b.X -Color "#C3CAD6" -Size 13)) | Out-Null }
            "li"  { $Panel.Children.Add((New-TB -Text ("- " + $b.X) -Color "#C3CAD6" -Size 13 -Left 10 -Top 2 -Bottom 2)) | Out-Null }
            "ok"   { $Panel.Children.Add((New-Callout -Text $b.X -Border "#3FBF7F" -Bg "#152318" -Fg "#8FE3B4" -Icon "[OK]"))   | Out-Null }
            "warn" { $Panel.Children.Add((New-Callout -Text $b.X -Border "#E8B84B" -Bg "#241F12" -Fg "#F0D08A" -Icon "[!]"))    | Out-Null }
            "bad"  { $Panel.Children.Add((New-Callout -Text $b.X -Border "#F2685C" -Bg "#261616" -Fg "#FFAFA6" -Icon "[X]"))    | Out-Null }
            "code" {
                $bd = New-Object System.Windows.Controls.Border
                $bd.Background = Br "#0A0C10"
                $bd.CornerRadius = New-Object System.Windows.CornerRadius(7)
                $bd.Padding = New-Object System.Windows.Thickness(16,12,16,12)
                $bd.Margin = New-Object System.Windows.Thickness(0,8,0,10)
                $bd.Child = (New-TB -Text $b.X -Color "#9FD2B0" -Size 12 -Family "Consolas" -Top 0 -Bottom 0)
                $Panel.Children.Add($bd) | Out-Null
            }
        }
    }
}

# ===========================================================================
# Log
# ===========================================================================
function Get-StateColors([string]$code) {
    switch ($code) {
        "ok"      { return @("#16301F", "#7FE0A8") }
        "no"      { return @("#232830", "#8D96A6") }
        "partial" { return @("#2E2614", "#F0D08A") }
        "other"   { return @("#2E2614", "#F0D08A") }
        default   { return @("#232830", "#6E7686") }
    }
}

function Render-Lines {
    param($Panel, $Lines)
    $Panel.Children.Clear()
    foreach ($l in $Lines) {
        if ($l -eq "") {
            $Panel.Children.Add((New-TB -Text " " -Size 6 -Top 0 -Bottom 0)) | Out-Null
            continue
        }
        if ($l -like "==*") {
            $Panel.Children.Add((New-TB -Text ($l.Trim("= ").Trim()) -Color "#4C8DFF" -Size 14 -Weight "SemiBold" -Top 14 -Bottom 6)) | Out-Null
            continue
        }
        $color = "#C3CAD6"
        if ($l -like "`[OK`]*")    { $color = "#7FE0A8" }
        if ($l -like "`[FALTA`]*") { $color = "#FFAFA6" }
        if ($l -like "`[!`]*")     { $color = "#F0D08A" }
        if ($l -like "`[?`]*")     { $color = "#F0D08A" }
        $Panel.Children.Add((New-TB -Text $l -Color $color -Size 12 -Family "Consolas" -Top 1 -Bottom 1 -Left 4)) | Out-Null
    }
}

function Write-Log {
    param([string]$msg)
    $ts = Get-Date -Format "HH:mm:ss"
    $TxtLog.Text += "[$ts] $msg`r`n"
    $LogScroll.ScrollToEnd()
}

# ===========================================================================
# Construir lista de tweaks
# ===========================================================================
$script:TweakControls = @()

foreach ($t in $tweaks) {
    $card = New-Object System.Windows.Controls.Border
    $card.Background = Br "#1A1F27"
    $card.CornerRadius = New-Object System.Windows.CornerRadius(9)
    $card.Padding = New-Object System.Windows.Thickness(16,13,16,13)
    $card.Margin = New-Object System.Windows.Thickness(0,0,8,9)

    $grid = New-Object System.Windows.Controls.Grid
    $colA = New-Object System.Windows.Controls.ColumnDefinition
    $colA.Width = New-Object System.Windows.GridLength(1, "Star")
    $colB = New-Object System.Windows.Controls.ColumnDefinition
    $colB.Width = [System.Windows.GridLength]::Auto
    $grid.ColumnDefinitions.Add($colA)
    $grid.ColumnDefinitions.Add($colB)

    $cb = New-Object System.Windows.Controls.CheckBox
    $cb.Style = $win.FindResource("Toggle")
    $cb.Tag = $t

    $inner = New-Object System.Windows.Controls.StackPanel
    $head = New-Object System.Windows.Controls.StackPanel
    $head.Orientation = "Horizontal"
    $head.Children.Add((New-TB -Text $t.Name -Color "#E6E9EF" -Size 13.5 -Weight "SemiBold" -Top 0 -Bottom 0)) | Out-Null

    $badge = New-Object System.Windows.Controls.Border
    $badgeColor = switch ($t.Impact) {
        "Alto"     { @("#2A1B16","#FFB4A6") }
        "Medio"    { @("#1D2430","#9EC2FF") }
        "Variable" { @("#241F12","#F0D08A") }
        default    { @("#1D222B","#79828F") }
    }
    $badge.Background = Br $badgeColor[0]
    $badge.CornerRadius = New-Object System.Windows.CornerRadius(5)
    $badge.Padding = New-Object System.Windows.Thickness(8,2,8,2)
    $badge.Margin = New-Object System.Windows.Thickness(10,1,0,0)
    $badge.VerticalAlignment = "Center"
    $badge.Child = (New-TB -Text $t.Impact -Color $badgeColor[1] -Size 10.5 -Top 0 -Bottom 0)
    $head.Children.Add($badge) | Out-Null

    $inner.Children.Add($head) | Out-Null
    $inner.Children.Add((New-TB -Text $t.Desc -Color "#79828F" -Size 11.5 -Top 5 -Bottom 0)) | Out-Null

    $tbDetail = New-TB -Text "Estado: sin detectar" -Color "#6E7686" -Size 11 -Family "Consolas" -Top 7 -Bottom 0
    $inner.Children.Add($tbDetail) | Out-Null

    $cb.Content = $inner
    [System.Windows.Controls.Grid]::SetColumn($cb, 0)
    $grid.Children.Add($cb) | Out-Null

    $badgeState = New-Object System.Windows.Controls.Border
    $badgeState.CornerRadius = New-Object System.Windows.CornerRadius(6)
    $badgeState.Padding = New-Object System.Windows.Thickness(11,5,11,5)
    $badgeState.Margin = New-Object System.Windows.Thickness(12,1,0,0)
    $badgeState.VerticalAlignment = "Top"
    $badgeState.Background = Br "#232830"
    $tbState = New-TB -Text "..." -Color "#6E7686" -Size 10.5 -Weight "SemiBold" -Top 0 -Bottom 0
    $badgeState.Child = $tbState
    [System.Windows.Controls.Grid]::SetColumn($badgeState, 1)
    $grid.Children.Add($badgeState) | Out-Null

    $card.Child = $grid
    $PanelTweaks.Children.Add($card) | Out-Null

    $script:TweakControls += [pscustomobject]@{
        Card = $card; Check = $cb; Data = $t
        BadgeBorder = $badgeState; BadgeText = $tbState; DetailText = $tbDetail
        State = $null
    }
}

function Invoke-Detect {
    param([bool]$Quiet = $false)
    if (-not $Quiet) { Write-Log "Detectando estado actual de los $($script:TweakControls.Count) ajustes..." }
    $nOk = 0; $nNo = 0; $nPar = 0; $nOth = 0; $nNa = 0
    foreach ($tc in $script:TweakControls) {
        $st = $null
        try { $st = & $tc.Data.Test } catch { $st = New-State "na" "Error al consultar: $($_.Exception.Message)" }
        if ($null -eq $st) { $st = New-State "na" "Sin resultado" }
        $tc.State = $st

        $cols = Get-StateColors $st.Code
        $tc.BadgeBorder.Background = Br $cols[0]
        $tc.BadgeText.Text = $st.Label
        $tc.BadgeText.Foreground = Br $cols[1]
        $tc.DetailText.Text = $st.Detail
        if ($st.Code -eq "ok") { $tc.DetailText.Foreground = Br "#6B8F7B" } else { $tc.DetailText.Foreground = Br "#6E7686" }

        $tc.Check.IsChecked = ($st.Code -eq "ok")

        switch ($st.Code) {
            "ok"      { $nOk++ }
            "no"      { $nNo++ }
            "partial" { $nPar++ }
            "other"   { $nOth++ }
            default   { $nNa++ }
        }
        if (-not $Quiet) { Write-Log "  [$($st.Label)] $($tc.Data.Name)" }
    }
    $TxtSummary.Text = "$nOk aplicados  /  $($nPar + $nOth) a revisar  /  $nNo sin aplicar"
    if (-not $Quiet) {
        Write-Log "Resumen: $nOk aplicados, $nPar parciales, $nOth con otro valor, $nNo sin aplicar, $nNa no disponibles."
        Write-Log "Los toggles reflejan tu sistema. Enciende los que quieras aplicar y pulsa 'Aplicar activados'."
    }
    Update-Filter
}

# ===========================================================================
# Construir checklist BIOS
# ===========================================================================
$script:ChkControls = @()

foreach ($g in $biosGroups.Keys) {
    $PanelCheck.Children.Add((New-TB -Text $g -Color "#4C8DFF" -Size 13.5 -Weight "SemiBold" -Top 16 -Bottom 6)) | Out-Null
    foreach ($item in $biosGroups[$g]) {
        $cb = New-Object System.Windows.Controls.CheckBox
        $cb.Style = $win.FindResource("Chk")
        $cb.Content = $item
        $cb.Margin = New-Object System.Windows.Thickness(10,3,0,3)
        $PanelCheck.Children.Add($cb) | Out-Null
        $script:ChkControls += $cb
    }
}

function Update-Progress {
    $total = $script:ChkControls.Count
    $done = @($script:ChkControls | Where-Object { $_.IsChecked }).Count
    $pct = if ($total -gt 0) { [math]::Round(100 * $done / $total) } else { 0 }
    $TxtProgress.Text = "$done de $total completados  ($pct%)"
}

foreach ($cb in $script:ChkControls) {
    $cb.Add_Checked({ Update-Progress })
    $cb.Add_Unchecked({ Update-Progress })
}

function Save-Checklist {
    $state = @{}
    foreach ($cb in $script:ChkControls) { $state[[string]$cb.Content] = [bool]$cb.IsChecked }
    $state | ConvertTo-Json | Set-Content -Path $ChecklistPath -Encoding UTF8
}

function Load-Checklist {
    if (-not (Test-Path $ChecklistPath)) { return }
    try {
        $state = Get-Content $ChecklistPath -Raw | ConvertFrom-Json
        foreach ($cb in $script:ChkControls) {
            $k = [string]$cb.Content
            if ($state.PSObject.Properties.Name -contains $k) { $cb.IsChecked = [bool]$state.$k }
        }
    } catch { }
}
Load-Checklist
Update-Progress

# ===========================================================================
# Render de guias
# ===========================================================================
Render-Guide $PanelGpu  ($guiaGPU + $guiaMonitor + $pieFuente)
Render-Guide $PanelBios ($guiaBIOS + $pieFuente)
Render-Guide $PanelMeas ($guiaMedir + $pieFuente)
Render-Guide $PanelStab ($guiaEstabilidad + $pieFuente)
Render-Guide $PanelSrc  $guiaFuentes
Render-Guide $PanelNo   ($guiaNo + $pieFuente)
Render-Guide $PanelDefGuide $guiaDefenderTexto
Render-Guide $PanelCS2Guide $guiaConfig
Render-Guide $PanelLaunch ($guiaLaunch + $pieFuente)
Render-Guide $PanelSet    ($guiaSteam  + $pieFuente)
Render-Guide $PanelInput  ($guiaInput  + $pieFuente)

# ===========================================================================
# Navegacion
# ===========================================================================
$pages = @{
    NavWin   = (C "PgWin")
    NavSec   = (C "PgSec")
    NavState = (C "PgState")
    NavDef   = (C "PgDef")
    NavCS2   = (C "PgCS2")
    NavLaunch = (C "PgLaunch")
    NavSet   = (C "PgSet")
    NavInput = (C "PgInput")
    NavGpu   = (C "PgGpu")
    NavBios  = (C "PgBios")
    NavCheck = (C "PgCheck")
    NavStab  = (C "PgStab")
    NavMeas  = (C "PgMeas")
    NavNo    = (C "PgNo")
    NavSrc   = (C "PgSrc")
}
foreach ($navName in $pages.Keys) {
    $nav = C $navName
    $nav.Add_Checked({
        param($sender, $e)
        foreach ($k in $pages.Keys) {
            $pages[$k].Visibility = if ($k -eq $sender.Name) { "Visible" } else { "Collapsed" }
        }
    }.GetNewClosure())
}

# ===========================================================================
# Busqueda
# ===========================================================================
function Update-Filter {
    $q = $TxtSearch.Text.Trim()
    $mode = if ((C "FilTodo").IsChecked) { "todo" } elseif ((C "FilDone").IsChecked) { "done" } else { "all" }
    foreach ($tc in $script:TweakControls) {
        $hay = ($tc.Data.Name + " " + $tc.Data.Desc + " " + $tc.Data.Impact)
        if ($null -ne $tc.State) { $hay += " " + $tc.State.Detail + " " + $tc.State.Label }
        $okSearch = ($q -eq "" -or $hay -like "*$q*")
        $code = if ($null -ne $tc.State) { $tc.State.Code } else { "na" }
        $okFilter = switch ($mode) {
            "done"  { $code -eq "ok" }
            "todo"  { $code -ne "ok" }
            default { $true }
        }
        $tc.Card.Visibility = if ($okSearch -and $okFilter) { "Visible" } else { "Collapsed" }
    }
}

$TxtSearch.Add_TextChanged({ Update-Filter })
(C "FilAll").Add_Checked({ Update-Filter })
(C "FilTodo").Add_Checked({ Update-Filter })
(C "FilDone").Add_Checked({ Update-Filter })

# ===========================================================================
# Botones
# ===========================================================================
(C "BtnDetect").Add_Click({ Invoke-Detect })

(C "BtnMissing").Add_Click({
    $n = 0
    foreach ($tc in $script:TweakControls) {
        $code = if ($null -ne $tc.State) { $tc.State.Code } else { "na" }
        $sel = ($code -eq "no" -or $code -eq "partial")
        $tc.Check.IsChecked = $sel
        if ($sel) { $n++ }
    }
    Write-Log "Marcados $n ajustes sin aplicar o parciales. Revisa la lista antes de aplicar: no todos valen la pena."
})

(C "BtnNone").Add_Click({
    foreach ($tc in $script:TweakControls) { $tc.Check.IsChecked = $false }
    Write-Log "Todo desmarcado."
})

(C "BtnReport").Add_Click({
    try {
        $f = Join-Path ([Environment]::GetFolderPath("Desktop")) ("CS2-TuningKit-reporte-" + (Get-Date -Format "yyyyMMdd-HHmm") + ".txt")
        $sb = New-Object System.Text.StringBuilder
        [void]$sb.AppendLine("CS2 Tuning Kit - reporte")
        [void]$sb.AppendLine((Get-Date -Format "yyyy-MM-dd HH:mm:ss"))
        [void]$sb.AppendLine("")
        foreach ($l in (Get-FaceitStatus)) { [void]$sb.AppendLine($l) }
        [void]$sb.AppendLine("")
        [void]$sb.AppendLine("=== AJUSTES DE WINDOWS ===")
        foreach ($tc in $script:TweakControls) {
            $st = $tc.State
            if ($null -eq $st) { $st = New-State "na" "sin detectar" }
            [void]$sb.AppendLine("[$($st.Label)] $($tc.Data.Name)")
            [void]$sb.AppendLine("      $($st.Detail)")
        }
        [void]$sb.AppendLine("")
        [void]$sb.AppendLine("=== WINDOWS DEFENDER ===")
        foreach ($l in (Get-DefenderInfo)) { [void]$sb.AppendLine($l) }
        [void]$sb.AppendLine("")
        [void]$sb.AppendLine("=== STEAM Y CS2 ===")
        foreach ($l in (Get-CS2Info)) { [void]$sb.AppendLine($l) }
        [void]$sb.AppendLine("")
        [void]$sb.AppendLine("=== CHECKLIST BIOS ===")
        foreach ($cb in $script:ChkControls) {
            $m = if ($cb.IsChecked) { "[x]" } else { "[ ]" }
            [void]$sb.AppendLine("$m $($cb.Content)")
        }
        Set-Content -Path $f -Value $sb.ToString() -Encoding UTF8
        Write-Log "Reporte guardado en: $f"
    } catch { Write-Log "No se pudo exportar: $($_.Exception.Message)" }
})

(C "BtnRestore").Add_Click({
    Write-Log "Creando punto de restauracion..."
    $r = New-SystemRestorePoint
    if ($r -eq $true) { Write-Log "   Listo. (Windows limita a 1 cada 24h; si ya hiciste uno hoy lo omite.)" }
    else { Write-Log "   No se pudo crear: $r" }
})

(C "BtnRecom").Add_Click({
    foreach ($tc in $script:TweakControls) { $tc.Check.IsChecked = ($recommended -contains $tc.Data.Id) }
    Write-Log "Marcados los 4 ajustes con impacto medible. El resto queda a tu criterio."
})

(C "BtnApply").Add_Click({
    $n = 0
    foreach ($tc in $script:TweakControls) {
        if ($tc.Check.IsChecked) {
            $n++
            Write-Log "Aplicando: $($tc.Data.Name)"
            try { & $tc.Data.Fn $true } catch { Write-Log "   ERROR: $($_.Exception.Message)" }
        }
    }
    if ($n -eq 0) { Write-Log "No hay nada activado."; return }
    Write-Log "$n aplicados. GameDVR y telemetria se completan al cerrar sesion. HAGS requiere REINICIO."
    Invoke-Detect -Quiet $true
    Write-Log "Estado re-detectado."
})

(C "BtnRevert").Add_Click({
    $n = 0
    foreach ($tc in $script:TweakControls) {
        if ($tc.Check.IsChecked) {
            $n++
            Write-Log "Revirtiendo: $($tc.Data.Name)"
            try { & $tc.Data.Fn $false } catch { Write-Log "   ERROR: $($_.Exception.Message)" }
        }
    }
    if ($n -eq 0) { Write-Log "No hay nada activado."; return }
    Write-Log "$n revertidos."
    Invoke-Detect -Quiet $true
    Write-Log "Estado re-detectado."
})

(C "BtnWinUtil").Add_Click({
    $cmd = 'irm "https://christitus.com/win" | iex'
    Write-Log "WinUtil es un proyecto aparte de Chris Titus Tech, no de este script."
    Write-Log "Comando oficial (ejecutalo tu en PowerShell como admin):"
    Write-Log "   $cmd"
    Write-Log "OJO: dentro de WinUtil NO toques Windows Update ni Core Isolation. Para Defender usa la pestana 'Defender y juego', que lo hace por escalones y reversible."
    try { [System.Windows.Clipboard]::SetText($cmd); Write-Log "   (Copiado al portapapeles. Este boton NO lo ejecuta.)" } catch { }
})

(C "BtnClear").Add_Click({ $TxtLog.Text = "" })

(C "BtnSaveChk").Add_Click({
    Save-Checklist
    [System.Windows.MessageBox]::Show("Checklist guardado en:`r`n$ChecklistPath", "CS2 Tuning Kit") | Out-Null
})

(C "BtnResetChk").Add_Click({
    foreach ($cb in $script:ChkControls) { $cb.IsChecked = $false }
    Update-Progress
})

$script:SecLines = @()
$script:StateLines = @()

function Update-SecPage {
    param([bool]$Quiet = $false)
    $lines = New-Object System.Collections.Generic.List[string]
    foreach ($l in (Get-FaceitChecks))      { $lines.Add($l) }
    $lines.Add("")
    foreach ($l in (Get-WindowsUpdateInfo)) { $lines.Add($l) }
    $script:SecLines = $lines
    Render-Lines $PanelSec $lines

    $faltan = 0
    foreach ($l in $lines) { if ($l.StartsWith("[FALTA]")) { $faltan++ } }
    $tf = C "TxtFaceit"
    $bf = C "BdFaceit"
    if ($faltan -eq 0) {
        $tf.Text = "FACEIT: todo en verde"
        $tf.Foreground = Br "#8FE3B4"
        $bf.Background = Br "#152318"
    } else {
        $tf.Text = "FACEIT: $faltan punto(s) pendientes"
        $tf.Foreground = Br "#FFAFA6"
        $bf.Background = Br "#261616"
    }
    if (-not $Quiet) {
        if ($faltan -eq 0) { Write-Log "Chequeo de seguridad: todo en verde. Detalle en la pestana 'FACEIT y Windows Update'." }
        else { Write-Log "Chequeo de seguridad: $faltan punto(s) pendientes. Detalle en la pestana 'FACEIT y Windows Update'." }
    }
}

function Update-StatePage {
    param([bool]$Quiet = $false)
    $script:StateLines = Get-SystemInfo
    Render-Lines $PanelState $script:StateLines
    if (-not $Quiet) { Write-Log "Estado del PC actualizado. Detalle en la pestana 'Estado del PC'." }
}

$script:DefLines = @()

function Update-DefPage {
    param([bool]$Quiet = $false)
    $script:DefLines = Get-DefenderInfo
    Render-Lines $PanelDefState $script:DefLines
    if (-not $Quiet) { Write-Log "Estado de Defender actualizado." }
}

(C "BtnDefRefresh").Add_Click({ Update-DefPage })

$script:CS2Lines = @()

function Update-CS2Page {
    param([bool]$Quiet = $false)
    $script:CS2Lines = Get-CS2Info
    Render-Lines $PanelCS2State $script:CS2Lines
    if (-not $Quiet) { Write-Log "Informacion de Steam y CS2 actualizada." }
}

(C "BtnCS2Refresh").Add_Click({ Update-CS2Page })

(C "BtnCS2Backup").Add_Click({
    Write-Log "Exportando configuracion de CS2..."
    try { Write-Log "   " + (Backup-CS2Config) } catch { Write-Log "   ERROR: $($_.Exception.Message)" }
    Write-Log "   Incluye los .vcfg de cada cuenta, los .cfg de la carpeta del juego y launch_options.txt"
})

(C "BtnCS2OpenCfg").Add_Click({
    $dirs = Get-CS2CfgDirs
    if ($dirs.Count -eq 0) { Write-Log "No encontre la carpeta de configuracion de CS2."; return }
    foreach ($d in $dirs) {
        Start-Process explorer.exe $d.Path
        Write-Log "Abriendo: $($d.Path)"
    }
    Write-Log "El archivo cs2_user_convars_0_slot0.vcfg tiene todos tus comandos cambiados del default."
})

(C "BtnCS2OpenGame").Add_Click({
    $root = Get-CS2GameRoot
    if (-not $root) { Write-Log "No encontre la carpeta del juego."; return }
    Start-Process explorer.exe $root
    Write-Log "Abriendo: $root"
})

(C "BtnCS2CopyOpts").Add_Click({
    $opts = "+fps_max 0 -refresh 300 -nojoy"
    try { [System.Windows.Clipboard]::SetText($opts) } catch { }
    Write-Log "Copiado al portapapeles: $opts"
    Write-Log "   Pegalo en: Biblioteca > clic derecho en CS2 > Propiedades > Opciones de lanzamiento."
    Write-Log "   La prioridad High dejala en el toggle IFEO de la seccion Windows, no con -high."
    Write-Log "   Si usas G-Sync con cap, cambia a: +fps_max 297 -refresh 300 -nojoy"
})

(C "BtnDefExcl").Add_Click({
    $root = Get-CS2GameRoot
    if (-not $root) { Write-Log "No encontre la carpeta de CS2. Abre Steam, verifica la instalacion y reintenta." }
    Write-Log "Agregando exclusiones de Defender (escalon 1, sin riesgo relevante)..."
    try { Invoke-DefenderExclusions -Apply $true; Write-Log "   Ruta excluida: $root" ; Write-Log "   Procesos excluidos: cs2.exe, steam.exe" }
    catch { Write-Log "   ERROR: $($_.Exception.Message)" }
    Update-DefPage -Quiet $true
})

(C "BtnDefExclOff").Add_Click({
    Write-Log "Quitando exclusiones de Defender..."
    try { Invoke-DefenderExclusions -Apply $false; Write-Log "   Listo." } catch { Write-Log "   ERROR: $($_.Exception.Message)" }
    Update-DefPage -Quiet $true
})

(C "BtnDefCloud").Add_Click({
    Write-Log "Bajando nube y envio de muestras al minimo (escalon 2)..."
    try { Invoke-DefenderCloud -Apply $true; Write-Log "   MAPS desactivado, muestras en 'nunca enviar'." } catch { Write-Log "   ERROR: $($_.Exception.Message)" }
    Update-DefPage -Quiet $true
})

(C "BtnDefCloudOff").Add_Click({
    Write-Log "Restaurando nube y envio de muestras a los valores de Windows..."
    try { Invoke-DefenderCloud -Apply $false; Write-Log "   Listo." } catch { Write-Log "   ERROR: $($_.Exception.Message)" }
    Update-DefPage -Quiet $true
})

(C "BtnDefLnk").Add_Click({
    Write-Log "Creando acceso directo de partida (escalon 3)..."
    try { Write-Log "   " + (New-GameLauncher -Apply $true) } catch { Write-Log "   ERROR: $($_.Exception.Message)" }
    Write-Log "   Ese acceso directo apaga el tiempo real, lanza CS2 y lo reactiva al cerrar el juego."
    Write-Log "   NO cierres la ventana de PowerShell que queda abierta: es la que reactiva Defender."
    Update-DefPage -Quiet $true
})

(C "BtnDefLnkOff").Add_Click({
    try { Write-Log (New-GameLauncher -Apply $false) } catch { Write-Log "   ERROR: $($_.Exception.Message)" }
    Update-DefPage -Quiet $true
})

(C "BtnDefOff").Add_Click({
    $r = [System.Windows.MessageBox]::Show(
        "Vas a apagar la proteccion en tiempo real de Windows Defender y va a quedar apagada hasta que la reactives." + [Environment]::NewLine + [Environment]::NewLine +
        "Defender aparece entre las caracteristicas de seguridad que recomienda FACEIT Anti-cheat." + [Environment]::NewLine + [Environment]::NewLine +
        "Antes de esto deberias haber probado las exclusiones (escalon 1), que dan casi el mismo resultado sin riesgo." + [Environment]::NewLine + [Environment]::NewLine +
        "Continuar bajo tu propio riesgo?",
        "Apagar Windows Defender",
        [System.Windows.MessageBoxButton]::YesNo,
        [System.Windows.MessageBoxImage]::Warning)
    if ($r -ne [System.Windows.MessageBoxResult]::Yes) { Write-Log "Cancelado. Defender sigue activo."; return }
    Write-Log "Apagando proteccion en tiempo real..."
    $still = Invoke-DefenderRealtime -Disable $true
    if ($still -eq $true) {
        Write-Log "   NO SE APAGO. La Proteccion contra manipulaciones (Tamper Protection) sigue activa."
        Write-Log "   Apagala a mano: Seguridad de Windows > Proteccion antivirus y contra amenazas >"
        Write-Log "   Administrar la configuracion > Proteccion contra manipulaciones. Luego reintenta."
    } else {
        Write-Log "   Apagada. Windows puede reactivarla sola tras un rato o al reiniciar: eso es esperado."
    }
    Update-DefPage -Quiet $true
})

(C "BtnDefOn").Add_Click({
    Write-Log "Reactivando proteccion en tiempo real..."
    $on = Invoke-DefenderRealtime -Disable $false
    if ($on -eq $true) { Write-Log "   Reactivada correctamente." }
    else { Write-Log "   No pude confirmar la reactivacion. Revisa Seguridad de Windows a mano." }
    Update-DefPage -Quiet $true
})

(C "BtnSecRefresh").Add_Click({ Update-SecPage })
(C "BtnStateRefresh").Add_Click({ Update-StatePage })

(C "BtnSecCopy").Add_Click({
    try { [System.Windows.Clipboard]::SetText(($script:SecLines -join "`r`n")); Write-Log "Chequeo de seguridad copiado al portapapeles." }
    catch { Write-Log "No se pudo copiar al portapapeles." }
})
(C "BtnStateCopy").Add_Click({
    try { [System.Windows.Clipboard]::SetText(($script:StateLines -join "`r`n")); Write-Log "Estado del PC copiado al portapapeles." }
    catch { Write-Log "No se pudo copiar al portapapeles." }
})

# ===========================================================================
# Resumen del equipo en la barra lateral
# ===========================================================================
try {
    $cpu = Get-CimInstance Win32_Processor | Select-Object -First 1
    (C "TxtCpu").Text = $cpu.Name.Trim()
} catch { }
try {
    $gpus = @(Get-CimInstance Win32_VideoController)
    $ded = $gpus | Where-Object { $_.Name -match "NVIDIA|GeForce|RTX|Radeon RX" } | Select-Object -First 1
    if ($ded) { (C "TxtGpu").Text = $ded.Name }
    elseif ($gpus.Count -gt 0) { (C "TxtGpu").Text = "$($gpus[0].Name)  (no detecte GPU dedicada)" }
} catch { }
try {
    $mods = @(Get-CimInstance Win32_PhysicalMemory)
    $tot = [math]::Round((($mods | Measure-Object -Property Capacity -Sum).Sum) / 1GB)
    $spd = ($mods | Select-Object -First 1).ConfiguredClockSpeed
    (C "TxtRam").Text = "$($mods.Count) x $([math]::Round($mods[0].Capacity/1GB))GB  =  ${tot}GB @ $spd MT/s"
} catch { }

Write-Log "CS2 Tuning Kit v7 - perfil FACEIT Ready."
Invoke-Detect
Update-SecPage -Quiet $true
Update-StatePage -Quiet $true
Update-DefPage -Quiet $true
Update-CS2Page -Quiet $true
Write-Log "Seguridad, estado del PC, Defender y CS2 cargados en sus pestanas."
Write-Log "El log solo se borra con 'Limpiar log'."

[void]$win.ShowDialog()
