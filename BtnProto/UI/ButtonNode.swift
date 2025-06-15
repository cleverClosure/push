//
//  ButtonNode.swift
//  BtnProto
//
//  Created by Claude on 2025.
//  Copyright © 2025 Tim Isaev. All rights reserved.
//

import SpriteKit

final class ButtonNode: SKShapeNode {
    
    // MARK: - State
    enum State {
        case pressed
        case released
    }
    
    private(set) var state: State = .released
    
    var isPressed: Bool {
        get { state == .pressed }
        set { setState(newValue ? .pressed : .released, animated: false) }
    }
    
    // MARK: - Properties
    var pos: GridPos
    weak var delegate: BtnDelegate?
    let type: BtnType
    
    private let style: ButtonStyle
    private let effects: ButtonEffects
    private let behavior: ButtonBehavior
    
    // MARK: - Visual Components
    private var bgPart: SKShapeNode!
    private var bottomPart: SKShapeNode!
    private var edgeFrame: SKShapeNode?
    private var innerSquare: SKShapeNode?
    private var cropNode: SKCropNode?
    private var overlay: SKSpriteNode?
    private var icon: SKSpriteNode?
    
    // MARK: - Animation Properties
    private let btnUnPressAnimationDiff: CGFloat = Constant.Dimension.btnBottomHeight / 1.4
    private let upABitAnimationDiff: CGFloat = (Constant.Dimension.btnBottomHeight / 2) * 0.4
    
    private lazy var down = SKAction.moveBy(x: 0, y: -btnUnPressAnimationDiff, duration: 0.1)
    private lazy var upABit = SKAction.moveBy(x: 0, y: upABitAnimationDiff, duration: 0.09)
    private lazy var downABit = SKAction.moveBy(x: 0, y: -upABitAnimationDiff, duration: 0.09)
    private lazy var up = SKAction.moveBy(x: 0, y: btnUnPressAnimationDiff, duration: 0.1)
    
    private let fadeIn = SKAction.fadeIn(withDuration: 0.1)
    private let fadeOut = SKAction.fadeOut(withDuration: 0.1)
    
    // MARK: - Initialization
    init(
        type: BtnType,
        style: ButtonStyle,
        size: CGSize,
        pos: GridPos,
        behavior: ButtonBehavior,
        effects: ButtonEffects = DefaultButtonEffects()
    ) {
        self.type = type
        self.style = style
        self.pos = pos
        self.behavior = behavior
        self.effects = effects
        
        super.init()
        
        setup(size: size)
        isUserInteractionEnabled = style.isInteractable
        name = "btn"
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - Setup
    private func setup(size: CGSize) {
        let rect = CGRect(origin: .zero, size: size)
        
        // Configure self as invisible container
        self.path = CGPath(rect: rect, transform: nil)
        self.fillColor = .clear
        self.strokeColor = .clear
        
        // Build visual components
        addBackground(rect: rect)
        addBottomPart(rect: rect)
        
        if style.hasEdgeFrame {
            addEdgeFrame(rect: rect)
        }
        
        if style.hasInnerSquare {
            addInnerSquare(rect: rect)
        }
        
        if let overlayTexture = style.overlayTexture {
            addOverlay(texture: overlayTexture, rect: rect)
        }
        
        if let iconTexture = style.iconTexture {
            addIcon(texture: iconTexture, rect: rect)
        }
    }
    
    // MARK: - Visual Components Setup
    private func addBackground(rect: CGRect) {
        bgPart = SKShapeNode(rect: rect, cornerRadius: style.cornerRadius)
        bgPart.fillColor = style.mainColor
        bgPart.strokeColor = .clear
        bgPart.lineWidth = 0
        bgPart.zPosition = 1
        addChild(bgPart)
    }
    
    private func addBottomPart(rect: CGRect) {
        let bottomRect = CGRect(
            x: rect.minX,
            y: rect.minY - Constant.Dimension.btnBottomHeight,
            width: rect.width,
            height: rect.height
        )
        bottomPart = SKShapeNode(rect: bottomRect, cornerRadius: Constant.Dimension.btnBottomRadius)
        bottomPart.fillColor = style.darkerColor
        bottomPart.lineWidth = 0
        bottomPart.zPosition = 0
        addChild(bottomPart)
    }
    
    private func addEdgeFrame(rect: CGRect) {
        let thickness = style.edgeThickness
        let size = rect.width - thickness
        let frameRect = CGRect(
            x: rect.origin.x + (thickness / 2),
            y: rect.origin.y + (thickness / 2),
            width: size,
            height: size
        )
        
        edgeFrame = SKShapeNode(rect: frameRect, cornerRadius: Constant.Dimension.btnInnerRadius)
        edgeFrame!.fillColor = style.mainColor
        edgeFrame!.strokeColor = style.darkerColor
        edgeFrame!.lineWidth = 2
        edgeFrame!.zPosition = 1
        bgPart.addChild(edgeFrame!)
    }
    
    private func addInnerSquare(rect: CGRect) {
        let thickness = style.edgeThickness + 2
        let size = rect.width - thickness
        let innerRect = CGRect(
            x: rect.origin.x + (thickness / 2),
            y: rect.origin.y + (thickness / 2),
            width: size,
            height: size
        )
        
        innerSquare = SKShapeNode(rect: innerRect, cornerRadius: Constant.Dimension.btnInnerRadius)
        innerSquare!.fillColor = style.innerColor
        innerSquare!.strokeColor = style.innerColor.withAlphaComponent(0.7)
        innerSquare!.lineWidth = 1
        innerSquare!.glowWidth = 7
        innerSquare!.zPosition = 1
        innerSquare!.alpha = 0 // Initially hidden
        bgPart.addChild(innerSquare!)
    }
    
    private func addOverlay(texture: String, rect: CGRect) {
        cropNode = SKCropNode()
        
        let mask = SKSpriteNode(imageNamed: "boundsMask")
        mask.position = CGPoint(x: rect.midX, y: rect.midY)
        mask.scale(to: rect.size)
        cropNode!.maskNode = mask
        
        overlay = SKSpriteNode(imageNamed: texture)
        overlay!.position = mask.position
        overlay!.scale(to: rect.size)
        cropNode!.addChild(overlay!)
        
        cropNode!.zPosition = 2
        bgPart.addChild(cropNode!)
    }
    
    private func addIcon(texture: String, rect: CGRect) {
        icon = SKSpriteNode(imageNamed: texture)
        icon!.setScale(Constant.Dimension.btnSize / 50)
        icon!.position = CGPoint(x: rect.midX, y: rect.midY)
        icon!.zPosition = 3
        bgPart.addChild(icon!)
    }
    
    // MARK: - State Management
    func setInitialState(isPressed: Bool, delay: Double = 0) {
        self.isPressed = isPressed
        if isPressed {
            animatePress(duration: 0.1, delay: delay)
        } else {
            animatePress(duration: 0, delay: 0)
            animateUnPress(duration: 0.1, delay: delay)
        }
    }
    
    private func setState(_ newState: State, animated: Bool) {
        guard state != newState else { return }
        
        state = newState
        
        if animated {
            if state == .pressed {
                animatePress()
            } else {
                animateUnPress()
            }
        }
    }
    
    // MARK: - Touch Handling
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard style.isInteractable else { return }
        
        behavior.handleTap(button: self)
        effects.playTapEffects()
        delegate?.btnDidPress(self, levelPos: pos, isPressed: isPressed)
    }
    
