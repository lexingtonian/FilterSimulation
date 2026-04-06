//  NDFilterCalculator.swift
//  Filter Simulation
//
//  Created by Ari Jaaksi on 28.6.2025.
// Copyright (C) 2025 Ari Jaaksi. All rights reserved.
// Licensed under GPLv3 or a commercial license.
// See LICENSE.txt for details or contact [ari@slowlight.art] for commercial licensing.
//

import SwiftUI

// 📸 Shutter speed options — kept outside view to prevent identity mismatches
private let allShutterSpeeds: [NDFilterCalculator.ShutterSpeed] = [
    .init(display: "1/4000", seconds: 1/4000),
    .init(display: "1/2000", seconds: 1/2000),
    .init(display: "1/1000", seconds: 1/1000),
    .init(display: "1/500", seconds: 1/500),
    .init(display: "1/250", seconds: 1/250),
    .init(display: "1/125", seconds: 1/125),
    .init(display: "1/60", seconds: 1/60),
    .init(display: "1/30", seconds: 1/30),
    .init(display: "1/15", seconds: 1/15),
    .init(display: "1/8", seconds: 1/8),
    .init(display: "1/4", seconds: 1/4),
    .init(display: "1/2", seconds: 1/2),
    .init(display: "1\"", seconds: 1.0),
    .init(display: "2\"", seconds: 2.0),
    .init(display: "4\"", seconds: 4.0),
    .init(display: "8\"", seconds: 8.0),
    .init(display: "15\"", seconds: 15.0),
    .init(display: "30\"", seconds: 30.0)
]

struct NDFilterCalculator: View {
    struct ShutterSpeed: Identifiable, Hashable {
        let id = UUID()
        let display: String
        let seconds: Double
    }

    enum NDStrength: String, CaseIterable, Identifiable, Hashable, Equatable {
        case nd2 = "ND2"
        case nd4 = "ND4"
        case nd8 = "ND8"
        case nd16 = "ND16"
        case nd32 = "ND32"
        case nd64 = "ND64"
        case nd128 = "ND128"
        case nd256 = "ND256"
        case nd512 = "ND512"
        case nd1024 = "ND1024"

        var id: String { rawValue }

        var stops: Double {
            guard let value = Double(rawValue.replacingOccurrences(of: "ND", with: "")) else { return 0 }
            return log2(value)
        }
    }

    @State private var selectedSpeedID: UUID = allShutterSpeeds.first(where: { $0.display == "1/125" })?.id ?? allShutterSpeeds[0].id
    @State private var selectedND: NDStrength = .nd32

    var selectedBaseSpeed: ShutterSpeed {
        allShutterSpeeds.first(where: { $0.id == selectedSpeedID }) ?? allShutterSpeeds[0]
    }

    var adjustedTime: Double {
        selectedBaseSpeed.seconds * pow(2.0, selectedND.stops)
    }

    var formattedAdjustedTime: String {
        // print("adjustedTime", adjustedTime) //debug time if needed
        if adjustedTime < 1.0 {
            let denominator = Int(round(1.0 / adjustedTime))
            //Make sure values match camera available settings
            //e.g. 1/63 ==> 1/60
            var rounded_denominator: Int
            rounded_denominator = 4000
            if denominator <= 3000 {
                rounded_denominator = 2000
            }
            if denominator <= 1500 {
                rounded_denominator = 1000
            }
            if denominator <= 750 {
                rounded_denominator = 500
            }
            if denominator <= 375 {
                rounded_denominator = 250
            }
            if denominator <= 187 {
                rounded_denominator = 125
            }
            if denominator <= 92 {
                rounded_denominator = 60
            }
            if denominator <= 45 {
                rounded_denominator = 30
            }
            if denominator <= 22 {
                rounded_denominator = 15
            }
            if denominator <= 11 {
                rounded_denominator = 8
            }
            if denominator <= 6 {
                rounded_denominator = 4
            }
            if denominator <= 3 {
                rounded_denominator = 2
            }

            //return "1/\(denominator) sec"
            return "1/\(rounded_denominator) sec"
        } else if adjustedTime < 60.0 {
            return String(format: "%.1f sec", adjustedTime)
        } else if adjustedTime < 3600.0 {
            let minutes = Int(adjustedTime) / 60
            let seconds = Int(adjustedTime) % 60
            return "\(minutes)min \(seconds)sec"
        } else {
            let hours = Int(adjustedTime) / 3600
            let minutes = (Int(adjustedTime) % 3600) / 60
            let seconds = Int(adjustedTime) % 60
            return "\(hours)h \(minutes)min \(seconds)sec"
        }

    }

    var body: some View {
        NavigationView {
            Form {
                
                Text("ND Filter Calculator")
                    .bold()
                    .font(.system(size: 20, weight: .heavy, design: .rounded))
                    .frame(maxWidth: .infinity, alignment: .center)
                
                
                Section(header: Text("Base Shutter Speed")
                    .bold()
                    .font(.system(size: 15, weight: .heavy, design: .rounded))
                    .frame(maxWidth: .infinity, alignment: .center)
                ) {
                    Picker("Shutter Speed", selection: $selectedSpeedID) {
                        ForEach(allShutterSpeeds) { speed in
                            Text(speed.display)
                                .bold()
                                .tag(speed.id)
                        }
                    }
                    .pickerStyle(WheelPickerStyle())
                }

                Section(header: Text("ND Filter Strength")
                    .bold()
                    .font(.system(size: 15, weight: .heavy, design: .rounded))
                    .frame(maxWidth: .infinity, alignment: .center)
                ) {
                    Picker("ND Filter", selection: $selectedND) {
                        ForEach(NDStrength.allCases) { nd in
                            Text("\(nd.rawValue) (\(Int(nd.stops)) stops)")
                                .tag(nd)
                                .bold()
                        }
                    }
                    .pickerStyle(WheelPickerStyle())
                }

                Section(header: Text("Adjusted Exposure Time")
                    .bold()
                    .font(.system(size: 15, weight: .heavy, design: .rounded))
                    .frame(maxWidth: .infinity, alignment: .center)
                ) {
                    Text(formattedAdjustedTime)
                        .font(.title2)
                        .foregroundColor(.accentColor)
                        .frame(maxWidth: .infinity, alignment: .center)
                        .bold()
                }
            }
            //.navigationTitle("ND Filter Calculator")

        }
    }
}
