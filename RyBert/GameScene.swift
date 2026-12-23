//
//  GameScene.swift
//  RyBert
//
//  Created by John Kennedy on 10/15/21.
//

import SpriteKit
import GameplayKit

class GameScene: SKScene, SKPhysicsContactDelegate {
    
    private let message = SKSpriteNode()
    private let attractDisplay = SKNode()
    private let attractPrompt = SKSpriteNode()
    private let cyan = UIColor(red: 0.27, green: 0.95, blue: 1, alpha: 1)
    private let amber = UIColor(red: 1, green: 0.82, blue: 0.24, alpha: 1)
    private let coral = UIColor(red: 1, green: 0.35, blue: 0.36, alpha: 1)
    private var arrows : SKSpriteNode?
    
    
    private var qbertLife1 : SKSpriteNode?
    private var qbertLife2 : SKSpriteNode?
    private var qbertLife3 : SKSpriteNode?
   
    private var littleA1 : SKSpriteNode?
    private var littleA2 : SKSpriteNode?
    private var littleA3 : SKSpriteNode?
    private var littleA4 : SKSpriteNode?
    
    
    
    private var targetTile : SKSpriteNode?
    
    
    private var levelLabel : SKLabelNode?
    private var roundLabel : SKLabelNode?
    private var scoreLabel : SKLabelNode?
    
    private var inactivityCounter = 1
    private var gameObserver: NSObjectProtocol?
    
    
    private var round = 1
    private var level = 1
    private var lives = 3
    private var score = 0
    private var level_count = 0
    
    private var Blobs : Blob?
    private var Tiles : Tile?
    private var Grid : GameGrid?
    private var TheSid : Sid?
    private var QBert : QbertClass?
    
    private var soundPrize = SKAction.playSoundFileNamed("prize.mp3", waitForCompletion: false)
    private var soundTune = SKAction.playSoundFileNamed("tune.mp3", waitForCompletion: false)
    private var soundTune2 = SKAction.playSoundFileNamed("tune-2.mp3", waitForCompletion: false)
    private var soundCoin = SKAction.playSoundFileNamed("coin.mp3", waitForCompletion: false)
    
    
    enum gameState {
        
        case attract
        case gamestart
        case levelstart
        case getready
        case action
        case died
        case levelcomplete
        case flying
        case gameover
    }
    
    
    private var GameState : gameState = .attract
    private var GameStateCounter = 0
    
    func didBegin(_ contact: SKPhysicsContact) {
        
        if GameState != .action { return }
        QBert?.stop()
        QBert?.showRude()
        QBert?.gotoPosition()
        GameStateCounter = 0
        GameState = .died
        
    }
    
    
    
    override func didMove(to view: SKView) {
        physicsWorld.contactDelegate = self
        
        backgroundColor = .black
        guard gameObserver == nil else { return }
        
        // Initialize UI labels from scene
        self.scoreLabel = self.childNode(withName: "//scoreLabel") as? SKLabelNode
        if let scoreLabel = self.scoreLabel {
            scoreLabel.text = String(score)
        }
        
        self.levelLabel = self.childNode(withName: "//levelLabel") as? SKLabelNode
        if let levelLabel = self.levelLabel {
            levelLabel.text = String(level)
        }
        
        self.roundLabel = self.childNode(withName: "//roundLabel") as? SKLabelNode
        if let roundLabel = self.roundLabel {
            roundLabel.text = String(round)
        }
        
        childNode(withName: "//statusLabel")?.isHidden = true
        configureArcadeDisplay()

        let grid = GameGrid(withLevel: level)
        Grid = grid
        Blobs = Blob(withScene: self, grid: grid)
        Tiles = Tile(withScene: self, grid: grid)
        TheSid = Sid(withScene: self, grid: grid)
        QBert = QbertClass(withScene: self, grid: grid)
        Tiles?.drawTiles(round: round)

        self.qbertLife1 = self.childNode(withName: "//qbertLife1") as? SKSpriteNode
        self.qbertLife2 = self.childNode(withName: "//qbertLife2") as? SKSpriteNode
        self.qbertLife3 = self.childNode(withName: "//qbertLife3") as? SKSpriteNode
        self.targetTile = self.childNode(withName: "//targetTile") as? SKSpriteNode
        self.arrows = self.childNode(withName: "//arrowsSprite") as? SKSpriteNode
        arrows?.alpha = 0
        
        self.littleA1 = self.childNode(withName: "//little1") as? SKSpriteNode
        self.littleA2 = self.childNode(withName: "//little2") as? SKSpriteNode
        self.littleA3 = self.childNode(withName: "//little3") as? SKSpriteNode
        self.littleA4 = self.childNode(withName: "//little4") as? SKSpriteNode
        
        let blink1 = SKAction.sequence([SKAction.fadeOut(withDuration: GameConstants.flashDuration), SKAction.wait(forDuration: 0.5), SKAction.fadeIn(withDuration: GameConstants.flashDuration), SKAction.wait(forDuration: 0.5)])
        let blink2 = SKAction.sequence([SKAction.fadeIn(withDuration: GameConstants.flashDuration), SKAction.wait(forDuration: 0.5), SKAction.fadeOut(withDuration: GameConstants.flashDuration), SKAction.wait(forDuration: 0.5)])
        
        
        littleA1?.run(SKAction.repeatForever(blink1))
        littleA2?.run(SKAction.repeatForever(blink2))
        littleA3?.run(SKAction.repeatForever(blink2))
        littleA4?.run(SKAction.repeatForever(blink1))
        
        // Create arrow animation for hints
        let fadeArrowsInAndOut = SKAction.sequence([SKAction.fadeIn(withDuration: GameConstants.flashDuration), SKAction.wait(forDuration: GameConstants.flashDuration), SKAction.fadeOut(withDuration: GameConstants.flashDuration) ])
        
        
        gameObserver = NotificationCenter.default.addObserver(forName: .gameEvent, object: self, queue: nil) { [weak self] notification in
            self?.handleGameEvent(notification)
        }
        run(soundTune2)
        run(.repeatForever(.sequence([
            .wait(forDuration: GameConstants.gameTimerInterval),
            .run { [weak self] in self?.stepGame(hint: fadeArrowsInAndOut) },
        ])), withKey: "gameClock")
    }

