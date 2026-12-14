<#
.SYNOPSIS
    CS2 Tuning Kit: tuning de Windows para Counter-Strike 2, perfil FACEIT Ready.

.DESCRIPTION
    Sin parametros abre la interfaz grafica (pide administrador).
    Con parametros funciona por linea de comandos, sin ventana.

    Ningun tweak apaga HVCI, Secure Boot, fTPM, SVM/IOMMU ni Windows Update.
    Antes de cambiar algo se respalda el valor original en
    %LOCALAPPDATA%\CS2TuningKit\backup.json, y "Revertir" vuelve a ese valor.

.PARAMETER List
    Muestra cada tweak con su estado actual y si se recomienda para tu hardware.

.PARAMETER Apply
    Ids de tweaks a aplicar (ver -List), o "recommended".

.PARAMETER Revert
    Ids de tweaks a revertir a tu valor original.

.PARAMETER RestoreAll
    Restaura todo lo que este kit cambio, en orden inverso.

.PARAMETER Lang
    Idioma de esta ejecucion: es o en. Sin el, se usa el idioma guardado en la
    interfaz o, si no hay, el de Windows. / Language for this run: es or en.

.EXAMPLE
    .\CS2-Tuning-Kit.ps1
.EXAMPLE
    .\CS2-Tuning-Kit.ps1 -List
.EXAMPLE
    .\CS2-Tuning-Kit.ps1 -Apply recommended
.EXAMPLE
    .\CS2-Tuning-Kit.ps1 -Apply mouse,usbsus -Revert hags
.EXAMPLE
    .\CS2-Tuning-Kit.ps1 -RestoreAll
.EXAMPLE
    .\CS2-Tuning-Kit.ps1 -List -Lang en
#>
#Requires -Version 5.1
[CmdletBinding()]
param(
    [switch]$List,
    [string[]]$Apply,
    [string[]]$Revert,
    [switch]$RestoreAll,
    [ValidateSet("es", "en")][string]$Lang
)

if ($PSVersionTable.PSEdition -eq "Core") {
    # Antes de cargar el modulo no hay traducciones: el aviso va en los dos idiomas.
    Write-Host "Usa Windows PowerShell 5.1 (powershell.exe). PowerShell 7 no trae WPF ni los cmdlets de Defender igual." -ForegroundColor Red
    Write-Host "Use Windows PowerShell 5.1 (powershell.exe). PowerShell 7 lacks WPF and the same Defender cmdlets." -ForegroundColor Red
    exit 1
}
Import-Module (Join-Path $PSScriptRoot "src\CS2TuningKit.psd1") -Force
if ($Lang) { Set-KitLanguage $Lang }

$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltinRole]::Administrator)
$cli = $List -or $Apply -or $Revert -or $RestoreAll

if (-not $cli) {
    if (-not $isAdmin) {
        try {
            Start-Process -FilePath "powershell.exe" -Verb RunAs `
                -ArgumentList ("-NoProfile -ExecutionPolicy Bypass -File `"$PSCommandPath`"" + $(if ($Lang) { " -Lang $Lang" }))
        } catch {
            Add-Type -AssemblyName PresentationFramework
            [System.Windows.MessageBox]::Show((T "Necesita permisos de administrador. Vuelve a abrirlo y acepta el UAC."), "CS2 Tuning Kit") | Out-Null
        }
        exit
    }
    . (Join-Path $PSScriptRoot "src\ui\Gui.ps1")
    exit
}

# --------------------------------------------------------------------------
# Linea de comandos
# --------------------------------------------------------------------------
if (($Apply -or $Revert -or $RestoreAll) -and -not $isAdmin) {
    Write-Host (T "Aplicar o revertir necesita una consola de PowerShell abierta como administrador.") -ForegroundColor Red
    exit 1
}

$catalog = @(Get-TweakCatalog)

if ($List) {
    $hw = Get-HardwareProfile
    Write-Host (TF "Equipo: {0} | {1} | {2} Hz | {3}" $hw.CpuName $hw.GpuName $hw.RefreshRate ($hw.Tags -join ', '))
    $catalog | ForEach-Object {
        $st = Get-TweakState $_
        $rec = if ($_.Recommended) { T "si" } elseif ($_.FitReason) { T "no (hardware)" } else { "" }
        [pscustomobject][ordered]@{
            Id                  = $_.Id
            (T "Estado")        = $st.Label
            (T "Recomendado")   = $rec
            (T "Ajuste")        = $_.Name
        }
    } | Format-Table -AutoSize
}

$failed = 0
if ($Apply) {
    $ids = if ($Apply -contains "recommended") { $catalog | Where-Object Recommended | ForEach-Object Id } else { $Apply }
    foreach ($id in $ids) {
        try { [void](Set-Tweak -Id $id -Apply $true); Write-Host (TF "[OK]    {0} aplicado" $id) }
        catch { $failed++; Write-Host "[ERROR] ${id}: $($_.Exception.Message)" -ForegroundColor Red; Write-KitLog "${id}: $($_.Exception.Message)" "ERROR" }
    }
}
if ($Revert) {
    foreach ($id in $Revert) {
        try {
            $how = Set-Tweak -Id $id -Apply $false
            $msg = if ($how -eq 'original') { "[OK]    {0} revertido a tu valor original" } else { "[OK]    {0} revertido al default de Windows (no habia respaldo)" }
            Write-Host (TF $msg $id)
        } catch { $failed++; Write-Host "[ERROR] ${id}: $($_.Exception.Message)" -ForegroundColor Red; Write-KitLog "${id}: $($_.Exception.Message)" "ERROR" }
    }
}
if ($RestoreAll) {
    try {
        $done = @(Restore-AllTweaks)
        if ($done.Count -eq 0) { Write-Host (T "No habia nada respaldado.") } else { Write-Host (TF "[OK]    Restaurado: {0}" ($done -join ', ')) }
    } catch { $failed++; Write-Host "[ERROR] $($_.Exception.Message)" -ForegroundColor Red }
}
exit $failed
