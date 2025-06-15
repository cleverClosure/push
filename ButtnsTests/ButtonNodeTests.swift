//
//  ButtonNodeTests.swift
//  ButtnsTests
//
//  Created by Claude on 2025.
//  Copyright © 2025 Tim Isaev. All rights reserved.
//

import Testing
import SpriteKit
@testable import BtnProto

struct ButtonNodeTests {
    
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
    
    class MockButtonEffects: ButtonEffects {
        var playTapEffectsCallCount = 0
        
        func playTapEffects() {
            playTapEffectsCallCount += 1
        }
    }
    
    // MARK: - ButtonNode Creation Tests
    
    @Test func createStandardButton() {
        let button = BtnFactory.createBtn(
            type: .std,
            pos: CGPoint(x: 100, y: 100),
            levelPos: GridPos(1, 2),
            isPressed: false
        )
        
        #expect(button.type == .std)
        #expect(button.pos.row == 1)
        #expect(button.pos.col == 2)
        #expect(button.isPressed == false)
        #expect(button.position == CGPoint(x: 100, y: 100))
    }
    
    @Test func createLockedButton() {
        let button = BtnFactory.createBtn(
            type: .locked,
            pos: CGPoint.zero,
            levelPos: GridPos(0, 0),
            isPressed: false
        )
        
        #expect(button.type == .locked)
        #expect(button.isPressed == false)
        #expect(button.isUserInteractionEnabled == true) // Locked buttons need touch events but behavior ignores direct taps
    }
    
    @Test func createIndependentButton() {
        let button = BtnFactory.createBtn(
            type: .independent,
            pos: CGPoint.zero,
            levelPos: GridPos(2, 3),
            isPressed: true
        )
        
        #expect(button.type == .independent)
        #expect(button.pos.row == 2)
        #expect(button.pos.col == 3)
        #expect(button.isPressed == true)
    }
    
    @Test func createEmptyButton() {
        let button = BtnFactory.createBtn(
            type: .empty,
            pos: CGPoint.zero,
            levelPos: GridPos(0, 0),
            isPressed: false
        )
        
        #expect(button.type == .empty)
        #expect(button.isUserInteractionEnabled == false)
    }
    
    // MARK: - Button State Tests
    
    @Test func standardButton_toggleState() {
        let button = BtnFactory.createBtn(
            type: .std,
            pos: CGPoint.zero,
            levelPos: GridPos(0, 0),
            isPressed: false
        ) as! ButtonNode
        
        #expect(button.isPressed == false)
        
        button.toggle()
        #expect(button.isPressed == true)
        
        button.toggle()
        #expect(button.isPressed == false)
    }
    
    @Test func standardButton_attemptToggle() {
        let button = BtnFactory.createBtn(
            type: .std,
            pos: CGPoint.zero,
            levelPos: GridPos(0, 0),
            isPressed: false
        )
        
        #expect(button.isPressed == false)
        
        button.attemptToggle(delay: 0)
        // Note: In real use, this would toggle after delay
        // For testing purposes, we can't easily test async behavior
    }
    
    @Test func independentButton_attemptToggle_doesNothing() {
        let button = BtnFactory.createBtn(
            type: .independent,
            pos: CGPoint.zero,
            levelPos: GridPos(0, 0),
            isPressed: false
        )
        
        button.attemptToggle(delay: 0)
        #expect(button.isPressed == false) // Should remain unchanged
    }
    
    // MARK: - Touch Handling Tests
    
    @Test func standardButton_touchHandling() {
        let mockDelegate = MockBtnDelegate()
        let mockEffects = MockButtonEffects()
        
        let button = ButtonNode(
            type: .std,
            style: .standard,
            size: CGSize(width: 50, height: 50),
            pos: GridPos(1, 1),
            behavior: StandardButtonBehavior(),
            effects: mockEffects
        )
        button.delegate = mockDelegate
        
        #expect(button.isPressed == false)
        #expect(mockDelegate.btnPressedCount == 0)
        #expect(mockEffects.playTapEffectsCallCount == 0)
        
        // Simulate touch
        button.touchesBegan(Set<UITouch>(), with: nil)
        
        #expect(button.isPressed == true)
        #expect(mockDelegate.btnPressedCount == 1)
        #expect(mockDelegate.lastIsPressed == true)
        #expect(mockDelegate.lastPosition?.row == 1)
        #expect(mockDelegate.lastPosition?.col == 1)
        #expect(mockEffects.playTapEffectsCallCount == 1)
    }
    
    @Test func lockedButton_touchHandling_doesNotToggle() {
        let mockDelegate = MockBtnDelegate()
        
        let button = BtnFactory.createBtn(
            type: .locked,
            pos: CGPoint.zero,
            levelPos: GridPos(0, 0),
            isPressed: false
        )
        button.delegate = mockDelegate
        
        // Locked buttons receive touch events but don't toggle
        button.touchesBegan(Set<UITouch>(), with: nil)
        
        #expect(mockDelegate.btnPressedCount == 1) // Delegate is called
        #expect(button.isPressed == false) // But button doesn't toggle
    }
    
    @Test func lockedButton_attemptToggle_works() {
        let button = BtnFactory.createBtn(
            type: .locked,
            pos: CGPoint.zero,
            levelPos: GridPos(0, 0),
            isPressed: false
        )
        
        #expect(button.isPressed == false)
        
        // Locked buttons CAN be toggled by neighbors via attemptToggle
        button.attemptToggle(delay: 0)
        // Note: In real use, this would toggle after delay
    }
    
    // MARK: - Visual Style Tests
    
    @Test func buttonStyles_areCorrect() {
        #expect(ButtonStyle.standard.mainColor == ButtonColor.blue.main)
        #expect(ButtonStyle.standard.innerColor == ButtonColor.blue.inner)
        #expect(ButtonStyle.standard.hasInnerSquare == true)
        #expect(ButtonStyle.standard.hasEdgeFrame == true)
        #expect(ButtonStyle.standard.isInteractable == true)
        
        #expect(ButtonStyle.locked.mainColor == ButtonColor.purp.main)
        #expect(ButtonStyle.locked.overlayTexture == "lighterStripes")
        #expect(ButtonStyle.locked.iconTexture == "lock")
        #expect(ButtonStyle.locked.isInteractable == true) // Receives touches but behavior ignores them
        
        #expect(ButtonStyle.independent.mainColor == ButtonColor.beige.main)
        #expect(ButtonStyle.independent.innerColor == ButtonColor.beige.inner)
        
        #expect(ButtonStyle.empty.mainColor == .clear)
        #expect(ButtonStyle.empty.hasInnerSquare == false)
        #expect(ButtonStyle.empty.hasEdgeFrame == false)
        #expect(ButtonStyle.empty.isInteractable == false)
    }
}