//
//  EditorCommand.swift
//  Harvest
//
//  Created by Zack Brown on 14/12/2026.
//

@MainActor
public enum EditorCommand {
    
    case surface(old: SurfaceVertex,
                 new: SurfaceVertex)
    
    case water(old: WaterTile,
               new: WaterTile)
}

internal extension EditorCommand {
    
    func apply(in scene: EditorScene) {
        
        switch self {
            
        case .surface(_, let new):
            
            scene.set(surface: new.biome,
                      new.elevation,
                      for: new.vertex)
            
        case .water(_, let new):
            
            scene.set(water: new.fluid,
                      new.elevation,
                      for: new.vertex)
        }
    }
    
    func undo(in scene: EditorScene) {
        
        switch self {
            
        case .surface(let old, _):
            
            scene.set(surface: old.biome,
                      old.elevation,
                      for: old.vertex)
            
        case .water(let old, _):
            
            scene.set(water: old.fluid,
                      old.elevation,
                      for: old.vertex)
        }
    }
}
