# ===========================================================================
# Core: rutas, log a archivo, respaldo de valores originales, Steam/CS2
# ===========================================================================

$script:StateDir = Join-Path $env:LOCALAPPDATA "CS2TuningKit"
$script:LogDir   = Join-Path $script:StateDir "logs"
$script:BackupPath = Join-Path $script:StateDir "backup.json"
foreach ($d in @($script:StateDir, $script:LogDir)) {
    if (-not (Test-Path $d)) { New-Item -Path $d -ItemType Directory -Force | Out-Null }
}

function Get-KitPath {
    param([ValidateSet("State", "Logs", "Backup", "Checklist")][string]$Name)
    switch ($Name) {
        "State"     { $script:StateDir }
        "Logs"      { $script:LogDir }
        "Backup"    { $script:BackupPath }
        "Checklist" { Join-Path $script:StateDir "bios_checklist.json" }
    }
}

function Write-KitLog {
    param([string]$Message, [ValidateSet("INFO", "WARN", "ERROR")][string]$Level = "INFO")
    $file = Join-Path $script:LogDir ("{0:yyyy-MM-dd}.log" -f (Get-Date))
    $line = "{0:yyyy-MM-dd HH:mm:ss} [{1}] {2}" -f (Get-Date), $Level, $Message
    try { Add-Content -Path $file -Value $line -Encoding UTF8 } catch { }
}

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
        "skip"    { "NO APLICA" }
        default   { "NO DISPONIBLE" }
    }
    return [pscustomobject]@{ Code = $Code; Label = $label; Detail = $Detail }
}

# ---------------------------------------------------------------------------
# Respaldo de valores originales
#
# Mientras un tweak se aplica (Invoke-Journaled), cada helper de escritura
# guarda en backup.json el valor que habia ANTES, una sola vez por tweak.
# Revertir reproduce esos valores; si no hay respaldo (tweak aplicado por
# una version vieja o por otra herramienta) se vuelve al default de Windows.
# ---------------------------------------------------------------------------

$script:CurrentTweak = $null

function Get-Journal {
    if (-not (Test-Path $script:BackupPath)) { return @() }
    # En 5.1 ConvertFrom-Json emite el arreglo como un solo objeto: se asigna antes de envolver.
    try { $data = Get-Content $script:BackupPath -Raw | ConvertFrom-Json; return @($data) }
    catch {
        # No pisar un respaldo ilegible: se aparta y se empieza de cero.
        $bad = $script:BackupPath + ".corrupt-" + (Get-Date -Format "yyyyMMddHHmmss")
        Move-Item $script:BackupPath $bad -Force
        Write-KitLog "backup.json ilegible, movido a $bad" "WARN"
        return @()
    }
}

function Save-Journal {
    param([object[]]$Entries)
    if ($Entries.Count -eq 0) { Remove-Item $script:BackupPath -Force -ErrorAction SilentlyContinue; return }
    ConvertTo-Json -InputObject @($Entries) -Depth 5 | Set-Content -Path $script:BackupPath -Encoding UTF8
}

function Add-JournalEntry {
    param([string]$Key, [hashtable]$Entry)
    if (-not $script:CurrentTweak) { return }
    $j = Get-Journal
    if ($j | Where-Object { $_.Tweak -eq $script:CurrentTweak -and $_.Key -eq $Key }) { return }
    $Entry.Tweak = $script:CurrentTweak
    $Entry.Key   = $Key
    $Entry.Time  = (Get-Date).ToString("s")
    Save-Journal (@($j) + [pscustomobject]$Entry)
}

function Invoke-Journaled {
    param([string]$Id, [scriptblock]$Action)
    $script:CurrentTweak = $Id
    try { & $Action } finally { $script:CurrentTweak = $null }
}

function Get-JournaledIds {
    return @(Get-Journal | Select-Object -ExpandProperty Tweak -Unique)
}

function Restore-JournalEntry {
    param($e)
    switch ($e.Kind) {
        "reg" {
            if (-not $e.Existed) { Remove-ItemProperty -Path $e.Path -Name $e.Name -ErrorAction SilentlyContinue; return }
            if (-not (Test-Path $e.Path)) { New-Item -Path $e.Path -Force | Out-Null }
            $v = switch ($e.Type) {
                "Binary"      { [byte[]]$e.Value }
                "MultiString" { [string[]]$e.Value }
                "QWord"       { [int64]$e.Value }
                "DWord"       { [int32]$e.Value }
                default       { $e.Value }
            }
            Set-ItemProperty -Path $e.Path -Name $e.Name -Value $v -Type $e.Type -Force
        }
        "svc" {
            # shortcut: "Automatico (inicio retrasado)" vuelve como Automatico, el retraso no se respalda.
            $start = switch ($e.Start) { "Auto" { "Automatic" } "Manual" { "Manual" } "Disabled" { "Disabled" } default { "Manual" } }
            Set-Service -Name $e.Name -StartupType $start -ErrorAction Stop
            if ($e.Status -eq "Running") { Start-Service -Name $e.Name -ErrorAction SilentlyContinue }
        }
        "scheme"       { powercfg /setactive $e.Guid | Out-Null }
        "powersetting" {
            powercfg /SETACVALUEINDEX $e.Scheme $e.Sub $e.Setting $e.Ac | Out-Null
            powercfg /SETDCVALUEINDEX $e.Scheme $e.Sub $e.Setting $e.Dc | Out-Null
            powercfg /SETACTIVE SCHEME_CURRENT | Out-Null
        }
        "fsutil"    { fsutil behavior set $e.Name $e.Value | Out-Null }
        "hibernate" { if ($e.Enabled) { powercfg /hibernate on | Out-Null } else { powercfg /hibernate off | Out-Null } }
        "mppref"    { $p = @{ $e.Name = $e.Value }; Set-MpPreference @p -ErrorAction Stop }
        default     { throw "Tipo de respaldo desconocido: $($e.Kind)" }
    }
}

