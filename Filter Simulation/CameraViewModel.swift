//
//  CameraViewModel.swift
//  Filter Simulation
//
//  Created by Ari Jaaksi on 24.6.2025.
// Copyright (C) 2025 Ari Jaaksi. All rights reserved.
// Licensed under GPLv3 or a commercial license.
// See LICENSE.txt for details or contact [ari@slowlight.art] for commercial licensing.
//

import Metal
import MetalKit

import AVFoundation
import SwiftUI
import CoreImage

class CameraViewModel: NSObject, ObservableObject, AVCaptureVideoDataOutputSampleBufferDelegate {
    @Published var image: UIImage?
    var selectedFilter: FilterColor = .none

    private let context = CIContext()
    private let session = AVCaptureSession()
    
    
    //Pinhole==>
    private var pinholeSize: Double = 0.3
    private var sensorType: String = "35mm"
    private var simulateBW = true
    
    func setPinholeSettings(size: Double, sensor: String, isMono: Bool) {
        pinholeSize = size
        sensorType = sensor
        simulateBW = isMono
    }
    
    //<==Pinhole

    override init() {
        super.init()
        setupCamera()
    }
    
    func texture(from ciImage: CIImage, device: MTLDevice) throws -> MTLTexture {
        let context = CIContext()
        guard let cgImage = context.createCGImage(ciImage, from: ciImage.extent) else {
            throw NSError(domain: "MetalBridge", code: -1, userInfo: nil)
        }

        let loader = MTKTextureLoader(device: device)
        return try loader.newTexture(cgImage: cgImage, options: [
            MTKTextureLoader.Option.SRGB : false
        ])
    }

    

    func setupCamera() {
        session.sessionPreset = .photo

        guard let device = AVCaptureDevice.default(for: .video),
              let input = try? AVCaptureDeviceInput(device: device),
              session.canAddInput(input)
        else { return }

        session.addInput(input)

        let output = AVCaptureVideoDataOutput()
        output.setSampleBufferDelegate(self, queue: DispatchQueue(label: "videoQueue"))

        if session.canAddOutput(output) {
            session.addOutput(output)
        }

        // ✅ Start camera on background thread
        DispatchQueue.global(qos: .userInitiated).async {
            self.session.startRunning()
        }
    }

    func captureOutput(_ output: AVCaptureOutput,
                       didOutput sampleBuffer: CMSampleBuffer,
                       from connection: AVCaptureConnection) {
        guard let pixelBuffer = CMSampleBufferGetImageBuffer(sampleBuffer) else { return }

        let orientation = currentOrientation()
        let ciImage = CIImage(cvPixelBuffer: pixelBuffer).oriented(forExifOrientation: orientation)

        // ✅ Safely fetch selected filter
        var currentFilter: FilterColor = .none
        DispatchQueue.main.sync {
            currentFilter = self.selectedFilter
        }

        let filtered = applyFilter(to: ciImage, filter: currentFilter)

        if let cgImage = context.createCGImage(filtered, from: filtered.extent) {
            DispatchQueue.main.async {
                self.image = UIImage(cgImage: cgImage)
            }
        }
    }


    func currentOrientation() -> Int32 {
        var orientation: Int32 = 6 // fallback to .right

        DispatchQueue.main.sync {
            if let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
                switch scene.interfaceOrientation {
                case .landscapeLeft: orientation = 3  // up
                case .landscapeRight: orientation = 1 // down
                case .portraitUpsideDown: orientation = 8 // left
                default: orientation = 6 // right
                }
            }
        }

        return orientation
    }

    /*
     Before pinhole
     func applyFilter(to image: CIImage, filter: FilterColor) -> CIImage {
        guard filter != .none else {
            return image.applyingFilter("CIPhotoEffectMono")
        }
        return FilterColorKernel.apply(
            to: image,
            filterRGB: filter.rgb,
            brightnessFactor: filter.brightnessFactor
        )
    }*/
    
    func applyFilter(to image: CIImage, filter: FilterColor) -> CIImage {
        if filter == .pinhole {
            var output = image

            // 🧠 Simulate softness based on pinhole size (residual + deviation)
            let residualBlur: CGFloat = 1.5
            let deviation = abs(pinholeSize - 0.3)

            // 📏 Format multiplier simulates perceived softness on different sensor sizes
            let formatMultiplier: CGFloat = {
                switch sensorType {
                case "M4/3": return 2.5
                case "APS-C": return 2.0
                case "35mm": return 1.5
                case "Medium Format (6x7cm)": return 1.0
                case "Sheet Film 4x5\"": return 0.7
                case "Large Format 8x10\"": return 0.6
                default: return 1.0
                }
            }()

            let blurRadius = (residualBlur + deviation * 25) * formatMultiplier

            let blur = CIFilter.gaussianBlur()
            blur.inputImage = output
            blur.radius = Float(blurRadius)
            output = blur.outputImage ?? output

            // 🌒 Vignette intensity increases with format size to simulate angular light falloff
            let vignette = CIFilter.vignette()
            vignette.inputImage = output

            switch sensorType {
            case "M4/3":
                vignette.intensity = 0.2
                vignette.radius = 800
            case "APS-C":
                vignette.intensity = 0.3
                vignette.radius = 700
            case "35mm":
                vignette.intensity = 0.4
                vignette.radius = 600
            case "Medium Format (6x7cm)":
                vignette.intensity = 0.5
                vignette.radius = 500
            case "Sheet Film 4x5\"":
                vignette.intensity = 0.6
                vignette.radius = 400
            case "Large Format 8x10\"":
                vignette.intensity = 0.7
                vignette.radius = 350
            default:
                vignette.intensity = 0.4
                vignette.radius = 600
            }

            output = vignette.outputImage ?? output

            // ⚫ Optional monochrome simulation
            if simulateBW {
                let mono = CIFilter.photoEffectMono()
                mono.inputImage = output
                output = mono.outputImage ?? output
            }

            // 🖼 Crop result to match original image size
            output = output.cropped(to: image.extent)
            return output
        }

        // Default grayscale when no filter selected
        guard filter != .none else {
            return image.applyingFilter("CIPhotoEffectMono")
        }

        // RGB filter logic for other modes
        return FilterColorKernel.apply(
            to: image,
            filterRGB: filter.rgb,
            brightnessFactor: filter.brightnessFactor
        )
    }
    

}
