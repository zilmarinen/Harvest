//
//  EditorView.swift
//  Harvest
//
//  Created by Zack Brown on 05/12/2026.
//

import Alluvium
import AppKit
import Deltille
import Lattice
import Proscenium

public protocol EditorViewDataSource: AnyObject {}

public class EditorView: NSView {
    
    public var lattice: Double {
        
        didSet {
            
            editor.scene.lattice.lattice = lattice
            
            editor.becomeDirty()
        }
    }
    
    public var drawGrid: Bool = true {
        
        didSet {
            
            editor.drawGrid = drawGrid
        }
    }
    
    override public var acceptsFirstResponder: Bool {
            
        true
    }
    
    private lazy var editor = with(Proscenium(lattice,
                                              eventHandler: self)) {
        
        $0.translatesAutoresizingMaskIntoConstraints = false
        
        $0.scene = scene
    }
    
    private lazy var scene = EditorScene(lattice: lattice)
    
    private weak var dataSource: EditorViewDataSource?
    
    public required init(_ lattice: Double,
                         dataSource: EditorViewDataSource) {
        
        self.lattice = lattice
        self.dataSource = dataSource
        
        super.init(frame: .zero)
        
        addSubview(editor)
        
        NSLayoutConstraint.activate([
                    
            editor.topAnchor.constraint(equalTo: topAnchor),
            editor.leftAnchor.constraint(equalTo: leftAnchor),
            editor.bottomAnchor.constraint(equalTo: bottomAnchor),
            editor.rightAnchor.constraint(equalTo: rightAnchor)
        ])
    }
    
    @available(*, unavailable)
    required public init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
    
    public override func updateTrackingAreas() {
        
        super.updateTrackingAreas()
        
        trackingAreas.forEach {
                    
            removeTrackingArea($0)
        }
        
        let trackingArea = NSTrackingArea(rect: bounds,
                                          options: [.activeInKeyWindow,
                                                    .inVisibleRect,
                                                    .mouseMoved],
                                          owner: self)
        
        addTrackingArea(trackingArea)
    }
}

public extension EditorView {
    
    // MARK: Mouse / Trackpad Events
        
    override func mouseUp(with event: NSEvent) {
        
        super.mouseUp(with: event)
        
        //
    }
    
    override func rightMouseUp(with event: NSEvent) {
        
        super.rightMouseUp(with: event)
        
        //
    }
    
    override func mouseDragged(with event: NSEvent) {
        
        super.mouseDragged(with: event)
        
        //
    }
    
    override func rightMouseDragged(with event: NSEvent) {
        
        super.rightMouseDragged(with: event)
        
        editor.pan(camera: .init(x: event.deltaX,
                                 y: event.deltaY))
    }
    
    override func mouseMoved(with event: NSEvent) {
        
        super.mouseMoved(with: event)
        
        let screenSpace = editor.convert(event.locationInWindow,
                                                 from: nil)
        print("SS: \(screenSpace)")
        let hit = editor.hit(screenSpace)
        
        scene.cursor.render(triangle: hit.tile)
        
        editor.becomeDirty()
    }
}

extension EditorView: ProsceniumEventHandler {
    
    public func proscenium(didMoveFocus proscenium: Proscenium,
                           from previous: Triangle,
                           to focus: Triangle) {
        
        print("didMoveFocus from: \(previous.id) to: \(focus.id)")
    }
}
