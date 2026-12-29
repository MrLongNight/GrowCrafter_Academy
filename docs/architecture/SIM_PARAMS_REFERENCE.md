# Reallife-Simulations-Parameter-Bibel (Referenz)

> **Quelle:** Extrahiert aus `[DUPLIKAT]_00_Master_Curriculum_SimParams.pdf` (Teil 2, S. 75–104; Rechtsstand 09.12.2026).
> **Zweck:** Referenz für `lib/core/config/*` und `lib/core/automation/smart_monitor_evaluator.dart` (`GAME-11`), ohne das 1-MB-PDF ins Git zu legen.

# Teil 2: Vollständige 
Reallife-Simulations-Parameter-Bibel 
Die folgende Parameter-Bibel definiert sämtliche Zustandsvariablen, mathematischen 
Kernbeziehungen, Wertebereiche, Phasen-Optima und Wechselwirkungen der 
Simulations-Engine von GrowCrafter Academy. 
## 2.1 Umwelt und Mikroklima 
Das Mikroklima im Anbauraum wird durch die gekoppelte Psychrometrie aus Lufttemperatur, 
Blattoberflächentemperatur, relativer Luftfeuchtigkeit und Gasaustausch bestimmt. Die 
Simulations-Engine berechnet Sättigungsdampfdruck (SVP in kPa), Luft-VPD, Blatt-VPD (Leaf 
VPD) und Taupunkt (Td in °C) über die modifizierte Magnus-Formulierung: 
SVP(T) = 0{,}61078 \cdot \exp\!\left(\frac{17{,}2694 \cdot T}{T + 238{,}3}\right) VPD_{\text{Luft}} 
= SVP(T_{\text{Luft}}) \cdot \left(1 - \frac{rH}{100}\right), \qquad VPD_{\text{Blatt}} = 
SVP(T_{\text{Blatt}}) - SVP(T_{\text{Luft}}) \cdot \frac{rH}{100} T_d = \frac{238{,}3 \cdot 
\ln\!\left(\frac{rH}{100} \cdot \frac{SVP(T_{\text{Luft}})}{0{,}61078}\right)}{17{,}2694 - 
\ln\!\left(\frac{rH}{100} \cdot \frac{SVP(T_{\text{Luft}})}{0{,}61078}\right)} 
Die Trennung zwischen Luft-VPD und Blatt-VPD ist physikalisch unverzichtbar: Bei 26 °C 
Lufttemperatur (SVP = 3,34 kPa) und 60 % rH beträgt das Luft-VPD 1,34 kPa; liegt das 
LED-bestrahlte Blatt durch Transpirationskühlung 2 °C unter der Lufttemperatur (24 °C, SVP = 
2,97 kPa), sinkt das effektiv wirksame Blatt-VPD auf 0,96 kPa — eine Differenz von 0,38 kPa. 

<!-- Quelle: 00_Master_Curriculum_SimParams.pdf, S. 76 -->

Kühlt der Raum beim Abschalten der Beleuchtung bei unveränderter absoluter Luftfeuchte ab 
(z. B. von 24 °C und 53 % rH auf 18 °C), steigt die relative Luftfeuchtigkeit physikalisch auf rund 
77 %; unterschreitet die Blattoberflächentemperatur den Taupunkt, wird das Blatt-VPD ≤ 0 kPa 
und es entsteht sofort freies Kondenswasser. 
Die folgende Tabelle spezifiziert alle Umwelt- und Mikroklima-Parameter für die 
Simulations-Engine: 
Parameter Einheit Wertebereich 
(Min / Stress / 
Letal) 
Optimum je 
Phase 
(Keimling / Veg 
/ Frühblüte / 
Spätblüte) 
Zentrale 
Wechselwirkun
gen & 
Simulations-Lo
gik 
Primärquelle 
Lufttemperatu
r Tag (T_Tag) 
°C Bereich: 10–40 
°C Stress: <15 
°C oder >30 °C 
Letal: <0 °C / 
>42 °C 
Keimling/Steckl
ing: 23–26 Veg: 
24–28 
Frühblüte: 
23–26 
Spätblüte: 
20–24 (bei 
CO₂-Begasung 
bis 28–30) 
Photosynthese-
Optimum bei 
25–30 °C 
(Maximum 
24,60 
µmol·m⁻²·s⁻¹ 
bei 30 °C & 
1.500 PPFD); 
>30 °C senkt 
gs, PN und 
WUE deutlich; 
überhöhte 
Lufttemperatur
en verringern 
den 
Sekundärmeta
bolit-Ertrag. 
Chandra, Lata, 
Khan & ElSohly 
(2008): 
Photosynthetic 
response of 
Cannabis 
sativa L. to 
variations in 
PPFD, 
temperature 
and CO2 
conditions, 
Physiol. Mol. 
Biol. Plants; 
Environmental 
and 
Experimental 
Botany (2025), 
230: 106085. 
Lufttemperatu
r Nacht 
(T_Nacht) & 
DIF 
°C DIF = T_Tag − 
T_Nacht: −6 
bis +10 °C 
Stress: <12 °C 
oder starker 
Temperaturabfa
ll 
(Kondensation) 
Veg: 20–23 
(DIF +2 bis +5) 
Frühblüte/Stret
ch: 22–24 (0- 
bis leicht 
negativer DIF) 
Spätblüte: 
17–20 
Positiver DIF 
fördert 
Internodienstre
ckung, 0- oder 
negativer DIF 
hemmt sie (aus 
Gewächshaus-
Kulturen wie 
Chrysantheme/
Gurke 
übertragen; 
besonders 
ausgeprägt im 
Kurztag; 
Cannabis-spezi
fische 
DIF-Studien 
Myster & Moe 
(1995): Effect 
of diurnal 
temperature 
alternations on 
plant 
morphology in 
some 
greenhouse 
crops, Scientia 
Horticulturae; 
Caplan et al. 
(2019), 
HortScience. 

<!-- Quelle: 00_Master_Curriculum_SimParams.pdf, S. 77 -->

Parameter Einheit Wertebereich 
(Min / Stress / 
Letal) 
Optimum je 
Phase 
(Keimling / Veg 
/ Frühblüte / 
Spätblüte) 
Zentrale 
Wechselwirkun
gen & 
Simulations-Lo
gik 
Primärquelle 
sind rar); 
starker 
Nachtabfall 
hebt rH stark 
an. 
Blattoberfläch
entemperatur 
(LST / ΔT) 
°C Offset ΔT = 
T_Blatt − 
T_Luft: Normal: 
−2 bis +2 °C 
Extrem 
(Trockenstress 
+ Windstille): 
+6 °C (Feld), 
+8 °C (LED), 
+10 °C 
(Gewächshaus)
, +12 °C (HPS) 
Folgt 
T_Tag-Optimu
m; unter LED 
bei ungestörter 
Transpiration 
typisch 1–2 °C 
kühler als Luft 
Reihenfolge 
der 
Blatterwärmung
: HPS > 
Gewächshaus-
Sonne > LED > 
Freiland-Sonne
. LEDs geben 
Wärme 
konvektiv statt 
als langwellige 
IR-Strahlung ab 
und reduzieren 
die Erwärmung 
dicker, 
schwach 
transpirierender 
Blütenstände. 
Erhöhtes CO₂ 
(−30 % gs) 
hebt LST in 
allen Szenarien 
um +1 °C. 
Nelson & 
Bugbee (2015): 
Analysis of 
Environmental 
Effects on Leaf 
Temperature 
under Sunlight, 
High Pressure 
Sodium and 
Light Emitting 
Diodes, PLOS 
ONE (Utah 
State 
University). 
Relative 
Luftfeuchtigke
it (rH) 
% Bereich: 
20–100 % 
Stress: <35 % 
oder >75 % in 
der Blüte 
Keimling/Steckl
ing: 70–85 Veg: 
55–70 (Ref. 
Caplan 2019: 
73 %) 
Frühblüte: 
50–60 
Spätblüte: 
40–50 
Dauerhaft hohe 
rH (78–98 %) 
gegenüber 
niedrigerer rH 
(37–58 %) 
verringerte 
Gesamtbiomas
se um 75,3 %, 
Blütenbiomass
e um 71,0 %, 
Nodienzahl um 
29,3 %, 
verzögerte die 
Blüte um 3 
Corredor-Perill
a, Kwon & Park 
(2025): 
Elevated 
relative 
humidity 
significantly 
decreases 
cannabinoid 
concentrations 
while delaying 
flowering 
development in 
Cannabis 

<!-- Quelle: 00_Master_Curriculum_SimParams.pdf, S. 78 -->

Parameter Einheit Wertebereich 
(Min / Stress / 
Letal) 
Optimum je 
Phase 
(Keimling / Veg 
/ Frühblüte / 
Spätblüte) 
Zentrale 
Wechselwirkun
gen & 
Simulations-Lo
gik 
Primärquelle 
Wochen und 
senkte 
Gesamt-CBD 
um Faktor 4,6 
(CBDA −4,9×, 
CBCA −13×). 
sativa L., 
Frontiers in 
Plant Science; 
Caplan et al. 
(2019), 
HortScience. 
VPD (Luft & 
Blatt) 
kPa Bereich: 
0,0–3,0 kPa 
Kondensation: 
≤0,0 kPa Zu 
feucht: 
<0,4–0,6 kPa 
Zu trocken: 
>1,6–2,0 kPa 
Keimling/Steckl
ing: 0,4–0,8 
(Gartenbau-Pra
xis) Veg: 
0,8–1,2 (Ref. 
Corredor-Perill
a 2025: 
0,92–1,29) 
Frühblüte: 
0,8–1,1 
Spätblüte: 
1,0–1,5 
Treibt den 
Dampfdruckgra
dienten der 
Transpiration, 
jedoch wegen 
aktiver 
Stomata-Regul
ation nicht 
streng linear. 
Niedriges VPD 
(0,25–0,62 
kPa) bremst 
Transpiration, 
Ca²⁺-Transport 
und Blüte und 
fördert Botrytis; 
sehr hohes 
VPD (>1,6 kPa) 
erzwingt 
Stomataschlus
s und 
konzentriert 
Substratsalze 
auf. 
Corredor-Perill
a, Kwon & Park 
(2025), 
Frontiers in 
Plant Science; 
Protected 
Cultivation of 
Medicinal 
Hemp (MDPI, 
Vol. 51/1/13); 
Nelson & 
Bugbee (2015). 
Taupunkt (Td) °C Kritische 
Schwelle: 
T_Blatt ≤ Td 
Sicherheitsabst
and T_Blatt − 
Td ≥ 2,0 °C 
(besonders bei 
Licht-Aus) 
Sinkt die Blatt- 
oder 
Blütenoberfläch
e auf oder 
unter Td, 
kondensiert 
freies Wasser 
und ermöglicht 
die rasche 
Keimung von 
Botrytis-Sporen
. 
Alduchov & 
Eskridge 
(1996): 
Improved 
Magnus Form 
Approximation 
of Saturation 
Vapor 
Pressure, 
Journal of 
Applied 
Meteorology; 

<!-- Quelle: 00_Master_Curriculum_SimParams.pdf, S. 79 -->