    // MARK: - Button Actions
    func toggle() {
        setState(state == .pressed ? .released : .pressed, animated: true)
    }
    
    func attemptToggle(delay: Double = 0.05) {
        behavior.attemptToggle(button: self, delay: delay)
    }
    
    func shake() {
        // Create shake animation
        let moveLeft = SKAction.moveBy(x: -5, y: 0, duration: 0.05)
        let moveRight = SKAction.moveBy(x: 10, y: 0, duration: 0.05)
        let moveCenter = SKAction.moveBy(x: -5, y: 0, duration: 0.05)
        
        // Make the movements ease in/out for smoother animation
        moveLeft.timingMode = .easeInEaseOut
        moveRight.timingMode = .easeInEaseOut
        moveCenter.timingMode = .easeInEaseOut
        
        // Create sequence and repeat
        let shakeSequence = SKAction.sequence([moveLeft, moveRight, moveCenter])
        let shakeAction = SKAction.repeat(shakeSequence, count: 2)
        
        // Run on self to shake the entire button
        self.run(shakeAction)
    }
    
    // MARK: - Animations
    private func animatePress(duration: Double = 0.1, delay: Double = 0) {
        let wait = SKAction.wait(forDuration: delay)
        down.duration = duration
        fadeIn.duration = duration
        
        let bgSequence: [SKAction]
        if innerSquare != nil {
            let upABitWait = SKAction.wait(forDuration: 0.1)
            bgSequence = [wait, down, upABitWait, upABit]
        } else {
            bgSequence = [wait, down, upABit]
        }
        
        bgPart.run(SKAction.sequence(bgSequence))
        innerSquare?.run(SKAction.sequence([wait, fadeIn]))
    }
    
    private func animateUnPress(duration: Double = 0.1, delay: Double = 0) {
        let wait = SKAction.wait(forDuration: delay)
        up.duration = duration
        up.timingFunction = SpriteKitTimingFunctions.easeInQuad
        fadeOut.duration = duration
        
        innerSquare?.run(SKAction.sequence([wait, fadeOut]))
        
        let bgSequence: [SKAction]
        if innerSquare != nil {
            let downABitWait = SKAction.wait(forDuration: 0.1)
            bgSequence = [wait, downABit, downABitWait, up]
        } else {
            bgSequence = [wait, up]
        }
        
        bgPart.run(SKAction.sequence(bgSequence))
    }
}

// MARK: - Btn Protocol Conformance
extension ButtonNode: Btn {
    // All properties and methods already implemented
}