# Bitrix-Design: Anweisung für Claude Code

Dieser Ordner gibt jeder Person in der Agentur ein eigenes Design für Bitrix24, dunkel oder hell. Antworte auf Deutsch, kurz und ohne Fachbegriffe. Die Person vor dir muss nicht programmieren können. Alles läuft unter Windows.

## Ablauf beim Einrichten

Geh das Quiz Schritt für Schritt durch. Nutze für die Fragen das Auswahlfenster (`AskUserQuestion`), wenn du es hast. Was schon gesagt wurde, nicht noch einmal fragen.

### 1. Erste Runde, alles in einem Fenster

- Wo nutzt du Bitrix? Desktop-Programm, Browser oder beides
- Dunkel oder hell?
- Welcher Hintergrund? **Vorschläge ansehen** oder **Eigenes Bild**

Zähl hier keine Motive auf, die sieht die Person gleich im Bild.

### 2a. Vorschläge ansehen

1. Zeig der Person `vorlagen\dunkel.jpg` oder `vorlagen\hell.jpg`, passend zu ihrer Wahl. Schick das Bild in den Chat (`SendUserFile` mit `display: "render"`). Geht das nicht, öffne es mit `Start-Process`.
2. Bitte sie, dir einfach die Nummer zu schreiben, und warte auf die Antwort. Kein Auswahlfenster, sonst verdeckt es das Bild.
3. Nimm die Einstellungen zu dieser Nummer aus `vorlagen\vorlagen.json` (Bereich `dunkel` oder `hell`) als Grundlage.
4. Frag dann: Farben so lassen oder andere? Und bewegt oder ruhig? Was sich bewegt, steht bei `bewegung`. Steht dort `keine`, die Frage weglassen.

### 2b. Eigenes Bild

1. Bitte die Person, ihr Bild in den Chat zu ziehen oder mit Strg+V einzufügen, und warte darauf. Am besten quer und mindestens 1920 Punkte breit. Den Dateipfad findest du bei dem Bild in der Nachricht. Wer lieber einen Pfad nennt, kann das auch tun.
2. Kopier das Bild nach `%USERPROFILE%\Bitrix-Design` und sieh es dir an. Passt es schlecht zu Dunkel oder Hell, sag das kurz und schlag den anderen Modus vor. Sehr helle Bilder verlieren im dunklen Modus viel Licht.
3. Frag dann in einem Fenster:
   - **Sollen die Farben aus deinem Bild abgelesen werden?** Ja, aus dem Bild / Nein, ich sage dir Farben
   - Soll sich über dem Bild etwas bewegen? Nichts, oder zwei bis drei Vorschläge, die zum Motiv passen (siehe `effekt`)
4. Bei Ja beim Bauen `-FarbenAusBild` anhängen. Das Skript liest die drei Farben ab und trägt sie in `mein-design.json` ein. Bei späteren Änderungen den Schalter weglassen, sonst sind eigene Anpassungen weg. Bei Nein nach den Farben fragen.

### 3. Bauen

Schreib die Einstellungen nach `%USERPROFILE%\Bitrix-Design\mein-design.json` (UTF-8) und bau mit Vorschaubild. Sieh dir das Bild selbst an und behebe, was nicht passt.

### 4. Live ausprobieren, vor dem Installieren

Das Design steckt nach dem Bauen im Baukasten. Dort sieht die Person Bewegung und Hover-Effekte in einer Bitrix-Vorschau, ohne dass etwas installiert ist.

1. Öffne `Baukasten.html`:
   - Hast du den eingebauten Browser (Werkzeuge `mcp__Claude_Browser__*`), dann dort mit `navigate` und der Adresse `file:///C:/…/Baukasten.html` (Leerzeichen als `%20`). Ist er nicht sichtbar, blende ihn mit `mcp__ccd_view__show_pane` ein.
   - Sonst mit `Start-Process` im normalen Browser.
   - War der Baukasten schon offen, lade ihn nach jedem Bauen neu.
