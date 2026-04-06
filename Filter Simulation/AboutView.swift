//
//  AboutView.swift
//  Filter Simulation
//
//  Created by Ari Jaaksi on 19.7.2025.
// Copyright (C) 2025 Ari Jaaksi. All rights reserved.
// Licensed under GPLv3 or a commercial license.
// See LICENSE.txt for details or contact [ari@slowlight.art] for commercial licensing.
//

import Foundation
import SwiftUI

struct AboutView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("Filter Simulation")
                    //.font(.largeTitle)
                    .font(.system(size: 20, weight: .heavy, design: .rounded))
                    .bold()
                    .padding(.bottom)

                Text("""

• **Color Filter Simulator** 
— Visualize how different color filters affect black-and-white photographs.


• **Pinhole Simulator** 
— Visualize the sharpness of your pinhole images across different film sizes and pinhole diameters. This is only an approximation, based on an 80mm focal length, and does not simulate accurate depth of field. 


• **ND Filter Calculator** 
— Calculate exposure times when using Neutral Density filters. Reciprocity failure NOT taken into account; you must add it if needed!


Swipe left or right to move between different simulations.

""")
                //.font(.body)
                .font(.system(size: 20, design: .rounded))

                Spacer()
            }
            .padding()
        }
        .background(Color(.systemBackground))
    }
}