    deinit {
        if let gameObserver { NotificationCenter.default.removeObserver(gameObserver) }
    }

    private func handleGameEvent(_ notification: Notification) {
        guard GameState == .action, let player = QBert,
              let event = notification.userInfo as? [String: String] else { return }
        if event["fall"] != nil {
            GameStateCounter = 0
            GameState = .died
        } else if event["Tile"] != nil {
            let (x, y) = player.getPosition()
            drawAlternateTile(X: x, Y: y)
        } else if let disk = event["Disk"] {
            GameState = .flying
            Tiles?.flyingDisk(left_side: disk == "left", qbertpos: player.getPosition())
            player.flyingQbert()
            run(.sequence([
                .wait(forDuration: GameConstants.flyDuration + GameConstants.jumpDuration),
                .run { [weak self] in
                    guard let self, self.GameState == .flying else { return }
                    self.GameState = .action
                    let (x, y) = player.getPosition()
                    self.drawAlternateTile(X: x, Y: y)
                },
            ]), withKey: "diskFlight")
        }
    }

    private func stepGame(hint: SKAction) {
        switch GameState {
        case .attract:
            if GameStateCounter == 0 {
                status()
                Blobs?.hide()
                TheSid?.hide()
                QBert?.hideRude()
                showAttractMode()
            }
            GameStateCounter += 1

        case .gamestart:
            prepareGame()
            status()
            GameState = .levelstart
            run(soundCoin)

        case .levelstart:
            prepareLevel()
            status()
            GameStateCounter = 0
            GameState = .getready

        case .getready:
            if GameStateCounter == 0 {
                QBert?.hideRude()
                Blobs?.hide()
                TheSid?.hide()
                Blobs?.reset(level: level)
                TheSid?.reset()
                showMessage("PLAYER 1 READY", color: amber)
            }
            GameStateCounter += 1
            if GameStateCounter >= GameConstants.getReadyDelay {
                arrows?.isHidden = true
                showMessage("GO!", color: cyan, hold: 0.35)
                GameState = .action
                GameStateCounter = 0
            }

        case .action:
            if level > 1, let position = QBert?.getPosition() {
                TheSid?.controlSid(qbert_position: position)
            }
            Blobs?.controlBlobs()
            inactivityCounter += 1
            if lives == GameConstants.maxLives,
               inactivityCounter.isMultiple(of: GameConstants.inactivityBlinkInterval) {
                arrows?.isHidden = false
                arrows?.run(.repeat(hint, count: 3), withKey: "steeringHint")
            }

        case .died:
            if GameStateCounter == 0 {
                QBert?.stop()
                Blobs?.stop()
                TheSid?.stop()
                lives -= 1
                status()
            }
            GameStateCounter += 1
            if Double(GameStateCounter) * GameConstants.gameTimerInterval >= GameConstants.deathDelay {
                if lives == 0 {
                    GameState = .gameover
                    QBert?.hide()
                } else {
                    QBert?.reset()
                    GameState = .getready
                }
                GameStateCounter = 0
            }

        case .levelcomplete:
            if GameStateCounter == 0 {
                run(soundTune)
                Tiles?.flashTiles()
                showMessage("ROUND CLEAR", color: cyan, hold: 1.65)
            }
            GameStateCounter += 1
            if GameStateCounter > GameConstants.levelCompleteDelay {
                levelUp()
                GameState = .levelstart
            }

        case .flying:
            break

        case .gameover:
            if GameStateCounter == 0 {
                showMessage("GAME OVER", color: coral, hold: 2.6)
            }
            GameStateCounter += 1
            if GameStateCounter >= GameConstants.gameOverDelay {
                GameStateCounter = 0
                GameState = .attract
            }
        }
    }