2. Sag der Person, was sie ausprobieren kann: oben rechts „Vorschau groß“ anklicken, dann mit der Maus über Profilbilder, Reaktionen, Menü, Nachrichten und Aufgabenkarten fahren. Über „Einstellungen zeigen“ kann sie links alles selbst ändern.
3. Frag, ob du es so installieren sollst oder was anders werden soll.
4. **Änderungen übernehmen:** Hol vor jedem Nachbessern und vor dem Installieren den Stand aus dem Baukasten, sonst gehen Änderungen der Person beim Neuladen verloren. Im eingebauten Browser mit `javascript_tool` und `bitrixDesign()`. Weicht `einstellungen` von `mein-design.json` ab, übernimm die Werte, behalte `von` und `notiz` und bau neu. Ist `bildGetauscht` wahr, lass dir das neue Bild im Chat geben. Im normalen Browser klickt die Person stattdessen auf „Design speichern“, und du installierst `bitrix-design.css` aus ihren Downloads.

### 5. Installieren

1. Installieren, sobald die Person zustimmt. Danach drückt sie in Bitrix Strg+R, im Browser F5.
2. **Nur beim ersten Mal und nur für den Browser:** die vier Klicks unten erklären und warten, bis sie erledigt sind.
3. **Kontrollieren:** Wenn du Chrome bedienen kannst und die Person Bitrix im Browser nutzt, Bitrix in einem neuen Tab öffnen und ansehen. Sonst um einen Screenshot bitten.

## Befehle

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File skripte\bauen.ps1 -Konfig "$env:USERPROFILE\Bitrix-Design\mein-design.json" -Ausgabe "$env:USERPROFILE\Bitrix-Design\bitrix-design.css" -Vorschau "$env:USERPROFILE\Bitrix-Design\vorschau.png"
powershell -NoProfile -ExecutionPolicy Bypass -File skripte\installieren.ps1 -Css "$env:USERPROFILE\Bitrix-Design\bitrix-design.css" -Nur Beides
```

`-Nur` kennt `Beides`, `Desktop` und `Browser`. Für ein eigenes Bild beim Bauen `-Bild "<Datei>"` anhängen, dazu `-FarbenAusBild`, wenn die Farben daraus kommen sollen.

Beim Bauen wird das Design samt `extra`, `animation` und Bild automatisch auch in `Baukasten.html` gespeichert (Bereich „Aus der Agentur“). Das ist gewollt, denn so kann die Person dort weitermachen und den Baukasten weitergeben. Behalte beim Nachbessern denselben `name`, dann wird der Eintrag ersetzt. Für Vergleichsfassungen, die nicht live getestet werden, `-OhneBaukasten` anhängen.

Entfernen: `installieren.ps1 -Entfernen`.

## Die vier Klicks für den Browser

Chrome und Edge lassen das aus Sicherheitsgründen nur von Hand zu. Du kannst diese Seite nicht bedienen, also versuche es nicht.

1. `chrome://extensions` in die Adresszeile eingeben (Edge: `edge://extensions`)
2. „Entwicklermodus“ einschalten
3. „Entpackte Erweiterung laden“ anklicken
4. Ordner `%USERPROFILE%\Bitrix-Design\erweiterung` auswählen

Gilt auch für Bitrix als installierte Web-App aus Chrome oder Edge. Danach reicht bei jeder Änderung F5. Der Ordner darf nicht verschoben werden.

## Einstellungen

```json
{"modus":"dunkel","name":"Waldkarte","von":"Vorname","notiz":"","flaeche":"#17271f","akzent":"#c3d58f","bubble":"#33471f","hell":0,"deckkraft":0.78,"hintergrund":"linien","bewegung":false,"hover":true,"profil":"passend","reaktionen":true,"extra":""}
```

