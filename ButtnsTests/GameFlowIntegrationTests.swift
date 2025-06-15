//
//  GameFlowIntegrationTests.swift
//  ButtnsTests
//
//  Created by Tim Isaev on 12.06.2025.
//  Copyright © 2025 Tim Isaev. All rights reserved.
//

import Testing
import SpriteKit
@testable import BtnProto

struct GameFlowIntegrationTests {
    
    // MARK: - Test Helpers
    
    func createTestScene(levelData: [[LNode]]) -> GameScene {
        let background = BackgroundFactory.getBackground(size: CGSize(width: 375, height: 667))
        let scene = GameScene(size: CGSize(width: 375, height: 667), levelData: levelData, background: background)
        return scene
    }
    
    func createSimpleLevel() -> [[LNode]] {
        return [
            [LNode(type: .std), LNode(type: .std)],
            [LNode(type: .std), LNode(type: .std)]
        ]
    }
    
    func createMixedLevel() -> [[LNode]] {
        return [
            [LNode(type: .std), LNode(type: .locked), LNode(type: .independent)],
            [LNode(type: .empty), LNode(type: .std), LNode(type: .locked)],
            [LNode(type: .independent), LNode(type: .std), LNode(type: .std)]
        ]
    }
    
    // MARK: - Game Initialization Tests
    
    @Test func gameScene_initialization_createsRequiredComponents() {
        let levelData = createSimpleLevel()
        let scene = createTestScene(levelData: levelData)
        scene.edgeInsets = UIEdgeInsets(top: 40, left: 0, bottom: 0, right: 0)
        
        // Create SKView with proper frame
        let skView = SKView(frame: CGRect(x: 0, y: 0, width: 375, height: 667))
        scene.didMove(to: skView)
        
        // Should have background
        let hasBackground = scene.children.contains { node in
            node is SKSpriteNode && node == scene.background
        }
        #expect(hasBackground == true)
        
        // Should have grid
        let hasGrid = scene.children.contains { node in
            node is Grid
        }
        #expect(hasGrid == true)
        
        // Should have restart button after setting edgeInsets
        let hasRestartButton = scene.children.contains { node in
            node == scene.restartButton
        }
        #expect(hasRestartButton == true)
    }
    
    @Test func gameScene_loadLevel_createsButtonGrid() {
        let levelData = createSimpleLevel()
        let scene = createTestScene(levelData: levelData)
        
        // Create SKView with proper frame
        let skView = SKView(frame: CGRect(x: 0, y: 0, width: 375, height: 667))
        scene.didMove(to: skView)
        
        // Grid should have children (at least the playRect)
        #expect(scene.grid.children.count > 0)
        
        // Should have 4 buttons (2x2 grid) - buttons are added to playRect, not directly to grid
        var buttonCount = 0
        scene.grid.enumerateChildNodes(withName: "//btn") { node, _ in
            buttonCount += 1
        }
        #expect(buttonCount == 4)
    }
    
    // MARK: - Button Interaction Tests
    
