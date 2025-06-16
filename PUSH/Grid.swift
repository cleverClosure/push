//
//  Grid.swift
//  BtnProto
//
//  Created by Tim Isaev on 11.12.2019.
//  Copyright © 2019 Tim Isaev. All rights reserved.
//

import SpriteKit

protocol GridDelegate: AnyObject {
    func gridBtnDidPress(_ grid: Grid, btn: any Btn, pos: GridPos)
}

class Grid: SKNode {
    
    var level = Level(data: []) {
        didSet {
            printer.level = self.level
        }
    }
    
    var buttons: [[any Btn]] = []
    lazy private var printer = LayoutPrinter(node: self, level: self.level)
    
    weak var delegate: GridDelegate?
    
    override var isUserInteractionEnabled: Bool {
        didSet {
            setUserInteraction(to: isUserInteractionEnabled)
        }
    }
    
    private func setUserInteraction(to val: Bool) {
        enumerateChildNodes(withName: "//btn") { (node, pointer) in
            node.isUserInteractionEnabled = val
        }
    }
    
    func setData(_ data: [[LNode]]) {
        printer.clear()
        clear()
        level.data = data
        draw()
    }
    
    func clear() {
        self.removeAllChildren()
    }
    
    private func draw() {
        printer.printLayout()
        buttons = printer.buttons
    }
    
    func restoreLevel(_ data: [[LNode]]) {
        level = Level(data: data)
        printer.restoreLevel()
    }
    
    func posIsInsideBoundaries(_ pos: GridPos) -> Bool {
        guard pos.row >= 0, pos.col >= 0 else {
            return false
        }
        guard pos.row < buttons.count else {
            return false
        }
        guard pos.col < buttons[pos.row].count else {
            return false
        }
        return true
    }
    
    func getButton(pos: GridPos) -> (any Btn)? {
        guard posIsInsideBoundaries(pos) else {
            return nil
        }
        return buttons[pos.row][pos.col]
    }
    
    func updateLevelData(pos: GridPos, isPressed: Bool) {
        guard posIsInsideBoundaries(pos) else {
            return
        }
        level.data[pos.row][pos.col].isPressed = isPressed
        print("## mac \(pos.row), \(pos.col): \(isPressed), \(level.data[pos.row][pos.col].isPressed)")
    }
    
    func performBehavior(_ behavior: Behavior) {
        behavior.delegate = self
        behavior.perform()
    }
}


extension Grid: BehaviorDelegate {
    func toggleState(pos: [GridPos]) {
        toggleState(pos: pos, initialDelay: 0.05)
    }
    
    func toggleState(pos: [GridPos], initialDelay: Double) {
        var delay: Double = initialDelay
        pos.forEach {
            if let btn = getButton(pos: $0) {
                let targetPos = $0
                let currentDelay = delay
                
                if currentDelay > 0 {
                    // Async toggle with delay
                    btn.attemptToggle(delay: currentDelay)
                    DispatchQueue.main.asyncAfter(deadline: .now() + currentDelay) {
                        self.updateLevelData(pos: targetPos, isPressed: btn.isPressed)
                    }
                } else {
                    // Synchronous toggle for testing
                    btn.attemptToggle(delay: 0)
                    // After synchronous toggle, button state is immediately updated
                    updateLevelData(pos: targetPos, isPressed: btn.isPressed)
                }
                
                // Only increment delay if initial delay was > 0
                if initialDelay > 0 {
                    delay += 0.06
                }
            }
        }
    }
}


extension Grid: BtnDelegate {
    func btnDidPress(_ btn: any Btn, levelPos: GridPos, isPressed: Bool) {
        updateLevelData(pos: levelPos, isPressed: isPressed)
        delegate?.gridBtnDidPress(self, btn: btn, pos: levelPos)
    }
}
