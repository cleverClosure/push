//
//  BackgroundFactory.swift
//  BtnProto
//
//  Created by Tim Isaev on 07.01.2020.
//  Copyright © 2020 Tim Isaev. All rights reserved.
//

import SpriteKit


class BackgroundFactory {
    static func getBackground(size: CGSize) -> SKSpriteNode {
        let texture = SKTexture(size: size, startColor: SKColor(hex: 0x4DA59B), endColor: SKColor(hex: 0xF0A68A), grainIntensity: 0.05)
        let sprite = SKSpriteNode(texture: texture)
        sprite.size = size
        sprite.color = .clear
        sprite.zPosition = -100
        
        addStars(to: sprite, size: size)
        
        return sprite
    }
    
    private static func addStars(to background: SKSpriteNode, size: CGSize) {
        let starCount = 50
        
        for _ in 0..<starCount {
            let starType = Int.random(in: 0...1)
            let star = createStar(type: starType)
            
            let x = CGFloat.random(in: -size.width/2...size.width/2)
            let y = CGFloat.random(in: -size.height/2...size.height/2)
            star.position = CGPoint(x: x, y: y)
            
            // Adjusted scale range for smaller stars
            let randomScale = CGFloat.random(in: 0.3...0.8)
            star.setScale(randomScale)
            
            // Add glow effect for better visibility
            star.glowWidth = CGFloat.random(in: 0.5...2.0)
            
            // Twinkling animation
            let currentAlpha = star.alpha
            let wait = SKAction.wait(forDuration: Double.random(in: 0...3))
            let fadeOut = SKAction.fadeAlpha(to: currentAlpha * 0.5, duration: Double.random(in: 1.5...2.5))
            let fadeBack = SKAction.fadeAlpha(to: currentAlpha, duration: Double.random(in: 1.5...2.5))
            let twinkle = SKAction.sequence([fadeOut, fadeBack])
            let repeatTwinkle = SKAction.repeatForever(twinkle)
            let sequence = SKAction.sequence([wait, repeatTwinkle])
            
            star.run(sequence)
            background.addChild(star)
        }
    }
    
    private static func createStar(type: Int) -> SKShapeNode {
        if type == 0 {
            // 4-pointed star
            let path = UIBezierPath()
            path.move(to: CGPoint(x: 0, y: 4))
            path.addLine(to: CGPoint(x: 1, y: 1))
            path.addLine(to: CGPoint(x: 4, y: 0))
            path.addLine(to: CGPoint(x: 1, y: -1))
            path.addLine(to: CGPoint(x: 0, y: -4))
            path.addLine(to: CGPoint(x: -1, y: -1))
            path.addLine(to: CGPoint(x: -4, y: 0))
            path.addLine(to: CGPoint(x: -1, y: 1))
            path.close()
            
            let star = SKShapeNode(path: path.cgPath)
            star.fillColor = SKColor(white: 1.0, alpha: 1.0)
            star.strokeColor = SKColor(white: 1.0, alpha: 0.5)
            star.lineWidth = 0.5
            star.alpha = CGFloat.random(in: 0.7...1.0)
            star.zPosition = 10
            return star
        } else {
            // Simple dot
            let star = SKShapeNode(circleOfRadius: 0.7)
            star.fillColor = SKColor(white: 1.0, alpha: 1.0)
            star.strokeColor = SKColor(white: 1.0, alpha: 0.3)
            star.lineWidth = 0.5
            star.alpha = CGFloat.random(in: 0.6...0.9)
            star.zPosition = 10
            return star
        }
    }
}
