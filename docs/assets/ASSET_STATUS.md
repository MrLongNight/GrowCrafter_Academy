# Gemini-MVP-Asset-Tracking

Stand: 2026-12-18 · Aktiver Tracker für den Gemini-basierten MVP-Asset-Workflow.

## Verbindlicher Workflow

- **Quelle:** Gemini; keine neuen MVP-Assets aus NebulaCafe / Game Asset Studio.
- **Import:** GitHub Action **ASSETS · Process One Scene**.
- **Szenen und statische Grafiken:** WebP mit Transparenz, soweit das Asset freigestellt ist; Szenenhintergründe als WebP.
- **Audio:** OGG Vorbis.
- **Freigabe:** Generierung, erfolgreicher Pipeline-Import, technische QA, Sichtprüfung und finale Freigabe sind getrennte Schritte. Ein importiertes Asset gilt nicht automatisch als freigegeben.
- **Statuswerte:** `OFFEN`, `IN_ARBEIT`, `TECHNISCH_GEPRÜFT`, `SICHTPRÜFUNG_OFFEN`, `FREIGEGEBEN`, `BLOCKIERT`.

## Aktiver MVP-Umfang

Die Szenen-IDs folgen verbindlich `docs/assets/SCENE_REGISTRY.md`: `S01`–`S10`. `S10_entsorgung` ist die kanonische Entsorgungs-Szene; `S11_entsorgung` ist keine gültige ID.

| Asset-Gruppe | Zielumfang | Zielformat | Pipeline / Verarbeitung | Generierung | Import / QA | Sichtprüfung / Freigabe |
|---|---|---|---|---|---|---|
| `S01_growshop` | Growshop-Innenraum inkl. benötigter Interaktions-/Hotspot-Flächen | WebP | `ASSETS · Process One Scene` | FREIGEGEBEN | FREIGEGEBEN | FREIGEGEBEN (298 Runtime-WebPs) |
| `S02_seedshop` | Seedshop-Innenraum inkl. benötigter Interaktions-/Hotspot-Flächen | WebP | `ASSETS · Process One Scene` | FREIGEGEBEN | FREIGEGEBEN | FREIGEGEBEN (124 Runtime-WebPs) |
| `S03_wohnzimmer` | Wohnzimmer-Hintergrund und benötigte Szenenobjekte | WebP | `ASSETS · Process One Scene` | FREIGEGEBEN | FREIGEGEBEN | FREIGEGEBEN (294 Runtime-WebPs) |
| `S04_schlafzimmer_growzelt` | Schlafzimmer und Growzelt-Innenraum inkl. Szenenobjekte | WebP | `ASSETS · Process One Scene` | FREIGEGEBEN | FREIGEGEBEN | FREIGEGEBEN (89 Runtime-WebPs) |
| `S05_stadtstrasse_01` | Wohnstraße / Heimat-Kiez inkl. Übergang Wohnung–Stadt | WebP | `ASSETS · Process One Scene` | FREIGEGEBEN | FREIGEGEBEN (20 Manifest-Assets importiert; 76 `_OK.webp`-Ausgaben) | FREIGEGEBEN (explizite Nutzerfreigabe 2026-12-18; 76 Runtime-WebPs synchronisiert; Lizenzprüfung offen) |
| `S06_stadtstrasse_02` | Einkaufsstraße / Growshop-Meile inkl. Verkehr, Passanten und Shop-Hotspots | WebP | `ASSETS · Process One Scene` | FREIGEGEBEN | FREIGEGEBEN (72 `_OK.webp`; Metadaten aktualisiert) | FREIGEGEBEN (explizite Nutzerfreigabe 2026-12-18; 72 Runtime-WebPs synchronisiert; Lizenzprüfung offen) |
| `S08_stadtpark` | Stadtpark: Cleanplate, dynamische Objekte/NPCs, Vordergrund- und Licht-/FX-Layer | WebP | `ASSETS · Process One Scene` | FREIGEGEBEN | FREIGEGEBEN (163 `_OK.webp`; Metadaten aktualisiert) | FREIGEGEBEN (explizite Nutzerfreigabe 2026-12-18; 163 Runtime-WebPs synchronisiert; Lizenzprüfung offen) |
| `S10_entsorgung` | Entsorgungsraum/-bereich und Interaktionsobjekte | WebP | `ASSETS · Process One Scene` | OFFEN | OFFEN | OFFEN |
| Pflanzenkörper | Zusammenhängender Lebenszyklus für die im MVP benötigten Phasen und Zustände; Gefäße bleiben separate Layer | WebP mit Alpha | `ASSETS · Process One Scene` | OFFEN | OFFEN | OFFEN |
| `C01_character-male` | MVP-Spielercharakter: 81 modulare Rig-Assets aus 7 Sheets plus 1 vollständiger Front-Referenzsprite | WebP mit Alpha | `ASSETS · Process One Scene` + `ASSETS · Approve Character for Game`; Front-Referenz aus Nutzer-Vorlage abgeleitet | FREIGEGEBEN | FREIGEGEBEN (81 modulare Assets; Full-Body-Cutout technisch integriert) | FREIGEGEBEN (Runtime-Manifest: 81 modulare Assets + 1 Full-Body-Sprite) |
| P0-SFX | Interaktions-SFX für UI, Gießen, Zelt-Reißverschluss und Lüfterstufen gemäß Audio-Scope | OGG Vorbis | `ASSETS · Process One Scene` / Audio-Import gemäß Pipeline | OFFEN | OFFEN | OFFEN |

