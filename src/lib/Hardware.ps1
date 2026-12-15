# ===========================================================================
# Deteccion de hardware: un solo perfil que usan los tweaks y las guias
# ===========================================================================

$script:HwCache = $null

function Get-HardwareProfile {
    param([switch]$Refresh)
    if ($script:HwCache -and -not $Refresh) { return $script:HwCache }

    $cpu  = Get-CimInstance Win32_Processor -ErrorAction SilentlyContinue | Select-Object -First 1
    $gpus = @(Get-CimInstance Win32_VideoController -ErrorAction SilentlyContinue)
    $mods = @(Get-CimInstance Win32_PhysicalMemory -ErrorAction SilentlyContinue)
    $enc  = Get-CimInstance Win32_SystemEnclosure -ErrorAction SilentlyContinue | Select-Object -First 1
    $hasBattery = [bool](Get-CimInstance Win32_Battery -ErrorAction SilentlyContinue)
    $disks = @(Get-PhysicalDisk -ErrorAction SilentlyContinue)
    $printers = @(Get-CimInstance Win32_Printer -ErrorAction SilentlyContinue | Where-Object { -not $_.Network -and $_.PortName -match '^(USB|LPT|COM|DOT4|WSD)' })

    $p = Get-HardwareFacts -CpuName $cpu.Name -Cores $cpu.NumberOfCores -Threads $cpu.NumberOfLogicalProcessors `
        -GpuNames ($gpus | ForEach-Object { $_.Name }) `
        -RamType ($mods | Select-Object -First 1).SMBIOSMemoryType -RamSpeed ($mods | Select-Object -First 1).ConfiguredClockSpeed `
        -RefreshRate (Get-NominalRefreshRate (($gpus | Measure-Object -Property CurrentRefreshRate -Maximum).Maximum)) `
        -IsLaptop ($hasBattery -or (@($enc.ChassisTypes) | Where-Object { $_ -in 8, 9, 10, 14, 31, 32 }))

    $p | Add-Member -NotePropertyMembers @{
        RamGB      = [math]::Round((($mods | Measure-Object -Property Capacity -Sum).Sum) / 1GB)
        RamModules = $mods.Count
        HasHdd     = [bool]($disks | Where-Object { $_.MediaType -eq "HDD" })
        HasPrinter = $printers.Count -gt 0
    }
    $script:HwCache = $p
    return $p
}

function Get-HardwareFacts {
    <#
        Parte pura (sin WMI) para poder probarla: recibe datos crudos y
        devuelve el perfil con sus etiquetas. Las guias filtran por esas
        etiquetas (When="amd,x3d", When="!nvidia", ...).
    #>
    param([string]$CpuName, [int]$Cores, [int]$Threads, [string[]]$GpuNames,
          [int]$RamType, [int]$RamSpeed, [int]$RefreshRate, [bool]$IsLaptop)

    $CpuName = "$CpuName".Trim()
    $isAmd   = $CpuName -match 'AMD|Ryzen'
    $isIntel = $CpuName -match 'Intel'
    $isX3D   = $CpuName -match 'X3D'
    # Zen 5 = Ryzen 9000; Zen 4 = Ryzen 7000 (los 8000G son APU Zen 4 tambien).
    $zen = if ($CpuName -match 'Ryzen \d+ (\d)\d{3}') { switch ($Matches[1]) { "9" { 5 } "7" { 4 } "8" { 4 } "5" { 3 } default { 0 } } } else { 0 }
    # Ryzen de escritorio: un CCD tiene hasta 8 nucleos.
    $ccds = if ($isAmd -and $Cores -gt 0) { [math]::Ceiling($Cores / 8) } else { 1 }
    # Intel hibrido: los P-cores tienen HT y los E-cores no, asi que hilos < 2 x nucleos.
    $pCores = $Cores
    $hybrid = $isIntel -and $Threads -gt $Cores -and $Threads -lt (2 * $Cores)
    if ($hybrid) { $pCores = $Threads - $Cores }
    $smt = $Threads -gt $Cores

    $dedicated = @($GpuNames | Where-Object { $_ -match 'NVIDIA|GeForce|RTX|GTX|Radeon RX|Arc' })
    $gpu = if ($dedicated.Count -gt 0) { $dedicated[0] } elseif (@($GpuNames).Count -gt 0) { @($GpuNames)[0] } else { "" }
    $gpuVendor = if ($gpu -match 'NVIDIA|GeForce|RTX|GTX') { "nvidia" } elseif ($gpu -match 'Radeon') { "radeon" } elseif ($gpu -match 'Arc') { "arc" } else { "otra" }

    # SMBIOS: 26 = DDR4, 34 = DDR5.
    $ddr = switch ($RamType) { 34 { 5 } 26 { 4 } default { 0 } }
    # Sin EXPO/XMP la RAM queda en JEDEC: DDR5 <= 4800, DDR4 <= 2666.
    $expo = switch ($ddr) { 5 { $RamSpeed -gt 4800 } 4 { $RamSpeed -gt 2666 } default { $null } }

    $tags = @()
    if ($isAmd)   { $tags += "amd" }
    if ($isIntel) { $tags += "intel" }
    if ($isX3D)   { $tags += "x3d" }
    if ($zen)     { $tags += "zen$zen" }
    if ($isAmd)   { $tags += "${ccds}ccd" }
    if ($hybrid)  { $tags += "hybrid" }
    if ($smt)     { $tags += "smt" }
    $tags += $gpuVendor
    if ($ddr)     { $tags += "ddr$ddr" }
    if ($expo -eq $true)  { $tags += "expo" }
    if ($expo -eq $false) { $tags += "jedec" }
    $tags += $(if ($IsLaptop) { "laptop" } else { "desktop" })
    if ($RefreshRate -ge 240) { $tags += "hz240" }

    return [pscustomobject]@{
        CpuName     = $CpuName
        Cores       = $Cores
        Threads     = $Threads
        PCores      = $pCores
        Ccds        = $ccds
        GpuName     = $gpu
        GpuVendor   = $gpuVendor
        Ddr         = $ddr
        RamSpeed    = $RamSpeed
        ExpoActive  = $expo
        RefreshRate = $RefreshRate
        IsLaptop    = $IsLaptop
        Tags        = $tags
    }
}

