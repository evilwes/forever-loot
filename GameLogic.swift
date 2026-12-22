import Foundation

// Forever Loot — pure spelregels.
// Geen SpriteKit/AppKit hier: alles is deterministisch testbaar
// (zie LogicTests.swift). De scene in main.swift tekent alleen.

// MARK: - Willekeur (injecteerbaar, zodat tests deterministisch zijn)

/// Simpele, snelle RNG (SplitMix64). Vaste seed = vaste uitkomst.
struct SeededRNG: RandomNumberGenerator {
    private var state: UInt64

    init(seed: UInt64) {
        state = seed
    }

    mutating func next() -> UInt64 {
        state &+= 0x9E3779B97F4A7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9
        z = (z ^ (z >> 27)) &* 0x94D049BB133111EB
        return z ^ (z >> 31)
    }
}

extension SeededRNG {
    /// Willekeurig getal in [0, 1).
    mutating func nextUnit() -> Double {
        return Double(next() >> 11) / Double(1 << 53)
    }

    /// Willekeurige index in 0..<count.
    mutating func nextIndex(count: Int) -> Int {
        precondition(count > 0)
        return Int(next() % UInt64(count))
    }

    /// Willekeurig element uit een niet-lege array.
    mutating func pick<T>(_ items: [T]) -> T {
        precondition(!items.isEmpty)
        return items[nextIndex(count: items.count)]
    }
}

// MARK: - Speler-stats

struct PlayerStats {
    var maxHP: Double = 100
    var hp: Double = 100
    var damage: Double = 14          // schade per vuurbal
    var fireRate: Double = 2.0       // schoten per seconde
    var moveSpeed: Double = 210      // punten per seconde
    var magnetRadius: Double = 90    // XP/goud/loot aantrekken binnen deze straal
    var projectileCount: Int = 1     // aantal vuurballen per schot

    var isAlive: Bool { hp > 0 }

    mutating func heal(_ amount: Double) {
        hp = min(maxHP, hp + amount)
    }

    mutating func takeDamage(_ amount: Double) {
        hp = max(0, hp - amount)
    }

    /// Bovengrenzen zodat loot/upgrades niet eindeloos stapelen.
    mutating func applyCaps() {
        fireRate = min(fireRate, 8.0)
        moveSpeed = min(moveSpeed, 340.0)
        magnetRadius = min(magnetRadius, 320.0)
    }
}

// MARK: - Klassen

/// Hoe een klasse aanvalt. De scene tekent het gedrag; de getallen
/// (sprongen, doorboring, schade-afname) staan hier zodat tests ze
/// kunnen controleren.
enum AttackKind {
    case vuurbal        // Ridder: projectiel naar dichtstbijzijnde vijand
    case kettingbliksem // Tovenaar: springt over naar vijanden in de buurt
    case doorborendePijl // Jager: pijl gaat door vijanden heen
}

/// De drie speelbare klassen (v1.1, gekozen door Wesley).
/// Loot en upgrades werken voor alle klassen hetzelfde en stapelen
/// bovenop deze start-stats. Balans-doel: geen klasse is in alles de
/// beste; DPS tegen 1 doel en tegen een groep ligt bij de start
/// binnen ±35% van elkaar (zie LogicTests en docs/balans.md).
enum PlayerClass: String, CaseIterable {
    case ridder
    case tovenaar
    case jager

    var displayName: String {
        switch self {
        case .ridder: return "Ridder"
        case .tovenaar: return "Tovenaar"
        case .jager: return "Jager"
        }
    }

    var shortDescription: String {
        switch self {
        case .ridder: return "Stevig en gebalanceerd, vuurballen"
        case .tovenaar: return "Weinig HP, kettingbliksem springt over"
        case .jager: return "Snelste benen, pijlen boren door"
        }
    }

    var attackKind: AttackKind {
        switch self {
        case .ridder: return .vuurbal
        case .tovenaar: return .kettingbliksem
        case .jager: return .doorborendePijl
        }
    }

    /// Naam van de aanval, voor HUD en upgrades.
    var attackName: String {
        switch self {
        case .ridder: return "vuurbal"
        case .tovenaar: return "kettingbliksem"
        case .jager: return "pijl"
        }
    }

