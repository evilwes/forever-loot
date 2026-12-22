# Forever Loot — balans-simulatie (nacht van 2026-12-22)

Script: `tools/balance_sim.py`. Het bouwt de formules uit `GameLogic.swift`
na (spawn-scaling, vijand-HP/snelheid/contactschade, speler-DPS met
upgrades + loot, XP-curve, loot-kansen) en simuleert runs met een simpele
speler-AI: kite weg van vijanden, loopt naar drops als het veilig is,
kiest redelijke upgrades. Kanttekening: de AI kite perfect en schiet
hitscan; een mens is trager en mist vaker. Mikpunt in de sim is daarom
iets ruimer dan het echte doel (beginner 3–6 min).

## Voor (oorspronkelijke constanten, 200 runs)

- Overleving: **mediaan 1,3 min**, p75 1,5 min — vrijwel iedereen dood
  vlak na de eerste elite op 60s. Elite-kills mediaan: **0**.
- Tegelijk haalden 4/200 runs de volle 15 min: wie de elite wél overleefde,
  werd onsterfelijk door loot/XP-sneeuwbal (23.000 kills in één run).
- Oranje loot in maar 4% van de runs; mediaan 2 loot-items per run.
- Oorzaken: elite 900 HP ×1,42 (HP-groei op 60s) ≈ 1.280 HP tegen ~40 DPS;
  contactschade stapelde onbegrensd (10 vijanden = >100 DPS = smelten);
  spawn-batch groeide onbegrensd (16 per 0,45s laat in het spel).

## Na (definitieve constanten, 200 runs)

- Overleving: **mediaan 4,4 min**, p25 2,7 / p75 8,3 / p90 10,2 min,
  max 13,2 min, **niemand onsterfelijk**.
- Level: mediaan 10 na 3 min, 17 na 5 min, 23 na 8 min.
- Kills mediaan 500, goud mediaan 943, elite-kills mediaan 3.
- Loot mediaan 20 items per run; **oranje in 32% van de runs**
  (gemiddeld 0,53 per run) — speciaal, maar haalbaar in een goede run.
  Paars gemiddeld 1,47 per run.

## Wat er veranderd is in GameLogic.swift / main.swift

| Constante | Was | Nu | Waarom |
|---|---|---|---|
| Elite basis-HP | 900 | 340 | eerste elite moet te doden zijn |
| Contactschade | onbegrensd stapelen | plafond 34 DPS totaal | omsingeld ≠ instant dood |
| Spawn-interval | 1,6s −0,012/s, vloer 0,35 | 1,7s −0,005/s, vloer 0,75 | rustiger begin, minder kill-volume |
| Spawn-batch | 1 + t/45, onbegrensd | 1 + t/90, max 5 | late game blijft leesbaar |
| Vijand-HP-groei | ×1,06/10s | ×1,06/10s + ×1,14/min na 5 min | einde aan onsterfelijkheid |
| Speler-schade | 12 | 14 | eerste minuut voelt krachtiger |
| Loot-kans | 3/5/10% | 2,1/3,5/7% (×0,7) | loot blijft een gebeurtenis |
| Level-up | — | +5 HP genezing | kleine adempauze, geen reset |
| Stat-caps | geen | vuursnelheid ≤8/s, snelheid ≤340, magneet ≤320, projectielen ≤6 | sneeuwbal begrenzen |

Niet veranderd: zeldzaamheidsgewichten (40/30/18/8/3/1), stat-multipliers,
XP-curve, elite elke 60s met gegarandeerde loot (luck 0,7).

## Bekende beperkingen van de sim

- Hitscan in plaats van projectielen met reistijd: echte DPS is lager,
  vooral tegen snelle skeletten. Als Wesley structureel vóór 3 min sterft,
  zijn de eerste knoppen: elite-HP 340→300, contactplafond 34→28.
- De AI pakt drops efficiënter op dan een mens; echte loot/XP per run
  zal iets lager liggen.
- Goud heeft nog geen besteding (943 mediaan per run) — zie ideeënlijst
  (winkel tussen runs) in `docs/ontwerp.md`.

## Klassen (v1.1, 2026-12-22)

Sim uitgebreid met aanvalsgedrag per klasse (`klasse-ridder`,
`klasse-tovenaar`, `klasse-jager` in `tools/balance_sim.py`; ketting =
hitscan met bereik 380 en sprong 150, doorboring raakt in de sim
extra vijanden met verlaagde kans omdat een echte pijl alleen raakt
wat in de lijn staat).

Eerste poging (Tovenaar 75 HP/19 schade/1,1 schoten/s, ketting
100/50/30%; Jager 85/8/2,7, doorboring 100/45/25%) was absurd sterk:
mediaan 11,5 min (Tovenaar) en 9,5 min (Jager) tegen 4,4 voor de
Ridder, met 5× zoveel kills. Oorzaak: groepsschade die nooit mist
voedt de XP/loot-sneeuwbal; raw DPS leek op papier gelijk, maar elke
extra kill is XP + lootkans. Alleen steilere afname hielp niet genoeg
(10,2 / 8,2 min); pas lagere start-stats + steile afname bracht ze
in lijn.

Definitief: Tovenaar 70 HP, 19 schade, 0,95 schoten/s, snelheid 195,
magneet 105, ketting 100/30/15%. Jager 80 HP, 7,5 schade, 2,55
schoten/s, snelheid 230, doorboring 100/35/15%. Ridder ongewijzigd
(baseline). Single-target DPS bij start: 28 / 18,1 / 19,1 (Ridder
bewust hoger); groeps-DPS bij max treffers: 28 / 26,2 / 28,7
(binnen ±35%, afgedwongen in LogicTests).

Resultaat, 200 runs per klasse:

| Klasse | Mediaan overleving | p25–p75 | Kills mediaan | Elite-kills | Oranje in runs |
|---|---|---|---|---|---|
| Ridder | 4,4 min | 2,7–8,3 | 500 | 3 | 32% |
| Tovenaar | 3,7 min | 2,5–10,8 | 367 | 3 | 38% |
| Jager | 3,5 min | 2,4–8,5 | 325 | 3 | 32% |

Niemand haalt 15 min. De Tovenaar heeft de breedste spreiding
(glazen kanon: vroeg dood of juist heel ver). Eerste tuning-knoppen
als Wesley een klasse te zwak/sterk vindt: Tovenaar vuursnelheid
0,95→1,05 of HP 70→75; Jager schade 7,5→8; Ridder is de baseline,
die liever niet aanraken.
