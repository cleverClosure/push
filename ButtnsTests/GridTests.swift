//
//  GridTests.swift
//  ButtnsTests
//
//  Created by Tim Isaev on 12.06.2025.
//  Copyright © 2025 Tim Isaev. All rights reserved.
//

import Testing
import SpriteKit
@testable import BtnProto

struct GridTests {
    
    // MARK: - Mock Delegates
    
    class MockGridDelegate: GridDelegate {
        var btnPressedCount = 0
        var lastPressedButton: Btn?
        var lastPressedPosition: GridPos?
        
        func gridBtnDidPress(_ grid: Grid, btn: Btn, pos: GridPos) {
            btnPressedCount += 1
            lastPressedButton = btn
            lastPressedPosition = pos
        }
    }
    
    class MockBehaviorDelegate: BehaviorDelegate {
        var toggledPositions: [[GridPos]] = []
        
        func toggleState(pos: [GridPos]) {
            toggledPositions.append(pos)
        }
    }
    
    // MARK: - Helper Methods
    
    func createTestLevel(data: [[LNode]]) -> Level {
        return Level(data: data)
    }
    
    func createTestGrid(levelData: [[LNode]]) -> Grid {
        let grid = Grid()
        grid.setData(levelData)
        return grid
    }
    
    // MARK: - Grid Initialization Tests
    
    @Test func gridInitialization_withValidLevel_createsCorrectStructure() {
        let levelData: [[LNode]] = [
            [LNode(type: .std), LNode(type: .locked)],
            [LNode(type: .independent), LNode(type: .empty)]
        ]
        
        let grid = createTestGrid(levelData: levelData)
        
        #expect(grid.buttons.count == 2)
        #expect(grid.buttons[0].count == 2)
        #expect(grid.buttons[1].count == 2)
    }
    
    @Test func gridInitialization_setsCorrectButtonTypes() {
        let levelData: [[LNode]] = [
            [LNode(type: .std), LNode(type: .locked)],
            [LNode(type: .independent), LNode(type: .empty)]
        ]
        
        let grid = createTestGrid(levelData: levelData)
        
        #expect(grid.buttons[0][0].type == .std)
        #expect(grid.buttons[0][1].type == .locked)
        #expect(grid.buttons[1][0].type == .independent)
        #expect(grid.buttons[1][1].type == .empty)
    }
    
    @Test func gridInitialization_setsCorrectButtonPositions() {
        let levelData: [[LNode]] = [
            [LNode(type: .std), LNode(type: .locked)],
            [LNode(type: .independent), LNode(type: .std)]
        ]
        
        let grid = createTestGrid(levelData: levelData)
        
        #expect(grid.buttons[0][0].pos.row == 0)
        #expect(grid.buttons[0][0].pos.col == 0)
        #expect(grid.buttons[0][1].pos.row == 0)
        #expect(grid.buttons[0][1].pos.col == 1)
        #expect(grid.buttons[1][0].pos.row == 1)
        #expect(grid.buttons[1][0].pos.col == 0)
        #expect(grid.buttons[1][1].pos.row == 1)
        #expect(grid.buttons[1][1].pos.col == 1)
    }
    
    // MARK: - Boundary Checking Tests
    
    @Test func posIsInsideBoundaries_validPositions_returnsTrue() {
        let levelData: [[LNode]] = [
            [LNode(type: .std), LNode(type: .std)],
            [LNode(type: .std), LNode(type: .std)]
        ]
        let grid = createTestGrid(levelData: levelData)
        
        #expect(grid.posIsInsideBoundaries(GridPos(0, 0)) == true)
        #expect(grid.posIsInsideBoundaries(GridPos(0, 1)) == true)
        #expect(grid.posIsInsideBoundaries(GridPos(1, 0)) == true)
        #expect(grid.posIsInsideBoundaries(GridPos(1, 1)) == true)
    }
    
