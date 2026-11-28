//
//  EditorScene.swift
//  Harvest
//
//  Created by Zack Brown on 21/11/2026.
//

import Deltille
import Lattice

internal class EditorScene: LatticeNode<Triangle> {
    
    private(set) internal lazy var surface = Surface(lattice)
    private(set) internal lazy var water = Water(lattice)
    
    override public var lattice: Double {
        
        didSet {
            
            surface.lattice = lattice
            water.lattice = lattice
        }
    }
    
    internal init(lattice: Double) {
     
        super.init(.zero,
                   .default,
                   lattice)
        
        addChild(surface)
        addChild(water)
    }
    
    @available(*, unavailable)
    required public init(from decoder: any Decoder) {
        
        fatalError("init(from:) has not been implemented")
    }
}

// MARK: Surface

internal extension EditorScene {
    
    func set(surface biome: Biome,
             _ elevation: Int,
             for key: Triangle.Vertex) {
        
        guard elevation > 0 else {
            
            return surface.remove([key])
        }
        
        surface.set(.init(vertex: key,
                          footprint: [key],
                          biome: biome,
                          elevation: elevation))
        
        let tiles = Set(key.tiles)
        
        water.propagate(tiles)
    }
}

// MARK: Water

internal extension EditorScene {
    
    func set(water fluid: Fluid,
             _ elevation: Int,
             for key: Triangle) {
        
        guard elevation > 0 else {
            
            return water.remove([key])
        }
        
        water.set(.init(vertex: key,
                        footprint: [key],
                        fluid: fluid,
                        elevation: elevation))
    }
}
