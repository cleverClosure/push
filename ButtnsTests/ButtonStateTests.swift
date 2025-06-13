//
//  ButtonStateTests.swift
//  ButtnsTests
//
//  Created by Tim Isaev on 12.06.2025.
//  Copyright © 2025 Tim Isaev. All rights reserved.
//

import Testing
import SpriteKit
@testable import BtnProto

struct ButtonStateTests {
    
    // MARK: - Mock Delegate
    
    class MockBtnDelegate: BtnDelegate {
        var btnPressedCount = 0
        var lastPressedButton: Btn?
        var lastPosition: GridPos?
        var lastIsPressed: Bool = false
        
        func btnDidPress(_ btn: Btn, levelPos: GridPos, isPressed: Bool) {
            btnPressedCount += 1
            lastPressedButton = btn
            lastPosition = levelPos
            lastIsPressed = isPressed
        }
    }
    
    // MARK: - EmptyBtn Tests
    
    @Test func emptyBtn_initialization() {
        let button = EmptyBtn()
        
        #expect(button.pos.row == 0)
        #expect(button.pos.col == 0)
        #expect(button.isPressed == true)  // EmptyBtn is always "pressed"
        #expect(button.type == .empty)
    }
    
    @Test func emptyBtn_attemptToggle_doesNothing() {
        let button = EmptyBtn()
        let initialState = button.isPressed
        
        button.attemptToggle(delay: 0)
        
        #expect(button.isPressed == initialState)
    }
    
    // MARK: - StdBtn Tests using Factory
    
    @Test func stdBtn_initialization_unpressed() {
        let button = BtnFactory.createBtn(
            type: .std,
            pos: CGPoint(x: 0, y: 0),
            levelPos: GridPos(2, 3),
            isPressed: false
        ) as! StdBtn
        
        #expect(button.pos.row == 2)
        #expect(button.pos.col == 3)
        #expect(button.isPressed == false)
        #expect(button.type == .std)
    }
    
    @Test func stdBtn_initialization_pressed() {
        let button = BtnFactory.createBtn(
            type: .std,
            pos: CGPoint(x: 0, y: 0),
            levelPos: GridPos(0, 0),
            isPressed: true
        ) as! StdBtn
        
        #expect(button.isPressed == true)
    }
    
    @Test func stdBtn_attemptToggle_togglesState() {
        let button = BtnFactory.createBtn(
            type: .std,
            pos: CGPoint(x: 0, y: 0),
            levelPos: GridPos(0, 0),
            isPressed: false
        ) as! StdBtn
        
        #expect(button.isPressed == false)
        
        button.attemptToggle(delay: 0)
        #expect(button.isPressed == true)
        
        button.attemptToggle(delay: 0)
        #expect(button.isPressed == false)
    }
    
    @Test func stdBtn_press_setsStateCorrectly() {
        let button = BtnFactory.createBtn(
            type: .std,
            pos: CGPoint(x: 0, y: 0),
            levelPos: GridPos(0, 0),
            isPressed: false
        ) as! StdBtn
        
        button.press()
        
        #expect(button.isPressed == true)
    }
    
    @Test func stdBtn_unPress_setsStateCorrectly() {
        let button = BtnFactory.createBtn(
            type: .std,
            pos: CGPoint(x: 0, y: 0),
            levelPos: GridPos(0, 0),
            isPressed: true
        ) as! StdBtn
        
        button.unPress()
        
        #expect(button.isPressed == false)
    }
    
    @Test func stdBtn_multipleToggles_maintainsCorrectState() {
        let button = BtnFactory.createBtn(
            type: .std,
            pos: CGPoint(x: 0, y: 0),
            levelPos: GridPos(0, 0),
            isPressed: false
        ) as! StdBtn
        
        // Toggle multiple times
        for i in 1...10 {
            button.attemptToggle(delay: 0)
            if i % 2 == 1 {
                #expect(button.isPressed == true)
            } else {
                #expect(button.isPressed == false)
            }
        }
    }
    
