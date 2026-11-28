//
//  MTLRenderPipelineDescriptor.swift
//  Harvest
//
//  Created by Zack Brown on 20/11/2026.
//

import Alluvium
import Bivouac
import Metal

internal extension MTLRenderPipelineDescriptor {
    
    enum Function: String {
        
        case grid
        
        case model
        
        internal var id: String {
            
            rawValue
        }
        
        internal var fragment: String {
            
            rawValue + "Fragment"
        }
        
        internal var vertex: String {
            
            rawValue + "Vertex"
        }
        
        internal var vertexDescriptor: MTLVertexDescriptor? {
            
            guard self == .model else { return nil }
            
            return with(MTLVertexDescriptor()) {
                
                $0.attributes[0].format = .float3
                $0.attributes[0].bufferIndex = 2
                $0.attributes[0].offset = 0
                
                $0.attributes[1].format = .float4
                $0.attributes[1].bufferIndex = 2
                $0.attributes[1].offset = MemoryLayout<Float>.stride * 4
                
                $0.layouts[2].stride = MemoryLayout<Vertex2D>.stride
            }
        }
    }
    
    convenience init(_ function: Function,
                     _ library: MTLLibrary) {
        
        self.init()
        
        fragmentFunction = library.makeFunction(name: function.fragment)
        vertexFunction = library.makeFunction(name: function.vertex)
        
        colorAttachments[0].pixelFormat = .bgra8Unorm
        
        depthAttachmentPixelFormat = .depth32Float
        
        vertexDescriptor = function.vertexDescriptor
    }
}
