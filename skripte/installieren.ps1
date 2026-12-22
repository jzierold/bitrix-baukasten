# Verteilt bitrix-design.css an das Bitrix-Desktop-Programm und die Browser-Erweiterung.
# Aufruf: installieren.ps1 [-Css <Datei>] [-Nur Beides|Desktop|Browser] [-Entfernen]
param([string]$Css, [ValidateSet('Beides','Desktop','Browser')][string]$Nur = 'Beides', [switch]$Entfernen)
$ErrorActionPreference = 'Stop'
$paket = Split-Path $PSScriptRoot -Parent
$heim = Join-Path $env:USERPROFILE 'Bitrix-Design'
$ext = Join-Path $heim 'erweiterung'
$sicher = Join-Path $heim 'sicherung'
$desktop = Join-Path $env:APPDATA 'Bitrix\Desktop\3.0'
$ziel = Join-Path $desktop 'user_style.css'
function Test-Eigen($datei) { (Test-Path -LiteralPath $datei) -and ((Get-Content -LiteralPath $datei -TotalCount 3 -Encoding UTF8) -join ' ') -match 'BITRIX-DESIGN' }

if ($Entfernen) {
  if (Test-Eigen $ziel) {
    $alt = Join-Path $sicher 'user_style-vorher.css'
    if (Test-Path -LiteralPath $alt) { Copy-Item -LiteralPath $alt -Destination $ziel -Force; 'DESKTOP: vorherige Datei wiederhergestellt.' }
    else { Remove-Item -LiteralPath $ziel -Confirm:$false; 'DESKTOP: Design entfernt.' }
  } else { 'DESKTOP: kein Design aus dem Baukasten gefunden, nichts geaendert.' }
  $d = Join-Path $ext 'design.css'
  if (Test-Path -LiteralPath $d) { Set-Content -LiteralPath $d -Value '/* leer */' -Encoding UTF8; 'BROWSER: Design geleert. Die Erweiterung kannst du auf der Erweiterungsseite ganz entfernen.' }
  'FERTIG: In Bitrix Strg+R druecken.'
  exit 0
}

if (-not $Css) {
  $down = (New-Object -ComObject Shell.Application).Namespace('shell:Downloads').Self.Path
  $orte = @($down, $paket) | Where-Object { $_ -and (Test-Path -LiteralPath $_) }
  $Css = Get-ChildItem -Path $orte -Filter 'bitrix-design*.css' -File | Sort-Object LastWriteTime -Descending | Select-Object -First 1 -ExpandProperty FullName
}
if (-not $Css -or -not (Test-Path -LiteralPath $Css)) { 'PROBLEM: Keine bitrix-design.css gefunden. Erst im Baukasten auf "Design speichern" klicken.'; exit 2 }
if (-not (Test-Eigen $Css)) { "PROBLEM: $Css stammt nicht aus dem Baukasten."; exit 3 }
"DATEI: $Css"
New-Item -ItemType Directory -Force -Path $ext, $sicher | Out-Null

if ($Nur -ne 'Browser') {
  if (Test-Path -LiteralPath $desktop) {
    if ((Test-Path -LiteralPath $ziel) -and -not (Test-Eigen $ziel)) { Copy-Item -LiteralPath $ziel -Destination (Join-Path $sicher 'user_style-vorher.css') -Force; 'DESKTOP: bisherige user_style.css gesichert.' }
    Copy-Item -LiteralPath $Css -Destination $ziel -Force
    # Eingeschobene Seiten bekommen das Design im Desktop-Programm nicht. Diese Schalter gelten nur dort, siehe zusatz.css.
    [IO.File]::AppendAllText($ziel, "`n:root { --fenster-dunkel: invert(1) hue-rotate(180deg) brightness(1.4); --fenster-mischen: screen; }`n")
    'DESKTOP: installiert. In Bitrix Strg+R druecken.'
  } else { 'DESKTOP: Bitrix-Desktop-Programm nicht gefunden, uebersprungen.' }
}
if ($Nur -ne 'Desktop') {
  $neu = -not (Test-Path -LiteralPath (Join-Path $ext 'manifest.json'))
  Copy-Item -Path (Join-Path $paket 'erweiterung\*') -Destination $ext -Recurse -Force
  Copy-Item -LiteralPath $Css -Destination (Join-Path $ext 'design.css') -Force
  "BROWSER: Dateien liegen in $ext"
  if ($neu) {
    try { Set-Clipboard -Value $ext } catch {}
    ''
    'Nur beim ersten Mal, in Chrome oder Edge:'
    '  1. chrome://extensions in die Adresszeile eingeben (in Edge: edge://extensions)'
    '  2. "Entwicklermodus" einschalten'
    '  3. "Entpackte Erweiterung laden" anklicken'
    '  4. Den Ordnerpfad einfuegen (Strg+V, er liegt in der Zwischenablage) und bestaetigen'
    'Danach Bitrix neu laden. Den Ordner bitte nicht verschieben oder loeschen.'
  } else { 'BROWSER: aktualisiert. Bitrix mit F5 neu laden.' }
}
exit 0
