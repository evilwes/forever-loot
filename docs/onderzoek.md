# Onderzoek: Forever Loot verfijnen

Onderzoek van 2026-12-22 (nacht), terwijl een andere agent aan balans en
polish werkt. Dit document raakt geen code aan; het is input voor v1.0/v1.1
en later. Context: 8-bit arena-survival voor macOS (Swift + SpriteKit),
WoW-achtige loot (grijs/wit/groen/blauw/paars/oranje), golven vijanden,
elite elke 60s, level-up-upgrades. Eén ontwikkelaar-agent, geen externe
assets, Nederlands spel, Wesley op een MacBook M4.

## 1. Waarom Vampire Survivors / Brotato / Halls of Torment verslavend zijn

### Kerninzichten

- **Twee werkwoorden.** Vampire Survivors reduceert gameplay tot "bewegen"
  en "upgrade kiezen"; aanvallen gaan automatisch. De vaardigheid zit in
  positionering en in het draften van je build, niet in mikken. Dat geeft
  een vrijwel nul leercurve en toch diepte.
  ([case study](https://datafield.dev/video-game-design/part-08/chapter-35/case-study-01.html),
  [University of Portsmouth](https://www.port.ac.uk/news-events-and-blogs/blogs/popular-culture/vampire-survivors-how-developers-used-gambling-psychology-to-create-a-bafta-winning-game))
- **Beloning elke 10–20 seconden.** Level-up-flits, kist-jingle, XP-gems:
  de feedbackcyclus is zo kort dat de run zelf verslavend is, los van de
  uitkomst. Ontwerper Luca Galante kwam uit de gokindustrie en paste die
  pacing bewust toe.
  ([retentie-analyse](https://teemo.dev/game-design/vampire-survivors/systems/retention-and-engagement-systems/),
  [Portsmouth](https://www.port.ac.uk/news-events-and-blogs/blogs/popular-culture/vampire-survivors-how-developers-used-gambling-psychology-to-create-a-bafta-winning-game))
- **Elke run levert iets op.** Goud gaat mee naar de Power-Up-winkel,
  achievements/unlocks tikken ook bij een mislukte run aan. "No run ever
  feels wasted" is de motor achter "nog één run".
  ([Portsmouth](https://www.port.ac.uk/news-events-and-blogs/blogs/popular-culture/vampire-survivors-how-developers-used-gambling-psychology-to-create-a-bafta-winning-game),
  [retentie-analyse](https://teemo.dev/game-design/vampire-survivors/systems/retention-and-engagement-systems/))
- **Near-miss met een plan.** Doodgaan vlak voor de 30-minutengrens voelt
  als "mijn build miste X" in plaats van "het spel is oneerlijk" — en dat
  plan trekt je de volgende run in. Vereist dat de doodsoorzaak leesbaar is.
  ([retentie-analyse](https://teemo.dev/game-design/vampire-survivors/systems/retention-and-engagement-systems/))
- **Synergieën en evoluties zijn de lange staart.** Wapen + specifieke
  passive op max level = getransformeerde super-versie. Die combinaties
  leren (deels uitgelegd, deels ontdekt) houdt spelers tientallen uren bezig
  en maakt elke run een eigen verhaal ("die run waarin mijn zweep evolueerde").
  ([case study](https://datafield.dev/video-game-design/part-08/chapter-35/case-study-01.html),
  [review](https://playcritik.com/en/review/vampire-survivors))
- **Run-lengte als afspraak.** Vampire Survivors: harde cap van 30 minuten
  (15/20 op bonus-stages), de Reaper maakt er een einde aan. Brotato:
  20 golven van 20–90 seconden, golf 20 is een baas als DPS-check; totale
  run ~20–30 min, maar de beslissingsmomenten (winkel tussen golven) komen
  elke minuut. Korte golven + frequente keuzes = sterke "one more run"-trek.
  ([retentie-analyse](https://teemo.dev/game-design/vampire-survivors/systems/retention-and-engagement-systems/),
  [Brotato-teardown](https://teemo.dev/game-design/brotato/systems/teardown/),
  [Roguedex](https://roguedex.gg/games/brotato/))
- **Brotato: beslissingsdichtheid boven spektakel.** Zes wapenslots, bijna
  elk item heeft een nadeel naast het voordeel, winkel met reroll/lock/
  recycle. Je kiest zelden óf je sterker wordt, maar welke vorm van kracht
  je neemt en wat je ervoor inlevert. Trade-offs maken keuzes interessant;
  pure "+10% schade" wordt na een paar runs een automatisme.
  ([Brotato-teardown](https://teemo.dev/game-design/brotato/systems/teardown/))
- **Meta-progressie als steiger, niet als grind.** In Vampire Survivors heb
  je na ~15 uur de meeste basiskracht ontgrendeld; de meta helpt je over de
  eerste drempel heen en wordt dan irrelevant. Brotato heeft zelfs vrijwel
  géén grind-meta: de echte game begint meteen. Voor een minispel is een
  lichte meta (highscores, kleine permanente upgrades) genoeg.
  ([case study](https://datafield.dev/video-game-design/part-08/chapter-35/case-study-01.html),
  [Roguedex](https://roguedex.gg/games/brotato/))
- **Flow door pacing-golven.** Perioden van comfortabel domineren wisselen
  af met spanningspieken (grotere groepen, elites). Constant op dezelfde
  druk spelen vermoeit; ademruimte maakt de pieken spannend.
  ([Portsmouth](https://www.port.ac.uk/news-events-and-blogs/blogs/popular-culture/vampire-survivors-how-developers-used-gambling-psychology-to-create-a-bafta-winning-game))
- **Caps als ontwerp, niet als limiet.** Brotato kapt vijanden op 100 en
  materialen op 50 tegelijk; dat duwt de speler naar snel doden in plaats
  van eindeloos kiten en houdt het scherm leesbaar.
  ([Brotato-teardown](https://teemo.dev/game-design/brotato/systems/teardown/))

### Wat past in één arena van Forever Loot

Bijna alles hierboven is al aanwezig in de basis (auto-aanval, XP, 1-van-3
upgrades, elite-pieken). De grootste ontbrekende stukken: (a) iets dat elke
run oplevert buiten de run zelf, (b) synergie/trade-off in keuzes in plaats
van alleen platte stats, (c) een expliciete run-structuur met een einddoel
("overleef 10 minuten" of een eindbaas) zodat near-miss een plan oplevert.

## 2. Loot-psychologie uit WoW/Diablo

### Kerninzichten

- **Elke kill is een hendeltrek.** Variabele beloning (variable ratio
  reinforcement) geeft de sterkste gedragsrespons: je weet nooit of déze
  vijand het item dropt. Diablo's makers beschrijven het zelf als een
  slotmachine waarvan ze de drop-frequenties bewust op gokautomaten
  afstemden.
  ([Kotaku-interview met Diablo-makers](https://kotaku.com/why-video-game-loot-is-so-addictive-according-to-the-c-1846695147),
  [loot-psychologie](https://www.dualmedia.com/the-psychology-of-the-loot-system-in-diablo-4/))
- **Kleur is een hiërarchie van hoop.** Grijs = trash, groen/blauw =
  vooruitgang, paars = sprong, oranje = euforie. Spelers internaliseren de
  ladder binnen een uur; daarna produceert alleen al de kleur anticipatie
  vóórdat het item bekend is. De feedback gaat vooraf aan de beloning, en
  die anticipatie is zelf al plezierig.
  ([Diablo III-case](https://datafield.dev/video-game-design/part-02/chapter-06/case-study-01.html),
  [loot-systemen](https://goblinwars.com/rpg-loot-systems-explained/))
- **De lichtstraal maakt het moment.** Diablo's loot beams (wit nauwelijks
  zichtbaar, blauw zacht gloeiend, oranje een sterstraal over het hele
  scherm) + een herkenbaar geluid creëren een Pavlov-reflex: spelers
  reageren op het geluid voordat ze verwerkt hebben wat er viel. Geluid
  omzeilt het bewuste denken.
  ([Diablo III-case](https://datafield.dev/video-game-design/part-02/chapter-06/case-study-01.html),
  [loot-design](https://www.mygamedesign.com/how-do-you-design-loot-systems-that-feel-rewarding/))
- **Pity-timer: plafond op frustratie.** Na genoeg kills zonder grote drop
  garandeert het systeem er één. Spelers voelen die trend onbewust; het
  voorkomt droogte-periodes waarin mensen afhaken, zonder de spanning van
  "geluk hebben" weg te nemen. Diablo 4 combineert dit met smart loot
  (stats die bij je class passen).
  ([loot-psychologie](https://www.dualmedia.com/the-psychology-of-the-loot-system-in-diablo-4/),
  [loot-systemen](https://goblinwars.com/rpg-loot-systems-explained/))
- **Zeldzaam moet anders voelen, niet alleen groter.** Legendarische items
  die de gameplay veranderen (een extra projectiel, kettingbliksem, lifesteal)
  voelen speciaal; "+14 in plaats van +2" is alleen een groter getal. Ook:
  als oranje elk uur valt, is het niet meer legendarisch — de drop-rate moet
  meeschalen met de progressiesnelheid van de speler.
  ([loot-design](https://www.mygamedesign.com/how-do-you-design-loot-systems-that-feel-rewarding/))
- **Namen geven emotioneel gewicht.** Een item met een eigen naam en een
  vleugje lore ("Zwaard van de Eeuwige Vlam") wordt onthouden en naverteld;
  "Zwaard +28 schade" niet. Identificatie-momenten (eerst de kist, dan de
  onthulling) verlengen de beloning in twee stappen.
  ([loot-design](https://www.mygamedesign.com/how-do-you-design-loot-systems-that-feel-rewarding/))
- **Loot explosion.** De fontein van items uit een baas geeft directe
  zintuiglijke beloning vóór het sorteren begint. In een arena-spel is de
  elite-dood het natuurlijke moment: goud + kristallen + kist tegelijk
  eruit laten spatten.
  ([loot-design](https://www.mygamedesign.com/how-do-you-design-loot-systems-that-feel-rewarding/),
  [loot-systemen](https://goblinwars.com/rpg-loot-systems-explained/))
- **Near-miss bij loot.** Een legendarisch item met de verkeerde stats, of
  perfecte stats op het verkeerde slot, creëert spanning die om oplossing
  vraagt — nog een run. In Forever Loot kan dat: oranje magneet-item terwijl
  je build om schade draait. (Bewust niet "fixen" met smart loot in v1;
  de frustratie is brandstof, zolang de pity-timer de droogte begrenst.)
  ([loot-design](https://www.mygamedesign.com/how-do-you-design-loot-systems-that-feel-rewarding/))

### Wat een oranje drop onvergetelijk maakt

Stapeling van signalen in dezelfde seconde: uniek geluid (fanfare-arpeggio,
nergens anders gebruikt) + oranje lichtstraal/gloed op de kist + korte
slow-motion of schermflits + de naam groot in beeld met een regel lore +
een effect dat je build zichtbaar verandert. Eén signaal is informatie;
vijf signalen tegelijk is een herinnering.

## 3. Top GitHub-projecten: open-source survivors-klonen

Zoekopdrachten op GitHub (2026-12-22): "vampire survivors clone",
topic `vampire-survivors`, "arena survivor roguelite". Het veld is klein
en versnipperd — de populairste kloon heeft 288 sterren; er is geen
dominante open-source referentie zoals bij andere genres. Dat is zelf een
inzicht: dit genre leeft van afwerking en balans, niet van techniek.

| Project | Sterren | Stack | Wat er te leren valt |
|---|---|---|---|
| [matthiasbroske/VampireSurvivorsClone](https://github.com/matthiasbroske/VampireSurvivorsClone) | 288 | Unity/C# | Populairste kloon; van nul opgebouwd als mobiel spel. Structuur: gescheiden systemen voor spawning, wapens, XP — de standaardopzet die iedereen kopieert. |
| [Roo-Roo-Roo/survivors-roguelike-kit](https://github.com/Roo-Roo-Roo/survivors-roguelike-kit) | 51 | Unity/C# | Complete template (ex-Asset Store): laat zien welke systemen een survivors-like minimaal nodig heeft — waves, upgrades, meta-shop, save. |
| [non-npc/Diablo-Survivors](https://github.com/non-npc/Diablo-Survivors) | 37 | Python | Diablo × survivors: bewijs dat de loot-laag bovenop de arena-loop werkt als fantasie; precies de combinatie die Forever Loot ook maakt. |
| [Mocas-12/no-survivor-game](https://github.com/Mocas-12/no-survivor-game) | 37 | Godot 4 | "Farm XP gems and evolve your build" — evoluties als verkoopargument, ook in mini-formaat. |
| [migalvalm/vampire-survivors-clone](https://github.com/migalvalm/vampire-survivors-clone) | 28 | Godot 4 | Tutorial-gedreven kloon; typische structuur met data-gedreven vijand/wapen-tabellen. |
| [giovanneluna/poke-survivors](https://github.com/giovanneluna/poke-survivors) | 21 | Phaser/TS | Starter-keuze als run-identiteit: één keuze aan het begin kleurt de hele run. |
| [ricardo-foundry/canvas-vampire-survivors](https://github.com/ricardo-foundry/canvas-vampire-survivors) | 12 | Vanilla JS | Zero dependencies, pure canvas: het genre heeft geen engine nodig; logica + tekenen volstaat. |
| [Dynrothe/Run-Escape](https://github.com/Dynrothe/Run-Escape) | 11 | TypeScript | Survivors in het Oldschool RuneScape-universum: bestaande spelwereld als fantasie-laag werkt (zoals WoW Forever bij ons). |

Patronen die de betere projecten delen:

- **Data-gedreven tabellen** voor vijanden, wapens en upgrades (één plek om
  te balanceren), in plaats van logica verspreid over classes.
- **Object pooling / caps** op vijanden en projectielen voor performance én
  leesbaarheid.
- **Build-evolutie als headline-feature**, zelfs in mini-klonen — het is wat
  spelers onthouden en navertellen.
- **Herkenbare fantasie-laag** (Diablo, Pokémon, RuneScape) bovenop dezelfde
  loop: de loop is commodity, de fantasie is de identiteit. Voor Forever
  Loot is dat de WoW-lootladder; die moet dus extra verzorgd zijn.
- Niemand wint op content-volume; de afgeronde kleine klonen doen het beter
  dan de ambitieuze halve. Past bij onze trainingsaanpak: klein en af.

## 4. 8-bit presentatie: palet, leesbaarheid, juice, geluid

### Palet en leesbaarheid

- **Eén vast palet van 16–64 kleuren** voor het hele spel (sprites, UI,
  effecten) maakt alles verwant; bekende ankers zijn Sweetie-16 en
  Endesga-16. De beperking ís het punt.
  ([pixel-art gids](https://www.sprite-ai.art/blog/how-to-make-a-pixel-art-game),
  [8-bit explainer](https://pixelpatrol.it.com/why-so-many-indie-games-look-8-bit-a-pixel-art-explainer/))
- **Waarde (licht/donker) doet het leeswerk, niet tint.** Test: screenshot
  in grijstinten — speler, dreiging en pickups moeten nog steeds te
  onderscheiden zijn. Hiërarchie: speler + dodelijke dingen hoogste
  contrast, collectibles een stap lager, achtergrond het stilste.
  ([art/sound/feel](https://reader.techforeveryone.app/high-school/game-development-expanded/chapter-3/),
  [pixel-art regels](https://100mini.com/showcase/real-pixel-art-games))
- **Reserveer kleuren voor betekenis.** Als oranje "legendarisch" betekent,
  mag niets anders oranje zijn — geen decoratie, geen vijand, geen UI-accent.
  Hetzelfde geldt voor de hele lootladder. Consistentie maakt het signaal
  vertrouwd en instant leesbaar.
  ([art/sound/feel](https://reader.techforeveryone.app/high-school/game-development-expanded/chapter-3/))
- **Silhouet-test en donkere outline.** Een vijand moet als zwart silhouet
  herkenbaar zijn; een 1-pixel donkere rand leest op elk formaat. Drie
  kleuren per sprite (donker/midden/accent) leest beter dan 24.
  ([8-bit explainer](https://pixelpatrol.it.com/why-so-many-indie-games-look-8-bit-a-pixel-art-explainer/),
  [pixel-art gids](https://www.sprite-ai.art/blog/how-to-make-a-pixel-art-game))
- **Palette swap = goedkoopste content-vermenigvuldiger.** Dezelfde sprite
  in rood is een baas-variant of ijs-vijand. Elite = grotere schaal +
  afwijkend palet + kroon/hoorns in pixels.
  ([8-bit explainer](https://pixelpatrol.it.com/why-so-many-indie-games-look-8-bit-a-pixel-art-explainer/))
- **Hele getallen schalen, geen mixels.** Eén pixelgrid voor alles,
  nearest-neighbour opschalen met 2×/3×/4×; fractionele schaling geeft
  ademende outlines. In SpriteKit: `texture.filteringMode = .nearest` en
  sprites op hele pixelmaten houden.
  ([pixel-art regels](https://100mini.com/showcase/real-pixel-art-games),
  [8-bit explainer](https://pixelpatrol.it.com/why-so-many-indie-games-look-8-bit-a-pixel-art-explainer/))
- **Cap gelijktijdige vijanden/effecten voor leesbaarheid**, niet alleen
  performance — de NES deed het uit noodzaak, moderne arena-spellen doen
  het als ontwerp (zie Brotato's cap van 100).
  ([8-bit explainer](https://pixelpatrol.it.com/why-so-many-indie-games-look-8-bit-a-pixel-art-explainer/))

### Juice (goedkoop, groot effect)

- Schermschudding van 2–3 pixels bij impact; witte flits op geraakte
  vijand; hitstop (1–2 frames bevriezen) bij elite-dood; squash bij
  landen/spawnen; deeltjespuffs bij dood; schadegetallen die omhoog
  zweven en vervagen. Elk is minuten werk, samen is het "polish".
  ([pixel-art gids](https://www.sprite-ai.art/blog/how-to-make-a-pixel-art-game))
- In SpriteKit is dit allemaal `SKAction`-werk (moveBy heen-en-terug voor
  shake, colorize voor flits, scale voor squash) — geen assets nodig.

### Chiptune-geluid zonder assets

- **Synthese in code werkt prima op macOS.** `AVAudioEngine` +
  `AVAudioPlayerNode` speelt een `AVAudioPCMBuffer` die je zelf vult met
  samples; een vierkante golf (square wave) met een simpele envelope ís
  het 8-bit geluid. Er bestaan complete Swift-voorbeelden die zo
  klik-/bliep-geluiden genereren zonder één audiobestand in de bundle,
  en zelfs een macOS Pong en een Snake met gesynthetiseerde square waves.
  ([Blip Blip-voorbeeld](https://blipblip.click/swiftui-sound-effects),
  [iAnguis](https://github.com/VidiPT89/iAnguis),
  [RetroPong](https://www.imperatorapps.com/imperator-retropong))
- Praktisch recept voor Forever Loot: één `SoundSynth` die bij start een
  handvol buffers pre-rendert (schot-bliep, hit, pickup-arpeggio omhoog,
  level-up-fanfare, loot-jingles per zeldzaamheid — hoger en langer naarmate
  zeldzamer, oranje krijgt een eigen meerstemmig arpeggio) en die via een
  pool van player nodes afspeelt. Volume laag houden (amplitude ~0,2),
  variatie in toonhoogte per schot om herhaling te maskeren.
- Achtergrondmuziek kan als simpele loop van gesynthetiseerde noten
  (baslijn + arpeggio in mineur), maar dat is het eerste dat irritant wordt;
  begin met alleen effecten en een mute-toets (M). Real-time synthese via
  `AVAudioSourceNode` kan ook, maar pre-gerenderde buffers zijn simpeler
  en veiliger (geen real-time thread-zorgen).
  ([AVAudioSourceNode-uitleg](https://mediacoding.dev/library/generate-audio-in-real-time-with-avaudiosourcenode))

## Geprioriteerde verfijningen

Moeite: S = <1 uur, M = halve dag, L = meerdere sessies. Alles binnen de
randvoorwaarden: één agent, geen assets, Nederlands, MacBook M4.

### Nu doen (v1.0/v1.1)

1. **Loot-signalen stapelen per zeldzaamheid** — lichtstraal/gloed op de
   kist in zeldzaamheidskleur (paars/oranje groot, grijs/wit minimaal),
   naam-toast (bestaat al), plus bij oranje: schermflits + korte slow-mo.
   *Waarom:* anticipatie vóór de onthulling is de kern van loot-plezier;
   kleur moet van veraf leesbaar zijn. *Moeite: S–M.*
2. **Chiptune-geluidssynthese** — pre-gerenderde square-wave buffers:
   schot, hit, pickup, level-up, en loot-jingles die per zeldzaamheid
   hoger/langer worden; oranje krijgt een unieke fanfare. Mute met M.
   *Waarom:* geluid is de Pavlov-trigger die loot onvergetelijk maakt en
   nu volledig ontbreekt; geen assets nodig. *Moeite: M.*
3. **Pity-timer op loot** — na X loot-drops zonder blauw-of-beter (of na
   Y minuten zonder paars) stijgt de kans stapsgewijs tot een garantie.
   Onzichtbaar voor de speler, alleen in de logica + tests.
   *Waarom:* begrenst frustrerende droogte, behoudt de spanning; precies
   wat Diablo/WoW doen. *Moeite: S.*
4. **Elke run levert iets op: meta-light** — goud uit runs sparen in
   UserDefaults, besteedbaar aan kleine permanente upgrades (start-HP,
   magneet, geluk) in een simpel scherm tussen runs; plus highscores
   (tijd/kills/level/beste loot). *Waarom:* "no run feels wasted" is de
   sterkste "nog één run"-motor; goud heeft nu nog geen functie buiten de
   run. *Moeite: M.*
5. **Juice-pakket** — witte hit-flits op vijanden, schadegetallen,
   deeltjespuff bij dood, 2–3px schermschudding bij elite-dood en oranje
   loot, hitstop van ~60ms bij elite-kill. *Waarom:* goedkoopste manier om
   "voelt goed" te kopen; alles is SKAction-werk. *Moeite: S–M.*
6. **Run-doel en eindpunt** — toon "Overleef 10:00" als doel; bij 10 minuten
   een eindbaas (grote elite) en daarna overwinningsscherm + eindeloos
   doorgaan als optie. *Waarom:* geeft near-miss een plan ("volgende keer
   haal ik de baas") en een afspraak over run-lengte, zoals de 30-minuten-cap
   en Brotato's golf 20. *Moeite: M.*
7. **Kleurdiscipline-audit** — lootkleuren reserveren voor loot; vijanden,
   projectielen en UI mogen grijs/wit/groen/blauw/paars/oranje niet als
   hoofdkleur gebruiken (XP-kristal blauw botst bijvoorbeeld met "blauw =
   rare loot"; maak kristallen cyaan/wit). Vast palet van ~16 kleuren
   documenteren in de code. *Waarom:* het signaal werkt alleen als het
   exclusief is. *Moeite: S.*

### Later (v1.2+)

8. **Synergieën/evoluties** — combinaties die iets nieuws geven: bijv.
   3× vuursnelheid-upgrade + oranje wapen = "Vlammenregen" (projectielen
   splitsen), magneet-max + goud-upgrade = goud trekt vijanden aan. Eerst
   3–4 handgemaakte combo's, ontdekt via spelen, met een collectie-scherm
   dat hints geeft. *Waarom:* de lange staart van Vampire Survivors; maakt
   runs navertelbaar. *Moeite: L.*
9. **Trade-off-upgrades** — keuzes met een nadeel ("+50% schade, −20%
   snelheid", "dubbele projectielen, halve vuursnelheid") naast de pure
   bonussen. *Waarom:* Brotato's beslissingsdichtheid; voorkomt dat
   level-ups automatismen worden. *Moeite: M.*
10. **Klassen/starter-keuze** — ridder (gebalanceerd), magiër (meer schade,
    minder HP, kettingbliksem), jager (snel, meer projectielen, minder
    schade) met eigen pixel-sprite en startwapen. *Waarom:* één keuze aan
    het begin kleurt de hele run en verdriedubbelt de herspeelbaarheid.
    *Moeite: M–L.*
11. **Set-bonussen** — loot-items krijgen een set-naam ("van de Eeuwige
    Vlam"); 2/3 items van dezelfde set geven extra bonus. *Waarom:*
    WoW-herkenning + richting geven aan loot-hoop ("nog één Vlam-item").
    *Moeite: M.*
12. **Winkel tussen elites** — na elke elite een korte pauze-winkel waar
    goud besteed wordt aan reroll/heal/tijdelijke buffs. *Waarom:* Brotato's
    meso-loop; geeft goud binnen de run een functie en ademruimte in de
    pacing. *Moeite: M–L.*
13. **Achievements/unlocks** — simpele lijst ("Dood 1000 slijmen",
    "Vind een oranje item", "Overleef 8 minuten") die klassen/kleuren
    ontgrendelt. *Waarom:* elke run tikt iets aan, ook een mislukte.
    *Moeite: M.*
14. **Arena-varianten** — zelfde loop, ander palet/vijandmix (ijs,
    woestijn, kerker) via palette swaps en spawn-tabellen. *Waarom:*
    goedkoopste content-vermenigvuldiger in pixel-art. *Moeite: M.*

### Niet doen

- **Eigen engine/ECS bouwen** — de GitHub-klonen laten zien dat de loop
  commodity is; afwerking en balans winnen. Kale SpriteKit + pure logica
  blijft de juiste keuze (zelfde les als OctopusKit/Glide eerder).
- **Online features, accounts, leaderboards** — geen server, geen
  privacy-gedoe; highscores lokaal zijn genoeg voor Wesley.
- **Microtransacties of echte gokmechanieken** — de psychologie gebruiken
  voor plezier is prima; geld eraan hangen niet.
- **Smart loot dat near-miss wegpoetst** — een oranje item met "verkeerde"
  stats is brandstof voor de volgende run; de pity-timer begrenst de
  frustratie al. Pas heroverwegen als Wesley het als oneerlijk ervaart.
- **Content-volume najagen** (50 vijandtypes, 100 items) — de populairste
  klonen zijn klein en af; diepte uit combinaties, niet uit aantallen.
- **Achtergrondmuziek vóór effecten** — een slechte loop irriteert sneller
  dan stilte; eerst de jingles en bliepjes goed, muziek pas als optie
  met mute.
