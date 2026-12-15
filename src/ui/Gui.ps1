# ===========================================================================
# Interfaz WPF. Se carga con dot-source desde CS2-Tuning-Kit.ps1, despues
# de importar el modulo: aqui solo hay presentacion y eventos.
# ===========================================================================

Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase, System.Xaml

$hw       = Get-HardwareProfile
$catalog  = @(Get-TweakCatalog -Hardware $hw)
$guides   = Import-PowerShellDataFile (Join-Path $PSScriptRoot "..\data\guides.psd1")
$biosData = Import-PowerShellDataFile (Join-Path $PSScriptRoot "..\data\bios-checklist.psd1")
$KitVersion = (Import-PowerShellDataFile (Join-Path $PSScriptRoot "..\CS2TuningKit.psd1")).ModuleVersion

try {
    $xamlText = ConvertTo-KitXaml (Get-Content (Join-Path $PSScriptRoot "MainWindow.xaml") -Raw)
    $reader = New-Object System.Xml.XmlNodeReader ([xml]$xamlText)
    $win = [Windows.Markup.XamlReader]::Load($reader)
} catch {
    [System.Windows.MessageBox]::Show((TF "Error cargando la interfaz:`r`n`r`n{0}" $_.Exception.Message), "CS2 Tuning Kit") | Out-Null
    exit
}

function C([string]$n) { return $win.FindName($n) }
$script:TagMissing = T "[FALTA]"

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
    $tb.Text = T $Text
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
    foreach ($raw in $Blocks) {
        if (-not (Test-HardwareTag $hw $raw.When)) { continue }
        $b = @{ T = $raw.T; X = (Expand-HardwareText (T $raw.X) $hw) }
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
        if ($l.StartsWith("[OK]"))                                   { $color = "#7FE0A8" }
        if ($l.StartsWith("[FALTA]") -or $l.StartsWith($script:TagMissing)) { $color = "#FFAFA6" }
        if ($l.StartsWith("[!]") -or $l.StartsWith("[?]"))            { $color = "#F0D08A" }
        $Panel.Children.Add((New-TB -Text $l -Color $color -Size 12 -Family "Consolas" -Top 1 -Bottom 1 -Left 4)) | Out-Null
    }
}

function Write-Log {
    param([string]$msg)
    $msg = T $msg
    Write-KitLog $msg.Trim()
    $ts = Get-Date -Format "HH:mm:ss"
    $TxtLog.Text += "[$ts] $msg`r`n"
    $LogScroll.ScrollToEnd()
}

# ===========================================================================
# Construir lista de tweaks
# ===========================================================================
$script:TweakControls = @()