**Freigabe-/Integrationsstand (2026-12-17):** S01–S04 sind vom Nutzer für die Asset-Ablage in `game_assets/` freigegeben: insgesamt 805 `_OK.webp`-Dateien (S01 298, S02 124, S03 294, S04 89). Die Freigabe wurde in den jeweiligen Layer-Metadaten dokumentiert. S03/S04 wurden von `_QA.webp` nach `_OK.webp` umbenannt. Diese Freigabe bedeutet ausdrücklich keine Übernahme nach `assets/`; Runtime-Sync ist ein separater Implementierungsschritt. Die QA-Anchor-Hinweise bleiben nachvollziehbar. `licenseVerified` bleibt bis zur separaten Lizenzprüfung `false`.

**S05-Freigabe (2026-12-18):** Nach erfolgreichem One-Scene-Import und expliziter Nutzerfreigabe wurden alle 76 technisch verarbeiteten S05-WebPs von `_QA.webp` nach `_OK.webp` umbenannt und in den fünf Layer-Metadaten mit `status: OK`, `approval: approved` und `approved_at: 2026-12-18` dokumentiert (L0: 4, L1: 1, L2: 64, L3: 3, L4: 4). Der Import umfasste 20 Manifest-Assets. Die `_NEW`-Quellen und QA-/Diagnosehinweise bleiben erhalten. Die Freigabe betrifft den Quellbestand; Runtime-Sync und Lizenzprüfung sind separat und bleiben offen.

**S06-Freigabe (2026-12-18):** Nach erfolgreichem Szenenlauf und expliziter Nutzerfreigabe wurden alle 72 QA-WebPs aus `S06_stadtstrasse_02` (L0: 4, L1: 1, L2: 60, L3: 3, L4: 4) durch Umbenennung in `_OK.webp` freigegeben. Die fünf Layer-Metadaten dokumentieren `status: OK`, `approval: approved` und den Freigabezeitpunkt. Die Freigabe betrifft den Quellbestand; Runtime-Sync und Lizenzprüfung sind separat und bleiben offen.

