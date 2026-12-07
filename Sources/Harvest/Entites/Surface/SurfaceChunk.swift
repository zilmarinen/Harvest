//
//  SurfaceChunk.swift
//  Harvest
//
//  Created by Zack Brown on 30/10/2026.
//

import Alluvium
import Deltille
import Lattice
import Proscenium

public class SurfaceChunk: TileChunk<Triangle>, HasMesh {
    
    public required init(_ tile: Triangle,
                         _ lattice: Double) {
        
        super.init(tile,
                   lattice)
        
        set(MeshComponent())
    }
    
    @available(*, unavailable)
    required init(from decoder: any Decoder) throws {
        
        try super.init(from: decoder)
    }
}