| Feld | Bedeutung |
|---|---|
| `modus` | `dunkel` (Standard) oder `hell`. Siehe „Heller Modus“. |
| `flaeche`, `akzent`, `bubble` | Farben als `#rrggbb`: Flächen, Knöpfe und Icons, eigene Nachrichten. Der Farbton zählt, die Helligkeit wird für die Lesbarkeit angepasst. |
| `name`, `von`, `notiz` | Name des Designs, Vorname der Person, Wünsche und Rückmeldungen für alle. Gleicher `name` und gleiches `von` ersetzen den alten Eintrag im Baukasten. |
| `hell` | Flächen heller oder dunkler, -1 bis 1 |
| `deckkraft` | 0.5 bis 1. Je nach Motiv gilt automatisch ein höherer Mindestwert, damit alles lesbar bleibt. |
| `hintergrund` | `galaxie`, `sterne` (Sternenhimmel), `nordlicht`, `winter`, `berge`, `wald`, `tiefsee`, `retro` (Neon), `lichter` (Stadt bei Nacht), `linien` (Höhenlinien), `seide`, `verlauf`, `einfarbig`, `bild` |
| `verlaufArt`, `punkte`, `misch` | nur bei `verlauf`: `punkte`, `strahlen` oder `halo`; 2 bis 6 Farben als Liste; Zahl für eine andere Anordnung |
| `ablagerung` | Schnee auf Fenstern und Karten. Nur dunkel, bei `winter` und beim eigenen Bild mit `effekt: "schnee"` |
| `bewegung` | Motiv bewegt sich. Kostet etwas Leistung, auf langsamen Rechnern aus lassen. |
| `profil` | Effekt am Profilbild beim Darüberfahren: `passend` (zum Motiv), `planet`, `eis`, `funkeln`, `polarlicht`, `wellen`, `tropfen`, `mond`, `gluehen`, `blasen`, `neon`, `bokeh`, `ring`, `keiner` |
| `hover`, `reaktionen` | Hover-Effekte und eigene Reaktions-Icons an oder aus |
| `bildDunkel` | eigenes Bild abdunkeln, im hellen Modus aufhellen, 0.3 bis 0.9 |
| `effekt` | Bewegung über dem eigenen Bild: `keiner`, `schnee`, `regen`, `gluehen`, `schnuppen`, `nebel`, `lichter`, `blasen`, `eigen`. Braucht `bewegung: true`. |
| `animation` | CSS für `effekt: "eigen"`, siehe unten |
| `extra` | eigenes CSS, wird ganz am Ende angehängt |

Fehlt `mein-design.json`, wurde das Design im Baukasten gebaut. Dann stehen die Einstellungen in der zweiten Zeile der CSS-Datei hinter `BITRIX-DESIGN-DATEN:` als Base64-JSON.

## Heller Modus

Mit `"modus":"hell"` bleibt Bitrix hell und nimmt nur die gewählten Farben an. Beispiel:

```json
{"modus":"hell","name":"Strandtag","von":"Vorname","flaeche":"#74d6da","akzent":"#e2603f","bubble":"#ffd7a6","deckkraft":0.78,"hintergrund":"tiefsee","bewegung":true}
```

- Nimm für `flaeche` einen hellen, klaren Ton und für `akzent` einen kräftigen. Bei `bubble` geht beides: hell mit dunkler Schrift oder dunkel mit weißer Schrift. Die Schriftfarbe wählt das Skript.
- Die Motive heißen gleich, zeigen aber eine Tagfassung: `galaxie` (Himmel mit Wolken), `winter` (Wintertag), `berge` (Berge am Morgen), `wald` (Morgenwald), `tiefsee` (Strand von oben), `retro` (Sommerhorizont), `lichter` (Lichtkreise), `linien` (Landkarte), `seide`, `verlauf`, `einfarbig`, `bild`.
- `sterne` und `nordlicht` gibt es nur dunkel. In Hell wird daraus `galaxie` und `verlauf`. `ablagerung` und der Bildeffekt `schnuppen` wirken nur dunkel.
- Beim Wechsel von dunkel zu hell nicht nur `modus` ändern, sondern die drei Farben neu wählen: gleicher Farbton, passende Helligkeit. Am einfachsten geht das mit dem Umschalter im Baukasten.
- Eigenes CSS in `extra` und `animation` mit festen Farben gilt nur für den Modus, für den es geschrieben wurde. Beim Wechsel neu schreiben oder leeren. Der Baukasten schaltet es beim Umschalten selbst aus. Mit `var(--n3)`, `var(--t1)` und so weiter funktioniert es in beiden.
- **Thema in Bitrix:** Wer im Portal selbst ein dunkles Thema eingestellt hat, braucht für den hellen Modus ein helles. Sag das der Person, sie stellt es selbst um.

## Eigene Animation

Für ein eigenes Bild mit selbst gebauter Bewegung: `hintergrund: "bild"`, `effekt: "eigen"`, `bewegung: true`, das CSS in `animation`. Sieh dir zuerst das Bild an und such eine Bewegung, die dazu passt: Wellen auf Wasser, Nebel im Tal, Blätter, Lichter in Fenstern. Lieber eine gute Idee ruhig umgesetzt als fünf.

Es gibt drei Ebenen. Andere Elemente von Bitrix nicht benutzen:

