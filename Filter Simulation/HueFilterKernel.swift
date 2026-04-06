//
//  HueFilterKernel.swift
//  Filter Simulation
//
//  Created by Ari Jaaksi on 24.6.2025.// Copyright (C) 2025 Ari Jaaksi. All rights reserved.
// Licensed under GPLv3 or a commercial license.
// See LICENSE.txt for details or contact [ari@slowlight.art] for commercial licensing.


//import CoreImage
import CoreImage.CIFilterBuiltins

class FilterColorKernel {
    static let kernel: CIColorKernel = {
        let source = """
        kernel vec4 colorMatch(__sample image, vec3 filterColor, float brightnessBoost) {
            vec3 c = image.rgb;

            // Normalize both vectors
            vec3 cNorm = normalize(c);
            vec3 fNorm = normalize(filterColor);

            // Similarity based on dot product
            float similarity = dot(cNorm, fNorm); // Range: 0 to 1 (or slightly above)

            // Clip and soften response
            similarity = clamp(similarity, 0.0, 1.0);
            similarity = smoothstep(0.0, 1.0, similarity);

            // Grayscale luminance
            float brightness = dot(c, vec3(0.299, 0.587, 0.114));
            float filtered = brightness * similarity * brightnessBoost;

            return vec4(vec3(filtered), 1.0);
        }
        """
        guard let kernel = CIColorKernel(source: source) else {
            fatalError("Failed to compile CIColorKernel")
        }
        return kernel
    }()

    static func apply(to input: CIImage, filterRGB: SIMD3<Float>, brightnessFactor: Float) -> CIImage {
        let vector = CIVector(x: CGFloat(filterRGB.x), y: CGFloat(filterRGB.y), z: CGFloat(filterRGB.z))
        let args: [Any] = [input, vector, brightnessFactor]
        return kernel.apply(extent: input.extent, arguments: args) ?? input
    }

}

