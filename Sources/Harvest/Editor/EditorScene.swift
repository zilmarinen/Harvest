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
    
    override public init(_ lattice: Double = 1.0) {
        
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
    
    func sample(surface key: Triangle.Vertex) -> SurfaceVertex? {
        
        surface.value(for: key)
    }
}

internal extension EditorScene {
    
    func remove(surface keys: Set<Triangle.Vertex>) {
        
        surface.remove(keys)
        
        let tiles = keys.tiles
        
        water.propagate(tiles)
    }
    
    func set(surface value: SurfaceVertex) {
        
        guard value.elevation > 0 else {
            
            return remove(surface: value.footprint)
        }
        
        surface.set(value)
        
        let tiles = Set(value.vertex.tiles)
        
        water.propagate(tiles)
    }
}

// MARK: Water

public extension EditorScene {
    
    func sample(water key: Triangle) -> WaterTile? {
        
        water.value(for: key)
    }
}

internal extension EditorScene {
    
    func remove(water keys: Set<Triangle>) {
        
        water.remove(keys)
    }
    
    func set(water value: WaterTile) {
        
        guard value.elevation > 0 else {
            
            return remove(water: value.footprint)
        }
        
        water.set(value)
    }
}
