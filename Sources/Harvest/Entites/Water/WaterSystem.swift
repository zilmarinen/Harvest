//
//  WaterSystem.swift
//  Harvest
//
//  Created by Zack Brown on 07/12/2026.
//

import Alluvium
import Apiary
import Bivouac
import Deltille
import Euclid
import Lattice

internal class WaterSystem: LatticeSystem {
    
    internal let lattice: Water
    
    internal init(_ lattice: Water) {
        
        self.lattice = lattice
    }
}

internal extension WaterSystem {
    
    func clean(_ chunk: WaterChunk,
               _: Triangle.Sieve,
               _ wedge: DataStoreWedge<Triangle, WaterTile>) -> Bool {
        
        print("Cleaning water chunk: \(chunk.boundingVolume.tile.id)")
        
        let origin = chunk.boundingVolume.tile.transpose(.chunk,
                                                         .tile)
        
        let offset = origin.vertex.vector(chunk.grid.lattice)
        
        let vertices = wedge.data.flatMap {
            
            render(tile: $0.value,
                   offset: offset)
        }
        
        chunk.model = .init(.init(vertices))
        
        return true
    }
}

internal extension WaterSystem {
    
    func render(tile: WaterTile,
                offset: Vector) -> [Apiary.Vertex] {
        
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
            
            let vector = $0.vector(lattice.grid.lattice)
            
            return Vertex(.init(vector - offset),
                          color)
        }
    }
}
