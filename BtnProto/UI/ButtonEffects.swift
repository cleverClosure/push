//
//  ButtonEffects.swift
//  BtnProto
//
//  Created by Claude on 2025.
//  Copyright © 2025 Tim Isaev. All rights reserved.
//

import Foundation

protocol ButtonEffects {
    func playTapEffects()
}

struct DefaultButtonEffects: ButtonEffects {
    func playTapEffects() {
        fxPlayer.start(name: "tap")
        VibroManager.peek()
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.14) {
            VibroManager.peek()
        }
    }
}

struct SilentButtonEffects: ButtonEffects {
    func playTapEffects() {
        // No effects
    }
}