//
//  LevelTests.swift
//  ButtnsTests
//
//  Created by Tim Isaev on 12.06.2025.
//  Copyright © 2025 Tim Isaev. All rights reserved.
//

import Testing
@testable import BtnProto

struct LevelTests {
    
    // MARK: - Level Data Initialization Tests
    
    @Test func levelInitialization_withValidData_createsCorrectStructure() {
        let levelData: [[LNode]] = [
            [LNode(type: .std), LNode(type: .locked)],
            [LNode(type: .independent), LNode(type: .empty)]
        ]
        
        let level = Level(data: levelData)
        
        #expect(level.data.count == 2)
        #expect(level.data[0].count == 2)
        #expect(level.height == 2)
        #expect(level.width == 2)
    }
    
    @Test func levelInitialization_withEmptyData_createsEmptyLevel() {
        let levelData: [[LNode]] = []
        
        let level = Level(data: levelData)
        
        #expect(level.data.isEmpty)
        #expect(level.height == 0)
        #expect(level.width == 0)
    }
    
    @Test func levelInitialization_withSingleButton_createsValidLevel() {
        let levelData: [[LNode]] = [[LNode(type: .std)]]
        
        let level = Level(data: levelData)
        
        #expect(level.data.count == 1)
        #expect(level.data[0].count == 1)
        #expect(level.data[0][0].type == .std)
        #expect(level.data[0][0].isPressed == false)
    }
    
    // MARK: - Float to LNode Conversion Tests
    
    @Test func floatToLNodeConversion_standardButton_unpressed() {
        let node = LNode(type: 1.0)
        
        #expect(node.type == .std)
        #expect(node.isPressed == false)
    }
    
    @Test func floatToLNodeConversion_standardButton_pressed() {
        let node = LNode(type: 1.1)
        
        #expect(node.type == .std)
        #expect(node.isPressed == true)
    }
    
    @Test func floatToLNodeConversion_lockedButton_unpressed() {
        let node = LNode(type: 2.0)
        
        #expect(node.type == .locked)
        #expect(node.isPressed == false)
    }
    
    @Test func floatToLNodeConversion_lockedButton_pressed() {
        let node = LNode(type: 2.1)
        
        #expect(node.type == .locked)
        #expect(node.isPressed == true)
    }
    
    @Test func floatToLNodeConversion_independentButton_unpressed() {
        let node = LNode(type: 3.0)
        
        #expect(node.type == .independent)
        #expect(node.isPressed == false)
    }
    
    @Test func floatToLNodeConversion_independentButton_pressed() {
        let node = LNode(type: 3.1)
        
        #expect(node.type == .independent)
        #expect(node.isPressed == true)
    }
    
    @Test func floatToLNodeConversion_emptyButton() {
        let node = LNode(type: 0.0)
        
        #expect(node.type == .empty)
        #expect(node.isPressed == false)  // LNode default is false, but EmptyBtn default is true
    }
    
    @Test func floatToLNodeConversion_allButtonTypes() {
        let nodes = [
            LNode(type: 0.0), LNode(type: 1.0), LNode(type: 1.1),
            LNode(type: 2.0), LNode(type: 2.1), LNode(type: 3.0),
            LNode(type: 3.1)
        ]
        
        #expect(nodes[0].type == .empty && nodes[0].isPressed == false)
        #expect(nodes[1].type == .std && nodes[1].isPressed == false)
        #expect(nodes[2].type == .std && nodes[2].isPressed == true)
        #expect(nodes[3].type == .locked && nodes[3].isPressed == false)
        #expect(nodes[4].type == .locked && nodes[4].isPressed == true)
        #expect(nodes[5].type == .independent && nodes[5].isPressed == false)
        #expect(nodes[6].type == .independent && nodes[6].isPressed == true)
    }
    
    // MARK: - Level Completion Tests
    
    @Test func isLevelCompleted_allButtonsPressed_returnsTrue() {
        let levelData: [[LNode]] = [
            [LNode(type: .std, isPressed: true), LNode(type: .locked, isPressed: true)],
            [LNode(type: .independent, isPressed: true), LNode(type: .std, isPressed: true)]
        ]
        let level = Level(data: levelData)
        
        #expect(level.isCompleted == true)
    }
    