    /// Start-stats van deze klasse. Ridder = de oude baseline waar de
    /// balans-simulatie op is afgesteld; de andere twee wijken af.
    var startingStats: PlayerStats {
        switch self {
        case .ridder:
            return PlayerStats(maxHP: 100, hp: 100, damage: 14,
                               fireRate: 2.0, moveSpeed: 210,
                               magnetRadius: 90, projectileCount: 1)
        case .tovenaar:
            // Minder HP, trager vuren, harder per treffer, grotere
            // magneet als startbonus (loot is zijn overleving).
            return PlayerStats(maxHP: 70, hp: 70, damage: 19,
                               fireRate: 0.95, moveSpeed: 195,
                               magnetRadius: 105, projectileCount: 1)
        case .jager:
            // Snelste beweging, snel vuren, lichtere pijlen.
            return PlayerStats(maxHP: 80, hp: 80, damage: 7.5,
                               fireRate: 2.55, moveSpeed: 230,
                               magnetRadius: 90, projectileCount: 1)
        }
    }

    /// Maximaal aantal vijanden dat één aanval raakt (1 + extra's).
    /// Ridder raakt er per vuurbal 1; extra projectielen zijn extra
    /// vuurballen. Tovenaar/Jager raken er per aanval tot 3.
    var maxTargetsPerAttack: Int {
        switch self {
        case .ridder: return 1
        case .tovenaar: return 3   // 1 treffer + 2 sprongen
        case .jager: return 3      // doorboort tot 3 vijanden
        }
    }

    /// Schade-multiplier voor de n-de treffer van één aanval
    /// (0 = eerste). Ketting en doorboring nemen af per treffer,
    /// zodat groeps-DPS niet ontploft.
    func damageMultiplier(forHitIndex index: Int) -> Double {
        switch self {
        case .ridder:
            return 1.0
        case .tovenaar:
            // 100% / 30% / 15% (steile afname: de ketting mist nooit,
            // dus milde afname maakte de Tovenaar in de sim veel te
            // sterk door XP/loot-sneeuwbal; zie docs/balans.md)
            if index <= 0 { return 1.0 }
            if index == 1 { return 0.3 }
            return 0.15
        case .jager:
            // 100% / 35% / 15% (pijlen vuren sneller en de Jager
            // loopt het hardst; steile afname houdt groeps-DPS en
            // de sneeuwbal in toom, zie docs/balans.md)
            if index <= 0 { return 1.0 }
            if index == 1 { return 0.35 }
            return 0.15
        }
    }

    /// Schade van de n-de treffer, gegeven de huidige stats.
    func damage(forHitIndex index: Int, stats: PlayerStats) -> Double {
        return stats.damage * damageMultiplier(forHitIndex: index)
    }

    /// DPS tegen één doelwit bij de start-stats (1 projectiel).
    var singleTargetDPS: Double {
        let stats = startingStats
        return stats.damage * stats.fireRate
    }

    /// DPS tegen een groep als elke aanval het maximum aantal
    /// vijanden raakt (1 projectiel, start-stats).
    var groupDPS: Double {
        let stats = startingStats
        var totalMultiplier = 0.0
        for index in 0..<maxTargetsPerAttack {
            totalMultiplier += damageMultiplier(forHitIndex: index)
        }
        return stats.damage * totalMultiplier * stats.fireRate
    }
}

// MARK: - Vijanden

enum EnemyKind: String, CaseIterable {
    case slijm
    case skelet
    case ork
    case elite

    var displayName: String {
        switch self {
        case .slijm: return "Slijm"
        case .skelet: return "Skelet"
        case .ork: return "Ork"
        case .elite: return "Elite-baas"
        }
    }

    /// Basiswaarden op t=0; WaveScaling schaalt ze met de tijd.
    var baseHP: Double {
        switch self {
        case .slijm: return 18
        case .skelet: return 30
        case .ork: return 70
        case .elite: return 340
        }
    }

    var baseSpeed: Double {
        switch self {
        case .slijm: return 62
        case .skelet: return 88
        case .ork: return 55
        case .elite: return 48
        }
    }

