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

internal protocol EditorViewDelegate: NSViewController {
    
    func editorView(_ view: EditorView,
                    didMove from: Triangle,
                    to: Triangle)
    
    func editorView(draw view: EditorView,
                    regions: Set<Triangle>,
                    device: MTLDevice,
                    encoder: MTLRenderCommandEncoder)
}

@MainActor
internal class EditorView: MTKView,
                           MTKViewDelegate {
    
    internal private(set) var showGrid: Bool = true
    
    internal private(set) var camera = Camera()
    
    private var frameUniform = FrameUniform()
    
    private let gridPipeline: MTLRenderPipelineState
    private let meshPipeline: MTLRenderPipelineState
    
    private let depthStencil: MTLDepthStencilState
    
    private let queue: MTLCommandQueue
    private let library: MTLLibrary
    
    private weak var eventHandler: EditorViewDelegate?
    
    internal init(eventHandler: EditorViewDelegate) {
        
        do {
            
            guard let device = MTLCreateSystemDefaultDevice(),
                  let queue = device.makeCommandQueue(),
                  let stencil = device.makeDepthStencilState(descriptor: .init()) else { throw CocoaError(.featureUnsupported) }
            
            self.eventHandler = eventHandler
            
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
              let device,
              let descriptor = view.currentRenderPassDescriptor,
              let drawable = view.currentDrawable,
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
        
        eventHandler?.editorView(draw: self,
                                 regions: zoomLevel.focus(tile: camera.tile),
                                 device: device,
                                 encoder: encoder)
        
        // MARK: Render
        
        encoder.endEncoding()
        
        buffer.present(drawable)
        
        buffer.commit()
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
        
        let cachedRegion = camera.tile.transpose(.tile,
                                                 .region)
        
        camera.position -= .init(x: Float(delta.x / lattice),
                                 y: 0.0,
                                 z: Float(delta.y / lattice))
        
        let newRegion = camera.tile.transpose(.tile,
                                              .region)
        
        if newRegion != cachedRegion {
            
            eventHandler?.editorView(self,
                                     didMove: cachedRegion,
                                     to: newRegion)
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