Parameter Einheit Wertebereich 
(Min / Stress / 
Letal) 
Optimum je 
Phase 
(Keimling / Veg 
/ Frühblüte / 
Spätblüte) 
Zentrale 
Wechselwirkun
gen & 
Simulations-Lo
gik 
Primärquelle 
Corredor-Perill
a et al. (2025). 
CO₂-Konzentra
tion 
ppm 
(µmol·mol⁻¹) 
Mangel: <250 
ppm (PN −50 
%, WUE −53 
%) Umgebung: 
400–420 ppm 
Anreicherung: 
700–1.500 ppm 
Arbeitsschutz-
Grenzwert 
(TRGS 900): 
5.000 ppm 
(AGW) 
Ohne 
Begasung: 
400–450 Mit 
Begasung 
(>800–1.000 
PPFD): 
800–1.200 
(Peak 1.500; 
nachts 
abschalten) 
700–750 ppm 
gegenüber 
350–390 ppm 
steigern PN um 
+38 bis +50 % 
(Mittel ~44 %), 
senken gs um 
~42 % und 
Transpiration E 
um ~29 % und 
erhöhen WUE 
um +111 bis 
+191 %. Hebt 
LST um ca. +1 
°C. 
Chandra, Lata, 
Khan & ElSohly 
(2008, 2011), 
Physiol. Mol. 
Biol. Plants; 
BAuA / AGS 
TRGS 900 
(Fassung 
05.06.2026). 
Luftaustausch
rate (Abluft) 
m³/h bzw. 
AC·min⁻¹ 
Mangel: <0,2 
AC·min⁻¹ 
(CO₂-Verarmun
g, Hitzestau) 
Richtwert 
belüftete 
Anlage: bis 1,0 
AC·min⁻¹ 
Offenes Zelt: 
0,5–1,0 
Luftwechsel/mi
n (zzgl. 
Auslegungsres
erve für 
AKF-Druckverl
ust ΔP); 
Sealed-Room 
mit CO₂: 0 
Frischluftwechs
el + aktive 
HVAC 
Bestimmt 
sensible 
Wärmeabfuhr, 
Feuchteabtrans
port, 
CO₂-Nachliefer
ung und 
stabilen 
Unterdruck zur 
vollständigen 
Geruchsbindun
g durch den 
AKF. 
NVAC 
Greenhouse 
Airflow Study; 
Graamans et 
al. (2020), 
Applied 
Energy; 
Activated 
Carbon 
Pressure Drop 
Reference. 
Umluft-Windg
eschwindigkei
t 
m·s⁻¹ Stagnation: 
<0,1 m·s⁻¹ 
Optimum: 
0,3–1,0 m·s⁻¹ 
Starker 
Trocken-/Winds
tress: >1,5–2,0 
m·s⁻¹ direkt am 
Blatt 
Keimling: 
0,1–0,3 Veg: 
0,3–0,6 Blüte: 
0,5–1,0 
(Canopy-Ebene
; Ref. 
Westmoreland 
2023: 1,0 
m·s⁻¹) 
Dünnt die 
Blatt-Grenzschi
cht aus: 0,4 
m·s⁻¹ steigert 
PN um Faktor 
1,3; Erhöhung 
von 0,01 auf 
0,2 m·s⁻¹ 
erhöht 
Transpiration, 
0,2 → 1,0 m·s⁻¹ 
senkt 
Kitaya, 
Shibuya, 
Yoshida & 
Kiyota (2003): 
Effects of air 
current speed 
on gas 
exchange in 
plant leaves 
and plant 
canopies; 
Westmoreland 

<!-- Quelle: 00_Master_Curriculum_SimParams.pdf, S. 80 -->

Parameter Einheit Wertebereich 
(Min / Stress / 
Letal) 
Optimum je 
Phase 
(Keimling / Veg 
/ Frühblüte / 
Spätblüte) 
Zentrale 
Wechselwirkun
gen & 
Simulations-Lo
gik 
Primärquelle 
Blatttemperatur
; verbesserte 
Luftzirkulation 
reduzierte 
Botrytis-Befall 
im 
Gewächshaus 
um 66–92 %. 
et al. (2023); 
Buirs & Punja 
(2025), 
Canadian 
Journal of Plant 
Pathology. 
## 2.2 Licht und Photobiologie 
Die photobiologische Kalibrierung der Simulation beruht auf zwei zentralen Erkenntnissen der 
Universitätsforschung in Guelph und Utah State. Erstens wiesen Rodriguez-Morrison, Llewellyn 
und Zheng (2021) im Gradientenversuch von 120 bis 1.800 µmol·m⁻²·s⁻¹ nach, dass 
Einzelblatt-Lichtkurven die Ertragsreaktion des Gesamtbestandes nicht zuverlässig 
vorhersagen: Während einzelne Blätter deutlich unter 1.800 µmol·m⁻²·s⁻¹ sättigen und ihr 
Fv/Fm-Wert linear sinkt, steigt der trockene Blütenertrag des Bestandes linear bis 1.800 
µmol·m⁻²·s⁻¹ ohne Sättigung, begleitet von steigendem Harvest Index (0,560 → 0,733), 
höherer Blütendichte (0,0893 → 0,115 g·cm⁻³) und einem 4,5-fachen Anstieg des 
Cannabinoid-Gesamtertrags pro Quadratmeter — bei unveränderter Cannabinoid-Konzentration 
pro Gramm. Zweitens zeigten Kusuma, Pattison und Bugbee (2020) sowie Westmoreland, 
Kusuma und Bugbee (2021, 2023), dass für wirtschaftlichen und nachhaltigen Anbau die 
Photonen-Effizienz der Leuchte (µmol·J⁻¹) und ein moderater Blauanteil weit wichtiger sind 
als teure Spektral-Zusätze: Zwischen 4 % und 20 % Blauanteil fiel der Blütenertrag konsistent 
um 0,77 % je Prozentpunkt mehr Blau (−12,3 % bei 20 % Blau), während UV-A- und 
UV-B-Zusatzstrahlung in modernen Hoch-Cannabinoid-Sorten keinen statistisch signifikanten 
Cannabinoid-Anstieg bewirkten, bei hoher Dosis (0,11 mol·m⁻²·d⁻¹) jedoch 
Bestandes-Photosynthese, Fv/Fm und Blütenertrag (−12 %) schädigten. 
http://googleusercontent.com/visual_element_2 
Die Engine berechnet das tägliche Lichtintegral (DLI in mol·m⁻²·d⁻¹) sowie die aus der 
elektrischen Beleuchtungsleistung resultierende Raumwärmelast (über 1 W = 3,412 BTU/h; 
nahezu die gesamte eingesetzte elektrische Energie wird im geschlossenen Raum abzüglich 
des geringen chemisch gebundenen Photosynthese-Anteils als sensible oder über Transpiration 
latente Wärme wirksam): 
DLI = PPFD \cdot h_{\text{Licht}} \cdot 0{,}0036 
Parameter Einheit Wertebereich 
(Min / Stress / 
Letal) 
Optimum je 
Phase 
(Keimling / Veg 
/ Frühblüte / 
Spätblüte) 
Zentrale 
Wechselwirkun
gen & 
Simulations-Lo
gik 
Primärquelle 
PPFD 
(400–700 nm) 
& ePPFD 
µmol·m⁻²·s⁻¹ Kompensations
bereich: 
~30–50 
Keimling/Steckl
ing: 100–250 
Veg: 300–600 
Blütenertrag 
steigt linear bis 
1.800 
Rodriguez-Morr
ison, Llewellyn 
& Zheng 

<!-- Quelle: 00_Master_Curriculum_SimParams.pdf, S. 81 -->

Parameter Einheit Wertebereich 
(Min / Stress / 
Letal) 
Optimum je 
Phase 
(Keimling / Veg 
/ Frühblüte / 
Spätblüte) 
Zentrale 
Wechselwirkun
gen & 
Simulations-Lo
gik 
Primärquelle 
(400–750 nm) Optimum 
ambient CO₂: 
600–1.000 
High-Input: bis 
1.800 getestet 
Stress / 
Photoinhibition: 
>1.500 ohne 
CO₂-/Klima-Abg
leich (Fv/Fm 
sinkt linear) 
(Ref. 425) Blüte 
(ambient CO₂): 
600–1.000 
Blüte (+CO₂): 
1.000–1.500 
µmol·m⁻²·s⁻¹ 
(Cannabinoid-E
rtrag/m² 4,5×; 
HI 0,560 → 
0,733; 
Blütendichte 
0,0893 → 
0,115 g·cm⁻³; 
Gesamtterpene 
8,85 → 12,7 
mg·g⁻¹; Myrcen 
2,0×; Limonen 
1,5×; 
Cannabinoid-% 
unverändert). 
(2021): 
Cannabis Yield, 
Potency, and 
Leaf 
Photosynthesis 
Respond 
Differently to 
Increasing 
Light Levels in 
an Indoor 
Environment, 
Frontiers in 
Plant Science. 
DLI (Daily 
Light Integral) 
mol·m⁻²·d⁻¹ Min: <10 
(Geilwuchs) 
Optimum: 
20–52 Max. 
getestet: 78 
(1.800 PPFD × 
12 h) 
Keimling/Steckl
ing: 6–14 Veg 
(18 h): 20–38 
(Ref. 27,5) 
Blüte (12 h): 
26–52 (mit CO₂ 
bis ~65) 
Beim Übergang 
von 18/6 auf 
12/12 fällt der 
DLI ohne 
PPFD-Erhöhun
g abrupt um ein 
Drittel ab; für 
gleichen DLI 
muss PPFD um 
Faktor 1,5 
steigen. 
Rodriguez-Morr
ison et al. 
(2021), 
Frontiers in 
Plant Science; 
Westmoreland 
et al. (2023). 
Photoperiode 
& 
Störlicht-Schw
elle 
h (Licht/Dunkel) 
& µmol·m⁻²·s⁻¹ 
Kritische 
Tageslänge 
(SDP): 13 h 45 
min bis >15 h 
30 min 
(sortenspezifisc
h) Störlicht: 
≥1,0 
µmol·m⁻²·s⁻¹ 
hemmt volle 
Florogenese 
(auch 
NIR-LEDs 
verzögern 
Blüte!) 
Photoperiodisc
h: Veg/Mutter: 
18/6 h Blüte: 
12/12 h 
Autoflower 
(Autoflower1): 
18/6 bis 20/4 h 
durchgehend 
Kurztag muss 
bis zur Ernte 
konstant 
gehalten 
werden; bereits 
15 min 
Differenz (13 h 
45 min vs. 14 
h) verzögern 
die Blüte bei 
vielen Sorten 
um 5–13 Tage. 
Das 
Nachtlicht-Integ
ral bestimmt 
die 
Zhang et al. 
(2021), 
Frontiers in 
Plant Science; 
Horticulturae 
(2023), 9: 526; 
Kusuma et al. 
(2021), PLOS 
ONE; Cox, 
Westmoreland 
& Bugbee 
(2022), ASHS; 
Toth et al. 
(2022). 

<!-- Quelle: 00_Master_Curriculum_SimParams.pdf, S. 82 -->

