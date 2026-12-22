import AppKit
import Foundation
import SpriteKit

// Forever Loot — 8-bit arena-survival voor Wesley. Klassen: Ridder, Tovenaar, Jager.
// Alle spelregels zitten in GameLogic.swift; deze scene tekent alleen
// pixelblokjes en vertaalt toetsen naar beweging.

let arenaWidth: CGFloat = 960
let arenaHeight: CGFloat = 640

// MARK: - Kleuren per zeldzaamheid (WoW-stijl)

func rarityColor(_ rarity: Rarity) -> SKColor {
    switch rarity {
    case .grijs: return SKColor(red: 0.62, green: 0.62, blue: 0.62, alpha: 1)
    case .wit: return SKColor(red: 1.0, green: 1.0, blue: 1.0, alpha: 1)
    case .groen: return SKColor(red: 0.12, green: 1.0, blue: 0.0, alpha: 1)
    case .blauw: return SKColor(red: 0.0, green: 0.44, blue: 0.87, alpha: 1)
    case .paars: return SKColor(red: 0.64, green: 0.21, blue: 0.93, alpha: 1)
    case .oranje: return SKColor(red: 1.0, green: 0.5, blue: 0.0, alpha: 1)
    }
}

// MARK: - Pixel-sprites uit blokjes

/// Bouw een sprite uit een string-patroon: elk teken is een pixel,
/// '.' is leeg. `palette` vertaalt tekens naar kleuren.
func pixelSprite(pattern: [String], palette: [Character: SKColor],
                 pixelSize: CGFloat) -> SKNode {
    let container = SKNode()
    let rows = pattern.count
    let cols = pattern.map { $0.count }.max() ?? 0
    for (rowIndex, row) in pattern.enumerated() {
        for (colIndex, ch) in row.enumerated() {
            guard ch != ".", let color = palette[ch] else { continue }
            let block = SKSpriteNode(color: color,
                                     size: CGSize(width: pixelSize, height: pixelSize))
            block.position = CGPoint(
                x: (CGFloat(colIndex) - CGFloat(cols - 1) / 2.0) * pixelSize,
                y: (CGFloat(rows - 1 - rowIndex) - CGFloat(rows - 1) / 2.0) * pixelSize)
            container.addChild(block)
        }
    }
    return container
}

func knightSprite() -> SKNode {
    // Riddertje: zilveren helm met rode pluim, blauw harnas, gouden zwaard.
    let pattern = [
        "....RR....",
        "...SSSS...",
        "..SSSSSS..",
        "..SFFFFS..",
        "..SFEFES..",
        "...SSSS...",
        ".BBBBBBBBG",
        ".BBBBBBBBG",
        ".BB.BB..G.",
        ".BB.BB....",
        ".DD..DD...",
        ".DD..DD...",
    ]
    let palette: [Character: SKColor] = [
        "R": SKColor(red: 0.9, green: 0.15, blue: 0.15, alpha: 1),
        "S": SKColor(red: 0.85, green: 0.87, blue: 0.92, alpha: 1),
        "F": SKColor(red: 0.96, green: 0.76, blue: 0.55, alpha: 1),
        "E": SKColor(red: 0.1, green: 0.1, blue: 0.15, alpha: 1),
        "B": SKColor(red: 0.15, green: 0.35, blue: 0.85, alpha: 1),
        "G": SKColor(red: 1.0, green: 0.8, blue: 0.1, alpha: 1),
        "D": SKColor(red: 0.25, green: 0.2, blue: 0.35, alpha: 1),
    ]
    return pixelSprite(pattern: pattern, palette: palette, pixelSize: 3.2)
}

func wizardSprite() -> SKNode {
    // Tovenaar: paarse puntmuts en gewaad, grijze baard, staf met kristal.
    let pattern = [
        "....PP..C.",
        "...PPP..C.",
        "..PPPPP.W.",
        ".PPPPPPP..",
        "..SFFFFS..",
        "..SFEFES..",
        "...GGGG...",
        ".PPGGGGPP.",
        ".PPPPPPPP.",
        ".PP.PP.PP.",
        ".PP....PP.",
        ".DD....DD.",
    ]
    let palette: [Character: SKColor] = [
        "P": SKColor(red: 0.45, green: 0.2, blue: 0.8, alpha: 1),
        "S": SKColor(red: 0.3, green: 0.15, blue: 0.55, alpha: 1),
        "F": SKColor(red: 0.96, green: 0.76, blue: 0.55, alpha: 1),
        "E": SKColor(red: 0.1, green: 0.1, blue: 0.15, alpha: 1),
        "G": SKColor(red: 0.85, green: 0.85, blue: 0.88, alpha: 1),
        "C": SKColor(red: 0.4, green: 0.9, blue: 1.0, alpha: 1),
        "W": SKColor(red: 0.45, green: 0.28, blue: 0.1, alpha: 1),
        "D": SKColor(red: 0.2, green: 0.12, blue: 0.3, alpha: 1),
    ]
    return pixelSprite(pattern: pattern, palette: palette, pixelSize: 3.2)
}

func hunterSprite() -> SKNode {
    // Jager: groene kap en mantel, boog in de hand.
    let pattern = [
        "...GGGG...",
        "..GGGGGG..",
        "..GFFFFG..",
        "..GFEFEG..",
        "...FFFF...",
        ".GGGGGGG.B",
        ".GGGGGGG.B",
        ".GG.GG...B",
        ".GG.GG....",
        ".DD..DD...",
        ".DD..DD...",
        "..........",
    ]
    let palette: [Character: SKColor] = [
        "G": SKColor(red: 0.15, green: 0.5, blue: 0.25, alpha: 1),
        "F": SKColor(red: 0.96, green: 0.76, blue: 0.55, alpha: 1),
        "E": SKColor(red: 0.1, green: 0.1, blue: 0.15, alpha: 1),
        "B": SKColor(red: 0.55, green: 0.35, blue: 0.15, alpha: 1),
        "D": SKColor(red: 0.3, green: 0.22, blue: 0.12, alpha: 1),
    ]
    return pixelSprite(pattern: pattern, palette: palette, pixelSize: 3.2)
}

func playerSprite(for playerClass: PlayerClass) -> SKNode {
    switch playerClass {
    case .ridder: return knightSprite()
    case .tovenaar: return wizardSprite()
    case .jager: return hunterSprite()
    }
}

