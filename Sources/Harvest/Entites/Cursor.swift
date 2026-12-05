//
//  Cursor.swift
//  Harvest
//
//  Created by Zack Brown on 05/12/2026.
//

import Deltille
import Euclid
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
    
    func render(triangle: Triangle) {
        
        let scale = Scale.tile
        
        let transposed = triangle.transpose(.tile,
                                            scale)
        
        let corners = transposed.vertices(scale)
        
        let color = SIMD4<Float>(1.0, 0.0, 0.0, 1.0)
        
        let vertices = corners.map {
            
            Vertex(.init($0.vector(lattice.lattice)),
                   color)
        }
        
        mesh.mesh = .init(vertices)
    }
}