    @Test func posIsInsideBoundaries_negativePositions_returnsFalse() {
        let levelData: [[LNode]] = [[LNode(type: .std)]]
        let grid = createTestGrid(levelData: levelData)
        
        #expect(grid.posIsInsideBoundaries(GridPos(-1, 0)) == false)
        #expect(grid.posIsInsideBoundaries(GridPos(0, -1)) == false)
        #expect(grid.posIsInsideBoundaries(GridPos(-1, -1)) == false)
    }
    
    @Test func posIsInsideBoundaries_outOfBoundsPositions_returnsFalse() {
        let levelData: [[LNode]] = [
            [LNode(type: .std), LNode(type: .std)],
            [LNode(type: .std), LNode(type: .std)]
        ]
        let grid = createTestGrid(levelData: levelData)
        
        #expect(grid.posIsInsideBoundaries(GridPos(2, 0)) == false)
        #expect(grid.posIsInsideBoundaries(GridPos(0, 2)) == false)
        #expect(grid.posIsInsideBoundaries(GridPos(2, 2)) == false)
        #expect(grid.posIsInsideBoundaries(GridPos(100, 100)) == false)
    }
    
    @Test func posIsInsideBoundaries_edgePositions_correctlyHandled() {
        let levelData: [[LNode]] = [
            [LNode(type: .std), LNode(type: .std), LNode(type: .std)],
            [LNode(type: .std), LNode(type: .std), LNode(type: .std)],
            [LNode(type: .std), LNode(type: .std), LNode(type: .std)]
        ]
        let grid = createTestGrid(levelData: levelData)
        
        // Valid edge positions
        #expect(grid.posIsInsideBoundaries(GridPos(0, 0)) == true)  // Top-left
        #expect(grid.posIsInsideBoundaries(GridPos(0, 2)) == true)  // Top-right
        #expect(grid.posIsInsideBoundaries(GridPos(2, 0)) == true)  // Bottom-left
        #expect(grid.posIsInsideBoundaries(GridPos(2, 2)) == true)  // Bottom-right
        
        // Just outside edges
        #expect(grid.posIsInsideBoundaries(GridPos(-1, 1)) == false)
        #expect(grid.posIsInsideBoundaries(GridPos(3, 1)) == false)
        #expect(grid.posIsInsideBoundaries(GridPos(1, -1)) == false)
        #expect(grid.posIsInsideBoundaries(GridPos(1, 3)) == false)
    }
    
    // MARK: - Button Retrieval Tests
    
    @Test func getButton_validPosition_returnsCorrectButton() {
        let levelData: [[LNode]] = [
            [LNode(type: .std), LNode(type: .locked)],
            [LNode(type: .independent), LNode(type: .empty)]
        ]
        let grid = createTestGrid(levelData: levelData)
        
        let btn00 = grid.getButton(pos: GridPos(0, 0))
        let btn01 = grid.getButton(pos: GridPos(0, 1))
        let btn10 = grid.getButton(pos: GridPos(1, 0))
        let btn11 = grid.getButton(pos: GridPos(1, 1))
        
        #expect(btn00?.type == .std)
        #expect(btn01?.type == .locked)
        #expect(btn10?.type == .independent)
        #expect(btn11?.type == .empty)
    }
    
    @Test func getButton_invalidPosition_returnsNil() {
        let levelData: [[LNode]] = [[LNode(type: .std)]]
        let grid = createTestGrid(levelData: levelData)
        
        #expect(grid.getButton(pos: GridPos(-1, 0)) == nil)
        #expect(grid.getButton(pos: GridPos(0, -1)) == nil)
        #expect(grid.getButton(pos: GridPos(1, 0)) == nil)
        #expect(grid.getButton(pos: GridPos(0, 1)) == nil)
    }
    
    // MARK: - State Management Tests
    
