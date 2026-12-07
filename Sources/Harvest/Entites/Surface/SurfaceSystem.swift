//
//  SurfaceSystem.swift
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

internal class SurfaceSystem: LatticeSystem {
    
    internal let lattice: Surface
    
    internal init(_ lattice: Surface) {
     
        self.lattice = lattice
    }
}

internal extension SurfaceSystem {
    
//    func clean(_ chunk: SurfaceChunk,
//               _ sieve: Triangle.Sieve,
//               _ wedge: DataStoreWedge<Triangle.Vertex, SurfaceVertex>) -> Bool {
//        
//        print("Cleaning surface chunk: \(chunk.boundingVolume.tile.id)")
//        
//        let color = SIMD4<Float>(1.0, 0.0, 0.0, 1.0)
//        
//        let origin = chunk.boundingVolume.tile.transpose(.chunk,
//                                                         .tile)
//        
//        let offset = origin.vertex.vector(chunk.lattice.lattice)
//        
//        let vertices = sieve.tiles.flatMap {
//            
//            render(tile: $0,
//                   values: [:],
//                   offset: offset)
//        }
//        
//        chunk.mesh.mesh = Mesh(vertices)
//        
//        return true
//    }
    
    func clean(_ chunk: SurfaceChunk,
               _ sieve: Triangle.Sieve,
               _ wedge: DataStoreWedge<Triangle.Vertex, SurfaceVertex>) -> Bool {
        
        let weave = wedge.weave(sieve)
        
        guard !weave.isEmpty else { return false }
        print("Rendering chunk: \(chunk.boundingVolume.tile.id)")
        let origin = chunk.boundingVolume.tile.transpose(.chunk,
                                                         .tile)
        
        let offset = origin.vertex.vector(chunk.lattice.lattice)
        
        let vertices = weave.data.flatMap {
            
            render(tile: $0.key,
                   values: $0.value.values,
                   offset: offset)
        }
        
        chunk.mesh.mesh = Mesh(vertices)
     
        return !vertices.isEmpty
    }
}

private extension SurfaceSystem {
    
    func render(tile: Triangle,
                values: [Triangle.Vertex : SurfaceVertex],
                offset: Vector) -> [Proscenium.Vertex] {
        
        print("Rendering surface tile: \(tile.id)")
        
        let pattern = tile.pattern
        let s0 = tile.stencil(.tile,
                              lattice.lattice.lattice)
        let s1 = Triangle.Stencil(v0: s0.v1,
                                  v1: s0.v2,
                                  v2: s0.v0)
        let s2 = Triangle.Stencil(v0: s0.v2,
                                  v1: s0.v0,
                                  v2: s0.v1)
        
        let i = 0//(abs(tile.vertex.identifier) % 3)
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
        
        let pairs = [(k0, s0, v0),
                     (k1, s1, v1),
                     (k2, s2, v2)]
            
        return pairs.reduce(into: [Proscenium.Vertex]()) { result, tuple in
            
            let (kite, stencil, value) = tuple
            
            guard let value else { return }
            
            let biome = value.biome.biome.color(for: value.vertex.identifier,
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