    // MARK: - LockedBtn Tests
    
    @Test func lockedBtn_initialization() {
        let button = BtnFactory.createBtn(
            type: .locked,
            pos: CGPoint(x: 0, y: 0),
            levelPos: GridPos(1, 1),
            isPressed: false
        ) as! LockedBtn
        
        #expect(button.pos.row == 1)
        #expect(button.pos.col == 1)
        #expect(button.isPressed == false)
        #expect(button.type == .locked)
    }
    
    @Test func lockedBtn_attemptToggle_works() {
        let button = BtnFactory.createBtn(
            type: .locked,
            pos: CGPoint(x: 0, y: 0),
            levelPos: GridPos(0, 0),
            isPressed: false
        ) as! LockedBtn
        
        // Can be toggled programmatically
        button.attemptToggle(delay: 0)
        #expect(button.isPressed == true)
        
        button.attemptToggle(delay: 0)
        #expect(button.isPressed == false)
    }
    
    @Test func lockedBtn_hasLockOverlay() {
        let button = BtnFactory.createBtn(
            type: .locked,
            pos: CGPoint(x: 0, y: 0),
            levelPos: GridPos(0, 0),
            isPressed: false
        ) as! LockedBtn
        
        // LockedBtn should have bgPart which contains a crop node with overlay
        #expect(button.bgPart != nil)
        
        // Check if bgPart has a crop node (which contains the overlay)
        let hasCropNode = button.bgPart.children.contains { node in
            node is SKCropNode
        }
        #expect(hasCropNode == true)
    }
    
    // MARK: - IndependentBtn Tests
    
    @Test func independentBtn_initialization() {
        let button = BtnFactory.createBtn(
            type: .independent,
            pos: CGPoint(x: 0, y: 0),
            levelPos: GridPos(2, 2),
            isPressed: false
        ) as! IndependentBtn
        
        #expect(button.pos.row == 2)
        #expect(button.pos.col == 2)
        #expect(button.isPressed == false)
        #expect(button.type == .independent)
    }
    
    @Test func independentBtn_attemptToggle_doesNothing() {
        let button = BtnFactory.createBtn(
            type: .independent,
            pos: CGPoint(x: 0, y: 0),
            levelPos: GridPos(0, 0),
            isPressed: false
        ) as! IndependentBtn
        
        // Cannot be toggled by other buttons
        button.attemptToggle(delay: 0)
        #expect(button.isPressed == false)
        
        // Set to pressed manually
        button.isPressed = true
        
        // Still cannot be toggled by attemptToggle
        button.attemptToggle(delay: 0)
        #expect(button.isPressed == true)
    }
    
    @Test func independentBtn_canBeDirectlyPressed() {
        let button = BtnFactory.createBtn(
            type: .independent,
            pos: CGPoint(x: 0, y: 0),
            levelPos: GridPos(0, 0),
            isPressed: false
        ) as! IndependentBtn
        
        // Can use press/unpress methods directly
        button.press()
        #expect(button.isPressed == true)
        
        button.unPress()
        #expect(button.isPressed == false)
    }
    
    // MARK: - Button Color Tests
    
    @Test func buttonColors_haveCorrectValues() {
        // Standard button color (cyan neon)
        let blueColor = ButtonColor.blue.main
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        blueColor.getRed(&r, green: &g, blue: &b, alpha: &a)
        #expect(r > 0)
        #expect(g > 0)
        #expect(b > 0)
        
        // Locked button color (deep purple)
        let purpColor = ButtonColor.purp.main
        purpColor.getRed(&r, green: &g, blue: &b, alpha: &a)
        #expect(r > 0)
        #expect(g < r)  // More red than green for purple
        #expect(b > 0)
        
        // Independent button color (golden yellow/beige)
        let beigeColor = ButtonColor.beige.main
        beigeColor.getRed(&r, green: &g, blue: &b, alpha: &a)
        #expect(r > 0)
        #expect(g > 0)
        #expect(b < r)  // Less blue for yellow/beige tones
    }
    