func enemySprite(kind: EnemyKind) -> SKNode {
    switch kind {
    case .slijm:
        let pattern = [
            "..GGGG..",
            ".GGGGGG.",
            "GGGGGGGG",
            "GWEGGEWG",
            "GGGGGGGG",
            ".GGGGGG.",
        ]
        let palette: [Character: SKColor] = [
            "G": SKColor(red: 0.25, green: 0.85, blue: 0.3, alpha: 1),
            "W": SKColor.white,
            "E": SKColor(red: 0.05, green: 0.2, blue: 0.05, alpha: 1),
        ]
        return pixelSprite(pattern: pattern, palette: palette, pixelSize: 3.6)
    case .skelet:
        let pattern = [
            ".WWWWWW.",
            "WWWWWWWW",
            "WEEWWEEW",
            "WWWWWWWW",
            ".W.WW.W.",
            "..WWWW..",
            ".WWWWWW.",
            "W.W..W.W",
            ".W....W.",
        ]
        let palette: [Character: SKColor] = [
            "W": SKColor(red: 0.92, green: 0.9, blue: 0.82, alpha: 1),
            "E": SKColor(red: 0.05, green: 0.05, blue: 0.1, alpha: 1),
        ]
        return pixelSprite(pattern: pattern, palette: palette, pixelSize: 3.4)
    case .ork:
        let pattern = [
            ".GGGGGGGG.",
            "GGGGGGGGGG",
            "GEEGGGGEEG",
            "GGGGGGGGGG",
            "GGWGGGGWGG",
            ".GGGGGGGG.",
            "BBBBBBBBBB",
            "BBBBBBBBBB",
            ".BB....BB.",
            ".BB....BB.",
        ]
        let palette: [Character: SKColor] = [
            "G": SKColor(red: 0.3, green: 0.55, blue: 0.2, alpha: 1),
            "E": SKColor(red: 0.8, green: 0.1, blue: 0.1, alpha: 1),
            "W": SKColor.white,
            "B": SKColor(red: 0.4, green: 0.25, blue: 0.12, alpha: 1),
        ]
        return pixelSprite(pattern: pattern, palette: palette, pixelSize: 4.0)
    case .elite:
        // Grote draak-achtige baas: paars met oranje ogen en hoorns.
        let pattern = [
            "H..........H",
            "HH..PPPP..HH",
            ".HPPPPPPPPH.",
            "..PPPPPPPP..",
            "..PEPPPPEP..",
            "..PPPPPPPP..",
            "...PWWWWP...",
            "..PPPPPPPP..",
            ".PPPPPPPPPP.",
            "PP.PPPPPP.PP",
            "PP.PP..PP.PP",
            "....P..P....",
        ]
        let palette: [Character: SKColor] = [
            "H": SKColor(red: 0.9, green: 0.85, blue: 0.7, alpha: 1),
            "P": SKColor(red: 0.5, green: 0.18, blue: 0.75, alpha: 1),
            "E": SKColor(red: 1.0, green: 0.55, blue: 0.0, alpha: 1),
            "W": SKColor.white,
        ]
        return pixelSprite(pattern: pattern, palette: palette, pixelSize: 6.0)
    }
}

// MARK: - Entiteiten in de scene

final class EnemyEntity {
    let kind: EnemyKind
    var hp: Double
    let maxHP: Double
    let speed: Double
    let node: SKNode
    var hpBar: SKSpriteNode?

    init(kind: EnemyKind, hp: Double, speed: Double, node: SKNode) {
        self.kind = kind
        self.hp = hp
        self.maxHP = hp
        self.speed = speed
        self.node = node
    }
}

final class ProjectileEntity {
    let node: SKNode
    var velocity: CGPoint
    var life: Double = 1.6
    /// Hoeveel vijanden dit projectiel nog mag raken (Jager: 3).
    var hitsLeft: Int
    /// Hoeveel vijanden al geraakt zijn (voor schade-afname).
    var hitCount: Int = 0
    /// Al geraakte vijanden, zodat doorboring niemand dubbel raakt.
    var hitIDs: Set<ObjectIdentifier> = []

    init(node: SKNode, velocity: CGPoint, hitsLeft: Int = 1) {
        self.node = node
        self.velocity = velocity
        self.hitsLeft = hitsLeft
    }
}

enum PickupKind {
    case xp(Int)
    case gold(Int)
    case loot(LootItem)
}

final class PickupEntity {
    let kind: PickupKind
    let node: SKNode

    init(kind: PickupKind, node: SKNode) {
        self.kind = kind
        self.node = node
    }
}

enum GameState {
    case start
    case playing
    case paused
    case levelUp
    case gameOver
}

// MARK: - Scene

final class GameScene: SKScene {
    private var state: GameState = .start
    private var rng = SeededRNG(seed: UInt64(Date().timeIntervalSince1970 * 1000))

    /// Gekozen klasse; laatst gekozen wordt onthouden.
    private var selectedClass: PlayerClass =
        PlayerClass(rawValue: UserDefaults.standard.string(
            forKey: "foreverloot.playerClass") ?? "") ?? .ridder
    private var stats = PlayerStats()
    private var progress = LevelProgress()
    private var playerNode: SKNode!
    private var keysDown: Set<UInt16> = []

    private var enemies: [EnemyEntity] = []
    private var projectiles: [ProjectileEntity] = []
    private var pickups: [PickupEntity] = []

    private var elapsed: Double = 0
    private var lastUpdateTime: TimeInterval = 0
    private var spawnTimer: Double = 0
    private var fireTimer: Double = 0
    private var lastEliteTime: Double = 0
    private var kills: Int = 0
    private var gold: Int = 0
    private var bestLoot: LootItem?
    private var pendingLevelUps: Int = 0
    private var currentChoices: [Upgrade] = []
    private var combo: Int = 0
    private var comboTimer: Double = 0
    private var bestCombo: Int = 0
    private var lowHPNode: SKShapeNode!
    private var flashNode: SKSpriteNode!
    private var comboLabel: SKLabelNode!

    // HUD
    private var hpBarFill: SKSpriteNode!
    private var hpLabel: SKLabelNode!
    private var xpBarFill: SKSpriteNode!
    private var levelLabel: SKLabelNode!
    private var timerLabel: SKLabelNode!
    private var killsLabel: SKLabelNode!
    private var goldLabel: SKLabelNode!
    private var statsLabel: SKLabelNode!
    private var toastLabel: SKLabelNode!
    private var overlayNode: SKNode?

    override func didMove(to view: SKView) {
        backgroundColor = SKColor(red: 0.07, green: 0.07, blue: 0.12, alpha: 1)
        stats = selectedClass.startingStats
        buildArena()
        buildPlayer()
        buildHUD()
        showStartScreen()
    }

    // MARK: Opbouw

    private func buildArena() {
        // Tegelpatroon: om en om iets lichtere tegels.
        let tile: CGFloat = 40
        let cols = Int(arenaWidth / tile)
        let rows = Int(arenaHeight / tile)
        for col in 0..<cols {
            for row in 0..<rows {
                if (col + row) % 2 == 0 { continue }
                let node = SKSpriteNode(
                    color: SKColor(red: 0.10, green: 0.10, blue: 0.16, alpha: 1),
                    size: CGSize(width: tile, height: tile))
                node.position = CGPoint(x: CGFloat(col) * tile + tile / 2,
                                        y: CGFloat(row) * tile + tile / 2)
                node.zPosition = -10
                addChild(node)
            }
        }
        // Rand
        let border = SKShapeNode(rect: CGRect(x: 2, y: 2,
                                              width: arenaWidth - 4,
                                              height: arenaHeight - 4))
        border.strokeColor = SKColor(red: 0.45, green: 0.35, blue: 0.15, alpha: 1)
        border.lineWidth = 4
        border.zPosition = -9
        addChild(border)
    }