    func ResetGrid() {
        
        // Reset the grid array
        Grid!.reset(gridlevel: level)
    }
    
    func prepareLevel() {
        
        ResetGrid()
        if let grid = Grid {
            level_count = grid.remainingColorChanges(target: level == 1 ? grid.blue : grid.red)
        }
        QBert?.reset()
        Tiles?.drawTiles(round: round)
        Blobs?.reset(level: level)
        TheSid?.reset()
    }
    
    func prepareGame() {
        
        score = 0
        level = 1
        round = 1
        lives = GameConstants.maxLives
    }
    
    func levelUp() {
        
        round = round + 1
        
        if round > GameConstants.roundsPerLevel {
            round = 1
            level = level + 1
        }
    }
    
    
    func status() {
        
        if lives > 2 {self.qbertLife3?.isHidden=false} else {self.qbertLife3?.isHidden=true}
        if lives > 1 {self.qbertLife2?.isHidden=false} else {self.qbertLife2?.isHidden=true}
        if lives > 0 {self.qbertLife1?.isHidden=false} else {self.qbertLife1?.isHidden=true}
        roundLabel?.text = String(round)
        levelLabel?.text = String(level)
        scoreLabel?.text = String(score)
        
        if level == 1 {
            switch round {
            case 1 : targetTile?.texture = SKTexture(imageNamed: "square_blue")
            case 2 : targetTile?.texture = SKTexture(imageNamed: "square_grey_white")
            case 3 : targetTile?.texture = SKTexture(imageNamed: "square_yuck_two")
            default : targetTile?.texture = SKTexture(imageNamed: "square_red")
            }
        }
        
        if level > 1 {
            switch round {
            case 1 : targetTile?.texture = SKTexture(imageNamed: "square_red")
            case 2 : targetTile?.texture = SKTexture(imageNamed: "square_grey_blue")
            case 3 : targetTile?.texture = SKTexture(imageNamed: "square_yuck_three")
            default : targetTile?.texture = SKTexture(imageNamed: "square_red")
            }
        }
        
        
    }
    
    private func drawAlternateTile(X: Int, Y: Int) {
        guard let grid = Grid else { return }
        let target = level == 1 ? grid.blue : grid.red
        guard let next = grid.advanceTile(X: X, Y: Y, target: target) else { return }
        let point = grid.convertToScreenFromGrid(X: X, Y: Y)
        Tiles?.generateAlternateTile(atPoint: CGPoint(x: point.x, y: point.y - GameConstants.gridTileOffset), tile: next)
        level_count -= 1
        score += GameConstants.pointsPerTile
        scoreLabel?.text = String(score)
        if level_count == 0 {
            GameStateCounter = 0
            GameState = .levelcomplete
            Blobs?.stop()
            TheSid?.stop()
        }
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        if GameState == .attract {
            attractDisplay.removeAction(forKey: "demo")
            attractPrompt.removeAllActions()
            attractDisplay.isHidden = true
            QBert?.reset()
            GameState = .gamestart
        } else if GameState == .action {
            QBert?.moveQbert(tap: touch.location(in: self))
            inactivityCounter = 0
        }
    }

    // MARK: - Arcade display