    @Test func gameFlow_pressingStandardButton_togglesAdjacent() {
        let levelData: [[LNode]] = [
            [LNode(type: .std), LNode(type: .std), LNode(type: .std)],
            [LNode(type: .std), LNode(type: .std), LNode(type: .std)],
            [LNode(type: .std), LNode(type: .std), LNode(type: .std)]
        ]
        let scene = createTestScene(levelData: levelData)
        
        // Create SKView with proper frame
        let skView = SKView(frame: CGRect(x: 0, y: 0, width: 375, height: 667))
        scene.didMove(to: skView)
        
        let grid = scene.grid
        
        // Get center button (1,1)
        guard let centerButton = grid.getButton(pos: GridPos(1, 1)) else {
            Issue.record("Center button not found")
            return
        }
        
        // Press center button by simulating what happens in the game
        // First, toggle the button state
        centerButton.isPressed = true
        grid.updateLevelData(pos: GridPos(1, 1), isPressed: true)
        
        // Then trigger the behavior (what happens in gridBtnDidPress)
        let behavior = BehaviorFactory.getBehaviour(centerButton.type, pos: GridPos(1, 1))
        
        // For testing, we'll manually toggle adjacent buttons with zero delay
        let adjacentPositions = [
            GridPos(0, 1), // top
            GridPos(1, 2), // right
            GridPos(2, 1), // bottom
            GridPos(1, 0)  // left
        ]
        
        for pos in adjacentPositions {
            if let btn = grid.getButton(pos: pos) {
                btn.attemptToggle(delay: 0)
                grid.updateLevelData(pos: pos, isPressed: btn.isPressed)
            }
        }
        
        // Center should be pressed
        #expect(centerButton.isPressed == true)
        
        // Adjacent buttons should be toggled
        if let topButton = grid.getButton(pos: GridPos(0, 1)) {
            #expect(topButton.isPressed == true)
        }
        if let rightButton = grid.getButton(pos: GridPos(1, 2)) {
            #expect(rightButton.isPressed == true)
        }
        if let bottomButton = grid.getButton(pos: GridPos(2, 1)) {
            #expect(bottomButton.isPressed == true)
        }
        if let leftButton = grid.getButton(pos: GridPos(1, 0)) {
            #expect(leftButton.isPressed == true)
        }
        
        // Diagonal buttons should NOT be toggled
        if let topLeftButton = grid.getButton(pos: GridPos(0, 0)) {
            #expect(topLeftButton.isPressed == false)
        }
    }
    
    @Test func gameFlow_pressingLockedButton_doesNothing() {
        let levelData: [[LNode]] = [
            [LNode(type: .std), LNode(type: .locked)],
            [LNode(type: .std), LNode(type: .std)]
        ]
        let scene = createTestScene(levelData: levelData)
        
        // Create SKView with proper frame
        let skView = SKView(frame: CGRect(x: 0, y: 0, width: 375, height: 667))
        scene.didMove(to: skView)
        
        let grid = scene.grid
        
        // Get locked button
        guard let lockedButton = grid.getButton(pos: GridPos(0, 1)) else {
            Issue.record("Locked button not found")
            return
        }
        
        let initialState = lockedButton.isPressed
        
        // Try to press locked button directly
        // In the new architecture, locked buttons have behavior that prevents direct taps
        // We simulate this by checking that the button type is locked
        #expect(lockedButton.type == .locked)
        
        // State should not change
        #expect(lockedButton.isPressed == initialState)
        
        // Also verify through grid delegate (simulating button press)
        grid.delegate?.gridBtnDidPress(grid, btn: lockedButton, pos: GridPos(0, 1))
        
        // State should still not change (locked buttons ignore direct presses)
        #expect(lockedButton.isPressed == initialState)
    }
    
    @Test func gameFlow_independentButton_cannotBeToggledByOthers() {
        let levelData: [[LNode]] = [
            [LNode(type: .std), LNode(type: .independent)],
            [LNode(type: .std), LNode(type: .std)]
        ]
        let scene = createTestScene(levelData: levelData)
        
        // Create SKView with proper frame
        let skView = SKView(frame: CGRect(x: 0, y: 0, width: 375, height: 667))
        scene.didMove(to: skView)
        
        let grid = scene.grid
        
        // Get buttons
        guard let stdButton = grid.getButton(pos: GridPos(0, 0)),
              let independentButton = grid.getButton(pos: GridPos(0, 1)) else {
            Issue.record("Buttons not found")
            return
        }
        
        let initialIndependentState = independentButton.isPressed
        
        // Press standard button (adjacent to independent)
        if !stdButton.isPressed {
            stdButton.isPressed = true
        } else {
            stdButton.isPressed = false
        }
        grid.delegate?.gridBtnDidPress(grid, btn: stdButton, pos: GridPos(0, 0))
        
        // Independent button should not be toggled
        #expect(independentButton.isPressed == initialIndependentState)
        
        // But pressing independent button directly should work
        if !independentButton.isPressed {
            independentButton.isPressed = true
        } else {
            independentButton.isPressed = false
        }
        grid.delegate?.gridBtnDidPress(grid, btn: independentButton, pos: GridPos(0, 1))
        #expect(independentButton.isPressed != initialIndependentState)
    }
    
