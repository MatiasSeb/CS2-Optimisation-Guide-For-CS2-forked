<#
    Resume las capturas de CapFrameX de benchmarks/ en una tabla Markdown.

    Por cada carpeta (un escenario de prueba) promedia sus corridas:
      FPS medio  = 1000 / media del frametime
      1% low     = 1000 / percentil 99 del frametime
      0.1% low   = 1000 / percentil 99.9 del frametime
    y lo compara contra la carpeta base (-Baseline).

    Uso:
      .\tools\Measure-Benchmarks.ps1 -Path .\benchmarks > benchmarks\RESULTS.md
#>
param(
    [Parameter(Mandatory)][string]$Path,
    [string]$Baseline = "1. fresh install"
)

$inv = [Globalization.CultureInfo]::InvariantCulture

function Get-Percentile([double[]]$Sorted, [double]$P) {
    $i = [math]::Min($Sorted.Length - 1, [math]::Ceiling($P * $Sorted.Length) - 1)
    return $Sorted[[math]::Max(0, $i)]
}

function Measure-Capture([string]$File) {
    # Los JSON pesan ~10 MB: se saca el arreglo con regex en vez de ConvertFrom-Json.
    $raw = [IO.File]::ReadAllText($File)
    $m = [regex]::Match($raw, '"MsBetweenPresents":\[([^\]]*)\]')
    if (-not $m.Success) { return $null }
    $ft = [double[]]($m.Groups[1].Value.Split(',') | ForEach-Object { [double]::Parse($_, $inv) })
    if ($ft.Length -lt 100) { return $null }
    $avg = ($ft | Measure-Object -Average).Average
    [Array]::Sort($ft)
    [pscustomobject]@{
        Avg    = 1000 / $avg
        Low1   = 1000 / (Get-Percentile $ft 0.99)
        Low01  = 1000 / (Get-Percentile $ft 0.999)
        Frames = $ft.Length
    }
}

$rows = foreach ($dir in Get-ChildItem -LiteralPath $Path -Directory) {
    $caps = @(Get-ChildItem -LiteralPath $dir.FullName -Filter *.json | ForEach-Object { Measure-Capture $_.FullName } | Where-Object { $_ })
    if ($caps.Count -eq 0) { continue }
    [pscustomobject]@{
        Name  = $dir.Name
        Runs  = $caps.Count
        Avg   = ($caps.Avg   | Measure-Object -Average).Average
        Low1  = ($caps.Low1  | Measure-Object -Average).Average
        Low01 = ($caps.Low01 | Measure-Object -Average).Average
        Spread = (($caps.Avg | Measure-Object -Maximum).Maximum - ($caps.Avg | Measure-Object -Minimum).Minimum)
    }
}

$base = $rows | Where-Object Name -eq $Baseline | Select-Object -First 1
function Fmt([double]$v) { return $v.ToString("0", $inv) }
function Delta([double]$v, [double]$b) {
    if (-not $b) { return "" }
    $d = 100 * ($v - $b) / $b
    return $d.ToString("+0.0;-0.0;0.0", $inv) + "%"
}

"| Escenario | Corridas | FPS medio | vs base | 1% low | vs base | 0.1% low | Dispersion entre corridas |"
"|---|---:|---:|---:|---:|---:|---:|---:|"
# Orden natural: "2." antes que "10.", y la serie "001." despues.
foreach ($r in ($rows | Sort-Object { $_.Name.StartsWith("0") }, { [int]([regex]::Match($_.Name, '^\d+').Value) })) {
    "| $($r.Name) | $($r.Runs) | $(Fmt $r.Avg) | $(Delta $r.Avg $base.Avg) | $(Fmt $r.Low1) | $(Delta $r.Low1 $base.Low1) | $(Fmt $r.Low01) | $(Fmt $r.Spread) |"
}
