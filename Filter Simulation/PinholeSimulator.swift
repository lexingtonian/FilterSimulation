//
//  PinholeSimulator.swift
//  Filter Simulation
//
//  Created by Ari Jaaksi on 19.7.2025.
// Copyright (C) 2025 Ari Jaaksi. All rights reserved.
// Licensed under GPLv3 or a commercial license.
// See LICENSE.txt for details or contact [ari@slowlight.art] for commercial licensing.
//
import SwiftUI
import AVFoundation
import CoreImage
import CoreImage.CIFilterBuiltins

struct PinholeSimulatorView: View {
    @ObservedObject var viewModel: CameraViewModel
    //@StateObject private var pinholeCamera = CameraViewModel()
    @State private var pinholeSize: Double = 0.3
    @State private var sensorType = "6x6cm"
    @State private var isBlackAndWhite = true

    let sensorSizes = [
        "M4/3",
        "APS-C",
        "35mm",
        "6x6cm",
        "4x5\"",
        "8x10\""
    ]

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // 🖼️ Camera image rendering
                if let image = viewModel.image {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                        .frame(width: geometry.size.width, height: geometry.size.height)
                        .clipped()
                        .ignoresSafeArea()
                } else {
                    Color.black.ignoresSafeArea()
                }

                // 🎛️ Control panel
                VStack(spacing: 14) {
                    Spacer()

                    VStack(spacing: 12) {
                        /*Text("Pinhole Simulation")
                            .font(.headline)
                            .foregroundColor(.white)*/

                        VStack(alignment: .leading, spacing: 4) {
                            Text("Pinhole Size: \(String(format: "%.2f", pinholeSize)) mm")
                                .font(.system(size: 15, weight: .heavy, design: .rounded))
                                .foregroundColor(.white)

                            Slider(value: $pinholeSize, in: 0.1...0.5, step: 0.01)
                                .onChange(of: pinholeSize) { newSize in
                                    viewModel.setPinholeSettings(size: newSize, sensor: sensorType, isMono: isBlackAndWhite)
                                    viewModel.selectedFilter = .pinhole
                                }
                            
                            Text("  ")
                            Text("Image Size:")
                                .foregroundColor(.white)
                                .font(.system(size: 15, weight: .heavy, design: .rounded))
                        }

                        Picker("Sensor", selection: $sensorType) {
                            

                            
                            ForEach(sensorSizes, id: \.self) { size in
                                Text(size)
                                    .foregroundColor(sensorType == size ? .white : .gray)
                                    .fontWeight(sensorType == size ? .bold : .regular)
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.8)
                            }
                        }
                        .pickerStyle(.segmented)
                        .onChange(of: sensorType) { newSensor in
                            viewModel.setPinholeSettings(size: pinholeSize, sensor: newSensor, isMono: isBlackAndWhite)
                            viewModel.selectedFilter = .pinhole
                        }

                        Toggle("Black & White", isOn: $isBlackAndWhite)
                            .onChange(of: isBlackAndWhite) { newBW in
                                viewModel.setPinholeSettings(size: pinholeSize, sensor: sensorType, isMono: newBW)
                                viewModel.selectedFilter = .pinhole
                            }
                            .foregroundColor(.white)
                            .font(.system(size: 15, weight: .heavy, design: .rounded))
                    }
                    .padding()
                    .frame(maxWidth: 400)
                    .background(Color.black.opacity(0.15)) // Selection canvas background
                    .cornerRadius(16)
                    .padding(.bottom, 30)
                    .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.horizontal, 16)
            }
        }
        .onAppear {
            viewModel.setPinholeSettings(size: pinholeSize, sensor: sensorType, isMono: isBlackAndWhite)
            viewModel.selectedFilter = .pinhole
        }
    }
}