Parameter Einheit Wertebereich 
(Min / Stress / 
Letal) 
Optimum je 
Phase 
(Keimling / Veg 
/ Frühblüte / 
Spätblüte) 
Zentrale 
Wechselwirkun
gen & 
Simulations-Lo
gik 
Primärquelle 
Blüteverzögeru
ng. 
Blauanteil 
(400–500 nm) 
% des PPFD Bereich: 4–30 
% Mehr Blau → 
kürzere 
Internodien, 
kompaktere 
Wuchsform 
Veg: 15–25 % 
Blüte: 8–12 % 
(beste Balance 
aus Ertrag & 
Struktur) 
Zwischen 4 % 
und 20 % Blau 
fiel der 
Blütenertrag 
linear um 12,3 
% (−0,77 % je 
+1 % Blau, p = 
0,04) ohne 
Auswirkung auf 
CBD- oder 
THC-Konzentra
tion (p = 0,32 / 
0,51). Bei 
moderater 
Intensität (450 
PPFD) zeigten 
LED-Spektren 
mit höherem 
Blauanteil 
gegenüber 
HPS höhere 
Cannabinoid-% 
bei geringerem 
Trockengewicht 
(Gesamt-Cann
abinoid-Ertrag 
unverändert). 
Westmoreland, 
Kusuma & 
Bugbee (2021), 
PLOS ONE; 
Magagnini, 
Grassi & 
Kotiranta 
(2018), Medical 
Cannabis and 
Cannabinoids. 
Grünanteil 
(500–600 nm) 
% des PPFD Bereich: 0–40 
% (natürliches 
Sonnenlicht 
~30 %) 
Vollspektrum-L
ED: 25–35 % 
Blätter 
absorbieren 
~80 % grüner 
Photonen (vs. 
>90 % 
Rot/Blau); 
Grünlicht dringt 
tiefer in das 
Blattmesophyll 
und untere 
Kronenschichte
n ein, treibt dort 
bei starkem 
Terashima et 
al. (2009): 
Green Light 
Drives Leaf 
Photosynthesis 
More Efficiently 
than Red Light 
in Strong White 
Light, Plant and 
Cell 
Physiology; 
Green-Light 
Meta-Analysis 

<!-- Quelle: 00_Master_Curriculum_SimParams.pdf, S. 83 -->

Parameter Einheit Wertebereich 
(Min / Stress / 
Letal) 
Optimum je 
Phase 
(Keimling / Veg 
/ Frühblüte / 
Spätblüte) 
Zentrale 
Wechselwirkun
gen & 
Simulations-Lo
gik 
Primärquelle 
Weißlicht 
Photosynthese 
effizienter als 
Rot und erhöht 
iWUE um ~15 
% bei ~15 % 
geringerer gs 
(ohne 
Trockenmasse-
Einbuße). 
(2024, 
PMC11427831)
. 
Far-Red 
(701–750 nm / 
ePAR) 
% des ePPFD Bereich: 0–20 
% Zu hoch 
(>15–20 %): 
Schattenvermei
dungs-Streckun
g (niedriges 
R:FR) 
Veg/Frühblüte: 
2–8 % Blüte: 
5–15 % 
(synergistisch 
mit 400–700 
nm) 
Regt PS I an 
(Emerson-Enha
ncement-Effekt
); erzielt 
zusammen mit 
PAR 
äquivalente 
Bestandes-Qua
nteneffizienz 
(0,057 mol 
CO₂/mol; 
+29–31 % 
Biomasse über 
Blattexpansion 
im 
Salat-Modell). 
Nuance: 
Wageningen- 
und 
ASHS-Studien 
(2023–2025) 
zeigen, dass 
einfallendes FR 
die 
Blatt-Photosynt
hese 
schwächer 
antreibt als 
Rot/PAR und 
der 
Lichtfang-Vortei
l bei sehr hoher 
Zhen & Bugbee 
(2020a), Plant, 
Cell & 
Environment; 
Zhen & Bugbee 
(2020b), 
Frontiers in 
Plant Science; 
Liu et al. 
(2023), JASHS; 
Jin, Kaiser, 
Heuvelink et al. 
(2025), Plant, 
Cell & 
Environment 
(Wageningen 
Univ.). 

<!-- Quelle: 00_Master_Curriculum_SimParams.pdf, S. 84 -->

Parameter Einheit Wertebereich 
(Min / Stress / 
Letal) 
Optimum je 
Phase 
(Keimling / Veg 
/ Frühblüte / 
Spätblüte) 
Zentrale 
Wechselwirkun
gen & 
Simulations-Lo
gik 
Primärquelle 
Pflanzdichte 
abnimmt. 
UV-A (315–400 
nm) & UV-B 
(280–315 nm) 
mol·m⁻²·d⁻¹ 
(UV-PFD_BE) 
Epinastie/Blattr
ollen (287 nm): 
ab 0,004–0,01 
mol·m⁻²·d⁻¹ 
Schadensschw
elle: 0,11 
mol·m⁻²·d⁻¹ 
(−12 % Ertrag, 
Fv/Fm 0,77 → 
0,71, p = 0,001; 
Bestandes-PN 
16,5 → 11,8) 
Standard-Anba
u: 0 (kein 
belegter 
Cannabinoid-V
orteil in 
modernen 
Sorten) 
Drei 
unabhängige 
Studien 
(Guelph & Utah 
State) an 
Typ-I-, Typ-II- 
und 
Typ-III-Sorten 
widerlegen die 
Übertragbarkeit 
älterer 
Niedrig-Cannab
inoid-Versuche 
(Lydon et al. 
1987): Weder 
UV-A noch 
UV-B steigerten 
die 
Cannabinoid-K
onzentration 
signifikant. 
Westmoreland, 
Kusuma & 
Bugbee (2023), 
Frontiers in 
Plant Science; 
Llewellyn et al. 
(2022), 
Frontiers in 
Plant Science; 
Rodriguez-Morr
ison et al. 
(2021b). 
Leuchteneffizi
enz (PPE) & 
Abwärme 
µmol·J⁻¹ & W HPS (1000 W 
DE): ~1,7 
µmol·J⁻¹ 
Einsteiger-LED: 
1,9–2,2 
Standard-LED: 
2,3–2,6 
Premium-LED: 
2,7–3,1 
Aktuelles 
physikalisches 
Limit: 3,4 
(Weiß+Rot) / 
4,1 (Blau+Rot); 
Optikschutz 
−10 % 
≥2,5 µmol·J⁻¹ 
(+27 % Ertrag 
pro 
Strom-Dollar 
gegenüber 
HPS bei 10,4 
% Blau) 
LED-Chip-Wirk
ungsgrade: 
Blau 93 %, Rot 
81 %, Far-Red 
77 %, Weiß 76 
%. Höhere PPE 
reduziert 
benötigte 
Anschlussleistu
ng und damit 
die sensible 
Kühllast 
(Referenz 
Graamans 
2020: 250 
µmol·m⁻²·s⁻¹ 
erzeugen 46,15 
W·m⁻² sensible 
Wärme). 
Kusuma, 
Pattison & 
Bugbee (2020): 
From physics 
to fixtures to 
food: current 
and potential 
LED efficacy, 
Horticulture 
Research; 
Westmoreland 
et al. (2021), 
PLOS ONE; 
Graamans et 
al. (2020), 
Applied Energy. 

<!-- Quelle: 00_Master_Curriculum_SimParams.pdf, S. 85 -->

## 2.3 Wurzelzone und Substrat 
Die Wurzelzonen-Engine verknüpft Substratphysik, Lösungschemie, gelösten Sauerstoff und 
mikrobielle Aktivität. Wie entscheidend die hydraulische Pufferung des Mediums ist, 
demonstrierten Kuklina et al. (2026) unter identischer fixer Bewässerungsfrequenz: Reiner 
Blähton lieferte aufgrund seiner geschlossenen Oberflächenporen und eines 
pflanzenverfügbaren Wassergehalts (AWC) von lediglich 2,74 Vol.-% nur 13,6 g trockene 
Blütenmasse pro Pflanze (2,19 g Gesamt-THC/Pflanze; Nährstoffrückgewinnung 5–10 %), 
während Kokosfaser (53,0 g; 8,68 g THC) und eine 1:1-Kokos-Blähton-Mischung (58,1 g; 9,36 
g THC; Nährstoffrückgewinnung 22–57 %) den 3,9- bis 4,3-fachen Ertrag bei statistisch 
identischer prozentualer THC-Konzentration (15,8–16,7 %, q = 0,66) erzielten. In substratfreien 
Hydroponik-Systemen tritt an die Stelle der Porenstruktur der gelöste Sauerstoff (DO): Mit 
steigender Wassertemperatur sinkt die physikalische Sättigungsgrenze nach Benson-Krause 
(von 10,1 mg/L bei 15 °C auf 7,6 mg/L bei 30 °C), während gleichzeitig die Wurzelrespiration 
ansteigt und bei DO < 2,8 mg/L die Anfälligkeit für Pythium-Wurzelfäule drastisch zunimmt (in 
Hydroponik-Studien an Tomate/Gurke dokumentiert; Cannabis-spezifische DO-Grenzwerte sind 
bislang nicht experimentell ermittelt). 
Physikalische und chemische Substrat-Kennwerte 
Substrat / 
Kulturform 
Gesamtporos
ität (TP, %) 
Luftporosität 
(AFP, Vol.-%) 
Wasserhalte
kapazität / 
Verfügbares 
Wasser 
KAK 
(cmol(+)/kg 
bzw. 
meq/100 g) 
Nativer / 
Ziel-pH 
Simulations-
Spezifika & 
Primärquelle 
Torf / 
Pflanzerde 
80–95 % Gering bei 
stark 
zersetztem 
Torf; über 
20–30 % 
Perlit 
angehoben 
WHC 
600–1.200 % 
(w/w); 
Torf-Perlit 
EAW ~9 % 
100–200 
(hoch) 
Nativ 
3,0–5,0; 
gekalkt 
5,5–6,5 
(Erde Ziel 
6,0–6,8) 
Rohdichte 
50–300 
kg/m³, 
organische 
Substanz 
>90 %; pH 
kann zum 
Zyklusende 
auf ~5,0 
abfallen 
(Malík & 
Tlustoš 2025, 
Agriculture). 
Living Soil / 
Organik 
55–80 % 
(humus- & 
strukturreich) 
≥15–30 % 
(FLL-Richtwe
rt ≥15 % für 
Innenraum-S
ubstrate) 
Hoch; 
konstante 
Grundfeucht
e erforderlich 
Sehr hoch 
(Humus + 
Ton + 
Biochar) 
Ziel 6,2–6,8 
(mikrobielle 
Eigenpufferu
ng) 
C:N ≤20:1 
Netto-Mineral
isation / 
≥30:1 
Immobilisatio
n (Brady & 
Weil 
2008/2016); 
AMF/PGPR-
Aktivität. 

<!-- Quelle: 00_Master_Curriculum_SimParams.pdf, S. 86 -->

Substrat / 
Kulturform 
Gesamtporos
ität (TP, %) 
Luftporosität 
(AFP, Vol.-%) 
Wasserhalte
kapazität / 
Verfügbares 
Wasser 
KAK 
(cmol(+)/kg 
bzw. 
meq/100 g) 
Nativer / 
Ziel-pH 
Simulations-
Spezifika & 
Primärquelle 
Kokosfaser 
(Coir) 
85,6–92 % 5,6–25 % 
(stark 
korngrößena
bhängig, 
0,125–1 mm) 
Wasserporos
ität ~80 %; 
EAW ~14 %; 
Behälterkapa
zität 1,4 L 
32–95 
(mittel–hoch) 
Nativ 
~5,5–6,5; 
Ziel 5,6–6,0 
Nativ reich 
an 
austauschbar
em Na⁺ und 
K⁺ (z. B. K 
1.560 mg/kg 
vs. Ca 58, 
Mg 55 
mg/kg) → 
bindet 
Ca²⁺/Mg²⁺ 
ohne 
Vorpufferung 
(Kuklina et 
al. 2026, 
Agronomy; 
Front. Plant 
Sci. 2017, 8: 
1327; Abad 
et al. 2005, 
HortScience)
. 
Steinwolle 
(Mineralwoll
e) 
89,2–96 % 5,1–20 % (je 
nach 
Sättigung 
und 
Blockhöhe) 
RAW 79 % 
(höchster 
Anteil leicht 
verfügbaren 
Wassers); 
Behälterkapa
zität 2,6 L 
≈ 0 
(chemisch 
inert) 
Nativ 
alkalisch → 
konditioniert; 
Ziel 5,5–5,9 
Matrixpotenzi
al bei 50 % 
VWC = −2,05 
kPa; droht 
bei 
Austrocknun
g hydrophob 
zu werden 
(Malík & 
Tlustoš 2025, 
Agriculture; 
Allred et al. 
2025, 
Journal of 
Cannabis 
Research). 
Perlit 
(Zuschlag) 
>90 % Sehr hoch 
(frei dränend) 
Gering bis 
moderat 
≈ 0 (inert) ~6,5–7,5 
(inert) 
Rohdichte 
<0,12 g·cm⁻³; 
erhöht AFP 
in 
Torf-/Kokos-

