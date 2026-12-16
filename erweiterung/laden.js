// Haengt design.css an jede Bitrix-Seite. Die Datei wird bei jedem Laden frisch gelesen:
// Nach einer Aenderung genuegt F5, die Erweiterung muss nicht neu geladen werden.
(async () => {
  // Kein Aufblitzen beim Laden: Grundfarbe vom letzten Mal. Helle Designs nennen ihre Farbe im Kopf der Datei
  const merk = 'bitrix-design-grund';
  let grund = '';
  try { grund = localStorage.getItem(merk) || ''; } catch (e) {}
  const start = document.createElement('style');
  start.textContent = `html{background:${/^#[0-9a-f]{6}$/.test(grund) ? grund : '#101116'}}`;
  (document.head || document.documentElement).append(start);
  try {
    const antwort = await fetch(chrome.runtime.getURL('design.css'), { cache: 'no-store' });
    const blatt = new CSSStyleSheet();
    const css = await antwort.text();
    await blatt.replace(css);
    const neu = (css.slice(0, 400).match(/BITRIX-DESIGN-GRUND:(#[0-9a-f]{6})/) || [])[1];
    try { if (neu) localStorage.setItem(merk, neu); else localStorage.removeItem(merk); } catch (e) {}
    document.adoptedStyleSheets = [...document.adoptedStyleSheets, blatt]; // steht immer nach den Bitrix-Stilen
  } catch (fehler) {
    console.warn('Bitrix-Design konnte nicht geladen werden:', fehler);
  }
  start.remove();
})();