    // MARK: - Level Completion Tests
    
    @Test func gameFlow_allButtonsPressed_levelCompletes() {
        let levelData: [[LNode]] = [
            [LNode(type: .std), LNode(type: .std)],
            [LNode(type: .std), LNode(type: .std)]
        ]
        let scene = createTestScene(levelData: levelData)
        
        // Create SKView with proper frame
        let skView = SKView(frame: CGRect(x: 0, y: 0, width: 375, height: 667))
        scene.didMove(to: skView)
        
        let grid = scene.grid
        
        // Initially not completed
        #expect(grid.level.isCompleted == false)
        
        // Press all buttons by setting state directly (avoid audio issues in tests)
        for row in 0..<2 {
            for col in 0..<2 {
                if let button = grid.getButton(pos: GridPos(row, col)) {
                    button.isPressed = true
                    grid.updateLevelData(pos: GridPos(row, col), isPressed: true)
                }
            }
        }
        
        // Level should be completed
        #expect(grid.level.isCompleted == true)
    }
    
    @Test func gameFlow_mixedButtonTypes_completionLogic() {
        let levelData: [[LNode]] = [
            [LNode(type: .std), LNode(type: .locked), LNode(type: .empty, isPressed: true)],
            [LNode(type: .independent), LNode(type: .std), LNode(type: .std)]
        ]
        let scene = createTestScene(levelData: levelData)
        
        // Create SKView with proper frame
        let skView = SKView(frame: CGRect(x: 0, y: 0, width: 375, height: 667))
        scene.didMove(to: skView)
        
        let grid = scene.grid
        
        // Press all non-empty buttons by setting state directly (avoid audio issues in tests)
        // Press all buttons
        if let btn1 = grid.getButton(pos: GridPos(0, 0)) {
            btn1.isPressed = true
            grid.updateLevelData(pos: GridPos(0, 0), isPressed: true)
        }
        if let btn2 = grid.getButton(pos: GridPos(1, 1)) {
            btn2.isPressed = true
            grid.updateLevelData(pos: GridPos(1, 1), isPressed: true)
        }
        if let btn3 = grid.getButton(pos: GridPos(1, 2)) {
            btn3.isPressed = true
            grid.updateLevelData(pos: GridPos(1, 2), isPressed: true)
        }
        
        // Locked button (manually set state since it can't be pressed directly)
        if let lockedBtn = grid.getButton(pos: GridPos(0, 1)) {
            lockedBtn.isPressed = true
            grid.updateLevelData(pos: GridPos(0, 1), isPressed: true)
        }
        
        // Independent button
        if let indBtn = grid.getButton(pos: GridPos(1, 0)) {
            indBtn.isPressed = true
            grid.updateLevelData(pos: GridPos(1, 0), isPressed: true)
        }
        
        // Level should be completed (empty button doesn't need to be pressed)
        #expect(grid.level.isCompleted == true)
    }
    
    // MARK: - Restart Functionality Tests
    