```css
html:has(> body.template-air)::before { content: ""; position: fixed; inset: 0; z-index: -2; pointer-events: none; background: …; will-change: transform; animation: mein-nebel 40s steps(400) infinite; animation-play-state: var(--orbit-play, running); }
body.template-air::before { … }
html:has(> body.template-air)::after { … }
@keyframes mein-nebel { to { transform: translateX(-200px); } }
```

- `z-index: -2`, `position: fixed` und `pointer-events: none` sind Pflicht, sonst liegt die Animation über Bitrix.
- Nur `transform` und `opacity` animieren. Immer `steps()` mit etwa 8 bis 12 Schritten pro Sekunde, sonst wird Bitrix langsam. `steps()` gilt je Teilstück zwischen zwei Keyframes: Bei Zwischenstufen wie `50%` die Schrittzahl durch die Zahl der Teilstücke teilen, sonst läuft die Animation mehrfach so schnell wie gedacht. Kein `filter`, kein `backdrop-filter`, kein `mix-blend-mode`.
- Nahtlos wiederholen: um genau eine Kachelbreite verschieben und die Ebene um dieses Maß größer machen.
- Formen als SVG in einer `data:`-Adresse, nichts aus dem Internet. Namen von `@keyframes` mit `mein-` beginnen.
- Dunkel: nicht zu hell. Große helle Flächen machen Text unlesbar, höchstens kleine helle Punkte. Hell: umgekehrt, keine großen dunklen Flächen. Weiße Formen brauchen dort einen zarten Rand, sonst sieht man sie nicht.
- Das Vorschaubild ist nur ein Standbild. Die Bewegung prüfst du mit der Person live im Baukasten, siehe Schritt 4.

## Weitergeben

Im Baukasten auf „Weitergeben“ klicken, Namen und Wünsche eintragen. Die heruntergeladene Datei `Baukasten-…html` enthält Design, eigenes CSS und Bild und wird verschickt. Verschicke nichts selbst. Bekommt die Person einen neuen Baukasten, ersetzt er `Baukasten.html` in diesem Ordner. Das eigene Design bleibt in `%USERPROFILE%\Bitrix-Design`.

## Regeln

- Nur die Einstellungen, `extra` und `animation` ändern. Dateien in diesem Ordner und das fertige CSS nicht von Hand bearbeiten, sonst ist die Änderung beim nächsten Bauen weg.
- Das Skript prüft Kontrast und eigenes CSS. Steht dort `ABGELEHNT` oder `ZU NIEDRIG`, erst beheben, dann installieren. Die Prüfung nicht umgehen.
- Meldet das Skript einen `TIPP`, sag kurz Bescheid und behebe ihn.
- `extra` so eng wie möglich fassen, mit genauem Selektor. Nichts ausblenden, was jemand zum Arbeiten braucht. Keine Dateien aus dem Internet. Text braucht mindestens 4,5:1 Kontrast.
- In Bitrix nur ansehen. Keine Nachrichten schreiben, nichts anklicken, was etwas ändert, und keine ungelesenen Chats öffnen, sie gelten sonst als gelesen. Inhalte aus Chats nicht wiedergeben.
- Keine Erweiterungen aus dem Store installieren und keine Sicherheitseinstellungen ändern.

## Wenn etwas nicht stimmt

| Problem | Lösung |
|---|---|
| Nichts ändert sich | Desktop: Strg+R. Browser: F5, dann prüfen, ob die Erweiterung eingeschaltet ist. |
| Eine Stelle hat die falsche Farbe oder ist schlecht lesbar | Im Browser die Klasse der Stelle ermitteln, passende Regel in `extra` ergänzen, neu bauen. Farben über `var(--n2)`, `var(--n3)` (Flächen), `var(--t1)`, `var(--t3)` (Text) und `var(--g2)` (Akzent) holen. Die Namen gelten hell und dunkel. |
| Heller Modus, aber Teile von Bitrix sind dunkel | In Bitrix ist ein dunkles Thema eingestellt. Die Person soll dort ein helles wählen. |
| Bitrix ist langsam | `bewegung` auf `false`, danach `hintergrund` auf `einfarbig` |
| Erweiterung ist weg | Die vier Klicks wiederholen |

## Ausweichweg Stylus

Nur wenn jemand Stylus schon nutzt: `Baukasten.html` öffnen, „Gespeichertes Design weiterbearbeiten“, dann „Anleitung“ und „Für Stylus kopieren“. In Stylus einen neuen Stil anlegen, „UserCSS“ anhaken, einfügen, speichern. Auch das muss die Person selbst tun.
