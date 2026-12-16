# Oeffnet den Baukasten mit direkter Verbindung zu Claude Code. Laeuft nur auf diesem Rechner (localhost), nichts geht ins Internet.
# Aufruf im Hintergrund: live.ps1 [-Oeffnen]   Adresse: steht in der ersten Zeile der Ausgabe
# Endet, sobald die Person im Baukasten auf den Knopf klickt. Die Ausgabe sagt dann, was zu tun ist.
param([switch]$Oeffnen, [string]$Ordner = "$env:USERPROFILE\Bitrix-Design", [int]$Port = 47831, [int]$PauseMinuten = 10)
$ErrorActionPreference = 'Stop'
try { [Console]::OutputEncoding = [Text.Encoding]::UTF8 } catch {}
$bk = Join-Path (Split-Path $PSScriptRoot -Parent) 'Baukasten.html'
if (-not (Test-Path -LiteralPath $Ordner)) { New-Item -ItemType Directory -Force $Ordner | Out-Null }
$utf8 = New-Object Text.UTF8Encoding $false
$live = Join-Path $Ordner 'live-design.json'; $fertig = Join-Path $Ordner 'mein-design.json'; $bildneu = Join-Path $Ordner 'bild-aus-baukasten.jpg'
$schluessel = [Guid]::NewGuid().ToString('N'); $start = [Guid]::NewGuid().ToString('N')
$h = $null
foreach ($p in $Port..($Port + 5)) {
  # Laeuft hier noch ein aelterer Baukasten, gibt er den Platz frei
  try { [void](Invoke-WebRequest "http://localhost:$p/ende" -Headers @{ 'X-Bitrix-Design' = 'ende' } -UseBasicParsing -TimeoutSec 2); Start-Sleep -Milliseconds 700 } catch {}
  $h = New-Object Net.HttpListener; $h.Prefixes.Add("http://localhost:$p/")
  try { $h.Start(); $Port = $p; break } catch { $h = $null }
}
if (-not $h) { 'PROBLEM: Keine freie Adresse gefunden. Bitte Baukasten.html direkt oeffnen.'; exit 2 }
"ADRESSE: http://localhost:$Port/"
'WARTET: Endet, sobald die Person im Baukasten auf den Knopf klickt.'
[Console]::Out.Flush()
if ($Oeffnen) { Start-Process "http://localhost:$Port/" }
function Get-Stand { [string](Get-Item -LiteralPath $bk).LastWriteTimeUtc.Ticks }
function Send-Antwort($c, [int]$code, [string]$text, [string]$art = 'application/json; charset=utf-8') {
  try {
    $b = [Text.Encoding]::UTF8.GetBytes($text); $r = $c.Response; $r.StatusCode = $code; $r.ContentType = $art
    $r.Headers['Cache-Control'] = 'no-store'; $r.Headers['X-Frame-Options'] = 'DENY'; $r.Headers['X-Content-Type-Options'] = 'nosniff'
    $r.ContentLength64 = $b.Length; $r.OutputStream.Write($b, 0, $b.Length); $r.Close()
  } catch {}
}
$zuletzt = Get-Date; $gesehen = $false; $ergebnis = $null; $bildDa = $false
try {
  while (-not $ergebnis) {
    $warten = $h.BeginGetContext($null, $null)
    while (-not $warten.AsyncWaitHandle.WaitOne(1000)) {
      if (((Get-Date) - $zuletzt).TotalMinutes -gt $PauseMinuten) { $ergebnis = @{ aktion = $(if ($gesehen) { 'pause' } else { 'nicht-geoeffnet' }) }; break }
    }
    if ($ergebnis) { break }
    $c = $h.EndGetContext($warten); $q = $c.Request; $weg = $q.HttpMethod + ' ' + $q.Url.AbsolutePath
    try {
      if ($weg -eq 'GET /') {
        $gesehen = $true; $zuletzt = Get-Date
        $html = [IO.File]::ReadAllText($bk, [Text.Encoding]::UTF8); $i = $html.IndexOf('</head>', [StringComparison]::Ordinal)
        Send-Antwort $c 200 ($html.Substring(0, $i) + "<script id=`"live`">window.LIVE={schluessel:'$schluessel',start:'$start',stand:'$(Get-Stand)'}</script>" + $html.Substring($i)) 'text/html; charset=utf-8'
      } elseif ($weg -eq 'GET /stand') { $zuletzt = Get-Date; Send-Antwort $c 200 "{`"start`":`"$start`",`"stand`":`"$(Get-Stand)`"}"
      } elseif ($weg -eq 'GET /ende' -and $q.Headers['X-Bitrix-Design'] -eq 'ende') { Send-Antwort $c 200 '{}'; $ergebnis = @{ aktion = 'ersetzt' }
      } elseif ($q.HttpMethod -eq 'POST' -and $q.Headers['X-Bitrix-Design'] -eq $schluessel -and $q.ContentLength64 -lt 12MB) {
        $zuletzt = Get-Date; $ms = New-Object IO.MemoryStream; $q.InputStream.CopyTo($ms); $roh = $ms.ToArray()
        if ($weg -eq 'POST /bild') {
          if ($roh.Length -gt 1000 -and $roh[0] -eq 0xFF -and $roh[1] -eq 0xD8) { [IO.File]::WriteAllBytes($bildneu, $roh); $bildDa = $true; Send-Antwort $c 200 '{}' } else { Send-Antwort $c 400 '{}' }
        } elseif ($weg -eq 'POST /design') {
          $d = [Text.Encoding]::UTF8.GetString($roh) | ConvertFrom-Json; [void]($d.design | ConvertFrom-Json)
          $neu = [bool]$d.bildGetauscht -and $bildDa
          [IO.File]::WriteAllText($live, $(if ($neu) { $d.design.TrimEnd() -replace '\}$', ',"bildNeu":true}' } else { $d.design }), $utf8)
          if (@('installieren', 'aendern') -contains $d.aktion) {
            [IO.File]::WriteAllText($fertig, $d.design, $utf8)
            $ergebnis = @{ aktion = $d.aktion; wunsch = ([string]$d.wunsch -replace '\s+', ' ').Trim(); neu = [bool]$d.bildGetauscht; bild = [bool]$d.eigenesBild }
          }
          Send-Antwort $c 200 '{}'
        } else { Send-Antwort $c 404 '{}' }
      } else { Send-Antwort $c 404 '{}' }
    } catch { Send-Antwort $c 500 '{}' }
  }
  Start-Sleep -Milliseconds 300
} finally { try { $h.Stop(); $h.Close() } catch {} }
"AKTION: $($ergebnis.aktion)"
switch ($ergebnis.aktion) {
  'installieren' { 'Die Person hat im Baukasten auf "So installieren" geklickt.' }
  'aendern' { "WUNSCH: $($ergebnis.wunsch)" }
  'pause' { "Seit $PauseMinuten Minuten keine Rueckmeldung, die Seite ist wohl zu. Letzter Stand: $live" }
  'nicht-geoeffnet' { 'Der Baukasten wurde nicht geoeffnet.' }
  'ersetzt' { 'Ein neuer Baukasten wurde gestartet, hier ist nichts zu tun.' }
}
if (@('installieren', 'aendern') -contains $ergebnis.aktion) {
  "EINSTELLUNGEN: $fertig ist aktualisiert."
  if ($ergebnis.bild) { if ($ergebnis.neu -and $bildDa) { "BILD: neu gewaehlt, nimm $bildneu" } else { 'BILD: unveraendert, nimm dieselbe Datei wie beim letzten Bauen.' } }
}
exit 0
