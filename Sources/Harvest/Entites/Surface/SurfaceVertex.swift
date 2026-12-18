//
//  SurfaceVertex.swift
//  Harvest
//
//  Created by Zack Brown on 30/10/2026.
//

import Deltille
import Lattice

public struct SurfaceVertex: DataStoreValue {
    
    public typealias T = Hexagon
    
    public let vertex: Triangle.Vertex
    
    public let footprint: Set<Triangle.Vertex>
    
    public let biome: Biome
    public let elevation: Int
}

public extension SurfaceVertex {
    
    init(empty vertex: Triangle.Vertex,
         _ biome: Biome = .boreal) {
        
        self.init(vertex: vertex,
                  footprint: [vertex],
                  biome: biome,
                  elevation: 0)
    }
    
    init(_ vertex: Triangle.Vertex,
         _ biome: Biome,
         _ elevation: Int) {
        
        self.init(vertex: vertex,
                  footprint: [vertex],
                  biome: biome,
                  elevation: elevation)
    }
}
