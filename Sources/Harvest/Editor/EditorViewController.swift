//
//  EditorViewController.swift
//  Harvest
//
//  Created by Zack Brown on 30/10/2026.
//

import Alluvium
import AppKit
import Bivouac
import Deltille
import Euclid
import Lattice
import MetalKit
import simd

public protocol EditorViewDataSource: NSViewController {}

public protocol EditorViewDelegate: NSViewController {}

public class EditorViewController: NSViewController {
    
    private lazy var editor = with(EditorView()) {
        
        $0.translatesAutoresizingMaskIntoConstraints = false
        $0.isPaused = true
        $0.enableSetNeedsDisplay = true
    }
    
    private weak var dataSource: EditorViewDataSource?
    private weak var delegate: EditorViewDelegate?
    
    public init(dataSource: EditorViewDataSource,
                delegate: EditorViewDelegate) {
        
        self.dataSource = dataSource
        self.delegate = delegate
        
        super.init(nibName: nil,
                   bundle: nil)
    }
    
    @available(*, unavailable)
    required public init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
    
    override public func viewDidLoad() {
        
        super.viewDidLoad()
        
        view.addSubview(editor)
        
        NSLayoutConstraint.activate([
            
            editor.topAnchor.constraint(equalTo: view.topAnchor),
            editor.leftAnchor.constraint(equalTo: view.leftAnchor),
            editor.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            editor.rightAnchor.constraint(equalTo: view.rightAnchor)
        ])
    }
}

public extension EditorViewController {
    
    // MARK: Grid
    
    var showGrid: Bool {
        
        editor.showGrid
    }
    
    func update(showGrid value: Bool) {
        
        editor.update(showGrid: value)
    }
    
    // MARK: Zoom Level
    
    var zoomLevel: ZoomLevel {
        
        editor.zoomLevel
    }
    
    func update(zoomLevel value: ZoomLevel) {
        
        editor.update(zoomLevel: value)
    }
}

// MARK: Surface

public extension EditorViewController {
 
    func set(surface biome: Biome,
             _ elevation: Int,
             for key: Triangle.Vertex,
             _ footprint: Set<Triangle.Vertex>? = nil) {
     
        //
    }
}
