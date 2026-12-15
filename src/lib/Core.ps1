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

function Invoke-Native {
    <#
        Corre un comando de Windows (powercfg, fsutil, sc.exe) y lanza un error si
        devuelve un codigo distinto de 0. Sin esto, un powercfg que falla deja el
        tweak como "aplicado" en el log aunque no haya cambiado nada.
    #>
    param([Parameter(Mandatory)][string]$FilePath, [string[]]$ArgumentList = @())
    # Local a la funcion: con Stop, PowerShell 5.1 convierte cualquier linea de stderr en excepcion.
    $ErrorActionPreference = "Continue"
    $out = & $FilePath @ArgumentList 2>&1
    if ($LASTEXITCODE -ne 0) {
        $msg = (($out | ForEach-Object { "$_" }) -join " ").Trim()
        throw "$FilePath $($ArgumentList -join ' ') fallo (codigo $LASTEXITCODE): $msg"
    }
    return $out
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
    return [pscustomobject]@{ Code = $Code; Label = (T $label); Detail = (T $Detail) }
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
            $start = switch ($e.Start) { "Auto" { "Automatic" } "Manual" { "Manual" } "Disabled" { "Disabled" } default { "Manual" } }
            Set-Service -Name $e.Name -StartupType $start -ErrorAction Stop
            # "Automatico (inicio retrasado)": Set-Service no lo sabe poner, sc.exe si.
            # Los respaldos de la v8.0 no traen Delayed y vuelven como Automatico.
            if ($start -eq "Automatic" -and $e.Delayed) { Invoke-Native "sc.exe" "config", $e.Name, "start=", "delayed-auto" | Out-Null }
            if ($e.Status -eq "Running") { Start-Service -Name $e.Name -ErrorAction SilentlyContinue }
        }
        "scheme"       { Invoke-Native "powercfg" "/setactive", $e.Guid | Out-Null }
        "powersetting" {
            Invoke-Native "powercfg" "/SETACVALUEINDEX", $e.Scheme, $e.Sub, $e.Setting, $e.Ac | Out-Null
            Invoke-Native "powercfg" "/SETDCVALUEINDEX", $e.Scheme, $e.Sub, $e.Setting, $e.Dc | Out-Null
            Invoke-Native "powercfg" "/SETACTIVE", "SCHEME_CURRENT" | Out-Null
        }
        "fsutil"    { Invoke-Native "fsutil" "behavior", "set", $e.Name, $e.Value | Out-Null }
        "hibernate" { Invoke-Native "powercfg" "/hibernate", $(if ($e.Enabled) { "on" } else { "off" }) | Out-Null }
        "mppref"    { $p = @{ $e.Name = $e.Value }; Set-MpPreference @p -ErrorAction Stop }
        "file" {
            # Archivo que creo o piso el kit (accesos directos): vuelve el original o se borra.
            if ($e.Existed) { [IO.File]::WriteAllBytes($e.Path, [Convert]::FromBase64String($e.Content)) }
            elseif (Test-Path -LiteralPath $e.Path) { Remove-Item -LiteralPath $e.Path -Force -ErrorAction Stop }
        }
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
    if (-not $w) { return }
    # Win32_Service dice "Auto" tambien para el inicio retrasado; el registro lo distingue.
    $delayed = (Get-Reg "HKLM:\SYSTEM\CurrentControlSet\Services\$Name" "DelayedAutostart") -eq 1
    Add-JournalEntry "svc:$Name" @{ Kind = "svc"; Name = $Name; Start = $w.StartMode; Delayed = $delayed; Status = [string]$w.State }
}

function Get-ProtectedDir {
    <#
        Carpeta para scripts que se ejecutan como administrador. Solo Administradores y
        SYSTEM pueden escribir en ella. Si un script que corre elevado vive en una carpeta
        del usuario (%LOCALAPPDATA%), cualquier programa sin permisos puede editarlo y
        conseguir administrador la proxima vez que lo abras.
    #>
    param([string]$Path = (Join-Path $env:ProgramData "CS2TuningKit"))
    if (Test-Path -LiteralPath $Path) {
        $item = Get-Item -LiteralPath $Path -Force
        if (-not $item.PSIsContainer -or ($item.Attributes -band [IO.FileAttributes]::ReparsePoint)) {
            throw "$Path existe pero no es una carpeta normal; no la uso para scripts de administrador."
        }
    } else {
        New-Item -Path $Path -ItemType Directory -Force | Out-Null
    }
    $admins = New-Object System.Security.Principal.SecurityIdentifier "S-1-5-32-544"
    $system = New-Object System.Security.Principal.SecurityIdentifier "S-1-5-18"
    $users  = New-Object System.Security.Principal.SecurityIdentifier "S-1-5-32-545"
    $inherit = [System.Security.AccessControl.InheritanceFlags]"ContainerInherit, ObjectInherit"
    $none = [System.Security.AccessControl.PropagationFlags]::None
    $acl = New-Object System.Security.AccessControl.DirectorySecurity
    $acl.SetOwner($admins)
    $acl.SetAccessRuleProtection($true, $false)   # sin permisos heredados de ProgramData
    $acl.AddAccessRule((New-Object System.Security.AccessControl.FileSystemAccessRule($admins, "FullControl", $inherit, $none, "Allow")))
    $acl.AddAccessRule((New-Object System.Security.AccessControl.FileSystemAccessRule($system, "FullControl", $inherit, $none, "Allow")))
    $acl.AddAccessRule((New-Object System.Security.AccessControl.FileSystemAccessRule($users, "ReadAndExecute", $inherit, $none, "Allow")))
    Set-Acl -LiteralPath $Path -AclObject $acl
    return $Path
}

function Backup-File {
    <# Respalda un archivo antes de crearlo o pisarlo, para que revertir lo deje como estaba. #>
    param([string]$Path)
    $existed = Test-Path -LiteralPath $Path -PathType Leaf
    $content = if ($existed) { [Convert]::ToBase64String([IO.File]::ReadAllBytes($Path)) } else { $null }
    Add-JournalEntry "file:$Path" @{ Kind = "file"; Path = $Path; Existed = $existed; Content = $content }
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