    private func buildPlayer() {
        playerNode = playerSprite(for: selectedClass)
        playerNode.position = CGPoint(x: arenaWidth / 2, y: arenaHeight / 2)
        playerNode.zPosition = 10
        addChild(playerNode)
    }

    private func makeLabel(size: CGFloat, color: SKColor = .white) -> SKLabelNode {
        let label = SKLabelNode(fontNamed: "Menlo-Bold")
        label.fontSize = size
        label.fontColor = color
        label.zPosition = 100
        return label
    }

    private func buildHUD() {
        // HP-balk linksboven
        let hpBG = SKSpriteNode(color: SKColor(red: 0.25, green: 0.05, blue: 0.05, alpha: 0.9),
                                size: CGSize(width: 220, height: 18))
        hpBG.anchorPoint = CGPoint(x: 0, y: 0.5)
        hpBG.position = CGPoint(x: 16, y: arenaHeight - 28)
        hpBG.zPosition = 99
        addChild(hpBG)
        hpBarFill = SKSpriteNode(color: SKColor(red: 0.85, green: 0.15, blue: 0.15, alpha: 1),
                                 size: CGSize(width: 220, height: 18))
        hpBarFill.anchorPoint = CGPoint(x: 0, y: 0.5)
        hpBarFill.position = hpBG.position
        hpBarFill.zPosition = 100
        addChild(hpBarFill)
        hpLabel = makeLabel(size: 13)
        hpLabel.position = CGPoint(x: 126, y: arenaHeight - 33)
        hpLabel.horizontalAlignmentMode = .center
        addChild(hpLabel)

        // XP-balk onderaan, volle breedte
        let xpBG = SKSpriteNode(color: SKColor(red: 0.12, green: 0.12, blue: 0.3, alpha: 0.9),
                                size: CGSize(width: arenaWidth - 32, height: 12))
        xpBG.anchorPoint = CGPoint(x: 0, y: 0.5)
        xpBG.position = CGPoint(x: 16, y: 16)
        xpBG.zPosition = 99
        addChild(xpBG)
        xpBarFill = SKSpriteNode(color: SKColor(red: 0.35, green: 0.6, blue: 1.0, alpha: 1),
                                 size: CGSize(width: 1, height: 12))
        xpBarFill.anchorPoint = CGPoint(x: 0, y: 0.5)
        xpBarFill.position = xpBG.position
        xpBarFill.zPosition = 100
        addChild(xpBarFill)
        levelLabel = makeLabel(size: 14, color: SKColor(red: 0.6, green: 0.8, blue: 1.0, alpha: 1))
        levelLabel.position = CGPoint(x: arenaWidth / 2, y: 30)
        levelLabel.horizontalAlignmentMode = .center
        addChild(levelLabel)

        timerLabel = makeLabel(size: 20)
        timerLabel.position = CGPoint(x: arenaWidth / 2, y: arenaHeight - 36)
        timerLabel.horizontalAlignmentMode = .center
        addChild(timerLabel)

        killsLabel = makeLabel(size: 15)
        killsLabel.position = CGPoint(x: arenaWidth - 16, y: arenaHeight - 30)
        killsLabel.horizontalAlignmentMode = .right
        addChild(killsLabel)

        goldLabel = makeLabel(size: 15, color: SKColor(red: 1.0, green: 0.84, blue: 0.0, alpha: 1))
        goldLabel.position = CGPoint(x: arenaWidth - 16, y: arenaHeight - 54)
        goldLabel.horizontalAlignmentMode = .right
        addChild(goldLabel)

        statsLabel = makeLabel(size: 12, color: SKColor(red: 0.75, green: 0.75, blue: 0.8, alpha: 1))
        statsLabel.position = CGPoint(x: 16, y: arenaHeight - 54)
        statsLabel.horizontalAlignmentMode = .left
        addChild(statsLabel)

        toastLabel = makeLabel(size: 19)
        toastLabel.position = CGPoint(x: arenaWidth / 2, y: arenaHeight - 92)
        toastLabel.horizontalAlignmentMode = .center
        toastLabel.alpha = 0
        addChild(toastLabel)

        comboLabel = makeLabel(size: 16, color: SKColor(red: 1.0, green: 0.6, blue: 0.15, alpha: 1))
        comboLabel.position = CGPoint(x: arenaWidth / 2, y: arenaHeight - 64)
        comboLabel.horizontalAlignmentMode = .center
        comboLabel.alpha = 0
        addChild(comboLabel)

        // Rode rand als waarschuwing bij weinig HP.
        lowHPNode = SKShapeNode(rect: CGRect(x: 4, y: 4,
                                             width: arenaWidth - 8,
                                             height: arenaHeight - 8))
        lowHPNode.strokeColor = SKColor(red: 0.95, green: 0.1, blue: 0.1, alpha: 1)
        lowHPNode.lineWidth = 10
        lowHPNode.zPosition = 150
        lowHPNode.alpha = 0
        addChild(lowHPNode)

        // Volledig-scherm-flits bij elite-dood / oranje loot.
        flashNode = SKSpriteNode(color: SKColor(red: 1.0, green: 0.8, blue: 0.2, alpha: 1),
                                 size: CGSize(width: arenaWidth, height: arenaHeight))
        flashNode.position = CGPoint(x: arenaWidth / 2, y: arenaHeight / 2)
        flashNode.zPosition = 160
        flashNode.alpha = 0
        addChild(flashNode)

        // Toetsen loslaten + pauzeren als het venster focus verliest,
        // anders blijft de ridder doorlopen.
        NotificationCenter.default.addObserver(
            self, selector: #selector(appResignedActive),
            name: NSApplication.didResignActiveNotification, object: nil)

        updateHUD()
    }

    private func updateHUD() {
        let hpFraction = max(0, min(1, stats.hp / stats.maxHP))
        hpBarFill.size = CGSize(width: 220 * CGFloat(hpFraction), height: 18)
        hpLabel.text = "\(Int(ceil(stats.hp))) / \(Int(stats.maxHP)) HP"
        xpBarFill.size = CGSize(width: max(1, (arenaWidth - 32) * CGFloat(progress.fraction)),
                                height: 12)
        levelLabel.text = "Level \(progress.level)"
        let minutes = Int(elapsed) / 60
        let seconds = Int(elapsed) % 60
        timerLabel.text = String(format: "%d:%02d", minutes, seconds)
        killsLabel.text = "Kills: \(kills)"
        goldLabel.text = "Goud: \(gold)"
        statsLabel.text = String(format: "%@  •  Schade %.0f  •  %.1f schoten/s  •  %d %@",
                                 selectedClass.displayName, stats.damage,
                                 stats.fireRate, stats.projectileCount,
                                 selectedClass.attackName)
    }

