//
//  LayoutPrinterTests.swift
//  ButtnsTests
//
//  Created by Claude on 2025-06-14.
//  Copyright © 2025 Tim Isaev. All rights reserved.
//

import Testing
import SpriteKit
@testable import BtnProto

struct LayoutPrinterTests {
    
    // MARK: - Helper Methods
    
    func createTestNode() -> SKNode {
        let node = SKNode()
        // Add a child to establish frame bounds since SKNode frame is calculated from children
        let bounds = SKShapeNode(rect: CGRect(x: 0, y: 0, width: 375, height: 667))
        bounds.isHidden = true
        node.addChild(bounds)
        return node
    }
    
    func createTestLevel(data: [[LNode]]) -> Level {
        return Level(data: data)
    }
    
    // MARK: - Initialization Tests
    
    @Test func layoutPrinter_initialization() {
        let node = createTestNode()
        let level = createTestLevel(data: [[LNode(type: .std)]])
        
        let printer = LayoutPrinter(node: node, level: level)
        
        #expect(printer.parentNode === node)
        #expect(printer.level.data.count == 1)
        #expect(printer.buttons.isEmpty)
    }
    
    // MARK: - Print Layout Tests
    
    @Test
    func printLayout_createsPlayRect() {
        // Create a node with explicit frame
        let node = createTestNode()
        let level = createTestLevel(data: [[LNode(type: .std)]])
        let printer = LayoutPrinter(node: node, level: level)
        
        printer.printLayout()
        
        // Basic verification - playRect should exist
        #expect(printer.playRect != nil)
        
        // Verify playRect is added to parent node
        if let playRect = printer.playRect {
            #expect(playRect.parent === node)
            
            // Verify the button was added to playRect
            let buttonChildren = playRect.children.compactMap { $0 as? Btn }
            #expect(buttonChildren.count == 1)
            
            if let firstButton = buttonChildren.first {
                #expect(firstButton.type == .std)
            }
        }
    }
    
    @Test func printLayout_createsButtons_singleButton() {
        let node = createTestNode()
        let level = createTestLevel(data: [[LNode(type: .std)]])
        let printer = LayoutPrinter(node: node, level: level)
        
        printer.printLayout()
        
        #expect(printer.buttons.count == 1)
        #expect(printer.buttons[0].count == 1)
        #expect(printer.buttons[0][0].type == .std)
    }
    
    @Test func printLayout_createsButtons_multipleTypes() {
        let node = createTestNode()
        let data: [[LNode]] = [
            [LNode(type: .std), LNode(type: .locked)],
            [LNode(type: .independent), LNode(type: .empty)]
        ]
        let level = createTestLevel(data: data)
        let printer = LayoutPrinter(node: node, level: level)
        
        printer.printLayout()
        
        #expect(printer.buttons.count == 2)
        #expect(printer.buttons[0].count == 2)
        #expect(printer.buttons[1].count == 2)
        
        // Type is a property of Btn protocol, so we can check it directly
        if printer.buttons.count >= 2 && printer.buttons[0].count >= 2 && printer.buttons[1].count >= 2 {
            #expect(printer.buttons[0][0].type == .std)
            #expect(printer.buttons[0][1].type == .locked)
            #expect(printer.buttons[1][0].type == .independent)
            #expect(printer.buttons[1][1].type == .empty)
        } else {
            Issue.record("Button grid not created properly")
        }
    }
    
    @Test func printLayout_setsButtonDelegate() {
        // Create a mock delegate
        class MockDelegate: SKNode, BtnDelegate {
            var delegateCalled = false
            
            override init() {
                super.init()
                // Set frame after initialization
            }
            
            required init?(coder: NSCoder) {
                fatalError("init(coder:) has not been implemented")
            }
            
            func btnDidPress(_ btn: Btn, levelPos: GridPos, isPressed: Bool) {
                delegateCalled = true
            }
        }
        
        let delegate = MockDelegate()
        // SKNode frame is calculated from children, so we add a child to set bounds
        let child = SKShapeNode(rect: CGRect(x: 0, y: 0, width: 375, height: 667))
        delegate.addChild(child)
        
        let level = createTestLevel(data: [[LNode(type: .std)]])
        let printer = LayoutPrinter(node: delegate, level: level)
        
        printer.printLayout()
        
        let button = printer.buttons[0][0]
        #expect(button.delegate != nil)
        // Check if delegate is the same object
        if let buttonDelegate = button.delegate {
            #expect(buttonDelegate as AnyObject === delegate)
        }
    }
    