function Restore-Journal {
    <# Restaura los valores originales de un tweak. Devuelve $true si habia respaldo. #>
    param([string]$Id)
    $j = Get-Journal
    $mine = @($j | Where-Object { $_.Tweak -eq $Id })
    if ($mine.Count -eq 0) { return $false }
    [array]::Reverse($mine)
    $failed = @()
    foreach ($e in $mine) {
        try { Restore-JournalEntry $e }
        catch { $failed += $e; Write-KitLog "No se pudo restaurar $($e.Key) de '$Id': $($_.Exception.Message)" "ERROR" }
    }
    # Lo que fallo se queda en el respaldo para reintentar, nunca se pierde.
    Save-Journal (@($j | Where-Object { $_.Tweak -ne $Id }) + $failed)
    if ($failed.Count -gt 0) { throw "$($failed.Count) valor(es) de '$Id' no se pudieron restaurar; siguen en el respaldo." }
    return $true
}

# --- Helpers de escritura que respaldan antes de tocar --------------------

function Set-RegValue {
    param([string]$Path, [string]$Name, $Value, [string]$Type = "DWord")
    Backup-RegValue $Path $Name
    if (-not (Test-Path $Path)) { New-Item -Path $Path -Force | Out-Null }
    Set-ItemProperty -Path $Path -Name $Name -Value $Value -Type $Type -Force
}

function Remove-RegValue {
    param([string]$Path, [string]$Name)
    Backup-RegValue $Path $Name
    Remove-ItemProperty -Path $Path -Name $Name -ErrorAction SilentlyContinue
}

function Backup-RegValue {
    param([string]$Path, [string]$Name)
    if (-not $script:CurrentTweak) { return }
    $existed = $false; $value = $null; $type = $null
    if (Test-Path $Path) {
        $key = Get-Item -Path $Path
        if ($key.GetValueNames() -contains $Name) {
            $existed = $true
            $value = $key.GetValue($Name, $null, "DoNotExpandEnvironmentNames")
            $type = [string]$key.GetValueKind($Name)
        }
    }
    Add-JournalEntry "reg:$Path\$Name" @{ Kind = "reg"; Path = $Path; Name = $Name; Existed = $existed; Value = $value; Type = $type }
}

function Backup-Service {
    param([string]$Name)
    $w = Get-CimInstance Win32_Service -Filter "Name='$Name'" -ErrorAction SilentlyContinue
    if ($w) { Add-JournalEntry "svc:$Name" @{ Kind = "svc"; Name = $Name; Start = $w.StartMode; Status = [string]$w.State } }
}

function Get-ActiveSchemeGuid {
    return ([regex]::Match(((powercfg /getactivescheme) -join " "), '[0-9a-fA-F]{8}(-[0-9a-fA-F]{4}){3}-[0-9a-fA-F]{12}')).Value
}

function Get-PowerSettingIndex {
    <# Devuelve @(AC, DC) del ajuste en el plan activo, o $null. #>
    param([string]$Sub, [string]$Setting)
    $out = (powercfg /QUERY SCHEME_CURRENT $Sub $Setting) -join "`n"
    $m = [regex]::Matches($out, '0x([0-9a-fA-F]{8})')
    if ($m.Count -lt 2) { return $null }
    return @([convert]::ToInt32($m[$m.Count - 2].Groups[1].Value, 16), [convert]::ToInt32($m[$m.Count - 1].Groups[1].Value, 16))
}

function Get-FsutilValue {
    param([string]$Name)
    $raw = (fsutil behavior query $Name) -join " "
    return [int]([regex]::Match($raw, '=\s*(\d)').Groups[1].Value)
}

# ---------------------------------------------------------------------------
# Steam y CS2: rutas
# ---------------------------------------------------------------------------

function Get-SteamPath {
    $p = Get-Reg "HKCU:\Software\Valve\Steam" "SteamPath"
    if (-not $p) { $p = Get-Reg "HKLM:\SOFTWARE\WOW6432Node\Valve\Steam" "InstallPath" }
    if (-not $p) { $p = Get-Reg "HKLM:\SOFTWARE\Valve\Steam" "InstallPath" }
    if ($p) { return ($p -replace '/', '\') }
    $fallback = "C:\Program Files (x86)\Steam"
    if (Test-Path $fallback) { return $fallback }
    return $null
}

function Get-CS2Path {
    $rel = "steamapps\common\Counter-Strike Global Offensive\game\bin\win64\cs2.exe"
    $steam = Get-SteamPath
    if (-not $steam) { return $null }
    $candidates = @(Join-Path $steam $rel)
    $vdf = Join-Path $steam "steamapps\libraryfolders.vdf"
    if (Test-Path $vdf) {
        [regex]::Matches((Get-Content $vdf -Raw), '"path"\s*"([^"]+)"') | ForEach-Object {
            $candidates += (Join-Path ($_.Groups[1].Value -replace '\\\\', '\') $rel)
        }
    }
    foreach ($c in $candidates) { if (Test-Path $c) { return $c } }
    return $null
}

function Get-CS2GameRoot {
    $cs2 = Get-CS2Path
    if (-not $cs2) { return $null }
    # ...\Counter-Strike Global Offensive\game\bin\win64\cs2.exe -> ...\Counter-Strike Global Offensive
    return (Split-Path (Split-Path (Split-Path (Split-Path $cs2))))
}