    @objc private func appResignedActive() {
        keysDown.removeAll()
        if state == .playing {
            state = .paused
            showOverlay(lines: [
                ("PAUZE", 40, .white),
                ("Druk op P om verder te spelen", 18, .white),
            ])
        }
    }

    private func playSound(_ name: String, volume: Float = 0.35) {
        if let sound = NSSound(named: NSSound.Name(name))?.copy() as? NSSound {
            sound.volume = volume
            sound.play()
        }
    }

    private func screenFlash(color: SKColor) {
        flashNode.color = color
        flashNode.removeAllActions()
        flashNode.alpha = 0.35
        flashNode.run(SKAction.fadeOut(withDuration: 0.45))
    }

    /// Kleine 8-bit deeltjesexplosie op een plek.
    private func burst(at position: CGPoint, color: SKColor, count: Int = 14) {
        for _ in 0..<count {
            let spark = SKSpriteNode(color: color, size: CGSize(width: 6, height: 6))
            spark.position = position
            spark.zPosition = 60
            addChild(spark)
            let angle = CGFloat(rng.nextUnit()) * 2 * .pi
            let dist = 40 + CGFloat(rng.nextUnit()) * 90
            let move = SKAction.moveBy(x: cos(angle) * dist,
                                       y: sin(angle) * dist, duration: 0.55)
            move.timingMode = .easeOut
            spark.run(SKAction.sequence([
                SKAction.group([move, SKAction.fadeOut(withDuration: 0.55)]),
                SKAction.removeFromParent(),
            ]))
        }
    }

    private func showToast(_ text: String, color: SKColor) {
        toastLabel.text = text
        toastLabel.fontColor = color
        toastLabel.removeAllActions()
        toastLabel.alpha = 1
        toastLabel.position = CGPoint(x: arenaWidth / 2, y: arenaHeight - 92)
        let rise = SKAction.moveBy(x: 0, y: 26, duration: 2.2)
        let fade = SKAction.sequence([SKAction.wait(forDuration: 1.4),
                                      SKAction.fadeOut(withDuration: 0.8)])
        toastLabel.run(SKAction.group([rise, fade]))
    }

    // MARK: Schermen

    private func clearOverlay() {
        overlayNode?.removeFromParent()
        overlayNode = nil
    }

    private func showOverlay(lines: [(String, CGFloat, SKColor)]) {
        clearOverlay()
        let overlay = SKNode()
        overlay.zPosition = 200
        let shade = SKSpriteNode(color: SKColor(red: 0, green: 0, blue: 0, alpha: 0.72),
                                 size: CGSize(width: arenaWidth, height: arenaHeight))
        shade.position = CGPoint(x: arenaWidth / 2, y: arenaHeight / 2)
        overlay.addChild(shade)
        let totalHeight = lines.reduce(CGFloat(0)) { $0 + $1.1 + 10 }
        var y = arenaHeight / 2 + totalHeight / 2
        for (text, size, color) in lines {
            let label = makeLabel(size: size, color: color)
            label.text = text
            label.position = CGPoint(x: arenaWidth / 2, y: y)
            label.horizontalAlignmentMode = .center
            overlay.addChild(label)
            y -= size + 10
        }
        addChild(overlay)
        overlayNode = overlay
    }

    /// Highscore per klasse, zodat elke klasse zijn eigen record heeft.
    private func highscoreKey(_ suffix: String) -> String {
        return "foreverloot.\(selectedClass.rawValue).\(suffix)"
    }

    private func highscoreText() -> String? {
        let defaults = UserDefaults.standard
        let bestTime = defaults.double(forKey: highscoreKey("bestTime"))
        guard bestTime > 0 else { return nil }
        let bestKills = defaults.integer(forKey: highscoreKey("bestKills"))
        let bestLevel = defaults.integer(forKey: highscoreKey("bestLevel"))
        let m = Int(bestTime) / 60
        let sec = Int(bestTime) % 60
        return "Record (\(selectedClass.displayName)): \(m):\(String(format: "%02d", sec))  •  \(bestKills) kills  •  level \(bestLevel)"
    }

    private func saveHighscore() -> Bool {
        let defaults = UserDefaults.standard
        let isRecord = elapsed > defaults.double(forKey: highscoreKey("bestTime"))
        if isRecord {
            defaults.set(elapsed, forKey: highscoreKey("bestTime"))
            defaults.set(kills, forKey: highscoreKey("bestKills"))
            defaults.set(progress.level, forKey: highscoreKey("bestLevel"))
        }
        return isRecord
    }

    private func showStartScreen() {
        state = .start
        var lines: [(String, CGFloat, SKColor)] = [
            ("FOREVER LOOT", 52, SKColor(red: 1.0, green: 0.84, blue: 0.0, alpha: 1)),
            ("Overleef de golven. Verzamel loot. Word legendarisch.", 17, .white),
            ("", 8, .white),
            ("Kies je klasse met 1 / 2 / 3:", 17, .white),
        ]
        for (index, playerClass) in PlayerClass.allCases.enumerated() {
            let s = playerClass.startingStats
            let marker = playerClass == selectedClass ? "▶" : " "
            let color = playerClass == selectedClass
                ? SKColor(red: 0.4, green: 1.0, blue: 0.4, alpha: 1)
                : SKColor(red: 0.8, green: 0.8, blue: 0.85, alpha: 1)
            lines.append(("\(marker) [\(index + 1)] \(playerClass.displayName) — \(playerClass.shortDescription)",
                          18, color))
            lines.append((String(format: "      %d HP  •  schade %.0f  •  %.1f schoten/s  •  snelheid %.0f",
                                 Int(s.maxHP), s.damage, s.fireRate, s.moveSpeed),
                          14, color))
        }
        lines.append(("", 8, .white))
        lines.append(("Bewegen: WASD of pijltjes  •  Je aanval vuurt vanzelf", 16, .white))
        lines.append(("Pak XP, goud en loot op — oranje is het zeldzaamst! Elite elke minuut.", 16,
                      SKColor(red: 1.0, green: 0.5, blue: 0.0, alpha: 1)))
        lines.append(("Level-up: 1 / 2 / 3  •  Pauze: P  •  Opnieuw: R", 16, .white))
        lines.append(("", 8, .white))
        lines.append(("Druk op SPATIE om te starten als \(selectedClass.displayName)", 22,
                      SKColor(red: 0.4, green: 1.0, blue: 0.4, alpha: 1)))
        if let record = highscoreText() {
            lines.append((record, 16, SKColor(red: 1.0, green: 0.84, blue: 0.0, alpha: 1)))
        }
        showOverlay(lines: lines)
    }