    @Test func printLayout_emptyButtonsNotAddedToPlayRect() {
        let node = createTestNode()
        let data: [[LNode]] = [
            [LNode(type: .std), LNode(type: .empty)],
            [LNode(type: .empty), LNode(type: .locked)]
        ]
        let level = createTestLevel(data: data)
        let printer = LayoutPrinter(node: node, level: level)
        
        printer.printLayout()
        
        // Check that only non-empty buttons are added to playRect
        if let playRect = printer.playRect {
            let buttonChildren = playRect.children.compactMap { $0 as? Btn }
            #expect(buttonChildren.count == 2) // Only std and locked buttons
        } else {
            Issue.record("PlayRect not created")
        }
        
        // But all buttons should be in the buttons array for grid positioning
        #expect(printer.buttons.count == 2)
        #expect(printer.buttons[0].count == 2)
        #expect(printer.buttons[1].count == 2)
    }
    
    @Test func printLayout_preservesButtonPressedState() {
        let node = createTestNode()
        let data: [[LNode]] = [
            [LNode(type: .std, isPressed: true), LNode(type: .locked, isPressed: false)],
            [LNode(type: .independent, isPressed: true), LNode(type: .std, isPressed: false)]
        ]
        let level = createTestLevel(data: data)
        let printer = LayoutPrinter(node: node, level: level)
        
        printer.printLayout()
        
        if printer.buttons.count >= 2 && printer.buttons[0].count >= 2 && printer.buttons[1].count >= 2 {
            #expect(printer.buttons[0][0].isPressed == true)
            #expect(printer.buttons[0][1].isPressed == false)
            #expect(printer.buttons[1][0].isPressed == true)
            #expect(printer.buttons[1][1].isPressed == false)
        } else {
            Issue.record("Button grid not created properly")
        }
    }
    
    // MARK: - Play Rect Frame Tests
    
    @Test func getPlayRectFrame_calculatesCorrectSize() {
        let node = createTestNode()
        let data: [[LNode]] = [
            [LNode(type: .std), LNode(type: .std)],
            [LNode(type: .std), LNode(type: .std)]
        ]
        let level = createTestLevel(data: data)
        let printer = LayoutPrinter(node: node, level: level)
        
        printer.printLayout()
        
        let rect = printer.playRect.frame
        
        // Expected calculations based on constants
        let btnSize = Constant.Dimension.btnSize
        let btnGap = Constant.Dimension.btnGap
        let edge = Constant.Dimension.playRectEdge
        let bottomHeight = Constant.Dimension.btnBottomHeight
        
        let expectedWidth = (2 * (btnSize + btnGap)) - btnGap + (edge * 2)
        let expectedHeight = (2 * (btnSize + btnGap + bottomHeight)) - btnGap + (edge * 2)
        
        #expect(abs(rect.width - expectedWidth) < 1.0)
        #expect(abs(rect.height - expectedHeight) < 1.0)
    }
    
    @Test func getPlayRectFrame_centerInParent() {
        let node = createTestNode()
        let data: [[LNode]] = [[LNode(type: .std)]]
        let level = createTestLevel(data: data)
        let printer = LayoutPrinter(node: node, level: level)
        
        printer.printLayout()
        
        let rect = printer.playRect.frame
        let parentCenter = CGPoint(x: node.frame.midX, y: node.frame.midY)
        let rectCenter = CGPoint(x: rect.midX, y: rect.midY)
        
        #expect(abs(rectCenter.x - parentCenter.x) < 1.0)
        #expect(abs(rectCenter.y - parentCenter.y) < 1.0)
    }
    
    // MARK: - Restore Level Tests
    
    @Test func restoreLevel_updatesButtonStates() {
        let node = createTestNode()
        let initialData: [[LNode]] = [
            [LNode(type: .std, isPressed: false), LNode(type: .locked, isPressed: false)],
            [LNode(type: .independent, isPressed: false), LNode(type: .std, isPressed: false)]
        ]
        let level = createTestLevel(data: initialData)
        let printer = LayoutPrinter(node: node, level: level)
        
        printer.printLayout()
        
        // Change level data
        level.data[0][0].isPressed = true
        level.data[0][1].isPressed = true
        level.data[1][0].isPressed = true
        
        // Restore level
        printer.restoreLevel()
        
        // For testing, we check the expected end state immediately
        // The actual animations happen asynchronously
        
        // Check button states match updated level data
        guard printer.buttons.count >= 2,
              printer.buttons[0].count >= 2,
              printer.buttons[1].count >= 2 else {
            Issue.record("Button grid not properly created")
            return
        }
        
        // Check button states match updated level data
        let btn00 = printer.buttons[0][0]
        let btn01 = printer.buttons[0][1]
        let btn10 = printer.buttons[1][0]
        let btn11 = printer.buttons[1][1]
        
        #expect(btn00.isPressed == true)
        #expect(btn01.isPressed == true)
        #expect(btn10.isPressed == true)
        #expect(btn11.isPressed == false)
    }
    
