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
               _ sieve: Triangle.Sieve,
               _ wedge: DataStoreWedge<Triangle, WaterTile>) -> Bool {
        
        let scene = lattice.parent as? EditorScene
        
        let surfaceWedge = scene?.surface.store.wedge(for: sieve)
        let weave = surfaceWedge?.weave(sieve)
        
        let origin = chunk.boundingVolume.tile.transpose(.chunk,
                                                         .tile)
        
        let offset = origin.vertex.vector(chunk.grid.lattice)
        
        let vertices = wedge.data.flatMap {
            
            let surface = weave?.value(for: $0.key)
            
            return render(tile: $0.value,
                          offset: offset)
        }
        
        chunk.model = .init(.init(vertices))
        
        return true
    }
}

internal extension WaterSystem {
    
    func render(tile: WaterTile,
                offset: Vector) -> [Apiary.Vertex] {
        
        let biome = tile.fluid.colorPalette.color(for: tile.vertex.identifier,
                                                  [.primary,
                                                   .secondary,
                                                   .tertiary])
        let color = SIMD4<Float>(Float(biome.r),
                                 Float(biome.g),
                                 Float(biome.b),
                                 Float(biome.a))
        
        let elevation = Vector(0.0, Double(tile.elevation) - 0.1, 0.0)
        
        return tile.vertex.vertices(.tile).map {
            
            let vector = $0.vector(lattice.grid.lattice)
            
            return Vertex(.init(vector - offset + elevation),
                          color)
        }
    }
}
