//
//  Cursor.swift
//  Harvest
//
//  Created by Zack Brown on 05/12/2026.
//

import Deltille
import Proscenium

internal class Cursor: Node, HasMesh {
    
    internal override init(_ lattice: Double = 1.0) {
        
        super.init(lattice)
        
        set(MeshComponent())
    }
    
    @available(*, unavailable)
    required init(from decoder: any Decoder) throws {
        
        fatalError("init(from:) has not been implemented")
    }
}

internal extension Cursor {
    
    func render(hit: Hit) {
        
        let scale = Scale.tile
        
        let tiles = hit.vertex.tiles
        
        let origin = hit.vertex.vector(lattice.lattice)
        
        let color = SIMD4<Float>(Float(hit.tile.x),
                                 Float(hit.tile.y),
                                 Float(hit.tile.z), 1.0)
        
        let vertices = tiles.reduce(into: [Proscenium.Vertex]()) { result, tile in
            
            let corners = tile.vertices(scale)
            
            result.append(contentsOf: corners.map {
                
                Vertex(.init($0.vector(lattice.lattice) - origin) / 7.0,
                       color)
            })
        }
        
        mesh.mesh = .init(vertices)
        
        transform.position = .init(origin)
    }
}
