//
//  Tiles.swift
//  RyBert
//
//  Created by John Kennedy on 10/18/21.
//

import SpriteKit
import GameplayKit

class Tile {
    
    
    private let gamegrid: GameGrid
    private var tile_blue : SKSpriteNode?
    private var tile_yellow : SKSpriteNode?
    private var tile_red : SKSpriteNode?
    private var tile_grey_blue : SKSpriteNode?
    private var tile_grey_white : SKSpriteNode?
    private var tile_grey_light : SKSpriteNode?
    private var tile_yuck_one : SKSpriteNode?
    private var tile_yuck_two : SKSpriteNode?
    private var tile_yuck_three : SKSpriteNode?
   
    private var root : SKSpriteNode?
   
   
    private weak var myScene: SKScene?
    
    private var disk_left : SKSpriteNode?
    private var disk_right : SKSpriteNode?
    private var disk_frames : [SKTexture] = []
   
   // private var tile_level = 1
    private var tile_round = 1
    
    init(withScene theScene: SKScene, grid: GameGrid) {
        gamegrid = grid
        myScene = theScene
        
        root = SKSpriteNode()
        myScene?.addChild(root!)
        
        buildDisk()
        
        // Create tile node for drawing the game grid
        
        self.tile_yellow = SKSpriteNode(imageNamed: "square_yellow")
        if let tile_yellow = tile_yellow {
            tile_yellow.size = CGSize(width: 288/3, height: 320/2.5)
            tile_yellow.zPosition = 1
            tile_yellow.name = "Yellow"
        }
        
        
        // Create alternate tile node for drawing the game grid
        
        self.tile_blue = SKSpriteNode(imageNamed: "square_blue")
        if let tile_blue = tile_blue {
            tile_blue.size = CGSize(width: 288/3, height: 320/2.5)
            tile_blue.zPosition = 2
            tile_blue.name = "Blue"
        }
        
        self.tile_red = SKSpriteNode(imageNamed: "square_red")
        if let tile_red = tile_red {
            tile_red.size = CGSize(width: 288/3, height: 320/2.5)
            tile_red.zPosition = 3
        }
        
        self.tile_grey_light = SKSpriteNode(imageNamed: "square_grey_light")
        if let tile_grey_light = tile_grey_light {
            tile_grey_light.size = CGSize(width: 288/3, height: 320/2.5)
            tile_grey_light.zPosition = 1
        }
        
        self.tile_grey_white = SKSpriteNode(imageNamed: "square_grey_white")
        if let tile_grey_white = tile_grey_white {
            tile_grey_white.size = CGSize(width: 288/3, height: 320/2.5)
            tile_grey_white.zPosition = 2
        }
        
        self.tile_grey_blue = SKSpriteNode(imageNamed: "square_grey_blue")
        if let tile_grey_blue = tile_grey_blue {
            tile_grey_blue.size = CGSize(width: 288/3, height: 320/2.5)
            tile_grey_blue.zPosition = 3
        }
        
        self.tile_yuck_one = SKSpriteNode(imageNamed: "square_yuck_one")
        if let tile_yuck_one = tile_yuck_one {
            tile_yuck_one.size = CGSize(width: 288/3, height: 320/2.5)
            tile_yuck_one.zPosition = 1
        }
        
        self.tile_yuck_two = SKSpriteNode(imageNamed: "square_yuck_two")
        if let tile_yuck_two = tile_yuck_two {
            tile_yuck_two.size = CGSize(width: 288/3, height: 320/2.5)
            tile_yuck_two.zPosition = 2
        }
        
        self.tile_yuck_three = SKSpriteNode(imageNamed: "square_yuck_three")
        if let tile_yuck_three = tile_yuck_three {
            tile_yuck_three.size = CGSize(width: 288/3, height: 320/2.5)
            tile_yuck_three.zPosition = 3
        }
        
        // Spinny disks
        
        self.disk_left = SKSpriteNode(texture: disk_frames[0])
        if let disk_left = disk_left {
            disk_left.size = CGSize(width: 291/4, height: 115/3)
            disk_left.zPosition = 3
            myScene!.addChild(disk_left)
        }
        
        
        self.disk_right = SKSpriteNode(texture: disk_frames[0])
        if let disk_right = disk_right {
            disk_right.size = CGSize(width: 291/4, height: 115/3)
            disk_right.zPosition = 3
            myScene!.addChild(disk_right)
        }
        
        disk_left!.run(SKAction.repeatForever(
            SKAction.animate(with: disk_frames,
                             timePerFrame: 0.25,
                             resize: false,
                             restore: true)),
            withKey:"spin_left")
        
        disk_right!.run(SKAction.repeatForever(
            SKAction.animate(with: disk_frames,
                             timePerFrame: 0.25,
                             resize: false,
                             restore: true)),
            withKey:"spin_right")
        
    }
    
