//
//  FilterColor.swift
//  Filter Simulation
//
//  Created by Ari Jaaksi on 24.6.2025.
// Copyright (C) 2025 Ari Jaaksi. All rights reserved.
// Licensed under GPLv3 or a commercial license.
// See LICENSE.txt for details or contact [ari@slowlight.art] for commercial licensing.
//
import SwiftUI

enum FilterColor: String, CaseIterable {
    case none, red, green, blue, yellow, orange, violet, pinhole

    /*var hueCenter: Float {
        switch self {
        case .none: return 0
        case .red: return 0
        case .yellow: return 60
        case .green: return 120
        case .blue: return 240
        case .orange: return 30
        case .violet: return 327
        case .pinhole: return 0 //unused
        }
    }*/

    var rgb: SIMD3<Float> {
        switch self {
        case .none: return SIMD3<Float>(0.0, 0.0, 0.0)
        case .red: return SIMD3<Float>(1.0, 0.0, 0.0)  //punainen ilman vuotoa ==> parempi simu!
        case .green: return SIMD3<Float>(0.0, 1.0, 0.0)
        case .blue: return SIMD3<Float>(0.0, 0.2, 1.0)   //blue slopes to green ihan pikkusen vaan!!!
        case .yellow: return SIMD3<Float>(1.0, 1.0, 0.0)
        case .orange: return SIMD3<Float>(1.0, 0.5, 0.0)
        case .violet: return SIMD3<Float>(0.07, 0.0, 1.0)  // Simulating IR / red leakage of many Violet Filters
        case .pinhole: return SIMD3<Float>(0.0, 0.0, 0.0)
        }
    }
    
    var color: Color {
        switch self {
        case .none:
            return Color.gray.opacity(0.5)
        case .red:
            return Color(red: 1.0, green: 0.0, blue: 0.0)
        case .green:
            return Color(red: 0.0, green: 1.0, blue: 0.0)
        case .blue:
            return Color(red: 0.0, green: 0.2, blue: 1.0)
        case .yellow:
            return Color(red: 1.0, green: 1.0, blue: 0.0)
        case .orange:
            return Color(red: 1.0, green: 0.5, blue: 0.0)
        case .violet:
            return Color(red: 0.07, green: 0.0, blue: 1.0)
        case .pinhole:
            return Color(red: 1.0, green: 1.0, blue: 1.0)
        }
    }
    
    var brightnessFactor: Float {
        switch self {
        case .none: return 1.0
        case .red: return 1.0
        case .green: return 1.0
        case .blue: return 1.15  // boost blue filter a bit
        case .yellow: return 0.95
        case .orange: return 1.05
        case .violet: return 1.25
        case .pinhole: return 1.0
        }
    }
}