<!-- Quelle: 00_Master_Curriculum_SimParams.pdf, S. 87 -->

Substrat / 
Kulturform 
Gesamtporos
ität (TP, %) 
Luftporosität 
(AFP, Vol.-%) 
Wasserhalte
kapazität / 
Verfügbares 
Wasser 
KAK 
(cmol(+)/kg 
bzw. 
meq/100 g) 
Nativer / 
Ziel-pH 
Simulations-
Spezifika & 
Primärquelle 
Mischungen 
(Horticulturae 
2026, 12(4): 
501). 
Blähton 
(LECA) 
~56 % 
(geschlossen
e 
Oberfläche) 
Sehr hoch 
(grobe 
Zwischenkor
nporen) 
Max. VWC 
~11,04 
Vol.-%; AWC 
nur 2,74 
Vol.-% 
≈ 0 (inert) 6,5–7,5 → 
Ziel-Lösung 
5,6–6,0 
Geschlossen
e Außenhaut 
verhindert 
Wassereintrit
t und 
Wurzelhaar-
Penetration 
ins 
Korninnere 
→ verlangt 
hochfrequent
e 
Flut-/Tropfzy
klen 
(Horticulturae 
2026, 12(4): 
501; Kuklina 
et al. 2026). 
Substratfrei 
(DWC / NFT 
/ HPA) 
100 % 
(Lösung/Luft) 
DWC: DO in 
Lösung; 
NFT/HPA: 
direkter 
Luftkontakt 
Direkt 
verfügbar 
(HPA 
Tröpfchen 
30–100 µm, 
Ref. 50 µm) 
0 (kein 
Substratpuffe
r) 
Ziel 5,5–6,0 
(strikte 
tägliche 
Kontrolle) 
Null 
Pufferung; 
HPA erhöht 
das 
Wurzel-Spro
ss-Verhältnis 
im 
Salat-Modell 
um Faktor ~3 
(Horticulturae 
2018, 4(4): 
35; Lakhiar 
et al. 2018; 
Gillespie et 
al. 2021). 
Wurzelzonen-Parameter, Nährstoff-Optima und Mulder-Antagonismen 
Für das Zusammenspiel aus Substrat-Trocknung und Salzkonzentrierung berechnet die Engine 
das Gesamtwasserpotenzial der Wurzelzone aus Matrix- und osmotischem Potenzial 
(\Psi_{\text{gesamt}} = \Psi_m + \Psi_s, wobei Allred et al. 2025 für 4 bzw. 8 mS·cm⁻¹ ein 
osmotisches Potenzial von −0,14 bzw. −0,28 bis −0,29 MPa angeben): 

<!-- Quelle: 00_Master_Curriculum_SimParams.pdf, S. 88 -->

Parameter Einheit Wertebereich 
(Optimum / Stress 
/ Letal) 
Phasen-Optima & 
Evidenz-Kalibrieru
ng 
Wechselwirkungen 
& Primärquelle 
Substrat-/Lösung
s-pH & Alkalinität 
pH & mg/L CaCO₃ Erde: 6,0–7,0 
(Opt. 6,2–6,8) 
Soilless/Hydro: 
5,5–6,2 (Opt. 
5,6–6,0) Stress: 
<5,0 
(Wurzel-/Kationen
hemmung) oder 
>6,5–6,8 in 
Soilless (P-, Fe-, 
Mn-, B-, Zn-, 
Cu-Fällung) 
Alkalinität: 1 meq/L 
= 50,04 mg/L 
CaCO₃ = 61 mg/L 
HCO₃⁻ (>150–200 
mg/L treibt 
Substrat-pH stetig 
hoch) 
Erdlose Medien 
liegen rund eine 
volle pH-Einheit 
tiefer als 
Mineralböden; 
RO-Wasser besitzt 
Alkalinität <10–20 
mg/L CaCO₃ und 
puffert 
pH-Schwankungen 
kaum. 
NH₄⁺-Aufnahme 
säuert die 
Wurzelzone an, 
NO₃⁻-Aufnahme 
hebt den pH an 
(Saloner & 
Bernstein 2022a; 
Peterson 
1980/1982 & 
Lucas & Davis 
1961; Argo, 
Biernbaum & 
Warncke 1997 / 
Argo & Fisher 
2008; Gillespie, 
Papio & Kubota 
2021, 
HortScience). 
EC (Leitfähigkeit) 
& Osmotisches 
Potenzial (Ψs) 
mS·cm⁻¹ (dS·m⁻¹) 
& MPa 
Keimling: 0,4–0,8 
Veg: 1,2–2,0 Blüte: 
1,6–2,5 (bis 3,0) 
Osmotische 
Bremse: 8 
mS·cm⁻¹ (−0,29 
MPa) → −15 % 
Höhe, −20 % 
Blütenertrag 
Starke Hemmung: 
12 mS·cm⁻¹ (3× 
Ertragsverlust) 
NaCl-Toxizität: 
Phytotoxizität bei 9 
mS·cm⁻¹; linearer 
Ertragsverlust ab 
1–40 mM NaCl 
(−0,31 g/mM) 
Zwischen 1,8 und 
3,0 mS·cm⁻¹ kein 
Ertragsunterschied
; oberhalb von 
~2–3 mS·cm⁻¹ kein 
belegter Ertrags- 
oder 
Cannabinoid-Gewi
nn. 
Hohe 
Transpiration bei 
hohem VPD 
konzentriert 
Porenwasser-EC 
auf. Reines NaCl 
schädigt deutlich 
früher als 
balancierte 
Nährsalze (Allred, 
Fatzinger & 
Bugbee 2025, 
Journal of 
Cannabis 
Research; Baas & 
Wijnen 2023 / 
Hershkowitz, 
Westmoreland & 
Bugbee 2025, 
Frontiers in Plant 
Science; Yep, 
Gale & Zheng 
2020a, Frontiers in 
Plant Science). 
VWC (%) & Vol.-% & %-Punkte Steinwolle: >50 % Evidenz-Abgrenz Dryback (Ψm) und 

<!-- Quelle: 00_Master_Curriculum_SimParams.pdf, S. 89 -->

Parameter Einheit Wertebereich 
(Optimum / Stress 
/ Letal) 
Phasen-Optima & 
Evidenz-Kalibrieru
ng 
Wechselwirkungen 
& Primärquelle 
Dryback (%) 
(Crop Steering) 
VWC in 
Kontrollversuchen 
(Hydrophobizitäts-
Risiko bei zu 
starkem 
Austrocknen) 
Erde/Kokos-Organ
ik: Gießtrigger 
~20–30 % VWC 
(Caplan et al. 
2017b, 2019) 
ung: 
Kommerzielle 
Hersteller-Leitfäde
n nennen 
vegetative 
Drybacks von 
5–18 % und 
generative von 
15–40 %; bislang 
hat keine 
peer-reviewte 
Cannabis-Studie 
diese 
Dryback-Korridor
e validiert. 
Kontrollierter 
Trockenstress 
(Blatt-WP −1,5 
MPa in BW 7, 11 d 
ohne Gießen) 
erhöhte bei Caplan 
et al. (2019) 
THCA-/CBDA-Ertr
ag (+43 %/+47 %), 
weitere Versuche 
zeigten jedoch 
sortenabhängige, 
teils 
gegensätzliche 
Befunde. 
hohe 
Porenwasser-EC 
(Ψs) wirken additiv 
auf die 
Wasserverfügbark
eit. Die Simulation 
vergibt für 
moderate 
Drybacks einen 
Wurzelbelüftungs-
Bonus, bewertet 
extremen Stress 
jedoch mit 
sortenabhängigem 
Ertragsrisiko 
(Caplan, Dixon & 
Zheng 2019, 
HortScience; 
Allred et al. 2025; 
Crop-Steering-Evi
denzprüfung). 
Wurzelzonentem
peratur (RZT) & 
DO 
°C & mg·L⁻¹ RZT Optimum: 
18–22 °C (Hydro), 
18–24 °C 
(Substrat) 
Kältestress: <15 
°C (gehemmte 
Aufnahme) 
Hitzestress: 
>24–26 °C 
DO-Ziel: >5–7 
mg/L; relative 
Hypoxie <4 mg/L; 
Wachstumshemm
ung 1–3 mg/L; 
Stabile 18–22 °C 
und hohe 
Belüftung sichern 
8,7–9,5 mg/L 
Sättigung 
(Benson-Krause). 
Evidenz-Hinweis: 
DO-Grenzwerte 
basieren auf 
Hydroponik-Studie
n an Tomate, 
Gurke, Salat und 
Erdbeere; 
Cannabis-spezifisc
Höhere RZT senkt 
O₂-Löslichkeit und 
erhöht 
Wurzelatmung 
simultan; 
O₂-Mangel stört 
Fe³⁺→Fe²⁺-Redukti
on und begünstigt 
Pythium (Chérif et 
al. 1997 / 
Hydroponic-RZT-S
tudie 2019; 
Gislerød & 
Kempton 1983; 

<!-- Quelle: 00_Master_Curriculum_SimParams.pdf, S. 90 -->

Parameter Einheit Wertebereich 
(Optimum / Stress 
/ Letal) 
Phasen-Optima & 
Evidenz-Kalibrieru
ng 
Wechselwirkungen 
& Primärquelle 
Pythium-Schwelle 
<2,8 mg/L 
(Tomate) 
he DO-Schwellen 
fehlen bislang. 
Plant Sci. Today; 
Frontiers in Plant 
Science 
NFT-Review 2026; 
Benson-Krause-Lö
slichkeit). 
Makro- & 
Sekundärnährsto
ffe (Lösung) 
mg·L⁻¹ (ppm) N: Veg 160–200; 
Blüte 160–194 
(organisch ~389 
Veg / ~170 Blüte); 
NH₄⁺ ≤30 % des 
Gesamt-N (50 % 
NH₄⁺ → −46 % 
Ertrag; 100 % 
letal) P: 25–30 
mg/L optimal (30 
mg/L erreicht 80 % 
Max-Ertrag; >30 
mg/L bringt 0 % 
Mehrertrag, 12× 
Leachate-P bei 75 
vs. 25 mg/L, PUE 
fällt 80 % → 31 %) 
K: 60 mg/L optimal 
für Balance aus 
Ertrag & 
Sekundärmetabolit
en (überhöhtes K 
senkt 
Cannabinoide/Terp
ene) Ca / Mg: Ca 
100–180, Mg 
35–70 (typ. 
Gartenbau-Richtve
rhältnis Ca:Mg 
~3:1–4:1) 
Spätblüte: 
Netto-Entzug von 
N, P und K aus der 
Lösung sinkt stark 
bis zur 
Anreicherung im 
Drain (z. B. N von 
130 mg/L Entzug 
auf +109 mg/L 
Drain-Anreicherun
g; K von 192 auf 
+195 mg/L). 
Nährstoff-Antago
nismen (Mulder 
1953; Marschner 
2012; Sonneveld 
& Voogt 2009): • 
Hohes K⁺ 
verdrängt Ca²⁺ und 
Mg²⁺ • Hohes NH₄⁺ 
verdrängt Ca²⁺, 
Mg²⁺ und K⁺ • 
Hohes Ca²⁺ hemmt 
Mg²⁺, K⁺, B, Fe, 
Mn, Zn • Hohes P 
hemmt Zn, Fe, Cu 
• Hohes Na⁺ 
verdrängt K⁺ 
(Saloner & 
Bernstein 2021, 
2022a, 2022b; 
Shiponi & 
Bernstein 2021; 
Westmoreland & 
Bugbee 2022; 
Kpai et al. 2024; 
Bevan et al. 2021; 
Powell & Bauerle 
2026). 
Bodenmikrobiolo
gie (Living Soil 
Index) 
Score 0–100 & 
C:N 
C:N ≤20:1 
Netto-Mineralisatio
n C:N ≥30:1 
N-Immobilisation 
Stabiler 
Acker-/Oberboden: 
8:1–15:1 (Median 
10:1–12:1) 
Aktive AMF 
(Rhizophagus 
spp., Funneliformis 
spp.) + PGPR 
(Pseudomonas, 
Bacillus, 
Mucilaginibacter, 
Azospirillum) + 
Inokulation 
steigerte in 
Versuchen 
Blütenfrisch-/Trock
engewicht (+5,1 
bis +24 %), 
Cannabinoide 
(+7,2 bis +11,7 %) 

