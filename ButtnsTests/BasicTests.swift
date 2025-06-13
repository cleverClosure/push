//
//  BasicTests.swift
//  BasicTests
//
//  Created by Tim Isaev on 12.06.2025.
//  Copyright © 2025 Tim Isaev. All rights reserved.
//

import Testing
@testable import BtnProto

struct BasicTests {

    @Test func testRawValue() async throws {
        // Simple test that BtnType enum works
        let emptyType = BtnType.empty
        #expect(emptyType.rawValue == 0)

        let stdType = BtnType.std
        #expect(stdType.rawValue == 1)
        
        let lockedType = BtnType.locked
        #expect(lockedType.rawValue == 2)
        
        let independentType = BtnType.independent
        #expect(independentType.rawValue == 3)
    }
    
    @Test func testLNodePressState() async throws {
        // Test LNode creation from float values
        let stdNode = LNode(type: 1.0)
        #expect(stdNode.type == .std)
        #expect(stdNode.isPressed == false)
        
        let pressedStdNode = LNode(type: 1.1)
        #expect(pressedStdNode.type == .std)
        #expect(pressedStdNode.isPressed == true)
    }
    
    @Test func testGridPosCreation() async throws {
        // Test GridPos struct
        let pos = GridPos(2, 3)
        #expect(pos.row == 2)
        #expect(pos.col == 3)
    }

}
