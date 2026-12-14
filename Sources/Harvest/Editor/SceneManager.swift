//
//  SceneManager.swift
//  Harvest
//
//  Created by Zack Brown on 14/12/2026.
//

import Alluvium
import Deltille
import Foundation
import Proscenium

public protocol SceneManagerDataSource: AnyObject {
    
    func sceneManager(_ manager: SceneManager,
                      regionFor tile: Triangle) -> Region?
}

public protocol SceneManagerDelegate: AnyObject {
    
    func sceneManager(_ manager: SceneManager,
                      didApply command: EditorCommand)
    
    func sceneManager(_ manager: SceneManager,
                      didUndo command: EditorCommand)
}

@MainActor
public class SceneManager {
    
    private(set) public var focus: Triangle = .zero
    
    public let scene: EditorScene
    private(set) public lazy var view = with(SceneView(eventHandler: self)) {
        
        $0.translatesAutoresizingMaskIntoConstraints = false
        $0.scene = scene
    }
    
    private let undoManager: UndoManager?
    private weak var dataSource: SceneManagerDataSource?
    private weak var delegate: SceneManagerDelegate?
    
    public init(_ lattice: Double = 1.0,
                _ undoManager: UndoManager?,
                _ dataSource: SceneManagerDataSource,
                _ delegate: SceneManagerDelegate) {
        
        self.scene = .init(lattice)
        self.undoManager = undoManager
        self.dataSource = dataSource
        self.delegate = delegate
    }
}

private extension SceneManager {
    
    func apply(_ command: EditorCommand) {
        
        command.apply(in: scene)
        
        view.becomeDirty()
        
        undoManager?.registerUndo(withTarget: self) { target in
            
            target.undo(command)
        }
        
        delegate?.sceneManager(self,
                               didApply: command)
    }
    
    func undo(_ command: EditorCommand) {
        
        command.undo(in: scene)
        
        view.becomeDirty()
        
        undoManager?.registerUndo(withTarget: self) { target in
            
            target.apply(command)
        }
        
        delegate?.sceneManager(self,
                               didUndo: command)
    }
}

public extension SceneManager {
 
    func focus(_ tile: Triangle,
               _ scale: Scale) {
        
        view.focus(tile,
                   scale)
    }
    
    func reload() {
        
        for tile in focus.disc(1) {
            
            print("Loading: \(tile.id)")
            guard let region = dataSource?.sceneManager(self,
                                                        regionFor: tile) else { continue }
            print("Merging: \(region.triangle.id)")
            scene.merge(region: region)
        }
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

extension SceneManager: @MainActor SceneViewEventHandler {
    
    public func sceneView(didMoveFocus view: SceneView,
                          from previous: Triangle,
                          to focus: Triangle) {
        
        self.focus = focus
        
        reload()
    }
}
