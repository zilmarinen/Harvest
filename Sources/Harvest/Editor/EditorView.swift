//
//  EditorView.swift
//  Harvest
//
//  Created by Zack Brown on 19/11/2026.
//

import Alluvium
import Bivouac
import Deltille
import Euclid
import Metal
import MetalKit

@MainActor
internal class EditorView: MTKView,
                           MTKViewDelegate {
    
    //TODO: Remove cursor overlay - used for debugging
    private let cursorOverlay = with(CursorOverlay()) {
        
        $0.translatesAutoresizingMaskIntoConstraints = false
    }
    
    //TODO: Remove hit - used for debugging
    internal var hit: HitTest = .init(.zero)
    
    internal private(set) var showGrid: Bool = true
    
    override var acceptsFirstResponder: Bool { true }
    
    private var camera = Camera()
    
    private let gridPipeline: MTLRenderPipelineState
    private let meshPipeline: MTLRenderPipelineState
    
    private let depthStencil: MTLDepthStencilState
    
    private let queue: MTLCommandQueue
    private let library: MTLLibrary
    
    internal init() {
        
        do {
            
            guard let device = MTLCreateSystemDefaultDevice(),
                  let queue = device.makeCommandQueue(),
                  let stencil = device.makeDepthStencilState(descriptor: .init(.less,
                                                                               true)) else { throw CocoaError(.featureUnsupported) }
            
            self.queue = queue
            self.library = try device.makeDefaultLibrary(bundle: .module)
            self.depthStencil = stencil
            
            self.gridPipeline = try device.makeRenderPipelineState(descriptor: .init(.grid,
                                                                                     library))
            self.meshPipeline = try device.makeRenderPipelineState(descriptor: .init(.mesh,
                                                                                     library))
            
            super.init(frame: .zero,
                       device: device)
            
            delegate = self
            depthStencilPixelFormat = .depth32Float
        }
        catch {
            
            fatalError("Error creating default Metal device / library / queue: \(error)")
        }
    }
    
    @available(*, unavailable)
    required public init(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
    
    override internal func viewDidMoveToSuperview() {
        
        super.viewDidMoveToSuperview()
        
        addSubview(cursorOverlay)
        
        NSLayoutConstraint.activate([
            
            cursorOverlay.leadingAnchor.constraint(greaterThanOrEqualTo: leadingAnchor),
            cursorOverlay.trailingAnchor.constraint(equalTo: trailingAnchor,
                                                    constant: -.padding),
            cursorOverlay.topAnchor.constraint(greaterThanOrEqualTo: topAnchor),
            cursorOverlay.bottomAnchor.constraint(equalTo: bottomAnchor,
                                                  constant: -.padding)
        ])
    }
    
    override internal func updateTrackingAreas() {
        
        super.updateTrackingAreas()
        
        trackingAreas.forEach {
            
            removeTrackingArea($0)
        }
        
        let trackingArea = NSTrackingArea(rect: frame,
                                          options: [.activeInKeyWindow,
                                                    .mouseMoved],
                                          owner: self)
        
        addTrackingArea(trackingArea)
    }
    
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
        
        pan(camera: .init(x: event.deltaX,
                          y: event.deltaY))
    }
    
    override func mouseMoved(with event: NSEvent) {
        
        super.mouseMoved(with: event)
        
        let point = convert(event.locationInWindow,
                                   from: nil)
        
        self.hit = hit(point)
        cursorOverlay.hitTest = self.hit
        
        setNeedsDisplay(bounds)
    }
    
    override func magnify(with event: NSEvent) {
        
        super.magnify(with: event)
        
        zoom(camera: event.magnification)
    }
    
    override func scrollWheel(with event: NSEvent) {
        
        super.scrollWheel(with: event)
        
        guard event.hasPreciseScrollingDeltas,
              event.phase != [] || event.momentumPhase != [] else {
            
            pan(camera: .init(x: event.scrollingDeltaX,
                              y: 0.0))
            
            zoom(camera: event.scrollingDeltaY)
            
            return
        }
        
        pan(camera: .init(x: event.scrollingDeltaX,
                          y: event.scrollingDeltaY))
    }
}

internal extension EditorView {
    
    func mtkView(_ view: MTKView,
                 drawableSizeWillChange size: CGSize) {
        
        camera.viewport = .init(Float(size.width),
                                Float(size.height))
        
        setNeedsDisplay(.init(origin: .zero,
                              size: size))
    }
    