<!-- Quelle: 00_Master_Curriculum_SimParams.pdf, S. 91 -->

Parameter Einheit Wertebereich 
(Optimum / Stress 
/ Letal) 
Phasen-Optima & 
Evidenz-Kalibrieru
ng 
Wechselwirkungen 
& Primärquelle 
Trichoderma 
harzianum 
und Terpene (+18 
bis +23 %) sowie 
Trockenstress-Res
ilienz; geschädigt 
durch hohe 
Mineralsalz-EC, 
Austrocknung oder 
Sauerstoffmangel 
(Brady & Weil 
2008/2016; Lyu et 
al. 2019, 2022; 
Kakabouki et al. 
2021a, 2021b; 
Crop & Pasture 
Science 2025; 
Agro Productividad 
Review 2026). 
## 2.4 Pflanzenphysiologie und Genetik 
Die Entwicklungs-Engine synchronisiert phänologische Stadien nach der BBCH-Skala für 
Cannabis sativa L. (Mishchenko, Mokher & Laiko, 2017) mit dem stündlichen Temperatur- und 
Photoperioden-Entwicklungsmodell (BVP, PIP, FDP; Amaducci et al., 2008) sowie der 
genetischen Merkmalsmatrix des gewählten Kultivars. 
Parameter Einheit Wertebereich / 
Schwellen 
Phasen-Verlauf & 
System-Kopplung 
Wechselwirkungen 
& Primärquelle 
Wachstumsphas
en 
(BBCH-Taktung) 
Stadium / Tage Keimung (BBCH 
00–09): 2–7 d 
Sämling/Steckling 
(BBCH 10–14): 
10–14 d 
Vegetation (BBCH 
15–39): 14–42 d 
Stretch/Frühblüte 
(BBCH 51–65): 
14–21 d 
Hauptblüte/Bulking 
(BBCH 65–79): 
21–35 d Reifung 
(BBCH 81–89): 
10–21 d 
Gesamtblütezeit 
sortenspezifisch 
ca. 49–84 Tage. 
Bei homozygoten 
Autoflower1-Sorte
n (Chromosom 1) 
erfolgt die 
Blüteninduktion 
tageslängenunabh
ängig nach 
abgeschlossener 
Jugendphase. 
Temperatur steuert 
die 
Entwicklungsgesc
hwindigkeit bis 
~26–28 °C; hohe 
rH (78–98 %) 
verzögert die 
Blüteentwicklung 
um ca. 3 Wochen 
(Mishchenko, 
Mokher & Laiko 
2017; Amaducci et 
al. 2008; Toth et al. 
2022; 
Corredor-Perilla et 
al. 2025). 
Photosynthese 
(PN), QY & Fv/Fm 
µmol CO₂·m⁻²·s⁻¹, 
mol·mol⁻¹, 
dimensionslos 
Einzelblatt Asat: 
~23,9–24,6 
(ambient CO₂, 30 
Photosynthese-Ka
pazität (Asat, LSP, 
LNCER) fällt durch 
Gekoppelt an 
PPFD, CO₂, 
Blatttemperatur, gs 

<!-- Quelle: 00_Master_Curriculum_SimParams.pdf, S. 92 -->

Parameter Einheit Wertebereich / 
Schwellen 
Phasen-Verlauf & 
System-Kopplung 
Wechselwirkungen 
& Primärquelle 
°C, 1.500 PPFD); 
+38–50 % bei 
700–750 ppm CO₂ 
QY: 0,066–0,068 
(BW 1–5) → 0,058 
(BW 9) Fv/Fm: 
gesund 0,80–0,84; 
Stress <0,75; 
deutlicher 
Schaden ≤0,71 
natürliche 
Blatt-Seneszenz 
zwischen BW 5 
und BW 9 um rund 
die Hälfte ab. 
und N-Status; 
Dunkelatmung 
(Rd) steigt mit 
Temperatur bis 30 
°C deutlich an 
(Chandra et al. 
2008, 2011; 
Rodriguez-Morriso
n et al. 2021; 
Westmoreland et 
al. 2023). 
Transpiration (E) 
& WUE 
mmol·m⁻²·s⁻¹ & g 
TM·L⁻¹ 
Blatt-E: 2,38 (20 
°C, 0 PPFD) bis 
7,60 mmol·m⁻²·s⁻¹ 
(40 °C, 2.000 
PPFD) 
Indoor-WUE 
(Blüte): 3,4–4,5 
g·L⁻¹ 
Indoor-Wasserbed
arf: 7,3–9,0 
L·m⁻²·d⁻¹ 
(0,18–0,22 
gal·ft⁻²·d⁻¹; große 
Pflanze 9,5–10,6 
L/d); 
Outdoor-Großpflan
ze 22,7–28,4 L/d 
Steigt mit LAI, 
PPFD und VPD; 
Kulturfaktor Kc 
verläuft von 0,70 
(Start) über 
0,75–0,77 (Mitte) 
auf 0,66 (Reife). 
Erhöhtes CO₂ 
senkt E um ~29 % 
und hebt WUE um 
+111–191 %; treibt 
gleichzeitig den 
passiven 
Xylem-Transport 
von Calcium in 
wachsende 
Triebspitzen 
(Chandra et al. 
2008, 2011; Powell 
& Bauerle 2026; 
Wilson et al. 2019; 
PMC12398160 
2025). 
Biomasse-Zuwac
hs, Harvest Index 
(HI) & PCE 
g·m⁻², Anteil, 
g·mol⁻¹ 
Trockener 
Blütenertrag: 
500–870 g·m⁻² 
(abhängig von 
PPFD & Substrat) 
HI (trockene Blüte 
/ oberirdische 
Gesamt-TM): 
0,55–0,733 PCE: 
0,22–0,36 g 
trockene Blüte pro 
mol Photonen 
CUE 
(Salat-Referenz): 
~0,61 
HI und apikale 
Blütendichte 
(0,0893–0,115 
g·cm⁻³) steigen 
linear mit PPFD; 
höhere 
Pflanzdichte 
steigert 
Flächenertrag, 
verringert aber die 
Cannabinoid-Einh
eitlichkeit 
zwischen oberer 
und unterer Krone. 
Architektur-Eingriff
e (Entlaubung, 
Auslichten unterer 
Triebe, SCROG) 
homogenisieren 
Lichtverteilung und 
Cannabinoid-Profil
e über die 
gesamte Pflanze 
(Westmoreland et 
al. 2021; 
Rodriguez-Morriso
n et al. 2021; 
Kuklina et al. 
2026; Danziger & 
Bernstein 2021, 
2022). 

<!-- Quelle: 00_Master_Curriculum_SimParams.pdf, S. 93 -->

