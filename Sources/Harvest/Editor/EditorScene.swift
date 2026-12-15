//
//  EditorScene.swift
//  Harvest
//
//  Created by Zack Brown on 21/11/2026.
//

import Apiary
import Deltille
import Lattice

public class EditorScene: Scene {
    
    internal private(set) lazy var surface = Surface(grid.lattice)
    internal private(set) lazy var water = Water(grid.lattice)
    
    override internal init(_ lattice: Double) {
        
        super.init(lattice)
        
        DataStoreComponent<SurfaceVertex>.register()
        DataStoreComponent<WaterTile>.register()
        
        set(SurfaceSystem(surface))
        set(WaterSystem(water))
        
        add(child: surface)
        add(child: water)
    }
    
    @available(*, unavailable)
    required init(from _: any Decoder) {
        
        fatalError("init(from:) has not been implemented")
    }
}

// MARK: Regions

public extension EditorScene {
    
    func merge(region: Region) {
        
        if let slice = region.surface { surface.merge(slice) }
        if let slice = region.water { water.merge(slice) }
    }
    
    func region(for tile: Triangle) -> Region? {
        
        .init(tile,
              surface: surface.slice(for: tile),
              water: water.slice(for: tile))
    }
    
    func remove(region _: Triangle) {
        
        //
    }
}

// MARK: Surface

public extension EditorScene {
    
    func remove(surface keys: Set<Triangle.Vertex>) {
        
        surface.remove(keys)
        
        let tiles = keys.tiles
        
        water.propagate(tiles)
    }
    
    func sample(surface key: Triangle.Vertex) -> SurfaceVertex? {
        
        surface.value(for: key)
    }
    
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

public extension EditorScene {
    
    func remove(water keys: Set<Triangle>) {
        
        water.remove(keys)
    }
    
    func sample(water key: Triangle) -> WaterTile? {
        
        water.value(for: key)
    }
    
    func set(water fluid: Fluid,
             _ elevation: Int,
             for key: Triangle) {
        
        guard elevation > 0 else {
            
            return remove(water: [key])
        }
        
        water.set(.init(vertex: key,
                        footprint: [key],
                        fluid: fluid,
                        elevation: elevation))
    }
}