**Runtime-Sync der freigegebenen Stadtszenen (2026-12-18):** Der neue Workflow `.github/workflows/assets-sync-approved-runtime.yml` hat die 311 explizit freigegebenen Szenen-WebPs aus S05 (76), S06 (72) und S08 (163) in `game_assets/runtime/scenes/` gespiegelt und das Runtime-Manifest aktualisiert. Der Lauf 50369545725 war vollständig erfolgreich; der Regressionstest für selektive Promotion und Erhalt nicht ausgewählter Runtime-Dateien lief grün. S01–S04 sowie C01 wurden nicht entfernt oder überschrieben. Die City-Map (`scenes/city_map`) bleibt bewusst ausgeschlossen: ihr eigenes Manifest führt visuelle Prüfung und Runtime-Freigabe weiterhin als pending. `licenseVerified` bleibt für die synchronisierten Stadtszenen separat offen.

## Archiv: bisheriges NebulaCafe-/PNG-Inventar

**ARCHIVIERT / OBSOLET**

Das frühere Inventar mit 134 Runtime-PNGs, 47 Quell-/Master-PNGs, 77 Draft-PNGs, dem 220-Einträge-Manifest und den zugehörigen Alpha-/Transparenz-Audits dokumentiert ausschließlich den historischen Bestand aus dem NebulaCafe-/Game-Asset-Studio-Workflow. Es ist **kein aktiver MVP-Asset-Tracker**, keine Freigabe und kein Nachweis für die neue Gemini-Pipeline. Die alten PNG-Dateien und Audit-Artefakte bleiben als historische Repository-Bestände erhalten, bis sie in einem separaten, freigegebenen Bereinigungs-Task behandelt werden.

Insbesondere gelten weiterhin:
- Historische Suffixe wie `_final.png` sind keine Freigabe.
- Frühere `draft`-/Manifest-Angaben werden nicht auf Gemini-Ergebnisse übertragen.
- Kein altes Asset wird durch diesen Dokumentations-Sync automatisch als rechtlich, technisch oder visuell freigegeben eingestuft.
- Die alte NebulaCafe-/Game-Asset-Studio-Rechteprüfung ist kein Ersatz für Quellen-/Lizenznachweise der neuen Assets.



**Charakterfreigabe (2026-12-17):** `C01_character-male` ist nach erfolgreichem QA-Lauf #86 und expliziter Nutzerfreigabe durch Approval-Run #1 in den Game-Runtime-Bestand übernommen. Alle 81 Frames sind im `game_assets/runtime/manifest.json` mit `status: approved` und `approval: approved` registriert. Die Runtime-Dateien liegen unter `game_assets/runtime/sprites/characters/C01_character-male/`; die Quelldateien und `_OK.webp`-Freigabekopien verbleiben in `game_assets/sprites/characters/C01_character-male/`. `licenseVerified` bleibt bis zur separaten Lizenzprüfung `false`.


**C01-Spielintegration (2026-12-17):** Die erste Runtime-Integration der 81 modularen Rig-Frames zeigte im Smartphone-Screenshot eine fehlerhafte Montage der Einzelteile. Der Nutzer lieferte deshalb eine verbindliche Ganzkörper-Referenz. Daraus wurde die transparente Frontansicht `c01_character-male_full_front.webp` abgeleitet und als 82. C01-Manifest-Eintrag registriert. Onboarding verwendet den vollständigen Sprite mit einer laufenden Idle-Animation (Atmung, Gewichtsverlagerung und dezentes Schwingen). Tap-to-Walk verwendet denselben Sprite mit einer phasengesteuerten Ganzkörper-Zwischenbewegung (Schrittimpuls, Gewichtsverlagerung, minimale Neigung); ein echter alternierender Arm-/Beinzyklus ist damit noch nicht erreicht. Die 81 modularen Rig-Assets bleiben bis zur verifizierten Gelenk-/Pivot-Ausrichtung gesperrt. Ein datengetriebener Blueprint liegt unter `game_assets/runtime/characters/C01_character-male/rig_blueprint.json`: 17 normalisierte Gelenk-Landmarken, Z-Reihenfolge, Asset-Slot-Katalog und Perspektiven-Mapping. Der Blueprint ist bewusst `provisional` und `renderReady: false`; alle 81 Einzelassets sind zugeordnet, aber per-Asset-Pivots bleiben bis zur Alpha-Bounds-/Anatomie-Kalibrierung deaktiviert. Front ist teilweise rigbar; 3/4 und Seite besitzen derzeit nur Kopf-/Gesichtszuordnung; Back nur Torso/Becken. `pubspec.yaml` bindet den Character-Ordner ein. Der Save-Key bleibt `player.appearance.characterId = mvp_grower`. Sichtprüfung auf dem Smartphone und CI-Nachweis laufen nach Commit. Zusätzlich erzeugt `tool/assets/measure_c01_alpha_bounds.py` nun einen maschinell gemessenen Alpha-Bounds-Bericht für alle 81 Einzelassets. Der Bericht wird als CI-Artefakt archiviert; Alpha-Bounds werden ausdrücklich nicht als anatomische Gelenkpivots fehlinterpretiert.


