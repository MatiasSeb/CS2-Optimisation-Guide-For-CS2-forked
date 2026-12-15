# ===========================================================================
# Tweaks de Windows: cada uno tiene Invoke-X (-Apply $true aplica, $false
# vuelve al default de Windows) y Test-X (detecta el estado actual).
# Las escrituras pasan por Set-RegValue / Remove-RegValue / Backup-*, que
# guardan el valor original para que "Revertir" vuelva a TU valor.
# ===========================================================================

$GUID_ULTIMATE = "e9a42b02-d5df-448d-aa00-03f14749eb61"
$GUID_BALANCED = "381b4222-f694-41f0-9685-ff5bb260df2e"
$GUID_HIGHPERF = "8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c"


function Invoke-PowerPlan {
    param([bool]$Apply)
    if ($Apply) {
        Add-JournalEntry "scheme" @{ Kind = "scheme"; Guid = (Get-ActiveSchemeGuid) }
        # -notmatch sobre la salida (un arreglo de lineas) filtraba lineas en vez de
        # responder si/no, y creaba una copia nueva del plan cada vez que se aplicaba.
        if (-not (Test-PowerSchemeListed $GUID_ULTIMATE)) { Invoke-Native "powercfg" "-duplicatescheme", $GUID_ULTIMATE | Out-Null }
        Invoke-Native "powercfg" "/setactive", $GUID_ULTIMATE | Out-Null
    } else {
        Invoke-Native "powercfg" "/setactive", $GUID_BALANCED | Out-Null
    }
}

function Test-PowerSchemeListed {
    param([string]$Guid, [string[]]$ListOutput = (powercfg /list))
    return ((@($ListOutput) -join "`n") -match [regex]::Escape($Guid))
}

function Invoke-GameDVR {
    param([bool]$Apply)
    $val = if ($Apply) { 0 } else { 1 }
    $p1 = "HKCU:\System\GameConfigStore"
    Set-RegValue -Path $p1 -Name "GameDVR_Enabled" -Value $val -Type DWord
    $p2 = "HKCU:\Software\Microsoft\Windows\CurrentVersion\GameDVR"
    Set-RegValue -Path $p2 -Name "AppCaptureEnabled" -Value $val -Type DWord
    $p3 = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\GameDVR"
    if ($Apply) {
        Set-RegValue -Path $p3 -Name "AllowGameDVR" -Value 0 -Type DWord
    } else {
        Remove-RegValue -Path $p3 -Name "AllowGameDVR"
    }
}

function Invoke-GameMode {
    param([bool]$Apply)
    $val = if ($Apply) { 1 } else { 0 }
    $p = "HKCU:\Software\Microsoft\GameBar"
    Set-RegValue -Path $p -Name "AutoGameModeEnabled" -Value $val -Type DWord
    Set-RegValue -Path $p -Name "AllowAutoGameMode" -Value $val -Type DWord
}

function Invoke-MouseAccel {
    param([bool]$Apply)
    $p = "HKCU:\Control Panel\Mouse"
    if ($Apply) {
        Set-RegValue -Path $p -Name "MouseSpeed"      -Value "0" -Type String
        Set-RegValue -Path $p -Name "MouseThreshold1" -Value "0" -Type String
        Set-RegValue -Path $p -Name "MouseThreshold2" -Value "0" -Type String
    } else {
        Set-RegValue -Path $p -Name "MouseSpeed"      -Value "1"  -Type String
        Set-RegValue -Path $p -Name "MouseThreshold1" -Value "6"  -Type String
        Set-RegValue -Path $p -Name "MouseThreshold2" -Value "10" -Type String
    }
}

