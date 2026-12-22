# Forever Loot — spelontwerp

Verslavende 8-bit arena-survival voor de MacBook, geïnspireerd op
WoW Forever (eigen pixel-art uit blokjes, geen Blizzard-assets).
Gebouwd 2026-12-22, balans gesimuleerd in de nacht erna (zie `balans.md`).

## Kernlus (waarom het verslavend is)

Overleef golven → vijanden droppen XP/goud/loot → word sterker →
grottere golven en elke minuut een elite-baas met gegarandeerde loot →
jaag op paars/oranje → sterf, zie je record, probeer het opnieuw.
Een run duurt mikpunt 3–6 minuten voor een beginner, 8–12 voor een
goede run. "Nog één run" is het ontwerpdoel.

## Klassen (v1.1, gekozen door Wesley)

Kiezen op het startscherm met 1/2/3; laatst gekozen klasse wordt
onthouden, record wordt per klasse bewaard. R herstart met dezelfde
klasse, Esc op het game-over-scherm gaat terug naar klasseselectie.
Loot en upgrades werken voor alle klassen hetzelfde en stapelen op de
start-stats; "+1 projectiel" betekent per klasse een extra vuurbal,
extra ketting of extra pijl.

| Klasse | HP | Schade | Schoten/s | Snelheid | Aanval |
|---|---|---|---|---|---|
| Ridder | 100 | 14 | 2,0 | 210 | Vuurballen naar dichtstbijzijnde vijand |
| Tovenaar | 70 | 19 | 0,95 | 195 | Kettingbliksem: raakt tot 3 vijanden (100/30/15%), bereik 380, sprong 150, magneet 105 als startbonus |
| Jager | 80 | 7,5 | 2,55 | 230 | Doorborende pijlen: tot 3 vijanden (100/35/15%), snelste benen |

Eigen pixel-figuurtje per klasse (helm+pluim / puntmuts+baard+staf /
groene kap+boog). HUD en game-over-scherm tonen de klasse.
Balans: zie `balans.md` — groeps-DPS bij start binnen ±35%, en in de
simulatie (200 runs per klasse) overleven alle drie mediaan 3,5–4,4
minuut. De steile schade-afname per extra treffer is bewust: met
milde afname (100/50/30%) werd de Tovenaar door de XP/loot-sneeuwbal
absurd sterk (mediaan 11,5 min).

## Mechanieken

- **Bewegen:** WASD/pijltjes. Je aanval vuurt automatisch naar de
  dichtstbijzijnde vijand; extra projectielen waaieren uit
  (Ridder/Jager) of starten een extra ketting (Tovenaar).
- **Vijanden:** slijm (traag, zwak), skelet (snel), ork (sterk, vanaf
  ~60s steeds vaker), elite-baas elke 60s (groot, HP-balk, altijd loot).
  Spawnen aan de arenaranden; interval en batch groeien met de tijd
  (batch max 5), HP schaalt mee en versnelt na 5 minuten.
- **Contactschade:** per vijandtype, maar totaal begrensd op 34 DPS
  zodat omsingeling spannend is in plaats van instant dood.
- **Drops:** XP-kristallen, goud (60% kans, elite altijd) en lootkisten.
  Alles vliegt magnetisch naar de speler binnen de magneetstraal.
- **Level-up:** spel pauzeert, keuze uit 3 upgrades met 1/2/3
  (+25% schade, +20% vuursnelheid, +12% snelheid, +25 max HP en genees,
  +60 magneet, +1 projectiel). +5 HP genezing per level-up.
- **Combo:** kills binnen 3s van elkaar bouwen een combo; elke 25 combo
  = +25 goud. Beste combo op het game-over-scherm.
- **Highscore:** beste tijd/kills/level in UserDefaults, getoond op
  start- en game-over-scherm, "NIEUW RECORD!" als je het breekt.
- **Feedback/polish:** toast in zeldzaamheidskleur bij loot, deeltjes +
  schermflits + geluid bij paars/oranje en elite-dood, pulserende
  lootkist vanaf blauw, rode pulserende rand onder 30% HP, systeem-
  geluiden (Glass/Ping/Tink/Hero/Basso) via NSSound.
- **Pauze/herstart:** P/Esc pauze, R opnieuw. Focusverlies pauzeert
  automatisch en laat toetsen los.

## Loot

Zeldzaamheid (WoW-kleuren), gewicht en stat-multiplier:

| Kleur | Kans | Multiplier | Voorbeeld schade-item |
|---|---|---|---|
| Grijs | 40% | ×1 | +2 |
| Wit | 30% | ×1,8 | +3,6 |
| Groen | 18% | ×3 | +6 |
| Blauw | 8% | ×5 | +10 |
| Paars | 3% | ×8 | +16 |
| Oranje | 1% | ×14 | +28 |

- Dropkans per vijand: slijm 2,1%, skelet 3,5%, ork 7%, elite 100%
  (elite rolt met luck 0,7: veel meer blauw+).
- Stats: schade, vuursnelheid, loopsnelheid, max HP, magneet.
  Bonus wordt direct toegepast en stapelt, met caps
  (vuursnelheid ≤8/s, snelheid ≤340, magneet ≤320, projectielen ≤6).
- Namen: 16 wapentypes × 15 suffixen ("Zwaard van de Eeuwige Vlam");
  oranje krijgt een van 5 legendarische namen.

## Besturing

1/2/3 klasse kiezen op startscherm • WASD/pijltjes bewegen •
spatie/Enter starten • 1/2/3 upgrade kiezen bij level-up •
P/Esc pauze • R opnieuw (zelfde klasse) • Esc op game-over =
andere klasse • muisklik start ook.

## Ideeën voor v1.1 / v1.2 (geprioriteerd, Wesley kiest)

1. **Goud besteden: winkeltje tussen runs** — permanente kleine upgrades
   kopen met verdiend goud (bijv. +5 start-HP per aankoop, steeds duurder).
   Geeft elke run waarde, ook een slechte. Grootste verslavingswinst.
2. ~~**Klassen kiezen**~~ — gebouwd (zie Klassen hierboven, Wesleys
   keuze voor v1.1).
3. **Wapens als loot** — loot verandert soms je wapen (bijl = waaier,
   staf = homing, boog = doorborend) in plaats van alleen stats.
4. **Dagelijkse uitdaging** — vaste seed per datum, iedereen dezelfde
   golven/loot; score vergelijken met gisteren.
5. **Arena's** — bos (bomen als obstakels), lava (schadezones),
   kerker (muren). Eén arena per run, willekeurig of op level.
6. **Meer vijanden** — spin (snel, weinig HP), necromancer (roept
   skeletten op), schildridder (pantser: eerste hits tellen half).
7. **Crits en schadegetallen** — 10% kans op ×2 schade met geel getal
   dat omhoog vliegt. Pure juice, goedkoop te bouwen.
8. **Muziek** — simpele chiptune-loop met AVAudioEngine; pas als
   geluid in v1.0 goed bevalt.
9. **Achievements** — "Eerste oranje", "10 minuten overleefd",
   "1000 kills in één run", met toast en lijst op startscherm.
10. **Gamepad-ondersteuning** — GameController-framework, linker stick.

Bewust niet gedaan in v1.0: multiplayer, online leaderboards,
in-app aankopen, iPhone-versie — eerst kijken of de kernlus bij
Wesley aanslaat.