    @Test func isLevelCompleted_someButtonsUnpressed_returnsFalse() {
        let levelData: [[LNode]] = [
            [LNode(type: .std, isPressed: true), LNode(type: .locked, isPressed: false)],
            [LNode(type: .independent, isPressed: true), LNode(type: .std, isPressed: true)]
        ]
        let level = Level(data: levelData)
        
        #expect(level.isCompleted == false)
    }
    
    @Test func isLevelCompleted_allButtonsUnpressed_returnsFalse() {
        let levelData: [[LNode]] = [
            [LNode(type: .std, isPressed: false), LNode(type: .locked, isPressed: false)],
            [LNode(type: .independent, isPressed: false), LNode(type: .std, isPressed: false)]
        ]
        let level = Level(data: levelData)
        
        #expect(level.isCompleted == false)
    }
    
    @Test func isLevelCompleted_withEmptyButtons_treatsEmptyAsPressed() {
        let levelData: [[LNode]] = [
            [LNode(type: .std, isPressed: true), LNode(type: .empty, isPressed: true)],
            [LNode(type: .empty, isPressed: true), LNode(type: .locked, isPressed: true)]
        ]
        let level = Level(data: levelData)
        
        #expect(level.isCompleted == true)
    }
    
    @Test func isLevelCompleted_onlyEmptyButtons_returnsTrue() {
        let levelData: [[LNode]] = [
            [LNode(type: .empty, isPressed: true), LNode(type: .empty, isPressed: true)],
            [LNode(type: .empty, isPressed: true), LNode(type: .empty, isPressed: true)]
        ]
        let level = Level(data: levelData)
        
        #expect(level.isCompleted == true)
    }
    
    @Test func isLevelCompleted_singleButtonPressed_returnsTrue() {
        let levelData: [[LNode]] = [[LNode(type: .std, isPressed: true)]]
        let level = Level(data: levelData)
        
        #expect(level.isCompleted == true)
    }
    
    @Test func isLevelCompleted_singleButtonUnpressed_returnsFalse() {
        let levelData: [[LNode]] = [[LNode(type: .std, isPressed: false)]]
        let level = Level(data: levelData)
        
        #expect(level.isCompleted == false)
    }
    
    // MARK: - Width and Height Tests
    
    @Test func levelDimensions_asymmetricGrid_calculatesCorrectly() {
        let levelData: [[LNode]] = [
            [LNode(type: .std), LNode(type: .std), LNode(type: .std)],
            [LNode(type: .std), LNode(type: .std)],
            [LNode(type: .std)]
        ]
        let level = Level(data: levelData)
        
        #expect(level.height == 3)
        #expect(level.width == 3)  // Max width
    }
    
    @Test func levelDimensions_squareGrid_calculatesCorrectly() {
        let levelData: [[LNode]] = [
            [LNode(type: .std), LNode(type: .std)],
            [LNode(type: .std), LNode(type: .std)]
        ]
        let level = Level(data: levelData)
        
        #expect(level.height == 2)
        #expect(level.width == 2)
    }
    
    // MARK: - Edge Cases and Boundary Tests
    
    @Test func invalidFloatValues_defaultsToEmpty() {
        let invalidNodes = [
            LNode(type: 4.0),    // Invalid type
            LNode(type: -1.0),   // Negative type
            LNode(type: 999.0)   // Very large type
        ]
        
        for node in invalidNodes {
            #expect(node.type == .empty)
        }
    }
    
    @Test func floatValues_withLargeDecimals_handledCorrectly() {
        let node1 = LNode(type: 1.9)  // Large decimal should still be pressed
        let node2 = LNode(type: 2.01) // Small decimal should still be pressed
        
        #expect(node1.type == .std)
        #expect(node1.isPressed == true)
        #expect(node2.type == .locked)
        #expect(node2.isPressed == true)
    }
}