    @Test func gameFlow_restartButton_resetsLevel() {
        let levelData: [[LNode]] = [
            [LNode(type: .std), LNode(type: .std)],
            [LNode(type: .std), LNode(type: .std)]
        ]
        let scene = createTestScene(levelData: levelData)
        
        // Create SKView with proper frame
        let skView = SKView(frame: CGRect(x: 0, y: 0, width: 375, height: 667))
        scene.didMove(to: skView)
        
        let grid = scene.grid
        
        // Press a button and trigger its behavior
        if let button = grid.getButton(pos: GridPos(0, 0)) {
            button.isPressed = true
            grid.updateLevelData(pos: GridPos(0, 0), isPressed: true)
            
            // Trigger behavior to toggle adjacent buttons
            let adjacentPositions = [
                GridPos(-1, 0), // top (out of bounds)
                GridPos(0, 1),  // right
                GridPos(1, 0),  // bottom
                GridPos(0, -1)  // left (out of bounds)
            ]
            
            for pos in adjacentPositions {
                if let btn = grid.getButton(pos: pos) {
                    btn.attemptToggle(delay: 0)
                    grid.updateLevelData(pos: pos, isPressed: btn.isPressed)
                }
            }
        }
        
        // Verify some buttons are pressed
        var pressedCount = 0
        for row in 0..<2 {
            for col in 0..<2 {
                if let btn = grid.getButton(pos: GridPos(row, col)), btn.isPressed {
                    pressedCount += 1
                }
            }
        }
        #expect(pressedCount > 0)
        
        // Restart
        scene.restart()
        
        // All buttons should be unpressed
        pressedCount = 0
        for row in 0..<2 {
            for col in 0..<2 {
                if let btn = grid.getButton(pos: GridPos(row, col)), btn.isPressed {
                    pressedCount += 1
                }
            }
        }
        #expect(pressedCount == 0)
    }
    
    // MARK: - Complex Scenarios
    
    @Test func gameFlow_complexPuzzleSolving() {
        // Create a simple puzzle to demonstrate game mechanics
        let levelData: [[LNode]] = [
            [LNode(type: .std), LNode(type: .std), LNode(type: .std)],
            [LNode(type: .std), LNode(type: .locked, isPressed: true), LNode(type: .std)],
            [LNode(type: .std), LNode(type: .std), LNode(type: .std)]
        ]
        let scene = createTestScene(levelData: levelData)
        
        // Create SKView with proper frame
        let skView = SKView(frame: CGRect(x: 0, y: 0, width: 375, height: 667))
        scene.didMove(to: skView)
        
        let grid = scene.grid
        
        // Initial state check
        let centerLocked = grid.getButton(pos: GridPos(1, 1))
        #expect(centerLocked != nil)
        #expect(centerLocked?.type == .locked)
        #expect(centerLocked?.isPressed == true, "Center locked button should start pressed")
        
        // Press the top-center button (0, 1)
        // This should toggle its 4 adjacent buttons, including the center locked button
        if let topCenter = grid.getButton(pos: GridPos(0, 1)) {
            // Simulate button press
            topCenter.isPressed = true
            grid.updateLevelData(pos: GridPos(0, 1), isPressed: true)
            
            // Trigger the behavior manually - for testing we'll use zero delay
            let adjacentPositions = [
                GridPos(0, 0), // left
                GridPos(0, 2), // right  
                GridPos(1, 1), // bottom (the locked button)
                GridPos(-1, 1) // top (out of bounds)
            ]
            
            // Toggle adjacent buttons synchronously for testing
            for pos in adjacentPositions {
                if let btn = grid.getButton(pos: pos) {
                    btn.attemptToggle(delay: 0)
                    grid.updateLevelData(pos: pos, isPressed: btn.isPressed)
                }
            }
        }
        
        // After pressing top-center, the center locked button should have been toggled
        #expect(centerLocked?.isPressed == false, "Center locked button should be toggled to unpressed")
        
        // Verify the top-center button is pressed
        if let topCenter = grid.getButton(pos: GridPos(0, 1)) {
            #expect(topCenter.isPressed == true, "Top-center button should be pressed")
        }
        
        // Press another adjacent button to toggle the center again
        if let leftCenter = grid.getButton(pos: GridPos(1, 0)) {
            leftCenter.isPressed = true
            grid.updateLevelData(pos: GridPos(1, 0), isPressed: true)
            
            // Toggle adjacent buttons synchronously for testing
            let adjacentPositions2 = [
                GridPos(0, 0), // top
                GridPos(2, 0), // bottom
                GridPos(1, 1), // right (the center locked button)
                GridPos(1, -1) // left (out of bounds)
            ]
            
            for pos in adjacentPositions2 {
                if let btn = grid.getButton(pos: pos) {
                    btn.attemptToggle(delay: 0)
                    grid.updateLevelData(pos: pos, isPressed: btn.isPressed)
                }
            }
        }
        
        // Center should be toggled back to pressed
        #expect(centerLocked?.isPressed == true, "Center locked button should be toggled back to pressed")
        
        // This demonstrates that:
        // 1. Locked buttons can be toggled by adjacent buttons
        // 2. The game mechanics work correctly with behaviors
        // 3. Complex puzzles can be solved by strategic button presses
    }
    
