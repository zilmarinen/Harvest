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
             index: BufferIndex) {
        
        setFragmentBytes([uniform],
                         length: MemoryLayout<FrameUniform>.stride,
                         index: index.rawValue)
    }
    
    func set(fragment uniform: ObjectUniform,
             index: BufferIndex) {
        
        setFragmentBytes([uniform],
                         length: MemoryLayout<ObjectUniform>.stride,
                         index: index.rawValue)
    }
    
    func set<T>(fragment value: T,
                index: BufferIndex) {
        
        withUnsafeBytes(of: value) { bytes in
            
            guard let base = bytes.baseAddress else { return }
            
            setFragmentBytes(base,
                             length: bytes.count,
                             index: index.rawValue)
        }
    }
    
    // MARK: Vertex
    
    func set(vertex buffer: MTLBuffer,
             index: BufferIndex,
             offset: Int = 0) {
        
        setVertexBuffer(buffer,
                        offset: offset,
                        index: index.rawValue)
    }
    
    func set(vertex uniform: FrameUniform,
             index: BufferIndex) {
        
        setVertexBytes([uniform],
                       length: MemoryLayout<FrameUniform>.stride,
                       index: index.rawValue)
    }
    
    func set(vertex uniform: ObjectUniform,
             index: BufferIndex) {
        
        setVertexBytes([uniform],
                       length: MemoryLayout<ObjectUniform>.stride,
                       index: index.rawValue)
    }
    
    func set<T>(vertex value: T,
                index: BufferIndex) {
        
        withUnsafeBytes(of: value) { bytes in
            
            guard let base = bytes.baseAddress else { return }
            
            setVertexBytes(base,
                           length: bytes.count,
                           index: index.rawValue)
        }
    }
}
