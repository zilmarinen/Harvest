//
//  Camera.swift
//  Harvest
//
//  Created by Zack Brown on 19/11/2026.
//

import Deltille
import simd

internal struct Camera {
    
    internal var position: SIMD3<Float> = .zero {
        
        didSet {
            
            tile = .init(.init(Double(position.x),
                               0.0,
                               Double(position.z)),
                         lattice)
        }
    }
    
    internal var viewport: SIMD2<Float> = .zero
    
    internal var zoomLevel: ZoomLevel = .x2
    
    internal var tile: Triangle = .zero
}

internal extension Camera {
    
    // MARK: Clipping Planes
    
    var near: Float {
        
        0.1
    }
    
    var far: Float {
        
        100.0
    }
    
    // MARK: Lattice
    
    var lattice: Double {
        
        zoomLevel.lattice
    }
    
    // MARK: Matrices
    
    var projection: simd_float4x4 {
        
        let halfSize = viewport / 2.0 / Float(lattice)
        
        let left = -halfSize.x
        let right = halfSize.x
        let bottom = -halfSize.y
        let top = halfSize.y
        
        let sx = 2.0 / (right - left)
        let sy = 2.0 / (top - bottom)
        let sz = 1.0 / (near - far)
        
        let tx = (left + right) / (left - right)
        let ty = (top + bottom) / (bottom - top)
        let tz = near / (near - far)
        
        return .init(columns: (.init(sx, 0.0, 0.0, 0.0),
                               .init(0.0, sy, 0.0, 0.0),
                               .init(0.0, 0.0, sz, 0.0),
                               .init(tx, ty, tz, 1.0)))
    }
    
    var view: simd_float4x4 {
        
        let target: simd_float3 = position
        let eye: simd_float3 = .init(target.x, 50.0, target.z)
        let up: simd_float3 = .init(0.0, 0.0, -1.0)
        
        let f = normalize(target - eye)
        let s = normalize(cross(f, up))
        let u = cross(s, f)
        
        return .init(columns: (.init(s.x, u.x, -f.x, 0.0),
                               .init(s.y, u.y, -f.y, 0.0),
                               .init(s.z, u.z, -f.z, 0.0),
                               .init(-dot(s, eye), -dot(u, eye), dot(f, eye), 1.0)))
    }
    
    var viewProjection: simd_float4x4 {
        
        projection * view
    }
}