    private func configureArcadeDisplay() {
        let archivedPosition = childNode(withName: "//statusLabel").map { node in
            node.convert(CGPoint.zero, to: self)
        }
        message.position = archivedPosition ?? CGPoint(x: frame.midX, y: frame.midY)
        message.zPosition = 100
        message.alpha = 0
        addChild(message)

        attractDisplay.zPosition = 110
        attractDisplay.isHidden = true
        addChild(attractDisplay)

        let title = SKSpriteNode()
        setArcadeText("RYBERT", on: title, color: amber, pixelSize: 8)
        title.position = CGPoint(x: frame.midX, y: frame.minY + frame.height * 0.17)
        attractDisplay.addChild(title)

        setArcadeText("TAP TO START", on: attractPrompt, color: cyan, pixelSize: 5)
        attractPrompt.position = message.position
        attractDisplay.addChild(attractPrompt)

        let instructions = SKSpriteNode()
        setArcadeText("CHANGE EVERY TILE", on: instructions, color: amber, pixelSize: 3)
        instructions.position = CGPoint(x: frame.midX, y: frame.minY + frame.height * 0.085)
        attractDisplay.addChild(instructions)
    }

    private func showAttractMode() {
        Grid?.reset(gridlevel: 1)
        Tiles?.drawTiles(round: 1)
        targetTile?.texture = SKTexture(imageNamed: "square_blue")
        QBert?.reset()
        message.removeAllActions()
        message.alpha = 0
        attractDisplay.isHidden = false
        attractPrompt.alpha = 1
        guard !UIAccessibility.isReduceMotionEnabled else { return }

        attractPrompt.run(.repeatForever(.sequence([
            .wait(forDuration: 0.85), .fadeAlpha(to: 0.22, duration: 0),
            .wait(forDuration: 0.38), .fadeAlpha(to: 1, duration: 0),
        ])))

        let demo = SKAction.sequence([
            .run { [weak self] in
                self?.Tiles?.sweepTiles()
                self?.QBert?.playAttractDemo()
            },
            .wait(forDuration: 6),
        ])
        attractDisplay.run(.repeatForever(demo), withKey: "demo")
    }

    private func showMessage(_ text: String, color: UIColor, hold: TimeInterval = 1.2) {
        message.removeAllActions()
        setArcadeText(text, on: message, color: color, pixelSize: 5)
        message.alpha = 1
        message.setScale(1)
        let entrance: SKAction
        if UIAccessibility.isReduceMotionEnabled {
            entrance = .wait(forDuration: 0)
        } else {
            message.setScale(0.88)
            entrance = .sequence([.scale(to: 1.08, duration: 0.08), .scale(to: 1, duration: 0.10)])
        }
        message.run(.sequence([entrance, .wait(forDuration: hold), .fadeOut(withDuration: 0.12)]))
    }

    private func setArcadeText(_ text: String, on sprite: SKSpriteNode, color: UIColor, pixelSize: CGFloat) {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let size = CGSize(width: 6 * text.count + 5, height: 13)
        let image = UIGraphicsImageRenderer(size: size, format: format).image { renderer in
            let context = renderer.cgContext
            context.setFillColor(UIColor.black.withAlphaComponent(0.92).cgColor)
            context.fill(CGRect(x: 0, y: 0, width: size.width, height: size.height))
            context.setFillColor(color.cgColor)
            for (column, character) in text.enumerated() {
                guard let rows = Self.arcadeGlyphs[character] else { continue }
                for (row, bits) in rows.enumerated() {
                    for pixel in 0..<5 where bits & (16 >> pixel) != 0 {
                        context.fill(CGRect(x: 3 + column * 6 + pixel, y: 3 + row, width: 1, height: 1))
                    }
                }
            }
        }
        let texture = SKTexture(image: image)
        texture.filteringMode = .nearest
        sprite.texture = texture
        sprite.size = CGSize(width: size.width * pixelSize, height: size.height * pixelSize)
    }

    // Five-bit rows of the bitmap lettering used by the status displays.
    private static let arcadeGlyphs: [Character: [Int]] = [
        "A": [14,17,17,31,17,17,17], "B": [30,17,17,30,17,17,30],
        "C": [14,17,16,16,16,17,14], "D": [30,17,17,17,17,17,30],
        "E": [31,16,16,30,16,16,31], "G": [14,17,16,23,17,17,14],
        "H": [17,17,17,31,17,17,17], "I": [14,4,4,4,4,4,14],
        "L": [16,16,16,16,16,16,31], "M": [17,27,21,21,17,17,17],
        "N": [17,25,21,19,17,17,17], "O": [14,17,17,17,17,17,14],
        "P": [30,17,17,30,16,16,16], "R": [30,17,17,30,20,18,17],
        "S": [15,16,16,14,1,1,30], "T": [31,4,4,4,4,4,4],
        "U": [17,17,17,17,17,17,14], "V": [17,17,17,17,17,10,4],
        "Y": [17,17,10,4,4,4,4], "1": [4,12,4,4,4,4,14],
        "!": [4,4,4,4,4,0,4],
    ]
}