    /// Schade per seconde als de vijand de speler raakt.
    var contactDPS: Double {
        switch self {
        case .slijm: return 8
        case .skelet: return 12
        case .ork: return 20
        case .elite: return 35
        }
    }

    var xpValue: Int {
        switch self {
        case .slijm: return 1
        case .skelet: return 2
        case .ork: return 4
        case .elite: return 40
        }
    }

    var goldValue: Int {
        switch self {
        case .slijm: return 1
        case .skelet: return 2
        case .ork: return 5
        case .elite: return 100
        }
    }

    /// Kans dat deze vijand een loot-item dropt (0...1).
    var lootChance: Double {
        switch self {
        case .slijm: return 0.021
        case .skelet: return 0.035
        case .ork: return 0.07
        case .elite: return 1.0   // elite dropt altijd loot
        }
    }

    /// Halve breedte/hoogte van de sprite, voor botsingen.
    var radius: Double {
        switch self {
        case .slijm: return 14
        case .skelet: return 15
        case .ork: return 20
        case .elite: return 36
        }
    }
}

// MARK: - Golf- en spawn-scaling

enum WaveScaling {
    /// Seconden tussen twee spawns; wordt steeds korter, met een vloer.
    static func spawnInterval(atTime t: Double) -> Double {
        return max(0.75, 1.7 - t * 0.005)
    }

    /// Hoeveel vijanden er per spawn tegelijk komen.
    static func spawnBatchSize(atTime t: Double) -> Int {
        return min(5, 1 + Int(t / 90.0))
    }

    /// HP-vermenigvuldiger: +6% per 10 seconden, samengesteld, plus
    /// extra +14% per minuut na 5 minuten zodat niemand onsterfelijk
    /// wordt door loot-sneeuwbal (balans-simulatie 2026-12-22).
    static func hpMultiplier(atTime t: Double) -> Double {
        let late = pow(1.14, max(0.0, t - 300.0) / 60.0)
        return pow(1.06, t / 10.0) * late
    }

    /// Snelheidsvermenigvuldiger, begrensd zodat het eerlijk blijft.
    static func speedMultiplier(atTime t: Double) -> Double {
        return min(1.6, 1.0 + t * 0.002)
    }

    /// Welk vijandtype spawnt er op tijd t? Orks en skeletten komen
    /// geleidelijk vaker voor. Elite spawnt apart (elke 60s).
    static func rollEnemyKind(atTime t: Double, rng: inout SeededRNG) -> EnemyKind {
        let orkChance = min(0.30, max(0.0, (t - 60.0) / 600.0))
        let skeletChance = min(0.45, 0.15 + t / 400.0)
        let roll = rng.nextUnit()
        if roll < orkChance { return .ork }
        if roll < orkChance + skeletChance { return .skelet }
        return .slijm
    }

    /// Elke 60 seconden een elite. Geeft true als er op tijd t (net)
    /// een elite moet spawnen, gegeven de vorige elite-tijd.
    static func eliteDue(atTime t: Double, lastEliteTime: Double) -> Bool {
        return t >= 60.0 && t - lastEliteTime >= 60.0
    }
}

// MARK: - XP en levels

enum XPCurve {
    /// XP nodig om van `level` naar level+1 te gaan.
    static func xpNeeded(forLevel level: Int) -> Int {
        precondition(level >= 1)
        return 5 + (level - 1) * 4 + (level - 1) * (level - 1)
    }
}

struct LevelProgress {
    private(set) var level: Int = 1
    private(set) var xp: Int = 0

    var xpForNextLevel: Int { XPCurve.xpNeeded(forLevel: level) }
    var fraction: Double { Double(xp) / Double(xpForNextLevel) }

    /// Voeg XP toe; geeft het aantal level-ups terug (kan >1 zijn).
    @discardableResult
    mutating func addXP(_ amount: Int) -> Int {
        xp += amount
        var ups = 0
        while xp >= xpForNextLevel {
            xp -= xpForNextLevel
            level += 1
            ups += 1
        }
        return ups
    }
}

// MARK: - Loot

