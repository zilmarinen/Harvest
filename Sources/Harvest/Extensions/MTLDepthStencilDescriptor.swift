//
//  MTLDepthStencilDescriptor.swift
//  Harvest
//
//  Created by Zack Brown on 25/11/2026.
//

import Metal

internal extension MTLDepthStencilDescriptor {
    
    convenience init(_ depthCompareFunction: MTLCompareFunction,
                     _ depthWriteEnabled: Bool) {
        
        self.init()
        
        self.depthCompareFunction = depthCompareFunction
        self.isDepthWriteEnabled = depthWriteEnabled
    }
}