foreach ($t in $catalog) {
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

    if ($t.FitReason) {
        $inner.Children.Add((New-TB -Text ("[!] No recomendado en tu equipo: " + $t.FitReason) -Color "#F0D08A" -Size 11.5 -Top 5 -Bottom 0)) | Out-Null
    }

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
        $st = Get-TweakState $tc.Data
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
    $TxtSummary.Text = T "$nOk aplicados  /  $($nPar + $nOth) a revisar  /  $nNo sin aplicar"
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

foreach ($g in $biosData.Groups) {
    if (-not (Test-HardwareTag $hw $g.When)) { continue }
    $PanelCheck.Children.Add((New-TB -Text (Expand-HardwareText (T $g.Name) $hw) -Color "#4C8DFF" -Size 13.5 -Weight "SemiBold" -Top 16 -Bottom 6)) | Out-Null
    foreach ($entry in $g.Items) {
        # Un item es texto, o @{ X = "texto"; When = "amd" } si depende del hardware.
        if ($entry -is [hashtable]) {
            if (-not (Test-HardwareTag $hw $entry.When)) { continue }
            $text = $entry.X
        } else { $text = $entry }
        $cb = New-Object System.Windows.Controls.CheckBox
        $cb.Style = $win.FindResource("Chk")
        # El estado se guarda con el texto en espanol, asi no se pierde al cambiar de idioma.
        $cb.Tag = Expand-HardwareText $text $hw
        $cb.Content = Expand-HardwareText (T $text) $hw
        $cb.Margin = New-Object System.Windows.Thickness(10,3,0,3)
        $PanelCheck.Children.Add($cb) | Out-Null
        $script:ChkControls += $cb
    }
}

function Update-Progress {
    $total = $script:ChkControls.Count
    $done = @($script:ChkControls | Where-Object { $_.IsChecked }).Count
    $pct = if ($total -gt 0) { [math]::Round(100 * $done / $total) } else { 0 }
    $TxtProgress.Text = T "$done de $total completados  ($pct%)"
}

foreach ($cb in $script:ChkControls) {
    $cb.Add_Checked({ Update-Progress })
    $cb.Add_Unchecked({ Update-Progress })
}

function Save-Checklist {
    $state = @{}
    foreach ($cb in $script:ChkControls) { $state[[string]$cb.Tag] = [bool]$cb.IsChecked }
    $state | ConvertTo-Json | Set-Content -Path (Get-KitPath Checklist) -Encoding UTF8
}

function Load-Checklist {
    if (-not (Test-Path (Get-KitPath Checklist))) { return }
    try {
        $state = Get-Content (Get-KitPath Checklist) -Raw | ConvertFrom-Json
        foreach ($cb in $script:ChkControls) {
            $k = [string]$cb.Tag
            if ($state.PSObject.Properties.Name -contains $k) { $cb.IsChecked = [bool]$state.$k }
        }
    } catch { }
}
Load-Checklist
Update-Progress

# ===========================================================================
# Render de guias
# ===========================================================================
Render-Guide $PanelGpu  ($guides.guiaGPU + $guides.guiaMonitor + $guides.pieFuente)
Render-Guide $PanelBios ($guides.guiaBIOS + $guides.pieFuente)
Render-Guide $PanelMeas ($guides.guiaMedir + $guides.pieFuente)
Render-Guide $PanelStab ($guides.guiaEstabilidad + $guides.pieFuente)
Render-Guide $PanelSrc  $guides.guiaFuentes
Render-Guide $PanelNo   ($guides.guiaNo + $guides.pieFuente)
Render-Guide $PanelDefGuide $guides.guiaDefenderTexto
Render-Guide $PanelCS2Guide $guides.guiaConfig
Render-Guide $PanelLaunch ($guides.guiaLaunch + $guides.pieFuente)
Render-Guide $PanelSet    ($guides.guiaSteam  + $guides.pieFuente)
Render-Guide $PanelInput  ($guides.guiaInput  + $guides.pieFuente)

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
# Idioma: se guarda y la ventana se vuelve a abrir en el idioma nuevo
# ===========================================================================
$script:KitEntry = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot "..\..\CS2-Tuning-Kit.ps1"))
(C "LangEs").IsChecked = ((Get-KitLanguage) -eq "es")
(C "LangEn").IsChecked = ((Get-KitLanguage) -eq "en")
function Switch-KitLanguage([string]$Lang) {
    if ($Lang -eq (Get-KitLanguage)) { return }
    Set-KitLanguage $Lang -Save
    Write-KitLog "Idioma: $Lang"
    if ($GuiSmokeTest) { return }
    # La ventana ya corre como administrador: la nueva hereda los permisos sin pedir UAC otra vez.
    Start-Process -FilePath "powershell.exe" -ArgumentList "-NoProfile -ExecutionPolicy Bypass -File `"$script:KitEntry`""
    $win.Close()
}
(C "LangEs").Add_Checked({ Switch-KitLanguage "es" })
(C "LangEn").Add_Checked({ Switch-KitLanguage "en" })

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
        $f = Join-Path ([Environment]::GetFolderPath("Desktop")) ((T "CS2-TuningKit-reporte-") + (Get-Date -Format "yyyyMMdd-HHmm") + ".txt")
        $sb = New-Object System.Text.StringBuilder
        [void]$sb.AppendLine((T "CS2 Tuning Kit - reporte"))
        [void]$sb.AppendLine((Get-Date -Format "yyyy-MM-dd HH:mm:ss"))
        [void]$sb.AppendLine("")
        foreach ($l in (Get-FaceitStatus)) { [void]$sb.AppendLine($l) }
        [void]$sb.AppendLine("")
        [void]$sb.AppendLine((T "=== AJUSTES DE WINDOWS ==="))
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
        [void]$sb.AppendLine((T "=== STEAM Y CS2 ==="))
        foreach ($l in (Get-CS2Info)) { [void]$sb.AppendLine($l) }
        [void]$sb.AppendLine("")
        [void]$sb.AppendLine((T "=== CHECKLIST BIOS ==="))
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
    if ($r -eq $true) { $script:RestorePointDone = $true; Write-Log "   Listo. (Windows limita a 1 cada 24h; si ya hiciste uno hoy lo omite.)" }
    else { Write-Log "   No se pudo crear: $r" }
})

(C "BtnRecom").Add_Click({
    $n = 0
    foreach ($tc in $script:TweakControls) { $tc.Check.IsChecked = $tc.Data.Recommended; if ($tc.Data.Recommended) { $n++ } }
    Write-Log "Marcados los $n ajustes recomendados para tu equipo. El resto queda a tu criterio."
    $skipped = @($script:TweakControls | Where-Object { $_.Data.FitReason } | ForEach-Object { $_.Data.Name })
    if ($skipped.Count -gt 0) { Write-Log "   No se marcan por tu hardware: $($skipped -join '; ')" }
})

function Confirm-TweakAction {
    <# Lista lo que se va a cambiar y pide confirmacion. Devuelve $true si el usuario acepta. #>
    param([object[]]$Controls, [string]$Header, [string]$Extra = "")
    $nl = [Environment]::NewLine
    $lines = @($Controls | ForEach-Object {
        if ($_.State) { TF "  - {0} (hoy: {1})" $_.Data.Name $_.State.Label } else { "  - $($_.Data.Name)" }
    })
    $msg = (TF $Header $Controls.Count) + "$nl$nl$($lines -join $nl)"
    if ($Extra) { $msg += "$nl$nl" + (T $Extra) }
    $msg += "$nl$nl" + (T "Continuar?")
    $r = [System.Windows.MessageBox]::Show($msg, "CS2 Tuning Kit", [System.Windows.MessageBoxButton]::YesNo, [System.Windows.MessageBoxImage]::Question)
    return ($r -eq [System.Windows.MessageBoxResult]::Yes)
}

(C "BtnApply").Add_Click({
    $sel = @($script:TweakControls | Where-Object { $_.Check.IsChecked })
    if ($sel.Count -eq 0) { Write-Log "No hay nada activado."; return }
    $extra = T "Cada valor original se guarda antes de cambiarlo y se puede deshacer con 'Revertir activados' o 'Restaurar todo'."
    if (-not $script:RestorePointDone) { $extra += " " + (T "Si es la primera vez, conviene crear antes un punto de restauracion.") }
    if (-not (Confirm-TweakAction $sel "Se van a aplicar {0} ajuste(s):" $extra)) { Write-Log "Cancelado. No se cambio nada."; return }
    $errors = @()
    foreach ($tc in $sel) {
        Write-Log "Aplicando: $($tc.Data.Name)"
        try { [void](Set-Tweak -Id $tc.Data.Id -Apply $true) }
        catch { $errors += $tc.Data.Name; Write-Log "   ERROR: $($_.Exception.Message)"; Write-KitLog "$($tc.Data.Id): $($_.Exception.Message)" "ERROR" }
    }
    Write-Log "$($sel.Count - $errors.Count) de $($sel.Count) aplicados. GameDVR y telemetria se completan al cerrar sesion. HAGS requiere REINICIO."
    if ($errors.Count -gt 0) { Write-Log "   Con error: $($errors -join '; '). El detalle esta arriba y en el log del dia." }
    Invoke-Detect -Quiet $true
    Write-Log "Estado re-detectado."
})

(C "BtnRevert").Add_Click({
    $sel = @($script:TweakControls | Where-Object { $_.Check.IsChecked })
    if ($sel.Count -eq 0) { Write-Log "No hay nada activado."; return }
    $extra = "Los que tengan respaldo vuelven a tu valor original; los demas, al valor por defecto de Windows."
    if (-not (Confirm-TweakAction $sel "Se van a revertir {0} ajuste(s):" $extra)) { Write-Log "Cancelado. No se cambio nada."; return }
    $errors = @()
    foreach ($tc in $sel) {
        Write-Log "Revirtiendo: $($tc.Data.Name)"
        try {
            $how = Set-Tweak -Id $tc.Data.Id -Apply $false
            if ($how -eq "original") { Write-Log "   Vuelto a tus valores originales (respaldo de antes de aplicar)." }
            else { Write-Log "   Sin respaldo: vuelto al valor por defecto de Windows." }
        } catch { $errors += $tc.Data.Name; Write-Log "   ERROR: $($_.Exception.Message)" }
    }
    Write-Log "$($sel.Count - $errors.Count) de $($sel.Count) revertidos."
    if ($errors.Count -gt 0) { Write-Log "   Con error: $($errors -join '; '). Lo que no se pudo restaurar sigue en el respaldo." }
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

(C "BtnRestoreAll").Add_Click({
    $ids = @(Get-JournaledIds)
    if ($ids.Count -eq 0) { Write-Log "No hay nada respaldado: este kit no ha cambiado nada todavia (o ya se restauro)."; return }
    $r = [System.Windows.MessageBox]::Show(
        (TF "Se van a restaurar los valores originales de: {0}." ($ids -join ', ')) + [Environment]::NewLine + [Environment]::NewLine + (T "Continuar?"),
        (T "Restaurar todo"), [System.Windows.MessageBoxButton]::YesNo, [System.Windows.MessageBoxImage]::Question)
    if ($r -ne [System.Windows.MessageBoxResult]::Yes) { return }
    try { $done = Restore-AllTweaks; Write-Log "Restaurado a tus valores originales: $($done -join ', ')." }
    catch { Write-Log "   ERROR: $($_.Exception.Message). Lo que no se pudo restaurar sigue en el respaldo." }
    Invoke-Detect -Quiet $true
    Update-DefPage -Quiet $true
})

(C "BtnLogs").Add_Click({ Start-Process explorer.exe (Get-KitPath Logs) })

(C "BtnSaveChk").Add_Click({
    Save-Checklist
    [System.Windows.MessageBox]::Show((TF "Checklist guardado en:`r`n{0}" (Get-KitPath Checklist)), "CS2 Tuning Kit") | Out-Null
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
    foreach ($l in $lines) { if ($l.StartsWith("[FALTA]") -or $l.StartsWith($script:TagMissing)) { $faltan++ } }
    $tf = C "TxtFaceit"
    $bf = C "BdFaceit"
    if ($faltan -eq 0) {
        $tf.Text = T "FACEIT: todo en verde"
        $tf.Foreground = Br "#8FE3B4"
        $bf.Background = Br "#152318"
    } else {
        $tf.Text = T "FACEIT: $faltan punto(s) pendientes"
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
    try { Write-Log ("   " + (Backup-CS2Config)) } catch { Write-Log "   ERROR: $($_.Exception.Message)" }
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
    $opts = Get-RecommendedLaunchOptions $hw
    try { [System.Windows.Clipboard]::SetText($opts) } catch { }
    Write-Log "Copiado al portapapeles: $opts"
    Write-Log "   Pegalo en: Biblioteca > clic derecho en CS2 > Propiedades > Opciones de lanzamiento."
    Write-Log "   La prioridad High dejala en el toggle IFEO de la seccion Windows, no con -high."
    if ($hw.RefreshRate -gt 0) { Write-Log "   Si usas G-Sync/FreeSync con cap, cambia a: +fps_max $($hw.RefreshRate - 3) -refresh $($hw.RefreshRate) -nojoy" }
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
    try { Invoke-Journaled "defcloud" { Invoke-DefenderCloud -Apply $true }; Write-Log "   MAPS desactivado, muestras en 'nunca enviar'." } catch { Write-Log "   ERROR: $($_.Exception.Message)" }
    Update-DefPage -Quiet $true
})

(C "BtnDefCloudOff").Add_Click({
    Write-Log "Restaurando nube y envio de muestras..."
    try {
        if (Restore-Journal "defcloud") { Write-Log "   Vuelto a tus valores originales." }
        else { Invoke-DefenderCloud -Apply $false; Write-Log "   Sin respaldo: vuelto a los valores por defecto de Windows." }
    } catch { Write-Log "   ERROR: $($_.Exception.Message)" }
    Update-DefPage -Quiet $true
})

(C "BtnDefLnk").Add_Click({
    Write-Log "Creando acceso directo de partida (escalon 3)..."
    try { Write-Log ("   " + (New-GameLauncher -Apply $true)) } catch { Write-Log "   ERROR: $($_.Exception.Message)" }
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
        (T "Vas a apagar la proteccion en tiempo real de Windows Defender y va a quedar apagada hasta que la reactives.") + [Environment]::NewLine + [Environment]::NewLine +
        (T "Defender aparece entre las caracteristicas de seguridad que recomienda FACEIT Anti-cheat.") + [Environment]::NewLine + [Environment]::NewLine +
        (T "Antes de esto deberias haber probado las exclusiones (escalon 1), que dan casi el mismo resultado sin riesgo.") + [Environment]::NewLine + [Environment]::NewLine +
        (T "Continuar bajo tu propio riesgo?"),
        (T "Apagar Windows Defender"),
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
    elseif ($gpus.Count -gt 0) { (C "TxtGpu").Text = T "$($gpus[0].Name)  (no detecte GPU dedicada)" }
} catch { }
try {
    $mods = @(Get-CimInstance Win32_PhysicalMemory)
    $tot = [math]::Round((($mods | Measure-Object -Property Capacity -Sum).Sum) / 1GB)
    $spd = ($mods | Select-Object -First 1).ConfiguredClockSpeed
    (C "TxtRam").Text = "$($mods.Count) x $([math]::Round($mods[0].Capacity/1GB))GB  =  ${tot}GB @ $spd MT/s"
} catch { }

Write-Log "CS2 Tuning Kit v$KitVersion - perfil FACEIT Ready."
Write-Log "Hardware detectado: $($hw.CpuName) | $($hw.GpuName) | $($hw.RefreshRate) Hz | etiquetas: $($hw.Tags -join ', ')"
Write-Log "Log en: $(Get-KitPath Logs)"
Invoke-Detect
Update-SecPage -Quiet $true
Update-StatePage -Quiet $true
Update-DefPage -Quiet $true
Update-CS2Page -Quiet $true
Write-Log "Seguridad, estado del PC, Defender y CS2 cargados en sus pestanas."
Write-Log "El log solo se borra con 'Limpiar log'."

# $GuiSmokeTest lo usa tests\SelfTest.ps1: construye toda la ventana sin mostrarla.
if ($GuiSmokeTest) { $GuiSmokeTest.Window = $win; $GuiSmokeTest.Log = $TxtLog.Text } else { [void]$win.ShowDialog() }