enum Rarity: Int, CaseIterable, Comparable {
    case grijs = 0
    case wit = 1
    case groen = 2
    case blauw = 3
    case paars = 4
    case oranje = 5

    static func < (lhs: Rarity, rhs: Rarity) -> Bool {
        return lhs.rawValue < rhs.rawValue
    }

    var displayName: String {
        switch self {
        case .grijs: return "Grijs"
        case .wit: return "Wit"
        case .groen: return "Groen"
        case .blauw: return "Blauw"
        case .paars: return "Paars"
        case .oranje: return "Oranje"
        }
    }

    /// Dropgewicht in procenten; alle gewichten samen = 100.
    var dropWeight: Double {
        switch self {
        case .grijs: return 40.0
        case .wit: return 30.0
        case .groen: return 18.0
        case .blauw: return 8.0
        case .paars: return 3.0
        case .oranje: return 1.0
        }
    }

    /// Hoe sterk de stat-bonus is vergeleken met grijs (=1).
    var statMultiplier: Double {
        switch self {
        case .grijs: return 1.0
        case .wit: return 1.8
        case .groen: return 3.0
        case .blauw: return 5.0
        case .paars: return 8.0
        case .oranje: return 14.0
        }
    }
}

enum StatKind: CaseIterable {
    case schade
    case vuursnelheid
    case snelheid
    case maxHP
    case magneet

    var displayName: String {
        switch self {
        case .schade: return "schade"
        case .vuursnelheid: return "vuursnelheid"
        case .snelheid: return "loopsnelheid"
        case .maxHP: return "max HP"
        case .magneet: return "magneet"
        }
    }

    /// Basisbonus voor een grijs item; zeldzamere items vermenigvuldigen dit.
    var baseBonus: Double {
        switch self {
        case .schade: return 2.0
        case .vuursnelheid: return 0.15
        case .snelheid: return 8.0
        case .maxHP: return 10.0
        case .magneet: return 15.0
        }
    }
}

struct LootItem {
    let name: String
    let rarity: Rarity
    let stat: StatKind
    let bonus: Double

    var summary: String {
        let rounded = (bonus * 100).rounded() / 100
        let valueText = rounded == rounded.rounded()
            ? String(Int(rounded))
            : String(format: "%.2f", rounded)
        return "\(name)  (+\(valueText) \(stat.displayName))"
    }
}

enum LootTable {
    static var totalWeight: Double {
        Rarity.allCases.reduce(0) { $0 + $1.dropWeight }
    }

    /// Rol een zeldzaamheid volgens de gewichten.
    /// `luck` (0...1) verschuift de rol richting zeldzamer (elite-drops).
    static func rollRarity(rng: inout SeededRNG, luck: Double = 0) -> Rarity {
        var roll = rng.nextUnit() * totalWeight
        roll *= (1.0 - min(0.9, max(0.0, luck)))
        // Van zeldzaam naar gewoon door de tabel lopen, zodat luck
        // (een kleinere rol) vaker in de zeldzame bakken landt.
        for rarity in Rarity.allCases.reversed() {
            if roll < rarity.dropWeight {
                return rarity
            }
            roll -= rarity.dropWeight
        }
        return .grijs
    }

    private static let prefixes = [
        "Zwaard", "Bijl", "Staf", "Boog", "Dolk", "Hamer",
        "Schild", "Helm", "Mantel", "Laarzen", "Ring", "Amulet",
        "Knots", "Speer", "Kruisboog", "Toverstok",
    ]

    private static let suffixes = [
        "van de Eeuwige Vlam", "van de Verloren Koning", "van het Diepe Woud",
        "van de Bloedmaan", "van de Storm", "van het Gouden Hart",
        "van de Schaduw", "van de Dageraad", "van de IJzeren Vuist",
        "van de Fluisterende Wind", "van het Vergeten Rijk", "van de Sterren",
        "van de Draak", "van de Nachtwacht", "van het Eeuwige Loot",
    ]

    private static let legendaryNames = [
        "Vlammenzwaard van de Eerste Ridder",
        "Hart van de Eeuwige Draak",
        "Kroon van het Verloren Rijk",
        "Bliksemhamer van de Stormgod",
        "Zielenvanger van de Nacht",
    ]

