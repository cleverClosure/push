//
//  LockedBehaviorTests.swift
//  ButtnsTests
//
//  Created by Tim Isaev on 13.06.2025.
//  Copyright © 2025 Tim Isaev. All rights reserved.
//

import Testing
import SpriteKit
@testable import BtnProto

struct LockedBehaviorTests {
    
    // MARK: - Mock Classes
    
    class MockBehaviorDelegate: BehaviorDelegate {
        var toggledPositions: [[GridPos]] = []
        
        func toggleState(pos: [GridPos]) {
            toggledPositions.append(pos)
        }
    }
    
    // MARK: - BehaviorFactory Tests for Locked Button
    
    @Test func behaviorFactory_lockedButton_returnsBaseBehavior() {
        let behavior = BehaviorFactory.getBehaviour(.locked, pos: GridPos(1, 1))
        
        // Locked buttons use base Behavior class (does nothing)
        #expect(type(of: behavior) == Behavior.self)
        #expect(!(behavior is StdBehavior))
    }
    
    // MARK: - Locked Button Behavior Tests
    
    @Test func lockedBehavior_perform_doesNotToggleAnyButtons() {
        let mockDelegate = MockBehaviorDelegate()
        let behavior = BehaviorFactory.getBehaviour(.locked, pos: GridPos(2, 3))
        behavior.delegate = mockDelegate
        
        behavior.perform()
        
        // Locked button behavior should not toggle any positions
        #expect(mockDelegate.toggledPositions.isEmpty)
    }
    
    @Test func lockedBehavior_multiplePerforms_stillDoesNothing() {
        let mockDelegate = MockBehaviorDelegate()
        let behavior = BehaviorFactory.getBehaviour(.locked, pos: GridPos(5, 5))
        behavior.delegate = mockDelegate
        
        // Perform multiple times
        behavior.perform()
        behavior.perform()
        behavior.perform()
        
        // Should still not toggle any positions
        #expect(mockDelegate.toggledPositions.isEmpty)
    }
    
    @Test func lockedBehavior_differentPositions_alwaysDoesNothing() {
        let mockDelegate = MockBehaviorDelegate()
        
        // Test multiple positions
        let positions = [
            GridPos(0, 0),
            GridPos(1, 1),
            GridPos(5, 5),
            GridPos(10, 10),
            GridPos(100, 100)
        ]
        
        for pos in positions {
            let behavior = BehaviorFactory.getBehaviour(.locked, pos: pos)
            behavior.delegate = mockDelegate
            behavior.perform()
        }
        
        // None should toggle any positions
        #expect(mockDelegate.toggledPositions.isEmpty)
    }
    
    @Test func lockedBehavior_withoutDelegate_doesNotCrash() {
        let behavior = BehaviorFactory.getBehaviour(.locked, pos: GridPos(1, 1))
        // No delegate set
        
        // Should not crash when perform is called
        behavior.perform()
        
        // Verify behavior properties remain unchanged
        #expect(behavior.btnPos.row == 1)
        #expect(behavior.btnPos.col == 1)
        #expect(behavior.delegate == nil)
        
        // Locked uses base Behavior class
        #expect(type(of: behavior) == Behavior.self)
    }
    
    // MARK: - Integration Tests
    
    @Test func lockedBehavior_inGameContext_canOnlyBeToggledByOthers() {
        // This test verifies the conceptual behavior of locked buttons
        // In the actual game, locked buttons can be toggled by adjacent buttons
        // but cannot initiate any toggles themselves
        
        let behavior = BehaviorFactory.getBehaviour(.locked, pos: GridPos(1, 1))
        let mockDelegate = MockBehaviorDelegate()
        behavior.delegate = mockDelegate
        
        // When a locked button's behavior is performed
        behavior.perform()
        
        // It should not toggle any other buttons
        #expect(mockDelegate.toggledPositions.isEmpty)
    }
}