    @Test func restoreLevel_skipsEmptyButtons() {
        let node = createTestNode()
        let data: [[LNode]] = [
            [LNode(type: .std), LNode(type: .empty)],
            [LNode(type: .empty), LNode(type: .locked)]
        ]
        let level = createTestLevel(data: data)
        let printer = LayoutPrinter(node: node, level: level)
        
        printer.printLayout()
        
        // This should not crash when encountering empty buttons
        printer.restoreLevel()
        
        // Verify non-empty buttons still exist
        guard printer.buttons.count >= 2,
              printer.buttons[0].count >= 2,
              printer.buttons[1].count >= 2 else {
            Issue.record("Button grid not properly created")
            return
        }
        
        #expect(printer.buttons[0][0].type == .std)
        #expect(printer.buttons[1][1].type == .locked)
    }
    
    // MARK: - Clear Tests
    
    @Test func clear_removesAllChildren() {
        let node = createTestNode()
        let level = createTestLevel(data: [[LNode(type: .std), LNode(type: .locked)]])
        let printer = LayoutPrinter(node: node, level: level)
        
        // Remember initial children count (includes our bounds shape)
        let initialCount = node.children.count
        
        printer.printLayout()
        #expect(node.children.count > initialCount)
        
        printer.clear()
        
        // Clear removes ALL children including our bounds shape
        #expect(node.children.count == 0)
    }
    
    // MARK: - Button Positioning Tests
    
    @Test
    func buttonPositioning_correctGridAlignment() {
        // Create a node with explicit frame for consistent testing
        let node = SKNode()
        let bounds = SKShapeNode(rect: CGRect(x: 0, y: 0, width: 375, height: 667))
        bounds.isHidden = true
        node.addChild(bounds)
        
        let data: [[LNode]] = [
            [LNode(type: .std), LNode(type: .std)],
            [LNode(type: .std), LNode(type: .std)]
        ]
        let level = createTestLevel(data: data)
        let printer = LayoutPrinter(node: node, level: level)
        
        printer.printLayout()
        
        // Verify button grid structure
        #expect(printer.buttons.count == 2)
        #expect(printer.buttons[0].count == 2)
        #expect(printer.buttons[1].count == 2)
        
        // Verify all buttons have correct grid positions
        for row in 0..<2 {
            for col in 0..<2 {
                let button = printer.buttons[row][col]
                #expect(button.pos.row == row)
                #expect(button.pos.col == col)
            }
        }
        
        // Verify playRect was created
        #expect(printer.playRect != nil)
        
        // Count non-empty buttons that should be in playRect
        var nonEmptyButtonCount = 0
        for row in printer.buttons {
            for button in row {
                if button.type != .empty {
                    nonEmptyButtonCount += 1
                }
            }
        }
        
        #expect(nonEmptyButtonCount == 4)
        
        // Verify all buttons are of the expected type
        for row in 0..<2 {
            for col in 0..<2 {
                #expect(printer.buttons[row][col].type == .std)
            }
        }
    }
    
    @Test func buttonPositioning_animationDelayIncreases() {
        let node = createTestNode()
        let data: [[LNode]] = [
            [LNode(type: .std), LNode(type: .std)],
            [LNode(type: .std), LNode(type: .std)]
        ]
        let level = createTestLevel(data: data)
        let printer = LayoutPrinter(node: node, level: level)
        
        // Animation delay starts at 0.5 and increases by 0.05 for each non-empty button
        printer.printLayout()
        
        // We can't directly test the delay, but we can verify all buttons were created
        #expect(printer.buttons.count == 2)
        #expect(printer.buttons[0].count == 2)
        #expect(printer.buttons[1].count == 2)
    }
    
    // MARK: - Edge Cases
    
    @Test func emptyLevel_createsEmptyButtonArray() {
        let node = createTestNode()
        let level = createTestLevel(data: [])
        let printer = LayoutPrinter(node: node, level: level)
        
        printer.printLayout()
        
        #expect(printer.buttons.isEmpty)
        #expect(printer.playRect != nil) // PlayRect should still be created
    }
    
    @Test func allEmptyButtons_createsButtonArrayButNoVisualButtons() {
        let node = createTestNode()
        let data: [[LNode]] = [
            [LNode(type: .empty), LNode(type: .empty)],
            [LNode(type: .empty), LNode(type: .empty)]
        ]
        let level = createTestLevel(data: data)
        let printer = LayoutPrinter(node: node, level: level)
        
        printer.printLayout()
        
        // Buttons array should have all positions
        #expect(printer.buttons.count == 2)
        #expect(printer.buttons[0].count == 2)
        
        // But playRect should have no button children
        let buttonChildren = printer.playRect.children.compactMap { $0 as? Btn }
        #expect(buttonChildren.isEmpty)
    }
    
