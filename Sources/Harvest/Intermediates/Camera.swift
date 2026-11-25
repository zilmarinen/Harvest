//
//  Camera.swift
//  Harvest
//
//  Created by Zack Brown on 19/11/2026.
//

import simd

internal struct Camera {
    
    internal var position: SIMD3<Float> = .zero
    
    internal var viewport: SIMD2<Float> = .zero
    
    internal var zoomLevel: ZoomLevel = .x2
}

internal extension Camera {
    
    var lattice: Double {
        
        zoomLevel.lattice
    }
}
