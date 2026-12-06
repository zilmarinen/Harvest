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
    
    public var lattice: Lattice {
        
        didSet {
            
            scene.lattice = .init(lattice.lattice)
            
            editorView.becomeDirty()
        }
    }
    
    public var drawGrid: Bool = true {
        
        didSet {
            
            editorView.drawGrid = drawGrid
        }
    }
    
    override public var acceptsFirstResponder: Bool {
            
        true
    }
    
    private lazy var editorView = with(ProsceniumView(lattice.lattice,
                                                      self)) {
        
        $0.translatesAutoresizingMaskIntoConstraints = false
        $0.scene = scene
    }
    
    private lazy var toolbarView = with(ToolbarView()) {
        
        $0.translatesAutoresizingMaskIntoConstraints = false
    }
    
    private lazy var scene = EditorScene(lattice: lattice.lattice)
    
    private weak var dataSource: EditorViewDataSource?
    
    public required init(_ lattice: Lattice,
                         dataSource: EditorViewDataSource) {
        
        self.lattice = lattice
        self.dataSource = dataSource
        
        super.init(frame: .zero)
        
        addSubview(editorView)
        addSubview(toolbarView)
        
        NSLayoutConstraint.activate([
                    
            editorView.topAnchor.constraint(equalTo: topAnchor),
            editorView.leftAnchor.constraint(equalTo: leftAnchor),
            editorView.rightAnchor.constraint(equalTo: rightAnchor),
            
            toolbarView.topAnchor.constraint(equalTo: editorView.bottomAnchor),
            toolbarView.leftAnchor.constraint(equalTo: leftAnchor),
            toolbarView.bottomAnchor.constraint(equalTo: bottomAnchor),
            toolbarView.rightAnchor.constraint(equalTo: rightAnchor)
        ])
    }
    
    @available(*, unavailable)
    required public init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
    
    public override func updateTrackingAreas() {
        
        super.updateTrackingAreas()
        
        editorView.trackingAreas.forEach {
                    
            editorView.removeTrackingArea($0)
        }
        
        let trackingArea = NSTrackingArea(rect: editorView.bounds,
                                          options: [.activeInKeyWindow,
                                                    .inVisibleRect,
                                                    .mouseMoved],
                                          owner: self)
        
        editorView.addTrackingArea(trackingArea)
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
        
        editorView.pan(camera: .init(x: event.deltaX,
                                     y: event.deltaY))
    }
    
    override func mouseMoved(with event: NSEvent) {
        
        super.mouseMoved(with: event)
        
        let point = editorView.convert(event.locationInWindow,
                                       from: nil)
        
        toolbarView.cursorControl.hit = editorView.hit(point)
    }
    
    override func scrollWheel(with event: NSEvent) {
            
        super.scrollWheel(with: event)
        
        guard event.hasPreciseScrollingDeltas,
              event.phase != [] || event.momentumPhase != [] else {
            
            guard abs(event.scrollingDeltaX) > 0.0 else { return }
                
            let alternate = event.modifierFlags.contains(.shift)
         
            return editorView.pan(camera: .init(x: alternate ? 0.0 : event.scrollingDeltaX,
                                                y: alternate ? event.scrollingDeltaX : 0.0))
        }
        
        editorView.pan(camera: .init(x: event.scrollingDeltaX,
                                 y: event.scrollingDeltaY))
    }
}

extension EditorView: ProsceniumViewEventHandler {
    
    public func prosceniumView(didMoveFocus view: ProsceniumView,
                               from previous: Triangle,
                               to focus: Triangle) {
        
        print("didMoveFocus from: \(previous.id) to: \(focus.id)")
    }
}