function Get-NominalRefreshRate {
    <# WMI trunca 143.98 Hz a 143: se lleva al valor comercial mas cercano (144). #>
    param([int]$Hz)
    foreach ($c in 60, 75, 100, 120, 144, 165, 170, 180, 200, 240, 280, 300, 360, 390, 480, 500, 540) {
        if ([math]::Abs($c - $Hz) -le 1) { return $c }
    }
    return $Hz
}

function Test-HardwareTag {
    <# When = "amd,x3d" (todas) o "!nvidia" (negacion). Vacio = siempre. #>
    param($Profile, [string]$When)
    if (-not $When) { return $true }
    foreach ($t in ($When -split ',')) {
        $t = $t.Trim()
        $neg = $t.StartsWith("!")
        $has = $Profile.Tags -contains $t.TrimStart("!")
        if ($has -eq $neg) { return $false }
    }
    return $true
}

function Get-GameAffinityMask {
    <#
        Mascara de hilos para lanzar CS2, segun la topologia:
          - X3D de dos CCD (7950X3D, 9950X3D...): solo el CCD con V-Cache (CCD0), sin el core 0.
          - Intel hibrido: solo P-cores, sin el core 0 (los E-cores meten latencia al hilo principal).
          - Resto: todos los hilos menos el core 0.
        El core 0 es donde Windows atiende la mayoria de interrupciones y DPCs.
    #>
    param($Profile)
    $perCore = if ($Profile.Threads -gt $Profile.Cores) { 2 } else { 1 }
    $last = $Profile.Threads - 1
    if ($Profile.Tags -contains "x3d" -and $Profile.Ccds -ge 2) {
        $last = [math]::Min($Profile.Threads, 8 * $perCore) - 1
    } elseif ($Profile.Tags -contains "hybrid") {
        $last = (2 * $Profile.PCores) - 1
    }
    $mask = [int64]0
    for ($i = $perCore; $i -le $last; $i++) { $mask = $mask -bor ([int64]1 -shl $i) }
    return "{0:X}" -f $mask
}

function Get-RecommendedLaunchOptions {
    param($Profile)
    $o = "+fps_max 0"
    if ($Profile.RefreshRate -gt 0) { $o += " -refresh $($Profile.RefreshRate)" }
    return "$o -nojoy"
}

function Expand-HardwareText {
    <# Reemplaza {CPU} {GPU} {HZ} {RAM} en los textos de las guias. #>
    param([string]$Text, $Profile)
    $ram = if ($Profile.Ddr) { T "DDR$($Profile.Ddr) a $($Profile.RamSpeed) MT/s" } else { "$($Profile.RamSpeed) MT/s" }
    $hz  = if ($Profile.RefreshRate) { "$($Profile.RefreshRate)" } else { "?" }
    return $Text.Replace("{CPU}", $Profile.CpuName).Replace("{GPU}", $Profile.GpuName).Replace("{HZ}", $hz).Replace("{RAM}", $ram).Replace("{CAP}", [string]([math]::Max(0, $Profile.RefreshRate - 3)))
}
