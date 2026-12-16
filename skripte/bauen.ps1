# Baut aus einer Einstellungsdatei (JSON) das fertige CSS, ohne dass jemand den Baukasten bedient.
# Aufruf: bauen.ps1 -Konfig mein-design.json [-Ausgabe bitrix-design.css] [-Bild foto.jpg] [-FarbenAusBild] [-Vorschau vorschau.png] [-OhneBaukasten]
# -FarbenAusBild liest die drei Farben aus dem Bild und traegt sie auch in die Einstellungsdatei ein.
# Das Design wird immer auch in Baukasten.html gespeichert (Bereich "Aus der Agentur"), ausser mit -OhneBaukasten.
param([Parameter(Mandatory)][string]$Konfig, [string]$Ausgabe, [string]$Bild, [string]$Vorschau, [switch]$FarbenAusBild, [switch]$OhneBaukasten)
$ErrorActionPreference = 'Stop'
try { [Console]::OutputEncoding = [Text.Encoding]::UTF8 } catch {}
$paket = Split-Path $PSScriptRoot -Parent
# Oeffnet ein Bild und dreht Handyfotos richtig herum. WebP und HEIC gehen, wenn Windows sie kennt
function Open-Bild($datei) {
  Add-Type -AssemblyName System.Drawing
  $voll = Get-Voll $datei
  try { $q = [Drawing.Image]::FromFile($voll) } catch {
    try {
      Add-Type -AssemblyName PresentationCore
      $e = New-Object Windows.Media.Imaging.PngBitmapEncoder
      $e.Frames.Add([Windows.Media.Imaging.BitmapFrame]::Create([Uri]$voll)); $m = New-Object IO.MemoryStream; $e.Save($m); $q = [Drawing.Image]::FromStream($m)
    } catch { return $null }
  }
  if ($q.PropertyIdList -contains 274) {
    $art = @{ 2 = 'RotateNoneFlipX'; 3 = 'Rotate180FlipNone'; 4 = 'Rotate180FlipX'; 5 = 'Rotate90FlipX'; 6 = 'Rotate90FlipNone'; 7 = 'Rotate270FlipX'; 8 = 'Rotate270FlipNone' }[[int]$q.GetPropertyItem(274).Value[0]]
    if ($art) { $q.RotateFlip($art) }
  }
  return $q
}
function Get-Voll($p) { $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($p) }
# Liest eine Datei, die der Browser evtl. noch offen haelt, bis das Muster darin steht
function Read-Fertig($datei, $muster) {
  for ($i = 0; $i -lt 60; $i++) {
    try { $st = [IO.File]::Open($datei, 'Open', 'Read', 'ReadWrite'); $r = New-Object IO.StreamReader $st, ([Text.Encoding]::UTF8); $t = $r.ReadToEnd(); $r.Dispose(); if ($t -match $muster) { return $t } } catch {}
    Start-Sleep -Milliseconds 250
  }
  return ''
}
if (-not $Ausgabe) { $Ausgabe = Join-Path $paket 'bitrix-design.css' }
$Ausgabe = Get-Voll $Ausgabe
$browser = @("${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe", "$env:ProgramFiles\Microsoft\Edge\Application\msedge.exe", "$env:ProgramFiles\Google\Chrome\Application\chrome.exe", "${env:ProgramFiles(x86)}\Google\Chrome\Application\chrome.exe", "$env:LOCALAPPDATA\Google\Chrome\Application\chrome.exe") | Where-Object { Test-Path -LiteralPath $_ } | Select-Object -First 1
if (-not $browser) { 'PROBLEM: Weder Edge noch Chrome gefunden.'; exit 2 }
$json = [IO.File]::ReadAllText((Get-Voll $Konfig), [Text.Encoding]::UTF8)
try { $k = $json | ConvertFrom-Json } catch { "PROBLEM: $Konfig ist kein gueltiges JSON."; exit 3 }
if ($k.hintergrund -eq 'bild' -and -not $Bild) { 'PROBLEM: Fuer den Hintergrund "bild" fehlt -Bild <Datei>.'; exit 4 }
if ($FarbenAusBild -and -not $Bild) { 'PROBLEM: Fuer -FarbenAusBild fehlt -Bild <Datei>.'; exit 4 }
$quelle = $null
if ($Bild) {
  if (-not (Test-Path -LiteralPath $Bild)) { "PROBLEM: Das Bild $Bild gibt es nicht."; exit 8 }
  $quelle = Open-Bild $Bild
  if (-not $quelle) { 'PROBLEM: Das Bild laesst sich nicht lesen. Bitte als JPG oder PNG speichern.'; exit 8 }
  if ($quelle.Width -lt 1400) { "HINWEIS: Das Bild ist nur $($quelle.Width) Punkte breit und wirkt auf grossen Monitoren unscharf. Wenn moeglich, das Original nehmen." }
}
$jsonSeite = $json
if ($FarbenAusBild) {
  $klein = New-Object Drawing.Bitmap 56, 38
  $g = [Drawing.Graphics]::FromImage($klein); $g.InterpolationMode = 'HighQualityBicubic'; $g.DrawImage($quelle, 0, 0, 56, 38); $g.Dispose()
  $px = New-Object byte[] (56 * 38 * 3); $i = 0
  for ($y = 0; $y -lt 38; $y++) { for ($x = 0; $x -lt 56; $x++) { $c = $klein.GetPixel($x, $y); $px[$i++] = $c.R; $px[$i++] = $c.G; $px[$i++] = $c.B } }
  $klein.Dispose()
  $jsonSeite = $json.TrimStart() -replace '^\{', ('{"pixel":"' + [Convert]::ToBase64String($px) + '",')
}
$daten = [Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes($jsonSeite)).Replace('+', '-').Replace('/', '_')
if ($daten.Length -gt 20000) { 'PROBLEM: Das eigene CSS (extra) ist zu lang. Bitte kuerzen oder im Baukasten einfuegen.'; exit 5 }
$seite = ([Uri](Join-Path $paket 'Baukasten.html')).AbsoluteUri
$tmp = Join-Path ([IO.Path]::GetTempPath()) ('bitrix-design-' + [Guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $tmp | Out-Null
try {
  $basis = @('--headless', '--disable-gpu', '--no-first-run', '--hide-scrollbars', "--user-data-dir=`"$tmp\profil`"")
  $aus = Join-Path $tmp 'aus.html'
  $p = Start-Process -FilePath $browser -ArgumentList ($basis + '--dump-dom' + "`"$seite#bauen=$daten`"") -RedirectStandardOutput $aus -RedirectStandardError "$tmp\fehler.txt" -PassThru -WindowStyle Hidden
  if (-not $p.WaitForExit(60000)) { $p.Kill(); 'PROBLEM: Der Browser hat nicht geantwortet.'; exit 6 }
  $dom = Read-Fertig $aus '</html>'
  function Get-Teil($name) { $m = [regex]::Match($dom, $name + ':([A-Za-z0-9+/=]+):ENDE'); if ($m.Success) { [Text.Encoding]::UTF8.GetString([Convert]::FromBase64String($m.Groups[1].Value)) } }
  $css = Get-Teil 'CSS64'
  if (-not $css) { 'PROBLEM: Die Einstellungen konnten nicht verarbeitet werden.'; exit 7 }
  if ($Bild) {
    $q = $quelle
    $s = [Math]::Min(1, [Math]::Min(2200 / $q.Width, 1600 / $q.Height))
    $b = New-Object Drawing.Bitmap ([int]($q.Width * $s)), ([int]($q.Height * $s))
    $g = [Drawing.Graphics]::FromImage($b); $g.InterpolationMode = 'HighQualityBicubic'; $g.DrawImage($q, 0, 0, $b.Width, $b.Height); $g.Dispose(); $q.Dispose()
    $enc = [Drawing.Imaging.ImageCodecInfo]::GetImageEncoders() | Where-Object { $_.MimeType -eq 'image/jpeg' }
    $par = New-Object Drawing.Imaging.EncoderParameters 1
    $par.Param[0] = New-Object Drawing.Imaging.EncoderParameter ([Drawing.Imaging.Encoder]::Quality), ([long]78)
    $ms = New-Object IO.MemoryStream; $b.Save($ms, $enc, $par); $b.Dispose()
    $bilddaten = 'data:image/jpeg;base64,' + [Convert]::ToBase64String($ms.ToArray())
    $css = $css.Replace('__BILD__', $bilddaten)
  }
  [IO.File]::WriteAllText($Ausgabe, $css, (New-Object Text.UTF8Encoding $false))
  "FERTIG: $Ausgabe ($([int]((Get-Item -LiteralPath $Ausgabe).Length / 1KB)) KB)"
  if ($FarbenAusBild) {
    $f = (Get-Teil 'FARBEN64') -split ' '
    if ($f.Count -eq 4) {
      $namen = 'flaeche', 'akzent', 'bubble'
      for ($i = 0; $i -lt 3; $i++) {
        $muster = '("' + $namen[$i] + '"\s*:\s*)"[^"]*"'
        if ($json -match $muster) { $json = $json -replace $muster, ('$1"' + $f[$i] + '"') } else { $json = $json.TrimStart() -replace '^\{', ('{"' + $namen[$i] + '":"' + $f[$i] + '",') }
      }
      [IO.File]::WriteAllText((Get-Voll $Konfig), $json, (New-Object Text.UTF8Encoding $false))
      "FARBEN AUS DEM BILD: Flaechen $($f[0]), Akzent $($f[1]), eigene Nachrichten $($f[2]). In $Konfig eingetragen."
      if ($f[3] -eq 'grau') { 'HINWEIS: Das Bild hat kaum Farbe, deshalb sind es Grautoene. Am besten nach einer Akzentfarbe fragen.' }
    }
  }
  'KONTRAST: ' + (Get-Teil 'PRUEFUNG64')
  $ex = Get-Teil 'EXTRA64'
  if ($ex -ne 'ok') { "ABGELEHNT: Das eigene CSS wurde weggelassen. $ex" }
  $tipp = Get-Teil 'TIPP64'
  if ($tipp -and $tipp -ne 'ok') { "TIPP: $tipp" }
  $eigene = Get-Teil 'EIGENE64'
  if ($eigene -and -not $OhneBaukasten) {
    if ($Bild) { $eigene = $eigene.Replace('__BILD__', $bilddaten) }
    $bk = Join-Path $paket 'Baukasten.html'
    $html = [IO.File]::ReadAllText($bk, [Text.Encoding]::UTF8)
    $marke = '<script id="eigene" type="application/json">'
    $von = $html.IndexOf($marke, [StringComparison]::Ordinal); $bis = $html.IndexOf('</script>', [Math]::Max(0, $von), [StringComparison]::Ordinal)
    if ($von -gt 0 -and $bis -gt $von) {
      $neu = Join-Path $tmp 'Baukasten.html'
      [IO.File]::WriteAllText($neu, $html.Substring(0, $von + $marke.Length) + $eigene + $html.Substring($bis), (New-Object Text.UTF8Encoding $false))
      Copy-Item -LiteralPath $neu -Destination $bk -Force
      'BAUKASTEN: Design in Baukasten.html gespeichert.'
    } else { 'HINWEIS: Baukasten.html hat ein anderes Format, Design dort nicht gespeichert.' }
  }
  if ($Vorschau) {
    $Vorschau = Get-Voll $Vorschau
    $html = Join-Path $tmp 'ansicht.html'
    $v = (Get-Teil 'VORSCHAU64').Replace('<style id="design"></style>', '<style id="design">' + $css + '</style>')
    [IO.File]::WriteAllText($html, $v, (New-Object Text.UTF8Encoding $false))
    $p = Start-Process -FilePath $browser -ArgumentList ($basis + '--window-size=1280,800' + '--virtual-time-budget=2000' + "--screenshot=`"$Vorschau`"" + "`"$(([Uri]$html).AbsoluteUri)`"") -RedirectStandardError "$tmp\fehler3.txt" -PassThru -WindowStyle Hidden
    [void]$p.WaitForExit(60000)
    if (Test-Path -LiteralPath $Vorschau) { "VORSCHAU: $Vorschau" } else { 'HINWEIS: Vorschaubild konnte nicht erstellt werden.' }
  }
} finally { Start-Sleep -Milliseconds 400; Remove-Item -LiteralPath $tmp -Recurse -Force -Confirm:$false -ErrorAction SilentlyContinue }
exit 0
