//
//  WaterTile.swift
//  Harvest
//
//  Created by Zack Brown on 30/10/2026.
//

import Deltille
import Lattice

public struct WaterTile: DataStoreValue {
    
    public typealias T = Triangle
    
    public let vertex: Triangle
    
    public let footprint: Set<Triangle>
    
    public let fluid: Fluid
    public let elevation: Int
}

public extension WaterTile {
    
    init(empty vertex: Triangle,
         _ fluid: Fluid = .ocean) {
        
        self.init(vertex: vertex,
                  footprint: [vertex],
                  fluid: fluid,
                  elevation: 0)
    }
    
    init(_ vertex: Triangle,
         _ fluid: Fluid,
         _ elevation: Int) {
        
        self.init(vertex: vertex,
                  footprint: [vertex],
                  fluid: fluid,
                  elevation: elevation)
    }
}
