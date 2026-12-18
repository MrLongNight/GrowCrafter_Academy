# City Map – Additional Animation Overlay Production Brief

## Ziel

Erzeuge vier zusätzliche, voneinander unabhängige Animations-Spritesheets für die bestehende GrowCrafter-City-Map. Sie ergänzen die bereits definierten Basis- und sechs Overlay-Assets. Sie dürfen die Masterkarte, vorhandene Gebäude, Straßen, LOD-Quadranten, Occlusion-Maske oder vorhandene Sprite-Sheets nicht verändern.

Als Stilreferenz die freigegebene City-Map-Mastergrafik verwenden. Falls sie nicht als Referenzbild vorliegt, den bestehenden GrowCrafter-2D-Comic-/Graphic-Novel-Stil mit isometrischer 3/4-Vogelperspektive, klaren Ink-Outlines, warmen urbanen Farben und konsistenten Objektmaßstäben nachbilden.

## Gemeinsame Produktionsregeln

- Jedes Motiv als eigene PNG-Datei mit echtem transparentem RGBA-Hintergrund liefern. Kein schwarzer, weißer, karierter oder magentafarbener Hintergrund.
- Keine Kartenbestandteile, Straßenstücke, Gebäude, UI, Texte, Logos, Beschriftungen, Wasserzeichen, Rahmen oder Legenden in die Sheets einbauen.
- Exaktes, gleichmäßiges Sprite-Grid ohne Zwischenräume, Trennlinien, Außenränder oder Beschriftungen. Alle Zellen identisch groß.
- Frames in Leserichtung links nach rechts, obere Reihe zuerst. Eine Zelle enthält genau einen vollständigen Animationsframe.
- Motivgröße, Kamerawinkel, Perspektive, Beleuchtung, Outline-Stärke und Farbpalette bleiben über alle Frames konstant.
- Alle Frames müssen denselben Maßstab und einen stabilen Pivot/Anker besitzen. Keine springenden Positionen, keine zufälligen Größenänderungen und keine wechselnden Perspektiven.
- Nahtloser Loop: letzter Frame muss ohne sichtbaren Sprung in den ersten übergehen. Keine Ein-/Ausblendung, sofern sie nicht Teil der beschriebenen Bewegung ist.
- Antialiasing nur an Objektkanten; Alpha sauber ohne farbige Säume. Keine Schatten außerhalb des Objekts, die in Nachbarzellen hineinragen.
- Keine Bewegungsunschärfe. Konturen müssen auch bei mobiler Darstellung lesbar bleiben.
- Die Zellen dürfen keine Objektteile abschneiden. Bei jeder Zelle genügend transparenten Sicherheitsabstand zum Rand lassen.
- Kein Asset automatisch als runtime-approved deklarieren. Maße, Hashes, Pivot, Bounds und QA-Status werden erst nach dem tatsächlichen Export und Import eingetragen.

## Sheet A – Fußgänger auf dem Gehweg

**Datei / Asset-ID:** city_pedestrians_walk_original.png / city_pedestrians_walk  
**Grid:** 4 Spalten × 2 Reihen, 8 Frames  
**Empfohlene Ausgabe:** 1024×512 px, Zellen 256×256 px  
**Loop:** 8 Frames, 8–10 FPS, zyklischer Gehschritt

Zwei bis drei stilistisch zusammenpassende, erwachsene Stadtbewohner als kleine Gruppe, die auf einem Gehweg in einer Richtung spaziert. Isometrische 3/4-Ansicht passend zur Stadtkarte. Die Gruppe bleibt in allen Frames vollständig sichtbar und bewegt Beine/Arme in einem natürlichen, ruhigen Gehzyklus. Körperposition und Gruppenabstand bleiben stabil; keine Unterhaltungsgesten oder Richtungswechsel. Keine erkennbare Markenbekleidung, keine lesbaren Schriftzüge. Füße und Bodenkontakt müssen für einen stabilen Pivot am Boden ausgerichtet sein.

**Anker:** Bodenmitte zwischen den Füßen der Gruppe.  
**Runtime-Layer:** l2_dynamic, nach Welt-Y sortieren.  
**Blend:** srcOver, Alpha erhalten.

## Sheet B – Fahrradfahrer

**Datei / Asset-ID:** city_cyclist_ride_original.png / city_cyclist_ride  
**Grid:** 4 Spalten × 2 Reihen, 8 Frames  
**Empfohlene Ausgabe:** 1024×512 px, Zellen 256×256 px  
**Loop:** 8 Frames, 10–12 FPS, gleichmäßige Pedalumdrehung

