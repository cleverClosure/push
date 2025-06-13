//
//  IndependentBehaviorTests.swift
//  ButtnsTests
//
//  Created by Tim Isaev on 13.06.2025.
//  Copyright © 2025 Tim Isaev. All rights reserved.
//

import Testing
import SpriteKit
@testable import BtnProto

struct IndependentBehaviorTests {
    
    // MARK: - Mock Classes
    
    class MockBehaviorDelegate: BehaviorDelegate {
        var toggledPositions: [[GridPos]] = []
        
        func toggleState(pos: [GridPos]) {
            toggledPositions.append(pos)
        }
    }
    
    // MARK: - BehaviorFactory Tests for Independent Button
    
    @Test func behaviorFactory_independentButton_returnsStdBehavior() {
        let behavior = BehaviorFactory.getBehaviour(.independent, pos: GridPos(1, 1))
        
        // Independent buttons use StdBehavior (same as standard buttons)
        #expect(behavior is StdBehavior)
    }
    
    // MARK: - Independent Button Behavior Tests
    
    @Test func independentBehavior_perform_togglesFourAdjacentButtons() {
        let mockDelegate = MockBehaviorDelegate()
        let behavior = BehaviorFactory.getBehaviour(.independent, pos: GridPos(2, 2))
        behavior.delegate = mockDelegate
        
        behavior.perform()
        
        // Independent buttons toggle adjacent buttons just like standard buttons
        #expect(mockDelegate.toggledPositions.count == 1)
        #expect(mockDelegate.toggledPositions[0].count == 4)
        
        let toggledPositions = mockDelegate.toggledPositions[0]
        let expectedPositions = [
            GridPos(3, 2),  // Down
            GridPos(2, 3),  // Right
            GridPos(1, 2),  // Up
            GridPos(2, 1)   // Left
        ]
        
        for expectedPos in expectedPositions {
            #expect(toggledPositions.contains { $0.row == expectedPos.row && $0.col == expectedPos.col })
        }
    }
    
    @Test func independentBehavior_cornerPosition_handlesCorrectly() {
        let mockDelegate = MockBehaviorDelegate()
        let behavior = BehaviorFactory.getBehaviour(.independent, pos: GridPos(0, 0))
        behavior.delegate = mockDelegate
        
        behavior.perform()
        
        let toggledPositions = mockDelegate.toggledPositions[0]
        #expect(toggledPositions.count == 4)
        
        // Should attempt to toggle all 4 directions, including out-of-bounds
        #expect(toggledPositions.contains { $0.row == 1 && $0.col == 0 })   // Down
        #expect(toggledPositions.contains { $0.row == 0 && $0.col == 1 })   // Right
        #expect(toggledPositions.contains { $0.row == -1 && $0.col == 0 })  // Up (invalid)
        #expect(toggledPositions.contains { $0.row == 0 && $0.col == -1 })  // Left (invalid)
    }
    
    @Test func independentBehavior_doesNotToggleDiagonals() {
        let mockDelegate = MockBehaviorDelegate()
        let behavior = BehaviorFactory.getBehaviour(.independent, pos: GridPos(3, 3))
        behavior.delegate = mockDelegate
        
        behavior.perform()
        
        // Diagonal positions that should NOT be toggled
        let diagonalPositions = [
            GridPos(2, 2),  // Top-left
            GridPos(2, 4),  // Top-right
            GridPos(4, 2),  // Bottom-left
            GridPos(4, 4)   // Bottom-right
        ]
        
        let toggledPositions = mockDelegate.toggledPositions[0]
        for diagonalPos in diagonalPositions {
            #expect(!toggledPositions.contains { $0.row == diagonalPos.row && $0.col == diagonalPos.col })
        }
    }
    
    @Test func independentBehavior_multipleExecutions_consistentPattern() {
        let mockDelegate = MockBehaviorDelegate()
        let behavior = BehaviorFactory.getBehaviour(.independent, pos: GridPos(5, 5))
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
    
    @Test func independentBehavior_withoutDelegate_doesNotCrash() {
        let behavior = BehaviorFactory.getBehaviour(.independent, pos: GridPos(1, 1))
        // No delegate set
        
        // Should not crash when perform is called
        behavior.perform()
        
        // Verify behavior properties
        #expect(behavior.btnPos.row == 1)
        #expect(behavior.btnPos.col == 1)
        #expect(behavior.delegate == nil)
        
        // Independent uses StdBehavior
        #expect(behavior is StdBehavior)
    }
    
    // MARK: - Integration Tests
    
    @Test func independentBehavior_conceptualBehavior() {
        // This test documents the key difference between Independent and Standard buttons
        // Both use StdBehavior (toggle 4 adjacent), but differ in how they respond to being toggled
        
        let behavior = BehaviorFactory.getBehaviour(.independent, pos: GridPos(1, 1))
        
        // Independent buttons CAN toggle other buttons (using StdBehavior)
        #expect(behavior is StdBehavior)
        
        // Note: The key difference is handled in the button's attemptToggle method:
        // - Standard buttons: toggle when adjacent buttons are pressed
        // - Independent buttons: do NOT toggle when adjacent buttons are pressed
        // - Both can be toggled by direct user interaction
    }
    
    @Test func independentBehavior_identicalToStdBehavior() {
        let mockDelegate1 = MockBehaviorDelegate()
        let mockDelegate2 = MockBehaviorDelegate()
        
        let stdBehavior = BehaviorFactory.getBehaviour(.std, pos: GridPos(3, 3))
        let indBehavior = BehaviorFactory.getBehaviour(.independent, pos: GridPos(3, 3))
        
        stdBehavior.delegate = mockDelegate1
        indBehavior.delegate = mockDelegate2
        
        stdBehavior.perform()
        indBehavior.perform()
        
        // Both should produce identical results
        #expect(mockDelegate1.toggledPositions.count == mockDelegate2.toggledPositions.count)
        #expect(mockDelegate1.toggledPositions[0].count == mockDelegate2.toggledPositions[0].count)
        
        for i in 0..<mockDelegate1.toggledPositions[0].count {
            #expect(mockDelegate1.toggledPositions[0][i].row == mockDelegate2.toggledPositions[0][i].row)
            #expect(mockDelegate1.toggledPositions[0][i].col == mockDelegate2.toggledPositions[0][i].col)
        }
    }
}