    func draw(in view: MTKView) {
        
        guard let buffer = queue.makeCommandBuffer(),
              let drawable = view.currentDrawable,
              let descriptor = view.currentRenderPassDescriptor,
              let encoder = buffer.makeRenderCommandEncoder(descriptor: descriptor) else { return }
        
        // MARK: Grid
        
        encoder.setRenderPipelineState(gridPipeline)
        
        encoder.set(fragmentBytes: camera.position,
                    index: 0)
        
        encoder.set(fragmentBytes: camera.viewport,
                    index: 1)
        
        encoder.set(fragmentBytes: Float(camera.zoomLevel.lattice),
                    index: 2)
        
        encoder.set(fragmentBytes: Float(showGrid ? 1.0 : 0.0),
                    index: 3)
        
        encoder.drawPrimitives(type: .triangle,
                               vertexStart: 0,
                               vertexCount: 3)
        
        // MARK: Scene
        encoder.setRenderPipelineState(meshPipeline)
        encoder.setDepthStencilState(depthStencil)
        
        encoder.set(vertexBytes: camera.position,
                    index: 0)
        
        encoder.set(vertexBytes: camera.viewport,
                    index: 1)
        
        encoder.set(vertexBytes: Float(camera.zoomLevel.lattice),
                    index: 2)
        
        // Debug
        render(tiles: .tile,
               encoder: encoder)
        
        // MARK: Render
        
        encoder.endEncoding()
        
        buffer.present(drawable)
        
        buffer.commit()
    }
    
    func render(tiles scale: Scale,
                encoder: MTLRenderCommandEncoder) {
        
        let triangle = Triangle(hit.vector,
                                lattice).transpose(.tile, scale)
        
        let tiles = Set(triangle.vertices().flatMap {
            
            $0.tiles
        }) + [.zero]
        
        let vertices: [Vertex2D] = tiles.flatMap {
            
            let color = SIMD4<Float>(Float(abs($0.x)), Float(abs($0.y)), Float(abs($0.z)), 1.0)
            
            return $0.vertices(scale).map {
                
                let vector = $0.vector(lattice)
                
                return Vertex2D(.init(Float(vector.x),
                                      Float(vector.z)),
                                color)
            }
        }
        
        let mesh = Mesh2D(vertices)
        
        if !mesh.isEmpty,
           let meshBuffer = device?.makeBuffer(bytes: mesh.vertices,
                                               length: mesh.length) {
            
            encoder.setVertexBuffer(meshBuffer,
                                    offset: 0,
                                    index: 3)
            
            encoder.drawPrimitives(type: .triangle,
                                   vertexStart: 0,
                                   vertexCount: mesh.vertexCount)
        }
    }
}

internal extension EditorView {
 
    func hit(_ point: CGPoint) -> HitTest {
        
        let scale = window?.backingScaleFactor ?? 1.0
        let vw = CGFloat(camera.viewport.x)
        let vh = CGFloat(camera.viewport.y)
        let cx = CGFloat(camera.position.x)
        let cy = CGFloat(camera.position.z)
        
        let px = point.x * scale
        let py = vh - point.y * scale
        
        let x = (px - vw / 2.0) / lattice + cx
        let z = (py - vh / 2.0) / lattice + cy
        
        return .init(.init(x, 0.0, z),
                     lattice)
    }
}

internal extension EditorView {
    
    // MARK: Camera
    
    func pan(camera delta: CGPoint) {
        
        camera.position -= .init(x: Float(delta.x / lattice),
                                 y: 0.0,
                                 z: Float(delta.y / lattice))
        
        setNeedsDisplay(bounds)
    }
    
    func zoom(camera delta: CGFloat) {
        
        print("zoom [\(delta)]")
        
        //
        
        setNeedsDisplay(bounds)
    }
    
    // MARK: Grid
    
    func update(showGrid value: Bool) {
        
        showGrid = value
        
        setNeedsDisplay(bounds)
    }
    
    // MARK: Lattice
    
    var lattice: Double {
        
        camera.lattice
    }
    
    // MARK: Zoom Level
    
    var zoomLevel: ZoomLevel {
        
        camera.zoomLevel
    }
    
    func update(zoomLevel value: ZoomLevel) {
        
        camera.zoomLevel = value
        
        setNeedsDisplay(bounds)
    }
}