Parameter Einheit Wertebereich / 
Schwellen 
Phasen-Verlauf & 
System-Kopplung 
Wechselwirkungen 
& Primärquelle 
Blütestreckung 
(Stretch-Faktor) 
Multiplikator (×) Typisch 1,5× bis 
3,0× der 
Vegetationshöhe 
in den ersten 2–3 
Blütewochen 
Modulatoren: • 
Höherer 
Blauanteil, 
0-/negativer DIF 
oder erhöhte EC 
(8 vs. 4 mS·cm⁻¹: 
−15 % Höhe) → 
kompakter Wuchs 
• Niedriges R:FR, 
positiver DIF oder 
Lichtmangel → 
stärkere Streckung 
Kritisch für die 
Höhenplanung im 
Zelt und den 
Mindestabstand 
zur LED 
(Magagnini et al. 
2018; Myster & 
Moe 1995; Allred 
et al. 2025). 
Nährstoff-Lockou
t, Mangel & 
Toxizität 
Blatt-Gehalt (% / 
mg·kg⁻¹) & 
Biomasse-Malus 
Mobile Elemente 
(Start an 
alten/unteren 
Blättern): N, P, K 
(Mangel 0,41 % 
vs. 2,85 % 
Kontrolle → −27 % 
Biomasse), Mg 
(0,12 % vs. 0,61 
%) Immobile 
Elemente (Start 
an jungen/oberen 
Blättern): Ca, S 
(0,11 % vs. 0,41 
%), Fe, Mn, B (−28 
% Biomasse, 
Absterben 
Triebspitze), Cu 
(1,41 vs. 4,65 
mg/kg → −45 % 
Biomasse) 
Toxizität: Bor 
>671,75 mg/kg 
(Blattrand-Nekrose
), NH₄⁺ >30 % N, 
NaCl ab 9 
mS·cm⁻¹ / 40 mM 
Trennung in der 
Diagnose-Engine: 
(1) Echte 
Unterversorgung 
(zu niedrige 
Konzentration), (2) 
pH- oder 
Antagonismus-Loc
kout (Nährstoff 
vorhanden, aber 
nicht aufnehmbar), 
(3) 
Wurzel-Hypoxie/V
PD-Blockade (z. B. 
Ca-Mangel bei 
<0,6 kPa Leaf 
VPD). 
Nachdüngen bei 
bestehendem 
Lockout verschärft 
die Salzlast und 
Kationen-Konkurre
nz (Cockson et al. 
2019, Applied 
Sciences; Saloner 
& Bernstein 
2022a; Baas & 
Wijnen 2023; Yep 
et al. 2020a; 
Marschner 2012). 
Stress-Akkumula
tion & 
Zwitterrisiko 
(Intersexualität) 
Stress-Index 
0–100 & 
Wahrscheinlichkeit 
(%) 
Genetischer 
Basis-Score + 
akkumulierter 
abiotischer Stress 
(Hitze, schwerer 
Wasser-/Salzstres
Evidenz-Kalibrier
ung: Genetische 
Disposition ist 
zentraler Auslöser 
von Zwitterblüten; 
unterbrochene 
Erfolgt 
Bestäubung durch 
Zwitter- oder 
Fremdpollen, 
brechen 
samenfreie 

<!-- Quelle: 00_Master_Curriculum_SimParams.pdf, S. 94 -->

Parameter Einheit Wertebereich / 
Schwellen 
Phasen-Verlauf & 
System-Kopplung 
Wechselwirkungen 
& Primärquelle 
s, hormonelle 
Störung) 
Kurztags-Zyklen 
stören die 
Florogenese und 
können 
Re-Vegetation 
auslösen, während 
für eine 
zwangsläufige 
Zwitter-Induktion 
durch schwaches 
Streulicht keine 
gesicherte 
peer-reviewte 
Bestätigung 
vorliegt. 
Blütenmasse, 
Cannabinoid-Konz
entration und 
ätherische Öle 
(>55 % Verlust) 
massiv ein (Punja 
& Holmes 2020, 
Frontiers in Plant 
Science; Feder et 
al. 2021; Crawford 
et al. 2021). 
Genetische 
Basiswerte 
(Cultivar-Matrix) 
Traits je 
Preisklasse 
Chemotypen: Typ 
I (BT/BT, 
THC-dominant), 
Typ II (BT/BD, 
gemischt), Typ III 
(BD/BD, 
CBD-dominant), 
Typ IV (B0/B0, 
CBG-dominant), 
Typ V 
(cannabinoidfrei) 
Ploidie: 2n vs. 3n 
(−77 bis −87 % 
Samenbildung bei 
Pollenflug; ohne 
Pollen kein 
pauschaler 
Ertrags-/Cannabin
oid-Vorteil) 
Phänotyp-Streuu
ng: Preisklasse 1 
(Einsteiger-Polyhy
brid) hoch → 
Preisklasse 2 
(F1/Klon) gering → 
Preisklasse 3 
(IBL/TC-Elite-Klon) 
minimal (aber 
Risiko somatischer 
Mutationen nach 
Jede Sorte besitzt 
genetisch fixierte 
Basiswerte für 
Chemotyp-Verhält
nis (z. B. 
CBD:THC ~25:1 
stabil über 
Lichtspektren), 
Blütezeit, Stretch, 
Nährstoffbedarf, 
Blütendichte 
(höhere Dichte = 
höheres 
Botrytis-Risiko) 
und 
Resistenz-Loci (z. 
B. PM2 gegen 
Mehltau). 
Genetik bestimmt 
das qualitative 
Verhältnis der 
Cannabinoide und 
das maximale 
Potenzial; Umwelt 
und Ernährung 
steuern Biomasse 
und Ausschöpfung 
(de Meijer et al. 
2003, Genetics; de 
Meijer & 
Hammond 2005, 
2009; 
Westmoreland et 
al. 2021; Suchoff 
et al. 2024; 
Fernandes et al. 
2023; Adamek et 
al. 2022, 2024; 
Mahmoud et al. 
2023; PM2-Studie 
2025). 

<!-- Quelle: 00_Master_Curriculum_SimParams.pdf, S. 95 -->

Parameter Einheit Wertebereich / 
Schwellen 
Phasen-Verlauf & 
System-Kopplung 
Wechselwirkungen 
& Primärquelle 
vielen 
Subkulturen/Jahre
n!) 
## 2.5 Schädlinge, Pathogene und Risiken 
Krankheits- und Schädlingsereignisse entstehen in der Simulation deterministisch aus Klima-, 
Substrat- und Hygiene-Risikomodellen gekoppelt mit temperaturabhängigen 
Entwicklungsraten (Gradtag-Modelle). Besonders eindrücklich ist die thermische 
Beschleunigung bei Arthropoden: Zwischen 14–15 °C und 25–30 °C verkürzt sich die 
Ei-zu-Adult-Entwicklungszeit der Gemeinen Spinnmilbe (Tetranychus urticae) um mehr als 
Faktor 6 (von 28,3 auf bis zu 4,2 Tage im Labor; im Praxismittel 7–10 Tage), während ihr 
spezialisierter Hauptnützling Phytoseiulus persimilis oberhalb von 29–30 °C signifikant an 
Überlebensrate und Prädation verliert — ein realistischer biologischer Kippunkt, der im Spiel 
rechtzeitige Klimaanpassung vor dem Nützlingseinsatz erzwingt. 
Pathogen / 
Schädling 
Klimatische 
Risiko-Auslöser & 
Optimum 
Biologische 
Entwicklungs- & 
Schadparameter 
Evidenzbasierte 
Gegenmaßnahme
n 
Primärquelle 
Botrytis cinerea 
(Grauschimmel / 
Bud Rot) 
Optimum: 15–20 
°C und >85–94 % 
rH (maximale 
Konidienbildung 
bei 20 °C & 94 % 
rH, r = 0,87, p < 
0,001); freies 
Kondenswasser 
(T_Blatt ≤ Td); 
stehende Luft; 
große, dichte 
Blütenstände. 
Nekrotropher Pilz; 
zerstört Blüten von 
innen nach außen, 
verformt 
Drüsentrichome 
und verändert das 
Sekundärmetabolit
-Profil drastisch; 
auch 
Umfallkrankheit 
(Damping-off) an 
Stecklingen bei 
hoher rH. 
rH in Spätblüte 
<50–55 %; 
verstärkte Umluft 
(−66 bis −92 % 
Befall); 
Trichoderma 
harzianum (−47 
bis −91 %), 
Bacillus 
amyloliquefaciens, 
Reynoutria 
sachalinensis-Extr
akt; sofortiges 
Herausschneiden 
und Vernichten 
befallener Blüten. 
Punja & Ni (2021), 
Canadian Journal 
of Plant Pathology; 
Mahmoud et al. 
(2023), Botany; 
Buirs & Punja 
(2025), Canadian 
Journal of Plant 
Pathology; Botrytis 
Trichome & 
Sporulation Study. 
Echter Mehltau 
(Golovinomyces 
ambrosiae) 
Moderate bis hohe 
rH (50–80 %), 
~20–25 °C; kein 
freies Wasser zur 
Sporenkeimung 
nötig; schnelle 
luftbürtige 
Ausbreitung und 
Einschleppung 
über infizierte 
Stecklinge. 
Ektoparasitischer 
Pilz (weißer Belag 
auf Blättern und 
Blüten); reduziert 
Photosynthese 
und Biomasse; 
macht befallene 
Blüten 
unbrauchbar. 
Genetische 
Resistenz 
(PM2-Locus); 
Silizium-Fertigatio
n (direkt bei 
Cannabis belegt); 
tägliche 
UV-C-Bestrahlung 
(3–6 mJ·cm⁻² für 
3–5 s); präventiv 
Mineralöl (10 
mL/L) oder 
Scott & Punja 
(2020) / Punja 
(2021), Pest 
Management 
Science; Buirs & 
Punja (2024), 
Plants; 
PM2-Resistenzstu
die (2025), 
Frontiers in Plant 
Science. 

<!-- Quelle: 00_Master_Curriculum_SimParams.pdf, S. 96 -->

Pathogen / 
Schädling 
Klimatische 
Risiko-Auslöser & 
Optimum 
Biologische 
Entwicklungs- & 
Schadparameter 
Evidenzbasierte 
Gegenmaßnahme
n 
Primärquelle 
Reynoutria 
sachalinensis-Extr
akt (2,5 mL/L) bis 
Frühblüte; kurativ 
Kaliumbicarbonat 
(3 g/L) oder 
Bacillus subtilis 
(keine Blattsprays 
in Spätblüte). 
Wurzelfäule 
(Pythium spp. & 
Fusarium 
oxysporum) 
DO <2,8 mg/L 
(Pythium-Schwelle
), RZT >24–26 °C, 
Staunässe/geringe 
AFP, 
Wurzelverletzunge
n; Fusarium auch 
über Saatgut, 
Stecklinge oder 
Gräser im 
Freiland. 
Braune, 
schleimige 
Wurzeln 
(Pythium), 
Gefäßverbräunung
, Kronennekrose, 
Chlorose, rasches 
Welken; explosive 
Zoosporen-Ausbre
itung in 
rezirkulierenden 
Tanks. 
RZT 18–22 °C, DO 
>5–7 mg/L; keine 
Überwässerung; 
sterile 
Ausgangssubstrat
e; präventive 
Wurzel-Inokulation 
mit Trichoderma 
asperellum / T. 
gamsii, 
Gliocladium 
catenulatum oder 
Bacillus 
amyloliquefaciens; 
Saatgut-Kupferbeh
andlung (0,05 mg 
Cu/Samen). 
Chérif et al. 
(1997); Punja & 
Rodriguez (2018), 
Canadian Journal 
of Plant Pathology; 
Buirs & Punja 
(2024), Plants; 
Punja (2026). 
Gemeine 
Spinnmilbe 
(Tetranychus 
urticae) 
Hohe Temperatur 
(27–30 °C) & 
trockene Luft 
(35–59 % rH) → 
explosive 
Kolonien; hohe rH 
halbiert 
Fruchtbarkeit und 
verkürzt 
Lebensdauer. 
Basisschwelle 
13,8 °C, 136,4 
Gradtage; Ei → 
Adult 28,3 d (14 
°C) bis 4,22 d 
(28,5 °C; typ. 7–10 
d bei 25–30 °C); 
70–130 
Eier/Weibchen; 
Zellanstiche, 
Chlorophyllabbau, 
Blattbronzing, 
Gespinste. 
Temperatur <28 °C 
und moderat 
höhere rH in der 
Vegetation; 
Hauptnützling 
Phytoseiulus 
persimilis (Opt. 
26 °C, 70–85 % 
rH, >70 % 
Reduktion in 10 d 
bei 1:10; >29–30 
°C stark gehemmt) 
in Kombination mit 
Amblyseius 
swirskii / A. 
andersoni 
(hitzetolerant bis 
30–35 °C). 
Naher et al. (2009) 
& Sabelis (1981); 
Cranshaw et al. 
(2019), Journal of 
Integrated Pest 
Management; 
Biopesticides Int. 
(2013); Acarologia; 
Taylor & Francis 
Review (2026); 
Acadlore (2024); 
Life-Table-Studie. 

<!-- Quelle: 00_Master_Curriculum_SimParams.pdf, S. 97 -->