    @Test func updateLevelData_syncsButtonStates() {
        let levelData: [[LNode]] = [
            [LNode(type: .std), LNode(type: .locked)],
            [LNode(type: .independent), LNode(type: .std)]
        ]
        let grid = createTestGrid(levelData: levelData)
        
        // Update level data
        grid.updateLevelData(pos: GridPos(0, 0), isPressed: true)
        grid.updateLevelData(pos: GridPos(1, 1), isPressed: true)
        
        // Check level data is updated
        #expect(grid.level.data[0][0].isPressed == true)
        #expect(grid.level.data[0][1].isPressed == false)
        #expect(grid.level.data[1][0].isPressed == false)
        #expect(grid.level.data[1][1].isPressed == true)
    }
    
    @Test func updateLevelData_handlesInvalidPositions() {
        let levelData: [[LNode]] = [[LNode(type: .std)]]
        let grid = createTestGrid(levelData: levelData)
        
        // Should not crash on invalid positions
        grid.updateLevelData(pos: GridPos(-1, 0), isPressed: true)
        grid.updateLevelData(pos: GridPos(10, 10), isPressed: true)
        
        // Original data should be unchanged
        #expect(grid.level.data[0][0].isPressed == false)
    }
    
    // MARK: - Delegate Tests
    
    @Test func btnDidPress_notifiesDelegate() {
        let levelData: [[LNode]] = [[LNode(type: .std)]]
        let grid = createTestGrid(levelData: levelData)
        let mockDelegate = MockGridDelegate()
        grid.delegate = mockDelegate
        
        let button = grid.buttons[0][0]
        grid.btnDidPress(button, levelPos: GridPos(0, 0), isPressed: true)
        
        #expect(mockDelegate.btnPressedCount == 1)
        #expect(mockDelegate.lastPressedButton === button)
        #expect(mockDelegate.lastPressedPosition?.row == 0)
        #expect(mockDelegate.lastPressedPosition?.col == 0)
    }
    
    @Test func btnDidPress_updatesLevelData() {
        let levelData: [[LNode]] = [[LNode(type: .std), LNode(type: .locked)]]
        let grid = createTestGrid(levelData: levelData)
        
        // Initially unpressed
        #expect(grid.level.data[0][0].isPressed == false)
        
        // Press button
        let button = grid.buttons[0][0]
        grid.btnDidPress(button, levelPos: GridPos(0, 0), isPressed: true)
        
        // Level data should be updated
        #expect(grid.level.data[0][0].isPressed == true)
    }
    
    // MARK: - Behavior Execution Tests
    
    @Test func performBehavior_setsDelegate() {
        let levelData: [[LNode]] = [[LNode(type: .std)]]
        let grid = createTestGrid(levelData: levelData)
        
        let behavior = Behavior(pos: GridPos(0, 0))
        grid.performBehavior(behavior)
        
        // Verify delegate is set (can't use === with protocol types)
        #expect(behavior.delegate != nil)
    }
    
    @Test func toggleState_attemptsToggleOnValidPositions() {
        let levelData: [[LNode]] = [
            [LNode(type: .std), LNode(type: .std)],
            [LNode(type: .std), LNode(type: .std)]
        ]
        let grid = createTestGrid(levelData: levelData)
        
        // Get buttons before toggling to track state changes
        let btn00 = grid.getButton(pos: GridPos(0, 0))
        let btn01 = grid.getButton(pos: GridPos(0, 1))
        
        // Store initial states
        let initial00 = btn00?.isPressed ?? false
        let initial01 = btn01?.isPressed ?? false
        
        // Initial buttons should be unpressed (false)
        #expect(initial00 == false)
        #expect(initial01 == false)
        
        // Toggle multiple positions with zero delay for synchronous testing
        grid.toggleState(pos: [GridPos(0, 0), GridPos(0, 1)], initialDelay: 0)
        
        // After toggle, buttons should be pressed (true)
        #expect(btn00?.isPressed == true)
        #expect(btn01?.isPressed == true)
        
        // Level data should also be updated to pressed (true)
        #expect(grid.level.data[0][0].isPressed == true)
        #expect(grid.level.data[0][1].isPressed == true)
    }
    