    private func selectClass(_ playerClass: PlayerClass) {
        selectedClass = playerClass
        UserDefaults.standard.set(playerClass.rawValue,
                                  forKey: "foreverloot.playerClass")
        // Sprite wisselen zodat je je klasse al ziet staan.
        let position = playerNode.position
        playerNode.removeFromParent()
        playerNode = playerSprite(for: playerClass)
        playerNode.position = position
        playerNode.zPosition = 10
        addChild(playerNode)
        stats = playerClass.startingStats
        updateHUD()
        showStartScreen()
    }

    private func showLevelUpScreen() {
        state = .levelUp
        var lines: [(String, CGFloat, SKColor)] = [
            ("LEVEL \(progress.level)!", 40, SKColor(red: 0.6, green: 0.8, blue: 1.0, alpha: 1)),
            ("Kies een upgrade:", 18, .white),
            ("", 8, .white),
        ]
        for (index, choice) in currentChoices.enumerated() {
            lines.append(("[\(index + 1)]  \(choice.title(for: selectedClass))", 22,
                          SKColor(red: 0.4, green: 1.0, blue: 0.4, alpha: 1)))
        }
        showOverlay(lines: lines)
    }

    private func showGameOverScreen() {
        state = .gameOver
        let isRecord = saveHighscore()
        playSound("Basso", volume: 0.4)
        let minutes = Int(elapsed) / 60
        let seconds = Int(elapsed) % 60
        var lines: [(String, CGFloat, SKColor)] = [
            ("JE BENT GESNEUVELD", 44, SKColor(red: 0.9, green: 0.2, blue: 0.2, alpha: 1)),
            ("als \(selectedClass.displayName)", 18, .white),
            ("", 8, .white),
            ("Overleefd: \(minutes):\(String(format: "%02d", seconds))", 20, .white),
            ("Kills: \(kills)   •   Level: \(progress.level)   •   Goud: \(gold)", 20,
             SKColor(red: 1.0, green: 0.84, blue: 0.0, alpha: 1)),
        ]
        if let best = bestLoot {
            lines.append(("Beste loot: \(best.summary)", 18, rarityColor(best.rarity)))
        } else {
            lines.append(("Geen loot gevonden... volgende keer beter!", 18, .white))
        }
        lines.append(("Beste combo: \(bestCombo)x", 18,
                      SKColor(red: 1.0, green: 0.6, blue: 0.15, alpha: 1)))
        if isRecord {
            lines.append(("NIEUW RECORD!", 24, SKColor(red: 1.0, green: 0.84, blue: 0.0, alpha: 1)))
        } else if let record = highscoreText() {
            lines.append((record, 15, SKColor(red: 0.8, green: 0.8, blue: 0.85, alpha: 1)))
        }
        lines.append(("", 8, .white))
        lines.append(("R = opnieuw als \(selectedClass.displayName)  •  Esc = andere klasse kiezen", 20,
                      SKColor(red: 0.4, green: 1.0, blue: 0.4, alpha: 1)))
        showOverlay(lines: lines)
    }

    // MARK: Spel starten / resetten

    private func startGame() {
        for enemy in enemies { enemy.node.removeFromParent() }
        for projectile in projectiles { projectile.node.removeFromParent() }
        for pickup in pickups { pickup.node.removeFromParent() }
        enemies = []
        projectiles = []
        pickups = []
        stats = selectedClass.startingStats
        progress = LevelProgress()
        elapsed = 0
        spawnTimer = 0.5
        fireTimer = 0
        lastEliteTime = 0
        kills = 0
        gold = 0
        bestLoot = nil
        pendingLevelUps = 0
        combo = 0
        comboTimer = 0
        bestCombo = 0
        keysDown.removeAll()
        toastLabel.alpha = 0
        toastLabel.removeAllActions()
        comboLabel.alpha = 0
        lowHPNode.alpha = 0
        flashNode.alpha = 0
        playerNode.position = CGPoint(x: arenaWidth / 2, y: arenaHeight / 2)
        playerNode.alpha = 1
        playerNode.xScale = 1
        playerNode.yScale = 1
        clearOverlay()
        state = .playing
        updateHUD()
    }

    // MARK: Input

    override var acceptsFirstResponder: Bool { return true }

    override func keyDown(with event: NSEvent) {
        let code = event.keyCode
        keysDown.insert(code)
        switch state {
        case .start:
            switch code {
            case 18: selectClass(.ridder)              // 1
            case 19: selectClass(.tovenaar)            // 2
            case 20: selectClass(.jager)               // 3
            case 49, 36: startGame()                   // spatie / Enter
            default: break
            }
        case .playing:
            if code == 35 || code == 53 {              // P of Esc
                state = .paused
                showOverlay(lines: [
                    ("PAUZE", 40, .white),
                    ("Druk op P om verder te spelen", 18, .white),
                    ("Druk op R om opnieuw te beginnen", 18, .white),
                ])
            } else if code == 15 {                     // R
                startGame()
            }
        case .paused:
            if code == 35 || code == 53 {
                clearOverlay()
                state = .playing
            } else if code == 15 {
                startGame()
            }
        case .levelUp:
            let index: Int?
            switch code {
            case 18: index = 0                         // 1
            case 19: index = 1                         // 2
            case 20: index = 2                         // 3
            default: index = nil
            }
            if let index = index, index < currentChoices.count {
                currentChoices[index].apply(to: &stats)
                pendingLevelUps -= 1
                if pendingLevelUps > 0 {
                    currentChoices = Upgrade.rollChoices(rng: &rng)
                    showLevelUpScreen()
                } else {
                    clearOverlay()
                    state = .playing
                }
                updateHUD()
            }
        case .gameOver:
            if code == 15 || code == 49 {              // R of spatie: zelfde klasse
                startGame()
            } else if code == 53 {                     // Esc: klasse wisselen
                stats = selectedClass.startingStats
                playerNode.alpha = 1
                updateHUD()
                showStartScreen()
            }
        }
    }

    override func keyUp(with event: NSEvent) {
        keysDown.remove(event.keyCode)
    }

    override func mouseDown(with event: NSEvent) {
        if state == .start {
            startGame()
        }
    }

    // MARK: Spawnen