Pathogen / 
Schädling 
Klimatische 
Risiko-Auslöser & 
Optimum 
Biologische 
Entwicklungs- & 
Schadparameter 
Evidenzbasierte 
Gegenmaßnahme
n 
Primärquelle 
Trauermücken 
(Bradysia spp.) 
Dauerfeuchte, 
organisch reiche 
Substratoberfläche 
(Torf anfälliger als 
Kokos), 
Algenbewuchs, 
unzureichende 
Oberflächen-Abtro
cknung. 
Entwicklungsstopp 
≤10 °C; Ei → Adult 
30 d (15 °C), 
21–28 d (~20 °C), 
13–14 d (25–30 
°C); 250–300 
Eier/Weibchen; 
Larven in den 
oberen 5–7 cm 
fressen 
Feinwurzeln und 
öffnen 
Eintrittspforten für 
Pythium/Fusarium. 
Obere 
Substratschicht 
abtrocknen lassen; 
Gelbtafeln 
(Monitoring/Adult-
Fang); biologisch 
Steinernema 
feltiae 
(Nematoden), 
Stratiolaelaps 
scimitus 
(Bodenraubmilbe), 
Dalotia coriaria 
(Kurzflügler) und 
Bacillus 
thuringiensis 
subsp. 
israelensis (Bti) 
als 
Gießbehandlung. 
Cloyd (2015), 
Journal of 
Economic 
Entomology; 
Chandler et al. 
(2010) (AHDB 
Review); Cornell 
Greenhouse 
Extension; Cloyd 
Extension; 
Colorado State 
Univ. Extension. 
Kalifornischer 
Blütenthrips 
(Frankliniella 
occidentalis) 
Warmes Klima 
(Opt. 25–30 °C); 
keine 
Kurztag-Diapaus
e (durchgehend 
aktiv im 
12/12-Blütezelt). 
Basisschwelle 
8–10 °C; Ei → 
Adult 9–13 d bei 
25–30 °C (12 d bei 
28 °C; 12,2–13,4 d 
bei 25 °C; deutlich 
langsamer bei 
15–20 °C); 
Weibchen-Lebens
dauer Median 26 
d; silbrige 
Saugflecken mit 
schwarzen 
Kotpunkten; 
Virusvektor. 
Blautafeln 
(Monitoring); 
Raubmilben 
(Amblyseius 
cucumeris / A. 
swirskii) gegen 
Larven; 
Boden-Raubmilbe
n/Nematoden 
gegen Puppen; 
Raubwanzen 
(Orius laevigatus / 
O. insidiosus — 
Hinweis: O. 
insidiosus verfällt 
bei <12 h Licht in 
reproduktive 
Diapause). 
Reitz (2008, 
2009), 
USDA-ARS; 
Wageningen Univ. 
WFT-Studie; 
Photoperiod-Diapa
use-Studie; Orius 
Biocontrol Review; 
AEM O. laevigatus 
Model. 
Hopfenlatentes 
Viroid (HLVd) 
Mechanische 
Übertragung über 
kontaminierte 
Schnittwerkzeuge, 
Hände und 
infizierte 
Systemisches 
Viroid („Cannabis 
Stunt Disease“): 
starker 
Kümmerwuchs, 
verminderte 
Ausschließlich 
Prävention: 
Quarantäne, 
PCR-geprüfte 
Stecklinge, strikte 
Klingen-Desinfekti
Buirs & Punja 
(2024), Plants. 

<!-- Quelle: 00_Master_Curriculum_SimParams.pdf, S. 98 -->

Pathogen / 
Schädling 
Klimatische 
Risiko-Auslöser & 
Optimum 
Biologische 
Entwicklungs- & 
Schadparameter 
Evidenzbasierte 
Gegenmaßnahme
n 
Primärquelle 
Mutterpflanzen/Ste
cklinge 
(klimaunabhängig)
. 
Blüten- und 
Sekundärmetabolit
-Bildung. 
on zwischen 
Einzelpflanzen, 
sofortige 
Vernichtung 
befallener 
Pflanzen. 
## 2.6 Post-Harvest: Trocknung, Curing und Lagerung 
Das Nachernte-Modul verknüpft vier gekoppelte physikalisch-chemische Prozesse: (1) den 
gravimetrischen Wasserverlust über eine konstante Oberflächenverdampfungs-Phase und eine 
diffusionslimitierte fallende Trocknungsphase, (2) die daraus resultierende Wasseraktivität (aw = 
ERH / 100) als mikrobiologischen Kontrollpunkt, (3) den enzymatisch-mikrobiellen Chlorophyll- 
und Zuckerabbau sowie die temperaturabhängige Terpen-Verflüchtigung und (4) die 
Lagerungs-Degradation von Δ⁹-THC zu Cannabinol (CBN) gemäß einer Reaktionskinetik 1. 
Ordnung mit Arrhenius-Temperaturabhängigkeit: 
C_{\text{THC}}(t) = C_0 \cdot e^{-k(T,\,I_{\text{Licht}})\,t}, \qquad k(T) = A \cdot 
\exp\!\left(-\frac{E_a}{R \cdot T}\right) 
Dabei steigert Wärme die Reaktionsgeschwindigkeit k, während Lichtexposition sowohl die 
Abbaugeschwindigkeit als auch die Stöchiometrie der Umwandlung von THC zu CBN 
verändert. Für die KCanG-Compliance (§ 3 Abs. 2) rechnet die Engine die feuchte Erntemasse 
über den experimentell gemessenen Trocknungsverlust von 75 ± 2,6 % (Anfangsfeuchte 75–80 
% → Endfeuchte 10 ± 1 %) in das gesetzlich maßgebliche Trockengewicht um: Bereits ab 
~200–250 g feucht getrimmter Blüten wird die 50-Gramm-Grenze erreicht. 
Parameter Einheit Wertebereich / 
Schwellen 
Optimum 
(Trocknung / 
Curing / Lagerung) 
Wechselwirkungen 
& Primärquelle 
Feuchtigkeitsverl
ust & 
Restfeuchte 
% (w/w) Frischblüte: 75–80 
% Wasser 
Masseverlust: 75 ± 
2,6 % Endfeuchte: 
9–13 % (typ. 10 ± 
1 %; 
pharmazeutische 
Verpackungsgrenz
e 5–10 %) 
18–21 °C, 50–55 
% rH über 5–10 
Tage im Dunkeln 
bis 10–12 % 
Restfeuchte 
Zu schnelle oder 
zu heiße 
Trocknung erzeugt 
ungleichmäßige 
Feuchteverteilung 
(trockene 
Oberfläche, 
feuchter Kern) und 
erhöht Schimmel- 
sowie 
Qualitätsrisiken 
(Brikenstein et al. 
2024, Medical 
Cannabis and 
Cannabinoids; Das 
et al. 2022, 
Bioengineering; 
Punja 2021, Pest 

<!-- Quelle: 00_Master_Curriculum_SimParams.pdf, S. 99 -->

Parameter Einheit Wertebereich / 
Schwellen 
Optimum 
(Trocknung / 
Curing / Lagerung) 
Wechselwirkungen 
& Primärquelle 
Management 
Science; Lazarjani 
et al. 2021). 
Wasseraktivität 
(aw) 
dimensionslos 
(0,00–1,00) 
Monolayer: 0,18 
aw (8,29 g 
H₂O/100 g) 
Kritische Stabilität: 
0,38 aw Zu 
trocken: <0,55 aw 
(Versprödung) 
Nachtrocknung 
nötig: >0,68 aw 
Schimmelwachstu
m: ≥0,70 aw 
0,55–0,65 aw (Ziel 
0,60 ± 0,05 aw; 
entspricht 55–65 
% ERH im 
geschlossenen 
Gefäß) 
Zentraler kritischer 
Kontrollpunkt für 
mikrobiologische 
Sicherheit 
(Aspergillus, 
Penicillium; 
TYM-Grenze typ. 
10.000 CFU/g). 
Zwei-Wege-Feucht
epuffer (58 % / 62 
%) sind erst 
unterhalb von 0,68 
aw geeignet 
(ASTM D8197-22 / 
D8196-18; Roggen 
2019 / Upton et al. 
2014; Gwinn et al. 
2023, Frontiers in 
Microbiology; OSU 
Sorption Study). 
Chlorophyll- & 
Zuckerabbau 
(Curing) 
Relativer Index 
(0–100 %) 
Aktiv bei ~18 °C & 
0,58–0,65 aw; 
gehemmt bei zu 
schneller 
Übertrocknung 
(<0,50 aw) oder 
Hitzeeinwirkung 
18 °C, ~60 % rH 
über mind. 2 
Wochen im 
luftdichten, 
abgedunkelten 
Glas mit 
periodischem 
Luftaustausch 
Enzymatischer 
und mikrobieller 
Abbau von 
Chlorophyll, Stärke 
und Zuckern 
verringert die 
Grünfärbung und 
stabilisiert die 
Produktmatrix 
(Das et al. 2022, 
Bioengineering; 
Jin et al. 2019 / 
Postharvest Drying 
& Curing Study, 
PMC11821007). 
Terpen-Verflüchti
gung 
% Retention Stark temperatur- 
und 
dampfdruckabhän
gig: Retention 82,1 
% (Raumtemp.) → 
29,9 % (90 °C); 
Trocknen ≤20–21 
°C; 
Trockentrimmen 
(DT) erhält >80 % 
der 
Mono-/Sesquiterpe
Monoterpene 
(β-Myrcen, 
Limonen, α-Pinen) 
verflüchtigen sich 
deutlich schneller 
als Sesquiterpene 

<!-- Quelle: 00_Master_Curriculum_SimParams.pdf, S. 100 -->

Parameter Einheit Wertebereich / 
Schwellen 
Optimum 
(Trocknung / 
Curing / Lagerung) 
Wechselwirkungen 
& Primärquelle 
signifikante 
Verluste bereits 
>40 °C; bis 50 % 
Verlust in 1 Monat 
ungünstiger 
Lagerung; 
zerkleinert > ganz 
ne besser als 
Nasstrimmen; 
Lagerung dunkel, 
kühl, intakt, 
luftdicht 
(β-Caryophyllen). 
Gefriertrocknung 
schont saure 
Cannabinoide, 
kann jedoch 
flüchtige 
Aromastoffe 
reduzieren (Chen, 
Wongso, Putnam 
& Pan 2021, 
Industrial Crops 
and Products; Das 
et al. 2022; Bueno 
et al. 2020, 
Journal of 
Cannabis 
Research; 
Brikenstein et al. 
2024; Volatilome 
Study). 
THC-zu-CBN-Oxi
dation & 
Decarboxylierung 
% Abbau & Rate k 
(d⁻¹) 
Raumtemp. 
(20–22 °C): ca. 
3–5 %/Monat (~11 
% dunkel / ~13 % 
Licht in ersten 100 
d); Licht + 20 °C: 
−63 % nach 98 
Wochen, fast −100 
% nach 4 Jahren; 
25 °C 
ungünstigste 
Lagertemperatur 
Dunkelheit 
(Violett-/Braunglas
), sauerstoffarm/N₂ 
(MAP), gekühlt (4 
°C) oder 
tiefgekühlt (−20 
°C, nahezu 
vollständiger 
Abbaustopp) 
Licht ist der 
stärkste 
Degradationsfaktor 
(verändert 
Geschwindigkeit 
UND 
Stöchiometrie der 
THC→CBN-Umwa
ndlung). Wärme 
(>40–70 °C) 
beschleunigt 
thermische 
Decarboxylierung 
von THCA/CBDA 
(Zamengo et al. 
2019; Trofin et al. 
2012; 
Kinetik-Studie 
PMC9418372; 
Fairbairn et al. 
1976). 
## 2.7 Technik, Sensorik und Ökonomie 
Für eine realitätsnahe Ressourcen- und Kostenbilanz berechnet die Simulations-Engine den 

<!-- Quelle: 00_Master_Curriculum_SimParams.pdf, S. 101 -->