function Invoke-Nagle {
    param([bool]$Apply)
    $base = "HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters\Interfaces"
    if (-not (Test-Path $base)) { return }
    Get-ChildItem $base | ForEach-Object {
        if ($Apply) {
            Set-RegValue -Path $_.PSPath -Name "TcpAckFrequency" -Value 1 -Type DWord
            Set-RegValue -Path $_.PSPath -Name "TCPNoDelay"      -Value 1 -Type DWord
        } else {
            Remove-RegValue -Path $_.PSPath -Name "TcpAckFrequency"
            Remove-RegValue -Path $_.PSPath -Name "TCPNoDelay"
        }
    }
}

function Invoke-NetworkThrottling {
    param([bool]$Apply)
    $p = "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile"
    if ($Apply) {
        Set-RegValue -Path $p -Name "NetworkThrottlingIndex" -Value ([int32]-1) -Type DWord
    } else {
        Set-RegValue -Path $p -Name "NetworkThrottlingIndex" -Value 10 -Type DWord
    }
}

function Invoke-PrioritySeparation {
    param([bool]$Apply)
    $val = if ($Apply) { 0x26 } else { 0x02 }
    Set-RegValue -Path "HKLM:\SYSTEM\CurrentControlSet\Control\PriorityControl" -Name "Win32PrioritySeparation" -Value $val -Type DWord
}

function Invoke-Telemetry {
    param([bool]$Apply)
    Invoke-ServiceToggle -Apply $Apply -Name "DiagTrack" -RevertStart "Manual"
}

function Invoke-HAGS {
    param([bool]$Apply)
    $val = if ($Apply) { 2 } else { 1 }
    $p = "HKLM:\SYSTEM\CurrentControlSet\Control\GraphicsDrivers"
    Set-RegValue -Path $p -Name "HwSchMode" -Value $val -Type DWord
}

function Invoke-VisualEffects {
    param([bool]$Apply)
    $val = if ($Apply) { 2 } else { 0 }
    $p = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\VisualEffects"
    Set-RegValue -Path $p -Name "VisualFXSetting" -Value $val -Type DWord
}

function Invoke-CS2AffinityShortcut {
    param([bool]$Apply)
    $desktop = [Environment]::GetFolderPath("Desktop")
    $lnkPath = Join-Path $desktop "CS2 (sin Core 0).lnk"
    if (-not $Apply) {
        if (Test-Path $lnkPath) { Remove-Item $lnkPath -Force }
        return
    }
    # Sin esto, "Restaurar todo" no sabia que el acceso directo lo habia creado el kit.
    Backup-File $lnkPath
    $cs2Path = Get-CS2Path
    $hw = Get-HardwareProfile
    $maskHex = Get-GameAffinityMask $hw
    $wsh = New-Object -ComObject WScript.Shell
    $sc = $wsh.CreateShortcut($lnkPath)
    $sc.TargetPath = "$env:WINDIR\System32\cmd.exe"
    if ($cs2Path) {
        $sc.Arguments = "/c start `"CS2`" /affinity $maskHex `"$cs2Path`" $(Get-RecommendedLaunchOptions $hw)"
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
        Checkpoint-Computer -Description (T "Antes de CS2 Tuning Kit") -RestorePointType "MODIFY_SETTINGS" -ErrorAction Stop
        return $true
    } catch { return $_.Exception.Message }
}

# --------------------------------------------------------------------------
# Tweaks adicionales (estilo WinUtil, todos compatibles con FACEIT)
# --------------------------------------------------------------------------