    private func spawnEnemy(kind: EnemyKind) {
        // Spawn aan een willekeurige rand van de arena.
        let edge = rng.nextIndex(count: 4)
        let margin: CGFloat = 30
        var position = CGPoint.zero
        switch edge {
        case 0: position = CGPoint(x: CGFloat(rng.nextUnit()) * arenaWidth, y: arenaHeight + margin)
        case 1: position = CGPoint(x: CGFloat(rng.nextUnit()) * arenaWidth, y: -margin)
        case 2: position = CGPoint(x: -margin, y: CGFloat(rng.nextUnit()) * arenaHeight)
        default: position = CGPoint(x: arenaWidth + margin, y: CGFloat(rng.nextUnit()) * arenaHeight)
        }
        let node = enemySprite(kind: kind)
        node.position = position
        node.zPosition = 5
        addChild(node)

        let hp = kind.baseHP * WaveScaling.hpMultiplier(atTime: elapsed)
        let speed = kind.baseSpeed * WaveScaling.speedMultiplier(atTime: elapsed)
        let enemy = EnemyEntity(kind: kind, hp: hp, speed: speed, node: node)

        if kind == .elite {
            // HP-balk boven de baas
            let barBG = SKSpriteNode(color: SKColor(red: 0.2, green: 0.05, blue: 0.05, alpha: 0.9),
                                     size: CGSize(width: 72, height: 7))
            barBG.anchorPoint = CGPoint(x: 0, y: 0.5)
            barBG.position = CGPoint(x: -36, y: 48)
            node.addChild(barBG)
            let bar = SKSpriteNode(color: SKColor(red: 0.9, green: 0.2, blue: 0.2, alpha: 1),
                                   size: CGSize(width: 72, height: 7))
            bar.anchorPoint = CGPoint(x: 0, y: 0.5)
            bar.position = CGPoint(x: -36, y: 48)
            node.addChild(bar)
            enemy.hpBar = bar
            showToast("ELITE-BAAS VERSCHIJNT!", color: SKColor(red: 1.0, green: 0.5, blue: 0.0, alpha: 1))
        }
        enemies.append(enemy)
    }

    private func spawnPickup(kind: PickupKind, at position: CGPoint) {
        let node: SKNode
        switch kind {
        case .xp:
            node = SKSpriteNode(color: SKColor(red: 0.35, green: 0.6, blue: 1.0, alpha: 1),
                                size: CGSize(width: 9, height: 9))
            node.zRotation = .pi / 4
        case .gold:
            node = SKSpriteNode(color: SKColor(red: 1.0, green: 0.84, blue: 0.0, alpha: 1),
                                size: CGSize(width: 10, height: 10))
        case .loot(let item):
            let chest = SKNode()
            let box = SKSpriteNode(color: SKColor(red: 0.45, green: 0.28, blue: 0.1, alpha: 1),
                                   size: CGSize(width: 22, height: 16))
            chest.addChild(box)
            let glow = SKSpriteNode(color: rarityColor(item.rarity),
                                    size: CGSize(width: 22, height: 5))
            glow.position = CGPoint(x: 0, y: 6)
            chest.addChild(glow)
            node = chest
            if item.rarity >= .blauw {
                chest.run(SKAction.repeatForever(SKAction.sequence([
                    SKAction.scale(to: 1.25, duration: 0.4),
                    SKAction.scale(to: 1.0, duration: 0.4),
                ])))
            }
        }
        // Beetje spreiding zodat drops niet precies op elkaar liggen.
        let jitter = CGPoint(x: CGFloat(rng.nextUnit() - 0.5) * 36,
                             y: CGFloat(rng.nextUnit() - 0.5) * 36)
        node.position = CGPoint(x: position.x + jitter.x, y: position.y + jitter.y)
        node.zPosition = 3
        addChild(node)
        pickups.append(PickupEntity(kind: kind, node: node))
    }

    // MARK: Game loop

    override func update(_ currentTime: TimeInterval) {
        if lastUpdateTime == 0 {
            lastUpdateTime = currentTime
            return
        }
        let rawDt = currentTime - lastUpdateTime
        lastUpdateTime = currentTime
        guard state == .playing else { return }
        let dt = min(rawDt, 1.0 / 30.0)
        elapsed += dt

        if comboTimer > 0 {
            comboTimer -= dt
            if comboTimer <= 0 {
                combo = 0
                comboLabel.alpha = 0
            }
        }
        let hpFraction = stats.maxHP > 0 ? stats.hp / stats.maxHP : 0
        lowHPNode.alpha = hpFraction < 0.3 && stats.isAlive
            ? CGFloat(0.35 + 0.3 * sin(elapsed * 6)) : 0
        movePlayer(dt: dt)
        updateSpawning(dt: dt)
        updateFiring(dt: dt)
        updateProjectiles(dt: dt)
        updateEnemies(dt: dt)
        if stats.isAlive {
            updatePickups(dt: dt)
        }
        updateHUD()

        if !stats.isAlive {
            playerNode.alpha = 0.35
            showGameOverScreen()
        }
    }

    private func movePlayer(dt: Double) {
        var dx: CGFloat = 0
        var dy: CGFloat = 0
        if keysDown.contains(0) || keysDown.contains(123) { dx -= 1 }   // A / links
        if keysDown.contains(2) || keysDown.contains(124) { dx += 1 }   // D / rechts
        if keysDown.contains(1) || keysDown.contains(125) { dy -= 1 }   // S / onder
        if keysDown.contains(13) || keysDown.contains(126) { dy += 1 }  // W / boven
        if dx != 0 && dy != 0 {
            dx *= 0.7071
            dy *= 0.7071
        }
        let speed = CGFloat(stats.moveSpeed)
        var pos = playerNode.position
        pos.x += dx * speed * CGFloat(dt)
        pos.y += dy * speed * CGFloat(dt)
        pos.x = max(24, min(arenaWidth - 24, pos.x))
        pos.y = max(36, min(arenaHeight - 70, pos.y))
        playerNode.position = pos
        if dx != 0 {
            playerNode.xScale = dx > 0 ? 1 : -1
        }
    }

    private func updateSpawning(dt: Double) {
        spawnTimer -= dt
        if spawnTimer <= 0 {
            spawnTimer = WaveScaling.spawnInterval(atTime: elapsed)
            let batch = WaveScaling.spawnBatchSize(atTime: elapsed)
            for _ in 0..<batch {
                if enemies.count < 220 {
                    spawnEnemy(kind: WaveScaling.rollEnemyKind(atTime: elapsed, rng: &rng))
                }
            }
        }
        if WaveScaling.eliteDue(atTime: elapsed, lastEliteTime: lastEliteTime) {
            lastEliteTime = elapsed
            spawnEnemy(kind: .elite)
        }
    }

    private func nearestEnemy() -> EnemyEntity? {
        var best: EnemyEntity?
        var bestDistance = CGFloat.greatestFiniteMagnitude
        for enemy in enemies {
            let d = distance(playerNode.position, enemy.node.position)
            if d < bestDistance {
                bestDistance = d
                best = enemy
            }
        }
        return best
    }

