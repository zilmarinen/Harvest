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
    
    override internal var acceptsFirstResponder: Bool {
        
        true
    }
    
    internal private(set) var showGrid: Bool = true
    
    private var camera = Camera()
    
    private var frameUniform = FrameUniform()
    
    private let gridPipeline: MTLRenderPipelineState
    private let meshPipeline: MTLRenderPipelineState
    
    private let depthStencil: MTLDepthStencilState
    
    private let queue: MTLCommandQueue
    private let library: MTLLibrary
    
    internal init() {
        
        do {
            
            guard let device = MTLCreateSystemDefaultDevice(),
                  let queue = device.makeCommandQueue(),
                  let stencil = device.makeDepthStencilState(descriptor: .init()) else { throw CocoaError(.featureUnsupported) }
            
            self.queue = queue
            self.library = try device.makeDefaultLibrary(bundle: .module)
            self.depthStencil = stencil
            
            self.gridPipeline = try device.makeRenderPipelineState(descriptor: .init(.grid,
                                                                                     library))
            self.meshPipeline = try device.makeRenderPipelineState(descriptor: .init(.model,
                                                                                     library))
            
            super.init(frame: .zero,
                       device: device)
            
            delegate = self
            depthStencilPixelFormat = .depth32Float
            enableSetNeedsDisplay = true
            isPaused = true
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
}

internal extension EditorView {
    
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
        
        cursorOverlay.hitTest = hit(point)
        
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
            
            if abs(event.scrollingDeltaX) > 0.0 {
                
                let alternate = event.modifierFlags.contains(.shift)
             
                pan(camera: .init(x: alternate ? 0.0 : event.scrollingDeltaX,
                                  y: alternate ? event.scrollingDeltaX : 0.0))
            }
            
            if abs(event.scrollingDeltaY) > 0.0 {
                
                zoom(camera: event.scrollingDeltaY)
            }
            
            return
        }
        
        pan(camera: .init(x: event.scrollingDeltaX,
                          y: event.scrollingDeltaY))
    }
}

internal extension EditorView {
    
    // MARK: MTKViewDelegate
    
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
        
        // MARK: Uniforms
        
        let viewProjection = camera.viewProjection
        
        frameUniform.viewProjection = viewProjection
        frameUniform.inverseViewProjection = viewProjection.inverse
        
        // MARK: Grid
        
        encoder.setRenderPipelineState(gridPipeline)
        
        encoder.set(fragment: frameUniform,
                    index: .frame)
        
        encoder.set(fragment: Float(camera.zoomLevel.lattice),
                    index: .lattice)
        
        encoder.set(fragment: Float(showGrid ? 1.0 : 0.0),
                    index: .showGrid)
        
        encoder.drawPrimitives(type: .triangle,
                               vertexStart: 0,
                               vertexCount: 3)
        
        // MARK: Scene
        
        encoder.setRenderPipelineState(meshPipeline)
        encoder.setDepthStencilState(depthStencil)
        
        let objectUniform = ObjectUniform()
        
        encoder.set(vertex: frameUniform,
                    index: .frame)
        
        encoder.set(vertex: objectUniform,
                    index: .model)
        
        encoder.set(vertex: Float(camera.zoomLevel.lattice),
                    index: .lattice)
        
        // Debug
        render(tiles: .region,
               encoder: encoder)
        
        // MARK: Render
        
        encoder.endEncoding()
        
        buffer.present(drawable)
        
        buffer.commit()
    }
    
    func render(tiles scale: Scale,
                encoder: MTLRenderCommandEncoder) {
        
        let triangle = camera.tile.transpose(.tile, scale)
        
        let tiles = Set(triangle.vertices().flatMap {
            
            $0.tiles
        }) + [.zero]
        
        let vertices: [Vertex2D] = tiles.flatMap {
            
            let color = SIMD4<Float>(Float(abs($0.x)), Float(abs($0.y)), Float(abs($0.z)), 1.0)
            
            return $0.vertices(scale).map {
                
                let vector = $0.vector(lattice)
                
                return Vertex2D(.init(Float(vector.x),
                                      0.0,
                                      Float(vector.z)),
                                color)
            }
        }
        
        let mesh = Mesh2D(vertices)
        
        if !mesh.isEmpty,
           let meshBuffer = device?.makeBuffer(bytes: mesh.vertices,
                                               length: mesh.length) {
            
            encoder.set(vertex: meshBuffer,
                        index: .mesh)
            
            encoder.drawPrimitives(type: .triangle,
                                   vertexStart: 0,
                                   vertexCount: mesh.vertexCount)
        }
    }
}

internal extension EditorView {
 
    func hit(_ point: CGPoint) -> HitTest {
        
        let scale = window?.backingScaleFactor ?? 1.0
        let viewport = camera.viewport
        
        let pixel = SIMD2<Float>(Float(point.x * scale),
                                 Float(point.y * scale))
        
        let ndc = SIMD3<Float>(2.0 * pixel.x / viewport.x - 1.0,
                               2.0 * pixel.y / viewport.y - 1.0,
                               0.0)
        
        let world = camera.viewProjection.inverse * SIMD4<Float>(ndc, 1.0)
        
        return .init(.init(Double(world.x),
                           0.0,
                           Double(world.z)),
                     lattice)
    }
}

internal extension EditorView {
    
    // MARK: Camera
    
    func pan(camera delta: CGPoint) {
        
        let tile = camera.tile.transpose(.tile, .region)
        
        camera.position -= .init(x: Float(delta.x / lattice),
                                 y: 0.0,
                                 z: Float(delta.y / lattice))
        
        if camera.tile.transpose(.tile, .region) != tile {
            
            print("MOVED FROM \(tile.id) to \(camera.tile.id)")
        }
        
        setNeedsDisplay(bounds)
    }
    
    func zoom(camera delta: CGFloat) {
        
        print("zoom [\(delta)]")
        
        //TODO: Implement staggered zoom levels
        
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
