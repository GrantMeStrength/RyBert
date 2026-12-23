//
//  GameGrid.swift
//  RyBert
//
//  Created by John Kennedy on 10/18/21.
//


// Shared game grid accessible to all game classes

import SpriteKit
import GameplayKit

class GameGrid {
    
  
    public let empty = GameConstants.empty
    public let  yellow = GameConstants.yellow
    public let  blue = GameConstants.blue
    public let  red = GameConstants.red
    public let  diskLeft = GameConstants.diskLeft
    public let  diskRight = GameConstants.diskRight
   
    
    private var grid: [[Int]] = []

    func remainingColorChanges(target: Int) -> Int {
        grid.joined().reduce(0) { count, tile in
            count + ((yellow..<target).contains(tile) ? target - tile : 0)
        }
    }

    func advanceTile(X: Int, Y: Int, target: Int) -> Int? {
        let tile = getTile(X: X, Y: Y)
        guard (yellow..<target).contains(tile) else { return nil }
        let next = tile + 1
        setTile(X: X, Y: Y, tile: next)
        return next
    }

    private let level_1 : [[Int]] = [
                                    [0,0,0,0,0,0,1,0,0,0,0,0,0],
                                    [0,0,0,0,0,1,0,1,0,0,0,0,0],
                                    [0,0,0,0,1,0,1,0,1,0,0,0,0],
                                    [0,4,0,1,0,1,0,1,0,1,0,5,0],
                                    [0,0,1,0,1,0,1,0,1,0,1,0,0],
                                    [0,1,0,1,0,1,0,1,0,1,0,1,0],
                                    [1,0,1,0,1,0,1,0,1,0,1,0,1]]
    
    
    private let level_2 : [[Int]] = [
                                    [0,0,0,0,0,0,1,0,0,0,0,0,0],
                                    [0,0,0,0,0,1,0,1,0,0,0,0,0],
                                    [0,0,0,0,1,0,0,0,1,0,0,0,0],
                                    [0,4,0,1,0,0,0,0,0,1,0,5,0],
                                    [0,0,1,0,1,0,0,0,1,0,1,0,0],
                                    [0,1,0,1,0,1,0,1,0,1,0,1,0],
                                    [1,0,1,0,1,0,1,0,1,0,1,0,1]]
    
    private let level_3 : [[Int]] = [
                                    [0,0,0,0,0,0,1,0,0,0,0,0,0],
                                    [0,0,0,0,0,1,0,1,0,0,0,0,0],
                                    [0,0,0,0,1,0,0,0,1,0,0,0,0],
                                    [0,4,0,1,0,0,0,0,0,1,0,5,0],
                                    [0,0,1,0,1,0,0,0,1,0,1,0,0],
                                    [0,1,0,0,0,1,0,1,0,0,0,1,0],
                                    [1,0,1,0,1,0,1,0,1,0,1,0,1]]
  
   
    
    private let x_start = -290
    private let y_start = 350
  
    
    init(withLevel: Int) {
        
      reset(gridlevel: withLevel)
        
    }
    
    func reset(gridlevel: Int) {
        switch gridlevel {
        case 1: grid = level_1
        case 2: grid = level_2
        default: grid = level_3
        }
    }

    func getTile(X: Int, Y: Int) -> Int
    {
        if X < 0 || X > 12 || Y < 0 || Y > 6 { return 0}
        return grid[Y][X]
    }
    
    func setTile(X: Int, Y: Int, tile: Int)
    {
        if X < 0 || X > 12 || Y < 0 || Y > 6 { return }
        grid[Y][X] = tile
    }
    
    func convertToScreenFromGrid(X: Int, Y: Int) -> CGPoint
    {
        let xx = x_start + X * GameConstants.gridTileSpacing/2
        let yy = y_start - Y * GameConstants.gridTileSpacing
        return CGPoint(x: xx, y: yy)
    }
    
    
}