    private func updateFiring(dt: Double) {
        fireTimer -= dt
        guard fireTimer <= 0 else { return }
        guard let target = nearestEnemy() else {
            fireTimer = 0.05
            return
        }
        fireTimer = 1.0 / stats.fireRate
        if selectedClass.attackKind == .kettingbliksem {
            fireChainLightning()
            return
        }
        let baseAngle = atan2(target.node.position.y - playerNode.position.y,
                              target.node.position.x - playerNode.position.x)
        let spread: CGFloat = 0.14
        for i in 0..<stats.projectileCount {
            let offset = (CGFloat(i) - CGFloat(stats.projectileCount - 1) / 2.0) * spread
            let angle = baseAngle + offset
            let node = SKNode()
            if selectedClass.attackKind == .doorborendePijl {
                // Pijl: langwerpig hout met witte punt, wijst mee.
                let shaft = SKSpriteNode(color: SKColor(red: 0.55, green: 0.35, blue: 0.15, alpha: 1),
                                         size: CGSize(width: 18, height: 4))
                node.addChild(shaft)
                let tip = SKSpriteNode(color: SKColor.white,
                                       size: CGSize(width: 6, height: 6))
                tip.position = CGPoint(x: 11, y: 0)
                node.addChild(tip)
                node.zRotation = angle
            } else {
                let core = SKSpriteNode(color: SKColor(red: 1.0, green: 0.55, blue: 0.1, alpha: 1),
                                        size: CGSize(width: 12, height: 12))
                node.addChild(core)
                let heart = SKSpriteNode(color: SKColor(red: 1.0, green: 0.9, blue: 0.3, alpha: 1),
                                         size: CGSize(width: 6, height: 6))
                node.addChild(heart)
            }
            node.position = playerNode.position
            node.zPosition = 8
            addChild(node)
            let speed: CGFloat = selectedClass.attackKind == .doorborendePijl ? 640 : 520
            let velocity = CGPoint(x: cos(angle) * speed, y: sin(angle) * speed)
            projectiles.append(ProjectileEntity(
                node: node, velocity: velocity,
                hitsLeft: selectedClass.maxTargetsPerAttack))
        }
    }

    /// Tovenaar: kettingbliksem. Elke "projectiel"-upgrade is een
    /// extra ketting die bij een andere vijand begint.
    private func fireChainLightning() {
        var alreadyHit: Set<ObjectIdentifier> = []
        for _ in 0..<stats.projectileCount {
            // Startpunt: dichtstbijzijnde vijand die deze volley nog
            // niet als startpunt had (anders dezelfde).
            var start: EnemyEntity?
            var bestDistance = CGFloat.greatestFiniteMagnitude
            for enemy in enemies where enemy.hp > 0
                && !alreadyHit.contains(ObjectIdentifier(enemy)) {
                let d = distance(playerNode.position, enemy.node.position)
                // Ketting heeft bereik; geen oneindige hitscan.
                if d < bestDistance && d < 380 {
                    bestDistance = d
                    start = enemy
                }
            }
            guard var current = start else { return }
            var from = playerNode.position
            var hitInChain: Set<ObjectIdentifier> = []
            for hitIndex in 0..<selectedClass.maxTargetsPerAttack {
                drawLightning(from: from, to: current.node.position)
                current.hp -= selectedClass.damage(forHitIndex: hitIndex,
                                                   stats: stats)
                flash(current.node)
                hitInChain.insert(ObjectIdentifier(current))
                alreadyHit.insert(ObjectIdentifier(current))
                if current.hp <= 0 {
                    killEnemy(current)
                }
                // Volgende sprong: dichtstbijzijnde andere vijand
                // binnen bereik van de vorige.
                from = current.node.position
                var next: EnemyEntity?
                var nextDistance: CGFloat = 150
                for enemy in enemies where enemy.hp > 0
                    && !hitInChain.contains(ObjectIdentifier(enemy)) {
                    let d = distance(from, enemy.node.position)
                    if d < nextDistance {
                        nextDistance = d
                        next = enemy
                    }
                }
                guard let found = next else { break }
                current = found
            }
        }
        enemies.removeAll { $0.hp <= 0 }
    }

    /// Zigzag-bliksemlijn tussen twee punten, verdwijnt snel.
    private func drawLightning(from: CGPoint, to: CGPoint) {
        let path = CGMutablePath()
        path.move(to: from)
        let segments = 5
        for i in 1..<segments {
            let fraction = CGFloat(i) / CGFloat(segments)
            let jitter = CGFloat(rng.nextUnit() - 0.5) * 26
            let point = CGPoint(
                x: from.x + (to.x - from.x) * fraction + jitter,
                y: from.y + (to.y - from.y) * fraction + jitter)
            path.addLine(to: point)
        }
        path.addLine(to: to)
        let line = SKShapeNode(path: path)
        line.strokeColor = SKColor(red: 0.55, green: 0.85, blue: 1.0, alpha: 1)
        line.lineWidth = 3
        line.zPosition = 9
        addChild(line)
        line.run(SKAction.sequence([
            SKAction.fadeOut(withDuration: 0.16),
            SKAction.removeFromParent(),
        ]))
    }

    private func updateProjectiles(dt: Double) {
        var remaining: [ProjectileEntity] = []
        remaining.reserveCapacity(projectiles.count)
        for projectile in projectiles {
            projectile.life -= dt
            var pos = projectile.node.position
            pos.x += projectile.velocity.x * CGFloat(dt)
            pos.y += projectile.velocity.y * CGFloat(dt)
            projectile.node.position = pos

            var consumed = projectile.life <= 0
                || pos.x < -40 || pos.x > arenaWidth + 40
                || pos.y < -40 || pos.y > arenaHeight + 40

            if !consumed {
                for enemy in enemies where enemy.hp > 0
                    && !projectile.hitIDs.contains(ObjectIdentifier(enemy)) {
                    if distance(pos, enemy.node.position) < CGFloat(enemy.kind.radius) + 8 {
                        enemy.hp -= selectedClass.damage(
                            forHitIndex: projectile.hitCount, stats: stats)
                        flash(enemy.node)
                        projectile.hitIDs.insert(ObjectIdentifier(enemy))
                        projectile.hitCount += 1
                        projectile.hitsLeft -= 1
                        // Ridder: hitsLeft 1, dus verbruikt. Jager:
                        // vliegt door tot 3 vijanden geraakt zijn.
                        consumed = projectile.hitsLeft <= 0
                        if enemy.hp <= 0 {
                            killEnemy(enemy)
                        }
                        break
                    }
                }
            }
            if consumed {
                projectile.node.removeFromParent()
            } else {
                remaining.append(projectile)
            }
        }
        projectiles = remaining
        enemies.removeAll { $0.hp <= 0 }
    }

    private func flash(_ node: SKNode) {
        // Behoud de kijkrichting (xScale-teken) tijdens de flits.
        let sign: CGFloat = node.xScale < 0 ? -1 : 1
        node.removeAction(forKey: "flash")
        node.run(SKAction.sequence([
            SKAction.group([
                SKAction.scaleX(to: sign * 1.18, duration: 0.05),
                SKAction.scaleY(to: 1.18, duration: 0.05),
            ]),
            SKAction.group([
                SKAction.scaleX(to: sign, duration: 0.05),
                SKAction.scaleY(to: 1.0, duration: 0.05),
            ]),
        ]), withKey: "flash")
    }