    /// Maak een compleet item: zeldzaamheid, naam, stat en bonus.
    /// `luck` maakt zeldzamere drops waarschijnlijker (elite = 0.7).
    static func rollItem(rng: inout SeededRNG, luck: Double = 0) -> LootItem {
        let rarity = rollRarity(rng: &rng, luck: luck)
        let stat = rng.pick(StatKind.allCases)
        let bonus = stat.baseBonus * rarity.statMultiplier
        let name: String
        if rarity == .oranje {
            name = rng.pick(legendaryNames)
        } else {
            name = "\(rng.pick(prefixes)) \(rng.pick(suffixes))"
        }
        return LootItem(name: name, rarity: rarity, stat: stat, bonus: bonus)
    }

    /// Pas de bonus van een item direct toe op de speler-stats.
    static func apply(_ item: LootItem, to stats: inout PlayerStats) {
        switch item.stat {
        case .schade:
            stats.damage += item.bonus
        case .vuursnelheid:
            stats.fireRate += item.bonus
        case .snelheid:
            stats.moveSpeed += item.bonus
        case .maxHP:
            stats.maxHP += item.bonus
            stats.heal(item.bonus)
        case .magneet:
            stats.magnetRadius += item.bonus
        }
        stats.applyCaps()
    }
}

// MARK: - Level-up upgrades

enum Upgrade: CaseIterable {
    case schade
    case vuursnelheid
    case snelheid
    case maxHP
    case magneet
    case extraProjectiel

    var title: String {
        switch self {
        case .schade: return "+25% schade"
        case .vuursnelheid: return "+20% vuursnelheid"
        case .snelheid: return "+12% loopsnelheid"
        case .maxHP: return "+25 max HP en genees 25"
        case .magneet: return "+60 magneetstraal"
        case .extraProjectiel: return "+1 vuurbal per schot"
        }
    }

    /// Titel afgestemd op de klasse (extra projectiel betekent per
    /// klasse iets anders: vuurbal, extra ketting of extra pijl).
    func title(for playerClass: PlayerClass) -> String {
        if self == .extraProjectiel {
            switch playerClass {
            case .ridder: return "+1 vuurbal per schot"
            case .tovenaar: return "+1 kettingbliksem per schot"
            case .jager: return "+1 pijl per schot"
            }
        }
        return title
    }

    func apply(to stats: inout PlayerStats) {
        switch self {
        case .schade:
            stats.damage *= 1.25
        case .vuursnelheid:
            stats.fireRate *= 1.20
        case .snelheid:
            stats.moveSpeed *= 1.12
        case .maxHP:
            stats.maxHP += 25
            stats.heal(25)
        case .magneet:
            stats.magnetRadius += 60
        case .extraProjectiel:
            stats.projectileCount = min(6, stats.projectileCount + 1)
        }
        stats.applyCaps()
    }

    /// Kies 3 verschillende upgrades voor het level-up-scherm.
    static func rollChoices(rng: inout SeededRNG) -> [Upgrade] {
        var pool = Upgrade.allCases
        var choices: [Upgrade] = []
        for _ in 0..<3 {
            let index = rng.nextIndex(count: pool.count)
            choices.append(pool.remove(at: index))
        }
        return choices
    }
}

// MARK: - Schade

enum Combat {
    /// Schade van één vuurbal op een vijand (nu 1-op-1, apart gehouden
    /// zodat crits/armor later op één plek kunnen).
    static func projectileDamage(stats: PlayerStats) -> Double {
        return stats.damage
    }

    /// Contactschade over een tijdsinterval.
    static func contactDamage(kind: EnemyKind, dt: Double) -> Double {
        return kind.contactDPS * dt
    }

    /// Plafond op totale contactschade per seconde, hoe veel vijanden
    /// er ook tegelijk raken. Zonder plafond smelt de speler in <1s
    /// als hij omsingeld raakt (balans-simulatie 2026-12-22).
    static let maxContactDPS: Double = 34.0

    static func totalContactDamage(dpsSum: Double, dt: Double) -> Double {
        return min(dpsSum, maxContactDPS) * dt
    }
}
