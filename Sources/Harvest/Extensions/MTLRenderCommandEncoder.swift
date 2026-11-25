//
//  MTLRenderCommandEncoder.swift
//  Harvest
//
//  Created by Zack Brown on 24/11/2026.
//

import Metal

internal extension MTLRenderCommandEncoder {
    
    func set<T>(vertexBytes value: T,
                index: Int) {
        
        withUnsafeBytes(of: value) { bytes in
            
            guard let base = bytes.baseAddress else { return }
            
            setVertexBytes(base,
                           length: bytes.count,
                           index: index)
        }
    }
    
    func set<T>(fragmentBytes value: T,
                index: Int) {
        
        withUnsafeBytes(of: value) { bytes in
            
            guard let base = bytes.baseAddress else { return }
            
            setFragmentBytes(base,
                             length: bytes.count,
                             index: index)
        }
    }
}
