//
//  MTLDepthStencilDescriptor.swift
//  Harvest
//
//  Created by Zack Brown on 25/11/2026.
//

import Metal

internal extension MTLDepthStencilDescriptor {
    
    convenience init(_ depthCompareFunction: MTLCompareFunction = .less,
                     _ depthWriteEnabled: Bool = true) {
        
        self.init()
        
        self.depthCompareFunction = depthCompareFunction
        self.isDepthWriteEnabled = depthWriteEnabled
    }
}