**C01-Walkcycle-Freigabekriterium (2026-12-17):** Die Zwischenbewegung ist kein vollständiger Laufzyklus. Für A0 wird eine 4–6-Frame-Sequenz aus vollständigen C01-Frontansichten nach `docs/assets/C01_WALK_CYCLE_SPEC.md` benötigt. `renderReady=false`, fehlende getrennte Front-Gliedmaßen und nicht kalibrierte Alpha-Pivots schließen eine ungeprüfte Rig-Montage aus. Erst nach visuellem Frame-QA und Manifest-Freigabe darf die Sequenz in der Runtime verwendet werden.


## C01 Character Asset Audit – 2026-12-18

**Bestandsaufnahme auf `main` (Manifest-SHA `8c239458003c5373a57bc131846c6b5dc11ff56b`):**

- Runtime-Bestand: **82 C01-Dateien** – 81 modulare Einzelassets plus 1 vollständiger Front-Referenzsprite (`c01_character-male_full_front.webp`). Alle 82 Einträge stehen im Runtime-Manifest auf `approved`; die 81 modularen Einträge besitzen zusätzlich `approval: approved`. Bei allen 82 Einträgen bleibt `licenseVerified: false`; Asset-Freigabe ist keine Lizenzfreigabe.
- Quellenbestand: **7 Master-Sheets** unter `game_assets/sprites/characters/C01_character-male/`, dazu `C01_character-male_manifest.json`, `assets_meta.json` und `C01_character-male_summary.md`. Die 81 freigegebenen `*_OK.webp`-Einzelkopien verbleiben im Quellordner; Runtime-Kopien liegen getrennt unter `game_assets/runtime/sprites/characters/C01_character-male/`.
- Modul-Verteilung laut Rig-Blueprint: 9 Körperteile (6 Front, 2 Back, 1 Three-quarter-Schuhe), 4 Kopfansichten, 48 Gesichtsausdruck-/Gesichtsvarianten (16 Front, 16 Three-quarter, 16 Side) sowie 20 Hand-/Interaktionsposen (16 Geräteposen, 4 generische Handposen).
- Der Blueprint verwendet einen **1000×1000 normierten Referenzraum** mit Ursprung links oben und Bodenlinie (y=0.985). Das ist ausdrücklich nicht der Nachweis, dass jede einzelne WebP-Datei 1000×1000 Pixel groß ist.
- Gelenk-Landmarks: 17 Punkte (Beckenwurzel, Wirbelsäule, Hals/Kopf, je Schulter/Ellbogen/Handgelenk und Hüfte/Knie/Knöchel links/rechts). Sämtliche Koordinaten haben weiterhin den Status `provisional_reference_estimate`; sämtliche 81 Asset-Anker sind `null` / `needs_alpha_bbox_calibration`. Z-Reihenfolge ist als zehn Layer von Füßen (10) bis Gesicht (90) dokumentiert.
- Perspektiven: Front nur teilweise rigbar; Three-quarter und Side enthalten nur Kopf/Gesicht; Back enthält Torso/Becken. Fehlende Gliedmaßen-/Schuhpaare sind im Blueprint benannt. Keine Perspektiv-Mischung und keine Spiegelung einzelner asymmetrischer Teile.
- `renderReady=false`, alle modularen Slots `enabled=false`, `mirrorAllowed=false`. Der vollständige Front-Sprite bleibt verbindlicher Runtime-Fallback und darf nicht durch freie Rig-Montage ersetzt werden.

