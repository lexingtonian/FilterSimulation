//
//  MainContainerView.swift
//  Filter Simulation
//
//  Created by Ari Jaaksi on 28.6.2025.
// Copyright (C) 2025 Ari Jaaksi. All rights reserved.
// Licensed under GPLv3 or a commercial license.
// See LICENSE.txt for details or contact [ari@slowlight.art] for commercial licensing.
//

import Foundation
import SwiftUI

/* struct MainContainerView: View {
    var body: some View {
        TabView {
            ContentView()
            PinholeSimulatorView()
            NDFilterCalculator()
        }
        .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
    }
}*/

struct MainContainerView: View {
    @StateObject private var sharedCamera = CameraViewModel()

    var body: some View {
        TabView {
            ContentView(viewModel: sharedCamera)
            PinholeSimulatorView(viewModel: sharedCamera)
            NDFilterCalculator() // No camera needed
            AboutView() 
        }
        .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
    }
}
