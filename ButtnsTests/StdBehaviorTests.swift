//
//  StdBehaviorTests.swift
//  ButtnsTests
//
//  Created by Tim Isaev on 12.06.2025.
//  Copyright © 2025 Tim Isaev. All rights reserved.
//

import Testing
import SpriteKit
@testable import BtnProto

struct StdBehaviorTests {
    
    // MARK: - Mock Classes
    
    class MockBehaviorDelegate: BehaviorDelegate {
        var toggledPositions: [[GridPos]] = []
        
        func toggleState(pos: [GridPos]) {
            toggledPositions.append(pos)
        }
    }
    
    class MockButton: SKShapeNode, Btn {
        var pos: GridPos
        var isPressed: Bool = false
        var delegate: BtnDelegate?
        var type: BtnType
        var attemptToggleCalled = false
        var attemptToggleDelay: Double?
        
        init(pos: GridPos, type: BtnType = .std) {
            self.pos = pos
            self.type = type
            super.init()
        }
        
        required init?(coder aDecoder: NSCoder) {
            fatalError("init(coder:) has not been implemented")
        }
        
        func attemptToggle(delay: Double) {
            attemptToggleCalled = true
            attemptToggleDelay = delay
            isPressed.toggle()
        }
    }
    
    // MARK: - BehaviorFactory Tests for Std Button
    
    @Test func behaviorFactory_standardButton_returnsStdBehavior() {
        let behavior = BehaviorFactory.getBehaviour(.std, pos: GridPos(1, 1))
        
        #expect(behavior is StdBehavior)
    }
    
    // MARK: - Standard Behavior Tests
    
    @Test func stdBehavior_perform_togglesFourAdjacentButtons() {
        let mockDelegate = MockBehaviorDelegate()
        let behavior = StdBehavior(pos: GridPos(1, 1))
        behavior.delegate = mockDelegate
        
        behavior.perform()
        
        #expect(mockDelegate.toggledPositions.count == 1)
        #expect(mockDelegate.toggledPositions[0].count == 4)
        
        // Check that all 4 adjacent positions are toggled
        let toggledPositions = mockDelegate.toggledPositions[0]
        let expectedPositions = [
            GridPos(2, 1),  // Down
            GridPos(1, 2),  // Right
            GridPos(0, 1),  // Up
            GridPos(1, 0)   // Left
        ]
        
        for expectedPos in expectedPositions {
            #expect(toggledPositions.contains { $0.row == expectedPos.row && $0.col == expectedPos.col })
        }
    }
    
    @Test func stdBehavior_cornerButton_togglesAllFourDirections() {
        let mockDelegate = MockBehaviorDelegate()
        let behavior = StdBehavior(pos: GridPos(0, 0))  // Top-left corner
        behavior.delegate = mockDelegate
        
        behavior.perform()
        
        // Corner button should still attempt to toggle 4 positions
        // Grid will handle boundary checking
        #expect(mockDelegate.toggledPositions.count == 1)
        #expect(mockDelegate.toggledPositions[0].count == 4)
        
        // Should attempt to toggle:
        let toggledPositions = mockDelegate.toggledPositions[0]
        #expect(toggledPositions.contains { $0.row == 1 && $0.col == 0 })   // Down
        #expect(toggledPositions.contains { $0.row == 0 && $0.col == 1 })   // Right
        #expect(toggledPositions.contains { $0.row == -1 && $0.col == 0 })  // Up (invalid)
        #expect(toggledPositions.contains { $0.row == 0 && $0.col == -1 })  // Left (invalid)
    }
    
    @Test func stdBehavior_doesNotToggleDiagonals() {
        let mockDelegate = MockBehaviorDelegate()
        let behavior = StdBehavior(pos: GridPos(1, 1))
        behavior.delegate = mockDelegate
        
        behavior.perform()
        
        // Diagonal positions that should NOT be toggled
        let diagonalPositions = [
            GridPos(0, 0),  // Top-left
            GridPos(0, 2),  // Top-right
            GridPos(2, 0),  // Bottom-left
            GridPos(2, 2)   // Bottom-right
        ]
        
        let toggledPositions = mockDelegate.toggledPositions[0]
        for diagonalPos in diagonalPositions {
            #expect(!toggledPositions.contains { $0.row == diagonalPos.row && $0.col == diagonalPos.col })
        }
    }
    
    // MARK: - Behavior Pattern Tests
    
