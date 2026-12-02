//
//  Noise.swift
//  AHA
//
//  Created by Juan Gabriel Borsacchi Marques on 30/11/26.
//

import SwiftUI
import CoreImage
import CoreImage.CIFilterBuiltins

private enum NoiseGenerator {
    static let texture: Image? = {
        let context = CIContext()
        
        let noise = CIFilter.randomGenerator()
        
        let mono = CIFilter.colorMonochrome()
        mono.inputImage = noise.outputImage
        mono.color = CIColor(red: 138/255, green: 138/255, blue: 138/255) // #8A8A8A
        mono.intensity = 1.0
        
        let rect = CGRect(x: 0, y: 0, width: 256, height: 256)
        guard let output = mono.outputImage,
              let cgImage = context.createCGImage(output, from: rect) else {
            return nil
        }
        
        return Image(uiImage: UIImage(cgImage: cgImage))
    }()
}

extension View {
    func noise(opacity: Double = 0.15) -> some View {
        self.overlay {
            if let noise = NoiseGenerator.texture {
                noise
                    .resizable(resizingMode: .tile)
                    .blendMode(.screen)
                    .opacity(opacity)
                    .allowsHitTesting(false)
            }
        }
    }
}
