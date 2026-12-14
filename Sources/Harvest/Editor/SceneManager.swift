//
//  SceneManager.swift
//  Harvest
//
//  Created by Zack Brown on 14/12/2026.
//

import Deltille
import Foundation

public protocol SceneManagerDelegate: AnyObject {
    
    func sceneManager(_ manager: SceneManager,
                      didApply command: EditorCommand)
    
    func sceneManager(_ manager: SceneManager,
                      didUndo command: EditorCommand)
}

@MainActor
public class SceneManager {
    
    public let scene: EditorScene
    private let undoManager: UndoManager?
    private weak var delegate: SceneManagerDelegate?
    
    public init(_ lattice: Double = 1.0,
                _ undoManager: UndoManager?,
                _ delegate: SceneManagerDelegate) {
        
        self.scene = .init(lattice)
        self.undoManager = undoManager
        self.delegate = delegate
    }
}

private extension SceneManager {
    
    func apply(_ command: EditorCommand) {
        
        command.apply(in: scene)
        
        undoManager?.registerUndo(withTarget: self) { target in
            
            target.undo(command)
        }
        
        delegate?.sceneManager(self,
                               didApply: command)
    }
    
    func undo(_ command: EditorCommand) {
        
        command.undo(in: scene)
        
        undoManager?.registerUndo(withTarget: self) { target in
            
            target.apply(command)
        }
        
        delegate?.sceneManager(self,
                               didUndo: command)
    }
}

// MARK: Surface

public extension SceneManager {
    
    func sample(surface key: Triangle.Vertex) -> SurfaceVertex? {
        
        scene.sample(surface: key)
    }
    
    func set(surface biome: Biome,
             _ elevation: Int,
             for key: Triangle.Vertex) {
     
        let oldValue = scene.surface.value(for: key) ?? .init(vertex: key,
                                                              footprint: [key],
                                                              biome: .boreal,
                                                              elevation: 0)
        let newValue = SurfaceVertex(vertex: key,
                                     footprint: [key],
                                     biome: biome,
                                     elevation: elevation)
        
        apply(.surface(old: oldValue,
                       new: newValue))
    }
}

// MARK: Water

public extension SceneManager {
    
    func sample(water key: Triangle) -> WaterTile? {
        
        scene.sample(water: key)
    }
    
    func set(water fluid: Fluid,
             _ elevation: Int,
             for key: Triangle) {
        
        let oldValue = scene.water.value(for: key) ?? .init(vertex: key,
                                                            footprint: [key],
                                                            fluid: .ocean,
                                                            elevation: 0)
        let newValue = WaterTile(vertex: key,
                                 footprint: [key],
                                 fluid: fluid,
                                 elevation: elevation)
        
        apply(.water(old: oldValue,
                     new: newValue))
    }
}