**Alpha-Bounds-Bericht (CI-Lauf #50170440063, Commit `9028c560`, Artefakt `c01-alpha-bounds-265`):** Der Bericht enthält 81/81 modulare Assets. Die 48 Gesichtssprites haben einheitlich 120×90 px; die übrigen 33 Dateien besitzen unterschiedliche Abmessungen (u. a. Körperteile von 124×355 bis 645×577 px). Bei den 48 Gesichtssprites berührt der gemessene Alpha-Bounding-Box-Rahmen bei 34 Dateien links und rechts den Canvas-Rand; bei 15 Dateien berührt er oben und unten den Rand. Das ist ein gezielter visueller Prüfhinweis auf mögliche knappe Zuschnitte, aber allein kein Beweis für abgeschnittene Motive. Der sichtbare Alpha-Anteil liegt über alle modularen Assets zwischen 9,45 % und 82,81 % (Mittelwert 43,36 %). Der CI-Bericht enthält keine anatomischen Gelenkpivots. Der vollständige Front-Referenzsprite ist nicht Teil dieses 81-Dateien-Berichts; seine Maße und der Alpha-Kanal wurden in der folgenden separaten Prüfung ermittelt.


**Visuelle Stichprobe und Full-Body-Messung (2026-12-18):**
- Alle 7 Quell-Master-Sheets wurden visuell stichprobenartig geprüft und technisch vermessen: jedes Sheet ist **2720×1530 px (16:9)**. Die JPG-Master zeigen den laut Quellmanifest vorgesehenen Magenta-Chroma-Key-Hintergrund (`#FF00FF`); daraus darf keine Aussage über Runtime-Transparenz abgeleitet werden.
- Die Runtime-Referenz `c01_character-male_full_front.webp` misst **88×257 px**. Der WebP-Extended-Header weist einen Alpha-Kanal aus. Das Seitenverhältnis (0,342) stimmt mit der im Walker-Code dokumentierten Proportion überein. Das Quellmanifest nennt 480 px Ziel-Stehhöhe; bei exakt 480 px Ausgabehöhe entspräche dies einer Skalierung um ca. **1,87×**. Ob dadurch auf realen Geräten sichtbare Weichzeichnung entsteht, ist noch durch Geräte-Sichtprüfung zu klären.
- Repräsentative Runtime-Dateien aus Körper, Kopf und Gesicht wurden visuell geöffnet. Die Dateien besitzen Alpha-Freistellung. Bei mehreren modularen Stichproben ist ein **grünlicher Saum an Außenkonturen** sichtbar. Das ist ein Qualitätsprüfhinweis (mögliche Kanten-/Keying-Artefakte), aber noch keine pauschale Fehlerdiagnose; keine Datei wurde retuschiert oder ersetzt.
- Die Master-Sheet-Canvas-Konsistenz ist damit technisch bestätigt. Alle **48 Gesichtscrops** (16 Front, 16 Three-quarter, 16 Side) wurden einzeln visuell geöffnet. Kein eindeutiges Motiv-Clipping festgestellt; an Augen- und Mundkonturen treten jedoch wiederkehrende grünliche bzw. rosafarbene Farbsäume auf. Der Alpha-Bounds-Randkontakt ist für sich allein weiterhin kein Clipping-Beweis.

**Export-Pipeline-Befund / nächste technische Stufe (2026-12-18):**
- Die dokumentierte Quellpipeline `tool/assets/process_game_assets.py` enthält bereits einen separaten `two-pass`-Chroma-Keyer (`tool/assets/two_pass_keyer.py`) mit Kanten-Despill und Diagnosepanels. Der CLI-Schalter `--keying-pipeline two-pass` ist optional; der dokumentierte CLI-Default ist weiterhin `legacy`. Die bestehenden C01-Runtime-Manifest-Einträge enthalten keinen Nachweis, mit welchem Keying-Profil die aktuell freigegebenen WebPs erzeugt wurden.
- Die C01-Masterdateien im Repository liegen tatsächlich als sieben **JPG**-Dateien vor (je 2720×1530 px), während `C01_character-male_manifest.json` und `C01_character-male_summary.md` `source_format: png` bzw. `.png` als kanonisches Quellformat dokumentieren. JPG ist verlustbehaftet; bei Magenta-Chroma-Keying kann das Farbunterabtastungs-/Kompressionsartefakte an Kanten begünstigen. Das ist eine plausible Ursache für die beobachteten Säume, aber noch kein durch einen A/B-Export belegter Kausalnachweis.
- Sicherer Kandidatenweg: alle sieben C01-Sheets gezielt mit `--keying-pipeline two-pass` und `--diagnostics-dir` in einen isolierten QA-Ausgabepfad neu verarbeiten; Original-JPGs, freigegebene `*_OK.webp`-Dateien und Runtime-Manifest dabei unverändert lassen. Kandidaten erst nach Sichtvergleich auf hellem/dunklem Checkerboard, Randdetail-Erhalt und QA-Gate separat freigeben. Ein automatisches Überschreiben der bestehenden C01-Assets ist ausdrücklich ausgeschlossen.
- Ein verlustfreier PNG-Masterbestand ist im aktuellen Git-Tree nicht vorhanden. Für einen Qualitätsvergleich ist deshalb zunächst der Zwei-Pass-Export aus den vorhandenen JPG-Mastern möglich; ein echter verlustfreier Re-Export setzt die ursprünglichen PNG-Master voraus.
**Kalibrierungsgrenze / offene QA:** Alpha-Bounds dürfen nicht als anatomische Gelenkpivots interpretiert werden. Offen bleiben die vollständige Sichtprüfung der randberührenden Gesichtscrops und Kontursäume, die Bewertung der Full-Body-Schärfe bei der tatsächlichen Geräte-Ausgabegröße sowie die anatomischen Anschlusskoordinaten. Die frühere Nutzer-/Pipeline-Freigabe der C01-Assets bleibt als Freigabestatus bestehen; sie hebt diese zusätzliche Rig-/Qualitätsprüfung nicht auf. Die Farbsäume wurden dokumentiert, aber keine Asset-Datei wurde im Audit verändert. Ein Alpha-Neuexport bzw. eine Retusche der bereits freigegebenen Quelldateien erfolgt erst nach Nutzerentscheidung.


**C01-Masterformat-Korrektur (2026-12-18):** Die sieben C01-Master-Sheets liegen ausschließlich als verlustfreie `.webp` im Repository. Die sieben JPG-Konvertierungsvorlagen wurden nach erfolgreicher Pixelgleichheitsprüfung entfernt. Die getrennten freigegebenen `*_OK.webp`-Dateien und die 82 Runtime-Dateien blieben unverändert. Manifest und Summary verweisen auf die WebP-Masterpfade. Die Konvertierungs-Action lief erfolgreich durch (Run `50192270422`); die anschließende Bereinigung wurde direkt auf `main` committed. Keine Nutzerprüfung im Spiel erforderlich.


**C01 Zwei-Pass-Kandidatenlauf #8 (2026-12-18):**
- Die sieben tatsächlichen Master-Sheets liegen als verlustfreie `*_NEW.webp` unter `game_assets/sprites/characters/C01_character-male/`. Der zuvor noch auf JPG ausgerichtete Kandidatenworkflow wurde auf diese Quellen umgestellt.
- GitHub Actions Run `50210645202` (Commit `08b5722`) erfolgreich; Artefakt `c01-two-pass-candidates-8` (ID `17188448507`, 12,2 MB). Sieben Quellen verarbeitet, null übersprungen, null fehlgeschlagene Quellen, null QA-FAIL-Frames, null nicht quittierte FAILs.
- Das isolierte Artefakt enthält 81 `_QA.webp`-Kandidaten, 7 Keying-Diagnosepanels, 81 A/B-Checkerboard-Vergleiche (bestehendes `_OK` gegen Zwei-Pass-`_QA`, jeweils hell/dunkel), den 81-Asset-Alpha-Bounds-Bericht und die 1000×1000-Referenz-Koordinatenplatte.
- **A/B-Ergebnis:** Alle 81 Kandidaten sind auf den gerenderten hellen und dunklen Vergleichspanels pixelidentisch zu den bisherigen `_OK`-Exports (Mean absolute RGB difference 0,0; 0 abweichende Pixel). Die Zwei-Pass-Neuverarbeitung liefert somit keinen messbaren Kanten-/Halo-Gewinn gegenüber dem Bestand. Die bekannten feinen Farbsäume werden dadurch nicht nachweislich behoben; keine aggressive Retusche und kein Austausch der bestehenden Freigaben.
- Der Alpha-Bounds-Bericht bestätigt 81/81 geometrische Messungen, kennzeichnet jedoch jeden Pivot ausdrücklich als `not_inferred_requires_anatomical_review`. Die 17 Gelenk-Landmarks bleiben provisorisch, sämtliche Asset-Anker null, `renderReady=false`, modulare Slots deaktiviert. Die Referenzplatte ist keine anatomische Pivotmessung.
- `C01_character-male_manifest.json` und `C01_character-male_summary.md` wurden auf die tatsächlichen WebP-Masterpfade unter `characters/` synchronisiert. Die 81 bestehenden `*_OK.webp`, 82 Runtime-Dateien und Runtime-Manifest wurden nicht verändert. `licenseVerified=false` bleibt bestehen.
- **Status:** Kandidatenexport und technische A/B-Prüfung abgeschlossen; kein Kandidat zur Übernahme empfohlen oder freigegeben. Full-Body-Schärfe bei echter WorldStage-Geräteausgabe, anatomische Pivot-/Gelenkkalibrierung, Front-Overlay und getrennte Runtime-/Lizenzprüfung bleiben offen.


**C01-Bestandsabgleich / Implementierungsstatus (2026-12-18, Verifikation):** Die Nutzerfreigabe für C01 liegt bereits vor. Im Quellordner befinden sich exakt **81 vorhandene `*_OK.webp`-Einzelassets**; im Runtime-Ordner liegen **82 WebP-Dateien** (81 modulare Frames plus Full-Body-Referenz). Das Runtime-Manifest führt alle 82 C01-Einträge als `approved`; die 81 modularen Einträge zusätzlich mit `approval: approved`. Der bestehende Zwei-Pass-Lauf #9 erzeugte nur QA-Duplikate, die pixelidentisch zu den bestehenden `_OK`-Dateien sind. Diese Duplikate werden nicht erneut umbenannt oder als neue Version publiziert. **C01-Assets sind somit bereits auf `_OK` gesetzt und technisch in die Runtime synchronisiert.** Die Flutter-Spielintegration nutzt `C01CharacterSprite` mit der Full-Body-Referenz für Onboarding/Idle-Fallback und `WalkerCharacter` für Tap-to-Walk; die 81 modularen Teile bleiben wegen nicht kalibrierter Pivots bewusst unmontiert. Der fehlende Implementierungsschritt ist ausschließlich der echte alternierende F01–F06-Full-Body-Walkcycle.


**C01 Walkcycle-Renderer (2026-12-18):** `C01CharacterSprite` und `WalkerCharacter` unterstützen optional eine geordnete F01–F06-Sequenz und takten sie mit 8 FPS (750 ms pro vollständigem Loop). Ohne sechs Framepfade bleibt der bestehende Full-Body-Fallback aktiv; Reduced Motion bleibt statisch. Ein Regressionstest prüft die Frameauswahl. **Noch keine Frame-Bilddateien vorhanden:** Die Renderer-Verdrahtung ist vorbereitet, aber nicht als echter Walkcycle freizugeben oder zu bezeichnen. Die sechs QA-Frames, visuelle Abnahme, Runtime-Promotion und ein grüner CI-Nachweis stehen weiterhin aus.


**C01-Modulrig – Wiederintegration (2026-12-18):** Die Flutter-Komponente `C01CharacterSprite` setzt die freigegebenen Runtime-Einzelteile wieder zu einem gemeinsamen Cutout-Charakter zusammen. Die Charakterauswahl verwendet diese Montage für Idle; `WalkerCharacter` übergibt die Laufphase an dieselbe Montage. Der vorherige Full-Body-Framepfad ist aus dieser Komponente entfernt. Die Regressionstests prüfen die sichtbaren Layer und die gemeinsame Nutzung in Idle/Walk. **Nicht mit finaler Rig-Freigabe verwechseln:** `rig_blueprint.json` bleibt `renderReady=false`; Gelenk-/Fußanker sind noch nicht anatomisch kalibriert, und die Spiegelung generischer Gliedmaßen ist noch visuell zu prüfen. Smartphone-Sichtprüfung und grüner CI-Nachweis stehen aus. Die zugelassenen Quelldateien und Runtime-Assets wurden nicht verändert.


**S08-Stadtpark-Freigabe (2026-12-18):** Auf ausdrückliche Nutzeranweisung wurden alle 163 technisch verarbeiteten S08-Ausgaben von `_QA.webp` nach `_OK.webp` umbenannt und in den vier Layer-Metadaten mit `status: OK`, `approval: approved` und `approved_at` dokumentiert (l1_base: 1, l2_dynamic: 155, l3_occlusion: 3, l4_fx_light: 4). Die ursprünglichen `_NEW`-Quellen und vorhandenen QA-Berichte bleiben erhalten. Vorhandene Anchor-/Keying-Warnhinweise wurden nicht entfernt oder umgedeutet. Die Freigabe ist keine Lizenzfreigabe und löst keinen Runtime-Sync aus; `licenseVerified` bleibt separat zu prüfen.


## C01 v3.0.0 Rig-Reimport – 2026-12-18

- Die beiden Archive `C01_character-male_part1_rig_and_sprites.zip` und `C01_character-male_part2_transparent_sheets.zip` wurden durch die Import-Action geprüft und in `game_assets/C01_character-male_import_package/` bereitgestellt (die redundanten Root-ZIPs wurden am 23.12.2026 entfernt).
- Paketprüfung: 81 transparente Einzel-PNGs in sieben Gruppen, sieben transparente PNG-Sheets, 17 Bones, vier Perspektiven, 14 Animationsdefinitionen und neun QA-Previews.
- Das verbindliche v3-Rig-JSON und die dazugehörige Manifest-/Summary-Dokumentation bleiben zusammen im Importpaket. Die fehlerhaften historischen `repo_path`-Angaben wurden auf die tatsächlichen Paketpfade korrigiert.
- `C01CharacterSprite` verwendet jetzt den datengetriebenen Flutter-Renderer aus `lib/game/c01_character_rig_v3_widget.dart`. Gelenkpivots, Attachments, Spritegrößen und Z-Reihenfolge werden aus dem v3-Rig gelesen; Handgelenk-Pivots werden als separate Attachment-Pivots berücksichtigt. Die alten manuell geschätzten Größen/Anker sind aus dem aktiven Renderer entfernt.
- Die neuen PNG-Sprites und das v3-Rig-JSON sind in `pubspec.yaml` als Runtime-Assets eingebunden.
- **Status: technische Integration in Arbeit / Sichtprüfung offen.** CI-Formatierung, Analyse, Tests und Android-APK-Build müssen auf dem finalen Commit erfolgreich sein. Anschließend ist die tatsächliche Darstellung in Charakterauswahl und Spielfeld auf einem Gerät visuell zu prüfen. Erst danach wird C01 v3 als visuell freigegeben markiert.
