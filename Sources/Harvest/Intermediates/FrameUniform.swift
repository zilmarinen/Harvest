//
//  FrameUniform.swift
//  Harvest
//
//  Created by Zack Brown on 26/11/2026.
//

import simd

internal struct FrameUniform {
    
    internal var viewProjection: simd_float4x4 = matrix_identity_float4x4
    
    internal var inverseViewProjection: simd_float4x4 = matrix_identity_float4x4
}
