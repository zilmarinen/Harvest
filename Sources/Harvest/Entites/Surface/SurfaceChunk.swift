//
//  SurfaceChunk.swift
//  Harvest
//
//  Created by Zack Brown on 30/10/2026.
//

import Apiary
import Deltille
import Lattice

public class SurfaceChunk: TileChunk<Triangle>, HasModel {
    
    public required init(_ tile: Triangle,
                         _ lattice: Double) {
        
        super.init(tile,
                   lattice)
        
        set(ModelComponent())
    }
    
    @available(*, unavailable)
    required init(from decoder: any Decoder) throws {
        
        try super.init(from: decoder)
    }
}
