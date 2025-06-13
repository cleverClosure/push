//
//  EmptyBehaviorTests.swift
//  ButtnsTests
//
//  Created by Tim Isaev on 13.06.2025.
//  Copyright © 2025 Tim Isaev. All rights reserved.
//

import Testing
import SpriteKit
@testable import BtnProto

struct EmptyBehaviorTests {
    
    // MARK: - Mock Classes
    
    class MockBehaviorDelegate: BehaviorDelegate {
        var toggledPositions: [[GridPos]] = []
        
        func toggleState(pos: [GridPos]) {
            toggledPositions.append(pos)
        }
    }
    
    // MARK: - BehaviorFactory Tests for Empty Button
    
    @Test func behaviorFactory_emptyButton_returnsBaseBehavior() {
        let behavior = BehaviorFactory.getBehaviour(.empty, pos: GridPos(1, 1))
        
        // Empty buttons use base Behavior class (does nothing)
        #expect(type(of: behavior) == Behavior.self)
        #expect(!(behavior is StdBehavior))
    }
    
    // MARK: - Empty Button Behavior Tests
    
    @Test func emptyBehavior_perform_doesNotToggleAnyButtons() {
        let mockDelegate = MockBehaviorDelegate()
        let behavior = BehaviorFactory.getBehaviour(.empty, pos: GridPos(0, 0))
        behavior.delegate = mockDelegate
        
        behavior.perform()
        
        // Empty button behavior should not toggle any positions
        #expect(mockDelegate.toggledPositions.isEmpty)
    }
    
    @Test func emptyBehavior_multiplePerforms_stillDoesNothing() {
        let mockDelegate = MockBehaviorDelegate()
        let behavior = BehaviorFactory.getBehaviour(.empty, pos: GridPos(3, 3))
        behavior.delegate = mockDelegate
        
        // Perform multiple times
        for _ in 0..<10 {
            behavior.perform()
        }
        
        // Should still not toggle any positions
        #expect(mockDelegate.toggledPositions.isEmpty)
    }
    
    @Test func emptyBehavior_differentPositions_alwaysDoesNothing() {
        let mockDelegate = MockBehaviorDelegate()
        
        // Test various positions including edge cases
        let positions = [
            GridPos(0, 0),      // Top-left corner
            GridPos(0, 5),      // Top edge
            GridPos(5, 0),      // Left edge
            GridPos(5, 5),      // Center
            GridPos(10, 10),    // Larger coordinates
            GridPos(999, 999)   // Very large coordinates
        ]
        
        for pos in positions {
            let behavior = BehaviorFactory.getBehaviour(.empty, pos: pos)
            behavior.delegate = mockDelegate
            behavior.perform()
        }
        
        // None should toggle any positions
        #expect(mockDelegate.toggledPositions.isEmpty)
    }
    
    @Test func emptyBehavior_withoutDelegate_doesNotCrash() {
        let behavior = BehaviorFactory.getBehaviour(.empty, pos: GridPos(1, 1))
        // No delegate set
        
        // Should not crash when perform is called
        behavior.perform()
        
        // Verify behavior properties are intact
        #expect(behavior.btnPos.row == 1)
        #expect(behavior.btnPos.col == 1)
        #expect(behavior.delegate == nil)
        
        // Empty behavior should be base Behavior class
        #expect(type(of: behavior) == Behavior.self)
    }
    
    // MARK: - Base Behavior Tests
    
    @Test func baseBehavior_perform_doesNothing() {
        // Test the base Behavior class directly (used by both Empty and Locked)
        let mockDelegate = MockBehaviorDelegate()
        let behavior = Behavior(pos: GridPos(1, 1))
        behavior.delegate = mockDelegate
        
        behavior.perform()
        
        #expect(mockDelegate.toggledPositions.isEmpty)
    }
    
    @Test func baseBehavior_storesPosition() {
        let pos = GridPos(7, 9)
        let behavior = Behavior(pos: pos)
        
        #expect(behavior.btnPos.row == 7)
        #expect(behavior.btnPos.col == 9)
    }
    
    // MARK: - Integration Tests
    
    @Test func emptyBehavior_conceptualBehavior() {
        // This test documents the behavior of empty buttons in the game
        
        let behavior = BehaviorFactory.getBehaviour(.empty, pos: GridPos(1, 1))
        let mockDelegate = MockBehaviorDelegate()
        behavior.delegate = mockDelegate
        
        // Empty buttons represent empty grid spaces
        behavior.perform()
        
        // They should not affect any other buttons
        #expect(mockDelegate.toggledPositions.isEmpty)
        
        // Note: In the actual game, EmptyBtn has isPressed = true by default
        // This represents that empty spaces are always "completed" for level completion
    }
    
    @Test func emptyAndLockedBehaviors_areIdentical() {
        // Both Empty and Locked buttons use the base Behavior class
        let emptyBehavior = BehaviorFactory.getBehaviour(.empty, pos: GridPos(1, 1))
        let lockedBehavior = BehaviorFactory.getBehaviour(.locked, pos: GridPos(1, 1))
        
        // Both should be base Behavior class
        #expect(type(of: emptyBehavior) == Behavior.self)
        #expect(type(of: lockedBehavior) == Behavior.self)
        #expect(type(of: emptyBehavior) == type(of: lockedBehavior))
    }
}