gesamten Stromverbrauch getrennt nach Beleuchtung, HVAC/Entfeuchtung und Zusatzgeräten 
über Vegetations- (18 h) und Blütephase (12 h) analog zum niederländischen 
Gewächshaus-Energie-Basismodell: 
E_Zyklus (kWh) = Σ (d = 1 bis D_Veg) [(P_Licht · 18 + P_HVAC · 24 + P_Aux · t_Aux) / 1000] + 
Σ (d = 1 bis D_Blüte) [(P_Licht · 12 + P_HVAC · 24 + P_Aux · t_Aux) / 1000] 
Lebenszyklus- und Energiestudien zeigen, dass im Indoor-Anbau nicht allein die Beleuchtung, 
sondern die Kombination aus Lüftung, Kühlung und Entfeuchtung einen gewaltigen Anteil 
der Gesamtenergie beansprucht: Im Modell von Mills (2012) entfielen 33 % der Emissionen auf 
Beleuchtung, 27 % auf Lüftung/Entfeuchtung und 19 % auf Klimakühlung; Summers, Sproul und 
Quinn (2021) berechneten standortabhängige US-Indoor-Emissionen von 2.283 bis 5.184 kg 
CO₂e pro kg trockener Blüte. Als wichtige Evidenzgrenze hält die Simulation fest, dass bisher 
keine peer-reviewte Feldstudie den gemessenen Gesamt-HVAC- und 
Entfeuchtungs-Stromverbrauch moderner reiner LED-Cannabisräume vor und nach einer 
Umstellung vollständig getrennt publiziert hat. Die Engine modelliert daher sensible Kühlung 
und latente Entfeuchtung physikalisch direkt aus Lampen-Anschlussleistung und 
Transpirationsrate (Graamans et al., 2017, 2020). 
Parameter Einheit Wertebereich / 
Benchmarks 
Einfluss der 
Equipment-Preiskl
asse (Einsteiger / 
Standard / 
Premium) 
Wechselwirkungen 
& Primärquelle 
Stromverbrauch 
& Ertragseffizienz 
kWh, kWh·kg⁻¹ & 
g·kWh⁻¹ 
US-Indoor-GHG: 
2.283–5.184 kg 
CO₂e·kg⁻¹ 
(Summers et al. 
2021) 
Literatur-Synthese 
veröffentlichter 
Indoor-Modelle: 
Median ~6.470 
kWh·kg⁻¹ (Outdoor 
ca. 50× geringerer 
CO₂-Fußabdruck) 
Gemeldete 
Ertragseffizienz: 
~0,79 g·kWh⁻¹ 
Indoor vs. 1,07 
g·kWh⁻¹ 
Gewächshaus 
(Mills 2021/NFD) 
Einsteiger-LED 
(niedrige PPE 
~1,9–2,1 µmol·J⁻¹, 
ungeregelte 
AC-Abluft): hoher 
Strombedarf je 
Gramm 
Standard-LED 
(~2,4–2,6 µmol·J⁻¹, 
regelbare 
EC-Abluft): +27 % 
mehr Blüte pro 
Licht-Stromkosten 
bei 2,5 vs. 1,7 
µmol·J⁻¹ 
Premium-LED 
(~2,7–3,1 µmol·J⁻¹, 
PID-HVAC): 
niedrigster 
Energieeinsatz je 
Gramm 
Höhere PPFD 
steigert 
Flächenertrag, 
verschlechtert 
aber ab hohem 
Niveau die 
Energieeffizienz je 
kWh (Mills 2012, 
Energy Policy; 
Summers, Sproul 
& Quinn 2021, 
Nature 
Sustainability; 
Westmoreland et 
al. 2021, PLOS 
ONE; Graamans 
et al. 2017). 
Wasserverbrauch 
& Abwasser 
(Drain / RO) 
L·d⁻¹ & L·Zyklus⁻¹ Indoor Vollblüte: 
7,3–9,0 L·m⁻²·d⁻¹ 
(WUE 3,4–4,5 
g·L⁻¹) 
Drain-to-Waste: 
Manuelles 
Drain-to-Waste: 
höchster Wasser- 
und 
Nährstoffverbrauc
Direkt gekoppelt 
an VPD, LAI, 
PPFD und 
Bewässerungsstra
tegie (Wilson et al. 

<!-- Quelle: 00_Master_Curriculum_SimParams.pdf, S. 102 -->

Parameter Einheit Wertebereich / 
Benchmarks 
Einfluss der 
Equipment-Preiskl
asse (Einsteiger / 
Standard / 
Premium) 
Wechselwirkungen 
& Primärquelle 
zzgl. ~15–20 % 
Auswaschungsfrak
tion Geschlossene 
Rezirkulation: 
minimaler 
Wasserverlust 
h Rezirkulation / 
Mass-Balance: 
minimale 
Auswaschung 
RO-Anlage 
erzeugt 
Konzentrat-Abwas
ser (nur bei hoher 
Salinität/Na⁺/Cl⁻ 
wirtschaftlich; 
reine Alkalinität 
effizienter über 
Ansäuerung 
korrigierbar) 
2019, zit. in 
PMC8349047; 
Powell & Bauerle 
2026; Argo & 
Fisher 2008; 
Caplan et al. 
2017b). 
Sensor-Drift & 
Messfehler 
ΔpH, %, °C, 
mg·L⁻¹ 
pH-Glaselektrode 
(Nernst ~60 
mV/pH): zulässige 
Verifikations-Abwei
chung ≤0,05 pH 
(0,003 V); Drift bei 
fehlender 
Kalibrierung oder 
trockener 
Lagerung 
EC-Sonde: 
temperaturabhängi
ge Drift ohne ATC 
(0–50 °C) 
rH-/T-ICs: ±1 % 
rH, ±0,1 °C 
PAR-Sensoren: 
Voll-Spektrum-Spe
ktralfehler typ. <4 
%, Kosinusfehler 
<2 % bis 60° (<5 
% bis 80°); 
Feuchte-Eintritt 
verursacht bis −50 
% Fehlmessung 
(Hersteller-Verglei
chsstudie) ISE 
(NO₃⁻/K⁺): realer 
Einsteiger: höhere 
Grundtoleranz, 
schnelle Drift → 
häufige 
Kalibrierung nötig 
Standard: ATC, 
2-Punkt-Kalibrieru
ng, moderate Drift 
Premium: 
3-Punkt-Verifikatio
n, minimale Drift, 
austauschbare 
Präzisionssonden 
Unkalibrierte 
Sonden erzeugen 
im Spiel „blinde“ 
Fehldosierungen 
(angezeigter 
Messwert weicht 
schleichend vom 
wahren 
Simulationswert 
ab), bis neu 
kalibriert wird 
(pH-Review 2025; 
MDPI SHT-ICs; 
NFT-Automationss
tudie 2024; Ross & 
Sulev 2000 / 
Quantum-Sensor-
Vergleich; 
HortScience ISE 
2024). 

<!-- Quelle: 00_Master_Curriculum_SimParams.pdf, S. 103 -->

Parameter Einheit Wertebereich / 
Benchmarks 
Einfluss der 
Equipment-Preiskl
asse (Einsteiger / 
Standard / 
Premium) 
Wechselwirkungen 
& Primärquelle 
Fehler ±13–32 
mg·L⁻¹ 
Aktivkohlefilter-S
ättigung (AKF / 
GAC) 
% Kapazität & 
Durchbruchszeit 
(d) 
Cannabis-BVOC-E
mission: 0 bis 
518,25 
mg·d⁻¹·Pflanze⁻¹ 
(v. a. β-Myrcen 
18,3–59,4 %, 
Eucalyptol 
16,8–37,6 %, 
d-Limonen 
3,0–17,2 %) 
Kritische 
Feuchtegrenze: 
merklicher 
Leistungsabfall ab 
>50 % rH (GAC), 
rapider 
Kapazitätseinbruc
h ab ~65 % rH 
durch 
Kapillarkondensati
on von 
Wasserdampf in 
Mikroporen 
Einsteiger: 
geringere Betttiefe 
und Kontaktzeit, 
rasche Sättigung 
bei >60 % rH 
Standard: tiefere 
Kohleschüttung, 
Vorfiltervlies 
Premium: 
hochreine 
Aktivkohle mit 
optimalem 
L/D-Verhältnis und 
maximaler 
Standzeit 
Modelliert über die 
Wheeler-Jonas-G
leichung inkl. 
Wasserdampf-Koa
dsorption: Hohe rH 
(>50–65 %), 
verstopfte Vorfilter 
oder zu kurze 
Kontaktzeit 
verkürzen die 
Standzeit drastisch 
und lösen 
Geruchswarnunge
n aus (Cal et al. 
1996; Nelson et al. 
1976 / Werner et 
al. 1985 / 
GAC-Studie; 
Lodewyckx & 
Vansant 1999, 
2000; Chiang et al. 
2001; Wang et al. 
2019, zit. in 
PMC8349047). 
Evidenz-Filter gegen verbreitete Anbau-Mythen in der 
Simulations-Engine 
Um die wissenschaftliche Integrität von GrowCrafter Academy in allen 27 Kursen, acht 
Spezial-Seminaren und im Simulationscode konsistent durchzusetzen, bildet die Engine fünf 
weit verbreitete Anbau-Mythen ausdrücklich ohne unbelegten Qualitäts- oder Ertragsbonus ab: 
1. Kein „Flushing“-Qualitätsbonus vor der Ernte: Zwei- bis dreiwöchiges Spülen mit 
reinem Wasser liefert keine konsistente Verbesserung von Cannabinoid- oder 
Terpen-Profilen und kann bei zu frühem Nährstoffentzug die trockene Blütenmasse 
verringern (Stemeroff 2017, University of Guelph; Saloner et al. 2024; Alden & Faust 
2025b, HortScience). Lediglich die bedarfsgerechte Absenkung der Düngergaben gemäß 
der sinkenden Aufnahme in der Spätblüte spart Betriebsmittel ohne Ertragsverlust. 
2. Kein 48-Stunden-Dunkelheits-Harzschub: Für mehrtägige Dunkelphasen unmittelbar 
vor der Ernte existiert keine peer-reviewte Evidenz für höhere Cannabinoid- oder 
Terpengehalte. Pflanzenphysiologisch stoppt Dunkelheit die Photosynthese, während die 

<!-- Quelle: 00_Master_Curriculum_SimParams.pdf, S. 104 -->

Dunkelatmung (Rd) weiter Assimilate verbraucht (Chandra et al. 2008; Zhen & Bugbee 
2020b) und sinkende Raumtemperaturen ohne Lampenwärme das Kondensations- und 
Botrytis-Risiko erhöhen (Mahmoud et al. 2023). 
3. Keine pauschale Cannabinoid-Steigerung durch UV-Zusatzlampen: Kontrollierte 
Experimente an modernen Typ-I-, Typ-II- und Typ-III-Kultivaren zeigen keinen statistisch 
signifikanten Anstieg der Cannabinoid-Konzentration durch UV-A oder UV-B, wohl aber 
Ertrags- (−12 %) und Fv/Fm-Schäden bei hohen UV-Dosen (Rodriguez-Morrison et al. 
2021b; Llewellyn et al. 2022; Westmoreland, Kusuma & Bugbee 2023, Frontiers in Plant 
Science). 4. Kein Ertrags- oder Qualitätsgewinn durch Phosphor-Überdüngung (>30 
mg/L P): Phosphorkonzentrationen oberhalb von 25–30 mg/L steigern weder 
Blütenbiomasse noch Cannabinoid-Konzentration, drücken jedoch die 
Phosphor-Nutzungseffizienz von 80 % auf 31 % und verzwölffachen den 
umweltbelastenden Phosphoraustrag im Drain (Shiponi & Bernstein 2021; Westmoreland 
& Bugbee 2022; Hershkowitz, Westmoreland & Bugbee 2025, Frontiers in Plant Science). 
4. Chemotyp und agronomische Kennwerte statt „Indica/Sativa“-Schubladen: Die 
Genetik-Datenbank klassifiziert Sorten primär anhand ihrer genetisch vererbten 
Chemotypen (I–V), ihres Terpen-Profils und objektiver Wuchs- und Resistenzmerkmale 
(Blütezeit, Stretch, Blütendichte, PM2-Resistenz), da populäre 
„Indica/Sativa“-Bezeichnungen die genetische Verwandtschaft laut genomischer 
Forschung nicht zuverlässig widerspiegeln (de Meijer et al. 2003, Genetics; Watts et al. 
2021, Nature Plants).
