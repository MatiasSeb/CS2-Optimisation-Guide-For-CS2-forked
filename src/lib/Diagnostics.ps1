# ===========================================================================
# Diagnostico: Defender, Steam/CS2, FACEIT, Windows Update, equipo
# ===========================================================================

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
    if (Test-Path $lnk) {
        $lnkArgs = try { (New-Object -ComObject WScript.Shell).CreateShortcut($lnk).Arguments } catch { "" }
        if ($lnkArgs -like "*$($script:StateDir)*") {
            $o.Add("[!]     Lo creo la v8.0 y su script esta en una carpeta que cualquier programa puede editar.")
            $o.Add("        Vuelve a crearlo con el boton de esta pestana para moverlo a una carpeta protegida.")
        } else { $o.Add("[OK]    Creado en el escritorio.") }
    }
    else { $o.Add("        No creado.") }

    return (ConvertTo-KitLines $o)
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
        try {
            $pr = Get-MpPreference -ErrorAction Stop
            Add-JournalEntry "mp:MAPSReporting" @{ Kind = "mppref"; Name = "MAPSReporting"; Value = [int]$pr.MAPSReporting }
            Add-JournalEntry "mp:SubmitSamplesConsent" @{ Kind = "mppref"; Name = "SubmitSamplesConsent"; Value = [int]$pr.SubmitSamplesConsent }
        } catch { }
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
    # Hasta la v8.0 el script vivia en %LOCALAPPDATA%, donde cualquier programa del usuario
    # podia editarlo; como el acceso directo lo corre como administrador, eso era una
    # escalada de privilegios. Ahora vive en una carpeta que solo pueden escribir los admins.
    $oldPs1 = Join-Path $script:StateDir "jugar-cs2.ps1"
    if (Test-Path $oldPs1) { Remove-Item $oldPs1 -Force }
    $ps1Dir = Join-Path $env:ProgramData "CS2TuningKit"
    $ps1 = Join-Path $ps1Dir "jugar-cs2.ps1"
    if (-not $Apply) {
        if (Test-Path $lnk) { Remove-Item $lnk -Force }
        if (Test-Path $ps1) { Remove-Item $ps1 -Force }
        return (T "Acceso directo y script eliminados.")
    }
    $cs2 = Get-CS2Path
    if (-not $cs2) { return (T "ERROR: no encontre cs2.exe en ninguna biblioteca de Steam.") }
    $hw = Get-HardwareProfile
    $mask = Get-GameAffinityMask $hw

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
Start-Process -FilePath "cmd.exe" -ArgumentList '/c start "CS2" /affinity __MASK__ "__CS2__" __OPTS__'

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
    # Los mensajes del script de partida salen en el idioma del kit.
    $body = [regex]::Replace($body, '(Write-Host |WindowTitle = )"([^"]*)"', { param($m) $m.Groups[1].Value + '"' + (T $m.Groups[2].Value) + '"' })
    $body = $body.Replace("__MASK__", $mask).Replace("__CS2__", $cs2).Replace("__OPTS__", (Get-RecommendedLaunchOptions $hw))
    [void](Get-ProtectedDir $ps1Dir)
    # Borrar antes de escribir: un archivo nuevo hereda los permisos de la carpeta, uno
    # existente conserva los suyos.
    if (Test-Path -LiteralPath $ps1) { Remove-Item -LiteralPath $ps1 -Force }
    Set-Content -Path $ps1 -Value $body -Encoding UTF8

    $wsh = New-Object -ComObject WScript.Shell
    $sc = $wsh.CreateShortcut($lnk)
    $sc.TargetPath = "$env:WINDIR\System32\WindowsPowerShell\v1.0\powershell.exe"
    $sc.Arguments = "-NoProfile -ExecutionPolicy Bypass -File `"$ps1`""
    $sc.WorkingDirectory = $ps1Dir
    $sc.IconLocation = "$cs2,0"
    $sc.Description = T "Lanza CS2 con Defender apagado y lo reactiva al cerrar"
    $sc.Save()

    # marcar el .lnk para que pida elevacion (UAC)
    try {
        $b = [System.IO.File]::ReadAllBytes($lnk)
        $b[0x15] = $b[0x15] -bor 0x20
        [System.IO.File]::WriteAllBytes($lnk, $b)
    } catch { }

    return (T "Creado: $lnk")
}


# --------------------------------------------------------------------------
# Steam y CS2: rutas, config, opciones de lanzamiento, prioridad
# --------------------------------------------------------------------------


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


function Backup-CS2Config {
    $dirs = Get-CS2CfgDirs
    if ($dirs.Count -eq 0) { return (T "No encontre ninguna carpeta de configuracion de CS2 en userdata de Steam.") }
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
    return (T "Respaldo de $n cuenta(s) en: $dest")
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

    return (ConvertTo-KitLines $o)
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
    return (ConvertTo-KitLines $o)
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
    return (ConvertTo-KitLines $o)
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
        $hw = Get-HardwareProfile
        $ddrTxt = if ($hw.Ddr) { "DDR$($hw.Ddr)" } else { "tipo desconocido" }
        switch ($hw.ExpoActive) {
            $true   { $o.Add("[OK]    $ddrTxt sobre la velocidad JEDEC: EXPO/XMP aplicado") }
            $false  { $o.Add("[!]     $ddrTxt a $($hw.RamSpeed) MT/s, velocidad JEDEC -> EXPO/XMP NO esta aplicado") }
            default { $o.Add("[?]     No pude saber si EXPO/XMP esta aplicado (tipo de RAM no reportado)") }
        }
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
    return (ConvertTo-KitLines $o)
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
