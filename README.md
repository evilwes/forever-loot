# Forever Loot 🗡️

Een verslavend 8-bit minispel voor de Mac, geïnspireerd op de sfeer van
WoW Forever: overleef golven van slijmen, skeletten en orks, verzamel
XP, goud en loot — en hoop op dat ene oranje item.

Gebouwd met Swift + SpriteKit, alle graphics zijn pixelblokjes uit code
(geen externe assets).

## Klassen

Kies op het startscherm met 1 / 2 / 3 (je keuze wordt onthouden,
je record wordt per klasse bewaard):

| Klasse | HP | Schade | Schoten/s | Snelheid | Aanval |
|---|---|---|---|---|---|
| ⚔️ Ridder | 100 | 14 | 2,0 | 210 | Vuurballen, stevig en gebalanceerd |
| 🔮 Tovenaar | 70 | 19 | 0,95 | 195 | Kettingbliksem springt over naar tot 3 vijanden |
| 🏹 Jager | 80 | 7,5 | 2,55 | 230 | Pijlen boren door tot 3 vijanden heen, snelste benen |

Loot en upgrades werken voor elke klasse hetzelfde en stapelen op je
start-stats.

## Besturing

| Toets | Actie |
|---|---|
| 1 / 2 / 3 | Klasse kiezen op het startscherm |
| WASD of pijltjes | Bewegen |
| Spatie of Enter | Starten |
| 1 / 2 / 3 | Upgrade kiezen bij level-up |
| P of Esc | Pauze |
| R | Opnieuw beginnen (zelfde klasse) |
| Esc (game-over) | Terug naar klasseselectie |

Je aanval vuurt vanzelf naar de dichtstbijzijnde vijand. Jij hoeft
alleen te bewegen, loot op te pakken en upgrades te kiezen.
Kills vlak achter elkaar bouwen een combo op (elke 25 = +25 goud) en
je record per klasse (beste tijd/kills/level) wordt bewaard.

## Loot

Vijanden droppen soms een schatkist met een item. De kleur van de
zeldzaamheid bepaalt hoe sterk de bonus is:

| Kleur | Kans | Sterkte |
|---|---|---|
| Grijs | 40% | ×1 |
| Wit | 30% | ×1,8 |
| Groen | 18% | ×3 |
| Blauw | 8% | ×5 |
| Paars | 3% | ×8 |
| Oranje | 1% | ×14 |

Elke minuut verschijnt er een elite-baas die altijd loot dropt, met
extra kans op zeldzame items. Bonussen (+schade, +vuursnelheid,
+loopsnelheid, +max HP, +magneet) werken direct en stapelen.

## Downloaden en installeren

1. Download `ForeverLoot-1.0.0-macos-arm64.zip` bij de
   [releases](https://github.com/evilwes/forever-loot/releases)
   (Apple Silicon, macOS 11 of nieuwer).
2. Pak de zip uit en sleep **ForeverLoot.app** naar Programma's.
3. Eerste keer openen: macOS blokkeert apps die niet door Apple zijn
   ondertekend. Ga naar **Systeeminstellingen → Privacy en beveiliging**
   en klik onderaan op **Open toch**. Daarna start hij gewoon.

## Zelf bouwen

```sh
# Logica-tests (moeten groen zijn)
swiftc GameLogic.swift LogicTests.swift -o logictests && ./logictests

# App bundelen
mkdir -p ForeverLoot.app/Contents/MacOS ForeverLoot.app/Contents/Resources
cp Info.plist ForeverLoot.app/Contents/Info.plist
swiftc -O -target arm64-apple-macos11.0 main.swift GameLogic.swift \
  -o ForeverLoot.app/Contents/MacOS/ForeverLoot
codesign --force --deep --sign - ForeverLoot.app
```

De GitHub Actions-workflow doet dit automatisch (inclusief tests en
icoon) en publiceert de zip als release.