function Invoke-SystemResponsiveness {
    param([bool]$Apply)
    $p = "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile"
    $val = if ($Apply) { 0 } else { 20 }
    Set-RegValue -Path $p -Name "SystemResponsiveness" -Value $val -Type DWord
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
    Set-RegValue -Path $p -Name "GPU Priority" -Value 8 -Type DWord
    if ($Apply) {
        Set-RegValue -Path $p -Name "Priority" -Value 6 -Type DWord
        Set-RegValue -Path $p -Name "Scheduling Category" -Value "High"   -Type String
        Set-RegValue -Path $p -Name "SFIO Priority"       -Value "High"   -Type String
    } else {
        Set-RegValue -Path $p -Name "Priority" -Value 2 -Type DWord
        Set-RegValue -Path $p -Name "Scheduling Category" -Value "Medium" -Type String
        Set-RegValue -Path $p -Name "SFIO Priority"       -Value "Normal" -Type String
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
    $val = if ($Apply) { 1 } else { 0 }
    Set-RegValue -Path $p -Name "PowerThrottlingOff" -Value $val -Type DWord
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
    if ($Apply) {
        $cur = Get-PowerSettingIndex $USB_SUBGROUP $USB_SETTING
        if ($cur) { Add-JournalEntry "usb" @{ Kind = "powersetting"; Scheme = (Get-ActiveSchemeGuid); Sub = $USB_SUBGROUP; Setting = $USB_SETTING; Ac = $cur[0]; Dc = $cur[1] } }
    }
    Invoke-Native "powercfg" "/SETACVALUEINDEX", "SCHEME_CURRENT", $USB_SUBGROUP, $USB_SETTING, $val | Out-Null
    Invoke-Native "powercfg" "/SETDCVALUEINDEX", "SCHEME_CURRENT", $USB_SUBGROUP, $USB_SETTING, $val | Out-Null
    Invoke-Native "powercfg" "/SETACTIVE", "SCHEME_CURRENT" | Out-Null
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
    if ($Apply) {
        Add-JournalEntry "hibernate" @{ Kind = "hibernate"; Enabled = ((Get-Reg "HKLM:\SYSTEM\CurrentControlSet\Control\Power" "HibernateEnabled") -ne 0) }
        Invoke-Native "powercfg" "/hibernate", "off" | Out-Null
    } else { Invoke-Native "powercfg" "/hibernate", "on" | Out-Null }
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
    if (-not (Get-Service -Name $Name -ErrorAction SilentlyContinue)) {
        Write-KitLog "El servicio $Name no existe en este Windows; no hay nada que cambiar." "WARN"
        return
    }
    if ($Apply) {
        Backup-Service $Name
        # Que no se detenga ahora no importa (vuelve a arrancar deshabilitado); que no se
        # deshabilite si, y antes se perdia en silencio.
        Stop-Service -Name $Name -Force -ErrorAction SilentlyContinue
        Set-Service  -Name $Name -StartupType Disabled -ErrorAction Stop
    } else {
        Set-Service  -Name $Name -StartupType $RevertStart -ErrorAction Stop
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
    if ($Apply) {
        foreach ($n in "disablelastaccess", "disable8dot3") { Add-JournalEntry "fsutil:$n" @{ Kind = "fsutil"; Name = $n; Value = (Get-FsutilValue $n) } }
    }
    Invoke-Native "fsutil" "behavior", "set", "disablelastaccess", $v | Out-Null
    Invoke-Native "fsutil" "behavior", "set", "disable8dot3", $v | Out-Null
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
# Prioridad de cs2.exe (IFEO)
# --------------------------------------------------------------------------

function Invoke-CS2Priority {
    param([bool]$Apply)
    $p = "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options\cs2.exe\PerfOptions"
    if ($Apply) {
        Set-RegValue -Path $p -Name "CpuPriorityClass" -Value 3 -Type DWord
    } else {
        Remove-RegValue -Path $p -Name "CpuPriorityClass"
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

# ===========================================================================
# Catalogo de tweaks
# ===========================================================================
$script:Tweaks = @(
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
       Desc="Crea un .lnk en el escritorio que lanza CS2 sin el core 0 (donde Windows atiende interrupciones). La mascara se arma segun tu CPU: en X3D de dos CCD usa solo el CCD con V-Cache, en Intel hibrido solo P-cores. En los benchmarks fue el tweak de Windows con mas efecto: 1% low +7% al apagar el core 0 y -6% al volver a encenderlo. Steam debe estar abierto."
       Impact="Alto"; Fn={ param($a) Invoke-CS2AffinityShortcut -Apply $a }; Test={ Test-CS2Affinity } }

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

# Lo minimo con impacto medible; el resto queda a criterio de cada uno.
$script:Recommended = @("power", "mouse", "dvr", "gmode", "usbsus", "pthrot", "mmcss", "games", "affin")

# Reglas por hardware: devuelven $null si el tweak encaja con el equipo,
# o el motivo por el que NO se recomienda en este equipo (se puede aplicar igual).
$script:TweakFit = @{
    power   = { param($hw) if ($hw.IsLaptop) { "Portatil: Maximo rendimiento impide que la CPU baje de frecuencia y gasta bateria. Usalo solo enchufado." } }
    hiber   = { param($hw) if ($hw.IsLaptop) { "Portatil: sin hibernacion, si la bateria se agota pierdes lo que tenias abierto." } }
    usbsus  = { param($hw) if ($hw.IsLaptop) { "Portatil: los USB quedan siempre alimentados y la bateria dura menos." } }
    sysmain = { param($hw) if ($hw.HasHdd) { "Tienes un disco mecanico: ahi SysMain si acelera la carga de programas." } }
    spool   = { param($hw) if ($hw.HasPrinter) { "Hay una impresora local instalada: sin Spooler deja de funcionar." } }
    hags    = { param($hw) if ($hw.GpuVendor -eq "otra") { "No detecte una GPU dedicada: HAGS solo aplica a GPUs NVIDIA, AMD o Intel Arc con driver WDDM 2.7+." } }
    affin   = { param($hw) if ($hw.Threads -le 4) { "Con $($hw.Threads) hilos, quitar el core 0 le saca demasiada CPU al juego." } }
}

function Get-TweakCatalog {
    <# Tweaks con su regla de hardware ya evaluada (FitReason) y si van en "recomendados". #>
    param($Hardware = (Get-HardwareProfile))
    foreach ($t in $script:Tweaks) {
        $reason = if ($script:TweakFit.ContainsKey($t.Id)) { & $script:TweakFit[$t.Id] $Hardware } else { $null }
        $o = [pscustomobject]$t
        $o.Name = T $t.Name
        $o.Desc = T $t.Desc
        $o | Add-Member -NotePropertyMembers @{ FitReason = (T $reason); Recommended = (($script:Recommended -contains $t.Id) -and -not $reason) }
        $o
    }
}

function Get-TweakState {
    param($Tweak)
    try { $st = & $Tweak.Test } catch { $st = New-State "na" "Error al consultar: $($_.Exception.Message)" }
    if ($null -eq $st) { $st = New-State "na" "Sin resultado" }
    return $st
}

function Set-Tweak {
    <#
        Aplica o revierte un tweak por Id. Al revertir devuelve "original"
        si volvio a los valores respaldados, o "default" si no habia respaldo
        y se uso el valor por defecto de Windows.
    #>
    param([Parameter(Mandatory)][string]$Id, [Parameter(Mandatory)][bool]$Apply)
    $t = $script:Tweaks | Where-Object { $_.Id -eq $Id } | Select-Object -First 1
    if (-not $t) { throw "No existe el tweak '$Id'." }
    if ($Apply) {
        Write-KitLog "Aplicar $Id"
        Invoke-Journaled $Id { & $t.Fn $true }
        return "applied"
    }
    Write-KitLog "Revertir $Id"
    if (Restore-Journal $Id) { return "original" }
    & $t.Fn $false
    return "default"
}

function Restore-AllTweaks {
    <# Restaura todo lo respaldado, lo ultimo aplicado primero. Devuelve los Ids restaurados. #>
    $ids = @(Get-JournaledIds)
    [array]::Reverse($ids)
    foreach ($id in $ids) { Write-KitLog "Restaurar $id"; [void](Restore-Journal $id) }
    return $ids
}
