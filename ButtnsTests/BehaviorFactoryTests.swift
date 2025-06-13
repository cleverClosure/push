//
//  BehaviorFactoryTests.swift
//  ButtnsTests
//
//  Created by Tim Isaev on 13.06.2025.
//  Copyright © 2025 Tim Isaev. All rights reserved.
//

import Testing
@testable import BtnProto

struct BehaviorFactoryTests {
    
    // MARK: - Factory Method Tests
    
    @Test func behaviorFactory_allButtonTypes_returnsCorrectBehaviors() {
        // Test all button types return expected behavior classes
        
        let stdBehavior = BehaviorFactory.getBehaviour(.std, pos: GridPos(0, 0))
        #expect(stdBehavior is StdBehavior)
        
        let lockedBehavior = BehaviorFactory.getBehaviour(.locked, pos: GridPos(0, 0))
        #expect(type(of: lockedBehavior) == Behavior.self)
        #expect(!(lockedBehavior is StdBehavior))
        
        let independentBehavior = BehaviorFactory.getBehaviour(.independent, pos: GridPos(0, 0))
        #expect(independentBehavior is StdBehavior)
        
        let emptyBehavior = BehaviorFactory.getBehaviour(.empty, pos: GridPos(0, 0))
        #expect(type(of: emptyBehavior) == Behavior.self)
        #expect(!(emptyBehavior is StdBehavior))
    }
    
    @Test func behaviorFactory_preservesPosition() {
        // Test that factory correctly sets position for all behavior types
        
        let testPosition = GridPos(5, 7)
        
        let behaviors: [(BtnType, Behavior)] = [
            (.std, BehaviorFactory.getBehaviour(.std, pos: testPosition)),
            (.locked, BehaviorFactory.getBehaviour(.locked, pos: testPosition)),
            (.independent, BehaviorFactory.getBehaviour(.independent, pos: testPosition)),
            (.empty, BehaviorFactory.getBehaviour(.empty, pos: testPosition))
        ]
        
        for (_, behavior) in behaviors {
            #expect(behavior.btnPos.row == testPosition.row)
            #expect(behavior.btnPos.col == testPosition.col)
        }
    }
    
    @Test func behaviorFactory_differentPositions_createsIndependentInstances() {
        // Verify factory creates new instances for each call
        
        let behavior1 = BehaviorFactory.getBehaviour(.std, pos: GridPos(1, 1))
        let behavior2 = BehaviorFactory.getBehaviour(.std, pos: GridPos(1, 1))
        
        // Should be different instances
        #expect(behavior1 !== behavior2)
    }
    
    // MARK: - Behavior Type Mapping Tests
    
    @Test func behaviorFactory_buttonTypeToBehaviorMapping() {
        // Document and test the mapping between button types and behaviors
        
        struct TestCase {
            let buttonType: BtnType
            let expectedBehaviorType: Behavior.Type
            let usesStdBehavior: Bool
        }
        
        let testCases = [
            TestCase(buttonType: .std, expectedBehaviorType: StdBehavior.self, usesStdBehavior: true),
            TestCase(buttonType: .locked, expectedBehaviorType: Behavior.self, usesStdBehavior: false),
            TestCase(buttonType: .independent, expectedBehaviorType: StdBehavior.self, usesStdBehavior: true),
            TestCase(buttonType: .empty, expectedBehaviorType: Behavior.self, usesStdBehavior: false)
        ]
        
        for testCase in testCases {
            let behavior = BehaviorFactory.getBehaviour(testCase.buttonType, pos: GridPos(0, 0))
            #expect(type(of: behavior) == testCase.expectedBehaviorType)
            #expect((behavior is StdBehavior) == testCase.usesStdBehavior)
        }
    }
    
    // MARK: - Edge Cases
    
    @Test func behaviorFactory_extremePositions_handlesCorrectly() {
        // Test factory with extreme position values
        
        let extremePositions = [
            GridPos(0, 0),
            GridPos(Int.max, Int.max),
            GridPos(Int.min, Int.min),
            GridPos(-1000, -1000),
            GridPos(1000000, 1000000)
        ]
        
        for pos in extremePositions {
            // Should not crash for any button type
            let stdBehavior = BehaviorFactory.getBehaviour(.std, pos: pos)
            let lockedBehavior = BehaviorFactory.getBehaviour(.locked, pos: pos)
            let independentBehavior = BehaviorFactory.getBehaviour(.independent, pos: pos)
            let emptyBehavior = BehaviorFactory.getBehaviour(.empty, pos: pos)
            
            // All should preserve position
            #expect(stdBehavior.btnPos.row == pos.row && stdBehavior.btnPos.col == pos.col)
            #expect(lockedBehavior.btnPos.row == pos.row && lockedBehavior.btnPos.col == pos.col)
            #expect(independentBehavior.btnPos.row == pos.row && independentBehavior.btnPos.col == pos.col)
            #expect(emptyBehavior.btnPos.row == pos.row && emptyBehavior.btnPos.col == pos.col)
        }
    }
    
    // MARK: - Behavior Consistency Tests
    
    @Test func behaviorFactory_consistentBehaviorForSameType() {
        // Verify that the same button type always produces the same behavior type
        
        for _ in 0..<10 {
            let stdBehavior = BehaviorFactory.getBehaviour(.std, pos: GridPos(0, 0))
            #expect(stdBehavior is StdBehavior)
            
            let lockedBehavior = BehaviorFactory.getBehaviour(.locked, pos: GridPos(0, 0))
            #expect(type(of: lockedBehavior) == Behavior.self)
            
            let independentBehavior = BehaviorFactory.getBehaviour(.independent, pos: GridPos(0, 0))
            #expect(independentBehavior is StdBehavior)
            
            let emptyBehavior = BehaviorFactory.getBehaviour(.empty, pos: GridPos(0, 0))
            #expect(type(of: emptyBehavior) == Behavior.self)
        }
    }
    
    // MARK: - Raw Value Tests
    
    @Test func behaviorFactory_allRawValues_handledCorrectly() {
        // Test that all defined BtnType raw values work correctly
        
        // BtnType raw values: empty = 0, std = 1, locked = 2, independent = 3
        let rawValueMappings: [(Int, BtnType)] = [
            (0, .empty),
            (1, .std),
            (2, .locked),
            (3, .independent)
        ]
        
        for (rawValue, expectedType) in rawValueMappings {
            if let btnType = BtnType(rawValue: rawValue) {
                #expect(btnType == expectedType)
                
                // Verify factory handles it correctly
                let behavior = BehaviorFactory.getBehaviour(btnType, pos: GridPos(0, 0))
                #expect(behavior.btnPos.row == 0 && behavior.btnPos.col == 0)
            }
        }
    }
}