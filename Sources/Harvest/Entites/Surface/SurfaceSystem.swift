//
//  SurfaceSystem.swift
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

internal class SurfaceSystem: LatticeSystem {
    
    internal let lattice: Surface
    
    internal init(_ lattice: Surface) {
        
        self.lattice = lattice
    }
}

internal extension SurfaceSystem {
    
    func clean(_ chunk: SurfaceChunk,
               _ sieve: Triangle.Sieve,
               _ wedge: DataStoreWedge<Triangle.Vertex, SurfaceVertex>) -> Bool {
        
        let weave = wedge.weave(sieve)
        
        guard !weave.isEmpty else { return false }
        
        let origin = chunk.boundingVolume.tile.transpose(.chunk,
                                                         .tile)
        
        let offset = origin.vertex.vector(chunk.grid.lattice)
        
        let vertices = weave.data.flatMap {
            
            render(tile: $0.key,
                   values: $0.value.values,
                   offset: offset)
        }
        
        chunk.model = .init(.init(vertices))
        
        return !vertices.isEmpty
    }
}

private extension SurfaceSystem {
    
    func render(tile: Triangle,
                values: [Triangle.Vertex: SurfaceVertex],
                offset: Vector) -> [Apiary.Vertex] {
        
        let pattern = tile.pattern
        let stencil = tile.stencil(.tile,
                                   lattice.grid.lattice)
        
        let stencils = [stencil,
                        .init(v0: stencil.v1,
                              v1: stencil.v2,
                              v2: stencil.v0),
                        .init(v0: stencil.v2,
                              v1: stencil.v0,
                              v2: stencil.v1)]
        
        let i = (abs(tile.vertex.identifier) % 3)
        let j = (i + 1) % 3
        let k = (i + 2) % 3
        
        let c0 = tile.corners[i]
        let c1 = tile.corners[j]
        let c2 = tile.corners[k]
        
        let tv0 = tile.vertex(c0)
        let tv1 = tile.vertex(c1)
        let tv2 = tile.vertex(c2)
        
        let v0 = values[tv0]
        let v1 = values[tv1]
        let v2 = values[tv2]
        
        let k0 = pattern.kites[i]
        let k1 = pattern.kites[j]
        let k2 = pattern.kites[k]
        
        let s0 = stencils[i]
        let s1 = stencils[j]
        let s2 = stencils[k]
        
        let pairs = [(k0, s0, v0),
                     (k1, s1, v1),
                     (k2, s2, v2)]
        
        return pairs.reduce(into: [Apiary.Vertex]()) { result, tuple in
            
            let (kite, stencil, value) = tuple
            
            guard let value else { return }
            
            let biome = value.biome.colorPalette.color(for: value.vertex.identifier,
                                                       [.primary,
                                                        .secondary,
                                                        .tertiary])
            let color = SIMD4<Float>(Float(biome.r),
                                     Float(biome.g),
                                     Float(biome.b),
                                     Float(biome.a))
            
            let elevation = Vector(0.0, Double(value.elevation), 0.0)
            
            let vertices = kite.divisions.flatMap {
                
                stencil.division($0).map { di in
                    
                    let vertex = stencil.vertex(di) - offset + elevation
                    
                    return Vertex(.init(vertex),
                                  color)
                }
            }
            
            result.append(contentsOf: vertices)
        }
    }
}
