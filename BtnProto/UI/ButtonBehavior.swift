//
//  ButtonBehavior.swift
//  BtnProto
//
//  Created by Claude on 2025.
//  Copyright © 2025 Tim Isaev. All rights reserved.
//

import Foundation

protocol ButtonBehavior {
    func handleTap(button: ButtonNode)
    func attemptToggle(button: ButtonNode, delay: Double)
}

// MARK: - Standard Behavior
struct StandardButtonBehavior: ButtonBehavior {
    func handleTap(button: ButtonNode) {
        button.toggle()
    }
    
    func attemptToggle(button: ButtonNode, delay: Double) {
        if delay <= 0 {
            button.toggle()
        } else {
            DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
                button.toggle()
            }
        }
    }
}

// MARK: - Locked Behavior
struct LockedButtonBehavior: ButtonBehavior {
    func handleTap(button: ButtonNode) {
        // Locked buttons don't respond to direct taps
        // Show shake animation to indicate they can't be pressed
        button.shake()
    }
    
    func attemptToggle(button: ButtonNode, delay: Double) {
        // Locked buttons CAN be toggled by neighbors
        if delay <= 0 {
            button.toggle()
        } else {
            DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
                button.toggle()
            }
        }
    }
}

// MARK: - Independent Behavior
struct IndependentButtonBehavior: ButtonBehavior {
    func handleTap(button: ButtonNode) {
        button.toggle()
    }
    
    func attemptToggle(button: ButtonNode, delay: Double) {
        // Independent buttons don't toggle from neighbors
    }
}

// MARK: - Empty Behavior
struct EmptyButtonBehavior: ButtonBehavior {
    func handleTap(button: ButtonNode) {
        // Empty buttons have no behavior
    }
    
    func attemptToggle(button: ButtonNode, delay: Double) {
        // Empty buttons can't be toggled
    }
}