Eine einzelne erwachsene Person auf einem schlichten Stadtrad, in derselben isometrischen 3/4-Perspektive wie Straßen und Fahrzeuge der Karte. Das Fahrrad fährt konstant in einer diagonalen Straßen-/Wegrichtung. Pedale, Beine und Räder bewegen sich zyklisch; Oberkörper und Fahrradrahmen bleiben stabil. Alle acht Frames bilden einen vollständigen, nahtlosen Pedalzyklus. Keine perspektivischen Sprünge, keine wechselnde Fahrradgröße, kein Richtungswechsel. Räder und Füße dürfen nicht abgeschnitten werden.

**Anker:** Bodenkontaktpunkt unter der Radmitte zwischen den Reifen.  
**Runtime-Layer:** l2_dynamic, nach Welt-Y sortieren.  
**Blend:** srcOver, Alpha erhalten.  
**Hinweis:** Keine Spiegelung als einzige alternative Fahrtrichtung voraussetzen; FlipX wird später nur nach visueller Prüfung freigegeben.

## Sheet C – Stadtpark-Brunnen

**Datei / Asset-ID:** city_fountain_loop_original.png / city_fountain_loop  
**Grid:** 3 Spalten × 2 Reihen, 6 Frames  
**Empfohlene Ausgabe:** 768×512 px, Zellen 256×256 px  
**Loop:** 6 Frames, 8 FPS, ruhiges kontinuierliches Wasserspiel

Ein kompakter, stilisierter öffentlicher Stadtpark-Brunnen, passend zum Maßstab der bestehenden Karte. Der Brunnen bleibt exakt an derselben Stelle und in derselben Größe. Nur Wasserstrahlen, fallendes Wasser und kleine Oberflächenwellen verändern sich subtil. Kein Wasser spritzt über die Zelle hinaus. Sockel und Becken bleiben in allen Frames deckungsgleich, damit die Animation ohne Flackern geloopt werden kann.

**Anker:** Bodenmitte des Brunnenbeckens.  
**Runtime-Layer:** l2_dynamic, nach Welt-Y sortieren.  
**Blend:** srcOver, Alpha erhalten.

## Sheet D – Dach-/Schornstein-Dampf

**Datei / Asset-ID:** city_rooftop_steam_original.png / city_rooftop_steam  
**Grid:** 3 Spalten × 2 Reihen, 6 Frames  
**Empfohlene Ausgabe:** 768×512 px, Zellen 256×256 px  
**Loop:** 6 Frames, 6–8 FPS, langsames Aufsteigen und Auflösen

Eine kleine, dezente Dampfwolke, die aus einem kurzen Schornstein-/Dachlüftungsrohr aufsteigt. Das Rohr selbst wird NICHT gezeichnet; nur der Dampf ist sichtbar und wird später über einem existierenden Dachanker platziert. Dampf steigt weich nach oben, verbreitert sich leicht und löst sich in einem nahtlosen Loop auf. Transparenz und Form ändern sich subtil; kein Rauchschwall, kein Feuer, keine dunkle Rußwolke.

**Anker:** Mittelpunkt am unteren Ursprung des Dampfes, dort wo er aus dem nicht dargestellten Rohr austritt.  
**Runtime-Layer:** l2_dynamic_foreground, feste Priorität 6000 nur wenn die Position visuell als Himmel-/Dach-Foreground bestätigt ist; sonst an Dach-/Occlusion-Vertrag anpassen.  
**Blend:** srcOver, Alpha erhalten.

## Export- und Abnahmecheck

Für jedes Sheet einzeln liefern:
1. PNG mit echtem RGBA-Alpha.
2. Exakte Pixelmaße und Grid-Angabe.
3. Frame-Reihenfolge und Frame-Anzahl.
4. FPS und Loop-Flag.
5. Pivot als normalisierte Koordinate innerhalb einer Zelle (0.0–1.0).
6. Kurze Beschreibung des vorgesehenen Kartenankers und Render-Layers.
7. Kontaktbogen/Preview zur visuellen Prüfung.

Vor Freigabe prüfen:
- Alpha-Hintergrund tatsächlich transparent und ohne Halo.
- Gleichmäßige Zellmaße, keine Gutter oder abgeschnittenen Frames.
- Pivot bleibt über alle Frames stabil.
- Loop läuft ohne Sprung oder Flackern.
- Motivmaßstab passt zur Masterkarte.
- Keine Überschneidung mit UI-Hotspots oder ungewollte Verdeckung.
- Renderpriorität ist fachlich korrekt.

Wichtig für den aktuellen Repository-Import: Der vorhandene City-Map-Importer akzeptiert derzeit ausschließlich die elf bereits definierten Basisdateien und bricht bei unbekannten Bildern absichtlich ab. Diese vier neuen Dateien daher zunächst separat ablegen. Erst nach Erweiterung des Importers um den dynamischen animation_overlays-Importzweig in den produktiven City-Map-Drive-Ordner übernehmen.
