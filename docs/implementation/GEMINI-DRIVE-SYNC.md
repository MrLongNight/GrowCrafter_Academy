# Gemini-Kontext-Synchronisierung nach DEV-Builds

Die GitHub Action `GEMINI · Sync Project Context to Drive` wird nach jedem abgeschlossenen
`DEV · Build Pipeline`-Lauf auf `main` gestartet. Sie kann zusätzlich manuell über
GitHub Actions ausgelöst werden.

## Einrichtung

1. Einen Google-Drive-Ordner für den Gemini-Projektstand anlegen.
2. Ein Google-Cloud-Servicekonto mit aktivierter Google Drive API erstellen.
3. Den Drive-Zielordner mit der E-Mail-Adresse des Servicekontos teilen (Bearbeiter).
4. In den GitHub-Repository-Einstellungen unter **Secrets and variables → Actions** setzen:
   - Repository Variable `GEMINI_DRIVE_FOLDER_ID`: ID des Zielordners.
   - Repository Secret `GOOGLE_SERVICE_ACCOUNT_JSON`: vollständiger JSON-Inhalt des Servicekonto-Schlüssels.

Ohne beide Werte beendet sich die Action mit einer Warnung und überspringt den Upload.
Es werden keine Zugangsdaten in das Repository oder Snapshot-Archiv geschrieben.

## Snapshot-Regeln

- Der Snapshot enthält getrackte Quellcode-, Dokumentations-, Test-, Konfigurations- und
  textbasierte Asset-Dateien aus den freigegebenen Verzeichnissen.
- Binäre Medien, Build-Ausgaben, LFS-Pointer, lokale Konfigurationen, bekannte
  Credential-Dateien und Secrets werden ausgeschlossen.
- `GEMINI_GIT_HISTORY.md` enthält die letzten bis zu 500 Commit-Metadaten aus der
  GitHub-API (Datum, Kurz-SHA, Betreff und Commit-Link), ohne Diffs oder E-Mail-Adressen.
  Der Checkout bleibt dafür flach; die Historie wird separat per API geladen.
- Issues und Pull Requests werden bewusst nicht aufgenommen.
- Das ZIP-Archiv darf höchstens 99.900.000 Bytes (99,9 MB dezimal) groß sein. Die fertige ZIP-Datei wird nach der Komprimierung bytegenau geprüft. Bei Überschreitung
  wird das lokale Archiv verworfen und der Upload abgebrochen; ein unvollständiger Snapshot
  wird niemals hochgeladen.
- Das Archiv wird für den exakten Commit des abgeschlossenen DEV-Laufs gebaut.
- In Drive wird genau ein von dieser Action verwaltetes Archiv aktualisiert.
  Doppelte, ebenfalls von dieser Action markierte Archive werden entfernt.
- Jede Synchronisierung baut das ZIP neu aus dem aktuellen Git-Tree. Deshalb verschwinden
  aus dem Gemini-Stand auch Dateien, die im Repository gelöscht oder aus der Allowlist
  entfernt wurden. Andere Dateien im Drive-Ordner werden niemals gelöscht.

## Gemini verwenden

Das Archiv `GrowCrafter_Academy_Gemini_Context.zip` aus dem freigegebenen Drive-Ordner
in Gemini Desktop/Web hochladen. Es enthält den aktuellen Projektstand plus
`GEMINI_SNAPSHOT_MANIFEST.json` mit Dateiliste, Größen und SHA-256-Prüfsummen.