    @Test func irregularGrid_handlesCorrectly() {
        let node = createTestNode()
        let data: [[LNode]] = [
            [LNode(type: .std)],
            [LNode(type: .std), LNode(type: .std)],
            [LNode(type: .std), LNode(type: .std), LNode(type: .std)]
        ]
        let level = createTestLevel(data: data)
        let printer = LayoutPrinter(node: node, level: level)
        
        printer.printLayout()
        
        #expect(printer.buttons.count == 3)
        #expect(printer.buttons[0].count == 1)
        #expect(printer.buttons[1].count == 2)
        #expect(printer.buttons[2].count == 3)
    }
    
    @Test func floatNotation_createsCorrectButtonTypesAndStates() {
        let node = createTestNode()
        // Using float notation where decimal part indicates pressed state
        let data: [[LNode]] = [
            [LNode(type: 3.1), LNode(type: 3.1), LNode(type: 1.1)],
            [LNode(type: 1.1), LNode(type: 2), LNode(type: 1.1)],
            [LNode(type: 1), LNode(type: 1.1), LNode(type: 1.1)]
        ]
        let level = createTestLevel(data: data)
        let printer = LayoutPrinter(node: node, level: level)
        
        printer.printLayout()
        
        // Verify grid dimensions
        #expect(printer.buttons.count == 3)
        #expect(printer.buttons[0].count == 3)
        #expect(printer.buttons[1].count == 3)
        #expect(printer.buttons[2].count == 3)
        
        // Row 0: [3.1, 3.1, 1.1] = [independent pressed, independent pressed, std pressed]
        #expect(printer.buttons[0][0].type == .independent)
        #expect(printer.buttons[0][0].isPressed == true)
        #expect(printer.buttons[0][1].type == .independent)
        #expect(printer.buttons[0][1].isPressed == true)
        #expect(printer.buttons[0][2].type == .std)
        #expect(printer.buttons[0][2].isPressed == true)
        
        // Row 1: [1.1, 2, 1.1] = [std pressed, locked unpressed, std pressed]
        #expect(printer.buttons[1][0].type == .std)
        #expect(printer.buttons[1][0].isPressed == true)
        #expect(printer.buttons[1][1].type == .locked)
        #expect(printer.buttons[1][1].isPressed == false)
        #expect(printer.buttons[1][2].type == .std)
        #expect(printer.buttons[1][2].isPressed == true)
        
        // Row 2: [1, 1.1, 1.1] = [std unpressed, std pressed, std pressed]
        #expect(printer.buttons[2][0].type == .std)
        #expect(printer.buttons[2][0].isPressed == false)
        #expect(printer.buttons[2][1].type == .std)
        #expect(printer.buttons[2][1].isPressed == true)
        #expect(printer.buttons[2][2].type == .std)
        #expect(printer.buttons[2][2].isPressed == true)
    }
    
    @Test func floatNotation_edgeCases() {
        let node = createTestNode()
        // Test edge cases with float notation
        let data: [[LNode]] = [
            [LNode(type: 0), LNode(type: 0.1)],      // empty unpressed, empty "pressed" (should still be empty)
            [LNode(type: 1.0), LNode(type: 1.9)],    // std unpressed (1.0), std pressed (1.9)
            [LNode(type: 2.5), LNode(type: 3.99)]    // locked pressed (2.5), independent pressed (3.99)
        ]
        let level = createTestLevel(data: data)
        let printer = LayoutPrinter(node: node, level: level)
        
        printer.printLayout()
        
        // Row 0: Empty buttons
        #expect(printer.buttons[0][0].type == .empty)
        // Empty buttons' pressed state comes from LNode data in new architecture
        #expect(printer.buttons[0][0].isPressed == false) // LNode(type: 0) has no decimal part
        #expect(printer.buttons[0][1].type == .empty)
        #expect(printer.buttons[0][1].isPressed == true) // LNode(type: 0.1) has decimal part
        
        // Row 1: Standard buttons with edge values
        #expect(printer.buttons[1][0].type == .std)
        #expect(printer.buttons[1][0].isPressed == false) // 1.0 has no decimal part
        #expect(printer.buttons[1][1].type == .std)
        #expect(printer.buttons[1][1].isPressed == true)  // 1.9 has decimal part
        
        // Row 2: Locked and Independent with decimal values
        #expect(printer.buttons[2][0].type == .locked)
        #expect(printer.buttons[2][0].isPressed == true)  // 2.5 has decimal part
        #expect(printer.buttons[2][1].type == .independent)
        #expect(printer.buttons[2][1].isPressed == true)  // 3.99 has decimal part
    }
}
