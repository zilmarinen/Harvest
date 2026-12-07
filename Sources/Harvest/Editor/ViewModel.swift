//
//  ViewModel.swift
//  Harvest
//
//  Created by Zack Brown on 06/12/2026.
//

@MainActor
internal class ViewModel {
    
    internal lazy var scene = EditorScene(lattice: lattice.lattice)
    
    private(set) var tool: Tool = .surface
    
    private(set) var drawGrid: Bool = true
    
    private(set) var lattice: Lattice
    
    internal init(_ lattice: Lattice) {
        
        self.lattice = lattice
    }
}

internal extension ViewModel {
    
    // MARK: Grid
    
    func update(drawGrid value: Bool) {
        
        drawGrid = value
    }
    
    // MARK: Lattice
    
    var lattices: [Lattice] {
        
        Lattice.allCases
    }
    
    func update(lattice value: Lattice) {
        
        lattice = value
        
        scene.lattice = .init(lattice.lattice)
    }
}
