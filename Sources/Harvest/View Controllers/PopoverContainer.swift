//
//  PopoverContainer.swift
//  Harvest
//
//  Created by Zack Brown on 06/12/2026.
//

import Alluvium
import AppKit

@MainActor
internal final class PopoverContainer<T: NSViewController> {
    
    private lazy var popover = with(NSPopover()) {
        
        $0.animates = true
        $0.behavior = .transient
        $0.contentViewController = content
        $0.contentSize = content.view.fittingSize
    }
    
    internal let content: T
    
    internal init(_ content: T) {
        
        self.content = content
    }
}

internal extension PopoverContainer {
    
    func dismiss() {
        
        popover.close()
    }
    
    func present(relativeTo sourceView: NSView,
                 preferredEdge: NSRectEdge = .maxY) {
        
        guard !popover.isShown else {
            
            return popover.close()
        }
        
        popover.show(relativeTo: sourceView.bounds,
                     of: sourceView,
                     preferredEdge: preferredEdge)
    }
}
