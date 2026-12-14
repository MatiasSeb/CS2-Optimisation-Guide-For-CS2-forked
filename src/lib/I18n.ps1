# ===========================================================================
# Idioma: espanol (los textos del codigo) o ingles.
#
# Los textos se escriben en espanol, como siempre, y se traducen al mostrarlos
# con T. Las traducciones viven en src\data\i18n.<idioma>*.psd1 como pares
# @{ es = '...'; en = '...' }.
#   - Un texto con {0}, {1}... es un patron: "Con error: {0}" traduce cualquier
#     mensaje de esa forma, y lo que cae en cada hueco se traduce tambien.
#   - Las lineas de diagnostico ("[FALTA]  texto", "    texto") se traducen sin
#     la etiqueta ni la sangria, que se conservan.
#   - Un texto sin traduccion se muestra en espanol; tests\SelfTest.ps1 avisa.
# El idioma sale de settings.json o, si no hay, del idioma de Windows.
# ===========================================================================

$script:KitLangs = @("es", "en")
$script:KitLang = $null
$script:I18nDataDir = Join-Path $PSScriptRoot "..\data"
$script:I18nExact = $null
$script:I18nPatterns = $null
$script:I18nTemplates = $null

function Get-KitLanguage {
    if (-not $script:KitLang) { $script:KitLang = Get-DefaultKitLanguage }
    return $script:KitLang
}

function Get-DefaultKitLanguage {
    <# Idioma guardado en settings.json; si no hay, espanol en un Windows en espanol e ingles en cualquier otro. #>
    $p = Join-Path $script:StateDir "settings.json"
    if (Test-Path $p) {
        try {
            $s = Get-Content $p -Raw | ConvertFrom-Json
            if ($script:KitLangs -contains [string]$s.Lang) { return [string]$s.Lang }
        } catch { }
    }
    $ui = try { (Get-UICulture).TwoLetterISOLanguageName } catch { "es" }
    if ($ui -eq "es") { return "es" }
    return "en"
}

function Set-KitLanguage {
    <# Cambia el idioma de esta sesion. Con -Save queda guardado para las siguientes. #>
    param([Parameter(Mandatory)][ValidateSet("es", "en")][string]$Lang, [switch]$Save)
    $script:KitLang = $Lang
    $script:I18nExact = $null
    if ($Save) {
        $p = Join-Path $script:StateDir "settings.json"
        $s = [ordered]@{}
        if (Test-Path $p) {
            try { (Get-Content $p -Raw | ConvertFrom-Json).PSObject.Properties | ForEach-Object { $s[$_.Name] = $_.Value } } catch { }
        }
        $s["Lang"] = $Lang
        $s | ConvertTo-Json | Set-Content -Path $p -Encoding UTF8
    }
}

function Get-KitTranslationPairs {
    <# Pares es/<idioma> de todos los archivos de traduccion del idioma pedido. #>
    param([string]$Lang = (Get-KitLanguage))
    foreach ($f in @(Get-ChildItem $script:I18nDataDir -Filter "i18n.$Lang*.psd1" -File -ErrorAction SilentlyContinue | Sort-Object Name)) {
        foreach ($pair in (Import-PowerShellDataFile $f.FullName).Strings) {
            [pscustomobject]@{
                Es   = ([string]$pair.es).Replace("`r`n", "`n")
                To   = ([string]$pair[$Lang]).Replace("`r`n", "`n")
                File = $f.Name
            }
        }
    }
}

function Import-KitTranslations {
    $exact = New-Object 'System.Collections.Generic.Dictionary[string,string]' ([StringComparer]::Ordinal)
    $templates = New-Object 'System.Collections.Generic.Dictionary[string,string]' ([StringComparer]::Ordinal)
    $patterns = New-Object System.Collections.Generic.List[object]
    foreach ($p in (Get-KitTranslationPairs)) {
        if (-not $p.Es -or -not $p.To) { continue }
        if ($p.Es -match '\{\d\}') {
            $templates[$p.Es] = $p.To
            # [regex]::Escape deja "{0}" como "\{0}"; cada hueco pasa a un grupo con nombre.
            $rx = '^' + ([regex]::Escape($p.Es) -replace '\\\{(\d)\}', '(?<p$1>.*?)') + '$'
            $patterns.Add([pscustomobject]@{ Regex = New-Object regex($rx, [Text.RegularExpressions.RegexOptions]::Singleline); To = $p.To; Len = $p.Es.Length })
        } else { $exact[$p.Es] = $p.To }
    }
    $script:I18nExact = $exact
    $script:I18nTemplates = $templates
    # Primero los patrones con mas texto fijo: son los mas especificos.
    $script:I18nPatterns = @($patterns | Sort-Object Len -Descending)
}

function T {
    <# Traduce un texto al idioma activo. En espanol lo devuelve tal cual. #>
    param([AllowNull()][AllowEmptyString()][string]$Text)
    if ([string]::IsNullOrWhiteSpace($Text) -or (Get-KitLanguage) -eq "es") { return $Text }
    if ($null -eq $script:I18nExact) { Import-KitTranslations }
    return (Convert-KitText $Text 0)
}