    // MARK: - Button Factory Tests
    
    @Test func btnFactory_createsCorrectButtonTypes() {
        let stdBtn = BtnFactory.createBtn(
            type: .std,
            pos: CGPoint.zero,
            levelPos: GridPos(0, 0)
        )
        #expect(stdBtn is StdBtn)
        #expect(stdBtn.type == .std)
        
        let lockedBtn = BtnFactory.createBtn(
            type: .locked,
            pos: CGPoint.zero,
            levelPos: GridPos(0, 0)
        )
        #expect(lockedBtn is LockedBtn)
        #expect(lockedBtn.type == .locked)
        
        let independentBtn = BtnFactory.createBtn(
            type: .independent,
            pos: CGPoint.zero,
            levelPos: GridPos(0, 0)
        )
        #expect(independentBtn is IndependentBtn)
        #expect(independentBtn.type == .independent)
        
        let emptyBtn = BtnFactory.createBtn(
            type: .empty,
            pos: CGPoint.zero,
            levelPos: GridPos(0, 0)
        )
        #expect(emptyBtn is EmptyBtn)
        #expect(emptyBtn.type == .empty)
    }
    
    @Test func btnFactory_preservesButtonState() {
        let pressedBtn = BtnFactory.createBtn(
            type: .std,
            pos: CGPoint.zero,
            levelPos: GridPos(1, 1),
            isPressed: true
        )
        
        #expect(pressedBtn.isPressed == true)
        #expect(pressedBtn.pos.row == 1)
        #expect(pressedBtn.pos.col == 1)
    }
    
    // MARK: - Complex State Scenarios
    
    @Test func mixedButtonStates_maintainIndependence() {
        let stdBtn = BtnFactory.createBtn(
            type: .std,
            pos: CGPoint.zero,
            levelPos: GridPos(0, 0),
            isPressed: false
        ) as! StdBtn
        
        let lockedBtn = BtnFactory.createBtn(
            type: .locked,
            pos: CGPoint.zero,
            levelPos: GridPos(0, 1),
            isPressed: false
        ) as! LockedBtn
        
        let independentBtn = BtnFactory.createBtn(
            type: .independent,
            pos: CGPoint.zero,
            levelPos: GridPos(0, 2),
            isPressed: false
        ) as! IndependentBtn
        
        // Toggle all via attemptToggle
        stdBtn.attemptToggle(delay: 0)
        lockedBtn.attemptToggle(delay: 0)
        independentBtn.attemptToggle(delay: 0)
        
        // Standard: toggled
        #expect(stdBtn.isPressed == true)
        // Locked: toggled (can be toggled programmatically)
        #expect(lockedBtn.isPressed == true)
        // Independent: not toggled
        #expect(independentBtn.isPressed == false)
    }
    
    @Test func buttonStateConsistency_afterMultipleOperations() {
        let button = BtnFactory.createBtn(
            type: .std,
            pos: CGPoint.zero,
            levelPos: GridPos(0, 0),
            isPressed: false
        ) as! StdBtn
        
        // Series of operations
        button.press()
        #expect(button.isPressed == true)
        
        button.press()  // Press again while pressed
        #expect(button.isPressed == true)  // Should remain pressed
        
        button.unPress()
        #expect(button.isPressed == false)
        
        button.unPress()  // Unpress again while unpressed
        #expect(button.isPressed == false)  // Should remain unpressed
        
        button.attemptToggle(delay: 0)
        #expect(button.isPressed == true)
        
        button.attemptToggle(delay: 0)
        #expect(button.isPressed == false)
    }
    
    // MARK: - GridPos Tests
    
    @Test func gridPos_initialization() {
        let pos = GridPos(5, 10)
        
        #expect(pos.row == 5)
        #expect(pos.col == 10)
    }
}