    func removeTiles()
    {
        // Delete all existing tiles (except the disks, they're still attached to myscene
        // and don't need re-created.
        
        root!.removeAllChildren()
        

        
    }
    
    
    func flashTiles() {
        guard !UIAccessibility.isReduceMotionEnabled else { return }
        sweepTiles(color: .white)
    }

    func sweepTiles(color: UIColor = .cyan) {
        guard let root else { return }
        let top = root.children.map(\.position.y).max() ?? 0
        for tile in root.children {
            let delay = Double((top - tile.position.y) / CGFloat(GameConstants.gridTileSpacing)) * 0.09
            tile.run(.sequence([
                .wait(forDuration: delay),
                .colorize(with: color, colorBlendFactor: 0.55, duration: 0.13),
                .colorize(withColorBlendFactor: 0, duration: 0.30),
            ]), withKey: "tileSweep")
        }
    }

    func buildDisk() {
      let diskAtlas = SKTextureAtlas(named: "disk")
      var spinFrames: [SKTexture] = []

      let numImages = diskAtlas.textureNames.count
      for i in 1...numImages {
        let diskTextureName = "disk\(i)"
        spinFrames.append(diskAtlas.textureNamed(diskTextureName))
      }
      disk_frames = spinFrames
    }

    
    func flyingDisk( left_side : Bool, qbertpos : (Int, Int))
    {
        let np = CGPoint(x: 0, y: 500-24)
        let fly = SKAction.move(to: np, duration: 1.5)
        
        let vanish = SKAction.fadeOut(withDuration: 0.1)
        
        gamegrid.setTile(X: qbertpos.0, Y: qbertpos.1, tile: gamegrid.empty)
        
        if left_side {
            disk_left?.run(SKAction.sequence([fly, vanish]))
        }
        else
        {
            disk_right?.run(SKAction.sequence([fly, vanish]))
        }
     
    }
    
    
    func generateTile(atPoint pos: CGPoint) {
        
        if tile_round == 1
        {
        if let n = self.tile_yellow?.copy() as! SKSpriteNode? {
            n.position = pos
            root!.addChild(n)
        }
        }
        
        if tile_round == 2
        {
        if let n = self.tile_grey_light?.copy() as! SKSpriteNode? {
            n.position = pos
            root!.addChild(n)
        }
        }
        
        if tile_round == 3
        {
        if let n = self.tile_yuck_one?.copy() as! SKSpriteNode? {
            n.position = pos
            root!.addChild(n)
        }
        }
        
    }
    
    func generateAlternateTile(atPoint position: CGPoint, tile: Int) {
        let prototype: SKSpriteNode?
        switch (tile, tile_round) {
        case (gamegrid.blue, 1): prototype = tile_blue
        case (gamegrid.blue, 2): prototype = tile_grey_white
        case (gamegrid.blue, 3): prototype = tile_yuck_two
        case (gamegrid.red, 1): prototype = tile_red
        case (gamegrid.red, 2): prototype = tile_grey_blue
        case (gamegrid.red, 3): prototype = tile_yuck_three
        default: return
        }
        guard let sprite = prototype?.copy() as? SKSpriteNode, let root else { return }
        sprite.position = position
        root.addChild(sprite)
        if !UIAccessibility.isReduceMotionEnabled {
            sprite.run(.sequence([
                .colorize(with: .white, colorBlendFactor: 0.20, duration: 0.04),
                .colorize(withColorBlendFactor: 0, duration: 0.13),
            ]))
        }
    }

    func drawTiles(round : Int)
    {
        removeTiles()
        
        tile_round = round
        
        for y in 0...6 {
            for x in 0...12 {
                
              
                
                if gamegrid.getTile(X: x, Y: y) == gamegrid.yellow {
                    let p = gamegrid.convertToScreenFromGrid(X: x, Y: y)
                    generateTile(atPoint: CGPoint(x: p.x, y: p.y - 40))
                }
                
                if gamegrid.getTile(X: x, Y: y) == gamegrid.diskLeft { // a disk
                    let p = gamegrid.convertToScreenFromGrid(X: x, Y: y)
                    disk_left!.position = CGPoint(x: p.x, y: p.y - 24)
                   disk_left!.run(SKAction.fadeIn(withDuration: 1.0))
                    
                }
                
                if gamegrid.getTile(X: x, Y: y) == gamegrid.diskRight { // Right disk
                    let p = gamegrid.convertToScreenFromGrid(X: x, Y: y)
                    disk_right!.position = CGPoint(x: p.x, y: p.y - 24)
                    disk_right!.run(SKAction.fadeIn(withDuration: 1.0))

                }
                
            }
            //print()
        }
    }
}