    @Test func stdBehavior_multipleExecutions_maintainsPattern() {
        let mockDelegate = MockBehaviorDelegate()
        let behavior = StdBehavior(pos: GridPos(2, 2))
        behavior.delegate = mockDelegate
        
        // Execute multiple times
        behavior.perform()
        let firstExecution = mockDelegate.toggledPositions[0]
        
        mockDelegate.toggledPositions.removeAll()
        
        behavior.perform()
        let secondExecution = mockDelegate.toggledPositions[0]
        
        // Should toggle same positions in same order
        #expect(firstExecution.count == secondExecution.count)
        for i in 0..<firstExecution.count {
            #expect(firstExecution[i].row == secondExecution[i].row)
            #expect(firstExecution[i].col == secondExecution[i].col)
        }
    }
    
    @Test func stdBehavior_differentPositions_togglesCorrectNeighbors() {
        let mockDelegate = MockBehaviorDelegate()
        
        // Test position (3, 4)
        let behavior1 = StdBehavior(pos: GridPos(3, 4))
        behavior1.delegate = mockDelegate
        behavior1.perform()
        
        let toggledFor34 = mockDelegate.toggledPositions[0]
        let expectedFor34 = [
            GridPos(4, 4),  // Down
            GridPos(3, 5),  // Right
            GridPos(2, 4),  // Up
            GridPos(3, 3)   // Left
        ]
        
        for expectedPos in expectedFor34 {
            #expect(toggledFor34.contains { $0.row == expectedPos.row && $0.col == expectedPos.col })
        }
        
        // Test different position (5, 2)
        mockDelegate.toggledPositions.removeAll()
        let behavior2 = StdBehavior(pos: GridPos(5, 2))
        behavior2.delegate = mockDelegate
        behavior2.perform()
        
        let toggledFor52 = mockDelegate.toggledPositions[0]
        let expectedFor52 = [
            GridPos(6, 2),  // Down
            GridPos(5, 3),  // Right
            GridPos(4, 2),  // Up
            GridPos(5, 1)   // Left
        ]
        
        for expectedPos in expectedFor52 {
            #expect(toggledFor52.contains { $0.row == expectedPos.row && $0.col == expectedPos.col })
        }
    }
    
    // MARK: - Edge Cases
    
    @Test func stdBehavior_largeCoordinates_handlesCorrectly() {
        let mockDelegate = MockBehaviorDelegate()
        let behavior = StdBehavior(pos: GridPos(999, 999))
        behavior.delegate = mockDelegate
        
        behavior.perform()
        
        let toggledPositions = mockDelegate.toggledPositions[0]
        #expect(toggledPositions.count == 4)
        #expect(toggledPositions.contains { $0.row == 1000 && $0.col == 999 })
        #expect(toggledPositions.contains { $0.row == 999 && $0.col == 1000 })
        #expect(toggledPositions.contains { $0.row == 998 && $0.col == 999 })
        #expect(toggledPositions.contains { $0.row == 999 && $0.col == 998 })
    }
    
    @Test func stdBehavior_zeroPosition_handlesCorrectly() {
        let mockDelegate = MockBehaviorDelegate()
        let behavior = StdBehavior(pos: GridPos(0, 0))
        behavior.delegate = mockDelegate
        
        behavior.perform()
        
        let toggledPositions = mockDelegate.toggledPositions[0]
        // Should still attempt all 4 directions, including negative positions
        #expect(toggledPositions.count == 4)
        #expect(toggledPositions.contains { $0.row == 1 && $0.col == 0 })   // Down
        #expect(toggledPositions.contains { $0.row == 0 && $0.col == 1 })   // Right
        #expect(toggledPositions.contains { $0.row == -1 && $0.col == 0 })  // Up (will be invalid)
        #expect(toggledPositions.contains { $0.row == 0 && $0.col == -1 })  // Left (will be invalid)
    }
    
    // MARK: - Behavior Delegate Integration
    
    @Test func behaviorExecution_delegateReceivesAllCalls() {
        let mockDelegate = MockBehaviorDelegate()
        let behavior = StdBehavior(pos: GridPos(5, 5))
        behavior.delegate = mockDelegate
        
        behavior.perform()
        
        // Verify delegate received exactly 1 call with 4 positions
        #expect(mockDelegate.toggledPositions.count == 1)
        #expect(mockDelegate.toggledPositions[0].count == 4)
    }
    
    @Test func behavior_withoutDelegate_doesNotCrash() {
        let behavior = StdBehavior(pos: GridPos(1, 1))
        // No delegate set
        
        // Should not crash when perform is called
        behavior.perform()
        
        // Verify behavior still has correct position
        #expect(behavior.btnPos.row == 1)
        #expect(behavior.btnPos.col == 1)
        
        // Delegate should remain nil
        #expect(behavior.delegate == nil)
    }
}