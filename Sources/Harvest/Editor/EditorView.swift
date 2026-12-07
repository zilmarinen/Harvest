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
    
    // MARK: Popovers
    
    private lazy var latticeViewController = LatticeViewController(viewModel: viewModel,
                                                                   delegate: self)
    private lazy var latticePopover = PopoverContainer(latticeViewController)
    
    private lazy var toolsViewController = NSViewController()
    private lazy var toolsPopover = PopoverContainer(toolsViewController)
    
    // MARK: Views
    
    private lazy var editorView = with(ProsceniumView(viewModel.lattice.lattice,
                                                      self)) {
        
        $0.translatesAutoresizingMaskIntoConstraints = false
        $0.scene = viewModel.scene
    }
    
    private lazy var toolbarView = with(ToolbarView(viewModel: viewModel,
                                                    delegate: self)) {
        
        $0.translatesAutoresizingMaskIntoConstraints = false
    }
    
    override public var acceptsFirstResponder: Bool {
        
        true
    }
    
    private let viewModel: ViewModel
    private weak var dataSource: EditorViewDataSource?
    
    public required init(_ lattice: Lattice,
                         _ dataSource: EditorViewDataSource) {
        
        self.viewModel = .init(lattice)
        self.dataSource = dataSource
        
        super.init(frame: .zero)
        
        addSubview(editorView)
        addSubview(toolbarView)
        
        NSLayoutConstraint.activate([editorView.topAnchor.constraint(equalTo: topAnchor),
                                     editorView.leftAnchor.constraint(equalTo: leftAnchor),
                                     editorView.rightAnchor.constraint(equalTo: rightAnchor),
                                     editorView.bottomAnchor.constraint(equalTo: bottomAnchor),
                                     
                                     toolbarView.leftAnchor.constraint(equalTo: leftAnchor),
                                     toolbarView.bottomAnchor.constraint(equalTo: bottomAnchor),
                                     toolbarView.rightAnchor.constraint(equalTo: rightAnchor)])
    }
    
    @available(*, unavailable)
    public required init?(coder _: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override public func updateTrackingAreas() {
        
        super.updateTrackingAreas()
        
        for trackingArea in editorView.trackingAreas {
            
            editorView.removeTrackingArea(trackingArea)
        }
        
        let trackingArea = NSTrackingArea(rect: editorView.bounds,
                                          options: [.activeInKeyWindow,
                                                    .inVisibleRect,
                                                    .mouseMoved],
                                          owner: self)
        
        editorView.addTrackingArea(trackingArea)
    }
    
    override public func viewDidMoveToWindow() {
        
        super.viewDidMoveToWindow()
        
        guard let window else { return }
        
        window.makeFirstResponder(self)
    }
}

public extension EditorView {
    
    // MARK: Keyboard Events
    
    override func keyDown(with event: NSEvent) {
        
        guard !event.isARepeat,
              let keyCode = KeyCode(rawValue: event.keyCode) else { return }
        
        switch keyCode {
            
        case .one: viewModel.update(lattice: .x1)
        case .two: viewModel.update(lattice: .x2)
        case .three: viewModel.update(lattice: .x4)
        default:
            
            return super.keyDown(with: event)
        }
        
        editorView.becomeDirty()
    }
    
    // MARK: Mouse / Trackpad Events
    
    override func mouseUp(with event: NSEvent) {
        
        super.mouseUp(with: event)
        
        let point = editorView.convert(event.locationInWindow,
                                       from: nil)
        
        let hit = editorView.hit(point)
        
        viewModel.scene.set(water: .ocean,
                            1,
                            for: hit.tile)
        
        editorView.becomeDirty()
    }
    
    override func rightMouseUp(with event: NSEvent) {
        
        super.rightMouseUp(with: event)
        
        let point = editorView.convert(event.locationInWindow,
                                       from: nil)
        
        let hit = editorView.hit(point)
        
        viewModel.scene.set(surface: .boreal,
                            1,
                            for: hit.vertex)
        
        editorView.becomeDirty()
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

extension EditorView: ToolbarViewDelegate {
    
    internal func toolbarView(didTap _: ToolbarView,
                              lattice button: NSButton) {
        
        latticePopover.present(relativeTo: button,
                               preferredEdge: .minY)
    }
    
    internal func toolbarView(didTap _: ToolbarView,
                              tools button: NSButton) {
        
        toolsPopover.present(relativeTo: button,
                             preferredEdge: .minY)
    }
}

extension EditorView: LatticeViewControllerDelegate {
    
    internal func latticeViewController(_: LatticeViewController,
                                        didToggle drawGrid: Bool) {
        
        viewModel.update(drawGrid: drawGrid)
        
        editorView.drawGrid = viewModel.drawGrid
    }
    
    func latticeViewController(_: LatticeViewController,
                               didToggle lattice: Lattice) {
        
        viewModel.update(lattice: lattice)
        
        editorView.becomeDirty()
    }
}

extension EditorView: ProsceniumViewEventHandler {
    
    public func prosceniumView(didMoveFocus _: ProsceniumView,
                               from previous: Triangle,
                               to focus: Triangle) {
        
        print("didMoveFocus from: \(previous.id) to: \(focus.id)")
    }
}