function TF {
    <#
        Traduce una plantilla y rellena sus huecos: TF "{0} de {1} aplicados" 3 5.
        Los valores no se traducen; para eso, pasarlos por T antes.
    #>
    param([string]$Template, [Parameter(ValueFromRemainingArguments)][object[]]$Values)
    $tpl = $Template
    if ((Get-KitLanguage) -ne "es") {
        if ($null -eq $script:I18nExact) { Import-KitTranslations }
        $key = $Template.Replace("`r`n", "`n")
        $tr = $null
        if ($script:I18nTemplates.TryGetValue($key, [ref]$tr)) { $tpl = $tr }
        else {
            $parts = Split-KitPrefix $key
            if ($parts.Body -cne $key -and $script:I18nTemplates.TryGetValue($parts.Body, [ref]$tr)) { $tpl = $parts.Pre + $tr + $parts.Post }
        }
    }
    return [regex]::Replace($tpl, '\{(\d)\}', {
        param($m)
        $i = [int]$m.Groups[1].Value
        if ($Values -and $i -lt $Values.Count) { return [string]$Values[$i] }
        return $m.Value
    })
}

function Split-KitPrefix {
    <# Separa sangria y etiqueta ("[FALTA] ", "[!]     ") del texto a traducir. La etiqueta sale ya traducida. #>
    param([string]$Text)
    $m = [regex]::Match($Text, '^(\s*(?:\[[^\]]{1,10}\]\s*)?)(.*?)(\s*)$', [Text.RegularExpressions.RegexOptions]::Singleline)
    $pre = $m.Groups[1].Value
    $tag = [regex]::Match($pre, '\[[^\]]+\]')
    $out = $null
    if ($tag.Success -and $script:I18nExact.TryGetValue($tag.Value, [ref]$out)) { $pre = $pre.Replace($tag.Value, $out) }
    return [pscustomobject]@{ Pre = $pre; Body = $m.Groups[2].Value; Post = $m.Groups[3].Value }
}

function Convert-KitText {
    param([string]$Text, [int]$Depth)
    if ([string]::IsNullOrWhiteSpace($Text)) { return $Text }
    $s = $Text.Replace("`r`n", "`n")
    $out = $null
    if ($script:I18nExact.TryGetValue($s, [ref]$out)) { return $out }
    if ($s.Contains("`n")) {
        return (@($s -split "`n" | ForEach-Object { Convert-KitText $_ $Depth }) -join "`n")
    }

    $parts = Split-KitPrefix $s
    $pre = $parts.Pre; $body = $parts.Body; $post = $parts.Post
    if ($body -eq "") { return $Text }
    if ($body -cne $s -and $script:I18nExact.TryGetValue($body, [ref]$out)) { return $pre + $out + $post }

    if ($Depth -lt 4) {
        foreach ($p in $script:I18nPatterns) {
            $pm = $p.Regex.Match($body)
            if (-not $pm.Success) { continue }
            $res = [regex]::Replace($p.To, '\{(\d)\}', {
                param($x)
                $g = $pm.Groups["p" + $x.Groups[1].Value]
                if ($g.Success) { return (Convert-KitText $g.Value ($Depth + 1)) }
                return $x.Value
            })
            return $pre + $res + $post
        }
        # Detalles de estado tipo "Clave=valor  Clave2=valor2": se traduce cada parte y,
        # en cada "Clave=valor", la clave y el valor por separado.
        $segs = $body -split '  '
        if ($segs.Count -gt 1) {
            return $pre + (@($segs | ForEach-Object { Convert-KitText $_ ($Depth + 1) }) -join '  ') + $post
        }
        $kv = [regex]::Match($body, '^([^\s=]+)=(.+)$')
        if ($kv.Success) {
            $k = Convert-KitText $kv.Groups[1].Value ($Depth + 1)
            $v = Convert-KitText $kv.Groups[2].Value ($Depth + 1)
            return $pre + $k + '=' + $v + $post
        }
    }
    return $pre + $body + $post
}

function ConvertTo-KitLines {
    <# Traduce una lista de lineas de diagnostico. Devuelve un arreglo de strings. #>
    param($Lines)
    if ((Get-KitLanguage) -eq "es") { return @($Lines) }
    return @($Lines | ForEach-Object { T $_ })
}

function ConvertTo-KitXaml {
    <# Traduce los textos visibles del XAML (Title, Text, Content, Header, ToolTip) antes de cargarlo. #>
    param([string]$Xaml)
    if ((Get-KitLanguage) -eq "es") { return $Xaml }
    return [regex]::Replace($Xaml, '\b(Title|Text|Content|Header|ToolTip)="([^"]*)"', {
        param($m)
        $v = [System.Net.WebUtility]::HtmlDecode($m.Groups[2].Value)
        $t = T $v
        if ($t -ceq $v) { return $m.Value }
        return $m.Groups[1].Value + '="' + [System.Security.SecurityElement]::Escape($t).Replace("`n", "&#10;") + '"'
    })
}

function Test-KitTextIsSpanish {
    <# Heuristica para las pruebas: el texto tiene palabras que solo aparecen en espanol. #>
    param([string]$Text)
    return ($Text -match '(?i)\b(el|los|las|del|que|para|con|sin|esta|estan|tus?|una|pero|desde|cuando|puede|hace|aqui|ahora|antes|despues|nunca|siempre|tiene|hay|ninguna?|todos|esto|eso|mas|muy|solo|igual|segun|donde|como|porque|activad[oa]|desactivad[oa]|apagad[oa]|encendid[oa]|aplicad[oa]s?|configuracion|proteccion|opciones|ajustes?|equipo|carpeta|archivo|valor(es)?|respaldo|reinicio|seguridad)\b')
}
