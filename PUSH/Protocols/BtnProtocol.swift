//
//  BtnProtocol.swift
//  BtnProto
//
//  Created by Tim Isaev on 10.12.2019.
//  Copyright © 2019 Tim Isaev. All rights reserved.
//

import SpriteKit

protocol BtnDelegate: AnyObject {
    func btnDidPress(_ btn: any Btn, levelPos: GridPos, isPressed: Bool)
}

protocol Btn: SKShapeNode {
    var pos: GridPos { get set }
    var isPressed: Bool { get set }
    var delegate: BtnDelegate? { get set }
    var type: BtnType { get }
    func attemptToggle(delay: Double)
}

extension Btn {
    func attemptToggle(delay: Double) {}
}