# Equipment-Sprites

Jeder Gegenstand besitzt einen eigenen Produktordner unter assets/sprites/equipment/<product_id>/. Shop-, In-Game- und Zustandsvarianten liegen gemeinsam beim Produkt. Ventilator-Animationsframes liegen ebenfalls im Ordner umluftventilator/.

Alle freigestellten Laufzeitdateien enden auf _final.png. Quellbilder liegen getrennt unter assets/source/generated/equipment/<product_id>/ und dürfen nicht direkt aus dem Quellordner geladen werden.

## Umluftventilator – Varianten- und Dateinamensschema

- Varianten 01–02: Premium
- Varianten 03–04: Standard
- Variante 05: Einsteiger / Low Budget
- Einheitlicher Asset-Stamm für die sechs Einsteiger-Rotorframes: `equip_umluftventilator_anim_01_final.png` bis `equip_umluftventilator_anim_06_final.png`.
- Shop- und In-Game-Ansicht der Einsteiger-Variante: `equip_umluftventilator_einsteiger_shop_final.png` und `equip_umluftventilator_einsteiger_ingame_icon_final.png`.
- Die Preisklasse wird als Metadatum in `assets/processing.json` und `assets/manifest.json` geführt; Quellbilder bleiben unverändert.
