//
//  WaterSystem.swift
//  Harvest
//
//  Created by Zack Brown on 07/12/2026.
//

import Alluvium
import Bivouac
import Deltille
import Euclid
import Lattice
import Proscenium

internal class WaterSystem: LatticeSystem {
    
    internal let lattice: Water
    
    internal init(_ lattice: Water) {
     
        self.lattice = lattice
    }
}

internal extension WaterSystem {
    
    func clean(_ chunk: WaterChunk,
               _ sieve: Triangle.Sieve,
               _ wedge: DataStoreWedge<Triangle, WaterTile>) -> Bool {
        
        print("Cleaning water chunk: \(chunk.boundingVolume.tile.id)")
        
        let origin = chunk.boundingVolume.tile.transpose(.chunk,
                                                         .tile)
        
        let offset = origin.vertex.vector(chunk.lattice.lattice)
        
        let vertices = wedge.data.flatMap {
            
            render(tile: $0.value,
                   offset: offset)
        }
        
        chunk.mesh.mesh = Mesh(vertices)
        
        return true
    }
}

internal extension WaterSystem {
    
    func render(tile: WaterTile,
                offset: Vector) -> [Proscenium.Vertex] {
        
        print("Rendering water tile: \(tile.vertex.id)")
        
        let biome = tile.fluid.water.color(for: tile.vertex.identifier,
                                           [.primary,
                                            .secondary,
                                            .tertiary])
        let color = SIMD4<Float>(Float(biome.r),
                                 Float(biome.g),
                                 Float(biome.b),
                                 Float(biome.a))
        
        return tile.vertex.vertices(.tile).map {

            let vector = $0.vector(lattice.lattice.lattice)
            
            return Vertex(.init(vector - offset),
                          color)
        }
    }
}
