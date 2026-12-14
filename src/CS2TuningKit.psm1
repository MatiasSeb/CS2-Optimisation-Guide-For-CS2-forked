# Modulo del CS2 Tuning Kit: junta las piezas de src/lib en un solo ambito,
# para que compartan el estado del respaldo y el perfil de hardware.
foreach ($f in "Core", "I18n", "Hardware", "Tweaks", "Diagnostics") {
    . (Join-Path $PSScriptRoot "lib\$f.ps1")
}
Export-ModuleMember -Function *