    @Test func toggleState_ignoresInvalidPositions() {
        let levelData: [[LNode]] = [[LNode(type: .std)]]
        let grid = createTestGrid(levelData: levelData)
        
        // Get the valid button to ensure it's not affected
        let validButton = grid.getButton(pos: GridPos(0, 0))
        let initialPressed = validButton?.isPressed ?? false
        
        // Toggle invalid positions should not crash
        grid.toggleState(pos: [GridPos(-1, -1), GridPos(10, 10)])
        
        // Valid button should not be affected
        #expect(validButton?.isPressed == initialPressed)
        
        // Level data should also remain unchanged
        #expect(grid.level.data[0][0].isPressed == initialPressed)
    }
    
    // MARK: - Complex Grid Scenarios
    
    @Test func gridWithMixedButtons_initializesCorrectly() {
        let levelData: [[LNode]] = [
            [LNode(type: .std, isPressed: false), LNode(type: .locked, isPressed: false), LNode(type: .independent, isPressed: false)],
            [LNode(type: .empty, isPressed: true), LNode(type: .std, isPressed: true), LNode(type: .empty, isPressed: true)],
            [LNode(type: .independent, isPressed: true), LNode(type: .locked, isPressed: true), LNode(type: .std, isPressed: false)]
        ]
        let grid = createTestGrid(levelData: levelData)
        
        // Verify all buttons are created with correct types
        #expect(grid.buttons[0][0].type == .std)
        #expect(grid.buttons[0][1].type == .locked)
        #expect(grid.buttons[0][2].type == .independent)
        
        #expect(grid.buttons[1][0].type == .empty)
        #expect(grid.buttons[1][1].type == .std)
        #expect(grid.buttons[1][2].type == .empty)
        
        #expect(grid.buttons[2][0].type == .independent)
        #expect(grid.buttons[2][1].type == .locked)
        #expect(grid.buttons[2][2].type == .std)
    }
    
    @Test func largeGrid_handlesCorrectly() {
        var levelData: [[LNode]] = []
        for i in 0..<10 {
            var row: [LNode] = []
            for j in 0..<10 {
                // Create a pattern of different button types
                let buttonType = BtnType(rawValue: (i + j) % 4) ?? .empty
                row.append(LNode(type: buttonType))
            }
            levelData.append(row)
        }
        
        let grid = createTestGrid(levelData: levelData)
        
        #expect(grid.buttons.count == 10)
        #expect(grid.buttons[0].count == 10)
        #expect(grid.buttons[9].count == 10)
        
        // Verify boundary checking works for large grid
        #expect(grid.posIsInsideBoundaries(GridPos(0, 0)) == true)
        #expect(grid.posIsInsideBoundaries(GridPos(9, 9)) == true)
        #expect(grid.posIsInsideBoundaries(GridPos(10, 10)) == false)
    }
    
    @Test func restoreLevel_resetsButtonStates() {
        let initialData: [[LNode]] = [
            [LNode(type: .std, isPressed: false), LNode(type: .locked, isPressed: false)]
        ]
        let grid = createTestGrid(levelData: initialData)
        
        // Modify the level
        grid.updateLevelData(pos: GridPos(0, 0), isPressed: true)
        #expect(grid.level.data[0][0].isPressed == true)
        
        // Restore level
        let restoreData: [[LNode]] = [
            [LNode(type: .std, isPressed: false), LNode(type: .locked, isPressed: false)]
        ]
        grid.restoreLevel(restoreData)
        
        // Should be back to original state
        #expect(grid.level.data[0][0].isPressed == false)
        #expect(grid.level.data[0][1].isPressed == false)
    }
}