    private func killEnemy(_ enemy: EnemyEntity) {
        kills += 1
        combo += 1
        comboTimer = 3.0
        bestCombo = max(bestCombo, combo)
        if combo >= 5 {
            comboLabel.text = "\(combo)x COMBO!"
            comboLabel.alpha = 1
        }
        if combo > 0 && combo % 25 == 0 {
            gold += 25
            showToast("\(combo)x combo! +25 goud",
                      color: SKColor(red: 1.0, green: 0.84, blue: 0.0, alpha: 1))
            playSound("Glass")
        }
        if enemy.kind == .elite {
            burst(at: enemy.node.position,
                  color: SKColor(red: 1.0, green: 0.6, blue: 0.1, alpha: 1), count: 28)
            screenFlash(color: SKColor(red: 1.0, green: 0.7, blue: 0.2, alpha: 1))
            playSound("Hero", volume: 0.45)
        }
        enemy.node.removeFromParent()
        let pos = enemy.node.position
        spawnPickup(kind: .xp(enemy.kind.xpValue), at: pos)
        if rng.nextUnit() < 0.6 || enemy.kind == .elite {
            spawnPickup(kind: .gold(enemy.kind.goldValue), at: pos)
        }
        if rng.nextUnit() < enemy.kind.lootChance {
            let luck = enemy.kind == .elite ? 0.7 : 0.0
            let item = LootTable.rollItem(rng: &rng, luck: luck)
            spawnPickup(kind: .loot(item), at: pos)
        }
    }

    private func updateEnemies(dt: Double) {
        // Zachte separatie zodat vijanden niet in één kluit stapelen.
        if enemies.count > 1 && enemies.count <= 160 {
            for i in 0..<enemies.count {
                for j in (i + 1)..<enemies.count {
                    let a = enemies[i].node.position
                    let b = enemies[j].node.position
                    let dx = b.x - a.x
                    let dy = b.y - a.y
                    let minDist = CGFloat(enemies[i].kind.radius + enemies[j].kind.radius) * 0.8
                    let distSq = dx * dx + dy * dy
                    if distSq > 0.01 && distSq < minDist * minDist {
                        let dist = sqrt(distSq)
                        let push = (minDist - dist) / dist * 0.5
                        enemies[i].node.position = CGPoint(x: a.x - dx * push,
                                                           y: a.y - dy * push)
                        enemies[j].node.position = CGPoint(x: b.x + dx * push,
                                                           y: b.y + dy * push)
                    }
                }
            }
        }
        var contactDPS: Double = 0
        for enemy in enemies where enemy.hp > 0 {
            let pos = enemy.node.position
            let target = playerNode.position
            let dx = target.x - pos.x
            let dy = target.y - pos.y
            let dist = max(1, sqrt(dx * dx + dy * dy))
            let step = CGFloat(enemy.speed) * CGFloat(dt)
            var newPos = pos
            if dist > CGFloat(enemy.kind.radius) + 12 {
                newPos.x += dx / dist * step
                newPos.y += dy / dist * step
                enemy.node.position = newPos
            } else {
                contactDPS += enemy.kind.contactDPS
            }
            if dx != 0 {
                enemy.node.xScale = dx > 0 ? 1 : -1
            }
            if let bar = enemy.hpBar {
                let fraction = max(0, enemy.hp / enemy.maxHP)
                bar.size = CGSize(width: 72 * CGFloat(fraction), height: 7)
            }
        }
        if contactDPS > 0 {
            stats.takeDamage(Combat.totalContactDamage(dpsSum: contactDPS, dt: dt))
        }
    }

    private func updatePickups(dt: Double) {
        var remaining: [PickupEntity] = []
        remaining.reserveCapacity(pickups.count)
        let magnet = CGFloat(stats.magnetRadius)
        for pickup in pickups {
            if state != .playing {
                remaining.append(pickup)
                continue
            }
            var pos = pickup.node.position
            let dist = distance(pos, playerNode.position)
            if dist < magnet {
                // Magnetisch naar de speler vliegen, steeds sneller.
                let pull = CGFloat(420) * CGFloat(dt)
                let dx = playerNode.position.x - pos.x
                let dy = playerNode.position.y - pos.y
                let len = max(1, sqrt(dx * dx + dy * dy))
                pos.x += dx / len * min(pull, dist)
                pos.y += dy / len * min(pull, dist)
                pickup.node.position = pos
            }
            if distance(pos, playerNode.position) < 26 {
                collect(pickup)
                pickup.node.removeFromParent()
            } else {
                remaining.append(pickup)
            }
        }
        pickups = remaining
    }

    private func collect(_ pickup: PickupEntity) {
        switch pickup.kind {
        case .xp(let amount):
            let ups = progress.addXP(amount)
            if ups > 0 {
                stats.heal(5.0 * Double(ups))
                playSound("Ping", volume: 0.3)
                pendingLevelUps += ups
                currentChoices = Upgrade.rollChoices(rng: &rng)
                showLevelUpScreen()
            }
        case .gold(let amount):
            gold += amount
        case .loot(let item):
            LootTable.apply(item, to: &stats)
            if bestLoot == nil || item.rarity > bestLoot!.rarity {
                bestLoot = item
            }
            showToast(item.summary, color: rarityColor(item.rarity))
            if item.rarity >= .paars {
                burst(at: playerNode.position, color: rarityColor(item.rarity),
                      count: item.rarity == .oranje ? 30 : 16)
                playSound(item.rarity == .oranje ? "Hero" : "Glass", volume: 0.45)
                if item.rarity == .oranje {
                    screenFlash(color: SKColor(red: 1.0, green: 0.5, blue: 0.0, alpha: 1))
                }
            } else if item.rarity >= .groen {
                playSound("Tink", volume: 0.25)
            }
        }
    }

    private func distance(_ a: CGPoint, _ b: CGPoint) -> CGFloat {
        let dx = a.x - b.x
        let dy = a.y - b.y
        return sqrt(dx * dx + dy * dy)
    }
}

// MARK: - App

final class AppDelegate: NSObject, NSApplicationDelegate {
    var window: NSWindow!

    func applicationDidFinishLaunching(_ notification: Notification) {
        let scene = GameScene(size: CGSize(width: arenaWidth, height: arenaHeight))
        scene.scaleMode = .aspectFit

        let view = SKView(frame: NSRect(x: 0, y: 0, width: arenaWidth, height: arenaHeight))
        view.presentScene(scene)
        view.ignoresSiblingOrder = true

        window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: arenaWidth, height: arenaHeight),
            styleMask: [.titled, .closable, .miniaturizable, .resizable],
            backing: .buffered, defer: false)
        window.title = "Forever Loot"
        window.contentView = view
        window.center()
        window.makeKeyAndOrderFront(nil)
        view.window?.makeFirstResponder(scene)
        NSApp.activate(ignoringOtherApps: true)
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        return true
    }
}

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.setActivationPolicy(.regular)
app.run()
