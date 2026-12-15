<#
    Arma el ZIP de distribucion: solo el kit, sin benchmarks/ ni archivos de desarrollo.
    Tambien escribe las notas de la version (seccion del CHANGELOG).

    Uso:  .\tools\Build-Release.ps1 [-OutDir dist]
#>
param([string]$OutDir = "dist")
$ErrorActionPreference = "Stop"
$root = Split-Path $PSScriptRoot
$version = (Import-PowerShellDataFile (Join-Path $root "src\CS2TuningKit.psd1")).ModuleVersion

# El tag que dispara el release tiene que coincidir con la version del modulo.
if ($env:GITHUB_REF_NAME -and $env:GITHUB_REF_NAME -ne "v$version") {
    throw "El tag $env:GITHUB_REF_NAME no coincide con ModuleVersion $version (src\CS2TuningKit.psd1)."
}

$name = "CS2-Tuning-Kit-v$version"
$out = Join-Path $root $OutDir
$stage = Join-Path $out $name
if (Test-Path $stage) { Remove-Item $stage -Recurse -Force }
New-Item $stage -ItemType Directory -Force | Out-Null

foreach ($item in "CS2-Tuning-Kit.ps1", "Ejecutar.cmd", "src", "README.md", "README.en.md", "LICENSE", "CHANGELOG.md", "docs") {
    Copy-Item (Join-Path $root $item) $stage -Recurse
}
# Las capturas no van en el ZIP, pero su aviso si: el README y docs/ lo enlazan y da el credito.
New-Item (Join-Path $stage "benchmarks") -ItemType Directory -Force | Out-Null
Copy-Item (Join-Path $root "benchmarks\NOTICE.md") (Join-Path $stage "benchmarks")

$zip = Join-Path $out "$name.zip"
if (Test-Path $zip) { Remove-Item $zip -Force }
Compress-Archive -Path $stage -DestinationPath $zip
Remove-Item $stage -Recurse -Force

# Hash para que cualquiera pueda comprobar que el ZIP es el que publico CI.
$hash = (Get-FileHash $zip -Algorithm SHA256).Hash.ToLower()
[IO.File]::WriteAllText((Join-Path $out "SHA256SUMS.txt"), "$hash  $name.zip`n")

$changelog = Get-Content (Join-Path $root "CHANGELOG.md") -Raw
$m = [regex]::Match($changelog, ('(?ms)^## ' + [regex]::Escape($version) + '\s*$(.*?)(?=^## |\z)'))
if (-not $m.Success) { throw "CHANGELOG.md no tiene una seccion '## $version'." }
$notes = @"
**Descarga ``$name.zip``**, descomprimelo y haz doble clic en ``Ejecutar.cmd``.
Si Windows muestra "Windows protegio tu PC", pulsa *Mas informacion* > *Ejecutar de todas formas*.

SHA256 del ZIP: ``$hash`` (tambien en ``SHA256SUMS.txt``). Para comprobarlo en PowerShell:
``(Get-FileHash .\$name.zip -Algorithm SHA256).Hash``

*English:* download ``$name.zip``, unzip it and double-click ``Ejecutar.cmd``. If Windows shows
"Windows protected your PC", press *More info* > *Run anyway*. The ZIP's SHA256 is the one above.
The kit opens in English on any Windows that is not in Spanish.

$($m.Groups[1].Value.Trim())
"@
# Sin BOM: GitHub lo mostraria como un caracter raro al inicio de las notas.
[IO.File]::WriteAllText((Join-Path $out "release-notes.md"), $notes)
Write-Host "$zip ($([math]::Round((Get-Item $zip).Length / 1KB)) KB)  SHA256 $hash"
