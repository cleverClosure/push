//
//  ButtonStyle.swift
//  BtnProto
//
//  Created by Claude on 2025.
//  Copyright © 2025 Tim Isaev. All rights reserved.
//

import UIKit
import SpriteKit

struct ButtonStyle {
    let mainColor: UIColor
    let innerColor: UIColor
    let darkerColor: UIColor
    let overlayTexture: String?
    let iconTexture: String?
    let cornerRadius: CGFloat
    let edgeThickness: CGFloat
    let hasInnerSquare: Bool
    let hasEdgeFrame: Bool
    let isInteractable: Bool
    
    init(
        mainColor: UIColor,
        innerColor: UIColor? = nil,
        overlayTexture: String? = nil,
        iconTexture: String? = nil,
        cornerRadius: CGFloat = Constant.Dimension.btnMainRadius,
        edgeThickness: CGFloat = Constant.Dimension.btnEdgeThinckness,
        hasInnerSquare: Bool = true,
        hasEdgeFrame: Bool = true,
        isInteractable: Bool = true
    ) {
        self.mainColor = mainColor
        self.innerColor = innerColor ?? mainColor.lighter(by: 30)
        self.darkerColor = mainColor.darker(by: 30)
        self.overlayTexture = overlayTexture
        self.iconTexture = iconTexture
        self.cornerRadius = cornerRadius
        self.edgeThickness = edgeThickness
        self.hasInnerSquare = hasInnerSquare
        self.hasEdgeFrame = hasEdgeFrame
        self.isInteractable = isInteractable
    }
}

extension ButtonStyle {
    static let empty = ButtonStyle(
        mainColor: .clear,
        innerColor: .clear,
        hasInnerSquare: false,
        hasEdgeFrame: false,
        isInteractable: false
    )
    
    static let standard = ButtonStyle(
        mainColor: ButtonColor.blue.main,
        innerColor: ButtonColor.blue.inner
    )
    
    static let locked = ButtonStyle(
        mainColor: ButtonColor.purp.main,
        innerColor: ButtonColor.purp.inner,
        overlayTexture: "lighterStripes",
        iconTexture: "lock",
        isInteractable: true  // Needs to be true to receive touches, but behavior will ignore them
    )
    
    static let independent = ButtonStyle(
        mainColor: ButtonColor.beige.main,
        innerColor: ButtonColor.beige.inner
    )
}