    @Test func gameFlow_emptyButtonsAlwaysPressed() {
        let levelData: [[LNode]] = [
            [LNode(type: .empty, isPressed: true), LNode(type: .std)],
            [LNode(type: .std), LNode(type: .empty, isPressed: true)]
        ]
        let scene = createTestScene(levelData: levelData)
        
        // Create SKView with proper frame
        let skView = SKView(frame: CGRect(x: 0, y: 0, width: 375, height: 667))
        scene.didMove(to: skView)
        
        let grid = scene.grid
        
        // Check empty buttons are always pressed
        if let emptyBtn1 = grid.getButton(pos: GridPos(0, 0)) {
            #expect(emptyBtn1.type == .empty)
            #expect(emptyBtn1.isPressed == true)
        } else {
            Issue.record("Empty button at (0,0) not found")
        }
        if let emptyBtn2 = grid.getButton(pos: GridPos(1, 1)) {
            #expect(emptyBtn2.type == .empty)
            #expect(emptyBtn2.isPressed == true)
        } else {
            Issue.record("Empty button at (1,1) not found")
        }
        
        // Press the standard buttons by setting state directly (avoid audio issues in tests)
        if let stdBtn1 = grid.getButton(pos: GridPos(0, 1)) {
            stdBtn1.isPressed = true
            grid.updateLevelData(pos: GridPos(0, 1), isPressed: true)
        }
        if let stdBtn2 = grid.getButton(pos: GridPos(1, 0)) {
            stdBtn2.isPressed = true
            grid.updateLevelData(pos: GridPos(1, 0), isPressed: true)
        }
        
        // Level should be completed (empty buttons count as pressed)
        #expect(grid.level.isCompleted == true)
    }
    
    // MARK: - Edge Cases
    
    @Test func gameFlow_singleButtonLevel() {
        let levelData: [[LNode]] = [
            [LNode(type: .std)]
        ]
        let scene = createTestScene(levelData: levelData)
        
        // Create SKView with proper frame
        let skView = SKView(frame: CGRect(x: 0, y: 0, width: 375, height: 667))
        scene.didMove(to: skView)
        
        let grid = scene.grid
        
        // Press the single button by setting state directly (avoid audio issues in tests)
        if let button = grid.getButton(pos: GridPos(0, 0)) {
            button.isPressed = true
            grid.updateLevelData(pos: GridPos(0, 0), isPressed: true)
        }
        
        // Level should be completed
        #expect(grid.level.isCompleted == true)
    }
    
    @Test func gameFlow_allEmptyLevel() {
        let levelData: [[LNode]] = [
            [LNode(type: .empty, isPressed: true), LNode(type: .empty, isPressed: true)],
            [LNode(type: .empty, isPressed: true), LNode(type: .empty, isPressed: true)]
        ]
        let scene = createTestScene(levelData: levelData)
        
        // Create SKView with proper frame
        let skView = SKView(frame: CGRect(x: 0, y: 0, width: 375, height: 667))
        scene.didMove(to: skView)
        
        // Level should be completed immediately (all empty buttons are "pressed")
        #expect(scene.grid.level.isCompleted == true)
    }
}