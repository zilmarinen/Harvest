//
//  MTLRenderCommandEncoder.swift
//  Harvest
//
//  Created by Zack Brown on 24/11/2026.
//

import Metal

internal extension MTLRenderCommandEncoder {
    
    // MARK: Fragment
    
    func set(fragment uniform: FrameUniform,
             index: Int) {
        
        setFragmentBytes([uniform],
                         length: MemoryLayout<FrameUniform>.stride,
                         index: index)
    }
    
    func set(fragment uniform: ObjectUniform,
             index: Int) {
        
        setFragmentBytes([uniform],
                         length: MemoryLayout<ObjectUniform>.stride,
                         index: index)
    }
    
    func set<T>(fragment value: T,
                index: Int) {
        
        withUnsafeBytes(of: value) { bytes in
            
            guard let base = bytes.baseAddress else { return }
            
            setFragmentBytes(base,
                             length: bytes.count,
                             index: index)
        }
    }
    
    // MARK: Vertex
    
    func set(vertex buffer: MTLBuffer,
             index: Int,
             offset: Int = 0) {
        
        setVertexBuffer(buffer,
                        offset: offset,
                        index: index)
    }
    
    func set(vertex uniform: FrameUniform,
             index: Int) {
        
        setVertexBytes([uniform],
                       length: MemoryLayout<FrameUniform>.stride,
                       index: index)
    }
    
    func set(vertex uniform: ObjectUniform,
             index: Int) {
        
        setVertexBytes([uniform],
                       length: MemoryLayout<ObjectUniform>.stride,
                       index: index)
    }
    
    func set<T>(vertex value: T,
                index: Int) {
        
        withUnsafeBytes(of: value) { bytes in
            
            guard let base = bytes.baseAddress else { return }
            
            setVertexBytes(base,
                           length: bytes.count,
                           index: index)
        }
    }
}
