//
//  BtnFactory.swift
//  BtnProto
//
//  Created by Tim Isaev on 10.12.2019.
//  Copyright © 2019 Tim Isaev. All rights reserved.
//

import UIKit


class BtnFactory {
    
    static func createBtn(type: BtnType, pos: CGPoint, levelPos: GridPos, isPressed: Bool? = nil, delay: Double = 0) -> any Btn {
        let size = CGSize(width: Constant.Dimension.btnSize, height: Constant.Dimension.btnSize)
        
        let style: ButtonStyle
        let behavior: ButtonBehavior
        let effects: ButtonEffects
        
        switch type {
        case .std:
            style = .standard
            behavior = StandardButtonBehavior()
            effects = DefaultButtonEffects()
        case .locked:
            style = .locked
            behavior = LockedButtonBehavior()
            effects = DefaultButtonEffects()
        case .independent:
            style = .independent
            behavior = IndependentButtonBehavior()
            effects = DefaultButtonEffects()
        case .empty:
            style = .empty
            behavior = EmptyButtonBehavior()
            effects = SilentButtonEffects()
        }
        
        let btn = ButtonNode(
            type: type,
            style: style,
            size: size,
            pos: levelPos,
            behavior: behavior,
            effects: effects
        )
        
        btn.position = pos
        
        // Determine final pressed state: empty buttons default to true, others default to false
        let finalIsPressed = isPressed ?? (type == .empty ? true : false)
        btn.setInitialState(isPressed: finalIsPressed, delay: delay)
        
        return btn
    }
}
