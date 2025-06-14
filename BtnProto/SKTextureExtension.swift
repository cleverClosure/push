//
//  SKTextureExtension.swift
//  BtnProto
//
//  Created by Tim Isaev on 07.01.2020.
//  Copyright © 2020 Tim Isaev. All rights reserved.
//

import SpriteKit.SKTexture


extension SKTexture {
    
    enum GradientDirection {
        case up
        case left
        case upLeft
        case upRight
    }
    
    convenience init(size: CGSize, startColor: SKColor, endColor: SKColor, direction: GradientDirection = .up, grainIntensity: CGFloat = 0.0) {
        let context = CIContext(options: nil)
        let filter = CIFilter(name: "CILinearGradient")!
        let startVector: CIVector
        let endVector: CIVector
        
        filter.setDefaults()
        
        switch direction {
        case .up:
            startVector = CIVector(x: size.width/2, y: 0)
            endVector   = CIVector(x: size.width/2, y: size.height)
        case .left:
            startVector = CIVector(x: size.width, y: size.height/2)
            endVector   = CIVector(x: 0, y: size.height/2)
        case .upLeft:
            startVector = CIVector(x: size.width, y: 0)
            endVector   = CIVector(x: 0, y: size.height)
        case .upRight:
            startVector = CIVector(x: 0, y: 0)
            endVector   = CIVector(x: size.width, y: size.height)
        }
        
        filter.setValue(startVector, forKey: "inputPoint0")
        filter.setValue(endVector, forKey: "inputPoint1")
        filter.setValue(CIColor(color: startColor), forKey: "inputColor0")
        filter.setValue(CIColor(color: endColor), forKey: "inputColor1")
        
        var outputImage = filter.outputImage!
        
        if grainIntensity > 0 {
            let noiseFilter = CIFilter(name: "CIRandomGenerator")!
            noiseFilter.setDefaults()
            
            let blendFilter = CIFilter(name: "CIScreenBlendMode")!
            blendFilter.setValue(outputImage, forKey: "inputBackgroundImage")
            blendFilter.setValue(noiseFilter.outputImage!, forKey: "inputImage")
            
            let alphaFilter = CIFilter(name: "CIColorMatrix")!
            alphaFilter.setValue(blendFilter.outputImage!, forKey: "inputImage")
            alphaFilter.setValue(CIVector(x: 1, y: 0, z: 0, w: 0), forKey: "inputRVector")
            alphaFilter.setValue(CIVector(x: 0, y: 1, z: 0, w: 0), forKey: "inputGVector")
            alphaFilter.setValue(CIVector(x: 0, y: 0, z: 1, w: 0), forKey: "inputBVector")
            alphaFilter.setValue(CIVector(x: 0, y: 0, z: 0, w: grainIntensity), forKey: "inputAVector")
            
            let compositeFilter = CIFilter(name: "CISourceOverCompositing")!
            compositeFilter.setValue(alphaFilter.outputImage!, forKey: "inputImage")
            compositeFilter.setValue(outputImage, forKey: "inputBackgroundImage")
            
            outputImage = compositeFilter.outputImage!
        }
        
        let image = context.createCGImage(outputImage, from: CGRect(origin: .zero, size: size))
        
        self.init(cgImage: image!)
    }
}
