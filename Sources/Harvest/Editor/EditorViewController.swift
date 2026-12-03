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

public protocol EditorViewControllerDataSource: NSViewController {
    
    func editorViewController(_ controller: EditorViewController,
                              regionFor tile: Triangle) -> Region?
}

public protocol EditorViewControllerDelegate: NSViewController {
    
    func editorViewController(_ controller: EditorViewController,
                              willUnload region: Region)
}

public class EditorViewController: NSViewController {
    
    override public var acceptsFirstResponder: Bool {
        
        true
    }
    
    private lazy var editor = with(EditorView(eventHandler: self)) {
        
        $0.translatesAutoresizingMaskIntoConstraints = false
    }
    
    private lazy var scene = EditorScene(lattice: zoomLevel.lattice)
    
    private weak var dataSource: EditorViewControllerDataSource?
    private weak var delegate: EditorViewControllerDelegate?
    
    public init(dataSource: EditorViewControllerDataSource,
                delegate: EditorViewControllerDelegate) {
        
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
    
    public override func viewDidLayout() {
        
        super.viewDidLayout()
        
        view.trackingAreas.forEach {
            
            view.removeTrackingArea($0)
        }
        
        let trackingArea = NSTrackingArea(rect: view.bounds,
                                          options: [.activeInKeyWindow,
                                                    .inVisibleRect,
                                                    .mouseMoved],
                                          owner: self)
        
        view.addTrackingArea(trackingArea)
    }
}

public extension EditorViewController {
    
    // MARK: Keyboard Events
    
    override func keyDown(with event: NSEvent) {
        
        guard !event.isARepeat,
              let keyCode = KeyCode(rawValue: event.keyCode) else { return }
        
        switch keyCode {
            
        case .one: update(zoomLevel: .x1)
        case .two: update(zoomLevel: .x2)
        case .three: update(zoomLevel: .x4)
        
        default:
            
            super.keyDown(with: event)
        }
    }
    
    // MARK: Mouse / Trackpad Events
    
    override func mouseUp(with event: NSEvent) {
        
        super.mouseUp(with: event)
        
        print("mouseUp")
    }
    
    override func rightMouseUp(with event: NSEvent) {
        
        super.rightMouseUp(with: event)
        
        print("rightMouseUp")
    }
    
    override func mouseDragged(with event: NSEvent) {
        
        super.mouseDragged(with: event)
        
        print("mouseDragged")
    }
    
    override func rightMouseDragged(with event: NSEvent) {
        
        super.rightMouseDragged(with: event)
        
        editor.pan(camera: .init(x: event.deltaX,
                                 y: event.deltaY))
    }
    
    override func mouseMoved(with event: NSEvent) {
        
        super.mouseMoved(with: event)
        
        print("mouseMoved")
    }
    
    override func magnify(with event: NSEvent) {
        
        super.magnify(with: event)
        
        editor.zoom(camera: event.magnification)
    }
    
    override func scrollWheel(with event: NSEvent) {
        
        super.scrollWheel(with: event)
        
        guard event.hasPreciseScrollingDeltas,
              event.phase != [] || event.momentumPhase != [] else {
            
            if abs(event.scrollingDeltaX) > 0.0 {
                
                let alternate = event.modifierFlags.contains(.shift)
             
                editor.pan(camera: .init(x: alternate ? 0.0 : event.scrollingDeltaX,
                                         y: alternate ? event.scrollingDeltaX : 0.0))
            }
            
            if abs(event.scrollingDeltaY) > 0.0 {
                
                editor.zoom(camera: event.scrollingDeltaY)
            }
            
            return
        }
        
        editor.pan(camera: .init(x: event.scrollingDeltaX,
                                 y: event.scrollingDeltaY))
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
        
        scene.lattice = zoomLevel.lattice
    }
}

extension EditorViewController: EditorViewDelegate {
    
    internal func editorView(_ view: EditorView,
                             didMove from: Triangle,
                             to: Triangle) {
        
        let cachedFocus = zoomLevel.focus(tile: from)
        let newFocus = zoomLevel.focus(tile: to)
        
        let stale = cachedFocus.subtracting(newFocus)
        
        stale.forEach {
            
            if let region = scene.region(for: $0) {
                
                delegate?.editorViewController(self,
                                               willUnload: region)
            }
            
            scene.remove(region: $0)
        }
        
        newFocus.forEach {
            
            guard let region = dataSource?.editorViewController(self,
                                                                regionFor: $0) else { return }
            
            scene.merge(region: region)
        }
    }
    
    internal func editorView(draw view: EditorView,
                             regions: Set<Triangle>,
                             device: any MTLDevice,
                             encoder: any MTLRenderCommandEncoder) {
        
        let scale = Scale.region
        
        let tiles = regions + [.zero]
        
        let vertices: [Vertex2D] = tiles.flatMap {
            
            let color = SIMD4<Float>(Float(abs($0.x)), Float(abs($0.y)), Float(abs($0.z)), 1.0)
            
            return $0.vertices(scale).map {
                
                let vector = $0.vector(editor.lattice)
                
                return Vertex2D(.init(Float(vector.x),
                                      0.0,
                                      Float(vector.z)),
                                color)
            }
        }
        
        let mesh = Mesh2D(vertices)
        
        if !mesh.isEmpty,
           let meshBuffer = device.makeBuffer(bytes: mesh.vertices,
                                              length: mesh.length) {
            
            encoder.set(vertex: meshBuffer,
                        index: .mesh)
            
            encoder.drawPrimitives(type: .triangle,
                                   vertexStart: 0,
                                   vertexCount: mesh.vertexCount)
        }
    }
}
