//
//  ContentView.swift
//  Filter Simulation
//
//  Created by Ari Jaaksi on 24.6.2025.
// Copyright (C) 2025 Ari Jaaksi. All rights reserved.
// Licensed under GPLv3 or a commercial license.
// See LICENSE.txt for details or contact [ari@slowlight.art] for commercial licensing.
//
import SwiftUI
import Photos

struct WrapStack<Content: View>: View {
    var spacing: CGFloat = 8
    @ViewBuilder var content: () -> Content

    var body: some View {
        GeometryReader { geometry in
            let maxWidth = geometry.size.width
            var x: CGFloat = 0
            var y: CGFloat = 0

            ZStack(alignment: .topLeading) {
                content()
                    .fixedSize()
                    .padding(.all, 0)
                    .background(GeometryReader { itemGeo in
                        Color.clear.onAppear {
                            let itemWidth = itemGeo.size.width + spacing
                            if x + itemWidth > maxWidth {
                                x = 0
                                y += itemGeo.size.height + spacing
                            }
                            x += itemWidth
                        }
                    })
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .frame(height: 120) // tweak this as needed to ensure room in landscape
    }
}


struct ContentView: View {
    //@StateObject private var viewModel = CameraViewModel()
    @ObservedObject var viewModel: CameraViewModel
    @State private var selectedFilter: FilterColor = .none

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Background Image (Full-screen)
                if let image = viewModel.image {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                        .frame(width: geometry.size.width, height: geometry.size.height)
                        .clipped()
                } else {
                    Color.black
                }
                
                
                // UI Overlay
                VStack {
                    Spacer()

                    VStack(spacing: 16) {
                        // Top button row
                        HStack(spacing: 12) {
                            Button(action: {
                                selectedFilter = .none
                                viewModel.selectedFilter = .none
                            }) {
                                Text("REMOVE FILTER")
                                    //.font(.subheadline)
                                    .bold()
                                    .font(.system(size: 15, weight: .heavy, design: .rounded))
                                    .frame(minWidth: 80)
                                    .padding(.vertical, 10)
                                    .padding(.horizontal, 16)
                                    .background(Color.gray)
                                    .foregroundColor(.black)
                                    .cornerRadius(8)
                            }

                            Button(action: {
                                if let baseImage = viewModel.image {
                                    let filteredImage = renderImageWithFilterName(
                                        image: baseImage,
                                        filterName: selectedFilter.rawValue.capitalized
                                    )

                                    PHPhotoLibrary.requestAuthorization { status in
                                        if status == .authorized || status == .limited {
                                            UIImageWriteToSavedPhotosAlbum(filteredImage, nil, nil, nil)
                                        } else {
                                            print("Access denied.")
                                        }
                                    }
                                }
                            }) {
                                Text("SAVE IMAGE")
                                    .bold()
                                    .font(.system(size: 15, weight: .heavy, design: .rounded))
                                    //.font(.subheadline)
                                    .frame(minWidth: 80)
                                    .padding(.vertical, 10)
                                    .padding(.horizontal, 16)
                                    .background(Color.black.opacity(0.7))
                                    .foregroundColor(.white)
                                    .cornerRadius(8)
                            }
                        }
                    // Second and third rows of filter buttons (unchanged)
                    // (you can reinsert your HStacks for filter selections here)
                    
                    //Second line
                    HStack(spacing: 12) {
                        ForEach(FilterColor.allCases[1...3], id: \.self) { filter in
                            Button(action: {
                                selectedFilter = filter
                                viewModel.selectedFilter = filter
                            }) {
                                Text(filter.rawValue.capitalized)
                                    .bold()
                                    .font(.system(size: 15, weight: .heavy, design: .rounded))
                                    .frame(minWidth: 80)
                                    .padding(.vertical, 10)
                                    .padding(.horizontal, 16)
                                    .background(filter.color.opacity(selectedFilter == filter ? 1.0 : 0.5))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 8)
                                            .stroke(Color.white.opacity(selectedFilter == filter ? 0.8 : 0), lineWidth: 6)
                                    )
                                    .shadow(color: selectedFilter == filter ? .white.opacity(2.0) : .clear, radius: 6)
                                    .foregroundColor(.black)
                                    .cornerRadius(8)
                            }
                        }
                    }
                    
                    //Third line
                    HStack(spacing: 12) {
                        ForEach(FilterColor.allCases[4...6], id: \.self) { filter in
                            Button(action: {
                                selectedFilter = filter
                                viewModel.selectedFilter = filter
                            }) {
                                Text(filter.rawValue.capitalized)
                                    .bold()
                                    .font(.system(size: 15, weight: .heavy, design: .rounded))
                                    .frame(minWidth: 80)
                                    .padding(.vertical, 10)
                                    .padding(.horizontal, 16)
                                    .background(filter.color.opacity(selectedFilter == filter ? 1.0 : 0.5))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 8)
                                            .stroke(Color.white.opacity(selectedFilter == filter ? 0.8 : 0), lineWidth: 6)
                                    )
                                    .shadow(color: selectedFilter == filter ? .white.opacity(2.0) : .clear, radius: 6)
                                    .foregroundColor(.black)
                                    .cornerRadius(8)
                            }
                        }
                    }
                    
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 24)
            }
        }
        .ignoresSafeArea()
        .onAppear {
            viewModel.selectedFilter = selectedFilter
        }
        .background(Color.black)
        .ignoresSafeArea()
    }
}
 

    private func filterButton(for filter: FilterColor) -> some View {
        Button(action: {
            selectedFilter = filter
            viewModel.selectedFilter = filter
        }) {
            Text(filter.rawValue.capitalized)
                .font(.subheadline)
                .frame(minWidth: 80)
                .padding(.vertical, 10)
                .padding(.horizontal, 16)
                .background(filter.color.opacity(selectedFilter == filter ? 1.0 : 0.5))
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(Color.white.opacity(selectedFilter == filter ? 0.8 : 0), lineWidth: 6)
                )
                .shadow(color: selectedFilter == filter ? .white.opacity(0.4) : .clear, radius: 4)
                .foregroundColor(.black)
                .cornerRadius(8)
        }
    }
}




func renderImageWithFilterName(image: UIImage, filterName: String) -> UIImage {
    let font = UIFont.boldSystemFont(ofSize: 48)
    let textColor = UIColor.white
    let padding: CGFloat = 32

    let renderer = UIGraphicsImageRenderer(size: image.size)
    return renderer.image { context in
        image.draw(at: .zero)

        let attributes: [NSAttributedString.Key: Any] = [
            .font: font,
            .foregroundColor: textColor,
            .shadow: NSShadow() // Optional: add shadow for visibility
        ]

        //let text = filterName
        let text = "Filter Used: " + filterName
        let textSize = text.size(withAttributes: attributes)
        let point = CGPoint(
            x: (image.size.width - textSize.width) / 2,
            y: image.size.height - textSize.height - padding
        )
        text.draw(at: point, withAttributes: attributes)
    }
}


class ImageSaver {
    func save(_ image: UIImage) {
        UIImageWriteToSavedPhotosAlbum(image, self, #selector(saveCompleted(_:didFinishSavingWithError:contextInfo:)), nil)
    }

    @objc private func saveCompleted(_ image: UIImage, didFinishSavingWithError error: Error?, contextInfo: UnsafeRawPointer) {
        if let error = error {
            print("Save error: \(error.localizedDescription)")
        } else {
            print("Image saved successfully!")
        }
    }
}

