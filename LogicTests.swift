import Foundation

// Testharness voor GameLogic. Compileren en draaien:
//   swiftc GameLogic.swift LogicTests.swift -o logictests && ./logictests
// Dit bestand gaat NIET mee in de app-build.

@main
struct LogicTests {
    static var failures = 0

    static func check(_ condition: Bool, _ message: String) {
        if condition {
            print("  ok: \(message)")
        } else {
            failures += 1
            print("  FOUT: \(message)")
        }
    }

    static func approx(_ a: Double, _ b: Double, tolerance: Double) -> Bool {
        return abs(a - b) <= tolerance
    }

    static func main() {
        print("Forever Loot — logica-tests")

        // Loot-gewichten sommeren tot 100%
        check(approx(LootTable.totalWeight, 100.0, tolerance: 0.0001),
              "loot-gewichten sommeren tot 100 (is \(LootTable.totalWeight))")

        // Zeldzaamheidskansen bij vaste seed, binnen tolerantie
        var rng = SeededRNG(seed: 42)
        let rolls = 100_000
        var counts: [Rarity: Int] = [:]
        for _ in 0..<rolls {
            counts[LootTable.rollRarity(rng: &rng), default: 0] += 1
        }
        for rarity in Rarity.allCases {
            let observed = Double(counts[rarity, default: 0]) / Double(rolls) * 100.0
            check(approx(observed, rarity.dropWeight, tolerance: 1.0),
                  "\(rarity.displayName): verwacht ~\(rarity.dropWeight)%, gemeten \(String(format: "%.2f", observed))%")
        }

        // Luck verschuift drops richting zeldzaam
        var rngLuck = SeededRNG(seed: 7)
        var rareWithLuck = 0
        var rngPlain = SeededRNG(seed: 7)
        var rarePlain = 0
        for _ in 0..<20_000 {
            if LootTable.rollRarity(rng: &rngLuck, luck: 0.7) >= .blauw { rareWithLuck += 1 }
            if LootTable.rollRarity(rng: &rngPlain) >= .blauw { rarePlain += 1 }
        }
        check(rareWithLuck > rarePlain * 2,
              "luck 0.7 geeft veel meer blauw+: \(rareWithLuck) vs \(rarePlain)")

        // Item-stats schalen met zeldzaamheid
        check(Rarity.oranje.statMultiplier > Rarity.paars.statMultiplier
              && Rarity.paars.statMultiplier > Rarity.blauw.statMultiplier
              && Rarity.blauw.statMultiplier > Rarity.groen.statMultiplier
              && Rarity.groen.statMultiplier > Rarity.wit.statMultiplier
              && Rarity.wit.statMultiplier > Rarity.grijs.statMultiplier,
              "stat-multipliers stijgen met zeldzaamheid")

        var rngItems = SeededRNG(seed: 123)
        var sawOrange = false
        var bonusMatchesRarity = true
        for _ in 0..<50_000 {
            let item = LootTable.rollItem(rng: &rngItems)
            let expected = item.stat.baseBonus * item.rarity.statMultiplier
            if !approx(item.bonus, expected, tolerance: 0.0001) {
                bonusMatchesRarity = false
            }
            if item.rarity == .oranje { sawOrange = true }
            if item.name.isEmpty { bonusMatchesRarity = false }
        }
        check(bonusMatchesRarity, "item-bonus = basisbonus x zeldzaamheids-multiplier, naam nooit leeg")
        check(sawOrange, "oranje loot valt uiteindelijk (50k rolls)")

        // Determinisme: zelfde seed, zelfde items
        var rngA = SeededRNG(seed: 99)
        var rngB = SeededRNG(seed: 99)
        var deterministic = true
        for _ in 0..<100 {
            let a = LootTable.rollItem(rng: &rngA)
            let b = LootTable.rollItem(rng: &rngB)
            if a.name != b.name || a.rarity != b.rarity || a.bonus != b.bonus {
                deterministic = false
            }
        }
        check(deterministic, "zelfde seed geeft dezelfde loot (deterministisch)")

        // XP-curve stijgt
        var curveRises = true
        for level in 1..<30 {
            if XPCurve.xpNeeded(forLevel: level + 1) <= XPCurve.xpNeeded(forLevel: level) {
                curveRises = false
            }
        }
        check(curveRises, "XP-curve stijgt elk level")
        check(XPCurve.xpNeeded(forLevel: 1) == 5, "level 1 vraagt 5 XP")

        // LevelProgress: level-ups tellen en rest-XP bewaren
        var progress = LevelProgress()
        let ups = progress.addXP(5)
        check(ups == 1 && progress.level == 2 && progress.xp == 0,
              "5 XP = level 2, geen rest")
        var progress2 = LevelProgress()
        let ups2 = progress2.addXP(1000)
        check(ups2 > 1 && progress2.xp < progress2.xpForNextLevel,
              "veel XP = meerdere levels, rest < nodig voor volgend level")

        // Spawn-scaling stijgt met de tijd
        check(WaveScaling.spawnInterval(atTime: 300) < WaveScaling.spawnInterval(atTime: 0),
              "spawn-interval wordt korter")
        check(WaveScaling.spawnInterval(atTime: 100_000) >= 0.75,
              "spawn-interval heeft een vloer van 0.75s")
        check(WaveScaling.spawnBatchSize(atTime: 180) > WaveScaling.spawnBatchSize(atTime: 0),
              "spawn-batch groeit")
        check(WaveScaling.hpMultiplier(atTime: 120) > WaveScaling.hpMultiplier(atTime: 60)
              && WaveScaling.hpMultiplier(atTime: 60) > 1.0,
              "vijand-HP schaalt omhoog met de tijd")
        check(WaveScaling.speedMultiplier(atTime: 100_000) <= 1.6,
              "vijand-snelheid is begrensd")

        // Elite elke 60s
        check(!WaveScaling.eliteDue(atTime: 59, lastEliteTime: 0), "geen elite voor 60s")
        check(WaveScaling.eliteDue(atTime: 60, lastEliteTime: 0), "elite op 60s")
        check(!WaveScaling.eliteDue(atTime: 119, lastEliteTime: 60), "geen elite op 119s na elite op 60s")
        check(WaveScaling.eliteDue(atTime: 120, lastEliteTime: 60), "elite op 120s")

        // Vijandtypes: elite is de baas, ork sterker dan slijm
        check(EnemyKind.elite.baseHP > EnemyKind.ork.baseHP
              && EnemyKind.ork.baseHP > EnemyKind.skelet.baseHP
              && EnemyKind.skelet.baseHP > EnemyKind.slijm.baseHP,
              "HP-volgorde elite > ork > skelet > slijm")
        check(EnemyKind.elite.lootChance == 1.0, "elite dropt altijd loot")

        // Upgrade-keuzes: altijd 3 verschillende
        var rngUp = SeededRNG(seed: 5)
        var choicesOK = true
        for _ in 0..<1000 {
            let choices = Upgrade.rollChoices(rng: &rngUp)
            if choices.count != 3 || Set(choices).count != 3 {
                choicesOK = false
            }
        }
        check(choicesOK, "level-up geeft altijd 3 verschillende upgrades")

        // Upgrade-effecten
        var stats = PlayerStats()
        let baseDamage = stats.damage
        Upgrade.schade.apply(to: &stats)
        check(stats.damage > baseDamage, "schade-upgrade verhoogt schade")
        Upgrade.extraProjectiel.apply(to: &stats)
        check(stats.projectileCount == 2, "extra projectiel telt op")
        stats.hp = 50
        Upgrade.maxHP.apply(to: &stats)
        check(stats.maxHP == 125 && stats.hp == 75, "maxHP-upgrade verhoogt max en geneest")

        // Loot toepassen
        var stats2 = PlayerStats()
        let item = LootItem(name: "Testzwaard", rarity: .paars, stat: .schade,
                            bonus: StatKind.schade.baseBonus * Rarity.paars.statMultiplier)
        LootTable.apply(item, to: &stats2)
        check(approx(stats2.damage, 14.0 + 16.0, tolerance: 0.0001),
              "paars schade-item: +16 schade")
        var stats3 = PlayerStats()
        stats3.hp = 90
        LootTable.apply(LootItem(name: "Testhelm", rarity: .groen, stat: .maxHP, bonus: 30),
                        to: &stats3)
        check(stats3.maxHP == 130 && stats3.hp == 120,
              "maxHP-loot verhoogt max en geneest mee")

        // HP grenzen
        var stats4 = PlayerStats()
        stats4.takeDamage(9999)
        check(stats4.hp == 0 && !stats4.isAlive, "HP zakt niet onder 0")
        stats4.heal(9999)
        check(stats4.hp == stats4.maxHP, "genezen gaat niet boven max HP")

        // Balans-ronde 2026-12-22: contactplafond en stat-caps
        check(approx(Combat.totalContactDamage(dpsSum: 500, dt: 1.0),
                     Combat.maxContactDPS, tolerance: 0.0001),
              "contactschade heeft een plafond")
        check(approx(Combat.totalContactDamage(dpsSum: 10, dt: 0.5),
                     5.0, tolerance: 0.0001),
              "contactschade onder plafond blijft normaal")
        var stats5 = PlayerStats()
        for _ in 0..<100 {
            LootTable.apply(LootItem(name: "Test", rarity: .oranje,
                                     stat: .vuursnelheid, bonus: 2.1), to: &stats5)
            Upgrade.extraProjectiel.apply(to: &stats5)
        }
        check(stats5.fireRate <= 8.0 && stats5.projectileCount <= 6,
              "vuursnelheid en projectielen hebben een plafond")
        check(WaveScaling.spawnBatchSize(atTime: 100_000) == 5,
              "spawn-batch heeft een plafond van 5")
        check(WaveScaling.hpMultiplier(atTime: 600)
              > WaveScaling.hpMultiplier(atTime: 300) * 2,
              "late-game HP-groei versnelt na 5 minuten")

        // Klassen (v1.1): verschillende stats, niemand wint alles
        check(PlayerClass.allCases.count == 3, "er zijn 3 klassen")
        let ridder = PlayerClass.ridder.startingStats
        let tovenaar = PlayerClass.tovenaar.startingStats
        let jager = PlayerClass.jager.startingStats
        check(ridder.maxHP > jager.maxHP && jager.maxHP > tovenaar.maxHP,
              "HP-volgorde ridder > jager > tovenaar")
        check(jager.moveSpeed > ridder.moveSpeed
              && ridder.moveSpeed > tovenaar.moveSpeed,
              "snelheidsvolgorde jager > ridder > tovenaar")
        check(tovenaar.damage > ridder.damage && ridder.damage > jager.damage,
              "schade per treffer tovenaar > ridder > jager")
        check(jager.fireRate > ridder.fireRate
              && ridder.fireRate > tovenaar.fireRate,
              "vuursnelheid jager > ridder > tovenaar")
        for playerClass in PlayerClass.allCases {
            let s = playerClass.startingStats
            check(s.hp == s.maxHP && s.projectileCount == 1 && s.isAlive,
                  "\(playerClass.displayName) start vol HP met 1 projectiel")
        }
        // Geen klasse is in alles de beste: elk wint minstens één
        // categorie en verliest er minstens één.
        let categories: [(PlayerStats) -> Double] = [
            { $0.maxHP }, { $0.damage }, { $0.fireRate },
            { $0.moveSpeed }, { $0.magnetRadius },
        ]
        for playerClass in PlayerClass.allCases {
            let mine = playerClass.startingStats
            var wins = 0
            var losses = 0
            for category in categories {
                let values = PlayerClass.allCases.map { category($0.startingStats) }
                if category(mine) == values.max() { wins += 1 }
                if category(mine) == values.min() { losses += 1 }
            }
            check(wins >= 1 && losses >= 1,
                  "\(playerClass.displayName) wint \(wins) en verliest \(losses) categorieen")
        }

        // Kettingbliksem: max 3 treffers, schade neemt af per sprong
        check(PlayerClass.tovenaar.maxTargetsPerAttack == 3,
              "kettingbliksem raakt max 3 vijanden")
        let chain0 = PlayerClass.tovenaar.damage(forHitIndex: 0, stats: tovenaar)
        let chain1 = PlayerClass.tovenaar.damage(forHitIndex: 1, stats: tovenaar)
        let chain2 = PlayerClass.tovenaar.damage(forHitIndex: 2, stats: tovenaar)
        check(chain0 > chain1 && chain1 > chain2 && chain2 > 0,
              "kettingschade neemt af per sprong (\(chain0)/\(chain1)/\(chain2))")
        check(approx(chain1, chain0 * 0.3, tolerance: 0.0001)
              && approx(chain2, chain0 * 0.15, tolerance: 0.0001),
              "ketting is 100%/30%/15%")

        // Doorboring: max 3 treffers, schade neemt af
        check(PlayerClass.jager.maxTargetsPerAttack == 3,
              "pijl doorboort max 3 vijanden")
        let pierce0 = PlayerClass.jager.damage(forHitIndex: 0, stats: jager)
        let pierce1 = PlayerClass.jager.damage(forHitIndex: 1, stats: jager)
        let pierce2 = PlayerClass.jager.damage(forHitIndex: 2, stats: jager)
        check(pierce0 > pierce1 && pierce1 > pierce2 && pierce2 > 0,
              "doorboringsschade neemt af per treffer (\(pierce0)/\(pierce1)/\(pierce2))")
        check(PlayerClass.ridder.maxTargetsPerAttack == 1
              && approx(PlayerClass.ridder.damage(forHitIndex: 0, stats: ridder),
                        ridder.damage, tolerance: 0.0001),
              "ridder-vuurbal raakt 1 vijand voor volle schade")

        // DPS-bandbreedte bij start: groeps-DPS binnen ±35% van
        // elkaar; single-target mag ruimer (tot 60%) omdat ketting
        // en doorboring in de praktijk extra raken en de sim liet
        // zien dat gelijke single-DPS ze veel te sterk maakt.
        let singleDPS = PlayerClass.allCases.map { $0.singleTargetDPS }
        let groupDPS = PlayerClass.allCases.map { $0.groupDPS }
        check(singleDPS.max()! <= singleDPS.min()! * 1.6,
              "single-target DPS binnen 60%: \(singleDPS)")
        check(groupDPS.max()! <= groupDPS.min()! * 1.35,
              "groeps-DPS binnen 35%: \(groupDPS)")
        // Ridder blijft de baseline van de balans-simulatie.
        check(approx(PlayerClass.ridder.singleTargetDPS, 28.0, tolerance: 0.0001),
              "ridder-DPS blijft 28 (baseline)")

        // Loot/upgrades stapelen op elke klasse hetzelfde.
        for playerClass in PlayerClass.allCases {
            var s = playerClass.startingStats
            let before = s.damage
            LootTable.apply(LootItem(name: "Test", rarity: .blauw,
                                     stat: .schade, bonus: 10), to: &s)
            Upgrade.extraProjectiel.apply(to: &s)
            check(approx(s.damage, before + 10, tolerance: 0.0001)
                  && s.projectileCount == 2,
                  "loot + extra projectiel werken voor \(playerClass.displayName)")
        }
        check(Upgrade.extraProjectiel.title(for: .tovenaar)
              .contains("kettingbliksem")
              && Upgrade.extraProjectiel.title(for: .jager).contains("pijl"),
              "extra-projectiel-upgrade heet per klasse anders")

        if failures == 0 {
            print("ALLE TESTS GROEN")
            exit(0)
        } else {
            print("\(failures) TEST(S) ROOD")
            exit(1)
        }
    }
}
