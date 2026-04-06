//
//  FilterKernel.metal
//  Filter Simulation
//
//  Created by Ari Jaaksi on 24.6.2025.
// Copyright (C) 2025 Ari Jaaksi. All rights reserved.
// Licensed under GPLv3 or a commercial license.
// See LICENSE.txt for details or contact [ari@slowlight.art] for commercial licensing.
//
#include <metal_stdlib>
using namespace metal;

float hue(float3 c) {
    float r = c.r, g = c.g, b = c.b;
    float maxVal = max(r, max(g, b));
    float minVal = min(r, min(g, b));
    float delta = maxVal - minVal;
    if (delta == 0) return 0;

    float h;
    if (maxVal == r)
        h = fmod((g - b) / delta, 6.0);
    else if (maxVal == g)
        h = ((b - r) / delta) + 2.0;
    else
        h = ((r - g) / delta) + 4.0;

    h *= 60.0;
    if (h < 0) h += 360.0;
    return h;
}

kernel void hueMaskingFilter(
    texture2d<float, access::read> inTexture [[ texture(0) ]],
    texture2d<float, access::write> outTexture [[ texture(1) ]],
    constant float& targetHue [[ buffer(0) ]],
    constant float& range [[ buffer(1) ]],
    uint2 gid [[ thread_position_in_grid ]]) {

    if (gid.x >= outTexture.get_width() || gid.y >= outTexture.get_height()) return;

    float4 color = inTexture.read(gid);
    float h = hue(color.rgb);

    float dist = min(abs(h - targetHue), 360.0 - abs(h - targetHue));
    float weight = smoothstep(range, 0.0, dist); // full brightness if match

    float luminance = dot(color.rgb, float3(0.299, 0.587, 0.114));
    float final = luminance * weight;

    outTexture.write(float4(final, final, final, 1.0), gid);
}
